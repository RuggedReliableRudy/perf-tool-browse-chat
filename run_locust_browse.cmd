@echo off
setlocal ENABLEDELAYEDEXPANSION

REM ==== Output dir ====
set "OUT=reports\locust"
if not exist "%OUT%" mkdir "%OUT%"

REM ==== Build Windows-safe timestamp YYYYMMDD-HHMMSScc ====
set "DATESTAMP=%DATE:~-4%%DATE:~4,2%%DATE:~7,2%"
set "T=%TIME%"
if "%T:~0,1%"==" " set "T=0%T:~1%"
set "T=%T::=%"
set "T=%T:.=%"
set "STAMP=%DATESTAMP%-%T%"

set "CSV_BASE=%OUT%\locust-browse-%STAMP%"

echo Running Locust headless...
echo  users=10, ramp=60s (r=0.1667), duration=210s
echo  csv base: %CSV_BASE%
echo.

REM ==== 10 users, ramp 60s, run 210s; full CSV history ====
py -3.11 -m locust -f locustfile_browse.py --headless -u 10 -r 0.1667 --run-time 210s ^
  --csv="%CSV_BASE%" --csv-full-history

if errorlevel 1 (
  echo [ERROR] Locust exited with code %ERRORLEVEL%
  exit /b %ERRORLEVEL%
)

echo.
echo Latest CSVs:
dir /b /od "%OUT%\*.csv"
endlocal
