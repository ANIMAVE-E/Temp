# Verify

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-verify

*Verify confirms that a specific interaction with a mock happened rather than checking the resulting output the way a stub based test does.*

![The system under test calling a method on a mock with verify confirming that interaction happened](../images/spring-boot-microservices-a-to-z-verify/1788012246206-916806825.png)

---

## 1. What is Verify?

verify is Mockito's tool for behavior verification confirming a specific method call happened on a mock.

This complements the state verification style covered in the previous stub topic by checking interactions rather than resulting output.

It can confirm exactly how many times a call happened including confirming a call never happened at all.

It can also confirm the exact arguments a call was made with and even the relative order of several calls.

> 💡 **Definition**
> 
> Verify is Mockito's behavior verification tool confirming that a specific method call happened on a mock a specific number of times with specific arguments.

---

## 2. Why Verify Matters

Some concerns cannot be checked through a return value alone such as confirming a notification was sent.

verify gives a test the ability to confirm this kind of side effect occurred rather than only checking a returned result.

### What Verify Provides

- Confirmation that a specific call happened during the test
- Precise control over the expected call count including zero calls
- The ability to check the exact arguments a call was made with
- Support for confirming the relative order of several calls

---

## 3. Analogy: A Security Log Audit Confirming A Door Was Opened

Think of verify like a security log audit confirming a specific door was opened a specific number of times rather than just checking what happened afterward.

> 💡 **Analogy**
> 
> An auditor does not just check whether a room ended up occupied. They pull the security log and confirm the specific door was opened at a specific time by a specific badge. verify performs that exact same kind of after the fact confirmation on a mock's recorded interactions.

![A security log audit confirming a specific door opening event and the exact number of times it occurred](../images/spring-boot-microservices-a-to-z-verify/1788012246846-331059476.png)

---

## 4. Core Concepts

A handful of call count options cover nearly every verification scenario.

### 4.1 times

This option confirms a call happened exactly a specific number of times and defaults to exactly once when omitted.

### 4.2 never

This option confirms a call never happened at all which is just as important as confirming one did happen.

### 4.3 atLeast And atMost

These options confirm a call happened at least or at most a certain number of times rather than an exact count.

![Verify call count options including times one never atLeast and atMost](../images/spring-boot-microservices-a-to-z-verify/1788012247477-431176402.png)

---

## 5. How It Works

Mockito silently tracks every interaction a mock receives during a test.

1. The test exercises the system under test which calls into one or more mocks
2. Mockito records every one of those interactions automatically behind the scenes
3. The test calls verify specifying the expected method and call count
4. Mockito compares the actual recorded interactions against that expectation
5. A mismatch fails the test with a clear message describing what happened

![A test exercising the system under test recording mock interactions and verify checking the actual count against the expected one](../images/spring-boot-microservices-a-to-z-verify/1788012248097-933941106.png)

---

## 6. Architecture & Components

verify builds on the same recorded interaction history every mock automatically maintains.

- The verify method itself along with its call count matchers
- Argument matchers confirming the exact values a call was made with
- InOrder for confirming the relative sequence of several calls
- verifyNoMoreInteractions for confirming nothing else happened beyond what was checked

| Matcher | Meaning |
|---|---|
| times 1 | The call happened exactly once |
| never | The call never happened at all |
| atLeast n | The call happened at least n times |
| atMost n | The call happened at most n times |

---

## 7. Setup & Configuration

No special configuration beyond the Mockito setup earlier is needed to use verify.

**java**

```java
verify(notificationService).sendOrderConfirmation(any());
```

This single line confirms sendOrderConfirmation was called exactly once with any argument during the test.

---

## 8. Basic Implementation

A test verifying both a specific call count and specific arguments shows verify's full capability.

**java**

```java
@Test
void placingOrderNotifiesCustomerOnce() { orderService.placeOrder(new OrderRequest("widget", 2)); verify(notificationService, times(1)).sendOrderConfirmation("widget"); verify(inventoryService, never()).restock(any());
}
```

This test confirms exactly one notification was sent while also confirming restock was never called during a normal order.

---

## 9. Advanced Concepts

A couple of advanced verify features handle richer real world scenarios.

### 9.1 verifyNoMoreInteractions

**java**

```java
verify(inventoryService).decrementStock("widget", 2);
verifyNoMoreInteractions(inventoryService);
```

### 9.2 InOrder Verification

**java**

```java
InOrder inOrder = inOrder(inventoryService, notificationService);
inOrder.verify(inventoryService).decrementStock("widget", 2);
inOrder.verify(notificationService).sendOrderConfirmation("widget");
```

InOrder confirms that inventory was decremented before the confirmation notification was sent rather than the other way around.

![InOrder verification confirming one call happened first followed by a second call afterward](../images/spring-boot-microservices-a-to-z-verify/1788012248661-417399516.png)

---

## 10. Practical / Real-World Usage

A complete order placement test shows both call count and argument verification working together.

- placeOrder is called with a specific product and quantity
- verify confirms notificationService was called exactly once
- A separate verify confirms inventoryService was called with the correct quantity
- Both checks together give strong confidence in the overall side effects of placing an order

![placeOrder verified to call notificationService once and inventoryService with the correct quantity](../images/spring-boot-microservices-a-to-z-verify/1788012249214-934608151.png)

---

## 11. Error Handling & Troubleshooting

Most verify related problems come from overusing it or checking the wrong arguments.

| Problem | Likely Cause | Fix |
|---|---|---|
| verify fails despite the code appearing to call the method | The verified arguments do not exactly match what was passed | Compare the exact arguments used in verify against the real call |
| A test becomes brittle and breaks on unrelated refactors | Excessive verify calls check implementation details rather than genuine behavior | Verify only the interactions that matter to the test's intent |
| verifyNoMoreInteractions fails unexpectedly | An interaction the test never explicitly verified still occurred | Either verify that additional interaction explicitly or remove the check |
| InOrder verification fails despite calls happening in the expected order | Both mocks were not included when creating the InOrder object | Include every mock involved in the sequence when creating InOrder |

> **Note**
> 
> Overusing verify to check every incidental interaction makes a test brittle. Verify only the interactions that represent the behavior being tested.

---

## 12. Testing Performance & Security

### Testing

Reserve verify for interactions that are part of the behavior being tested rather than every incidental call a class happens to make.

### Performance

Interaction recording and verification are both lightweight in memory operations with negligible impact on test execution time.

### Security

verify is a natural fit for confirming a security sensitive side effect such as an audit log call happened during a sensitive operation.

---

## 13. Best Practices

- Verify only the interactions that represent the tested behavior
- Use never explicitly when confirming something should not have happened
- Use InOrder when the relative sequence of calls matters
- Avoid verifyNoMoreInteractions unless the test needs that strict guarantee
- Prefer stubbing and state verification when checking output alone is sufficient

### Key Takeaway

1. verify confirms a specific interaction with a mock happened
2. times never atLeast and atMost cover most call count verification needs
3. InOrder confirms the relative sequence of several calls
4. Overusing verify makes tests brittle so reserve it for meaningful interactions

