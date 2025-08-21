from locust import HttpUser, task, between

class BrowseUser(HttpUser):
    host = "https://gatling.io"
    wait_time = between(1, 3)

    @task
    def browse(self):
        self.client.get("/", name="GET /")
        self.client.get("/docs/", name="GET /docs/")
        self.client.get("/product/", name="GET /product/")
        self.client.get("/community/", name="GET /community/")
