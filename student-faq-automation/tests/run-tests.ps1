$uri = "http://localhost:5678/webhook/student-faq"
$cases = @(
  @{ question = "What is the attendance requirement?" },
  @{ question = "How much attendance do I need to be eligible for exams?" },
  @{ question = "What are the library timings?" },
  @{ question = "When does the library open and close?" },
  @{ question = "What time does the college office close?" },
  @{ question = "What is the exam application deadline?" },
  @{ question = "I missed my assignment deadline. What should I do?" },
  @{ question = "Is late assignment submission definitely accepted?" },
  @{ question = "What is the hostel fee?" },
  @{ question = "Who is my class teacher?" },
  @{ question = "Can I write exams with 65 percent attendance?" },
  @{ question = "What is the scholarship last date?" },
  @{ question = "Tell me the principal's phone number." },
  @{ question = "" },
  @{ question = ("What is the attendance requirement? " + ("Please clarify. " * 50)) }
)
$i = 0
foreach ($case in $cases) {
  $i++
  Write-Host "`nTEST $i : $($case.question)" -ForegroundColor Cyan
  try {
    $body = $case | ConvertTo-Json -Compress
    $result = Invoke-RestMethod -Uri $uri -Method Post -ContentType "application/json" -Body $body
    $result | Format-List answer, confidence, escalated, needs_human_review, matched_faq_ids
  } catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
  }
}