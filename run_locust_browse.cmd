@echo off
setlocal ENABLEDELAYEDEXECUTION
set TSTAMP=%DATE:~10,4%%DATE:~4,2%%DATE:~7,2%-%TIME:~0,2%%TIME:~3,2%%TIME:~6,2%
set TSTAMP=%TSTAMP: =0%
set OUTDIR=reports\locust
if not exist "%OUTDIR%" mkdir "%OUTDIR%"
set PREFIX=%OUTDIR%\locust-browse-%TSTAMP%

echo Running Locust headless...
locust -f locustfile_browse.py --headless -u 10 -r 10 -t 3m30s --csv "%PREFIX%" --csv-full-history --host https://gatling.io
if errorlevel 1 (
  echo Locust failed.
  exit /b 1
)
echo CSV: %PREFIX%_stats.csv
