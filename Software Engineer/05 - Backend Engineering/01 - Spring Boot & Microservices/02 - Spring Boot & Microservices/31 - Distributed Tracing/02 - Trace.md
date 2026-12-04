# Trace

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-trace

*A trace is the concrete unit that represents one complete request journey and every other concept in this module builds on top of that one idea from spans to propagation to sampling.*

![Why distributed tracing covered the general motivation while a trace is the concrete unit that represents one complete request journey since every other concept in this module builds on top of that one idea](../images/spring-boot-microservices-a-to-z-trace/1788281117595-279579042.png)

---

## 1. What is a Trace?

A trace represents one end to end request from start to finish.

A trace is composed of multiple spans one for each step.

A shared trace id ties every span back to the same overall trace.

> 💡 **Definition**
> 
> A trace is the unit representing one complete end to end request journey composed of multiple spans each covering one step and all tied together by a shared trace id.

---

## 2. Why Traces Matter

Viewing each service's span in isolation with no shared trace context leaves no way to see how the separate pieces relate to one another.

Viewing every span together under one shared trace instead shows the complete ordered picture of how a request flowed.

### What A Trace Provides

- A single connected view instead of scattered isolated span data
- An ordered picture of exactly how a request moved through the platform
- The foundation every tracing tool and dashboard is built around
- A shared identity that lets separate services agree on one journey

---

## 3. Analogy: A Full Flight Itinerary

Picture a full flight itinerary covering every leg of a journey where one itinerary ties together every connecting flight into a single trip and looking at one leg alone never shows the whole journey.

> 💡 **Analogy**
> 
> A full flight itinerary covering every leg of a journey has one itinerary tie together every connecting flight into a single trip. Looking at one leg alone never shows the whole journey a traveler took. A trace ties together every span that same complete way.

![A full flight itinerary covering every leg of a journey where one itinerary ties together every connecting flight into a single trip and looking at one leg alone never shows the whole journey](../images/spring-boot-microservices-a-to-z-trace/1788281118180-681453541.png)

---

## 4. Core Concepts

A few core ideas define exactly what a trace is.

### 4.1 One End To End Request

A trace represents one end to end request from start to finish.

### 4.2 Composed Of Spans

A trace is composed of multiple spans one for each step.

### 4.3 A Shared Trace Id

A shared trace id ties every span back to the same overall trace.

![Core trace ideas including a trace represents one end to end request from start to finish a trace is composed of multiple spans one for each step and a shared trace id ties every span back to the same overall trace](../images/spring-boot-microservices-a-to-z-trace/1788281118758-329351514.png)

---

## 5. How It Works

A trace grows as a request moves through each service that participates in handling it.

1. A request arrives at the first service and a trace begins
2. Each service the request passes through adds its own span to that trace
3. The trace grows to include every span across every service involved
4. The completed trace represents the full journey of that one request

![Request arriving at the first service and a trace beginning each service the request passes through adding its own span to that trace the trace growing to include every span across every service involved and the completed trace representing the full journey of that one request](../images/spring-boot-microservices-a-to-z-trace/1788281119376-932765136.png)

---

## 6. Architecture & Components

A trace is the top level container every other tracing concept in this module attaches to.

- A unique trace id generated at the start of a request
- A collection of spans each representing one step
- A tracing backend assembling spans into one connected trace
- A visual timeline representation used for investigation

| Viewing Approach | Tradeoff |
|---|---|
| Viewing each service's span in isolation with no shared trace context | Leaves no way to see how the separate pieces relate to one another |
| Viewing every span together under one shared trace instead | Shows the complete ordered picture of how a request flowed |

---

## 7. Setup & Configuration

Enabling tracing automatically starts a new trace for every request entering a service.

**yaml**

```yaml
management:
  tracing:
    sampling:
      probability: 1.0
  zipkin:
    tracing:
      endpoint: http://zipkin-server:9411/api/v2/spans
```

This exact configuration begins a trace for every incoming request and reports its spans to the configured Zipkin backend.

---

## 8. Basic Implementation

Reading the current trace id programmatically is useful for logging or debugging within a service.

**java**

```java
@Autowired
private Tracer tracer;

public void logCurrentTrace() {
    String traceId = tracer.currentSpan().context().traceId();
    System.out.println("Current trace id: " + traceId);
}
```

This exact code exposes the active trace id so it can be logged alongside other application output for correlation.

---

## 9. Advanced Concepts

Choosing isolated per service spans versus a connected shared trace dramatically affects how well a request's journey can be understood.

### 9.1 Isolated Spans

Viewing each service's span in isolation with no shared trace context leaves no way to see how the separate pieces relate to one another.

### 9.2 A Connected Shared Trace

Viewing every span together under one shared trace instead shows the complete ordered picture of how a request flowed.

![Viewing each service's span in isolation with no shared trace context leaving no way to see how the separate pieces relate to one another compared to viewing every span together under one shared trace instead showing the complete ordered picture of how a request flowed](../images/spring-boot-microservices-a-to-z-trace/1788281119977-203635640.png)

---

## 10. Practical / Real-World Usage

A checkout request touching four services shows exactly how one trace ties the whole journey together.

- A checkout request passes through gateway order payment and inventory
- One trace covers all four services under a single shared identity
- An engineer opens that one trace to see the entire checkout journey
- No separate investigation across four different log sources was needed

![Checkout request passing through gateway order payment and inventory with one trace covering all four services under a single shared identity so an engineer opens that one trace to see the entire checkout journey](../images/spring-boot-microservices-a-to-z-trace/1788281120540-146827698.png)

---

## 11. Error Handling & Troubleshooting

Most trace related issues trace back to a broken propagation link or an instrumentation gap.

| Problem | Likely Cause | Fix |
|---|---|---|
| A trace ends abruptly partway through a request | A downstream service never received the propagated trace context | Verify propagation headers are forwarded on every outbound call |
| Two related requests appear as separate traces | A new trace was started instead of continuing an existing one | Check that context propagation is configured correctly across the boundary |
| A trace is missing spans from a known service | That service was never instrumented for tracing | Add tracing dependencies and configuration to the missing service |
| Traces are hard to search or filter | No meaningful tags or metadata were attached to spans | Add relevant tags to spans for easier filtering later |

> **Note**
> 
> A trace only tells the complete story when every service in a request path contributes its span to the same shared trace.

---

## 12. Testing Performance & Security

### Testing

Verify a request touching several services produces one trace containing a span from each participating service.

### Performance

Trace overhead stays small per request but adds up at scale so sampling should be tuned for production traffic volume.

### Security

Trace data and metadata should be treated with the same care as logs since both can carry sensitive request details.

---

## 13. Best Practices

- Instrument every service in a request path consistently
- Verify propagation works across every type of call a platform makes
- Add meaningful tags to spans for easier searching later
- Tune sampling probability to balance visibility against overhead
- Treat trace metadata with the same care given to application logs

### Key Takeaway

1. A trace represents one complete request journey across every service it touches
2. It is composed of individual spans tied together by a shared trace id
3. It gives engineers one connected view instead of scattered isolated logs
4. The next topic covers spans the individual building blocks a trace is made of

