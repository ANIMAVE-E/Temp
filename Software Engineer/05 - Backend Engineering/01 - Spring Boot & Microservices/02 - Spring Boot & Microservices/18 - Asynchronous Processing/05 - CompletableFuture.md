# CompletableFuture

*Spring Boot & Microservices › Asynchronous Processing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-18-asynchronous-processing/spring-boot-microservices-a-to-z-completablefuture

*CompletableFuture lets an async method return a result to the caller rather than only supporting the fire and forget void style shown earlier in this module.*

![An async method needing to return a result with a CompletableFuture returned immediately and the actual result arriving later](../images/spring-boot-microservices-a-to-z-completablefuture/1788107737318-846123973.png)

---

## 1. What is CompletableFuture?

CompletableFuture is a return type representing a result that will become available at some point in the future rather than immediately.

It gives an Async annotated method a way to hand a result back to its caller instead of the void style which discards any return value entirely.

Unlike the older plain Future interface CompletableFuture supports chaining transformations and registering non blocking callbacks.

What happens when a CompletableFuture returning method throws an exception is covered fully in the next topic on async exception handling.

> 💡 **Definition**
> 
> CompletableFuture is a return type representing a result that becomes available later supporting chaining and non blocking callbacks unlike the older plain Future.

---

## 2. Why CompletableFuture Matters

The void return type works fine for fire and forget work but many async calls need to deliver a result back.

CompletableFuture solves this while still preserving the non blocking benefit of asynchronous execution earlier in this module.

### What CompletableFuture Provides

- A way for an async method to return a meaningful result
- Chainable transformations applied once the result eventually arrives
- Non blocking callback registration as an alternative to blocking on the result
- A natural way to run several independent async calls in parallel and combine them

---

## 3. Analogy: A Coat Check Claim Ticket

Think of CompletableFuture like a claim ticket handed over the moment you check your coat letting you either stand and wait at the counter later or have your name called over the PA once it is ready.

> 💡 **Analogy**
> 
> Standing at the counter waiting defeats much of the point of checking your coat in the first place. Having your name called once it is ready lets you do something else entirely in the meantime. CompletableFuture offers that exact same choice between blocking and a non blocking callback.

![A coat checked at the entry with a claim ticket handed over immediately either standing and waiting at the counter or having a name called over the PA](../images/spring-boot-microservices-a-to-z-completablefuture/1788107737878-649101559.png)

---

## 4. Core Concepts

A few core ideas set CompletableFuture apart from the simpler void return type.

### 4.1 Returns A Result Unlike Void

CompletableFuture carries a result back to the caller unlike the fire and forget void style.

### 4.2 Chainable Transformations

Operations can be chained to transform the eventual result once it becomes available rather than handling it in one single step.

### 4.3 Non Blocking Callbacks

A callback can be registered to run automatically once the result is ready without the caller ever blocking to wait for it.

![Core CompletableFuture ideas including returns a result unlike a void async method chainable transformations and non blocking callbacks](../images/spring-boot-microservices-a-to-z-completablefuture/1788107738446-463963036.png)

---

## 5. How It Works

The future object itself is returned instantly while the actual computation happens separately.

1. An async method returning CompletableFuture is called
2. The future object is returned immediately to the caller
3. A background thread computes the actual result separately
4. The future is completed with that result once the background work finishes

![An async method returning a future immediately while a background thread computes the actual result completing the future once finished](../images/spring-boot-microservices-a-to-z-completablefuture/1788107739031-406583038.png)

---

## 6. Architecture & Components

CompletableFuture builds directly on the Async and thread pool mechanisms.

- Async as the annotation returning this future type
- The thread pool running the background computation
- Async exception handling covered in the next topic for failures inside a future
- The plain Future interface as the older less capable alternative

| Type | Chaining | Callback Support |
|---|---|---|
| Plain Future | No | No |
| CompletableFuture | Yes | Yes |

---

## 7. Setup & Configuration

An async method returns CompletableFuture directly using the same Async annotation.

**java**

```java
@Async
public CompletableFuture<Inventory> checkInventory(Long productId) { return CompletableFuture.completedFuture(inventoryService.check(productId));
}
```

This method returns immediately with a future that the caller can later inspect or compose with additional work.

---

## 8. Basic Implementation

A non blocking callback runs automatically once the result becomes ready.

**java**

```java
checkInventory(productId).thenAccept(inventory -> { log.info("Inventory available {}", inventory.getQuantity());
});
```

This registers a callback that runs once the inventory result is ready without the calling code ever blocking to wait for it.

---

## 9. Advanced Concepts

How a caller consumes a CompletableFuture matters just as much as returning one in the first place.

### 9.1 Blocking On Get Defeats The Purpose

Calling get on a CompletableFuture blocks the caller until the result is ready which defeats much of the non blocking benefit earlier in this module.

### 9.2 Callback Based Composition

Using callback methods instead lets the caller never block at all preserving the full benefit of asynchronous execution.

![Blocking on get defeating the purpose since the caller waits anyway compared to callback based composition where the caller never blocks at all](../images/spring-boot-microservices-a-to-z-completablefuture/1788107739614-112380625.png)

---

## 10. Practical / Real-World Usage

Calling two independent services in parallel shows exactly why CompletableFuture matters beyond a single async call.

- A checkout flow needs results from two independent services
- Both calls are started in parallel as separate futures
- The application waits for both to complete rather than calling them one after another
- The results are combined together once both futures finish

![A checkout flow needing two independent service calls started in parallel as futures with the results combined together once both complete](../images/spring-boot-microservices-a-to-z-completablefuture/1788107740177-75741935.png)

---

## 11. Error Handling & Troubleshooting

Most CompletableFuture related problems come from blocking unnecessarily or mishandling exceptions.

| Problem | Likely Cause | Fix |
|---|---|---|
| The async benefit seems to disappear entirely | The caller immediately calls get and blocks anyway | Use a non blocking callback instead as covered in the advanced section |
| An exception inside the future seems to vanish | No exception handling was registered on the future | Address this directly in the async exception handling topic next |
| Two independent calls still run sequentially | They were started one after another rather than in parallel | Start both futures before waiting on either as shown in the practical usage |
| A callback never runs at all | The future itself was never completed due to an earlier failure | Verify the underlying async method completes or fails the future |

> **Note**
> 
> Calling get on a CompletableFuture blocks the caller just like a synchronous call. Prefer callback based methods to keep the caller non blocking.

---

## 12. Testing Performance & Security

### Testing

Verify that a CompletableFuture returning method delivers the expected result through its callback without the caller blocking.

### Performance

Running independent calls in parallel through separate futures reduces total wait time compared to calling them one after another sequentially.

### Security

The same security context propagation considerations for Async apply equally to work running inside a CompletableFuture.

---

## 13. Best Practices

- Prefer CompletableFuture over void whenever a caller needs a result
- Avoid blocking on get whenever a non blocking callback would work instead
- Run independent async calls in parallel rather than sequentially
- Always plan for exception handling on a CompletableFuture explicitly
- Combine multiple futures deliberately when a caller needs several independent results together

### Key Takeaway

1. CompletableFuture lets an async method return a result unlike void
2. It supports chaining and non blocking callbacks unlike the older plain Future
3. Blocking on get defeats much of the non blocking benefit earlier
4. Running independent calls in parallel and combining them is its standout real use case

