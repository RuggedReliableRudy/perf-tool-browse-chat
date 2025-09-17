$ErrorActionPreference = "Stop"
New-Item -Force -ItemType Directory -Path .\reports\k6 | Out-Null
$ts = Get-Date -Format "yyyyMMdd-HHmmss"
$json = ".\reports\k6\results-$ts.json"
Write-Host "Running k6..."
k6 run .\browse_k6.js --out json=$json
if ($LASTEXITCODE -ne 0) { Write-Error "k6 failed" } else { Write-Host "[OK] k6 done. JSON: $json" }
