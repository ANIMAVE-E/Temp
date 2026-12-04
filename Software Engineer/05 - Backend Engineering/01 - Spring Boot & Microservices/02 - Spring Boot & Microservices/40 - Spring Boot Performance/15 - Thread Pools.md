# Thread Pools

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-thread-pools

*A thread pool keeps a fixed set of worker threads ready to execute tasks instead of creating a new thread for every single task.*

![A task being submitted to a thread pool and executed by a worker thread before the task completes](../images/spring-boot-microservices-a-to-z-thread-pools/1788694681643-444835557.png)

---

## 1. What is a Thread Pool?

A thread pool is a managed group of worker threads that execute submitted tasks from a shared queue.

Creating a brand new thread for every piece of work is expensive and does not scale under real concurrent load.

The previous few topics in this module focused on database and caching performance. Thread pools shift focus to concurrency itself.

Spring's ThreadPoolTaskExecutor is the standard way to configure a thread pool inside a Spring Boot application.

The next topic in this module builds directly on thread pools to cover asynchronous processing with @Async.

> 💡 **Definition**
> 
> A thread pool is a fixed group of reusable worker threads that execute submitted tasks from a queue instead of spawning a brand new thread for each task.

---

## 2. Why Thread Pools Matter

Creating and destroying a thread carries real overhead in memory and CPU time.

An unbounded number of threads can also exhaust system resources and actually slow an application down instead of speeding it up.

### What Thread Pools Provide

- Reused threads instead of expensive thread creation per task
- A bounded ceiling on concurrent work protecting system resources
- A queue that absorbs bursts of work without immediately overwhelming the system
- A configurable policy for what happens when the pool is completely full

---

## 3. Analogy: A Call Center With A Fixed Number Of Agents

A call center with too few agents leaves callers waiting while one with the right number of agents handles calls smoothly.

> 💡 **Analogy**
> 
> A call center employs a fixed number of agents ready to answer incoming calls. When every agent is busy new calls wait briefly in a queue instead of being dropped outright. If the queue itself fills up completely new callers might hear a busy signal rather than waiting forever. A thread pool manages application work the exact same way. A bounded number of worker threads handle tasks from a queue and a rejection policy decides what happens once both the workers and the queue are completely full.

![A call arriving and either being answered immediately by a free agent or waiting in a queue when every agent is busy](../images/spring-boot-microservices-a-to-z-thread-pools/1788694682250-87917343.png)

---

## 4. Core Concepts

Spring's ThreadPoolTaskExecutor exposes a small set of properties that shape its entire behavior.

### 4.1 Core Pool Size

This is the number of worker threads the pool keeps alive at all times even when idle.

### 4.2 Max Pool Size

This is the absolute ceiling on how many worker threads the pool will ever create under heavy load.

### 4.3 Queue Capacity

Tasks beyond the core pool size wait in this queue before an additional thread up to the max size gets created.

### 4.4 Rejection Policy

A RejectedExecutionHandler decides what happens to a task submitted when both the pool and its queue are already full.

---

## 5. How It Works

A ThreadPoolTaskExecutor makes a consistent set of decisions for every submitted task.

1. A task is submitted to the executor
2. If a core thread is idle the task runs immediately on that thread
3. If every core thread is busy the task is placed into the queue
4. If the queue is also full a new thread is created up to the configured max pool size
5. If the pool is at max size and the queue is full the rejection policy takes over
6. A completed thread returns to the pool ready to pick up the next queued task

---

## 6. Architecture & Components

A handful of collaborating pieces make up the executor as a whole.

- The pool of worker threads themselves
- A blocking queue holding tasks waiting for a free thread
- A RejectedExecutionHandler defining overflow behavior
- Metrics exposing active thread count and queue size through Actuator

| Setting | Effect |
|---|---|
| Low core pool size | Fewer idle threads but slower burst response |
| High max pool size | More burst capacity at the cost of more memory |
| Large queue capacity | More buffering but delayed rejection signals |
| Small queue capacity | Faster rejection signals but less buffering |

---

## 7. Setup & Configuration

A ThreadPoolTaskExecutor is usually configured explicitly as a Spring bean.

**java**

```java
@Configuration
public class ExecutorConfig {

    @Bean
    public ThreadPoolTaskExecutor taskExecutor() {
        ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
        executor.setCorePoolSize(10);
        executor.setMaxPoolSize(25);
        executor.setQueueCapacity(100);
        executor.setThreadNamePrefix("order-task-");
        executor.initialize();
        return executor;
    }
}
```

Setting a clear thread name prefix makes thread dumps and logs much easier to read during a real investigation.

---

## 8. Basic Implementation

Submitting work directly to the configured executor is straightforward once the bean exists.

**java**

```java
@Service
public class NotificationService {

    private final ThreadPoolTaskExecutor taskExecutor;

    public NotificationService(ThreadPoolTaskExecutor taskExecutor) {
        this.taskExecutor = taskExecutor;
    }

    public void notifyCustomer(Order order) {
        taskExecutor.execute(() -> sendEmail(order));
    }

    private void sendEmail(Order order) {
        // slow email sending logic runs on a pooled worker thread
    }
}
```

The email sending work runs on a pooled worker thread instead of blocking the original request thread that called notifyCustomer.

---

## 9. Advanced Concepts

Two decisions matter most once a thread pool moves from a default configuration into real production tuning.

### 9.1 Sizing For CPU Bound Versus IO Bound Work

CPU bound work benefits from a pool size close to the number of available cores while IO bound work waiting on network calls can support a much larger pool.

### 9.2 Choosing A Rejection Policy Deliberately

The default AbortPolicy throws an exception on overflow while CallerRunsPolicy instead slows down the submitting thread which can act as natural backpressure.

---

## 10. Practical / Real-World Usage

Picture a service sending notification emails that occasionally floods the default executor during a marketing campaign.

- The team observes rejected task exceptions in logs during the campaign's peak traffic
- Thread pool metrics show the queue and pool both hitting their configured limits
- The team raises queue capacity and switches the rejection policy to CallerRunsPolicy
- During the next campaign the pool absorbs the burst instead of dropping notification tasks

---

## 11. Error Handling & Troubleshooting

Thread pool problems usually show up as either rejected tasks or resource exhaustion under load.

| Problem | Likely Cause | Fix |
|---|---|---|
| Tasks are rejected under bursty load | Pool size and queue capacity are both too small for real demand | Raise pool size or queue capacity based on measured burst behavior |
| Application runs out of memory under heavy task volume | Max pool size or queue capacity is set far too high | Bound both values to realistic limits for the available hardware |
| Tasks silently disappear with no error | A custom rejection handler swallows the rejected task | Log or handle rejections explicitly instead of discarding them silently |

> **Note**
> 
> Always name executor threads clearly since an unnamed pool thread is nearly impossible to trace during an incident.

---

## 12. Testing Performance & Security

### Testing

Test rejection behavior directly by submitting more tasks than the pool and queue can absorb together.

### Performance

Correct thread pool sizing directly controls how well an application handles bursts of concurrent work.

### Security

Ensure exceptions thrown inside pooled tasks are logged rather than silently swallowed which can hide real failures.

---

## 13. Best Practices

- Size the pool based on whether the work is CPU bound or IO bound
- Give every executor a clear thread name prefix
- Choose a rejection policy deliberately rather than accepting the default
- Monitor active thread count and queue size continuously
- Never share one general purpose pool across unrelated workloads with very different characteristics

### Key Takeaway

1. A thread pool reuses a bounded set of worker threads instead of creating threads per task
2. Core size max size queue capacity and rejection policy together define its behavior
3. CPU bound and IO bound workloads call for different sizing decisions
4. The next topic in this module builds directly on thread pools with @Async processing

