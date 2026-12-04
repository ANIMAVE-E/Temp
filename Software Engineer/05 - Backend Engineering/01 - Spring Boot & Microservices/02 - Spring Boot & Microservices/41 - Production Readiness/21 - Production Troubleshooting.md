# Production Troubleshooting

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-production-troubleshooting

*Production troubleshooting is the systematic process of figuring out exactly what is wrong with a live Spring Boot application while it is still running.*

![A reported symptom leading to signals being gathered which produces a found root cause](../images/spring-boot-microservices-a-to-z-production-troubleshooting/1788694589361-55144284.png)

---

## 1. What is Production Troubleshooting?

A production issue rarely announces its own root cause directly.

Troubleshooting pulls together the health checks metrics logs and tracing covered throughout this module into one coherent investigation.

Spring Boot Actuator also exposes deeper diagnostic endpoints like /actuator/threaddump and /actuator/heapdump for exactly this purpose.

A disciplined approach moves from a broad symptom down to a specific root cause rather than guessing randomly.

This topic ties together nearly every earlier topic in this module into one practical workflow.

> 💡 **Definition**
> 
> Production troubleshooting is the disciplined process of using health checks metrics logs traces and diagnostic endpoints together to find the root cause of a live application problem.

---

## 2. Why Production Troubleshooting Matters

Every minute a production issue goes unresolved directly affects real users and real business outcomes.

A structured troubleshooting approach finds the root cause far faster than randomly checking things one at a time.

### What Production Troubleshooting Provides

- A repeatable process that works under the pressure of a live incident
- A way to narrow down a broad symptom to a specific component quickly
- Deep diagnostic tools for the cases where surface level signals are not enough
- Shared vocabulary a whole team can use consistently during an incident

---

## 3. Analogy: A Detective Investigating A Scene

Think of production troubleshooting like a detective working a case by following evidence rather than jumping to conclusions.

> 💡 **Analogy**
> 
> A good detective does not immediately arrest the first suspect that comes to mind. Evidence gets gathered from multiple sources including witness statements physical clues and a timeline of events before any conclusion is drawn. Each piece of evidence either confirms or rules out a theory until only one explanation remains standing. Production troubleshooting follows that same evidence driven discipline pulling from health checks metrics logs and traces before settling on a root cause.

![Evidence being gathered and checked against a theory leading to a solved case once confirmed](../images/spring-boot-microservices-a-to-z-production-troubleshooting/1788694589946-902962476.png)

---

## 4. Core Concepts

A handful of diagnostic tools form the core toolkit for any real investigation.

### 4.1 Thread Dumps

A snapshot from /actuator/threaddump shows exactly what every thread was doing at a specific moment which is invaluable for diagnosing a stuck or deadlocked application.

### 4.2 Heap Dumps

A snapshot from /actuator/heapdump captures the full memory state which helps diagnose a memory leak by revealing what is holding onto objects that should have been released.

### 4.3 Correlated Observability

Combining the logging metrics and tracing covered earlier in this module lets an investigation move fluidly from a broad symptom down to a specific request.

### 4.4 A Structured Investigation Order

Checking health first then metrics then logs then a trace and finally a thread or heap dump keeps an investigation efficient instead of scattershot.

---

## 5. How It Works

A structured troubleshooting session moves through a consistent sequence of checks.

1. Confirm overall health status through the endpoint covered earlier in this module
2. Check metrics dashboards for an obvious anomaly around the time the symptom started
3. Search logs filtered by any relevant correlation identifier for the affected time window
4. Pull up a trace for a specific affected request to see exactly where time was spent
5. If the cause is still unclear capture a thread dump or heap dump for deeper inspection

---

## 6. Architecture & Components

Production troubleshooting draws on nearly every observability tool covered in this module.

- Health endpoints reporting overall dependency status
- Metrics dashboards showing trends across the whole fleet
- Centralized logs searchable by correlation identifier
- Distributed traces showing exact timing across services
- Thread and heap dumps for deep JVM level inspection

| Symptom | First Signal To Check | Deeper Tool If Needed |
|---|---|---|
| Slow responses | Metrics dashboards for latency trends | A distributed trace for a specific slow request |
| Frequent restarts | Health status and resource limit events | A heap dump if memory growth is suspected |
| A completely stuck instance | Whether the process is even responding at all | A thread dump to find a deadlock or stuck thread |

---

## 7. Setup & Configuration

Diagnostic endpoints need to be exposed deliberately since they carry sensitive detail.

**yaml**

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,threaddump,heapdump
  endpoint:
    threaddump:
      access: read-only
    heapdump:
      access: read-only
```

---

## 8. Basic Implementation

A thread dump can also be captured through the command line rather than the actuator endpoint when direct host access is available.

**text**

```text
jcmd <pid> Thread.print > threaddump.txt
```

Either approach produces the same underlying snapshot of every thread's current state at the moment of capture.

---

## 9. Advanced Concepts

Two refinements matter once troubleshooting needs to happen calmly and reliably under real pressure.

### 9.1 Capturing Evidence Before Restarting

Restarting a stuck instance immediately destroys the exact evidence needed to diagnose it. Capturing a thread or heap dump first preserves that evidence for later analysis.

### 9.2 Postmortems And Runbooks

Writing down what was found after each incident turns a one time investigation into a reusable runbook for the next time a similar symptom appears.

---

## 10. Practical / Real-World Usage

A team diagnoses a mysterious slowdown using the full toolkit built throughout this module.

- A dashboard shows response times climbing steadily over the past hour
- Logs filtered by the affected time window show a rising count of database timeout warnings
- A trace for a slow request shows most of the time spent waiting on a database connection
- A thread dump confirms many threads are blocked waiting on the connection pool covered earlier in this module

---

## 11. Error Handling & Troubleshooting

Even the troubleshooting process itself can go wrong if the right tools are not available when needed.

| Problem | Likely Cause | Fix |
|---|---|---|
| No diagnostic data exists after an incident | Diagnostic endpoints were never exposed | Enable threaddump and heapdump endpoints ahead of time behind proper access controls |
| An investigation drags on with no clear direction | No structured order was followed | Work through health metrics logs and traces in a consistent sequence |
| A root cause is found but not documented | No postmortem was written after the incident | Record findings in a runbook for faster resolution next time |

> **Note**
> 
> Capture a thread dump or heap dump before restarting a stuck instance whenever possible. A restart that fixes the symptom immediately can also erase the only evidence that explains why it happened.

---

## 12. Testing Performance & Security

### Testing

Practice a mock incident scenario periodically so the team stays comfortable using thread and heap dumps under real time pressure.

### Performance

A heap dump briefly pauses the JVM while it captures memory state so trigger it deliberately rather than as a routine automated action.

### Security

Restrict access to thread and heap dump endpoints tightly since a heap dump can contain sensitive data present in memory at the time of capture.

---

## 13. Best Practices

- Follow a consistent investigation order from health through metrics logs traces and dumps
- Enable diagnostic endpoints ahead of time rather than scrambling during an incident
- Capture evidence before restarting a stuck instance whenever it is safe to do so
- Restrict sensitive diagnostic endpoints to authorized internal access only
- Write a postmortem after every significant incident to build institutional knowledge

### Key Takeaway

1. Production troubleshooting combines every observability tool covered in this module into one workflow
2. A structured investigation order finds root causes faster than random guessing
3. Thread and heap dumps provide deep JVM level evidence when surface signals are not enough
4. Documenting findings turns each incident into faster resolution for the next one

