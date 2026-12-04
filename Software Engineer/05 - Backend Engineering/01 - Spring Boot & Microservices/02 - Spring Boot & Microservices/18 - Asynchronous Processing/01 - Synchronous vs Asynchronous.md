# Synchronous vs Asynchronous

*Spring Boot & Microservices › Asynchronous Processing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-18-asynchronous-processing/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous

*Synchronous work makes the caller wait for a result before continuing while asynchronous work lets the caller continue immediately while the result arrives later.*

![A caller invoking work where synchronous blocks and waits while asynchronous continues immediately](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous/1788107309635-63291357.png)

---

## 1. What is Synchronous vs Asynchronous?

Synchronous execution means the caller blocks and waits until the invoked work finishes before moving on to anything else.

Asynchronous execution means the caller continues immediately while the invoked work runs separately often on another thread.

This is the foundational distinction the rest of this module builds on starting with the concrete Async annotation covered in the next topic.

Choosing between the two is a deliberate design decision rather than a default that always applies.

> 💡 **Definition**
> 
> Synchronous work blocks the caller until it finishes while asynchronous work lets the caller continue immediately with the result delivered separately later.

---

## 2. Why This Distinction Matters

Every method call in an application is either synchronous or asynchronous and that choice directly shapes how responsive a system feels.

Understanding when each approach helps avoids reaching for asynchronous processing where it adds complexity without real benefit.

### What Understanding This Distinction Provides

- Clarity on when a caller needs to wait for a result
- A foundation for recognizing slow IO bound work worth moving off the main thread
- Awareness that asynchronous processing adds real complexity worth weighing deliberately
- The conceptual groundwork for the Async annotation covered in the next topic

---

## 3. Analogy: Ordering Food At A Counter

Think of synchronous work like standing at a counter waiting for your food order before doing anything else while asynchronous work is like getting a buzzer and sitting down so you can do other things until it goes off.

> 💡 **Analogy**
> 
> Standing at the counter waiting is synchronous since you cannot do anything else until the food arrives. Taking a buzzer and sitting down is asynchronous since you continue with your day and get notified once the order is ready. This exact same choice applies to how a method call handles slow work.

![A customer ordering food either standing at the counter waiting or getting a buzzer and sitting down instead](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous/1788107310184-466644070.png)

---

## 4. Core Concepts

A few core ideas define when each approach fits.

### 4.1 Blocking Versus Non Blocking

Synchronous calls block the caller while asynchronous calls let the caller continue without waiting.

### 4.2 Best Suited To IO Bound Work

Asynchronous processing shines for slow IO bound work such as sending an email or calling an external service.

### 4.3 Adds Real Complexity

Asynchronous code introduces genuine complexity around thread management and exception handling that synchronous code does not need to deal with.

![Core ideas including blocking versus non blocking best suited to IO bound work and adds real complexity to manage](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous/1788107310751-248191636.png)

---

## 5. How It Works

Asynchronous work hands execution off to a background thread while the caller moves ahead immediately.

1. Asynchronous work is submitted somewhere in the application
2. A background thread picks up that work separately
3. The original caller continues right away without waiting
4. The result is delivered later once the background work finishes

![Asynchronous work submitted with a background thread picking it up while the caller continues right away and the result is delivered later](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous/1788107311334-11993801.png)

---

## 6. Architecture & Components

This distinction sets up every remaining topic in this module.

- The Async annotation covered in the next topic as the concrete Spring mechanism
- Thread pools covered later in this module managing the background threads involved
- CompletableFuture covered later in this module representing a result that will arrive later
- Async exception handling covered later in this module addressing failures on a background thread

| Approach | Caller Behavior |
|---|---|
| Synchronous | Blocks and waits for the result |
| Asynchronous | Continues immediately without waiting |

---

## 7. Setup & Configuration

A synchronous method call is simply an ordinary method call with no special configuration.

**java**

```java
public void sendConfirmationEmail(Order order) { emailService.send(order.getCustomerEmail(), "Order confirmed");
}
```

This call blocks the caller for the entire duration of sending the email since nothing marks it as asynchronous yet.

---

## 8. Basic Implementation

A conceptual asynchronous version hands the same work off to a separate thread before the concrete Async annotation is introduced in the next topic.

**java**

```java
new Thread(() -> emailService.send(order.getCustomerEmail(), "Order confirmed")).start();
```

This manually starts a new thread to run the email sending work letting the calling code continue immediately without waiting for it to finish.

---

## 9. Advanced Concepts

Asynchronous processing does not benefit every kind of work equally.

### 9.1 CPU Bound Work Gains Little

Work that already saturates the processor with genuine computation gains little from an asynchronous approach since the processor is the actual bottleneck either way.

### 9.2 IO Bound Work Gains A Lot

Work that spends most of its time waiting on network or disk activity gains significantly from running asynchronously since the processor sits idle during that wait.

![CPU bound work already saturating the processor gaining little from asynchronous processing compared to IO bound work gaining a lot](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous/1788107311917-793215986.png)

---

## 10. Practical / Real-World Usage

A confirmation email during checkout shows exactly why asynchronous processing improves the user experience here.

- An order is placed by a customer during checkout
- The confirmation email is sent asynchronously rather than blocking the request
- The customer sees an instant response confirming the order
- The email itself arrives moments later without the customer ever noticing a delay

![An order placed by a customer with the confirmation email sent asynchronously so the customer sees an instant response](../images/spring-boot-microservices-a-to-z-synchronous-vs-asynchronous/1788107312467-941210773.png)

---

## 11. Error Handling & Troubleshooting

Most problems around this distinction come from choosing the wrong approach for the actual workload.

| Problem | Likely Cause | Fix |
|---|---|---|
| A request feels slow despite fast underlying logic | Slow IO bound work is running synchronously and blocking the caller | Move that specific work to run asynchronously as covered in this topic |
| Asynchronous code adds complexity without any real benefit | The underlying work was CPU bound rather than IO bound | Keep CPU bound work synchronous as covered in the advanced section |
| Errors from background work go unnoticed | No explicit handling exists for exceptions on a background thread | Address this directly in the async exception handling topic later in this module |
| A caller needs a result immediately but code is written asynchronously | The wrong execution model was chosen for that specific use case | Use synchronous execution whenever the caller needs the result right away |

> **Note**
> 
> Asynchronous processing is not automatically faster. It helps for slow IO bound work but adds complexity without much benefit for CPU bound work.

---

## 12. Testing Performance & Security

### Testing

Verify that asynchronous work runs in the background and that the caller is not accidentally blocked waiting for it.

### Performance

Asynchronous processing improves perceived responsiveness for IO bound work but adds thread management overhead that must be accounted for.

### Security

Background work still needs the same security context as the original request which is a consideration explored more fully in later topics of this module.

---

## 13. Best Practices

- Reserve asynchronous processing for slow IO bound work
- Keep CPU bound work synchronous unless there is a specific concurrency benefit
- Weigh the added complexity of asynchronous code against its actual benefit
- Plan explicitly for how exceptions on a background thread will be handled
- Choose the execution model deliberately rather than defaulting to one approach everywhere

### Key Takeaway

1. Synchronous work blocks the caller while asynchronous work continues immediately
2. Asynchronous processing shines for slow IO bound work rather than CPU bound work
3. It adds real complexity around threads and exception handling worth weighing deliberately
4. This distinction is the foundation the rest of this module builds on

