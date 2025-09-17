# Performance Browse Scenario — Synced (k6 • JMeter • Locust • Gatling)

**Root folder:** `C:\Users\rudyr\Downloads\perf-tool-chat`

Targets (aligned to new site):
- Home: `https://www.gatling.io/`
- Platform: `https://www.gatling.io/platform`
- Docs: `https://docs.gatling.io/`
- Community: `https://community.gatling.io/`

Unified load profile:
- 30s ramp → 10 VUs, 150s hold @10, 30s ramp-down → 0 (total 3m30s)
- Treat as OK: 200–204, 301, 302, 303, 307, 308, 304
- Disable cache via headers
- Error-rate threshold: < 5%

## Run from PowerShell
```powershell
cd C:\Users\rudyr\Downloads\perf-tool-chat
```

### k6
```powershell
.\run_k6_browse.ps1
```
Outputs JSON under `reports\k6\`.

### JMeter (5.6.3)
```powershell
powershell -ExecutionPolicy Bypass -File .\run_jmeter_browse.ps1 -JMeterBin "C:\tools\jmeter\apache-jmeter-5.6.3\bin" -Plan ".\browse_jmeter.jmx"
```
Dashboard: `reports\jmeter\browse-<ts>\dashboard\index.html`

### Locust (Python 3.11)
```powershell
.\run_locust_browse.ps1
```
HTML report: `reports\locust\browse-report.html`

### Gatling (Java via Maven)
Copy the sim file:
```
From: C:\Users\rudyr\Downloads\perf-tool-chat\BrowseSimulation.java
To:   C:\tools\gatling\gatling-maven-plugin-demo-java-main\src\test\java\example\BrowseSimulation.java
```
Run:
```powershell
cd C:\tools\gatling\gatling-maven-plugin-demo-java-main
mvn -U gatling:test -D"gatling.simulationClass=example.BrowseSimulation" -Dvu=10
```
Report: `target\gatling\browsesimulation-<ts>\index.html`
