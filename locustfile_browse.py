from locust import HttpUser, task, between
import random
import time

BROWSER_HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
    "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
    "Accept-Language": "en-US,en;q=0.9",
    "Cache-Control": "no-cache",
    "Pragma": "no-cache",
}

BASE = "https://gatling.io"

class WebBrowseUser(HttpUser):
    host = BASE
    wait_time = between(1.5, 3.0)  # slightly slower pacing to avoid 429s

    def on_start(self):
        self.iter_count = 0
        with self.client.get("/", headers=BROWSER_HEADERS, name="GET /", catch_response=True) as r:
            if r.status_code != 200:
                r.failure(f"Expected 200, got {r.status_code}")

    @task
    def browse(self):
        self.iter_count += 1

        # Home
        with self.client.get("/", headers=BROWSER_HEADERS, name="GET /", catch_response=True) as r:
            if r.status_code != 200:
                r.failure(f"Expected 200, got {r.status_code}")

        # Docs
        with self.client.get("/docs/", headers=BROWSER_HEADERS, name="GET /docs/", catch_response=True) as r:
            if r.status_code != 200:
                r.failure(f"Expected 200, got {r.status_code}")

        # Products (PLURAL)
        with self.client.get("/products/", headers=BROWSER_HEADERS, name="GET /products/", catch_response=True) as r:
            if r.status_code != 200:
                r.failure(f"Expected 200, got {r.status_code}")

        # Community — lighten load: only every 3rd iteration per user
        if self.iter_count % 3 == 0:
            with self.client.get("/community/", headers=BROWSER_HEADERS, name="GET /community/", catch_response=True) as r:
                if r.status_code == 429:
                    # brief backoff and one retry
                    time.sleep(2)
                    r2 = self.client.get("/community/", headers=BROWSER_HEADERS, name="GET /community/", catch_response=True)
                    if r2.status_code != 200:
                        r2.failure(f"Expected 200 after retry, got {r2.status_code}")
                elif r.status_code != 200:
                    r.failure(f"Expected 200, got {r.status_code}")
