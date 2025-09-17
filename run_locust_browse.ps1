$ErrorActionPreference = "Stop"
New-Item -Force -ItemType Directory -Path .\reports\locust | Out-Null
locust -f .\browse_locust.py --headless -u 10 -r 0.34 -t 3m30s --html .\reports\locust\browse-report.html
if ($LASTEXITCODE -ne 0) { Write-Error "Locust failed" } else { Write-Host "[OK] Locust report: .\reports\locust\browse-report.html" }
