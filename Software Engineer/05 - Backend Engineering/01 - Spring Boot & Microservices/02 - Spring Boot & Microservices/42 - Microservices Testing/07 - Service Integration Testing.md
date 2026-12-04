# Service Integration Testing

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-service-integration-testing

*Service integration testing checks that two or more real independently deployable services actually work correctly when they call each other.*

![An order service making a real network call to an inventory service leading to stock being updated](../images/spring-boot-microservices-a-to-z-service-integration-testing/1788695310958-890867935.png)

---

## 1. What is Service Integration Testing?

It goes one level broader than the integration testing covered earlier in this module which focused on components inside a single service.

Here the actual network boundary between two separate microservices is part of what gets tested.

A test might start two real Spring Boot applications and let one call the other over real HTTP or messaging.

This sits between contract testing already covered and full end to end testing which comes later in this module.

> 💡 **Definition**
> 
> Service integration testing verifies that two or more independently deployed services correctly communicate with each other over a real network boundary.

---

## 2. Why Service Integration Testing Matters

A microservices system can have every individual service pass its own tests and still fail once real network calls between services are involved.

Timeouts serialization mismatches and network level failures only show up once services actually talk to each other for real.

### What Service Integration Testing Provides

- Verification of real network communication between two services
- Detection of serialization mismatches that unit level mocks would hide
- Confidence in timeout and retry behavior under real conditions
- A realistic middle ground between single service tests and full end to end tests

---

## 3. Analogy: A Hospital Department Handoff

Think of service integration testing like checking that reception the lab and the pharmacy actually hand a patient off correctly to each other.

> 💡 **Analogy**
> 
> Each department in a hospital can run its own internal checklist perfectly on its own. None of that guarantees a patient's paperwork actually survives the walk from reception to the lab and then to the pharmacy. A hospital tests that exact handoff by tracking one real patient through every real department in sequence. Service integration testing does the same thing for two or more real services communicating across a real boundary.

![Reception handing off to the lab and then to the pharmacy leading to the patient handoff being complete](../images/spring-boot-microservices-a-to-z-service-integration-testing/1788695311542-649097228.png)

---

## 4. Core Concepts

### 4.1 Real Network Calls

Unlike a mocked unit test service integration testing lets an actual HTTP client hit an actual running server.

### 4.2 Test Environments

Services under test typically run in a dedicated environment or as local processes rather than in production.

### 4.3 Timeout and Retry Behavior

Because a real network hop is involved timeout configuration and retry logic can actually be exercised realistically.

### 4.4 Data Consistency Across Services

A test can confirm that a change in one service such as an order becomes visible to another service such as inventory within an expected window.

---

## 5. How It Works

A typical service integration test coordinates two or more real running applications.

1. Two or more services are started as real running processes or containers
2. One service issues a real call to another over HTTP or a message broker
3. The test waits for the expected effect to actually happen on the receiving side
4. Assertions check the real resulting state rather than a mocked response
5. Every started service is torn down once the test finishes

---

## 6. Architecture & Components

- Two or more real running Spring Boot applications
- A real network or container network connecting them
- Testcontainers or docker compose commonly used to start every dependency together
- Polling or async assertion utilities for waiting on eventual effects

| Aspect | Service Integration Testing | Contract Testing |
|---|---|---|
| Both services actually running | Yes | No |
| Detects real network issues | Yes | No |
| Speed | Slower due to real startup | Fast since each side runs independently |

---

## 7. Setup & Configuration

A docker compose file is a common way to start every dependent service together for this kind of test.

**yaml**

```yaml
services:
  order-service:
    image: order-service:test
    ports:
      - "8081:8080"
  inventory-service:
    image: inventory-service:test
    ports:
      - "8082:8080"
```

Both services start together and can reach each other over the shared docker network by service name.

---

## 8. Basic Implementation

A test confirms that placing an order actually reduces stock in the real inventory service.

**java**

```java
@Test
void placingOrderReducesInventory() {
    orderClient.placeOrder(new OrderRequest("SKU-100", 2));

    await().atMost(Duration.ofSeconds(5)).untilAsserted(() -> {
        StockResponse stock = inventoryClient.getStock("SKU-100");
        assertEquals(8, stock.getQuantity());
    });
}
```

The await block handles the fact that the inventory update might take a short moment to actually happen across the real network.

---

## 9. Advanced Concepts

### 9.1 Eventual Consistency

When services communicate asynchronously through a message broker a test needs to poll for an expected outcome rather than asserting immediately.

### 9.2 Isolating Test Data

Each test run should use unique identifiers so parallel test runs never collide on shared state between services.

---

## 10. Practical / Real-World Usage

A checkout flow spans the order service the inventory service and the payment service together.

1. All three real services start together in a test environment
2. A test places a real order through the order service
3. The test confirms inventory actually decreases and a payment record actually appears
4. Any missing effect points at a real integration gap between two specific services

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| A call between services times out | One service was not fully ready when the test started | Add a proper readiness check before running the test |
| Test is flaky across runs | Test data collides between parallel runs | Use unique identifiers per test run |
| Expected effect never appears | The async operation completes later than the test waits for | Increase the wait window or poll for the exact condition |

> **Note**
> 
> A service integration test that never fails might just be waiting long enough to hide a real timing problem.

---

## 12. Testing Performance & Security

### Testing

Focus each test on one realistic cross service scenario rather than the entire system at once.

### Performance

Keep the number of real services started per test as small as possible to avoid an unnecessarily slow suite.

### Security

Use test specific credentials and isolated test environments rather than pointing at shared production systems.

---

## 13. Best Practices

- Start only the services genuinely needed for a given scenario
- Use readiness checks before sending the first real request
- Poll for eventual effects instead of asserting immediately
- Isolate test data with unique identifiers per run
- Tear down every started service after the test finishes

### Key Takeaway

1. Service integration testing verifies real communication between independently deployed services
2. It exercises real network calls timeouts and retries that mocks cannot reveal
3. Testcontainers and docker compose commonly start every dependency together for this purpose
4. This sits between contract testing and the full end to end testing covered later in this module

