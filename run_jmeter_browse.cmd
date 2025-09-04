@echo off
setlocal enabledelayedexpansion

REM ===== CONFIG: your JMeter install root =====
set "JMETER_HOME=C:\tools\jmeter\apache-jmeter-5.6.3"
set "JMETER_BIN=%JMETER_HOME%\bin\jmeter.bat"

REM ===== Inputs/outputs relative to the repo folder =====
set "REPO_DIR=%CD%"
set "JMX=%REPO_DIR%\browse_jmeter.jmx"

REM ==== Timestamp safe for Windows paths (YYYYMMDD-HHMMSScc) ====
set "DATESTAMP=%DATE:~-4%%DATE:~4,2%%DATE:~7,2%"
set "T=%TIME%"
if "%T:~0,1%"==" " set "T=0%T:~1%"
set "TS=%DATESTAMP%-%T::=%"
set "TS=%TS:.=%"

set "OUTDIR=%REPO_DIR%\reports\jmeter\browse-%TS%"
set "JTL=%OUTDIR%\results.jtl"
set "LOG=%OUTDIR%\run.log"

REM ===== Sanity checks =====
if not exist "%JMETER_BIN%" (
  echo [ERROR] jmeter.bat not found at "%JMETER_BIN%"
  exit /b 1
)
if not exist "%JMX%" (
  echo [ERROR] Test plan missing: "%JMX%"
  exit /b 1
)

REM ===== Ensure output folder is unique/empty =====
if exist "%OUTDIR%" (
  set "OUTDIR=%OUTDIR%-%RANDOM%"
  set "JTL=%OUTDIR%\results.jtl"
  set "LOG=%OUTDIR%\run.log"
)
mkdir "%OUTDIR%" >nul 2>&1

echo.
echo === JMeter non-GUI run starting ===
echo JMeter bin: "%JMETER_HOME%\bin"
echo Test plan : "%JMX%"
echo Results   : "%JTL%"
echo Dashboard : "%OUTDIR%\index.html"
echo Log file  : "%LOG%"
echo ====================================
echo.

pushd "%JMETER_HOME%\bin"

REM ---- Start JMeter in background, redirecting to log ----
start "" /b cmd /c "jmeter.bat -n -t "%JMX%" -l "%JTL%" -e -o "%OUTDIR%" > "%LOG%" 2>&1"

popd

REM ---- Tail the log like Unix ta
