# @Async

*Spring Boot & Microservices › Asynchronous Processing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-18-asynchronous-processing/spring-boot-microservices-a-to-z-async

*Async is the annotation that runs a method's body on a separate thread automatically turning the asynchronous idea into concrete working Spring code.*

![A method annotated for async execution with a proxy routing the call to a background thread so the caller continues immediately](../images/spring-boot-microservices-a-to-z-async/1788107384514-202805940.png)

---

## 1. What is @Async?

Async is the annotation that tells Spring to run an annotated method's body on a separate thread rather than the calling thread.

It is the concrete implementation of the asynchronous execution model conceptually in the previous topic.

Like the cache annotations covered earlier in this course Async relies on a proxy built around the bean containing the annotated method.

Which specific thread pool executes that background work is covered fully in the next topic on the async executor.

> 💡 **Definition**
> 
> Async is the annotation that runs a method's body on a separate thread through a proxy based mechanism letting the caller continue immediately.

---

## 2. Why @Async Matters

Manually spinning up a new thread for every piece of background work is tedious and easy to get wrong.

Async gives a clean declarative way to achieve the exact same asynchronous execution without manual thread management.

### What @Async Provides

- A declarative way to run a method on a background thread automatically
- Consistency with the same proxy based mechanism already familiar from caching annotations
- Flexible return types supporting both fire and forget and result bearing calls
- The foundation the executor and thread pool topics covered next build directly on

---

## 3. Analogy: Hiring A Delivery Courier

Think of Async like hiring a delivery courier to run an errand for you rather than doing it yourself letting you go back to your own day immediately while the courier handles the work separately.

> 💡 **Analogy**
> 
> Doing an errand yourself as the synchronous approach means your own time is tied up until it finishes. Hiring a courier means you hand the errand off and immediately continue with your day. Async plays that exact same handoff role for a method call.

![A person hiring a delivery courier for an errand and going back to their own day immediately](../images/spring-boot-microservices-a-to-z-async/1788107385083-583704278.png)

---

## 4. Core Concepts

A few core ideas define exactly how Async behaves.

### 4.1 Requires EnableAsync

Async requires the application wide EnableAsync annotation to be present exactly like caching required EnableCaching earlier in this course.

### 4.2 Proxy Based Mechanism

Async relies on the exact same proxy based interception mechanism for the cache annotations earlier in this course.

### 4.3 Return Type Matters

The method's return type shapes how a caller can eventually receive a result from an asynchronous call.

![Core Async ideas including requires EnableAsync proxy based mechanism like caching and return type shaping how the result is received](../images/spring-boot-microservices-a-to-z-async/1788107385646-831929737.png)

---

## 5. How It Works

An external call to an Async annotated method is intercepted by the proxy before the actual method body ever runs.

1. An external caller invokes the async annotated method
2. The proxy intercepts the call
3. The actual work is submitted to a background executor
4. The caller receives control back immediately without waiting for that work to finish

![An external caller invoking an async method intercepted by the proxy submitted to a background executor with the caller receiving control back immediately](../images/spring-boot-microservices-a-to-z-async/1788107386220-276293162.png)

---

## 6. Architecture & Components

Async integrates directly with several mechanisms elsewhere in this course.

- EnableAsync as the required application level switch
- The same proxy based AOP infrastructure for caching
- An executor covered in the next topic running the background work
- CompletableFuture covered later in this module as a common return type

| Without Async | With Async |
|---|---|
| Method runs on the calling thread | Method runs on a background thread |
| Caller blocks until the method finishes | Caller continues immediately |

---

## 7. Setup & Configuration

EnableAsync must be present at the application level before Async has any effect.

**java**

```java
@SpringBootApplication
@EnableAsync
public class Application { public static void main(String[] args) { SpringApplication.run(Application.class, args); }
}
```

This mirrors the EnableCaching setup earlier in this course and is the required first step before any Async annotated method runs asynchronously.

---

## 8. Basic Implementation

A basic Async method sends an email without returning any result to the caller.

**java**

```java
@Async
public void sendConfirmationEmail(Order order) { emailService.send(order.getCustomerEmail(), "Order confirmed");
}
```

Calling this method returns to the caller immediately while the email itself is sent on a separate background thread.

---

## 9. Advanced Concepts

Async shares the exact same self invocation limitation for the cache annotations earlier in this course.

### 9.1 The Self Invocation Limitation

Calling an Async annotated method from within the same class bypasses the proxy entirely and runs synchronously instead.

### 9.2 Calling Through The Bean

Calling the method externally through the actual Spring managed bean lets the proxy intercept it correctly and run it asynchronously as intended.

![A method called from within the same class bypassing the proxy and running synchronously compared to an external call through the bean working correctly](../images/spring-boot-microservices-a-to-z-async/1788107386785-119421428.png)

---

## 10. Practical / Real-World Usage

A checkout flow shows Async delivering exactly the instant response benefit already introduced conceptually in the previous topic.

- An order is confirmed during checkout
- The Async annotated email method is called
- The checkout response returns instantly without waiting for the email to send
- The confirmation email arrives moments later on its own background thread

![An order confirmed during checkout calling an Async annotated email method with the checkout response returning instantly](../images/spring-boot-microservices-a-to-z-async/1788107387349-10712308.png)

---

## 11. Error Handling & Troubleshooting

Most Async related problems come from the same missing prerequisite or self invocation issue for caching earlier in this course.

| Problem | Likely Cause | Fix |
|---|---|---|
| The annotated method still runs synchronously | EnableAsync is missing from the application | Add EnableAsync as shown in the setup section |
| Calling the method from within the same class runs it synchronously | Self invocation bypasses the proxy as covered in the advanced section | Call through the bean externally rather than internally |
| Exceptions from the async method seem to disappear | A void return type has no natural way to surface an exception to the caller | Address this directly in the async exception handling topic later in this module |
| Too many concurrent async calls slow the whole application | No thread pool tuning has been applied yet | This is addressed directly in the async executor topic next |

> **Note**
> 
> Async shares the exact same self invocation limitation for the cache annotations. Calling an annotated method internally bypasses the proxy entirely.

---

## 12. Testing Performance & Security

### Testing

Verify that an async annotated method runs on a different thread than the caller.

### Performance

Async delivers real benefit for slow IO bound work but the underlying thread pool needs proper sizing which the next topic addresses.

### Security

The security context of the original caller does not automatically propagate to a background thread without explicit configuration.

---

## 13. Best Practices

- Always add EnableAsync before expecting Async to have any effect
- Call Async annotated methods externally through the bean rather than internally
- Choose a return type that supports the caller's actual needs
- Reserve Async for slow IO bound work as covered in the previous topic
- Plan for exception handling on background threads explicitly

### Key Takeaway

1. Async runs a method's body on a background thread through a proxy based mechanism
2. It requires EnableAsync exactly like caching required EnableCaching
3. It shares the same self invocation limitation already familiar from caching
4. It sets up the executor and thread pool topics covered right after this one

