# run_k6_browse.ps1 — pure k6 workflow, no npm required
param(
  [string]$Script = ".\browse_k6.js",
  [string]$OutDir = ".\reports\k6"
)

$ErrorActionPreference = "Stop"
if (!(Test-Path $OutDir)) { New-Item -ItemType Directory -Force -Path $OutDir | Out-Null }

$ts   = Get-Date -Format "yyyyMMdd-HHmmss"
$json = Join-Path $OutDir "results-$ts.json"
$sum  = Join-Path $OutDir "summary-$ts.json"
$html = Join-Path $OutDir "report-$ts.html"

Write-Host "Running k6..." -ForegroundColor Cyan
# k6 will write k6-report.html to the CWD via handleSummary; we also export the JSON summary
k6 run $Script --out "json=$json" --summary-export "$sum"
if ($LASTEXITCODE -ne 0) { Write-Error "k6 failed"; exit $LASTEXITCODE }

# Move/rename the generated HTML if present
if (Test-Path ".\k6-report.html") {
  Move-Item ".\k6-report.html" $html -Force
  Write-Host "Report: $html" -ForegroundColor Green
  Start-Process $html
} else {
  Write-Warning "k6 did not emit k6-report.html (check handleSummary in browse_k6.js)."
  Write-Host "JSON (raw): $json"
  Write-Host "Summary JSON: $sum"
}
