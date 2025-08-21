# 📊 Perf Tool Browse Scenario (Windows Bundle)

This bundle provides a ready-to-run **browse pages scenario** hitting [https://gatling.io](https://gatling.io) with 4 tools: Gatling, k6, JMeter, Locust.

---

## ▶️ How to Run (from this bundle folder)

### K6 (HTML report)
```powershell
./run_k6_browse.ps1
```
- Produces JSON and **HTML** under `reports/k6/` and auto-opens the HTML.
- If PowerShell blocks npm scripts, either run `npm.cmd` via the script (already handled) or set:  
  `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

### JMeter (HTML dashboard)
```bat
./run_jmeter_browse.cmd
```
- Produces `reports/jmeter/browse-<timestamp>/index.html` and auto-opens it.
- Edit the script if your JMeter path differs.

### Locust (CSV results)
```powershell
./run_locust_browse.ps1
```
- Runs headless for 1 minute, outputs CSV in `reports/locust/`.

### Gatling (HTML report)
```powershell
./run_gatling_browse.ps1
```
- Produces HTML under `target/gatling/` and auto-opens it.

---

## 🛠️ Requirements

- **Java 8+** (for Gatling & JMeter)
- **Maven 3.6+** (for Gatling)
- **Python 3.11+ + pip** (`pip install locust`)
- **Node.js + npm** (`winget install OpenJS.NodeJS`)
- **k6** (`winget install k6`)

---

## 🌐 Scenario (common across tools)
1. Open `/` (home)
2. Open `/docs/` (docs)
3. Open `/products/` (products)
4. Open `/community/` (community)

Each user loops with think times and assertions for HTTP 200 responses.
