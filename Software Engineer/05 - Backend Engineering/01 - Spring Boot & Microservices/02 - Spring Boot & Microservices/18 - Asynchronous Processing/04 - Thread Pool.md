# Thread Pool

*Spring Boot & Microservices › Asynchronous Processing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-18-asynchronous-processing/spring-boot-microservices-a-to-z-thread-pool

*A thread pool replaces the unbounded default executor with a properly bounded set of reusable threads giving predictable resource usage under real load.*

![The unbounded default executor risk replaced by a bounded thread pool producing predictable resource usage under load](../images/spring-boot-microservices-a-to-z-thread-pool/1788107581595-103132228.png)

---

## 1. What is a Thread Pool?

A thread pool is a bounded set of reusable threads used to run background work rather than creating a fresh thread for every single task.

Spring's ThreadPoolTaskExecutor is the concrete production ready alternative to the risky default executor.

It exposes several key settings including core pool size max pool size queue capacity and keep alive time that together shape exactly how it behaves under load.

This directly addresses the unbounded thread creation risk already flagged as a genuine production concern.

> 💡 **Definition**
> 
> A thread pool is a bounded set of reusable threads with configurable sizing settings replacing the unbounded default executor.

---

## 2. Why Thread Pools Matter

The unbounded default executor creates a genuine resource exhaustion risk once traffic grows.

A properly configured thread pool bounds that growth while still handling normal and surge traffic gracefully.

### What Thread Pools Provide

- Reused threads instead of a brand new thread for every single task
- A predictable upper bound on resource usage under sustained load
- A queue that absorbs a temporary burst before growing the pool further
- The production ready foundation the custom executor topic later in this module builds on

---

## 3. Analogy: A Plumbing Company's Core Crew

Think of a thread pool like a plumbing company with a fixed core crew handling routine job volume calling in a few extra temp workers during a surge and letting jobs beyond that capacity wait in a queue rather than descending into chaos.

> 💡 **Analogy**
> 
> Hiring a brand new one time contractor for every job as the default executor's behavior quickly becomes chaotic and expensive under real demand. A core crew with a few extra temps for surges and a queue for genuine overflow handles that same demand far more sustainably. A thread pool plays that exact same structured role.

![A plumbing company with a fixed core crew handling routine volume calling in extra temp workers during a surge with excess jobs waiting in a queue](../images/spring-boot-microservices-a-to-z-thread-pool/1788107582166-398713449.png)

---

## 4. Core Concepts

A few core settings define exactly how a thread pool behaves under load.

### 4.1 Core Pool Size

The core pool size represents the number of threads kept alive to handle routine everyday volume.

### 4.2 Max Pool Size

The max pool size caps how far the pool can grow during a genuine surge in demand.

### 4.3 Queue Capacity

The queue capacity holds overflow tasks temporarily before the pool grows beyond its core size at all.

![Core thread pool ideas including core pool size handling routine volume max pool size capping growth during a surge and queue capacity holding overflow](../images/spring-boot-microservices-a-to-z-thread-pool/1788107582732-91975501.png)

---

## 5. How It Works

A submitted task moves through a specific sequence of decisions before it is either run or rejected.

1. A new task is submitted to the thread pool
2. If a core thread is available the task runs on it immediately
3. Once core threads are busy the task is queued first rather than immediately growing the pool
4. Only once the queue is also full does the pool create an extra thread up to its configured maximum

![A task submitted running immediately on an available core thread or queued first once core threads are busy with an extra thread created up to max only once the queue is full](../images/spring-boot-microservices-a-to-z-thread-pool/1788107583332-125596085.png)

---

## 6. Architecture & Components

A thread pool plugs directly into the Async and AsyncConfigurer mechanisms.

- AsyncConfigurer as the place a thread pool is registered
- ThreadPoolTaskExecutor as Spring's concrete production ready implementation
- A rejection policy handling tasks that arrive once the pool and queue are both saturated
- Custom executor covered later in this module for naming and defining multiple distinct pools

| Setting | Purpose |
|---|---|
| Core pool size | Threads kept alive for routine volume |
| Max pool size | Upper bound during a genuine surge |
| Queue capacity | Overflow buffer before the pool grows |

---

## 7. Setup & Configuration

A ThreadPoolTaskExecutor bean configures each of the core sizing settings explicitly.

**java**

```java
@Bean
public Executor taskExecutor() { ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor(); executor.setCorePoolSize(5); executor.setMaxPoolSize(10); executor.setQueueCapacity(100); executor.initialize(); return executor;
}
```

This configures a pool that keeps five core threads alive can grow up to ten under a surge and buffers up to one hundred queued tasks before that growth happens.

---

## 8. Basic Implementation

Registering this executor through AsyncConfigurer makes it the default for every Async annotated method.

**java**

```java
@Configuration
public class AsyncConfig implements AsyncConfigurer { @Override public Executor getAsyncExecutor() { return taskExecutor(); }
}
```

Every Async annotated method elsewhere now runs through this properly bounded thread pool rather than the risky unbounded default.

---

## 9. Advanced Concepts

Sizing a thread pool correctly depends heavily on the nature of the actual workload.

### 9.1 Sizing For CPU Bound Work

A CPU bound workload benefits from a small pool sized close to the number of available CPU cores since more threads simply compete for the same limited processing capacity.

### 9.2 Sizing For IO Bound Work

An IO bound workload tolerates a much larger pool since threads spend most of their time waiting rather than actively using the processor.

![A CPU bound workload sized close to the number of CPU cores compared to an IO bound workload tolerating a much larger pool since threads mostly wait](../images/spring-boot-microservices-a-to-z-thread-pool/1788107583899-260524685.png)

---

## 10. Practical / Real-World Usage

An email notification service shows a properly tuned thread pool handling real traffic spikes gracefully.

- An email notification service handles a IO bound workload
- A thread pool is tuned specifically for that IO bound nature
- Performance stays steady even during sudden traffic spikes
- No uncontrolled thread growth risk for the default executor exists here

![An email notification service under load with a thread pool tuned for its IO bound workload delivering steady performance during traffic spikes](../images/spring-boot-microservices-a-to-z-thread-pool/1788107584466-490919366.png)

---

## 11. Error Handling & Troubleshooting

Most thread pool related problems come from sizing that does not match the actual workload.

| Problem | Likely Cause | Fix |
|---|---|---|
| Tasks are rejected under moderate load | Both the pool and its queue are undersized for actual demand | Increase max pool size or queue capacity as covered in the core concepts section |
| The pool never seems to grow beyond its core size | The queue absorbs all overflow before growth is ever needed which may be expected | Verify this matches the intended behavior for the workload |
| CPU bound work performs worse with more threads | The pool is oversized for a CPU bound workload as covered in the advanced section | Reduce the pool size closer to the number of CPU cores |
| IO bound work feels artificially throttled | The pool is undersized for a workload that mostly waits rather than computes | Increase the pool size as covered in the advanced section for IO bound work |

> **Note**
> 
> Size a thread pool based on whether the workload is CPU bound or IO bound. The same pool size that works well for one can perform poorly for the other.

---

## 12. Testing Performance & Security

### Testing

Verify a thread pool behaves correctly under simulated load including how it handles the queue filling up and reaching its maximum size.

### Performance

Correctly sizing a thread pool for the actual workload type directly determines whether it performs well or poorly under real traffic.

### Security

A properly bounded thread pool itself acts as a defense against uncontrolled resource consumption compared to the unbounded default.

---

## 13. Best Practices

- Always configure an explicit thread pool rather than relying on the default executor
- Size the pool based on whether the workload is CPU bound or IO bound
- Configure a reasonable queue capacity to absorb temporary bursts
- Set a sensible max pool size to bound growth during a genuine surge
- Monitor pool utilization under real production traffic to validate sizing choices

### Key Takeaway

1. A thread pool replaces the risky unbounded default executor
2. Core pool size max pool size and queue capacity together shape its behavior under load
3. Sizing should match whether the workload is CPU bound or IO bound
4. It forms the production ready foundation the remaining topics in this module build on

