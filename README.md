# 📊 Performance Testing Tool Shootout (Browse Scenario)

This repository contains a **side-by-side comparison** of four open-source performance testing tools:  
**JMeter, k6, Locust, and Gatling**.  

The target is the public **https://gatling.io** site, using a **browse-style scenario**:  
- Visit **Home** (`/`)  
- Visit **Docs** (`/docs/`)  
- Visit **Products** (`/products/`)  
- Visit **Community** (`/community/`)  

Each tool is scripted to behave similarly: ramping users up, holding load, and ramping down.  
Reports are generated in **HTML or charts** for comparison.

---

## 🛠 Prerequisites

Before running, install the following:

- **Java 17** (for JMeter + Gatling)  
  ```powershell
  winget install EclipseAdoptium.Temurin.17.JDK
JMeter 5.6.3 → extract to C:\tools\jmeter\apache-jmeter-5.6.3\

Maven (for Gatling plugin)

powershell
Copy code
winget install Apache.Maven
Node.js + npm (for k6 HTML reporter)

powershell
Copy code
winget install OpenJS.NodeJS
k6

powershell
Copy code
winget install k6.k6
Python 3.11 + pip (for Locust + reporting)

powershell
Copy code
winget install Python.Python.3.11
pip install locust pandas plotly
▶️ How to Run
From the repo root (perf-tool-browse-chat):

🔵 k6 (browse_k6.js)
powershell
Copy code
.\run_k6_browse.ps1
JSON + HTML report under .\reports\k6\

Uses npm for HTML conversion (unblock scripts if needed):

powershell
Copy code
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
🟢 JMeter (browse_jmeter.jmx)
powershell
Copy code
powershell -ExecutionPolicy Bypass -File .\run_jmeter_browse.ps1
Dashboard report under .\reports\jmeter\<timestamp>\dashboard\index.html

🟡 Locust (browse_locust.py)
powershell
Copy code
.\run_locust_browse.cmd
.\run_locust_report.ps1   # generates HTML summary with Plotly
CSV + HTML report under .\reports\locust\

🔴 Gatling (BrowseSimulation.java)
From Gatling project root:

powershell
Copy code
cd C:\tools\gatling\gatling-maven-plugin-demo-java-main
mvn -U gatling:test -D"gatling.simulationClass=example.BrowseSimulation"
HTML report under target/gatling/browsesimulation-<timestamp>/index.html

⚠️ Notes on Results
Redirect Handling:

JMeter, k6, Locust → follow redirects automatically.

Gatling → requires explicit .check(status().in(200, 301, 302, 303, 307, 308, 304)).

CDN & WAF:

High request rates may trigger HTTP 403 (Forbidden) or 429 (Too Many Requests).

These errors are expected since gatling.io is behind Cloudflare/CDN and likely a WAF.

Tests demonstrate tool behavior, not site stability.

📑 Results & Reports
Each run generates timestamped reports under ./reports/:

reports/k6/

reports/jmeter/

reports/locust/

gatling-maven-plugin-demo-java-main/target/gatling/

Place screenshots of each report into docs/screenshots/ (placeholders included).

📊 Comparison Table
Criterion	JMeter 🟢	k6 🔵	Locust 🟡	Gatling 🔴
Ease of Setup	Medium	Easy	Easy	Harder (Maven/Java)
Accuracy of Results	Good	Very Good	Good	Very Good
Ease of Running	Medium	Easy	Easy	Medium
Report Usefulness	Excellent	Good (needs extra lib for HTML)	Medium (CSV/Plotly add-on)	Excellent
Paid Version Options	JMeter Pro/BlazeMeter	Grafana Cloud k6	None	Gatling Enterprise
Community Support	Strong	Growing Fast	Medium	Strong
Examples & Docs	Extensive	Many	Many	Good

📌 Final Recommendation
For ease + modern workflow: start with k6.

For detailed HTML dashboards: use JMeter or Gatling.

For Python ecosystems: Locust is lightweight and scriptable.

For enterprise support: consider BlazeMeter (JMeter), k6 Cloud, or Gatling Enterprise.

👉 Best balanced option for most users: k6 (simplicity + modern tooling)
👉 Best for legacy/enterprise integration: JMeter or Gatling

