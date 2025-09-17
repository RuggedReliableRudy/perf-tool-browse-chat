param(
  [string]$JMeterBin = "C:\tools\jmeter\apache-jmeter-5.6.3\bin",
  [string]$Plan = ".\browse_jmeter.jmx"
)
$ErrorActionPreference = "Stop"

$ts = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path -Path ".\reports\jmeter" -ChildPath "browse-$ts"
$results = Join-Path $outDir "results.jtl"
$dash = Join-Path $outDir "dashboard"
$log = Join-Path $outDir "run.log"

New-Item -Force -ItemType Directory -Path $outDir | Out-Null

Write-Host "`n=== JMeter non-GUI run starting ==="
Write-Host "JMeter bin : $JMeterBin"
Write-Host "Test plan  : $(Resolve-Path $Plan)"
Write-Host "Results    : $(Resolve-Path $outDir)\results.jtl"
Write-Host "Dashboard  : $(Resolve-Path $outDir)\dashboard\index.html"
Write-Host "Log file   : $(Resolve-Path $outDir)\run.log"
Write-Host "====================================`n"

$env:JMETER_HOME = (Split-Path $JMeterBin -Parent)
& "$JMeterBin\jmeter.bat" -n -t $Plan -l $results -e -o $dash | Tee-Object -FilePath $log
if ($LASTEXITCODE -ne 0) {
  Write-Error "JMeter failed with exit code $LASTEXITCODE"
} else {
  Write-Host "`n[OK] Report generated: $(Resolve-Path $dash)\index.html"
}
