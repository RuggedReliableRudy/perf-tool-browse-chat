@echo off
setlocal ENABLEDELAYEDEXECUTION
set TSTAMP=%DATE:~10,4%%DATE:~4,2%%DATE:~7,2%-%TIME:~0,2%%TIME:~3,2%%TIME:~6,2%
set TSTAMP=%TSTAMP: =0%
set JMETER_HOME=C:\tools\jmeter
set OUTDIR=reports\jmeter\browse-%TSTAMP%
if not exist "%OUTDIR%" mkdir "%OUTDIR%"

echo Running JMeter non-GUI...
"%JMETER_HOME%\bin\jmeter" -n -t browse_jmeter.jmx -l jmeter_results.jtl -e -o "%OUTDIR%"
if errorlevel 1 (
  echo JMeter failed.
  exit /b 1
)
echo Report: %OUTDIR%\index.html
start "" "%OUTDIR%\index.html"
