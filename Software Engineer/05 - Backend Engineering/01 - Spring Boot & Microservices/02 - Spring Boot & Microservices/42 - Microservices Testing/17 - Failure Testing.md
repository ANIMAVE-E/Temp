# Failure Testing

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-failure-testing

*Failure testing deliberately breaks a dependency or a component to confirm the system handles that failure correctly.*

![A working dependency having a failure injected leading to the system reacting and producing a graceful fallback](../images/spring-boot-microservices-a-to-z-failure-testing/1788695324807-681960270.png)

---

## 1. What is Failure Testing?

Instead of only testing the happy path it intentionally simulates crashes timeouts and unavailable dependencies.

This builds naturally on the end to end testing covered earlier in this module by asking what happens when something in that journey actually breaks.

A well designed system should degrade gracefully rather than fail completely when one small part goes down.

Failure testing proves that assumption instead of just hoping it holds up under pressure.

> 💡 **Definition**
> 
> Failure testing is the practice of deliberately introducing a failure such as a crashed dependency or a timeout to verify the system responds correctly.

---

## 2. Why Failure Testing Matters

Real production systems eventually experience a slow database a crashed dependency or a dropped network connection.

A system that has never faced a simulated failure in testing usually handles a real failure poorly the first time it actually happens.

### What Failure Testing Provides

- Confidence that a failing dependency does not take down the entire system
- Verification that timeouts retries and fallbacks actually work as designed
- Early discovery of failure paths that were never actually exercised before
- A realistic rehearsal for how the system behaves under real world conditions

---

## 3. Analogy: A Fire Drill for a Building

Think of failure testing like running a fire drill instead of waiting for a real fire to find out whether the evacuation plan actually works.

> 💡 **Analogy**
> 
> A building manager does not want to discover during an actual fire that an exit door is locked or that an alarm never actually triggers. Running a planned drill deliberately simulates the emergency ahead of time so every real weakness surfaces safely. Everyone practices the evacuation plan under controlled conditions instead of genuine danger. Failure testing plays that exact same role for a software system. It deliberately simulates a real failure so the response plan can be verified before a genuine outage ever happens.

![A drill announced with an alarm triggered leading to the evacuation plan being followed and the building being cleared safely](../images/spring-boot-microservices-a-to-z-failure-testing/1788695325375-194686832.png)

---

## 4. Core Concepts

### 4.1 Fault Injection

Fault injection deliberately introduces a failure such as an exception a delay or a dropped connection into a running system.

### 4.2 Chaos Engineering

Chaos engineering applies fault injection at a larger scale often in a production like environment to uncover weaknesses across an entire distributed system.

### 4.3 Simulating Dependency Failure

WireMock covered earlier in this module can simulate a downstream HTTP dependency returning an error or timing out entirely.

### 4.4 Simulating Infrastructure Failure

Testcontainers can pause or stop a container mid test to simulate a database or broker becoming suddenly unavailable.

---

## 5. How It Works

A typical failure test follows a deliberate sequence of steps.

1. A specific dependency or component is chosen as the target of the failure
2. A tool such as WireMock or Testcontainers introduces the actual failure
3. The system under test continues operating while that failure is active
4. The test checks that a fallback timeout or graceful degradation actually occurs
5. The failure is removed and normal behavior is confirmed to resume

---

## 6. Architecture & Components

- A fault injection tool such as WireMock or a container control mechanism
- The real component or service being deliberately targeted
- Resilience mechanisms such as timeouts retries and circuit breakers under observation
- Monitoring or assertions confirming the correct degraded behavior

| Aspect | Happy Path Testing | Failure Testing |
|---|---|---|
| Goal | Confirm correct behavior under normal conditions | Confirm correct behavior under broken conditions |
| Typical outcome checked | A successful result | A graceful fallback or clear error |
| Common tools | MockMvc RestAssured | WireMock fault simulation Testcontainers container control |

---

## 7. Setup & Configuration

A WireMock stub can simulate a downstream failure directly through its fault configuration.

**java**

```java
stubFor(get("/inventory/SKU-100")
    .willReturn(aResponse().withFault(Fault.CONNECTION_RESET_BY_PEER)));
```

This configuration causes the real HTTP client to experience an actual connection failure exactly as it would against a genuinely broken remote service.

---

## 8. Basic Implementation

A test confirms the order service falls back gracefully when the inventory service is unreachable.

**java**

```java
@Test
void fallsBackWhenInventoryServiceFails() {
    stubFor(get("/inventory/SKU-100")
        .willReturn(aResponse().withFixedDelay(5000)));

    OrderResult result = orderService.placeOrder(new OrderRequest("SKU-100", 1));

    assertEquals("PENDING_INVENTORY_CHECK", result.getStatus());
}
```

The delayed response forces the client's configured timeout to trigger letting the test confirm the fallback status is returned correctly.

---

## 9. Advanced Concepts

### 9.1 Testing Partial Failures

A more advanced scenario simulates only one of several dependencies failing to confirm the system still completes the parts that remain healthy.

### 9.2 Combining Failure Testing With Resilience Testing

The next topic in this module covers resilience patterns like circuit breakers directly and failure testing is exactly how those patterns actually get verified.

---

## 10. Practical / Real-World Usage

A payments team wants confidence their checkout flow survives a temporary outage of the fraud detection service.

1. The fraud detection dependency is stubbed to return a connection failure
2. The checkout flow is exercised exactly as a real customer would trigger it
3. The test confirms the order proceeds with a flagged review status instead of failing outright
4. The team gains real confidence the system degrades gracefully under that specific outage

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| The system crashes instead of degrading gracefully | No fallback path was ever implemented for that failure | Add an explicit fallback path and cover it with a failure test |
| A failure test passes but the real outage still causes problems | The simulated failure did not match the real failure mode closely enough | Refine the simulated failure to match observed real world behavior |
| Tests become flaky after adding fault injection | Timeouts and fallback thresholds were not tuned consistently | Align configured timeouts with what the test actually simulates |

> **Note**
> 
> A system that has never been deliberately broken in a test environment will eventually be broken for the first time in production instead.

---

## 12. Testing Performance & Security

### Testing

Deliberately test every dependency that could realistically fail rather than only the ones that are easy to target.

### Performance

Failure tests that involve delays should be scoped carefully so they do not make the overall suite unreasonably slow.

### Security

Confirm that a failure path never accidentally exposes internal error details or stack traces to an external caller.

---

## 13. Best Practices

- Deliberately simulate realistic failures rather than only testing the happy path
- Match simulated failures closely to real observed failure modes
- Verify fallback and degradation behavior explicitly rather than assuming it works
- Confirm normal behavior resumes once a simulated failure is removed
- Pair failure testing directly with the resilience patterns covered next in this module

### Key Takeaway

1. Failure testing deliberately breaks a dependency to verify the system responds correctly
2. WireMock and Testcontainers both offer practical ways to simulate realistic failures
3. A graceful fallback is only proven once it has actually been tested under a real simulated failure
4. The next topic in this module covers resilience testing which verifies the patterns that make graceful fallback possible

