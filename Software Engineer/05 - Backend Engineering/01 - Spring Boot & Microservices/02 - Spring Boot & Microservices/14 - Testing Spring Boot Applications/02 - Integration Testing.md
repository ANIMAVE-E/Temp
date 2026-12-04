# Integration Testing

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-integration-testing

*Integration testing verifies that several real components work correctly together rather than testing any single piece in isolation.*

![A real Spring application context wiring together real beans and a real database to verify a whole slice of behavior](../images/spring-boot-microservices-a-to-z-integration-testing/1788011717396-882653560.png)

---

## 1. What is Integration Testing?

An integration test loads a real or partial Spring application context rather than mocking every dependency away.

It verifies that real components collaborate correctly such as a controller a service and a repository working together.

This naturally makes integration tests slower than unit tests since real wiring and sometimes a real database are involved.

Spring's testing annotations covered later in this module such as SpringBootTest and DataJpaTest are built specifically to support this kind of testing.

> 💡 **Definition**
> 
> Integration testing verifies that several real components work correctly together by loading a real or partial Spring application context rather than mocking every dependency.

---

## 2. Why Integration Testing Matters

Unit tests alone cannot catch a wiring mistake or a configuration problem that only appears once real components interact.

Integration tests catch exactly this class of bug that unit tests structurally cannot see.

### What Integration Testing Provides

- Confidence that real components collaborate correctly
- Coverage for configuration and wiring mistakes unit tests cannot catch
- Verification of real database interaction when a test database is involved
- A realistic middle ground between fast narrow unit tests and full end to end tests

---

## 3. Analogy: Running The Full Assembled Engine After Testing Individual Parts

Think of integration testing like running the full assembled engine on a test stand after each individual part already passed its own workbench test.

> 💡 **Analogy**
> 
> Testing individual parts on a workbench confirms each piece works on its own but says nothing about how they behave once bolted together. Running the full assembled engine catches problems that only emerge from real interaction between parts. Integration testing plays that same confirming role for real Spring components working together.

![Individual parts tested separately on a workbench followed by a full assembled engine test run confirming they work together](../images/spring-boot-microservices-a-to-z-integration-testing/1788011718672-895950359.png)

---

## 4. Core Concepts

A few properties distinguish integration tests from the unit tests covered in the previous topic.

### 4.1 Multiple Real Components Together

An integration test exercises several real collaborating components rather than one isolated unit.

### 4.2 Real Spring Wiring Exercised

Dependency injection configuration and bean wiring are all exercised rather than bypassed with manual construction.

### 4.3 Slower But More Realistic

Loading a real context and sometimes a real database naturally makes these tests slower but far closer to actual production behavior.

![Integration test scope covering multiple real components real Spring wiring and being slower but more realistic than unit tests](../images/spring-boot-microservices-a-to-z-integration-testing/1788011719674-358668610.png)

---

## 5. How It Works

A typical integration test follows a short predictable sequence.

1. The test starts and Spring loads a real application context with real beans
2. A request or method call is exercised against that real wired system
3. Multiple real components collaborate to process that request
4. The overall resulting behavior is checked against the expected outcome
5. A mismatch fails the test just like any other automated test

![An integration test loading a real context exercising a request through real collaborating components and asserting the overall outcome](../images/spring-boot-microservices-a-to-z-integration-testing/1788011720858-159088205.png)

---

## 6. Architecture & Components

Integration testing sits at the middle layer of a typical testing pyramid.

- Unit tests forming the fast narrow foundation covered in the previous topic
- Integration tests verifying real component collaboration
- End to end tests exercising the entire running application
- Spring's testing slice annotations narrowing exactly which parts of the context load

| Test Type | Speed | Scope |
|---|---|---|
| Unit test | Fastest | One isolated unit |
| Integration test | Moderate | Several real collaborating components |
| End to end test | Slowest | The entire running application |

---

## 7. Setup & Configuration

The same test starter supports integration testing as well.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-test</artifactId> <scope>test</scope>
</dependency>
```

This same dependency brings in SpringBootTest and the other testing annotations covered throughout the rest of this module.

---

## 8. Basic Implementation

A minimal integration test loads the real application context and exercises a real repository.

**java**

```java
@SpringBootTest
class OrderServiceIntegrationTest { @Autowired private OrderService orderService; @Test void createOrderPersistsRealData() { Order order = orderService.createOrder(new OrderRequest("widget", 3)); assertNotNull(order.getId()); }
}
```

OrderService here is a real Spring managed bean collaborating with its own real repository rather than a mocked one.

---

## 9. Advanced Concepts

Understanding the testing pyramid helps balance test speed against realistic coverage.

### 9.1 The Testing Pyramid

A healthy test suite has many fast unit tests fewer integration tests and even fewer slow end to end tests.

### 9.2 Narrowing Context With Slice Annotations

Rather than always loading the full application context Spring's slice annotations covered later in this module load only the specific layer being tested keeping integration tests as fast as reasonably possible.

![A testing pyramid with fast narrow unit tests at the base integration tests in the middle and slow broad end to end tests at the top](../images/spring-boot-microservices-a-to-z-integration-testing/1788011722537-399483571.png)

---

## 10. Practical / Real-World Usage

Creating an order end to end through real components shows integration testing verifying genuine collaboration.

- A create order request flows through a real controller
- That controller calls a real service which contains the actual business logic
- The service calls a real repository backed by a test database
- The integration test confirms the entire chain works correctly together

![A create order request flowing through a real controller service and repository into a test database](../images/spring-boot-microservices-a-to-z-integration-testing/1788011723533-726379986.png)

---

## 11. Error Handling & Troubleshooting

Most integration testing problems come from an unnecessarily broad context or test data leaking between tests.

| Problem | Likely Cause | Fix |
|---|---|---|
| Integration tests run unacceptably slowly | The full application context loads for every single test unnecessarily | Use a narrower slice annotation covered later in this module where appropriate |
| Tests fail intermittently depending on execution order | Test data from one test leaks into another | Isolate test data properly and clean up state between tests |
| A test passes locally but fails in CI | An environment specific configuration difference was never accounted for | Use test profiles and properties consistently across environments |
| An integration test accidentally mocks too much | The test structurally became a unit test in disguise | Confirm real components are collaborating rather than mocked |

> **Note**
> 
> Keep integration tests focused on genuine component collaboration. A test mocking away every real dependency has quietly become a unit test wearing an integration test's slower clothing.

---

## 12. Testing Performance & Security

### Testing

Reserve integration tests for genuine cross component behavior and lean on unit tests for exhaustive edge case coverage instead.

### Performance

Reuse a cached Spring context across multiple integration tests where possible to avoid repeatedly paying the full startup cost.

### Security

Integration tests are a natural place to verify that real security configuration such as an authentication filter behaves correctly end to end.

---

## 13. Best Practices

- Keep the testing pyramid balanced with more unit tests than integration tests
- Use narrower slice annotations instead of loading the full context unnecessarily
- Isolate test data carefully to avoid leakage between tests
- Reserve integration tests for genuine cross component collaboration
- Cache the Spring context across tests where Spring's testing support allows it

### Key Takeaway

1. Integration testing verifies real components working together
2. It loads a real or partial Spring context unlike a pure unit test
3. It sits in the middle of the testing pyramid between unit and end to end tests
4. Slice annotations covered later in this module keep integration tests reasonably fast

