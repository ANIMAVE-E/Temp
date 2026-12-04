# Performance Profiling

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-performance-profiling

*Performance profiling observes a running application directly to find exactly where real time and resources are actually being spent.*

![An application under load having a profiler attached that identifies hot paths leading to a targeted fix](../images/spring-boot-microservices-a-to-z-performance-profiling/1788694691710-395642240.png)

---

## 1. What is Performance Profiling?

Performance profiling is the practice of observing a running application to see exactly where CPU memory or time is really going.

It replaces guesswork with concrete evidence gathered directly from the application while it actually runs.

Every topic in this module up to this point covered a specific technique aimed at a specific layer.

Profiling ties all of that together by revealing which layer actually deserves attention in a real running system.

This is a fitting final topic since it is often the very first step in any real performance investigation.

> 💡 **Definition**
> 
> Performance profiling is the practice of observing a running application to identify exactly where CPU time memory or other resources are actually being consumed.

---

## 2. Why Performance Profiling Matters

Guessing which part of an application is slow wastes time and often leads to optimizing the wrong thing entirely.

A profiler replaces that guesswork with direct evidence about where time is genuinely spent.

### What Profiling Provides

- Concrete evidence of exactly which methods consume the most CPU time
- Visibility into memory allocation patterns that logs alone cannot reveal
- Flame graphs that make hot paths immediately visible at a glance
- Confidence that a fix targets the real bottleneck instead of a guessed one

---

## 3. Analogy: A Doctor Running Diagnostic Tests

A doctor who runs real tests finds the actual cause of a symptom far faster than one who guesses based on a vague description.

> 💡 **Analogy**
> 
> A patient describing a vague ache gives a doctor very little to work with on its own. Running actual diagnostic tests reveals exactly what is happening inside the body instead of relying on guesswork. Only then does treatment target the real underlying cause rather than a symptom that might not even be related. Performance profiling plays the exact same role for a slow application. Instead of guessing which method or query is the culprit a profiler reveals the real cause directly so the fix actually addresses it.

![A vague symptom leading to tests being run that find the real cause enabling the correct treatment to be applied](../images/spring-boot-microservices-a-to-z-performance-profiling/1788694692329-555057373.png)

---

## 4. Core Concepts

A handful of tools and techniques make up most real world Java profiling work.

### 4.1 Sampling Profilers

A sampling profiler like async-profiler periodically captures thread stacks with very low overhead making it safe to run even in production.

### 4.2 Java Flight Recorder

JFR is built directly into the JVM and continuously records detailed runtime events including CPU allocation and lock contention.

### 4.3 Flame Graphs

A flame graph visualizes stack samples as a stacked set of bars making the widest and therefore hottest code paths immediately obvious.

### 4.4 Heap And Thread Dumps

A heap dump captures every live object for memory analysis while a thread dump captures every thread's current stack for concurrency analysis.

---

## 5. How It Works

A typical profiling session follows a consistent and repeatable process.

1. The application is put under realistic load either in a test environment or carefully in production
2. A profiler such as async-profiler or JFR is attached to the running JVM process
3. The profiler samples thread stacks or records events over a defined time window
4. The captured data is rendered as a flame graph or a structured JFR recording
5. The widest bars or heaviest recorded events point directly at the real hot paths
6. A targeted fix is applied to that specific hot path and the same profiling session is repeated to confirm improvement

---

## 6. Architecture & Components

A profiling workflow typically combines a handful of tools rather than relying on just one.

- async-profiler for low overhead CPU and allocation sampling
- Java Flight Recorder built directly into the JVM
- A flame graph viewer for visualizing sampled stack data
- VisualVM or a similar GUI tool for interactive heap and thread inspection

| Tool | Best Fit |
|---|---|
| async-profiler | Low overhead CPU and allocation profiling |
| Java Flight Recorder | Continuous low overhead production monitoring |
| Heap dump analysis | Diagnosing memory leaks and retained objects |
| Thread dump analysis | Diagnosing deadlocks and thread pool exhaustion |

---

## 7. Setup & Configuration

Java Flight Recorder can be enabled directly through JVM flags without adding any external dependency.

**bash**

```bash
java -XX:+FlightRecorder -XX:StartFlightRecording=duration=120s,filename=recording.jfr -jar orders-service.jar
```

This produces a recording file that can later be opened in a viewer to inspect CPU allocation and lock contention data together.

---

## 8. Basic Implementation

async-profiler can be attached to a running process to capture a CPU flame graph without restarting the application.

**bash**

```bash
./profiler.sh -d 60 -f flamegraph.html $(pgrep -f orders-service.jar)
```

This command profiles the running application for sixty seconds and produces an interactive flame graph as a standalone HTML file.

---

## 9. Advanced Concepts

Two practices separate teams that profile occasionally from teams that profile as a habit.

### 9.1 Continuous Production Profiling

JFR's low overhead design makes it safe to leave running continuously in production rather than only during a dedicated investigation.

### 9.2 Correlating Profiles With Metrics

Lining up a captured flame graph against the Micrometer metrics covered in the first topic of this module ties a specific hot path directly to an observed latency spike.

---

## 10. Practical / Real-World Usage

Picture a service where metrics show high CPU usage but nobody can explain exactly why.

- The team attaches async-profiler during a period of representative real traffic
- The resulting flame graph shows an unexpectedly wide bar deep inside a JSON serialization call
- The team applies the serialization tuning covered earlier in this module to that specific hot path
- A follow up profiling session confirms the hot path has shrunk and overall CPU usage has dropped

---

## 11. Error Handling & Troubleshooting

Profiling itself can introduce problems if it is not applied carefully.

| Problem | Likely Cause | Fix |
|---|---|---|
| Profiler adds noticeable overhead in production | An instrumenting profiler is being used instead of a sampling one | Prefer a low overhead sampling profiler like async-profiler or JFR |
| Flame graph shows nothing unusual despite a known slowdown | The profiling window did not actually capture the slow period | Profile during a period that genuinely reproduces the issue |
| Team optimizes a method that profiling never actually flagged | A fix was applied based on a guess rather than real profiling evidence | Always confirm a hot path with profiling before optimizing it |

> **Note**
> 
> A fix applied without profiling evidence is a guess even when it feels obviously correct.

---

## 12. Testing Performance & Security

### Testing

Capture a baseline profile before a change and a follow up profile after it to confirm the fix actually worked.

### Performance

Profiling is the single most reliable way to confirm which layer of the stack genuinely deserves optimization effort.

### Security

Treat heap dumps and JFR recordings as sensitive data since they can contain real application state including credentials held in memory.

---

## 13. Best Practices

- Always profile before optimizing rather than guessing at the bottleneck
- Prefer low overhead sampling tools like async-profiler and JFR for production use
- Profile during conditions that genuinely reproduce the observed problem
- Correlate flame graphs with metrics to confirm the real cause of a slowdown
- Store heap dumps and recordings securely since they can contain sensitive data

### Key Takeaway

1. Performance profiling replaces guesswork with direct evidence of where time is actually spent
2. async-profiler and Java Flight Recorder are both low overhead enough for production use
3. Flame graphs make hot paths immediately visible for a fast diagnosis
4. This topic ties together every technique covered earlier across this entire module

