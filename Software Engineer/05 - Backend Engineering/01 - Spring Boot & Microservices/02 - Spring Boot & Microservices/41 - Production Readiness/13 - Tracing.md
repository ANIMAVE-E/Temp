# Tracing

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-tracing

*Tracing follows a single request as it travels across every service it touches inside a microservices system.*

![A request entering one service and calling another leading to a full trace being assembled](../images/spring-boot-microservices-a-to-z-tracing/1788694579828-240948349.png)

---

## 1. What is Tracing?

A single user action often triggers calls across several microservices before a response finally comes back.

Tracing stitches those individual calls together into one connected picture called a trace.

Spring Boot uses Micrometer Tracing paired with a bridge to either Brave or OpenTelemetry underneath it.

This builds directly on both the logging and metrics covered earlier in this module since a trace id can correlate log lines while span timing behaves much like a metric.

Traces typically export to a backend such as Zipkin or an OTLP compatible collector for visualization.

> 💡 **Definition**
> 
> Tracing is the practice of recording and connecting the individual spans of work a request generates as it moves across multiple services into one complete trace.

---

## 2. Why Tracing Matters

In a single monolith a slow request is usually easy to profile directly.

Across a dozen microservices figuring out which one actually caused the slowness becomes far harder without tracing.

### What Tracing Provides

- A complete timeline of every service a request passed through
- Precise timing for each individual step called a span
- A shared trace identifier that ties related log lines together across services
- A fast way to spot exactly which service introduced a delay

---

## 3. Analogy: A Package Tracking Number Across Carriers

Think of a trace like a single tracking number that follows a package across several different shipping carriers.

> 💡 **Analogy**
> 
> A package might start with one regional courier get handed to a national carrier and finally reach a local delivery driver. A single tracking number follows that package through every handoff so anyone can see exactly which carrier is holding it and how long each leg took. Tracing gives a request through a microservices system that exact same continuous tracking number as it moves from one service to the next.

![A package moving through courier pickup national carrier and local delivery before final delivery](../images/spring-boot-microservices-a-to-z-tracing/1788694580411-31157098.png)

---

## 4. Core Concepts

A small vocabulary describes how tracing represents a distributed request.

### 4.1 Trace Id

A single identifier shared across every service involved in handling one logical request.

### 4.2 Span

A span represents one unit of work such as a single service call and carries its own start time and duration.

### 4.3 Propagation

The trace and span identifiers travel between services through HTTP headers using a format such as W3C traceparent.

### 4.4 Exporters

An exporter sends completed spans to a backend like Zipkin or an OTLP collector for storage and visualization.

---

## 5. How It Works

Tracing instrumentation runs largely automatically once the right dependencies are on the classpath.

1. A request arrives at the first service with no existing trace context
2. Micrometer Tracing generates a new trace id and a root span
3. The service calls a downstream service and propagates the trace id through request headers
4. The downstream service creates a new child span linked to that same trace id
5. Every span across every service eventually exports to the tracing backend and gets assembled into one trace

---

## 6. Architecture & Components

Distributed tracing touches every service in a call chain along with a shared backend.

- Micrometer Tracing as the vendor neutral tracing facade
- A bridge implementation such as Brave or the OpenTelemetry bridge
- Header based propagation carrying trace context between services
- A tracing backend such as Zipkin storing and visualizing complete traces

| Concept | Scope | Example |
|---|---|---|
| Trace | The entire request across every service | One customer checkout from start to finish |
| Span | One unit of work within that trace | The call from order service to inventory service |
| Trace Id | The identifier tying every span together | A shared value present in every related log line |

---

## 7. Setup & Configuration

Enabling tracing typically means adding the Micrometer Tracing bridge and pointing it at an exporter.

**yaml**

```yaml
management:
  tracing:
    sampling:
      probability: 1.0
  zipkin:
    tracing:
      endpoint: http://zipkin:9411/api/v2/spans
```

---

## 8. Basic Implementation

Most spans get created automatically but a custom span can wrap a specific piece of business logic.

**java**

```java
@Service
public class PricingService {

    private final Tracer tracer;

    public PricingService(Tracer tracer) {
        this.tracer = tracer;
    }

    public int calculateDiscount(String orderId) {
        Span span = tracer.nextSpan().name("calculate-discount").start();
        try (Tracer.SpanInScope scope = tracer.withSpan(span)) {
            return 10;
        } finally {
            span.end();
        }
    }
}
```

This custom span now shows up nested inside the overall trace exactly like any automatically generated span from an HTTP call.

---

## 9. Advanced Concepts

Two refinements matter once tracing runs at real production volume.

### 9.1 Sampling

Recording every single trace at full volume can be expensive so most systems sample only a percentage of requests through management.tracing.sampling.probability.

### 9.2 Correlating Logs With Traces

Including the trace id inside every log line using MDC lets an engineer jump directly from a log message to the full distributed trace for that same request.

---

## 10. Practical / Real-World Usage

An engineer uses a trace to diagnose exactly why a checkout request feels slow.

- A customer reports a slow checkout experience
- The engineer opens the trace for that request in the tracing backend
- The trace shows the inventory service span taking far longer than every other span
- Attention immediately focuses on the inventory service instead of guessing across the whole system

---

## 11. Error Handling & Troubleshooting

Tracing gaps usually come from a missing propagation step somewhere in the call chain.

| Problem | Likely Cause | Fix |
|---|---|---|
| A trace breaks apart between two services | Trace headers were stripped by a proxy or manual HTTP call | Ensure every outbound call uses an instrumented client that propagates headers |
| Traces never appear in the backend | The exporter endpoint is misconfigured or unreachable | Verify the tracing backend url and network connectivity |
| Sampling misses the exact request being investigated | The sampling probability is set too low for the current need | Temporarily raise sampling probability while investigating an issue |

> **Note**
> 
> A trace id is only as useful as the log correlation built around it. Always include the trace id in every log line so an incident can move seamlessly between logs metrics and traces.

---

## 12. Testing Performance & Security

### Testing

Use an in memory tracing implementation in a test to assert that a specific span was created and properly nested.

### Performance

Full sampling at one hundred percent adds overhead at scale so most production systems lower the sampling probability once traffic grows.

### Security

Avoid attaching sensitive data as span tags since trace data often flows to a shared backend visible to many teams.

---

## 13. Best Practices

- Propagate trace context through every outbound call using instrumented clients
- Include the trace id in every log line for fast correlation
- Tune sampling probability to balance visibility against overhead
- Avoid putting sensitive data into span names or tags
- Treat tracing metrics and logging together as one connected observability story

### Key Takeaway

1. Tracing connects every span of work a request generates across multiple services
2. Trace ids and propagation headers make that connection possible
3. Sampling controls the tradeoff between full visibility and overhead
4. Combined with logging and metrics tracing completes the observability picture

