# Mockito

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-mockito

*Mockito is the mocking framework that creates realistic fake dependencies so a unit test can run a class in complete isolation.*

![A real dependency replaced by Mockito with a realistic fake object](../images/spring-boot-microservices-a-to-z-mockito/1788011949825-862058028.png)

---

## 1. What is Mockito?

Mockito is the standard mocking framework used throughout the Java ecosystem and it ships automatically with the Spring Boot test starter.

It lets a test create a fake version of any dependency and control exactly how that fake behaves.

This is exactly what makes the isolation described in the earlier unit testing topic possible in practice.

The next several topics in this module drill into specific Mockito concepts like mocks spies stubs and verification individually.

> 💡 **Definition**
> 
> Mockito is the mocking framework that creates controllable fake dependencies letting a unit test run a class in complete isolation from its real collaborators.

---

## 2. Why Mockito Matters

Writing a fake implementation of every dependency by hand would be tedious and error prone at scale.

Mockito generates these fakes automatically and gives a test fine grained control over their behavior with just a few lines of code.

### What Mockito Provides

- Automatic generation of fake objects for any interface or class
- Fine grained control over exactly how a fake behaves for a given call
- The ability to verify that specific interactions happened
- Deep integration with JUnit 5 through a dedicated extension

---

## 3. Analogy: A Prop Department Creating Stand Ins For Rehearsal

Think of Mockito like a theater's prop department that builds realistic looking stand in props for rehearsal rather than needing the real expensive items every single time.

> 💡 **Analogy**
> 
> A rehearsal does not need the real antique vase or the real expensive prop. A convincing stand in works just as well for practicing the scene. Mockito creates that same kind of convincing stand in for a test dependency letting a test rehearse its logic without needing the real thing.

![A theater prop department creating a realistic stand in prop instead of using a real expensive item for rehearsal](../images/spring-boot-microservices-a-to-z-mockito/1788011950452-289697726.png)

---

## 4. Core Concepts

Three core capabilities cover almost everything Mockito is used for.

### 4.1 Creating Mock Objects

Mockito can generate a fully fake implementation of any interface or class with a single call or annotation.

### 4.2 Stubbing Behavior

The when and thenReturn methods let a test control exactly what a mock returns for a specific call.

### 4.3 Verifying Interactions

Mockito can confirm that a specific method was called and how many times which is covered fully in its own topic later in this module.

![The Mockito API surface covering creating mocks stubbing return behavior and verifying interactions](../images/spring-boot-microservices-a-to-z-mockito/1788011951056-448124157.png)

---

## 5. How It Works

A mock only returns a stubbed value for calls that match the stubbed condition.

1. A mock object is created representing some real dependency
2. Specific behavior is stubbed using when paired with thenReturn
3. The mock is passed into the class under test just like a real dependency
4. A call matching the stubbed condition returns the configured value
5. Any unstubbed call simply returns a harmless default value instead

![A mock created stubbed and used in a test returning either the stubbed value or a harmless default depending on the call](../images/spring-boot-microservices-a-to-z-mockito/1788011951666-131554377.png)

---

## 6. Architecture & Components

A few pieces work together to make Mockito practical inside a JUnit 5 test class.

- The static mock method or the Mock annotation for creating fake objects
- when and thenReturn for controlling stubbed behavior
- The Mockito extension registering automatic mock initialization for JUnit 5
- InjectMocks for automatically wiring created mocks into the class under test

| API | Purpose |
|---|---|
| mock | Creates a fake object for a given interface or class |
| when thenReturn | Configures what a mock returns for a specific call |
| verify | Confirms a specific interaction happened |
| InjectMocks | Automatically wires created mocks into the tested class |

---

## 7. Setup & Configuration

The Spring Boot test starter earlier brings in Mockito automatically.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-test</artifactId> <scope>test</scope>
</dependency>
```

No separate Mockito dependency needs to be added since it comes bundled directly with this single starter.

---

## 8. Basic Implementation

A simple mocked dependency shows the core stubbing pattern in action.

**java**

```java
@Test
void calculatesDiscountedTotal() { PricingService pricingService = mock(PricingService.class); when(pricingService.getDiscountRate()).thenReturn(0.2); OrderCalculator calculator = new OrderCalculator(pricingService); BigDecimal total = calculator.calculateTotal(new BigDecimal("100")); assertEquals(new BigDecimal("80.0"), total);
}
```

PricingService here is entirely fake yet behaves exactly as the test configures it to for this specific scenario.

---

## 9. Advanced Concepts

Mockito's JUnit 5 extension removes most of the manual mock setup boilerplate.

### 9.1 The Mockito JUnit 5 Extension

**java**

```java
@ExtendWith(MockitoExtension.class)
class OrderServiceTest { @Mock private OrderRepository orderRepository; @InjectMocks private OrderService orderService; @Test void createsOrder() { when(orderRepository.save(any())).thenReturn(new Order()); Order order = orderService.createOrder(new OrderRequest("widget", 2)); assertNotNull(order); }
}
```

### 9.2 Strict Stubbing

Mockito's strict stubbing mode flags a stubbed call that a test never exercised which helps catch dead or misleading test setup.

![A JUnit 5 test class registering the Mockito extension to automatically initialize its mock fields](../images/spring-boot-microservices-a-to-z-mockito/1788011952283-983192880.png)

---

## 10. Practical / Real-World Usage

A real OrderService test shows several mocked dependencies collaborating with one real class under test.

- OrderRepository and PricingService are both mocked
- OrderService itself remains the one real class being tested
- InjectMocks automatically wires the mocked dependencies into that real service
- The test verifies OrderService's own logic without touching any real database

![An OrderServiceTest with mocked OrderRepository and PricingService wired into a real OrderService under test](../images/spring-boot-microservices-a-to-z-mockito/1788011952866-127749560.png)

---

## 11. Error Handling & Troubleshooting

Most Mockito problems come from a stub that never gets exercised or a mock never getting injected.

| Problem | Likely Cause | Fix |
|---|---|---|
| A mocked call always returns null or a default value | The stubbing condition never matches the actual call made in the test | Verify the exact arguments and method used in the stubbing match the real call |
| InjectMocks leaves a dependency unset | No matching constructor or field exists for that specific mock | Ensure the class under test has a matching constructor Mockito can use |
| A strict stubbing exception appears unexpectedly | A stub was configured but never exercised by the test | Remove the unused stub or adjust the test to exercise it |
| Mock fields remain null in a test | The Mockito extension was never registered on the test class | Add ExtendWith MockitoExtension to the test class |

> **Note**
> 
> A stubbed call that never matches the real call silently returns a default value rather than an error. Double check stubbing conditions carefully when a test behaves unexpectedly.

---

## 12. Testing Performance & Security

### Testing

Keep mocked behavior minimal and specific to exactly what each test scenario needs rather than over configuring a mock with unnecessary stubs.

### Performance

Mock creation and stubbing add negligible overhead making Mockito based unit tests extremely fast to run.

### Security

Mocking a security dependency lets a test verify how a class behaves for both an authorized and an unauthorized caller without a real security infrastructure.

---

## 13. Best Practices

- Stub only the specific behavior a given test scenario needs
- Use the Mockito JUnit 5 extension rather than manual mock initialization
- Enable strict stubbing to catch unused or misleading stub configuration
- Keep mocked dependency behavior realistic and representative of the real implementation
- Prefer InjectMocks for straightforward constructor or field based wiring

### Key Takeaway

1. Mockito creates controllable fake dependencies for isolated unit testing
2. when and thenReturn configure exactly how a mock behaves for a given call
3. The Mockito JUnit 5 extension automates mock field initialization
4. Verification confirms specific interactions happened during a test

