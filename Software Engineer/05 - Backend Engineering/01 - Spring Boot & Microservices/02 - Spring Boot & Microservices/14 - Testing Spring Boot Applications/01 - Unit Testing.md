# Unit Testing

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-unit-testing

*Unit testing verifies one small piece of code in complete isolation from every real dependency it relies on.*

![A single class under test with its dependencies mocked producing a fast isolated result](../images/spring-boot-microservices-a-to-z-unit-testing/1788011639002-203686525.png)

---

## 1. What is Unit Testing?

A unit test exercises one single unit of code typically one method or one class in complete isolation.

Every collaborating dependency is replaced with a test double so the test verifies only the logic belonging to that one unit.

No Spring application context is loaded at all which is exactly what makes unit tests run extremely fast.

This module covers Mockito's mocking tools JUnit 5 and Spring's own testing support in the topics that follow.

> 💡 **Definition**
> 
> Unit testing verifies one small piece of code in isolation from its real dependencies typically without loading any Spring application context at all.

---

## 2. Why Unit Testing Matters

Fast feedback is unit testing's biggest advantage since a well written suite can run thousands of tests in seconds.

Isolating a unit from its dependencies also makes a failing test point directly at the actual broken logic rather than an unrelated dependency.

### What Unit Testing Provides

- Extremely fast feedback since no Spring context or database is involved
- Precise failure localization pointing directly at the broken logic
- Confidence to refactor internal implementation details safely
- A foundation that integration tests covered in the next topic build upon

---

## 3. Analogy: Testing One Engine Part On A Workbench Before Installing It

Think of a unit test like a mechanic testing a single engine part on a workbench before ever installing it into the full vehicle.

> 💡 **Analogy**
> 
> A mechanic can verify a fuel injector works correctly right on the workbench without needing the entire engine assembled around it. This isolated test catches a defective part immediately rather than only discovering the problem once the whole vehicle is running. Unit testing verifies one piece of code that same isolated way.

![A mechanic testing a single engine part on a workbench in isolation before installing it into a vehicle](../images/spring-boot-microservices-a-to-z-unit-testing/1788011639571-776617225.png)

---

## 4. Core Concepts

A consistent structure makes unit tests easy to read and maintain.

### 4.1 The Arrange Act Assert Pattern

Arrange sets up test data and mocked dependencies. Act calls the method under test. Assert verifies the actual outcome matches expectations.

### 4.2 Isolation From Real Dependencies

Every collaborator the unit depends on is replaced with a controllable test double rather than a real implementation.

### 4.3 No Spring Context

A true unit test never loads the Spring application context which is exactly what keeps it running in milliseconds rather than seconds.

![The arrange act assert pattern structuring a unit test into three clear sequential steps](../images/spring-boot-microservices-a-to-z-unit-testing/1788011640230-760363363.png)

---

## 5. How It Works

Every unit test follows the same short predictable sequence.

1. Dependencies are mocked and test data is prepared during the arrange step
2. The actual method under test is invoked during the act step
3. The actual result is compared against the expected result during the assert step
4. A matching result means the test passes
5. A mismatched result means the test fails and reports exactly what differed

![A test method arranging data acting by calling the method and asserting whether the result matches expectations](../images/spring-boot-microservices-a-to-z-unit-testing/1788011640924-328011077.png)

---

## 6. Architecture & Components

A few tools work together to make unit testing practical in a Spring Boot project.

- JUnit 5 as the testing framework providing test lifecycle and assertions
- Mockito for creating mocked dependencies covered in its own topic next
- The real class under test instantiated directly with mocked collaborators
- No Spring context or database anywhere in the picture

| Aspect | Unit Test |
|---|---|
| Spring context loaded | No |
| Speed | Milliseconds per test typically |
| Dependencies | Replaced with mocks or stubs |
| Scope | One class or method in isolation |

---

## 7. Setup & Configuration

The Spring Boot test starter brings in JUnit 5 and Mockito together without any manual dependency wiring.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-test</artifactId> <scope>test</scope>
</dependency>
```

This single starter is enough to write every unit test covered throughout this module.

---

## 8. Basic Implementation

A simple unit test verifies pricing logic with a mocked dependency.

**java**

```java
@Test
void calculateTotalAppliesDiscount() { PricingService pricingService = mock(PricingService.class); when(pricingService.getDiscountRate()).thenReturn(0.1); OrderCalculator calculator = new OrderCalculator(pricingService); BigDecimal total = calculator.calculateTotal(new BigDecimal("100")); assertEquals(new BigDecimal("90.0"), total);
}
```

OrderCalculator is instantiated directly with a mocked PricingService rather than any Spring managed bean.

---

## 9. Advanced Concepts

Several kinds of test doubles cover different mocking needs and are each covered in their own dedicated topic later in this module.

### 9.1 Test Doubles Overview

Mocks spies and stubs each replace a real dependency slightly differently and the following topics dive into each one specifically.

### 9.2 Test Naming Conventions

A clear naming convention such as methodName_condition_expectedResult makes a failing test's intent immediately obvious without reading its body.

![A real class tested with a mocked dependency and no Spring context loaded at all](../images/spring-boot-microservices-a-to-z-unit-testing/1788011641523-164552657.png)

---

## 10. Practical / Real-World Usage

A pricing calculation shows unit testing verifying business logic quickly.

- calculateTotal contains the actual discount calculation logic being tested
- PricingService is mocked to return a controlled discount rate
- The unit test verifies the calculation logic alone with no real service involved
- This test runs in milliseconds as part of every build

![A calculateTotal method tested with a mocked PricingService running as a fast unit test](../images/spring-boot-microservices-a-to-z-unit-testing/1788011642122-388585103.png)

---

## 11. Error Handling & Troubleshooting

Most unit testing problems come from accidentally reintroducing a real dependency or a Spring context.

| Problem | Likely Cause | Fix |
|---|---|---|
| A unit test runs unexpectedly slowly | A real Spring context or database connection was accidentally loaded | Remove any Spring context loading annotation from a true unit test |
| A test fails intermittently with no code change | A real dependency introduces non deterministic behavior into the test | Replace that dependency with a controlled mock or stub |
| A test's intent is unclear from its name | No consistent naming convention was followed | Adopt a clear naming convention describing the scenario and expectation |
| Assertions fail with confusing unrelated error output | The test exercises more than one unit at once | Narrow the test scope back down to a single isolated unit |

> **Note**
> 
> A true unit test never touches a database a network call or a loaded Spring context. Any of those turns it into an integration test instead.

---

## 12. Testing Performance & Security

### Testing

Aim for fast focused unit tests covering edge cases and error paths that would be expensive to exercise through a full integration test.

### Performance

A well isolated unit test suite can run thousands of tests in a fraction of the time a comparable integration suite would take.

### Security

Unit tests are a natural place to verify security sensitive logic like input validation without needing a full running application.

---

## 13. Best Practices

- Keep every unit test free of any Spring context or real dependency
- Follow the arrange act assert pattern consistently for readability
- Adopt a clear consistent test naming convention across the codebase
- Test edge cases and error paths thoroughly at the unit level
- Keep unit tests fast so the full suite runs quickly on every build

### Key Takeaway

1. Unit testing verifies one isolated unit of code with dependencies mocked
2. No Spring context is loaded which keeps unit tests extremely fast
3. The arrange act assert pattern gives every test a clear consistent structure
4. Unit tests form the fast foundation that integration tests build upon

