# Thread Dump

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-thread-dump

*A thread dump captures a snapshot of every thread's current state and stack trace at one exact instant helping diagnose deadlocks and stuck requests.*

![Every running JVM thread captured in a snapshot showing its state and stack trace through the thread dump endpoint](../images/spring-boot-microservices-a-to-z-thread-dump/1788095945450-506795722.png)

---

## 1. What is Thread Dump?

A thread dump is a complete snapshot of every thread running inside the JVM at the exact moment it was captured.

Each thread's entry shows its current state and its full stack trace revealing exactly what code it was executing.

This is one of the most powerful tools for diagnosing a deadlock thread starvation or a request that appears permanently stuck.

Unlike most Actuator endpoints this one is used almost exclusively for deep low level diagnosis rather than routine monitoring.

> 💡 **Definition**
> 
> A thread dump is a snapshot capturing every JVM thread's current state and stack trace at one exact instant used to diagnose deadlocks and stuck requests.

---

## 2. Why Thread Dump Matters

A hung request or an unexplained spike in CPU usage is nearly impossible to diagnose without seeing exactly what every thread was doing.

A thread dump gives that exact visibility directly from the running application with no external tooling required.

### What Thread Dump Provides

- A complete snapshot of exactly what every thread was doing at one instant
- Direct visibility into a deadlock or a stuck blocking operation
- The exact stack trace pinpointing exactly where a thread is stuck
- A powerful diagnostic tool requiring no external profiling software

---

## 3. Analogy: A Freeze Frame Photograph Of Every Worker At One Instant

Think of a thread dump like a freeze frame photograph of every worker on a factory floor showing exactly what each one is doing at that exact instant.

> 💡 **Analogy**
> 
> A freeze frame photograph captures every worker mid action revealing exactly who is actively working and who is standing idle waiting for something. A thread dump gives an operator that exact same frozen instant view of every thread inside a running application.

![A freeze frame photograph capturing every worker on a factory floor doing exactly what they were doing at that instant](../images/spring-boot-microservices-a-to-z-thread-dump/1788095946106-212274236.png)

---

## 4. Core Concepts

A few standard thread states cover almost everything a thread dump reveals.

### 4.1 RUNNABLE

This state means the thread is actively executing or ready to execute on a CPU core right now.

### 4.2 BLOCKED

This state means the thread is waiting to acquire a lock another thread currently holds which is often the key signal in a deadlock.

### 4.3 WAITING And TIMED_WAITING

These states mean the thread is paused waiting for a condition or a timeout rather than actively competing for CPU or a lock.

![Thread states including RUNNABLE BLOCKED WAITING and TIMED_WAITING](../images/spring-boot-microservices-a-to-z-thread-dump/1788095946740-23226582.png)

---

## 5. How It Works

Requesting the endpoint captures every thread's exact state at that precise moment.

1. A client requests the thread dump endpoint
2. The JVM snapshots every currently running thread at that exact instant
3. Each thread's state and full stack trace are captured
4. The complete thread dump is returned to the caller

![The JVM snapshotting every thread's state and stack trace at one instant and returning the complete thread dump](../images/spring-boot-microservices-a-to-z-thread-dump/1788095947373-29527808.png)

---

## 6. Architecture & Components

The thread dump endpoint relies directly on the JVM's own thread introspection capabilities.

- The JVM's own ThreadMXBean providing thread introspection data
- Each thread's current state as reported by the JVM
- Full stack traces revealing exactly which code each thread was executing
- The thread dump endpoint itself exposing this snapshot through HTTP

| Thread State | Meaning |
|---|---|
| RUNNABLE | Actively executing or ready to execute |
| BLOCKED | Waiting to acquire a lock held by another thread |
| WAITING | Paused indefinitely waiting for a condition |
| TIMED_WAITING | Paused with a timeout waiting for a condition |

---

## 7. Setup & Configuration

The thread dump endpoint is available once the Actuator starter is added as covered earlier in this module though it may need explicit exposure.

**bash**

```bash
curl http://localhost:8080/actuator/threaddump
```

This returns a complete snapshot of every thread's state and stack trace at that exact instant.

---

## 8. Basic Implementation

Saving a dump to a file makes it easier to search through and compare later.

**bash**

```bash
curl http://localhost:8080/actuator/threaddump > thread-dump-1.json
```

This saved file can then be searched or compared against a later dump to spot patterns.

---

## 9. Advanced Concepts

Comparing multiple dumps over time is one of the most powerful techniques for diagnosing a stuck thread.

### 9.1 Comparing Multiple Dumps To Spot A Stuck Thread

Taking two thread dumps a few seconds apart and finding the exact same thread stuck at the exact same line in both strongly confirms that thread is blocked rather than just momentarily busy.

### 9.2 Correlating With High CPU

A thread dump captured during a CPU spike combined with per thread CPU usage data can pinpoint exactly which thread is consuming excessive CPU and why.

![Two thread dumps compared to find the same thread stuck at the same line identifying it as stuck](../images/spring-boot-microservices-a-to-z-thread-dump/1788095948022-855119448.png)

---

## 10. Practical / Real-World Usage

Diagnosing an unexplained CPU spike shows the thread dump delivering real diagnostic value.

- An alert reports unusually high CPU usage on a production instance
- An engineer captures a thread dump immediately during the spike
- A specific thread stuck in a tight loop is identified from its RUNNABLE state and stack trace
- The root cause is pinpointed directly from that exact stack trace

![An engineer capturing a thread dump during a CPU spike identifying a runnable thread stuck in a tight loop](../images/spring-boot-microservices-a-to-z-thread-dump/1788095948672-634906471.png)

---

## 11. Error Handling & Troubleshooting

Most thread dump problems come from it not being exposed or a single snapshot being insufficient on its own.

| Problem | Likely Cause | Fix |
|---|---|---|
| The thread dump endpoint returns 404 | It was never explicitly exposed since it is not exposed by default | Explicitly expose the thread dump endpoint as covered in the endpoint exposure topic |
| A single dump does not clearly reveal a stuck thread | One snapshot alone cannot distinguish momentarily busy from stuck | Capture several dumps a few seconds apart and compare them |
| The dump is too large to review manually | A busy application can have hundreds of threads in one dump | Filter or search the dump programmatically for specific thread names or states |
| A deadlock is suspected but not obviously visible | Deadlock detection requires correlating BLOCKED threads across the dump | Look specifically for threads mutually blocked waiting on each other's locks |

> **Note**
> 
> A single thread dump only shows one instant in time. Capture several dumps a few seconds apart when investigating a stuck thread rather than relying on just one snapshot.

---

## 12. Testing Performance & Security

### Testing

Practice reading a thread dump ahead of a real incident so the format and terminology are already familiar during an actual emergency.

### Performance

Capturing a thread dump causes a brief pause across the JVM so avoid capturing dumps excessively frequently in production.

### Security

A thread dump can reveal internal implementation details through stack traces and should be restricted the same way other sensitive Actuator endpoints are restricted.

---

## 13. Best Practices

- Capture multiple thread dumps a few seconds apart when diagnosing a stuck thread
- Restrict access to this endpoint given the internal detail it reveals
- Save dumps to files for easier comparison and searching
- Correlate thread dumps with metrics like CPU usage for a fuller diagnostic picture
- Get familiar with reading thread dump output before an actual incident happens

### Key Takeaway

1. A thread dump snapshots every JVM thread's state and stack trace at one instant
2. RUNNABLE BLOCKED WAITING and TIMED_WAITING are the key thread states to understand
3. Comparing multiple dumps over time reveals a stuck thread
4. This is a powerful diagnostic tool reserved for deep troubleshooting rather than routine monitoring

