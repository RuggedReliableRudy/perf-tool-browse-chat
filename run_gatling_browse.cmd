@echo off
setlocal
REM Update this path if your Gatling Maven demo project is elsewhere
cd /d C:\tools\gatling\gatling-maven-plugin-demo-java-main

REM Copy the simulation into the project (overwrites existing if present)
copy /Y "%~dp0BrowseSimulation.java" "src\test\java\example\BrowseSimulation.java"

REM Run the simulation
mvn -U gatling:test -Dgatling.simulationClass=example.BrowseSimulation -Dvus=20 -Dduration=60

echo Reports are under target\gatling
pause
