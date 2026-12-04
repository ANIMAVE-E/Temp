# Span

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-span

*A span is one single step within that larger trace and every trace is built entirely from one or more of these individual spans recorded as a request moves through the platform.*

![Trace covered the whole end to end request journey while a span is one single step within that larger trace since every trace is built entirely from one or more of these individual spans](../images/spring-boot-microservices-a-to-z-span/1788281334312-891156175.png)

---

## 1. What is a Span?

A span records a start time an end time and an operation name.

A span can carry tags and metadata describing what happened.

Spans can nest inside other spans to show nested work within a step.

> 💡 **Definition**
> 
> A span is a single recorded step within a trace capturing a start time an end time an operation name and optional tags describing what happened during that specific piece of work.

---

## 2. Why Spans Matter

Recording only one broad span covering an entire service call hides which specific step inside that call was slow.

Breaking work into several smaller nested spans instead pinpoints exactly which step consumed the most time.

### What Fine Grained Spans Provide

- Precise visibility into exactly which step consumed time
- The ability to nest work and see sub steps within a larger operation
- Rich metadata attached to the exact step it describes
- The building blocks every trace assembles into one connected picture

---

## 3. Analogy: One Stamped Leg Of A Flight

Picture one stamped leg on that full flight itinerary covered earlier where each leg records its own departure arrival and duration and stitching every leg together is what forms the complete itinerary.

> 💡 **Analogy**
> 
> One stamped leg on that full flight itinerary covered earlier has each leg record its own departure arrival and duration. Stitching every leg together is what forms the complete itinerary a traveler follows. A span records one step that same detailed way.

![One stamped leg on that full flight itinerary covered earlier where each leg records its own departure arrival and duration and stitching every leg together is what forms the complete itinerary](../images/spring-boot-microservices-a-to-z-span/1788281334889-203359037.png)

---

## 4. Core Concepts

A few core ideas define exactly what a span captures.

### 4.1 Timing And Naming

A span records a start time an end time and an operation name.

### 4.2 Tags And Metadata

A span can carry tags and metadata describing what happened.

### 4.3 Nested Spans

Spans can nest inside other spans to show nested work within a step.

![Core span ideas including a span records a start time an end time and an operation name a span can carry tags and metadata describing what happened and spans can nest inside other spans to show nested work within a step](../images/spring-boot-microservices-a-to-z-span/1788281335475-912554410.png)

---

## 5. How It Works

A span's lifecycle covers exactly the duration of one piece of work before it closes and reports.

1. A service starts handling one piece of work and opens a new span
2. The span records timing and metadata while that work runs
3. The span closes once that piece of work finishes
4. The closed span is reported to the tracing backend as part of its trace

![Service starting handling one piece of work and opening a new span the span recording timing and metadata while that work runs the span closing once that piece of work finishes and the closed span being reported to the tracing backend as part of its trace](../images/spring-boot-microservices-a-to-z-span/1788281336082-950787089.png)

---

## 6. Architecture & Components

A span is the fundamental data unit tracing instrumentation libraries create and report.

- A span id uniquely identifying that step
- Start and end timestamps bounding the operation's duration
- An operation name describing what the span represents
- Optional tags and a parent span reference for nesting

| Span Granularity | Tradeoff |
|---|---|
| Recording only one broad span covering an entire service call | Hides which specific step inside that call was slow |
| Breaking work into several smaller nested spans instead | Pinpoints exactly which step consumed the most time |

---

## 7. Setup & Configuration

Micrometer Tracing automatically creates spans for common operations like incoming web requests.

**yaml**

```yaml
management:
  tracing:
    sampling:
      probability: 1.0
```

This exact configuration ensures every incoming request automatically produces a span reported to the configured tracing backend.

---

## 8. Basic Implementation

A custom span can be created explicitly to cover a specific piece of application logic.

**java**

```java
@Autowired
private Tracer tracer;

public void processPayment(Order order) {
    Span span = tracer.nextSpan().name("process-payment").start();
    try (Tracer.SpanInScope ws = tracer.withSpan(span)) {
        paymentClient.charge(order);
    } finally {
        span.end();
    }
}
```

This exact code manually creates and closes a span covering the payment processing step within a larger trace.

---

## 9. Advanced Concepts

Choosing one broad span versus several nested smaller spans dramatically affects how precisely a slow step can be identified.

### 9.1 One Broad Span

Recording only one broad span covering an entire service call hides which specific step inside that call was slow.

### 9.2 Several Nested Spans

Breaking work into several smaller nested spans instead pinpoints exactly which step consumed the most time.

![Recording only one broad span covering an entire service call hiding which specific step inside that call was slow compared to breaking work into several smaller nested spans instead pinpointing exactly which step consumed the most time](../images/spring-boot-microservices-a-to-z-span/1788281336660-328455723.png)

---

## 10. Practical / Real-World Usage

Nested spans inside an order service call show exactly how granularity pinpoints a slow step.

- An order service span contains two nested spans for database and cache
- The database span shows an unusually long three hundred millisecond duration
- The slow step is identified immediately without guessing across the whole call
- The fix targets the exact database query rather than the whole service

![Order service span containing two nested spans for database and cache with the database span showing an unusually long three hundred millisecond duration so the slow step is identified immediately without guessing across the whole call](../images/spring-boot-microservices-a-to-z-span/1788281337246-905910522.png)

---

## 11. Error Handling & Troubleshooting

Most span related issues trace back to a span that was never closed or metadata that was never attached.

| Problem | Likely Cause | Fix |
|---|---|---|
| A span never appears in the completed trace | The span was never explicitly ended in application code | Ensure every manually created span is closed in a finally block |
| Spans lack useful context for debugging | No tags or metadata were attached to the span | Add relevant tags describing what the span represents |
| Nested spans appear disconnected from their parent | The parent span context was not properly propagated | Verify the current span context is active when child spans are created |
| A span shows an unexpectedly long duration | Work outside the intended operation was included inside the span | Scope the span tightly around only the intended operation |

> **Note**
> 
> A span only provides useful diagnostic value when it is scoped tightly around one operation and closed reliably even when that operation fails.

---

## 12. Testing Performance & Security

### Testing

Verify manually created spans close correctly including in failure paths where an exception is thrown.

### Performance

Creating spans adds minimal overhead but excessive nesting for trivial operations can add unnecessary noise and cost.

### Security

Span tags and metadata should avoid capturing sensitive values from the operation they describe.

---

## 13. Best Practices

- Close every manually created span reliably including in failure paths
- Scope spans tightly around one meaningful operation
- Attach useful tags without capturing sensitive data
- Nest spans for sub steps that benefit from independent visibility
- Avoid excessive nesting for trivial operations that add noise

### Key Takeaway

1. A span records one single step within a larger trace
2. Every trace is assembled entirely from its component spans
3. Fine grained nested spans pinpoint exactly where time was spent
4. The next two topics cover the trace id and span id that tie spans together

