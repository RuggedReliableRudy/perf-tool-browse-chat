package example;

import static io.gatling.javaapi.core.CoreDsl.*;
import static io.gatling.javaapi.http.HttpDsl.*;

import io.gatling.javaapi.core.*;
import io.gatling.javaapi.http.*;

public class BrowseSimulation extends Simulation {

  private static final int vus = Integer.getInteger("vus", 10);
  private static final int duration = Integer.getInteger("duration", 60);

  private static final HttpProtocolBuilder httpProtocol = http
      .baseUrl("https://gatling.io")
      .header("Cache-Control", "no-cache")
      .header("Pragma", "no-cache")
      .acceptHeader("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8")
      .userAgentHeader("Gatling/PerformanceTest");

  private static final ScenarioBuilder scn = scenario("Browse Pages")
      .exec(http("GET /").get("/").check(status().is(200)))
      .pause(1)
      .exec(http("GET /docs/").get("/docs/").check(status().is(200)))
      .pause(1)
      .exec(http("GET /product/").get("/product/").check(status().is(200)))
      .pause(1)
      .exec(http("GET /community/").get("/community/").check(status().is(200)));

  {
    setUp(
      scn.injectOpen(rampUsers(vus).during(duration))
    ).protocols(httpProtocol)
     .assertions(global().failedRequests().percent().lt(1.0),
                 global().responseTime().percentile3().lt(800));
  }
}
