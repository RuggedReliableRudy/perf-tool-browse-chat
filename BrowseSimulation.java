// Drop this file into your Gatling Maven demo at: src/test/java/example/BrowseSimulation.java
package example;

import static io.gatling.javaapi.core.CoreDsl.*;
import static io.gatling.javaapi.http.HttpDsl.*;

import io.gatling.javaapi.core.*;
import io.gatling.javaapi.http.*;

public class BrowseSimulation extends Simulation {

  private static final int vu = Integer.getInteger("vu", 10);

  private static final HttpProtocolBuilder httpProtocol =
      http
        .baseUrl("https://www.gatling.io")
        .userAgentHeader("gatling-browse/1.0")
        .acceptHeader("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8")
        .acceptEncodingHeader("gzip, deflate, br")
        .acceptLanguageHeader("en-US,en;q=0.9")
        .inferHtmlResources()
        .disableCaching()
        .silentResources();

  private static final CheckBuilder.HttpCheck statusOk =
      status().in(200, 201, 202, 203, 204, 301, 302, 303, 307, 308, 304);

  private static final ChainBuilder browse =
      exec(http("home").get("/").check(statusOk))
     .pause(1)
      .exec(http("platform").get("/platform").check(statusOk))
     .pause(1)
      .exec(http("docs").get("https://docs.gatling.io/").check(statusOk))
     .pause(1)
      .exec(http("community").get("https://community.gatling.io/").check(statusOk));

  private static final ScenarioBuilder scn = scenario("Browse").exec(browse);

  {
    setUp(
      scn.injectOpen(
        rampConcurrentUsers(0).to(vu).during(30),
        constantConcurrentUsers(vu).during(150),
        rampConcurrentUsers(vu).to(0).during(30)
      )
    ).protocols(httpProtocol)
     .assertions(global().failedRequests().percent().lt(5.0));
  }
}
