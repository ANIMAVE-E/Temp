# JUnit 5

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-junit-5

*JUnit 5 is the testing framework built around the Jupiter API providing test annotations lifecycle hooks and a rich set of assertion methods.*

![The Jupiter API providing a test method annotation lifecycle annotations and assertion methods](../images/spring-boot-microservices-a-to-z-junit-5/1788011874667-19961227.png)

---

## 1. What is JUnit 5?

JUnit 5 is the modern successor to JUnit 4 rebuilt around a modular architecture with the Jupiter API at its core.

It provides the Test annotation for marking test methods along with lifecycle annotations controlling setup and teardown.

It also ships a rich assertion library covering everything from simple equality checks to verifying a thrown exception.

Spring Boot's test starter brings JUnit 5 in automatically with no separate dependency needed.

> 💡 **Definition**
> 
> JUnit 5 is the modern testing framework built on the Jupiter API providing test annotations lifecycle hooks and a rich set of assertion methods.

---

## 2. Why JUnit 5 Matters

Every test covered throughout this module ultimately runs on top of JUnit 5's test execution engine.

Its lifecycle annotations give a developer precise control over setup and teardown around each test.

### What JUnit 5 Provides

- A clear consistent way to mark and organize test methods
- Lifecycle hooks controlling setup and teardown around each test
- A rich assertion library covering equality exceptions and more
- Support for parameterized tests running the same logic across many inputs

---

## 3. Analogy: A Stage Crew Running Setup And Teardown Around Every Act

Think of JUnit 5's lifecycle annotations like a stage crew that consistently sets up before every act and tears down after it regardless of how that act goes.

> 💡 **Analogy**
> 
> A stage crew resets props and lighting before every single act and clears the stage after it finishes whether the act went perfectly or not. JUnit 5's lifecycle annotations provide that exact same consistent surrounding structure around every test method.

![A stage crew setting up before each act and tearing down after it](../images/spring-boot-microservices-a-to-z-junit-5/1788011875250-878478409.png)

---

## 4. Core Concepts

A handful of annotations and assertion methods cover the majority of everyday JUnit 5 usage.

### 4.1 The Test Annotation

This annotation marks a method as an executable test case that JUnit 5's engine discovers and runs automatically.

### 4.2 Lifecycle Annotations

BeforeEach and AfterEach run around every individual test method while BeforeAll and AfterAll run once for the entire test class.

### 4.3 Assertion Methods

assertEquals assertTrue and assertThrows among many others let a test verify the actual outcome against what was expected.

![Lifecycle annotations running before every test after every test once before all tests and once after all tests](../images/spring-boot-microservices-a-to-z-junit-5/1788011875882-747855586.png)

---

## 5. How It Works

Every test class follows the same predictable lifecycle sequence.

1. Any method marked BeforeAll runs exactly once before any test method
2. For each test method BeforeEach runs first to prepare fresh state
3. The actual test method runs and its assertions are evaluated
4. AfterEach runs to clean up state after that specific test
5. Once every test method has run AfterAll runs exactly once at the end

![A test class running BeforeAll once looping through BeforeEach test and AfterEach for every test then running AfterAll once](../images/spring-boot-microservices-a-to-z-junit-5/1788011876501-961334069.png)

---

## 6. Architecture & Components

JUnit 5's modular architecture separates concerns across a few distinct pieces.

- The Jupiter API providing the annotations and assertions developers write against
- The Jupiter engine responsible for discovering and executing tests
- The platform layer allowing other testing frameworks to plug into the same runner
- Assertions and assumptions covering everyday and conditional testing needs

| Annotation | Runs When |
|---|---|
| BeforeEach | Before every individual test method |
| AfterEach | After every individual test method |
| BeforeAll | Once before any test method in the class |
| AfterAll | Once after every test method in the class has run |

---

## 7. Setup & Configuration

The Spring Boot test starter brings in JUnit 5 automatically.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-test</artifactId> <scope>test</scope>
</dependency>
```

No additional configuration is needed to start writing JUnit 5 tests inside a Spring Boot project.

---

## 8. Basic Implementation

A simple test class shows the core annotations working together.

**java**

```java
class OrderCalculatorTest { private OrderCalculator calculator; @BeforeEach void setUp() { calculator = new OrderCalculator(); } @Test void appliesDiscountCorrectly() { BigDecimal total = calculator.calculateTotal(new BigDecimal("100"), 0.1); assertEquals(new BigDecimal("90.0"), total); }
}
```

BeforeEach guarantees calculator starts fresh for every single test method reducing the risk of one test accidentally affecting another.

---

## 9. Advanced Concepts

JUnit 5 offers a few features that go beyond simple single case tests.

### 9.1 Parameterized Tests

**java**

```java
@ParameterizedTest
@ValueSource(ints = {-1, -5, -100})
void rejectsNegativeQuantity(int quantity) { assertThrows(IllegalArgumentException.class, () -> calculator.validateQuantity(quantity));
}
```

### 9.2 assertThrows And DisplayName

assertThrows verifies that a specific exception type is thrown while DisplayName gives a test method a readable custom name shown in test reports.

![A parameterized test running the same test body once for each of several supplied input values](../images/spring-boot-microservices-a-to-z-junit-5/1788011877066-132187296.png)

---

## 10. Practical / Real-World Usage

A test class covering both a success case and a failure case shows JUnit 5's structure in a realistic scenario.

- BeforeEach creates a fresh OrderCalculator before every test
- One test verifies the discount calculation produces the correct result
- Another test verifies a negative quantity correctly throws an exception
- Both tests run independently with no shared mutable state between them

![An OrderCalculatorTest class with BeforeEach setup feeding into two independent test methods](../images/spring-boot-microservices-a-to-z-junit-5/1788011877649-980927488.png)

---

## 11. Error Handling & Troubleshooting

Most JUnit 5 problems come from lifecycle misuse or a missing assertion.

| Problem | Likely Cause | Fix |
|---|---|---|
| Tests fail intermittently depending on execution order | Shared mutable state was never reset between tests | Reset all shared state inside a BeforeEach method |
| A test appears to pass without verifying anything | No assertion was ever called inside the test method | Ensure every test method contains at least one meaningful assertion |
| assertThrows never catches the expected exception | The exception was thrown outside the lambda passed to assertThrows | Move the exact call expected to throw inside the assertThrows lambda |
| BeforeAll fails with a static context error | BeforeAll requires a static method unless the test lifecycle is changed | Mark the BeforeAll method static or configure a per class test lifecycle |

> **Note**
> 
> A test with no assertion at all technically always passes. Always verify a test checks something meaningful rather than just executing code.

---

## 12. Testing Performance & Security

### Testing

Use DisplayName generously to make test reports readable and use parameterized tests to cover many input variations without duplicating test method bodies.

### Performance

BeforeAll and AfterAll running only once rather than per test can meaningfully speed up a test class with expensive shared setup.

### Security

JUnit 5 tests are the natural place to verify security sensitive validation logic thoroughly across many edge case inputs.

---

## 13. Best Practices

- Reset shared state in BeforeEach to keep tests fully independent
- Always include a meaningful assertion in every test method
- Use parameterized tests to cover many input variations concisely
- Use DisplayName to make test reports readable
- Reserve BeforeAll for expensive setup shared safely across every test

### Key Takeaway

1. JUnit 5 is built around the Jupiter API providing annotations and assertions
2. Lifecycle annotations control setup and teardown around each test method
3. A rich assertion library covers equality exceptions and more
4. Parameterized tests let one test body run across many different inputs

