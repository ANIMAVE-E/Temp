# Async Processing

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-async-processing

*Async processing lets a method run on a background thread so the caller can move on without waiting for it to finish.*

![A caller invoking a method that gets handed to a thread pool while the caller continues immediately and the result becomes available later](../images/spring-boot-microservices-a-to-z-async-processing/1788694682911-221691295.png)

---

## 1. What is Async Processing?

Async processing runs a method on a separate thread instead of blocking the calling thread until it finishes.

Spring makes this available through the @Async annotation combined with @EnableAsync.

The previous topic in this module covered thread pools which are exactly what @Async runs its work on.

A method marked @Async returns control to its caller immediately while the real work continues in the background.

This is especially useful for slow operations that do not need to block the response a caller is currently waiting on.

> 💡 **Definition**
> 
> Async processing is a technique where a method executes on a background thread pool instead of the calling thread letting the caller continue without waiting for it to finish.

---

## 2. Why Async Processing Matters

Some work such as sending an email or writing an audit log does not need to block the main request.

Running that work asynchronously frees the request thread to respond faster and handle more concurrent traffic.

### What Async Processing Provides

- Faster perceived response time for the calling request
- Better utilization of request handling threads under load
- A clean way to offload slow non critical work
- Support for combining multiple independent async results together

---

## 3. Analogy: Dropping Off Dry Cleaning

Dropping off a shirt and picking it up later beats standing at the counter waiting for it to be cleaned.

> 💡 **Analogy**
> 
> A customer at a dry cleaner hands over a shirt and receives a claim ticket within seconds. They leave immediately and go about their day while the actual cleaning happens entirely in the background. Later they return with the ticket and collect the finished shirt. Async processing lets a Spring Boot request behave the same way. The request hands off the slow work and immediately returns a response while the real work finishes independently in the background.

![A shirt being dropped off with a claim ticket given so the customer leaves immediately while cleaning happens in the background](../images/spring-boot-microservices-a-to-z-async-processing/1788694683528-583015410.png)

---

## 4. Core Concepts

A handful of pieces work together to make @Async behave correctly.

### 4.1 @EnableAsync

This annotation on a configuration class turns on Spring's support for asynchronous method execution.

### 4.2 @Async

Placing this on a method tells Spring to execute it on a background thread pool rather than the caller's thread.

### 4.3 CompletableFuture Return Types

A void async method offers no way to observe its result. Returning a CompletableFuture lets a caller track completion or combine several async calls together.

### 4.4 AsyncUncaughtExceptionHandler

Since an async method's caller usually cannot catch its exceptions directly a custom handler is needed to log failures that occur inside async work.

---

## 5. How It Works

An @Async method call moves through a distinct execution path compared to a normal method call.

1. A caller invokes a method annotated with @Async
2. Spring intercepts the call through a proxy instead of running it directly
3. The proxy submits the actual work to the configured thread pool
4. The caller receives control back immediately or a pending CompletableFuture
5. The submitted task executes on a pooled worker thread independently
6. Any exception thrown inside that task is routed to the configured exception handler instead of the original caller

---

## 6. Architecture & Components

Async method execution relies on Spring's proxy mechanism together with the executor covered in the previous topic.

- @EnableAsync activating asynchronous method support
- A Spring AOP proxy intercepting calls to @Async methods
- A ThreadPoolTaskExecutor providing the actual worker threads
- An AsyncUncaughtExceptionHandler for exceptions from void async methods

| Return Type | Caller Visibility Into Result |
|---|---|
| void | No visibility at all into success or failure |
| CompletableFuture | Full visibility including result and exception handling |

---

## 7. Setup & Configuration

Enabling async support and pointing it at a named executor is usually just a small configuration bean.

**java**

```java
@Configuration
@EnableAsync
public class AsyncConfig implements AsyncConfigurer {

    @Override
    public Executor getAsyncExecutor() {
        ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
        executor.setCorePoolSize(5);
        executor.setMaxPoolSize(15);
        executor.setThreadNamePrefix("async-task-");
        executor.initialize();
        return executor;
    }

    @Override
    public AsyncUncaughtExceptionHandler getAsyncUncaughtExceptionHandler() {
        return (throwable, method, params) ->
                log.error("Async method {} failed", method.getName(), throwable);
    }
}
```

Implementing AsyncConfigurer lets the application control exactly which executor async methods run on instead of relying on a generic fallback.

---

## 8. Basic Implementation

A simple async method sends a notification without blocking whichever caller triggered it.

**java**

```java
@Service
public class EmailService {

    @Async
    public CompletableFuture<Void> sendWelcomeEmail(String address) {
        // slow email sending logic runs on a background thread
        return CompletableFuture.completedFuture(null);
    }
}
```

The caller can either ignore the returned future entirely or chain onto it to react once the email actually finishes sending.

---

## 9. Advanced Concepts

Two subtleties trip up nearly every team the first time they adopt @Async.

### 9.1 Self Invocation Does Not Work

Calling an @Async method from another method in the exact same class bypasses the proxy entirely and runs synchronously.

### 9.2 Combining Multiple Async Calls

CompletableFuture.allOf lets a caller kick off several independent async operations and wait for all of them to finish together.

---

## 10. Practical / Real-World Usage

Picture an order confirmation endpoint that currently blocks on sending a confirmation email before responding.

- The email sending logic is moved into its own service method annotated with @Async
- The order controller calls that method and returns its own response immediately afterward
- The customer sees a fast response while the email finishes sending moments later in the background
- A configured exception handler logs any email failure without ever affecting the original request

---

## 11. Error Handling & Troubleshooting

Most @Async confusion comes down to proxy mechanics or unhandled background exceptions.

| Problem | Likely Cause | Fix |
|---|---|---|
| An @Async method runs synchronously anyway | It was called from within the exact same class bypassing the proxy | Move the method to a separate bean and inject that bean instead |
| Exceptions from an async method disappear silently | The method returns void with no configured exception handler | Return a CompletableFuture or configure an AsyncUncaughtExceptionHandler |
| Async tasks pile up under load | The backing executor is undersized for real concurrent demand | Tune the executor using the thread pool guidance from the previous topic |

> **Note**
> 
> A void async method that throws an exception fails silently unless a custom exception handler is explicitly configured.

---

## 12. Testing Performance & Security

### Testing

Test async methods by waiting on their returned CompletableFuture rather than asserting immediately after the call returns.

### Performance

Moving slow non critical work off the request thread directly improves perceived response time under load.

### Security

Propagate the correct security context into async tasks explicitly since it does not carry over to a new thread automatically.

---

## 13. Best Practices

- Return a CompletableFuture instead of void whenever the result or failure actually matters
- Always configure a dedicated executor rather than relying on a generic default
- Never call an @Async method from within the same class expecting it to run asynchronously
- Log every exception surfaced through the uncaught exception handler
- Reserve async processing for work that genuinely does not need to block the caller

### Key Takeaway

1. Async processing runs a method on a background thread pool instead of the caller's thread
2. @EnableAsync and @Async together with a proper executor make this possible
3. Self invocation and unhandled exceptions are the two most common pitfalls
4. This technique builds directly on the thread pool concepts from the previous topic

