param(
  # Python launcher (change to "python" if you prefer)
  [string]$Py = "py -3.11",
  # Path to the report generator script
  [string]$Script = ".\locust_report.py",
  # Where HTML reports are written
  [string]$OutDir = ".\reports\locust"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $Script)) {
  throw "[ERROR] Can't find $Script (run from your repo root or pass -Script)"
}

# 1) Ensure dependencies (pandas, plotly)
Write-Host "[INFO] Checking Python dependencies..." -ForegroundColor Cyan
cmd /c $Py.Substring(0) + ' -c "import pandas,plotly"'
if ($LASTEXITCODE -ne 0) {
  Write-Host "[INFO] Installing pandas, plotly..." -ForegroundColor Yellow
  cmd /c $Py.Substring(0) + " -m pip install --upgrade pip"
  cmd /c $Py.Substring(0) + " -m pip install pandas plotly"
}

# 2) Run the report script
Write-Host "`n[INFO] Running locust_report.py..." -ForegroundColor Cyan
$proc = Start-Process powershell -ArgumentList "-NoProfile","-Command","$Py `"$Script`"" -PassThru -WindowStyle Hidden
$proc.WaitForExit()
if ($proc.ExitCode -ne 0) { throw "[ERROR] Report script failed with exit code $($proc.ExitCode)" }

# 3) Find newest HTML and open it (locust-report-*.html)
if (-not (Test-Path $OutDir)) {
  throw "[ERROR] Expected output folder not found: $OutDir"
}
$latest = Get-ChildItem $OutDir -Filter "locust-report-*.html" -File | Sort-Object LastWriteTime -Desc | Select-Object -First 1
if (-not $latest) {
  throw "[ERROR] No locust-report-*.html found under $OutDir (did the script run?)"
}

Write-Host "[OK] HTML report ready:" $latest.FullName -ForegroundColor Green
Start-Process $latest.FullName
