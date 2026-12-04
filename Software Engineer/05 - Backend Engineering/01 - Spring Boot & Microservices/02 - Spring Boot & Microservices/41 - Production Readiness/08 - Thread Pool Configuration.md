# Thread Pool Configuration

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-thread-pool-configuration

*A thread pool keeps a fixed set of worker threads ready so an application can handle many requests without creating a new thread for every single one.*

![A request arriving and being assigned a worker thread before a response is returned](../images/spring-boot-microservices-a-to-z-thread-pool-configuration/1788694573896-285865640.png)

---

## 1. What is Thread Pool Configuration?

Creating a brand new thread for every incoming request is expensive and does not scale well.

A thread pool solves this by keeping a bounded set of reusable worker threads on hand.

Spring Boot applications typically size two separate pools. The embedded web server's own request handling pool and any application level executor used for background work.

This sits right alongside the connection pool configuration covered in the previous topic since both are really the same kind of sizing decision applied to a different resource.

Getting either pool wrong produces very similar symptoms under load.

> 💡 **Definition**
> 
> Thread pool configuration is the set of properties that control how many worker threads a Spring Boot application keeps available for handling requests and background tasks.

---

## 2. Why Thread Pool Configuration Matters

Too few threads leaves requests waiting in a queue even when the server has spare capacity.

Too many threads can exhaust memory or overwhelm downstream systems like a database.

### What Thread Pool Configuration Provides

- A bounded number of threads that avoids unchecked resource growth
- A queue that absorbs short bursts of traffic without rejecting requests
- Separate tuning for web request handling versus background task execution
- Predictable throughput once the pool is sized to match real traffic

---

## 3. Analogy: A Call Center With A Fixed Number Of Agents

Think of a thread pool like a call center that only staffs a fixed number of phone agents at a time.

> 💡 **Analogy**
> 
> A call center does not hire a brand new agent for every single incoming call. A fixed team of agents answers calls one at a time and moves to the next caller once they finish. When every agent is busy new callers wait briefly in a queue instead of being turned away immediately. If the queue itself fills up completely new callers finally do get a busy signal. A thread pool manages request handling with that exact same fixed staffing model.

![A call arriving and checking whether an agent is free leading to the call being answered or queued](../images/spring-boot-microservices-a-to-z-thread-pool-configuration/1788694574493-475333637.png)

---

## 4. Core Concepts

Two separate thread pools usually need attention in a typical Spring Boot service.

### 4.1 Embedded Server Threads

server.tomcat.threads.max and server.tomcat.threads.min-spare control the pool the embedded Tomcat server uses to handle incoming HTTP requests.

### 4.2 accept-count

This bounds how many pending connections can queue up once every server thread is already busy.

### 4.3 ThreadPoolTaskExecutor

Application code using @Async typically runs on a ThreadPoolTaskExecutor bean with its own separate core size max size and queue capacity.

### 4.4 Queue Capacity

A bounded queue absorbs short bursts but an unbounded one can hide a growing backlog until memory runs out.

---

## 5. How It Works

Both the server pool and an application level executor follow the same basic mechanics.

1. A request or task arrives needing a worker thread
2. The pool assigns an idle thread if one is available
3. If every thread is busy and the queue has room the work waits in the queue
4. If the queue is also full and the pool can still grow a new thread gets created up to the max size
5. If the pool is at its max size and the queue is full the work gets rejected

---

## 6. Architecture & Components

Thread pools appear at multiple layers of a running Spring Boot service.

- The embedded web server's own request handling thread pool
- Any ThreadPoolTaskExecutor backing @Async methods
- A bounded queue sitting in front of each pool absorbing short bursts
- Downstream systems such as a database that ultimately limit how much concurrency actually helps

| Pool | Configured Through | Typical Symptom When Undersized |
|---|---|---|
| Web server pool | server.tomcat.threads.max | Requests queue and response times climb under load |
| Async task executor | A custom ThreadPoolTaskExecutor bean | Background tasks pile up and fall behind |

---

## 7. Setup & Configuration

The embedded server pool is configured directly through standard properties.

**yaml**

```yaml
server:
  tomcat:
    threads:
      max: 200
      min-spare: 20
    accept-count: 100
```

---

## 8. Basic Implementation

An application level executor for background work is usually its own configuration bean.

**java**

```java
@Configuration
@EnableAsync
public class AsyncConfig {

    @Bean(name = "reportExecutor")
    public Executor reportExecutor() {
        ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
        executor.setCorePoolSize(4);
        executor.setMaxPoolSize(10);
        executor.setQueueCapacity(50);
        executor.setThreadNamePrefix("report-");
        executor.initialize();
        return executor;
    }
}
```

A method annotated with @Async("reportExecutor") now runs on this dedicated pool instead of the default one.

---

## 9. Advanced Concepts

Two refinements matter once thread pools serve real production traffic.

### 9.1 Matching Pool Size To Downstream Capacity

Raising the web thread pool size does nothing useful if the database connection pool covered earlier is already the real bottleneck.

### 9.2 Naming Threads Clearly

Giving each executor a clear thread name prefix makes a thread dump far easier to read during an incident.

---

## 10. Practical / Real-World Usage

A reporting feature moves off the main request pool to avoid slowing down regular traffic.

- Report generation used to run inline on the same request handling thread
- A slow report request would tie up a web server thread for a long time
- The team moves report generation onto its own dedicated ThreadPoolTaskExecutor
- Slow reports no longer compete with regular request traffic for the same threads

---

## 11. Error Handling & Troubleshooting

Thread pool issues tend to surface as slowness rather than outright failure until the queue itself fills up.

| Problem | Likely Cause | Fix |
|---|---|---|
| Response times climb steadily under load | The web server thread pool is undersized for current traffic | Raise server.tomcat.threads.max after checking downstream capacity |
| Background tasks silently pile up | The task executor queue is unbounded and hiding a backlog | Set a bounded queueCapacity and monitor rejected task counts |
| Tasks get rejected outright | Both the pool and its queue are already full | Raise maxPoolSize or investigate why tasks are not completing fast enough |

> **Note**
> 
> A larger thread pool is not automatically a faster application. If a downstream dependency like a database is the real limit adding more threads just moves the bottleneck without fixing it.

---

## 12. Testing Performance & Security

### Testing

Run a load test with a realistic traffic pattern and watch queue depth and rejection counts rather than just average response time.

### Performance

Tune pool size against measured downstream capacity such as the connection pool covered in the previous topic rather than in isolation.

### Security

Bound every queue explicitly since an unbounded queue can be exploited to exhaust memory under a flood of requests.

---

## 13. Best Practices

- Size every pool based on measured load rather than a default left unexamined
- Always bound queue capacity instead of leaving it unlimited
- Give background executors clear thread name prefixes for easier debugging
- Match thread pool sizing to the real capacity of downstream dependencies
- Separate background task pools from the main web request pool

### Key Takeaway

1. A thread pool reuses a bounded set of worker threads instead of creating one per request
2. Both the embedded server and application level executors need their own sizing
3. A bounded queue absorbs bursts while still surfacing real overload conditions
4. Pool sizing only helps up to the limit of the slowest downstream dependency

