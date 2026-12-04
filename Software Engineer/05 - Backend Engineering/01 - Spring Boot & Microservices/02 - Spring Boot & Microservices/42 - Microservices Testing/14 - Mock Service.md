# Mock Service

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-mock-service

*A mock service replaces a real dependency such as another microservice client with a controllable fake object during a test.*

![A real dependency replaced by a mock service used by the class under test leading to behavior being verified](../images/spring-boot-microservices-a-to-z-mock-service/1788695320841-833021374.png)

---

## 1. What is Mock Service?

It lets a test control exactly what a dependency returns without ever making a real network call.

This is a natural next step after the Testcontainers topics covered earlier in this module which focused on real infrastructure instead of fakes.

Mockito is the most common library used to create these fake objects inside a Spring Boot test.

A mock service is especially useful for testing how one service reacts to a dependency's slow response or outright failure.

> 💡 **Definition**
> 
> A mock service is a fake implementation of a real dependency created with a mocking library so a test can fully control its behavior.

---

## 2. Why Mock Service Matters

Calling a real downstream service during every test would make the suite slow fragile and dependent on that service actually being available.

A mock service removes that dependency entirely while still letting the test exercise realistic response scenarios.

### What Mock Service Provides

- Full control over what a dependency returns during a test
- The ability to simulate a slow response or an outright failure
- Independence from a real downstream service actually running
- Fast and deterministic test execution

---

## 3. Analogy: A Stunt Double on a Movie Set

Think of a mock service like a stunt double who stands in for the real actor during a dangerous scene.

> 💡 **Analogy**
> 
> A director does not risk the lead actor's safety for a dangerous car chase scene. A stunt double steps in wearing the same costume and performs exactly the action the scene requires. The audience watching the final film never needs to know the difference for that one scene. A mock service plays that exact stunt double role in a test. It stands in for the real dependency and performs exactly the behavior the test scenario requires.

![A lead actor replaced by a stunt double performing a dangerous scene leading to the scene being completed safely](../images/spring-boot-microservices-a-to-z-mock-service/1788695321525-995205261.png)

---

## 4. Core Concepts

### 4.1 Mockito Basics

Mockito creates a fake object of a given type and lets a test define exactly what each method call returns.

### 4.2 @MockBean in Spring Tests

@MockBean replaces a real bean inside the Spring application context with a Mockito mock for the duration of a test.

### 4.3 Stubbing Behavior

The when and thenReturn pair defines what a mocked method call produces. thenThrow simulates a failure instead of a normal return value.

### 4.4 Verifying Interactions

Mockito's verify checks that a mocked dependency was actually called the expected number of times with the expected arguments.

---

## 5. How It Works

Using a mock service inside a Spring Boot test follows a predictable pattern.

1. A real dependency such as a client interface is identified for replacement
2. @MockBean or a plain Mockito mock creates a fake version of that dependency
3. The test defines exactly what each mocked method call should return
4. The method under test runs and internally calls the mocked dependency
5. Assertions check the resulting behavior and verify calls were made correctly

---

## 6. Architecture & Components

- The real interface or class representing the downstream dependency
- Mockito creating the fake implementation of that dependency
- @MockBean wiring the fake into the Spring application context
- The class under test calling the mocked dependency exactly as it would call the real one

| Aspect | Mock Service | WireMock |
|---|---|---|
| Level of simulation | Java object method calls | Real HTTP requests and responses |
| Best fit | Testing a single class in isolation | Testing an HTTP client end to end |
| Setup effort | Very low | Slightly higher since a server actually runs |

---

## 7. Setup & Configuration

Mockito ships as part of the spring-boot-starter-test dependency covered in the unit testing topic earlier in this module.

**java**

```java
@ExtendWith(MockitoExtension.class)
class PaymentClientMockConfig {

    @Mock
    PaymentClient paymentClient;
}
```

The MockitoExtension enables mock creation directly through annotations without any extra manual setup.

---

## 8. Basic Implementation

A test confirms an order service correctly handles a failed payment response from its mocked payment client.

**java**

```java
@ExtendWith(MockitoExtension.class)
class OrderServiceTest {

    @Mock
    PaymentClient paymentClient;

    @InjectMocks
    OrderService orderService;

    @Test
    void marksOrderFailedWhenPaymentDeclines() {
        when(paymentClient.charge(any())).thenReturn(new PaymentResult(false));

        OrderResult result = orderService.placeOrder(new OrderRequest("SKU-100", 1));

        assertEquals("FAILED", result.getStatus());
        verify(paymentClient).charge(any());
    }
}
```

The mocked PaymentClient never makes a real network call yet the test fully exercises how OrderService reacts to a declined payment.

---

## 9. Advanced Concepts

### 9.1 Simulating Failures and Timeouts

thenThrow lets a test simulate an exception such as a timeout coming from a downstream dependency to confirm proper error handling.

### 9.2 Argument Matchers

Mockito's argument matchers such as any and eq allow flexible or exact matching on the arguments a mocked method receives during verification.

---

## 10. Practical / Real-World Usage

A checkout team wants to confirm their service degrades gracefully when the loyalty points service is unavailable.

1. The loyalty points client is replaced with a mock in the test
2. The mock is configured to throw a timeout exception
3. The checkout service is confirmed to still complete the order without loyalty points applied
4. A log message confirms the failure was handled rather than silently swallowed

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| A mocked method call returns null unexpectedly | The stubbed arguments do not match the actual call exactly | Align the argument matcher with the real arguments used in the call |
| verify fails even though the method looks correct | The mocked method was called with different arguments than expected | Print the actual arguments received or loosen the matcher appropriately |
| @MockBean has no effect inside a slice test | The bean type does not match what the context actually wires | Confirm the exact interface or class type matches the real dependency |

> **Note**
> 
> A mock service only proves the class under test behaves correctly against the assumptions written into the mock.

---

## 12. Testing Performance & Security

### Testing

Cover both the success path and simulated failure paths for every mocked downstream dependency.

### Performance

Mocked calls execute instantly which keeps a large suite of service level tests extremely fast.

### Security

Never let mocked test data leak realistic looking secrets into shared test fixtures.

---

## 13. Best Practices

- Mock only the direct dependency of the class under test
- Simulate realistic failure scenarios in addition to the happy path
- Use argument matchers precisely rather than overly broad wildcards
- Verify important interactions rather than only checking return values
- Keep mock setup readable by grouping related stubbing together

### Key Takeaway

1. A mock service is a fake dependency created with Mockito to fully control test behavior
2. @MockBean wires that fake directly into a Spring test context
3. Mocking lets a test simulate both success and failure scenarios cheaply
4. The next topic in this module covers WireMock which simulates dependencies at the real HTTP level instead

