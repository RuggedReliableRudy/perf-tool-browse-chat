# locust_report.py
# Build a static HTML report from the latest Locust CSVs in .\reports\locust\
# Requirements: pandas, plotly

import glob
import os
import sys
import webbrowser
from datetime import datetime

import pandas as pd

# ---- Helpers ----

def latest_base(prefix_path: str) -> str:
    """
    Find the most recent CSV "base" path like:
      reports/locust/locust-browse-YYYYMMDD-HHMMSSff_stats.csv
    Return the base without the trailing suffix, e.g. ".../locust-browse-YYYYMMDD-HHMMSSff"
    """
    # look for any *_stats.csv and pick the newest by mtime
    candidates = glob.glob(os.path.join(prefix_path, "*_stats.csv"))
    if not candidates:
        raise FileNotFoundError(f"No *_stats.csv files found under: {prefix_path}")

    newest = max(candidates, key=os.path.getmtime)
    base = newest[:-len("_stats.csv")]
    return base


def read_csv_safe(path: str) -> pd.DataFrame | None:
    if not os.path.exists(path):
        return None
    try:
        return pd.read_csv(path)
    except Exception as e:
        print(f"[WARN] Failed to read {path}: {e}")
        return None


def col(df: pd.DataFrame, choices: list[str], default=None):
    """
    Return the first matching column from 'choices' present in df, else default.
    Example: col(df, ["Requests/s","Requests/s "], "reqs_per_s")
    """
    for c in choices:
        if c in df.columns:
            return c
    return default


def fmt_int(x):
    try:
        return f"{int(x):,}"
    except Exception:
        return x


def fmt_pct(x):
    try:
        return f"{float(x)*100:.2f}%"
    except Exception:
        return x


def ensure_pkgs():
    try:
        import plotly  # noqa
        from plotly import express as px  # noqa
    except ImportError:
        print("[INFO] Installing required packages: pandas, plotly")
        os.system(f"{sys.executable} -m pip install --quiet pandas plotly")
    # re-import
    import plotly  # noqa
    from plotly import express as px  # noqa
    return px


# ---- Main ----

def main():
    out_root = os.path.join(".", "reports", "locust")
    os.makedirs(out_root, exist_ok=True)

    try:
        base = latest_base(out_root)
    except FileNotFoundError as e:
        print(f"[ERROR] {e}")
        sys.exit(1)

    stats_csv      = base + "_stats.csv"
    history_csv    = base + "_stats_history.csv"
    failures_csv   = base + "_failures.csv"
    exceptions_csv = base + "_exceptions.csv"

    print("[INFO] Using CSV base:", base)
    print("       stats     :", stats_csv)
    print("       history   :", history_csv)
    print("       failures  :", failures_csv)
    print("       exceptions:", exceptions_csv)

    stats_df      = read_csv_safe(stats_csv)
    history_df    = read_csv_safe(history_csv)
    failures_df   = read_csv_safe(failures_csv)
    exceptions_df = read_csv_safe(exceptions_csv)

    if stats_df is None or stats_df.empty:
        print("[ERROR] Stats CSV is missing or empty.")
        sys.exit(2)

    # Clean out Aggregated row for per-endpoint charts but keep a copy
    agg_row = None
    if "Name" in stats_df.columns:
        agg_row = stats_df[stats_df["Name"] == "Aggregated"]
        per_ep = stats_df[stats_df["Name"] != "Aggregated"].copy()
    else:
        per_ep = stats_df.copy()  # unknown schema but we'll try

    # Flexible column mapping
    name_col     = col(per_ep, ["Name"], "Name")
    reqs_col     = col(per_ep, ["Requests", "Request Count", "Requests "], None)
    fails_col    = col(per_ep, ["Failures", "Failure Count", "Failures "], None)
    avg_col      = col(per_ep, ["Average Response Time","Average response time","Average Response Time "], None)
    med_col      = col(per_ep, ["Median Response Time","Median response time","Median Response Time "], None)
    p95_col      = col(per_ep, ["95%", "95%ile", "95% "], None)
    rps_col      = col(per_ep, ["Requests/s","Requests/s "], None)
    fail_ratecol = col(per_ep, ["Failure %","Failure Rate","Failure Rate "], None)

    # Install/Import plotly
    px = ensure_pkgs()
    import plotly.graph_objects as go

    # ---- Build figures ----

    figs = []

    # Summary cards (Aggregated)
    summary_html = ""
    if agg_row is not None and not agg_row.empty:
        ar = agg_row.iloc[0]
        total_reqs = fmt_int(ar.get("Requests", ar.get("Request Count", "")))
        total_fails = fmt_int(ar.get("Failures", ar.get("Failure Count", "")))
        fail_pct_val = None
        for cand in ["Failure %","Failure Rate"]:
            if cand in agg_row.columns:
                try:
                    fail_pct_val = float(ar[cand])
                    # Some Locust versions log failure % as float 0-100, others 0-1
                    if fail_pct_val <= 1.0:
                        fail_pct = f"{fail_pct_val*100:.2f}%"
                    else:
                        fail_pct = f"{fail_pct_val:.2f}%"
                    break
                except Exception:
                    pass
        if fail_pct_val is None:
            fail_pct = "n/a"

        avg_rt = ar.get("Average Response Time", ar.get("Average response time",""))
        p95_rt = ar.get("95%", "")

        summary_html = f"""
        <div style="display:flex;gap:16px;flex-wrap:wrap">
          <div style="padding:12px 16px;border:1px solid #ddd;border-radius:10px;min-width:220px">
            <div style="font-size:12px;color:#666">Total Requests</div>
            <div style="font-size:22px;font-weight:600">{total_reqs}</div>
          </div>
          <div style="padding:12px 16px;border:1px solid #ddd;border-radius:10px;min-width:220px">
            <div style="font-size:12px;color:#666">Total Failures</div>
            <div style="font-size:22px;font-weight:600">{total_fails} <span style="font-size:12px;color:#999">({fail_pct})</span></div>
          </div>
          <div style="padding:12px 16px;border:1px solid #ddd;border-radius:10px;min-width:220px">
            <div style="font-size:12px;color:#666">Avg Response Time (ms)</div>
            <div style="font-size:22px;font-weight:600">{avg_rt}</div>
          </div>
          <div style="padding:12px 16px;border:1px solid #ddd;border-radius:10px;min-width:220px">
            <div style="font-size:12px;color:#666">p95 (ms)</div>
            <div style="font-size:22px;font-weight:600">{p95_rt}</div>
          </div>
        </div>
        """

    # Per-endpoint Average Response Time
    if name_col and avg_col and name_col in per_ep.columns and avg_col in per_ep.columns:
        fig = px.bar(
            per_ep.sort_values(avg_col, ascending=False),
            x=name_col, y=avg_col,
            title="Average Response Time by Endpoint (ms)"
        )
        figs.append(fig)

    # Per-endpoint Requests & Failures (stacked)
    if reqs_col and fails_col and reqs_col in per_ep.columns and fails_col in per_ep.columns:
        fig = go.Figure()
        fig.add_bar(x=per_ep[name_col], y=per_ep[reqs_col], name="Requests")
        fig.add_bar(x=per_ep[name_col], y=per_ep[fails_col], name="Failures")
        fig.update_layout(title="Requests vs Failures per Endpoint", barmode="stack")
        figs.append(fig)

    # Per-endpoint p95
    if p95_col and p95_col in per_ep.columns:
        fig = px.bar(
            per_ep.sort_values(p95_col, ascending=False),
            x=name_col, y=p95_col,
            title="p95 Response Time by Endpoint (ms)"
        )
        figs.append(fig)

    # RPS over time (history)
    if history_df is not None and not history_df.empty:
        # try flexible columns
        ts_col = col(history_df, ["Timestamp","timestamp","Time"])
        rps_col_hist = col(history_df, ["Requests/s","requests/s","Requests/s "])
        failps_col_hist = col(history_df, ["Failures/s","failures/s","Failures/s "])

        if ts_col:
            # Coerce Timestamp to datetime if needed
            try:
                history_df[ts_col] = pd.to_datetime(history_df[ts_col])
            except Exception:
                pass

            if rps_col_hist and rps_col_hist in history_df.columns:
                fig = px.line(history_df, x=ts_col, y=rps_col_hist, title="Requests per second over time")
                figs.append(fig)

            if failps_col_hist and failps_col_hist in history_df.columns:
                fig = px.line(history_df, x=ts_col, y=failps_col_hist, title="Failures per second over time")
                figs.append(fig)

    # Failures table (top errors)
    failures_table_html = ""
    if failures_df is not None and not failures_df.empty:
        # Keep the top 10 by occurrences if column exists
        occ_col = col(failures_df, ["# occurrences","Occurrences","occurrences"], None)
        if occ_col:
            failures_df = failures_df.sort_values(occ_col, ascending=False)
        failures_table_html = (
            "<h3>Top Failures</h3>"
            + failures_df.head(10).to_html(index=False, escape=False)
        )

    # Exceptions table
    exceptions_table_html = ""
    if exceptions_df is not None and not exceptions_df.empty:
        exceptions_table_html = (
            "<h3>Exceptions</h3>"
            + exceptions_df.head(10).to_html(index=False, escape=False)
        )

    # ---- Compose HTML ----
    from plotly.offline import plot as plot_offline
    ts = datetime.now().strftime("%Y%m%d-%H%M%S")
    out_html = os.path.join(out_root, f"locust-report-{ts}.html")

    html_parts = []
    html_parts.append("""
<!DOCTYPE html>
<html lang="en"><head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Locust Report</title>
<style>
 body { font-family: system-ui, -apple-system, Segoe UI, Roboto, Helvetica, Arial, sans-serif; margin: 24px; }
 h1 { margin: 0 0 8px 0; }
 .sub { color:#666; margin-bottom: 24px; }
 .card { border:1px solid #ddd; border-radius:10px; padding:16px; margin:16px 0; }
 table { border-collapse: collapse; }
 th, td { padding: 6px 10px; border:1px solid #eee; }
</style>
</head><body>
<h1>Locust Report</h1>
<div class="sub">Source base: """ + os.path.basename(base) + """</div>
""")

    if summary_html:
        html_parts.append('<div class="card">')
        html_parts.append(summary_html)
        html_parts.append('</div>')

    for fig in figs:
        html_parts.append('<div class="card">')
        # include plotlyjs CDN once is fine; offline handles it
        html_parts.append(plot_offline(fig, include_plotlyjs='cdn', output_type='div'))
        html_parts.append('</div>')

    if failures_table_html:
        html_parts.append('<div class="card">')
        html_parts.append(failures_table_html)
        html_parts.append('</div>')

    if exceptions_table_html:
        html_parts.append('<div class="card">')
        html_parts.append(exceptions_table_html)
        html_parts.append('</div>')

    html_parts.append("</body></html>")

    with open(out_html, "w", encoding="utf-8") as f:
        f.write("".join(html_parts))

    print("[OK] HTML report written to:", out_html)
    try:
        webbrowser.open("file://" + os.path.abspath(out_html))
    except Exception:
        pass


if __name__ == "__main__":
    main()
