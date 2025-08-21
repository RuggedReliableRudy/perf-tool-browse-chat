# run_k6_browse.ps1
param(
  [string]$Script = ".\browse_k6.js",
  [string]$OutDir = ".\reports\k6"
)
if (!(Test-Path $OutDir)) { New-Item -ItemType Directory -Force -Path $OutDir | Out-Null }
$ts = Get-Date -Format "yyyyMMdd-HHmmss"
$json = Join-Path $OutDir "results-$ts.json"
$html = Join-Path $OutDir "report-$ts.html"

Write-Host "Running k6..." -ForegroundColor Cyan
k6 run $Script --out "json=$json"
if ($LASTEXITCODE -ne 0) { Write-Error "k6 failed"; exit $LASTEXITCODE }

Write-Host "Generating HTML via k6-to-html..." -ForegroundColor Cyan
& npm.cmd exec --yes k6-to-html $json > $html
if (Test-Path $html) {
  Write-Host "Report: $html" -ForegroundColor Green
  Start-Process $html
} else {
  Write-Error "Failed to create HTML report."
}
