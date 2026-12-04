# Async Executor

*Spring Boot & Microservices › Asynchronous Processing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-18-asynchronous-processing/spring-boot-microservices-a-to-z-async-executor

*An async executor is the component that runs the background work behind an Async annotated method and its default implementation carries a real production risk worth understanding.*

![An async method called with an executor running the background work since no executor means no real background thread](../images/spring-boot-microservices-a-to-z-async-executor/1788107497960-462517985.png)

---

## 1. What is an Async Executor?

An async executor is the component responsible for running the work behind an Async annotated method.

Spring Boot provides a default implementation called SimpleAsyncTaskExecutor automatically if no other executor is configured.

That default implementation creates a brand new thread for every single task rather than reusing threads from a pool.

This behavior is exactly what the thread pool and custom executor topics covered right after this one address directly.

> 💡 **Definition**
> 
> An async executor is the component that runs the background work behind an Async annotated method with SimpleAsyncTaskExecutor as Spring's unbounded default.

---

## 2. Why Understanding The Async Executor Matters

Simply adding Async to a method is not the whole story since something specific has to execute that background work.

Spring's default executor is convenient to get started with but carries a genuine risk that only shows up under real production traffic.

### What Understanding The Executor Provides

- Clarity on what runs the work behind every Async call
- Early warning about the default executor's lack of any bound on thread creation
- The motivation for the thread pool covered right after this topic
- A foundation for defining a custom executor covered later in this module

---

## 3. Analogy: A Brand New Taxi Every Time

Think of Spring's default executor like calling a brand new one time use taxi for every single errand rather than relying on a small reused company fleet that gets sent out again and again.

> 💡 **Analogy**
> 
> Calling a fresh taxi every single time works fine for occasional errands but becomes expensive and chaotic once errands pile up constantly. A small reused company fleet handles that same volume far more sustainably. The default executor behaves exactly like the taxi approach under real load.

![A person needing constant errands calling a brand new one time taxi every time compared to using a small reused company fleet instead](../images/spring-boot-microservices-a-to-z-async-executor/1788107498533-911027010.png)

---

## 4. Core Concepts

A few core ideas define exactly why the default executor is risky in production.

### 4.1 Default SimpleAsyncTaskExecutor

The default SimpleAsyncTaskExecutor creates a new thread for every single task rather than reusing existing threads.

### 4.2 No Bounds By Default

This default executor places no limit on how many threads it will create leaving thread creation effectively unbounded.

### 4.3 Overridable Through AsyncConfigurer

Implementing AsyncConfigurer lets an application override the default with a properly bounded executor instead.

![Core executor ideas including default SimpleAsyncTaskExecutor creating a new thread each time no bounds by default and overridable through AsyncConfigurer](../images/spring-boot-microservices-a-to-z-async-executor/1788107499100-829548394.png)

---

## 5. How It Works

Whenever no custom executor is configured Spring falls back to its unbounded default.

1. An async method is called by application code
2. Spring looks for a configured executor to run it
3. If none exists it falls back to the default SimpleAsyncTaskExecutor
4. That default creates a brand new thread for this specific task with no reuse

![An async method called with Spring looking for an executor falling back to the default SimpleAsyncTaskExecutor which creates a brand new thread with no reuse](../images/spring-boot-microservices-a-to-z-async-executor/1788107499682-122560398.png)

---

## 6. Architecture & Components

The executor sits directly underneath every Async annotated method.

- Async relying entirely on an executor to run its work
- AsyncConfigurer as the interface used to override the default
- Thread pools covered in the next topic as the proper production ready alternative
- Custom executors covered later in this module for naming and tuning specific pools

| Executor | Thread Behavior |
|---|---|
| Default SimpleAsyncTaskExecutor | New thread created per task with no bound |
| A configured thread pool | Threads reused within a bounded limit |

---

## 7. Setup & Configuration

AsyncConfigurer overrides the default executor with an explicit implementation.

**java**

```java
@Configuration
public class AsyncConfig implements AsyncConfigurer { @Override public Executor getAsyncExecutor() { return new ThreadPoolTaskExecutor(); }
}
```

This is the entry point for replacing the risky default executor though the full thread pool configuration is covered in detail in the next topic.

---

## 8. Basic Implementation

Without any custom configuration an Async method simply relies on the default executor.

**java**

```java
@Async
public void sendConfirmationEmail(Order order) { emailService.send(order.getCustomerEmail(), "Order confirmed");
}
```

With no AsyncConfigurer defined this method runs on a brand new thread created by the default executor every single time it is called.

---

## 9. Advanced Concepts

The default executor's lack of bounds becomes a genuine problem specifically under real traffic.

### 9.1 Behavior Under Traffic Spikes

When traffic spikes the default executor keeps creating new threads without any limit since it has no concept of a maximum.

### 9.2 The Resource Exhaustion Risk

Unbounded thread creation under sustained load risks exhausting available system resources which a properly bounded thread pool covered next avoids entirely.

![Traffic spiking under real load causing unbounded thread creation with the default executor and a real risk of resource exhaustion](../images/spring-boot-microservices-a-to-z-async-executor/1788107500248-348868915.png)

---

## 10. Practical / Real-World Usage

A production service left with the default executor unchanged shows exactly why this default deserves attention before shipping.

- A production service handles real customer traffic
- The default executor is still active and unchanged from its out of the box configuration
- As traffic grows the thread count grows unbounded right alongside it
- This risk is exactly what motivates configuring a proper thread pool as covered next

![A production service under real load with the default executor still active and thread count growing unbounded with traffic](../images/spring-boot-microservices-a-to-z-async-executor/1788107500816-672262301.png)

---

## 11. Error Handling & Troubleshooting

Most executor related problems come from leaving the risky default unchanged in production.

| Problem | Likely Cause | Fix |
|---|---|---|
| Thread count grows unexpectedly under load | The default SimpleAsyncTaskExecutor has no bound on thread creation | Configure a proper thread pool as covered in the next topic |
| System resources degrade under sustained async traffic | Unbounded thread creation from the default executor | Override the default via AsyncConfigurer as shown in the setup section |
| Async performance is inconsistent across environments | No explicit executor configuration exists anywhere | Define an explicit executor rather than relying on the implicit default |
| A custom executor seems to have no effect | AsyncConfigurer was not implemented or not picked up as a bean | Verify the configuration class is correctly registered as a Spring bean |

> **Note**
> 
> Never leave the default SimpleAsyncTaskExecutor unchanged in a production application. Its unbounded thread creation is a genuine resource exhaustion risk under real traffic.

---

## 12. Testing Performance & Security

### Testing

Verify which executor runs an Async annotated method especially after introducing a custom AsyncConfigurer.

### Performance

The default executor's per task thread creation overhead becomes noticeable at meaningful volume which a reused thread pool avoids.

### Security

Uncontrolled thread creation can itself become a denial of service risk under adversarial traffic making a bounded executor a genuine security consideration too.

---

## 13. Best Practices

- Never rely on the default SimpleAsyncTaskExecutor in production
- Override the default explicitly through AsyncConfigurer
- Move to a properly bounded thread pool as covered in the next topic
- Monitor thread counts and resource usage under real traffic
- Treat executor configuration as a required production readiness step

### Key Takeaway

1. An async executor is what runs the work behind an Async method
2. Spring's default executor creates an unbounded new thread per task
3. AsyncConfigurer is the mechanism used to override that risky default
4. This directly motivates the thread pool topic covered right after this one

