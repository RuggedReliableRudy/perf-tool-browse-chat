param(
  [string]$JMeterHome = "C:\tools\jmeter\apache-jmeter-5.6.3",
  [string]$Plan       = ".\browse_jmeter.jmx",
  [string]$ReportsRoot = ".\reports\jmeter"
)

$ErrorActionPreference = "Stop"

# Resolve absolute paths (avoid Resolve-Path on not-yet-existing folders)
$repoRoot  = (Resolve-Path ".").Path
$jmBin     = Join-Path $JMeterHome "bin\jmeter.bat"
$planAbs   = (Resolve-Path $Plan).Path

if (-not (Test-Path $jmBin))   { throw "[ERROR] jmeter.bat not found at '$jmBin'" }
if (-not (Test-Path $planAbs)) { throw "[ERROR] Test plan not found at '$planAbs'" }

# Timestamped parent folder (for logs and JTL)
$ts             = Get-Date -Format "yyyyMMdd-HHmmssff"
$reportsRootAbs = Join-Path $repoRoot $ReportsRoot
$outDirAbs      = Join-Path $reportsRootAbs "browse-$ts"
New-Item -ItemType Directory -Force -Path $outDirAbs | Out-Null

# Separate, EMPTY dashboard dir for -o
$dashDir = Join-Path $outDirAbs "dashboard"
New-Item -ItemType Directory -Force -Path $dashDir | Out-Null

# Artifacts
$jtlAbs  = Join-Path $outDirAbs "results.jtl"
$logAbs  = Join-Path $outDirAbs "run.log"
$dashAbs = Join-Path $dashDir "index.html"

Write-Host ""
Write-Host "=== JMeter non-GUI run starting ===" -ForegroundColor Cyan
Write-Host ("JMeter bin : {0}" -f (Join-Path $JMeterHome "bin"))
Write-Host ("Test plan  : {0}" -f $planAbs)
Write-Host ("Results    : {0}" -f $jtlAbs)
Write-Host ("Dashboard  : {0}" -f $dashAbs)
Write-Host ("Log file   : {0}" -f $logAbs)
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Prepare an empty log file
New-Item -ItemType File -Force -Path $logAbs | Out-Null

# Launch JMeter process
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName               = $jmBin
$psi.Arguments              = "-n -t `"$planAbs`" -l `"$jtlAbs`" -e -o `"$dashDir`""
$psi.WorkingDirectory       = (Join-Path $JMeterHome "bin")
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError  = $true
$psi.UseShellExecute        = $false
$proc = New-Object System.Diagnostics.Process
$proc.StartInfo = $psi
[void]$proc.Start()

# Stream to console + log
$sw = [System.IO.StreamWriter]::new($logAbs, $true)
try {
  while (-not $proc.HasExited) {
    while (-not $proc.StandardOutput.EndOfStream) {
      $line = $proc.StandardOutput.ReadLine()
      $sw.WriteLine($line); $sw.Flush()
      Write-Host $line
    }
    while (-not $proc.StandardError.EndOfStream) {
      $eline = $proc.StandardError.ReadLine()
      $sw.WriteLine($eline); $sw.Flush()
      Write-Host $eline
    }
    Start-Sleep -Milliseconds 200
  }
  # Drain any remaining lines
  while (-not $proc.StandardOutput.EndOfStream) {
    $line = $proc.StandardOutput.ReadLine()
    $sw.WriteLine($line); $sw.Flush()
    Write-Host $line
  }
  while (-not $proc.StandardError.EndOfStream) {
    $eline = $proc.StandardError.ReadLine()
    $sw.WriteLine($eline); $sw.Flush()
    Write-Host $eline
  }
} finally {
  $sw.Close()
}

if ($proc.ExitCode -ne 0) {
  throw "[ERROR] JMeter exited with code $($proc.ExitCode). See $logAbs"
}

if (-not (Test-Path $dashAbs)) {
  throw "[ERROR] Report generation failed. Check $logAbs and $jtlAbs"
}

Write-Host ""
Write-Host "[OK] Report generated: $dashAbs" -ForegroundColor Green
Start-Process $dashAbs
