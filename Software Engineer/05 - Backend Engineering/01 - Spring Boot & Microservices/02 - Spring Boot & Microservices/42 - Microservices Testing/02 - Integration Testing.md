# Integration Testing

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-integration-testing-m42

*Integration testing checks that several real components actually work correctly together instead of testing each one alone.*

![A real service bean and a real repository bean working with a test database leading to the assertion passing](../images/spring-boot-microservices-a-to-z-integration-testing-m42/1788695304822-509900004.png)

---

## 1. What is Integration Testing?

Where a unit test isolates one class integration testing wires up multiple real collaborators.

A Spring Boot integration test typically loads a real or partial application context.

It might hit a real database a real message broker or a real web layer depending on what is under test.

This builds directly on the unit testing topic covered earlier in this module by widening the scope of what gets verified.

> 💡 **Definition**
> 
> Integration testing is an automated test that verifies multiple real components work correctly when combined rather than replacing them with fakes.

---

## 2. Why Integration Testing Matters

Two classes can each pass every unit test yet still fail the moment they are wired together for real.

Integration tests catch wiring mistakes configuration errors and mismatched assumptions between components.

### What Integration Testing Provides

- Confidence that Spring beans wire together correctly
- Verification that a repository actually maps to the real database schema
- Detection of configuration mistakes that unit tests cannot see
- A safety net that sits between fast unit tests and full end to end tests

---

## 3. Analogy: An Airport Baggage Handoff

Think of integration testing like checking that a bag actually makes it from the check in counter onto the correct connecting flight.

> 💡 **Analogy**
> 
> A single counter agent can be trained perfectly and a single baggage cart can work perfectly on its own. None of that guarantees the bag actually survives the real handoff between the counter the security scanner and the loading crew. Integration testing checks that exact handoff. It confirms that every real station along the path actually cooperates correctly instead of trusting that each one works in isolation.

![A check in counter and a security scanner leading to a loading crew leading to the bag arriving](../images/spring-boot-microservices-a-to-z-integration-testing-m42/1788695305425-423546115.png)

---

## 4. Core Concepts

A handful of Spring Boot specific tools make integration testing practical.

### 4.1 @SpringBootTest

@SpringBootTest boots a real or nearly real application context for the test class itself. It can start an embedded web server when a web environment is requested.

### 4.2 @DataJpaTest

@DataJpaTest loads only the JPA related slice of the context. It configures an in memory or a real test database and rolls back every transaction automatically.

### 4.3 Test Slices

Spring Boot offers several narrower slice annotations beyond @DataJpaTest such as @WebMvcTest and @JsonTest. Each one loads only the beans relevant to that layer.

### 4.4 Test Profiles

A dedicated application-test.yml file combined with @ActiveProfiles keeps test configuration separate from production configuration.

---

## 5. How It Works

A typical Spring Boot integration test follows a consistent flow.

1. The test class is annotated with @SpringBootTest or a narrower slice annotation
2. Spring builds the application context including the real beans under test
3. Any required infrastructure such as a database is provided by configuration or by Testcontainers
4. The test calls a real method or sends a real request through the loaded context
5. Assertions check the actual outcome such as a saved row or an HTTP response
6. Spring tears down or caches the context after the test class finishes

---

## 6. Architecture & Components

An integration test brings together several real pieces at once.

- The Spring ApplicationContext with real bean wiring
- A real or containerized datastore such as a database
- The actual service and repository classes rather than mocks
- Test configuration that mirrors production settings closely

| Aspect | Unit Test | Integration Test |
|---|---|---|
| Spring context | Never loaded | Loaded fully or as a slice |
| Dependencies | Mocked | Real or containerized |
| Speed | Very fast | Slower due to context startup |
| Typical annotation | @ExtendWith MockitoExtension | @SpringBootTest or a test slice |

---

## 7. Setup & Configuration

A separate test configuration file keeps integration tests from touching real production infrastructure.

**yaml**

```yaml
spring:
  datasource:
    url: jdbc:h2:mem:testdb
    driver-class-name: org.h2.Driver
  jpa:
    hibernate:
      ddl-auto: create-drop
```

This file typically lives at src/test/resources/application-test.yml and only applies when the test profile is active.

---

## 8. Basic Implementation

A repository integration test confirms that a query actually returns the right rows from a real database.

**java**

```java
@DataJpaTest
class OrderRepositoryTest {

    @Autowired
    OrderRepository orderRepository;

    @Test
    void findsOrdersByCustomerId() {
        Order order = new Order();
        order.setCustomerId(42L);
        orderRepository.save(order);

        List<Order> found = orderRepository.findByCustomerId(42L);

        assertEquals(1, found.size());
    }
}
```

@DataJpaTest wires up a real JPA layer against a test database and rolls back the transaction once the method finishes.

---

## 9. Advanced Concepts

Two patterns matter once integration tests grow past a handful of simple cases.

### 9.1 Context Caching

Spring caches an application context between test classes that share the exact same configuration. Keeping configuration consistent across test classes avoids expensive repeated startups.

### 9.2 Replacing Real Infrastructure

Testcontainers covered later in this module lets an integration test run against a real containerized database instead of an in memory substitute. This closes the gap between the test environment and production far better than an in memory database can.

---

## 10. Practical / Real-World Usage

A typical order service team runs integration tests to confirm a new field actually persists correctly.

1. A new column is added to the Order entity
2. A @DataJpaTest saves an order and reloads it from the database
3. The test confirms the new field round trips correctly through the real schema
4. A separate @SpringBootTest confirms the full save endpoint behaves correctly end to end

---

## 11. Error Handling & Troubleshooting

Integration test failures often point at configuration mismatches rather than actual application bugs.

| Problem | Likely Cause | Fix |
|---|---|---|
| Context fails to load | A required bean or property is missing from the test configuration | Check the stack trace for the exact missing bean or property |
| Test passes locally but fails in the build pipeline | The pipeline uses a different database or profile | Align the test profile and database version across environments |
| Tests are extremely slow | Every test class loads a completely different context | Reuse the same configuration across test classes so Spring can cache the context |
| A saved entity cannot be found afterward | The transaction was rolled back before the assertion ran | Use a transactional test method or query within the same transaction boundary |

> **Note**
> 
> A slow integration suite is almost always a context caching problem rather than a hardware problem.

---

## 12. Testing Performance & Security

### Testing

Keep integration tests focused on the boundary between two or three real components rather than the whole system at once.

### Performance

Prefer slice annotations like @DataJpaTest over a full @SpringBootTest whenever only one layer actually needs verification.

### Security

Never point an integration test at a real production database or a real production message broker.

---

## 13. Best Practices

- Prefer the narrowest slice annotation that still exercises the real behavior
- Keep test configuration close to production configuration without pointing at real infrastructure
- Reuse identical context configuration across test classes to enable caching
- Pair integration tests with the faster unit tests covered earlier rather than replacing them
- Reserve full @SpringBootTest usage for genuine cross layer scenarios

### Key Takeaway

1. Integration testing verifies that real components actually cooperate correctly
2. Spring Boot offers @SpringBootTest and several narrower slice annotations for this purpose
3. Context caching and Testcontainers both help keep integration suites fast and realistic
4. This layer sits between the fast unit tests already covered and the broader tests later in this module

