# @SpringBootTest

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-springboottest

*SpringBootTest loads the entire application context with every real bean wired together for genuine full scope integration testing.*

![A test class loading the entire application context with every real bean wired together](../images/spring-boot-microservices-a-to-z-springboottest/1788093396615-994730803.png)

---

## 1. What is @SpringBootTest?

SpringBootTest is Spring Boot's annotation for loading the complete application context exactly the way it would run in production.

This is the broadest testing annotation covered in this module in direct contrast to the narrow slice annotations covered in the following topics.

A webEnvironment attribute controls exactly how the web layer behaves during the test ranging from a simulated environment to a running embedded server.

This annotation is what the integration testing topic earlier in this module relied on directly.

> 💡 **Definition**
> 
> SpringBootTest is the annotation that loads the entire Spring Boot application context with every real bean wired together for genuine full scope integration testing.

---

## 2. Why @SpringBootTest Matters

Some scenarios need the whole application wired together to catch a bug that only appears from real end to end interaction.

SpringBootTest gives a test exactly that full realistic scope at the cost of slower startup compared to the narrower slice annotations.

### What SpringBootTest Provides

- The most realistic possible test environment short of a real deployed application
- Flexible control over web environment behavior through webEnvironment
- A natural fit for genuine end to end integration scenarios
- Support for real HTTP calls when RANDOM_PORT is chosen

---

## 3. Analogy: A Full Dress Rehearsal With The Entire Cast And Set

Think of SpringBootTest like a full dress rehearsal with the entire cast on stage and the real set and lighting in place rather than a small scene study with just two actors.

> 💡 **Analogy**
> 
> A scene study with two actors can polish one specific moment quickly but cannot catch a problem that only shows up once the entire production runs together. A full dress rehearsal brings everything together for a realistic run. SpringBootTest gives a test that same complete realistic picture.

![A full dress rehearsal with the entire cast on stage and the real set and lighting in place](../images/spring-boot-microservices-a-to-z-springboottest/1788093397382-28009566.png)

---

## 4. Core Concepts

The webEnvironment attribute is the single most important configuration choice on this annotation.

### 4.1 MOCK

This default option simulates the servlet environment without starting a real running server which is what typically pairs with MockMvc.

### 4.2 RANDOM_PORT And DEFINED_PORT

These options start a genuine embedded server either on a randomly chosen free port or on a specifically configured port for real HTTP calls.

### 4.3 NONE

This option loads the context with no web environment at all which suits a test that only needs the wired beans without any web concerns.

![webEnvironment options spanning MOCK RANDOM_PORT DEFINED_PORT and NONE](../images/spring-boot-microservices-a-to-z-springboottest/1788093398156-308712329.png)

---

## 5. How It Works

The chosen webEnvironment value determines exactly what kind of server the test runs against.

1. A test class annotated with SpringBootTest starts running
2. The entire application context loads with every real bean wired together
3. The configured webEnvironment value is checked
4. MOCK results in a simulated servlet environment with no real server
5. RANDOM_PORT or DEFINED_PORT instead starts a genuine embedded server for real HTTP calls

![A SpringBootTest loading the entire context wiring real beans and choosing between a simulated environment or a real embedded server](../images/spring-boot-microservices-a-to-z-springboottest/1788093398870-219993882.png)

---

## 6. Architecture & Components

A few pieces work together to make SpringBootTest a realistic testing environment.

- The entire Spring Boot application context loaded exactly as in production
- The webEnvironment attribute controlling web layer behavior
- TestRestTemplate or WebTestClient for making real HTTP calls under RANDOM_PORT
- Real database and messaging infrastructure if configured for the test environment

| webEnvironment | Behavior |
|---|---|
| MOCK | Simulated servlet environment. No real server started |
| RANDOM_PORT | Real embedded server on a randomly chosen free port |
| DEFINED_PORT | Real embedded server on a specifically configured port |
| NONE | No web environment loaded at all |

---

## 7. Setup & Configuration

A minimal SpringBootTest class needs only the annotation itself.

**java**

```java
@SpringBootTest
class OrderApplicationIntegrationTest { @Autowired private OrderService orderService;
}
```

This loads the default MOCK web environment along with the entire application context ready for real bean interaction.

---

## 8. Basic Implementation

RANDOM_PORT combined with TestRestTemplate demonstrates genuine end to end HTTP testing.

**java**

```java
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class OrderApiIntegrationTest { @Autowired private TestRestTemplate restTemplate; @Test void createOrderReturnsCreated() { ResponseEntity<Order> response = restTemplate.postForEntity("/orders", new OrderRequest("widget", 2), Order.class); assertEquals(HttpStatus.CREATED, response.getStatusCode()); }
}
```

This test makes a genuine network call against a real running embedded server started specifically for this test.

---

## 9. Advanced Concepts

Choosing between SpringBootTest and the narrower slice annotations covered next matters for overall test suite performance.

### 9.1 RANDOM_PORT For True End To End Testing

RANDOM_PORT starts a running server letting a test exercise the complete network stack including real serialization and real HTTP semantics.

### 9.2 When To Prefer A Narrower Slice Annotation Instead

WebMvcTest and DataJpaTest covered in the following topics load only a narrow slice of the context which runs much faster when a test does not need the full application wired together.

![A RANDOM_PORT test using TestRestTemplate to make a genuine network round trip against a real running server](../images/spring-boot-microservices-a-to-z-springboottest/1788093399537-885771821.png)

---

## 10. Practical / Real-World Usage

A full order flow integration test shows every real layer wired together.

- A real controller receives the simulated or real HTTP request
- It calls into a real service containing genuine business logic
- The service calls a real repository backed by an actual test database
- The entire chain is exercised together to catch integration level bugs

![A full order flow integration test exercising a real controller service and repository against a test database](../images/spring-boot-microservices-a-to-z-springboottest/1788093400163-973591106.png)

---

## 11. Error Handling & Troubleshooting

Most SpringBootTest problems come from an unnecessarily broad context or a missing profile configuration.

| Problem | Likely Cause | Fix |
|---|---|---|
| Tests run unacceptably slowly across the suite | Every test uses SpringBootTest even where a narrow slice would suffice | Switch narrower tests to WebMvcTest or DataJpaTest where appropriate |
| A RANDOM_PORT test fails to connect | TestRestTemplate was never injected or configured correctly | Autowire TestRestTemplate and confirm RANDOM_PORT is set |
| Tests behave differently across environments | Test specific configuration was never applied consistently | Use a dedicated test profile covered later in this module |
| The entire application context fails to load | A required external dependency like a real database is unavailable during the test | Configure a test appropriate database or mock the unavailable dependency |

> **Note**
> 
> Reserve SpringBootTest for scenarios that need the full application context. Overusing it across an entire suite significantly slows down the overall build.

---

## 12. Testing Performance & Security

### Testing

Reserve SpringBootTest for genuine end to end scenarios and lean on narrower slice annotations for everything else in the suite.

### Performance

Spring caches a loaded context across tests sharing identical configuration which helps offset the cost of loading the full application repeatedly.

### Security

A RANDOM_PORT test is the most realistic way to verify that real security configuration such as an authentication filter behaves correctly end to end.

---

## 13. Best Practices

- Reserve SpringBootTest for genuine end to end integration scenarios
- Choose the narrowest webEnvironment option that satisfies the test's actual need
- Prefer narrower slice annotations for tests that do not need the full context
- Keep test configuration consistent to maximize Spring's context caching benefit
- Use RANDOM_PORT specifically when a genuine network round trip needs verification

### Key Takeaway

1. SpringBootTest loads the entire application context with every real bean wired
2. webEnvironment controls whether a simulated or running server is used
3. RANDOM_PORT paired with TestRestTemplate enables true end to end HTTP testing
4. Narrower slice annotations should be preferred whenever the full context is not needed

