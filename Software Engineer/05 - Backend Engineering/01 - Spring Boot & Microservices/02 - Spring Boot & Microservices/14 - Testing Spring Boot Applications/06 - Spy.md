# Spy

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-spy

*A spy wraps a real object letting real methods run by default while still allowing a test to selectively override specific behavior.*

![A real object instance wrapped by a spy where real methods run by default and specific methods can be overridden](../images/spring-boot-microservices-a-to-z-spy/1788012098869-661333723.png)

---

## 1. What is a Spy?

A spy is created around an actual real object instance rather than starting from a completely blank slate like a mock.

Any method called on a spy runs the real implementation unless that specific method has been explicitly overridden.

This makes a spy the right tool for partial faking where most of a class's real behavior should run.

Unlike the mock covered in the previous topic a spy never starts empty. It always begins from real working behavior.

> 💡 **Definition**
> 
> A spy is a test double wrapping a real object instance that runs actual real methods by default while allowing specific ones to be selectively overridden.

---

## 2. Why Spy Matters

Sometimes a class's real logic is exactly what a test wants to exercise except for one specific troublesome dependency or slow operation.

A spy lets a test keep that real logic intact while overriding only the one problematic piece.

### What A Spy Provides

- Genuine real behavior running for every method not explicitly overridden
- The ability to override just one troublesome or slow method
- A middle ground between a fully real object and a fully fake mock
- Confidence that untouched real logic is being exercised by the test

---

## 3. Analogy: A Body Double Performing Real Action Except One Dangerous Part

Think of a spy like a body double who performs most of a scene's real physical action themselves except for one specific dangerous stunt handled by a wire rig instead.

> 💡 **Analogy**
> 
> A body double runs jumps and fights for real throughout most of a scene since that is safe and authentic. Only the one dangerous stunt gets swapped out for a wire rig instead. A spy works that exact same way running real behavior throughout except for the one specific method a test deliberately overrides.

![A body double performing most stunts themselves while a wire rig handles one specific dangerous part](../images/spring-boot-microservices-a-to-z-spy/1788012099480-983116711.png)

---

## 4. Core Concepts

A short set of properties describes exactly how a spy behaves differently from a mock.

### 4.1 Wraps An Actual Real Instance

A spy is built around a genuine object rather than starting from nothing at all.

### 4.2 Defaults To Real Behavior

Any method a test never explicitly overrides runs its actual real implementation exactly as it normally would.

### 4.3 Enables Partial Faking

A spy is the right tool specifically when a test needs most of a class's real behavior with only one or two methods faked.

![Spy properties including wrapping an actual real instance defaulting to real behavior and enabling partial faking](../images/spring-boot-microservices-a-to-z-spy/1788012100065-36991043.png)

---

## 5. How It Works

Every call on a spy checks whether that specific method was overridden before deciding what runs.

1. A spy is created wrapping a genuine real object instance
2. A method is called on that spy somewhere during the test
3. Mockito checks whether this specific method was explicitly overridden
4. An unoverridden method runs its actual real implementation
5. An overridden method returns the stubbed value instead of running the real logic

![A method called on a spy checked for whether it was overridden either running the real method or returning a stubbed value](../images/spring-boot-microservices-a-to-z-spy/1788012100664-854784507.png)

---

## 6. Architecture & Components

A spy relies on the same underlying Mockito infrastructure.

- The static spy method or the Spy annotation for creating one
- doReturn and when for safely overriding specific behavior
- The wrapped real instance backing every unoverridden call
- verify working identically on a spy as it does on a plain mock

| Aspect | Mock | Spy |
|---|---|---|
| Starting behavior | Completely empty | Wraps a real object |
| Unstubbed call | Returns a harmless default | Runs the real method |
| Typical use | Full isolation from a dependency | Partial faking of one specific method |

---

## 7. Setup & Configuration

No special configuration beyond the Mockito setup earlier is needed to create a spy.

**java**

```java
@Spy
private PricingService pricingService = new PricingService();
```

This spy wraps a genuine PricingService instance so every unoverridden method still runs its real logic during the test.

---

## 8. Basic Implementation

A basic spy shows real logic running alongside one deliberately overridden method.

**java**

```java
PricingService realPricing = new PricingService();
PricingService spyPricing = spy(realPricing); doReturn(0.5).when(spyPricing).lookupExternalDiscountRate(); BigDecimal total = spyPricing.calculateFinalPrice(new BigDecimal("100"));
```

calculateFinalPrice still runs its real math while lookupExternalDiscountRate returns a controlled stubbed value instead of making a genuine external call.

---

## 9. Advanced Concepts

Stubbing a spy correctly requires understanding an important behavioral difference from stubbing a mock.

### 9.1 The when thenReturn Gotcha

Calling when directly on a spy invokes the real method first before Mockito ever gets a chance to intercept it which can trigger unwanted real side effects.

### 9.2 The Safe doReturn when Pattern

Using doReturn followed by when avoids ever calling the real method at all making it the safe way to stub a spy specifically.

![when thenReturn on a spy calling the real method first with side effect risk contrasted with the safer doReturn when pattern](../images/spring-boot-microservices-a-to-z-spy/1788012101251-208931554.png)

---

## 10. Practical / Real-World Usage

A pricing service spy shows real calculation logic combined with one overridden external lookup.

- PricingService is spied on rather than fully mocked
- Its real discount calculation math runs during the test
- Its external price lookup call is overridden to avoid a real network call
- The test exercises real business logic while avoiding a slow dependency

![A real PricingService instance spied on with its real calculation math running and its external lookup overridden](../images/spring-boot-microservices-a-to-z-spy/1788012101879-644379055.png)

---

## 11. Error Handling & Troubleshooting

Most spy related problems come from the when thenReturn gotcha triggering a real unwanted side effect.

| Problem | Likely Cause | Fix |
|---|---|---|
| A real network call or database write happens unexpectedly during a test | when was used directly on a spy triggering the real method first | Use doReturn when instead to avoid invoking the real method |
| A stubbed spy method still runs real logic | The stubbing configuration never applied to that exact method call | Verify the exact method signature and arguments match the stubbing |
| A spy test runs unexpectedly slowly | Too much real expensive logic is running unmocked | Override the slow method explicitly rather than letting it run for real |
| A team overuses spies where a plain mock would be simpler | The dependency needed no real behavior at all in the first place | Use a plain mock whenever full isolation is what the test needs |

> **Note**
> 
> Always use doReturn when to stub a spy rather than when thenReturn. The direct when approach invokes the real method first which can trigger unwanted side effects.

---

## 12. Testing Performance & Security

### Testing

Reserve spies specifically for partial faking scenarios and reach for a plain mock whenever full isolation is what the test needs.

### Performance

A spy running real logic can be slower than a fully mocked equivalent so override any expensive method explicitly.

### Security

Be careful spying on a class that performs a real security sensitive side effect since an accidentally triggered real call could have genuine consequences.

---

## 13. Best Practices

- Always use doReturn when rather than when thenReturn on a spy
- Reserve spies for genuine partial faking rather than full isolation needs
- Override any slow or side effect causing method explicitly
- Choose a plain mock instead whenever no real behavior is needed
- Document clearly why a spy was chosen over a mock for a given test

### Key Takeaway

1. A spy wraps a real object and runs real methods by default
2. Specific methods can be selectively overridden while the rest stays real
3. doReturn when is the safe way to stub a spy without triggering the real method
4. A spy suits partial faking while a mock suits full isolation

