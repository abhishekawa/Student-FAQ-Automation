# Student FAQ Automation

A local AI-powered Student FAQ chatbot built using **n8n, Ollama, Llama 3.2, and a lightweight HTML frontend**.

The system answers student questions using a predefined FAQ knowledge base. If information is unavailable or the model's confidence is below the configured threshold, the workflow escalates the question for human review instead of inventing an answer.

## Project Structure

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
│   ├── Student FAQ Automation - Ollama.json
│   └── student-faq-ollama.json
├── .gitignore
├── README.md
└── SUBMISSION-CHECKLIST.md
```

## Technologies Used

- **n8n:** Workflow automation and orchestration.
- **Ollama:** Local AI model execution.
- **Llama 3.2 1B:** Language model used for FAQ responses.
- **HTML, CSS, JavaScript:** Frontend interface.
- **PowerShell:** API testing and automation.
- **JSON:** FAQ data and workflow configuration.

## Important: Demo FAQ Data

The project uses fictional/demo information to make the assignment runnable:

- Attendance requirement: 80%
- Exam application deadline: 20 December 2026
- Library hours: 9 AM–5 PM
- College office hours: 9 AM–4 PM
- Missed assignment: Submit as soon as possible and contact faculty. Late acceptance is not guaranteed.

**These are demonstration values, not verified institutional policies.** Replace them with actual college information before using the chatbot in a real institutional environment.

The assistant is designed to escalate questions that are not covered by the FAQ rather than invent answers.

## 1. Prerequisites

Install or configure the following:

1. Windows 10/11
2. Ollama
3. n8n
4. Llama 3.2 1B model

Open PowerShell and check the installed models:

```powershell
ollama list
```

Confirm that `llama3.2:1b` is available.

Check the Ollama API:

```powershell
Invoke-RestMethod http://127.0.0.1:11434/api/tags
```

If Ollama is not running, start it:

```powershell
ollama serve
```

If an address-in-use error appears, Ollama is probably already running. Do not start a second server.

Open n8n:

```text
http://localhost:5678
```

## 2. Import the Workflow into n8n

1. Open n8n.
2. Navigate to Workflows.
3. Select Import from File.
4. Import the latest working workflow export from the `workflow` folder.
5. Open the `Ask Ollama` node.
6. Verify the API URL:

```text
http://127.0.0.1:11434/api/generate
```

7. Verify the model name:

```text
llama3.2:1b
```

8. Save the workflow.

The workflow uses Respond to Webhook nodes to return JSON responses to incoming requests.

## 3. Test the Webhook

For a test execution:

1. Open the `Student FAQ Webhook` node.
2. Click Listen for test event.
3. Send a POST request to:

```text
http://localhost:5678/webhook-test/student-faq
```

Run this PowerShell command:

```powershell
$r = Invoke-RestMethod `
  -Uri "http://localhost:5678/webhook-test/student-faq" `
  -Method POST `
  -ContentType "application/json" `
  -Body '{"question":"What is the minimum attendance requirement?"}'

$r | ConvertTo-Json -Depth 5
```

Expected demo answer: 80% attendance.

For an unknown question, try:

```powershell
$r = Invoke-RestMethod `
  -Uri "http://localhost:5678/webhook-test/student-faq" `
  -Method POST `
  -ContentType "application/json" `
  -Body '{"question":"Does the college provide free laptops?"}'

$r | ConvertTo-Json -Depth 5
```

The expected behavior is a fallback response with escalation enabled and human review required.

**Note:** The test webhook normally accepts one test execution at a time. Start another test execution before sending another request.

## 4. Activate the Production Webhook

1. Save the workflow.
2. Activate or publish the workflow using the available n8n control.
3. Use the production endpoint:

```text
http://localhost:5678/webhook/student-faq
```

Example PowerShell request:

```powershell
Invoke-RestMethod `
  -Uri "http://localhost:5678/webhook/student-faq" `
  -Method POST `
  -ContentType "application/json" `
  -Body '{"question":"What are the library timings?"}'
```

Use `/webhook/` for the active production workflow, not `/webhook-test/`.

## 5. Run the Frontend

The frontend is available at:

```text
frontend/index.html
```

For a local test, start a Python HTTP server from the project root:

```powershell
python -m http.server 5500
```

Open:

```text
http://localhost:5500/frontend/
```

The frontend sends requests to:

```text
http://localhost:5678/webhook/student-faq
```

If your n8n instance uses another host or port, update `WEBHOOK_URL` in `frontend/index.html`.

If browser CORS restrictions prevent requests, configure the n8n webhook's allowed origin to include:

```text
http://localhost:5500
```

Do not disable browser security.

## 6. Run the API Tests

Make sure:

- Ollama is running.
- The `llama3.2:1b` model is installed.
- The n8n workflow is active.
- The production webhook is accessible.

From the project root, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\run-tests.ps1
```

The test suite includes normal FAQ questions and input-validation cases.

Refer to `tests/test-cases.json` for the test cases and `tests/run-tests.ps1` for the test execution logic.

## 7. How Answer Accuracy Is Improved

The workflow uses several validation steps:

1. **FAQ matching:** Retrieves relevant FAQ entries from the knowledge base.
2. **Context-based prompting:** Instructs Ollama to answer using the supplied FAQ context.
3. **Structured output:** The model returns JSON containing an answer, confidence score, and escalation flag.
4. **Answer validation:** Checks whether the answer is usable and supported by matching FAQ context.
5. **Confidence threshold:** Answers below the configured 0.7 threshold are escalated.
6. **Human review:** Unknown or uncertain questions receive a fallback response.

The workflow retrieves matching FAQ entries from the `Prepare FAQ Context` code node. `data/faq.json` is the readable reference copy. Keep both synchronized when modifying FAQ entries.

The system does not independently determine or approve college policies.

## 8. GitHub Repository

The project is publicly available on GitHub:

**Repository:** Student-FAQ-Automation

**Link:** https://github.com/abhishekhawa/Student-FAQ-Automation

The repository contains the workflow exports, FAQ data, frontend, test files, and documentation.

Do not commit API keys, passwords, `.env` files, or private student information.

## 9. Troubleshooting

| Problem | Solution |
|---|---|
| 404 webhook not registered | Start a test execution before using the test URL, or activate the workflow for the production URL. |
| Unused Respond to Webhook node | Set the Webhook response mode to Using Respond to Webhook Node. |
| Ollama connection refused | Check Ollama using `ollama list` and the local API endpoint. |
| Model not found | Run `ollama pull llama3.2:1b`. |
| Slow response | The first model call may take longer while Ollama loads. Use an HTTP Request timeout of 120 seconds. |
| Frontend cannot connect | Check the webhook URL, workflow activation, and CORS allowed origin. |

## Conclusion

Student FAQ Automation demonstrates how local language models and workflow automation can be combined to build a student-support chatbot.

It provides context-based FAQ responses, input validation, confidence checking, human escalation, a lightweight frontend, and API testing.

The project is intended as an educational demonstration and can be extended with a larger FAQ database, authentication, a database backend, and additional student-support features.
