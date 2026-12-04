# Unit Testing

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-unit-testing-m42

*Unit testing checks a single small piece of code in complete isolation from everything around it.*

![Arranging mocks leading to calling the method under test leading to a decision on whether the assertion matches leading to the test passing](../images/spring-boot-microservices-a-to-z-unit-testing-m42/1788695303224-469595791.png)

---

## 1. What is Unit Testing?

A unit test targets one method or one class at a time.

Every collaborator that method depends on gets replaced with a fake version or removed entirely.

The goal is to prove that one specific piece of logic behaves correctly on its own.

Unit tests run fast because they never touch a database a network call or a file system.

This module builds on every Spring Boot concept covered earlier in the course by focusing on how to verify that code actually works.

> 💡 **Definition**
> 
> A unit test is an automated check that exercises one small unit of code such as a single method while every real dependency is replaced with a fake.

---

## 2. Why Unit Testing Matters

Without unit tests a small change can silently break behavior that nobody notices until production.

Fast isolated tests give a developer instant feedback long before a slower integration suite even starts.

### What Unit Testing Provides

- Fast feedback measured in milliseconds rather than seconds
- Precise failure location since only one unit is under test
- Confidence to refactor internal code without breaking external behavior
- A living form of documentation for how a class is meant to behave

---

## 3. Analogy: A Quality Inspector on an Assembly Line

Think of a unit test like an inspector who checks one single part before it ever reaches the rest of the assembly line.

> 💡 **Analogy**
> 
> A car factory does not wait until the whole car is built to check a single bolt. An inspector pulls that one bolt off the line and tests its strength completely on its own. Nothing on the rest of the line needs to be running for that check to happen. A unit test does the exact same thing for one method or one whole class of code. It checks that single piece of logic before it ever gets combined with everything in the wider system.

![A single bolt removed from the line going to an inspector checking whether it meets the strength standard leading to the bolt being approved](../images/spring-boot-microservices-a-to-z-unit-testing-m42/1788695304207-727349559.png)

---

## 4. Core Concepts

A few ideas make up the foundation of writing an effective unit test.

### 4.1 JUnit 5

JUnit 5 is the standard testing framework for Java and Spring Boot applications today. It provides annotations such as @Test @BeforeEach and @AfterEach to structure the layout of a test class file.

### 4.2 Assertions

An assertion checks that an actual result matches an expected result. JUnit 5 ships assertEquals assertTrue and assertThrows among many others.

### 4.3 Test Doubles

A test double stands in for a real dependency during a test. Mockito is the most common library for creating these fake objects in a Spring Boot codebase.

### 4.4 Arrange Act Assert

Most well written unit tests follow the same three step shape. Data is arranged first the method under test is called next and the outcome is checked last.

---

## 5. How It Works

Writing a solid unit test follows a repeatable sequence.

1. Pick one method or one class as the target of the test
2. Identify every external dependency that method relies on
3. Replace each dependency with a mock or a stub
4. Arrange the input data and the expected behavior of each mock
5. Call the method under test directly
6. Assert that the returned value or the resulting state matches expectations

---

## 6. Architecture & Components

A typical unit test in a Spring Boot project brings together a small set of tools.

- JUnit 5 as the test runner and assertion library
- Mockito for creating mocks and verifying interactions
- AssertJ for more expressive fluent assertions
- The plain class under test with zero Spring context involved

| Aspect | Unit Test | Integration Test |
|---|---|---|
| Scope | One class or method | Multiple collaborating components |
| Spring context | Not loaded | Usually loaded |
| Speed | Milliseconds | Seconds or longer |
| Typical tool | Mockito | Testcontainers or @SpringBootTest |

---

## 7. Setup & Configuration

A Spring Boot project generated from Spring Initializr already includes everything needed to start writing unit tests.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-test</artifactId>
    <scope>test</scope>
</dependency>
```

This single starter pulls in JUnit 5 Mockito AssertJ and several other testing libraries together.

---

## 8. Basic Implementation

A simple example verifies that a pricing service applies a discount correctly.

**java**

```java
class OrderPricingService {

    private final DiscountPolicy discountPolicy;

    OrderPricingService(DiscountPolicy discountPolicy) {
        this.discountPolicy = discountPolicy;
    }

    BigDecimal finalPrice(BigDecimal basePrice) {
        BigDecimal discount = discountPolicy.discountFor(basePrice);
        return basePrice.subtract(discount);
    }
}
```

**java**

```java
@ExtendWith(MockitoExtension.class)
class OrderPricingServiceTest {

    @Mock
    DiscountPolicy discountPolicy;

    @InjectMocks
    OrderPricingService pricingService;

    @Test
    void appliesDiscountToBasePrice() {
        when(discountPolicy.discountFor(BigDecimal.TEN)).thenReturn(BigDecimal.ONE);

        BigDecimal result = pricingService.finalPrice(BigDecimal.TEN);

        assertEquals(BigDecimal.valueOf(9), result);
    }
}
```

The DiscountPolicy dependency is mocked entirely. Only the pricing math inside OrderPricingService is actually under test here.

---

## 9. Advanced Concepts

Two refinements come up often once a test suite grows larger.

### 9.1 Parameterized Tests

JUnit 5 supports @ParameterizedTest so the same test logic can run against many different input values without copying the method.

### 9.2 Test Isolation

Each test should set up its own state and never depend on another test running first. Shared mutable fields between tests are a common source of flaky failures.

---

## 10. Practical / Real-World Usage

A typical microservice team runs its unit test suite on every single commit before anything else happens.

1. A developer changes a validation method inside a service class
2. The unit test suite for that class runs locally in under a second
3. A failing assertion points directly at the exact broken line of logic
4. The fix is verified again before the change is even pushed

---

## 11. Error Handling & Troubleshooting

Most unit test problems trace back to incomplete mocking or hidden shared state.

| Problem | Likely Cause | Fix |
|---|---|---|
| A mock returns null unexpectedly | The stubbed method call does not match the real call exactly | Match the mock argument matchers to the real arguments precisely |
| Tests pass alone but fail together | Shared mutable state leaks between test methods | Reset state in a setup method annotated with @BeforeEach |
| A test is unexpectedly slow | A real dependency such as a database was never mocked | Replace the real dependency with a proper test double |
| Verification fails on a mock | The method under test never actually called the mocked method | Confirm the production logic really invokes that dependency |

> **Note**
> 
> A unit test that touches a real database a real network call or the file system is no longer a true unit test.

---

## 12. Testing Performance & Security

### Testing

Aim for one focused assertion per test method so a failure points at exactly one broken behavior.

### Performance

A healthy unit test suite with thousands of tests should still finish in well under a minute.

### Security

Avoid hardcoding real secrets or credentials inside test fixtures even for a throwaway example.

---

## 13. Best Practices

- Keep each test focused on exactly one behavior
- Name test methods after the behavior they verify rather than the method name alone
- Mock every external dependency instead of relying on real infrastructure
- Avoid shared mutable state between test methods
- Run the full unit test suite before every commit

### Key Takeaway

1. Unit testing verifies one small piece of code completely in isolation
2. JUnit 5 and Mockito together form the standard toolkit for Java unit tests
3. Fast focused tests give a developer immediate confidence after every change
4. Later topics in this module build on this same foundation for larger scoped tests

