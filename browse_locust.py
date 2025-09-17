from locust import HttpUser, task, between, events

ALLOWED = {200,201,202,203,204,301,302,303,307,308,304}

class BrowseUser(HttpUser):
    host = "https://www.gatling.io"
    wait_time = between(1, 2)

    @task
    def browse_pages(self):
        pages = [
            ("/", "home"),
            ("/platform", "platform"),
            ("https://docs.gatling.io/", "docs"),
            ("https://community.gatling.io/", "community"),
        ]
        for url, name in pages:
            with self.client.get(
                url,
                name=name,
                headers={
                    "User-Agent": "locust-browse/1.0",
                    "Cache-Control": "no-cache",
                    "Pragma": "no-cache",
                },
                allow_redirects=True,
                catch_response=True,
            ) as r:
                if r.status_code in ALLOWED:
                    r.success()
                else:
                    r.failure(f"Unexpected status {r.status_code} for {name}")

@events.quitting.add_listener
def _(environment, **kwargs):
    if environment.stats.total.fail_ratio > 0.05:
        print("❌ Test failed: Failure ratio > 5%")
        environment.process_exit_code = 1
    else:
        print("✅ Test passed: Failure ratio within threshold")
        environment.process_exit_code = 0
