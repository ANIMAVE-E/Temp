# Metrics Endpoint

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-metrics-endpoint

*The metrics endpoint exposes individual named metrics built on Micrometer letting an operator drill down into specific measurements like request latency or memory usage.*

![Micrometer as the foundation for the metrics endpoint exposing individual named metrics](../images/spring-boot-microservices-a-to-z-metrics-endpoint/1788095550589-514625067.png)

---

## 1. What is the Metrics Endpoint?

The metrics endpoint exposes a catalog of individual measurements collected throughout a running application.

It is built directly on top of Micrometer which this course covers in full depth in a dedicated topic later in Module 16.

Requesting the base metrics path lists every available metric name while requesting a specific name drills into that metric's actual measured data.

Common built in metrics cover JVM memory CPU usage HTTP request timing and datasource connection pool statistics.

> 💡 **Definition**
> 
> The metrics endpoint exposes individual named measurements built on Micrometer letting an operator list available metrics and drill into a specific one for detailed data.

---

## 2. Why the Metrics Endpoint Matters

Understanding an application's actual runtime behavior requires real measurements rather than guesswork.

The metrics endpoint gives immediate access to exactly that data without needing a full external monitoring platform set up first.

### What the Metrics Endpoint Provides

- Immediate access to real runtime measurements without external tooling
- A wide catalog of built in metrics covering JVM HTTP and datasource behavior
- Dimensional filtering through tags for precise investigation
- A foundation for the deeper Micrometer coverage later in this course

---

## 3. Analogy: A Control Room Dial Board Showing Live Gauges On Demand

Think of the metrics endpoint like a factory control room's dial board showing live gauges for temperature pressure and throughput available on demand.

> 💡 **Analogy**
> 
> An operator in a control room can glance at any specific gauge they need at any moment rather than watching every dial constantly. The metrics endpoint gives that same on demand access to any specific measurement a running application collects behind the scenes.

![A factory control room with separate gauges for temperature pressure and throughput available on demand](../images/spring-boot-microservices-a-to-z-metrics-endpoint/1788095551224-366631177.png)

---

## 4. Core Concepts

A short set of ideas covers how to use the metrics endpoint.

### 4.1 Listing Available Metric Names

Requesting the base metrics path returns a list of every metric name currently being collected.

### 4.2 Drilling Into A Specific Metric

Appending a specific metric name to the base path returns detailed measurement data for exactly that one metric.

### 4.3 Tags For Dimensional Filtering

A tag query parameter narrows a metric's result down to one specific dimension such as a single URI or HTTP status code.

![Metrics endpoint concepts including listing available metric names drilling into a specific one and tags for filtering](../images/spring-boot-microservices-a-to-z-metrics-endpoint/1788095551823-89864705.png)

---

## 5. How It Works

The metrics endpoint responds differently depending on whether a specific metric name was requested.

1. A client requests the base metrics path
2. Every currently collected metric name is returned as a simple list
3. The client then requests one specific metric by appending its name
4. An optional tag query parameter narrows the result to a specific dimension
5. The filtered or full measurement data is returned depending on that tag

![The metrics endpoint listing available names then returning either a full or tag filtered result for a specific metric](../images/spring-boot-microservices-a-to-z-metrics-endpoint/1788095552489-201481280.png)

---

## 6. Architecture & Components

A few pieces cooperate to make the metrics endpoint useful for real investigation.

- Micrometer as the underlying metrics collection library
- Built in metric bindings for JVM HTTP and datasource behavior
- Tags attached to each recorded measurement for dimensional filtering
- The metrics endpoint itself exposing this data through HTTP

| Metric | What It Measures |
|---|---|
| jvm.memory.used | Current JVM heap and non heap memory usage |
| process.cpu.usage | CPU usage of the running process |
| http.server.requests | HTTP request count and latency by endpoint |
| hikaricp.connections.active | Active database connection pool usage |

---

## 7. Setup & Configuration

The metrics endpoint is available automatically once the Actuator starter is added as covered earlier in this module.

**bash**

```bash
curl http://localhost:8080/actuator/metrics
```

This immediately lists every metric name currently being collected with no additional configuration needed.

---

## 8. Basic Implementation

Drilling into a specific metric reveals its actual measured data.

**bash**

```bash
curl http://localhost:8080/actuator/metrics/jvm.memory.used
```

This returns the current measured value for JVM memory usage directly without requiring any custom code to expose it.

---

## 9. Advanced Concepts

Tag based filtering unlocks much more precise investigation than the raw aggregated metric alone.

### 9.1 Filtering By Tag

**bash**

```bash
curl "http://localhost:8080/actuator/metrics/http.server.requests?tag=uri:/orders"
```

This narrows the http.server.requests metric down to exactly the orders endpoint rather than the aggregated total across every endpoint.

### 9.2 Combining Multiple Tags

Several tag parameters can be combined together to narrow a metric down to an even more specific dimension such as one endpoint and one status code together.

![A raw metric filtered by a uri tag and a status tag to produce a precise dimensional slice](../images/spring-boot-microservices-a-to-z-metrics-endpoint/1788095553107-697051119.png)

---

## 10. Practical / Real-World Usage

Diagnosing a slow endpoint shows the metrics endpoint delivering real investigative value.

- The orders endpoint is reported as unusually slow by users
- An engineer checks http.server.requests filtered by the orders uri tag
- The actual latency distribution for that specific endpoint is revealed
- This directly points toward the root cause without guesswork

![An engineer checking http.server.requests filtered by a uri tag to diagnose a slow endpoint](../images/spring-boot-microservices-a-to-z-metrics-endpoint/1788095553723-52429503.png)

---

## 11. Error Handling & Troubleshooting

Most metrics endpoint problems come from an unexpected metric name or a missing tag value.

| Problem | Likely Cause | Fix |
|---|---|---|
| A specific metric name returns 404 | The exact metric name was misspelled or does not exist for this application | List available metric names first to confirm the exact spelling |
| A tag filter returns no data | The tag key or value does not match what was recorded | Check the metric's available tag keys and values before filtering |
| Expected built in metrics are missing entirely | The relevant auto configuration was never triggered for that subsystem | Confirm the relevant starter such as the datasource starter is present |
| Custom application metrics never appear | No custom Micrometer instrumentation was ever added to the code | Add custom metrics using Micrometer covered fully in a later module |

> **Note**
> 
> Always list available metric names first before drilling into one. Guessing an exact metric name often leads to an unnecessary 404.

---

## 12. Testing Performance & Security

### Testing

Test that key application metrics like request latency are being recorded correctly by checking the metrics endpoint after exercising the relevant code path.

### Performance

Micrometer's metric collection is designed to be lightweight adding negligible overhead to the application's actual request handling.

### Security

Metrics can reveal internal architecture details so this endpoint should be secured the same way other sensitive Actuator endpoints are secured.

---

## 13. Best Practices

- List available metric names before attempting to drill into a specific one
- Use tags to narrow investigation down to a precise dimension
- Monitor key built in metrics like memory CPU and request latency proactively
- Secure the metrics endpoint the same way other sensitive Actuator endpoints are secured
- Add custom application specific metrics for business relevant measurements

### Key Takeaway

1. The metrics endpoint exposes individual named measurements built on Micrometer
2. Listing available names and then drilling into a specific one covers most usage
3. Tags enable precise dimensional filtering of a metric's data
4. Common built in metrics cover JVM CPU HTTP and datasource behavior automatically

