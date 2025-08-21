<<<<<<< HEAD
# 📊 Perf Tool Browse Scenario (Windows Bundle)

This bundle provides a ready-to-run **browse pages scenario** hitting [https://gatling.io](https://gatling.io) with 4 tools: Gatling, k6, JMeter, Locust.
=======
# 📘 README – Performance Tool Browse Scenario (Windows)

This bundle includes **K6**, **JMeter**, **Locust**, and **Gatling** scripts for running the same “Browse Pages” scenario against **https://gatling.io**.  
Each tool produces results you can compare side by side.

**Scenario (per iteration):** Home → Docs → Product → Community (with small pauses).

---

## 🛠️ Prerequisites

- **Java 17 (Temurin JDK)** – for JMeter & Gatling  
  ```powershell
  winget install -e --id EclipseAdoptium.Temurin.17.JDK
  java -version
  ```

- **Apache Maven** – for Gatling  
  ```powershell
  choco install maven -y   # or install manually from maven.apache.org
  mvn -version
  ```

- **Python 3.11 + Locust** – for Locust  
  ```powershell
  winget install -e --id Python.Python.3.11
  py -3.11 -m pip install --upgrade pip
  py -3.11 -m pip install locust
  ```

- **Node.js + npm** – for converting K6 JSON → HTML  
  ```powershell
  winget install OpenJS.NodeJS.LTS
  node -v
  npm -v
  ```

- **K6**  
  ```powershell
  winget install -e --id Grafana.k6
  k6 version
  ```

- **JMeter** (unzipped to `C:\tools\jmeter`)  
  Download from https://jmeter.apache.org/download_jmeter.cgi and unzip. Ensure you can run:  
  ```powershell
  C:	ools\jmeterin\jmeter --version
  ```

- **Gatling Maven demo project** at:  
  `C:\tools\gatling\gatling-maven-plugin-demo-java-main`  
  (Download ZIP from https://github.com/gatling/gatling-maven-plugin-demo-java and unzip there.)  
  Copy `BrowseSimulation.java` from this bundle into:  
  `C:\tools\gatling\gatling-maven-plugin-demo-java-main\src\test\java\example\BrowseSimulation.java`
>>>>>>> 5dce7688e5ce20827af3cd4141a8fbb8e95e2fe7

---

## ▶️ How to Run (from this bundle folder)

### K6 (HTML report)
```powershell
<<<<<<< HEAD
./run_k6_browse.ps1
```
- Produces JSON and **HTML** under `reports/k6/` and auto-opens the HTML.
=======
.un_k6_browse.ps1
```
- Produces JSON and **HTML** under `.eports\k6\` and auto-opens the HTML.
>>>>>>> 5dce7688e5ce20827af3cd4141a8fbb8e95e2fe7
- If PowerShell blocks npm scripts, either run `npm.cmd` via the script (already handled) or set:  
  `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

### JMeter (HTML dashboard)
```bat
<<<<<<< HEAD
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
=======
.un_jmeter_browse.cmd
```
- Produces `.eports\jmeterrowse-<timestamp>\index.html` and auto-opens it.
- Edit the script if your JMeter path differs.

### Locust (CSV results)
```bat
.un_locust_browse.cmd
```
- Produces CSVs prefixed with `.eports\locust\locust-browse-<timestamp>`.

### Gatling (HTML report via Maven)
```bat
.un_gatling_browse.cmd
```
- Runs in your Maven demo project at `C:	ools\gatling\gatling-maven-plugin-demo-java-main`.
- Report: `...	arget\gatlingrowsesimulation-<timestamp>\index.html`
- Adjust the path inside the script if your project lives elsewhere.

---

## 📊 What to record for comparison

- **Requests/sec (avg)**
- **Latency p95 (ms)**
- **Error rate (% / count)**
- Optional: loader **CPU%**/**MEM MB** during runs (Task Manager)

If you’re using your `collect_results.ps1`, point it to:
- k6 JSON (from `reports\k6`)
- JMeter `statistics.json` (inside the HTML report folder)
- Gatling `stats.js` / `global_stats.json` (inside `target\gatling\...\js\`)
- Locust CSVs (from `reports\locust`)

Happy testing!
>>>>>>> 5dce7688e5ce20827af3cd4141a8fbb8e95e2fe7
