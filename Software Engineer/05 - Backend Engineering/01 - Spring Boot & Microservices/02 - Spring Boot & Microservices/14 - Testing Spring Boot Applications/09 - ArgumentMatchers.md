# ArgumentMatchers

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-argumentmatchers

*Argument matchers let a stub or a verify call accept flexible argument conditions instead of requiring one exact expected value.*

![An exact expected value replaced by a flexible argument matcher used in stubbing or verify](../images/spring-boot-microservices-a-to-z-argumentmatchers/1788012320709-97145806.png)

---

## 1. What is ArgumentMatchers?

ArgumentMatchers is Mockito's class of static methods used to describe flexible conditions for method arguments rather than one exact literal value.

any anyString and anyInt accept essentially anything of the right general shape while eq requires one specific exact value.

argThat lets a test supply entirely custom matching logic for cases the built in matchers cannot express.

These matchers appear throughout both the stubbing and verify calls earlier in this module.

> 💡 **Definition**
> 
> ArgumentMatchers are Mockito's tools for describing flexible argument conditions used inside stubbing and verify calls rather than requiring one exact literal value.

---

## 2. Why ArgumentMatchers Matter

Some test scenarios do not care about the exact value of an argument only that it is present or matches a general shape.

Argument matchers express exactly that flexibility without forcing a test to hardcode an overly specific expected value.

### What ArgumentMatchers Provide

- Flexible matching for a stub or verify call rather than one rigid exact value
- A rich vocabulary covering common types like strings integers and objects
- Custom matching logic through argThat for scenarios the built ins cannot express
- A cleaner more readable test than manually checking argument values by hand

---

## 3. Analogy: A Bouncer Accepting Any Valid ID Rather Than One Exact Card

Think of an argument matcher like a bouncer who accepts any valid photo ID rather than only one exact specific card they memorized ahead of time.

> 💡 **Analogy**
> 
> A bouncer checking for one exact specific ID card would turn away every legitimate guest whose card looked slightly different. A bouncer accepting any valid photo ID matching a general shape works far better in practice. Argument matchers give a test that same flexible acceptance instead of an overly rigid exact match.

![A bouncer accepting any valid photo ID rather than requiring one exact specific card](../images/spring-boot-microservices-a-to-z-argumentmatchers/1788012321345-422092388.png)

---

## 4. Core Concepts

A handful of matchers cover the majority of real world stubbing and verification needs.

### 4.1 any anyString And anyInt

These matchers accept essentially any value of the appropriate general type without caring about its specific content.

### 4.2 eq

This matcher requires one specific exact value and is what a test uses when the argument's exact content matters.

### 4.3 argThat

This matcher accepts a custom condition expressed as a lambda for matching logic the built in matchers cannot express directly.

![Common argument matchers including any anyString eq and argThat](../images/spring-boot-microservices-a-to-z-argumentmatchers/1788012322016-47119674.png)

---

## 5. How It Works

Every argument in a real call is compared against its corresponding matcher expression.

1. A real call is made during the test against a stubbed or verified method
2. Each actual argument is compared against its corresponding matcher expression
3. A stubbing applies or a verify call passes only when every single argument matches
4. A mismatch on even one argument means no match is found
5. Stubbing falls through to a default value or verify fails with a clear message

![A real call's arguments compared against matcher expressions deciding whether stubbing applies or verify passes](../images/spring-boot-microservices-a-to-z-argumentmatchers/1788012322652-873916715.png)

---

## 6. Architecture & Components

Argument matchers integrate directly into the stubbing and verify calls.

- The ArgumentMatchers static methods themselves
- when and verify calls accepting matcher expressions as arguments
- argThat for fully custom matching logic
- ArgumentCaptor for capturing the actual values a call was made with

| Matcher | Matches |
|---|---|
| any | Any value of the general expected type |
| anyString anyInt | Any value of that specific primitive or wrapper type |
| eq | One exact specific value |
| argThat | Any value satisfying a custom supplied condition |

---

## 7. Setup & Configuration

No special configuration beyond the Mockito setup earlier is needed to use argument matchers.

**java**

```java
when(inventoryService.checkStock(anyString())).thenReturn(true);
```

This stubbing applies to checkStock regardless of which specific product name is passed during the test.

---

## 8. Basic Implementation

Mixing eq with another matcher shows the critical rule that every argument must use a matcher once one is present.

**java**

```java
verify(paymentGateway).charge(eq("customer123"), any(BigDecimal.class));
```

Both arguments here use matcher expressions rather than mixing a plain literal value with a matcher on the other argument.

---

## 9. Advanced Concepts

One strict rule and one powerful capturing tool round out the practical use of argument matchers.

### 9.1 The All Or Nothing Matcher Rule

Mockito forbids mixing a raw literal argument with a matcher in the same call. Once any argument uses a matcher every argument in that call must use one including eq for exact values.

### 9.2 ArgumentCaptor

**java**

```java
ArgumentCaptor<Order> captor = ArgumentCaptor.forClass(Order.class);
verify(orderRepository).save(captor.capture());
Order saved = captor.getValue();
assertEquals("widget", saved.getProductName());
```

ArgumentCaptor lets a test inspect the actual object a mocked method received in detail after the fact.

![A mixed matcher and raw value call forbidden by Mockito with wrapping every argument in eq shown as the fix](../images/spring-boot-microservices-a-to-z-argumentmatchers/1788012323227-838044884.png)

---

## 10. Practical / Real-World Usage

Capturing the actual order object passed to a repository shows argument matchers and ArgumentCaptor working together in a realistic test.

- placeOrder is called during the test
- ArgumentCaptor captures the actual Order object passed into the repository's save method
- The test inspects specific fields on that captured object
- This confirms the exact data the order service constructed rather than just that save was called

![ArgumentCaptor capturing the actual Order object passed during a placeOrder call for detailed field inspection](../images/spring-boot-microservices-a-to-z-argumentmatchers/1788012323796-400052480.png)

---

## 11. Error Handling & Troubleshooting

Most argument matcher problems come from breaking the all or nothing rule or an overly broad matcher.

| Problem | Likely Cause | Fix |
|---|---|---|
| An InvalidUseOfMatchersException is thrown | A raw literal value was mixed with a matcher in the same call | Wrap every argument in that call with a matcher including eq for exact values |
| A stub applies to calls it should not | any was used where a more specific matcher like eq was needed | Narrow the matcher to only accept the specific values the test cares about |
| A custom argThat condition never matches | The lambda's logic does not correctly express the intended condition | Test the argThat condition logic independently to confirm its correctness |
| ArgumentCaptor captures the wrong value | Multiple calls were made and only the first captured value was inspected | Use getAllValues when multiple calls need to be inspected |

> **Note**
> 
> Once any argument in a call uses a matcher every argument in that same call must use one. Mixing a raw value with a matcher throws an exception at test time.

---

## 12. Testing Performance & Security

### Testing

Use the narrowest matcher that expresses the test's intent rather than defaulting to any everywhere for convenience.

### Performance

Argument matching happens through simple in memory comparisons adding negligible overhead to test execution.

### Security

ArgumentCaptor is especially useful for confirming a security sensitive value such as a permission level was constructed correctly before being passed downstream.

---

## 13. Best Practices

- Use eq or a specific matcher whenever the exact argument value matters
- Never mix a raw literal value with a matcher in the same call
- Reach for argThat only when the built in matchers cannot express the needed condition
- Use ArgumentCaptor to inspect complex objects in detail after a call
- Keep matcher usage readable and avoid overly clever custom matching logic

### Key Takeaway

1. Argument matchers describe flexible conditions rather than one exact expected value
2. any anyString eq and argThat cover the majority of real world matching needs
3. Every argument in a call must use a matcher once any single one does
4. ArgumentCaptor lets a test inspect the actual value a mocked call received in detail

