# Student FAQ Automation

A local Student FAQ chatbot built with **n8n + Ollama + a lightweight HTML frontend**.

## Project structure

```text
student-faq-automation/
├── data/
│   └── faq.json
├── frontend/
│   └── index.html
├── tests/
│   ├── test-cases.json
│   └── run-tests.ps1
├── workflow/
│   └── student-faq-ollama.json
├── .gitignore
└── README.md
```

## Important: demo FAQ data

The FAQ contains fictional/demo details to make the assignment runnable:
- Attendance requirement: 80%
- Exam application deadline: 20 December 2026
- Library hours: 9 AM–5 PM
- College office hours: 9 AM–4 PM
- Missed assignment: submit as soon as possible and contact faculty; late acceptance is not guaranteed.

**Verify or replace these values with your actual college's rules before presenting this as real institutional information.** The assistant is designed to escalate questions not covered by the FAQ rather than invent answers.

## 1. Check prerequisites

Open PowerShell:

```powershell
ollama list
```

Confirm `qwen2.5:1.5b` is listed. Then check the local Ollama API:

```powershell
Invoke-RestMethod http://127.0.0.1:11434/api/tags
```

If the API is not running, start Ollama from the Start menu or run:

```powershell
ollama serve
```

If you see an address-in-use error, Ollama is already running; do not start a second server.

Open n8n at `http://localhost:5678`.

## 2. Import the workflow into n8n

1. Open n8n.
2. Open **Workflows** and choose **Import from File** (or use the workflow menu).
3. Select `workflow/student-faq-ollama.json`.
4. Open the **Ask Ollama** node and verify its URL is `http://127.0.0.1:11434/api/generate`.
5. Confirm the model name is exactly `qwen2.5:1.5b` (the model already installed on this machine).
6. Save the workflow.

The webhook is configured to use the Respond to Webhook nodes. This avoids the earlier "Unused Respond to Webhook node" error.

## 3. Test the webhook

For a one-off test:
1. Open the **Student FAQ Webhook** node.
2. Click **Listen for test event** or click **Execute workflow** on the canvas.
3. Send one POST request to:

```text
http://localhost:5678/webhook-test/student-faq
```

PowerShell command:

```powershell
Invoke-RestMethod `
  -Uri "http://localhost:5678/webhook-test/student-faq" `
  -Method POST `
  -ContentType "application/json" `
  -Body '{"question":"What is the attendance requirement?"}'
```

The test URL is temporary and normally accepts one test execution at a time. Click Execute/Listen again before another test.

## 4. Activate and use the production webhook

1. Save the workflow.
2. Switch the workflow to **Active** (or use Publish/Activate depending on your n8n screen).
3. The production endpoint is:

```text
http://localhost:5678/webhook/student-faq
```

Test it:

```powershell
Invoke-RestMethod `
  -Uri "http://localhost:5678/webhook/student-faq" `
  -Method POST `
  -ContentType "application/json" `
  -Body '{"question":"What are the library timings?"}'
```

Do not use `/webhook-test/` after activation. Use `/webhook/`.

## 5. Open the frontend

The frontend is `frontend/index.html`.

For a simple local test, open it in Chrome. If the browser blocks the request because of CORS, run this from the project root in PowerShell:

```powershell
python -m http.server 5500
```

Then open `http://localhost:5500/frontend/`.

The frontend uses `http://localhost:5678/webhook/student-faq`. If your n8n instance uses a different host or port, update `WEBHOOK_URL` near the bottom of `frontend/index.html`.

If CORS blocks requests from the frontend, configure n8n's webhook CORS allowed origin to include `http://localhost:5500`, then restart n8n. Do not disable browser security.

## 6. Run the 13 API tests

Make sure the workflow is Active and Ollama is running. In PowerShell, from the project root:

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\run-tests.ps1
```

The script runs all 15 cases, including empty and overlong input validation.

## How answer accuracy is improved

- The workflow retrieves matching entries from the FAQ list embedded in the Prepare FAQ Context code node. `data/faq.json` is the readable reference copy; when editing FAQ entries, update both files so they remain synchronized.
- Ollama is instructed to answer only from the supplied context.
- The model must return JSON with an answer, confidence score and escalation flag.
- Answers below the `0.7` confidence threshold, missing context, or malformed model output are sent to the human-review response.
- The assistant never has authority to decide unknown college policies.

## GitHub upload

From the project root:

```powershell
git init
git add .
git commit -m "Build Student FAQ Automation with n8n and Ollama"
git branch -M main
```

Create a new empty repository on GitHub, then copy its HTTPS URL and run:

```powershell
git remote add origin https://github.com/YOUR-USERNAME/student-faq-automation.git
git push -u origin main
```

Replace `YOUR-USERNAME` with your GitHub username. Do not commit API keys, passwords, `.env` files, or private college/student data.

## Troubleshooting

- **404 webhook not registered:** use `/webhook-test/student-faq` only after starting a test execution, or activate the workflow and use `/webhook/student-faq`.
- **Unused Respond to Webhook node:** ensure the Webhook node's response mode is set to `Using Respond to Webhook Node`; the imported workflow already sets `responseMode: responseNode`.
- **Ollama connection refused:** check `ollama list`, then open `http://127.0.0.1:11434/api/tags`. If Ollama is not running, start it once.
- **Model not found:** run `ollama pull qwen2.5:1.5b`.
- **Slow response:** the first model call may take longer while Ollama loads the model. Keep the HTTP Request timeout at 120 seconds.
- **Frontend cannot connect:** verify n8n is active, the production URL is correct, and CORS allows the frontend origin.
