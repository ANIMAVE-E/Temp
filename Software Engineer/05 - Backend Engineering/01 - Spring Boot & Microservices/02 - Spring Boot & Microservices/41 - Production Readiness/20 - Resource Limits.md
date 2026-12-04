# Resource Limits

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-resource-limits

*Resource limits define the maximum memory and CPU a Spring Boot application is allowed to use before its platform steps in.*

![An application consuming resources being checked against a limit leading to a restart or throttling when exceeded](../images/spring-boot-microservices-a-to-z-resource-limits/1788694588194-62516087.png)

---

## 1. What is Resource Limits?

Every container running a Spring Boot application gets bounded memory and CPU from its orchestration platform.

The JVM itself also needs its own memory settings tuned to fit comfortably inside that container boundary.

-XX:MaxRAMPercentage lets the JVM size its heap as a percentage of the container's memory limit rather than a fixed value.

This connects directly to the thread pool and connection pool configuration covered earlier in this module since every pooled thread and connection consumes memory that must fit inside these same limits.

Getting resource limits wrong leads either to wasted capacity or to an application being killed unexpectedly.

> 💡 **Definition**
> 
> Resource limits are the maximum memory and CPU a container platform allows a Spring Boot application's container to consume before restarting or throttling it.

---

## 2. Why Resource Limits Matter

A container exceeding its memory limit gets killed by the platform immediately with no graceful warning.

A container exceeding its CPU limit gets throttled which quietly slows every request down instead of crashing outright.

### What Resource Limits Provide

- Predictable capacity planning across a shared cluster of many services
- Protection for neighboring workloads from one runaway service
- A clear ceiling that forces deliberate JVM heap sizing decisions
- Early visibility into a memory leak through repeated restarts

---

## 3. Analogy: An Apartment Lease With A Fixed Electricity Allowance

Think of resource limits like an apartment lease that includes a fixed electricity allowance each month.

> 💡 **Analogy**
> 
> A tenant on a lease with a fixed electricity allowance can run every appliance they want up to that limit without any issue. The moment usage exceeds the allowance either the power trips entirely or extra charges kick in depending on the building's policy. The tenant learns quickly to budget appliance usage within that fixed boundary rather than assuming unlimited power is available. A container running a Spring Boot application faces that exact same fixed budget for memory and CPU.

![Appliances running and being checked against an allowance leading to power tripping when exceeded](../images/spring-boot-microservices-a-to-z-resource-limits/1788694588795-838087342.png)

---

## 4. Core Concepts

A short list of settings connects JVM behavior to container level limits.

### 4.1 Container Memory Limits

Kubernetes lets an operator set both a memory request representing a guaranteed baseline and a memory limit representing a hard ceiling.

### 4.2 The MaxRAMPercentage Flag

This JVM flag lets the heap scale automatically as a percentage of the detected container memory limit rather than a fixed megabyte value.

### 4.3 CPU Requests And Limits

A CPU request guarantees a baseline share of a core while a CPU limit caps how much the container can burst to before being throttled.

### 4.4 OOMKilled

This is the specific termination reason a platform reports when a container is killed for exceeding its memory limit.

---

## 5. How It Works

A container's resource limits shape JVM startup and ongoing runtime behavior together.

1. The platform starts the container with a configured memory and CPU limit
2. The JVM detects the container's memory limit and sizes its heap based on MaxRAMPercentage
3. The application runs normally consuming memory and CPU within those bounds
4. If memory usage exceeds the limit the platform kills the container immediately
5. If CPU usage exceeds the limit the platform throttles the container instead of killing it

---

## 6. Architecture & Components

Resource limits span both the container orchestration layer and JVM level tuning.

- Kubernetes resource requests and limits declared on the container spec
- JVM heap sizing flags such as MaxRAMPercentage reacting to those limits
- Off heap memory usage from thread stacks and native buffers that also counts against the limit
- Monitoring that tracks memory and CPU usage relative to the configured limits

| Resource | Request | Limit |
|---|---|---|
| Memory | A guaranteed baseline the scheduler reserves | A hard ceiling that triggers OOMKilled if exceeded |
| CPU | A guaranteed baseline share of a core | A ceiling that triggers throttling rather than a kill |

---

## 7. Setup & Configuration

A Kubernetes deployment manifest declares both requests and limits explicitly.

**yaml**

```yaml
resources:
  requests:
    memory: "512Mi"
    cpu: "250m"
  limits:
    memory: "1024Mi"
    cpu: "1000m"
```

---

## 8. Basic Implementation

The JVM startup flags reference the container's own memory limit rather than a fixed hardcoded value.

**text**

```text
JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0"
```

The JVM now automatically sizes its heap to a sensible fraction of whatever memory limit the container actually has rather than assuming a fixed amount of host memory.

---

## 9. Advanced Concepts

Two refinements matter once resource limits need to hold up under real production load.

### 9.1 Leaving Headroom For Off Heap Memory

Thread stacks native buffers and metaspace all consume memory outside the JVM heap so MaxRAMPercentage should leave meaningful headroom below one hundred percent.

### 9.2 Right Sizing Through Observation

Metrics covered earlier in this module reveal real memory and CPU usage patterns which should drive limit adjustments rather than guessing at round numbers.

---

## 10. Practical / Real-World Usage

A team tunes resource limits after noticing repeated restarts under peak load.

- A service restarts unexpectedly several times during a busy sales event
- The platform reports OOMKilled as the termination reason each time
- The team raises the memory limit and adjusts MaxRAMPercentage to leave more headroom
- The restarts stop entirely once the limit properly reflects real peak usage

---

## 11. Error Handling & Troubleshooting

Resource limit problems usually show up as either a sudden restart or unexplained slowness.

| Problem | Likely Cause | Fix |
|---|---|---|
| A container restarts with OOMKilled | The memory limit is too low for actual peak usage | Raise the memory limit or reduce actual memory consumption |
| Requests slow down under load with no visible error | The CPU limit is being hit and requests are being throttled | Raise the CPU limit or reduce CPU intensive work |
| The JVM heap grows far larger than expected | MaxRAMPercentage is set too high leaving no room for off heap memory | Lower MaxRAMPercentage to leave adequate headroom |

> **Note**
> 
> A CPU limit failure looks completely different from a memory limit failure. Throttling causes gradual slowness while an OOM causes a sudden hard restart. Diagnose accordingly.

---

## 12. Testing Performance & Security

### Testing

Run a load test against a container configured with the exact same limits used in production to catch sizing problems before they ever reach real traffic.

### Performance

A limit set too conservatively can throttle a perfectly healthy application so base every value on real observed usage rather than an arbitrary guess.

### Security

Resource limits also protect against a denial of service style failure where one runaway process could otherwise starve every other workload on a shared node.

---

## 13. Best Practices

- Always set both requests and limits explicitly rather than relying on defaults
- Use MaxRAMPercentage instead of a fixed heap size so the JVM adapts to its container
- Leave headroom below one hundred percent for off heap memory usage
- Base every limit on real observed metrics rather than a guess
- Investigate repeated OOMKilled restarts as a real capacity problem rather than ignoring them

### Key Takeaway

1. Resource limits bound the memory and CPU a container is allowed to consume
2. MaxRAMPercentage lets the JVM heap scale automatically with the container limit
3. Exceeding a memory limit kills the container while exceeding a CPU limit only throttles it
4. Metrics driven observation should guide every limit adjustment

