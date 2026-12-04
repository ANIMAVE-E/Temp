# End-to-End Testing

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-end-to-end-testing

*End to end testing verifies an entire real user journey across every service involved from start to finish.*

![A gateway leading through an order service and an inventory service into a payment service leading to the journey being confirmed](../images/spring-boot-microservices-a-to-z-end-to-end-testing/1788695323472-828269101.png)

---

## 1. What is End-to-End Testing?

It sits at the very top of the testing scope covered throughout this module.

Every earlier topic in this module such as unit integration contract and service integration testing narrows in on one specific slice.

End to end testing instead follows one complete realistic scenario through the whole system exactly as a real user would experience it.

It typically runs against a fully deployed environment with every real service and real infrastructure involved.

> 💡 **Definition**
> 
> End to end testing is an automated test that verifies a complete real user journey across every involved service from start to finish.

---

## 2. Why End-to-End Testing Matters

Every individual service and every individual integration point can pass its own tests while the full user journey still breaks somewhere in between.

End to end testing is the only layer that actually proves the whole system genuinely works together for a real scenario.

### What End to End Testing Provides

- Confidence that a complete real user journey actually succeeds
- Detection of gaps that no single service level test could catch alone
- A final safety net before a release reaches real users
- A realistic view of overall system behavior under production like conditions

---

## 3. Analogy: A Full Dress Rehearsal From Curtain to Curtain

Think of end to end testing like running an entire play from curtain to curtain instead of rehearsing scenes one at a time.

> 💡 **Analogy**
> 
> A theater company can rehearse every individual scene perfectly on its own with actors set changes and lighting all separately confirmed. None of that guarantees the transitions between scenes actually flow correctly during a real full performance. A full dress rehearsal runs the entire play from the opening curtain to the closing curtain exactly as the audience will experience it. End to end testing plays that exact same role for a software system. It runs one complete realistic journey through every real part of the system together.

![An opening curtain leading through every scene in order to a closing curtain leading to the full performance being verified](../images/spring-boot-microservices-a-to-z-end-to-end-testing/1788695324210-108849007.png)

---

## 4. Core Concepts

### 4.1 Realistic Environments

End to end tests typically run against a dedicated staging environment or a fully composed set of containers resembling production closely.

### 4.2 User Journey Scripts

A test script follows one coherent scenario such as browsing a catalog placing an order and receiving a confirmation.

### 4.3 Test Data Management

Because many real services and a real database are involved careful setup and cleanup of test data becomes essential.

### 4.4 Tooling

RestAssured Selenium or a browser automation tool are common choices depending on whether the journey is tested through an API or through the real user interface screens.

---

## 5. How It Works

An end to end test walks through a realistic scenario against a fully assembled system.

1. A full environment with every real service and real infrastructure is started
2. Known test data is seeded to represent a realistic starting state
3. The test drives one complete user journey through real API calls or a real user interface
4. Each step is verified before moving to the next step in the journey
5. The full environment is torn down or reset once the journey completes

---

## 6. Architecture & Components

- Every real service involved in the journey running together
- A realistic shared database and message broker matching production closely
- A test orchestration tool driving the scenario step by step
- Cleanup routines resetting shared state between test runs

| Aspect | Service Integration Testing | End to End Testing |
|---|---|---|
| Number of services involved | Two or a small handful | Every service in the journey |
| Scope | One boundary between services | A complete user journey |
| Typical frequency | Every build | Before a release or on a schedule |

---

## 7. Setup & Configuration

A docker compose file or a dedicated staging deployment typically brings up the full set of services needed for the journey.

**yaml**

```yaml
services:
  gateway:
    image: api-gateway:test
  order-service:
    image: order-service:test
  inventory-service:
    image: inventory-service:test
  payment-service:
    image: payment-service:test
```

Every service under test runs together on a shared network exactly as it would in a real deployment.

---

## 8. Basic Implementation

A test drives a complete checkout journey through the real API gateway.

**java**

```java
@Test
void completesFullCheckoutJourney() {
    given()
        .baseUri(gatewayBaseUrl)
        .body(new OrderRequest("SKU-100", 1))
        .post("/orders")
    .then()
        .statusCode(201);

    await().atMost(Duration.ofSeconds(10)).untilAsserted(() -> {
        given()
            .baseUri(gatewayBaseUrl)
            .get("/orders/latest")
        .then()
            .body("status", equalTo("CONFIRMED"));
    });
}
```

The single test walks the request through the gateway the order service the inventory service and the payment service together before checking the final confirmed status.

---

## 9. Advanced Concepts

### 9.1 Flaky Test Management

End to end tests naturally involve more moving parts than any other layer in this module so flaky failures need careful investigation rather than blind retries.

### 9.2 Keeping the Suite Small

Because end to end tests are slow and expensive to run only the most critical user journeys should actually be covered at this layer.

---

## 10. Practical / Real-World Usage

A retail platform team wants confidence their most valuable customer journey never silently breaks before a release.

1. A small suite of end to end tests covers browsing adding to cart and completing checkout
2. The suite runs against a full staging environment before every release
3. Any failure blocks the release until the root cause is found and fixed
4. The team keeps this suite intentionally small since every earlier layer in this module already covers narrower scenarios

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| A test fails intermittently | Timing between multiple real services is not properly awaited | Poll for the expected state rather than asserting immediately |
| The full suite takes far too long to run | Too many scenarios are covered at this expensive layer | Move narrower scenarios back down to a faster layer covered earlier in this module |
| Test data from a previous run causes unexpected failures | Shared state was never cleaned up between runs | Reset or isolate test data before every run |

> **Note**
> 
> Keep the end to end suite intentionally small since every scenario it covers is the slowest and most expensive kind of test in this entire module.

---

## 12. Testing Performance & Security

### Testing

Cover only the most critical user journeys at this layer and rely on faster earlier layers for everything that follows.

### Performance

Run the full suite on a schedule or before a release rather than on every single commit given how long it takes.

### Security

Use realistic but fully synthetic test accounts and data rather than any real customer information.

---

## 13. Best Practices

- Reserve end to end tests for the most critical user journeys
- Poll for eventual state across multiple real services rather than asserting immediately
- Clean up or isolate test data between runs
- Run this expensive suite on a schedule rather than on every commit
- Push narrower scenarios back down to the faster layers covered earlier in this module

### Key Takeaway

1. End to end testing verifies a complete real user journey across every involved service
2. It sits above every narrower testing layer covered earlier in this module
3. Because it is slow and expensive only the most critical journeys deserve coverage here
4. The remaining topics in this module cover specific system qualities such as failure and resilience

