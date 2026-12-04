# Custom Executor

*Spring Boot & Microservices › Asynchronous Processing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-18-asynchronous-processing/spring-boot-microservices-a-to-z-custom-executor

*A custom executor lets an application define multiple distinct named thread pools instead of relying on one shared pool for every kind of async work.*

![One shared pool for every kind of work replaced by separate named executors producing isolated failure domains per work type](../images/spring-boot-microservices-a-to-z-custom-executor/1788107907398-715667169.png)

---

## 1. What is a Custom Executor?

A custom executor is a specifically named thread pool bean referenced by a particular async method rather than relying on whatever the default executor happens to be.

This builds directly on the thread pool earlier in this module but introduces the ability to define several distinct pools instead of just one.

An async method specifies exactly which named executor it should use rather than sharing the same pool as every other async method.

This becomes especially valuable once different kinds of async work have different performance characteristics.

> 💡 **Definition**
> 
> A custom executor is a specifically named thread pool bean that a particular async method references directly rather than sharing one single pool with every other kind of work.

---

## 2. Why Custom Executors Matter

A single shared thread pool treats every kind of async work identically even though different work types often behave very differently.

Separate named executors let each kind of work be sized and isolated according to its own actual needs.

### What Custom Executors Provide

- Independent sizing for each distinct kind of async work
- Isolation so one slow work type cannot starve threads needed by another
- A clear name identifying exactly which pool handles which kind of work
- A natural extension of the thread pool earlier in this module

---

## 3. Analogy: Separate Hospital Staff Pools

Think of custom executors like a hospital keeping a dedicated emergency room staff pool completely separate from its routine checkup staff pool rather than sharing one single pool where a flood of routine appointments could leave nobody available for an actual emergency.

> 💡 **Analogy**
> 
> A hospital sharing one staff pool between the emergency room and routine checkups risks a flood of routine appointments leaving nobody free for a genuine emergency. Separate dedicated pools protect each from the other's demand entirely. Custom executors play that exact same protective role for different kinds of async work.

![A hospital with a dedicated emergency room staff pool completely separate from a dedicated routine checkup staff pool](../images/spring-boot-microservices-a-to-z-custom-executor/1788107907949-888088779.png)

---

## 4. Core Concepts

A few core ideas define how custom executors work in practice.

### 4.1 Multiple Named Beans

Several distinct executor beans can be defined each with its own specific name and its own specific sizing.

### 4.2 Referenced By Name

A specific async method references one particular named executor directly rather than relying on whatever executor is configured as the default.

### 4.3 Bulkhead Style Isolation

Separating pools this way isolates failure domains so one overwhelmed work type cannot starve threads needed by another.

![Core custom executor ideas including multiple named beans referenced by name on a specific async method and bulkhead style isolation between work types](../images/spring-boot-microservices-a-to-z-custom-executor/1788107908514-252513299.png)

---

## 5. How It Works

An async method pointing at a specific bean name is what routes work to the correct dedicated pool.

1. An async method specifies a named executor explicitly
2. Spring looks up that specific bean by name
3. The work runs on that dedicated pool rather than any other configured executor
4. A different async method pointing at a different name runs entirely separately

![An async method specifying a named executor with Spring looking up that specific bean so the work runs on that dedicated pool only](../images/spring-boot-microservices-a-to-z-custom-executor/1788107909099-536317607.png)

---

## 6. Architecture & Components

Custom executors extend the exact same building blocks earlier in this module.

- ThreadPoolTaskExecutor as the underlying implementation for each named pool
- Async accepting a bean name to select a specific executor
- AsyncConfigurer still defining the default fallback executor
- Task executor covered in the next topic as the broader interface these beans implement

| Approach | Isolation |
|---|---|
| Single shared executor | No isolation between different work types |
| Multiple custom named executors | Each work type isolated from the others |

---

## 7. Setup & Configuration

Two separate named executor beans give each kind of work its own dedicated pool.

**java**

```java
@Bean("emailExecutor")
public Executor emailExecutor() { ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor(); executor.setCorePoolSize(5); executor.initialize(); return executor;
} @Bean("reportExecutor")
public Executor reportExecutor() { ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor(); executor.setCorePoolSize(2); executor.initialize(); return executor;
}
```

This registers two distinct named pools each sized independently for the specific kind of work it is meant to handle.

---

## 8. Basic Implementation

An async method references a specific named executor directly by passing its bean name.

**java**

```java
@Async("emailExecutor")
public void sendConfirmationEmail(Order order) { emailService.send(order.getCustomerEmail(), "Order confirmed");
}
```

This method now runs exclusively on the dedicated email executor pool rather than sharing threads with any other kind of async work.

---

## 9. Advanced Concepts

Isolation matters once one type of work has very different performance characteristics from another.

### 9.1 The Starvation Risk Under A Single Pool

Slow report generation work flooding a single shared pool can leave no threads available for latency sensitive work like sending a confirmation email.

### 9.2 Separate Pools Prevent This

Separate dedicated pools protect each work type from the other ensuring a flood of one kind of work never starves a different more urgent kind.

![Slow report generation flooding a shared pool starving latency sensitive work compared to separate dedicated pools protecting each work type](../images/spring-boot-microservices-a-to-z-custom-executor/1788107909698-551947983.png)

---

## 10. Practical / Real-World Usage

An ecommerce platform shows exactly why separate pools protect different kinds of work from each other.

- An ecommerce platform runs both email notifications and heavy report generation asynchronously
- A dedicated email executor pool handles latency sensitive notifications
- A separate dedicated report executor pool handles the slower heavier work
- A flood of report generation requests never starves the email pool of available threads

![An ecommerce platform with a dedicated email executor pool and a separate dedicated report executor pool](../images/spring-boot-microservices-a-to-z-custom-executor/1788107910248-504933539.png)

---

## 11. Error Handling & Troubleshooting

Most custom executor related problems come from misnamed beans or accidentally sharing a pool that should be isolated.

| Problem | Likely Cause | Fix |
|---|---|---|
| An async method still uses the default executor unexpectedly | The bean name passed to Async does not match any registered bean | Verify the bean name matches exactly as shown in the setup section |
| Latency sensitive work slows down under heavy background load | Both kinds of work still share the same single executor | Separate them into distinct named executors as covered in the advanced section |
| A new named executor bean is never picked up | The configuration class defining it is not registered as a Spring bean | Verify the configuration class is properly annotated and scanned |
| Two async methods appear to interfere with each other | Both reference the same executor name when they should be isolated | Assign each a distinct executor as covered earlier |

> **Note**
> 
> Isolate different kinds of async work into separate named executors. A single shared pool lets a flood of slow work starve threads a more urgent work type needs.

---

## 12. Testing Performance & Security

### Testing

Verify that an async method runs on the specific named executor it was configured to use.

### Performance

Isolating work types into separate pools directly prevents one type from degrading the performance of another under real load.

### Security

Isolation also limits how far a resource exhaustion issue in one work type can spread since a separate pool cannot be starved by an unrelated flood of work.

---

## 13. Best Practices

- Define separate named executors for kinds of work with different characteristics
- Reference each async method's intended executor explicitly by name
- Size each named pool independently based on its own specific workload
- Reserve a shared default executor for uniform low risk work
- Monitor each named pool independently to validate its own sizing over time

### Key Takeaway

1. A custom executor is a specifically named pool referenced by a particular async method
2. Multiple named executors provide bulkhead style isolation between work types
3. This prevents one slow work type from starving threads a more urgent type needs
4. It builds directly on the thread pool earlier in this module

