# Stub

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-stub

*A stub is a mock or spy configured with canned answers used to feed controlled indirect input into the code being tested.*

![A mock or spy configured with a canned answer used as a stub providing indirect input to code under test](../images/spring-boot-microservices-a-to-z-stub/1788012174322-365894463.png)

---

## 1. What is a Stub?

Stub describes a usage pattern rather than a separate Mockito object type distinct from mock or spy.

A mock or spy becomes a stub the moment it is configured to return a specific canned answer for a given call.

The classic distinction is that a stub supports state verification checking what the system under test produced while a mock's verify call supports behavior verification checking that a specific interaction happened.

This module's verify topic covered next focuses specifically on that behavior verification side of the same underlying tools.

> 💡 **Definition**
> 
> A stub is a mock or spy configured with canned answers used to feed controlled indirect input into the system under test for state based verification.

---

## 2. Why Stub Matters

Many tests care only about what a class produces given a certain input rather than which exact calls it made along the way.

Stubbing gives a test complete control over exactly what data flows into the system under test to exercise a specific scenario.

### What Stubbing Provides

- Complete control over the exact data a dependency hands back to the system under test
- A clean way to exercise a specific scenario such as an out of stock item
- Support for state based verification focused on the resulting output
- The ability to simulate an exception path without a real failure occurring

---

## 3. Analogy: A Pre Recorded Answering Machine Giving The Same Canned Response

Think of a stub like a pre recorded answering machine that always gives back the same canned message regardless of who calls or what they ask.

> 💡 **Analogy**
> 
> An answering machine never listens or reasons about the caller's question. It simply plays back whatever message was recorded ahead of time. A stub works that exact same way returning a predetermined canned answer no matter the specifics of the call it received.

![A caller reaching a pre recorded answering machine that always plays back the same canned message](../images/spring-boot-microservices-a-to-z-stub/1788012174928-390697634.png)

---

## 4. Core Concepts

A small distinction separates stubbing from the verification style covered in the next topic.

### 4.1 State Verification

A stub feeds controlled input to the system under test and the assertion checks the resulting output or state produced.

### 4.2 Behavior Verification

verify checks whether a specific interaction happened rather than checking the resulting output which is covered fully in the next topic.

### 4.3 Canned Answers

thenReturn thenThrow and chained answers all configure exactly what a stubbed call hands back.

![Two verification styles contrasting state verification enabled by stubs and behavior verification enabled by mock verify](../images/spring-boot-microservices-a-to-z-stub/1788012175529-205188996.png)

---

## 5. How It Works

A stubbed dependency simply hands back whatever canned answer was configured.

1. A test configures a canned answer on a mock or spy
2. The system under test runs and calls into that stubbed dependency
3. The stubbed dependency returns exactly the configured canned answer
4. The system under test produces some resulting output or state based on that input
5. The test checks that resulting output rather than checking which calls happened

![A test configuring a canned answer that a stubbed dependency returns feeding into the system under test's resulting state](../images/spring-boot-microservices-a-to-z-stub/1788012176150-692503915.png)

---

## 6. Architecture & Components

Stubbing reuses the exact same Mockito API surface.

- when and thenReturn for configuring a simple canned value
- thenThrow for configuring a simulated exception
- Chained thenReturn calls for different answers across consecutive calls
- The underlying mock or spy object being configured as a stub

| Method | Purpose |
|---|---|
| thenReturn | Configures a specific normal return value |
| thenThrow | Configures a specific exception to be thrown instead |
| Chained thenReturn | Configures different answers across consecutive calls |

---

## 7. Setup & Configuration

No special configuration beyond the Mockito setup earlier is needed to stub a mock or spy.

**java**

```java
when(inventoryService.checkStock("widget")).thenReturn(true);
```

This single line turns inventoryService into a stub that always confirms widget is in stock for the duration of this test.

---

## 8. Basic Implementation

A stubbed dependency shapes a specific test scenario the assertion then checks against.

**java**

```java
@Test
void rejectsOrderWhenOutOfStock() { when(inventoryService.checkStock("widget")).thenReturn(false); OrderResult result = orderService.placeOrder(new OrderRequest("widget", 1)); assertEquals(OrderStatus.REJECTED, result.getStatus());
}
```

The assertion here checks the resulting order status which is exactly the state verification style stubbing supports.

---

## 9. Advanced Concepts

A few more advanced stubbing techniques cover richer scenarios.

### 9.1 Stubbing An Exception

**java**

```java
when(paymentGateway.charge(any())).thenThrow(new PaymentDeclinedException("Card declined"));
```

### 9.2 Stubbing Consecutive Calls

**java**

```java
when(inventoryService.checkStock("widget")).thenReturn(true).thenReturn(false);
```

This chained configuration returns true on the first call and false on every call after it letting one test simulate stock running out mid scenario.

![Stubbing techniques including thenReturn for a normal value thenThrow for a simulated exception and chained answers for consecutive calls](../images/spring-boot-microservices-a-to-z-stub/1788012176727-856098696.png)

---

## 10. Practical / Real-World Usage

A stubbed inventory check simulating stock changing mid scenario shows chained stubbing in action.

- checkStock is stubbed to return true on the first call
- checkStock is stubbed to return false on the second call
- OrderService reacts differently to each successive call during the test
- The test verifies the resulting behavior across both calls in one scenario

![A checkStock stub returning true on the first call and false on the second causing OrderService to react differently each time](../images/spring-boot-microservices-a-to-z-stub/1788012177312-467384591.png)

---

## 11. Error Handling & Troubleshooting

Most stubbing problems come from a canned answer that never matches the real call made during the test.

| Problem | Likely Cause | Fix |
|---|---|---|
| A stubbed exception never gets thrown | The stubbing condition does not match the actual arguments used | Verify the exact arguments passed match the stubbing condition |
| A chained stub returns the wrong value on a given call | The call order during the test does not match what was expected | Trace through the exact sequence of calls the test makes |
| A test conflates state verification with behavior verification | Both stubbing and verify were used to check the same underlying concern | Choose the verification style that matches what the test cares about |
| A stub configuration silently has no effect | The stub was configured on a different mock instance than what the code received | Confirm the exact same mock instance is both stubbed and injected |

> **Note**
> 
> State verification through a stub and behavior verification through verify answer different questions. Choose the one that matches what a given test needs to confirm.

---

## 12. Testing Performance & Security

### Testing

Use stubbing to exercise every meaningful branch of business logic including edge cases like an empty result or a thrown exception.

### Performance

Stub configuration is a lightweight in memory operation adding negligible overhead to test execution time.

### Security

Stubbing a security dependency to simulate both an authorized and a denied scenario lets a test verify security logic thoroughly without a real security infrastructure.

---

## 13. Best Practices

- Prefer stubbing and state verification when a test cares about resulting output
- Reserve behavior verification through verify for when the interaction itself matters
- Use thenThrow to exercise error handling paths without a real failure
- Use chained answers deliberately to simulate a changing scenario across calls
- Keep stub configuration close to the specific test scenario it supports

### Key Takeaway

1. A stub is a mock or spy configured with canned answers rather than a separate object type
2. Stubbing supports state verification focused on resulting output
3. thenReturn thenThrow and chained answers cover most stubbing needs
4. Behavior verification through verify answers a different question covered in the next topic

