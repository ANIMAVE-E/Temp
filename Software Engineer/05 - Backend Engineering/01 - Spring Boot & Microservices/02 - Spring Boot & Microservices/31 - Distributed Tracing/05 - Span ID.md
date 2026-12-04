# Span ID

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-span-id

*Span ID identifies one single step inside that larger shared trace so every new span gets its own fresh id even within the same trace instead of sharing one identifier across multiple steps.*

![Trace id covered the shared identifier for a whole request journey while span id identifies one single step inside that larger shared trace since every new span gets its own fresh id even within the same trace](../images/spring-boot-microservices-a-to-z-span-id/1788325364657-163118635.png)

---

## 1. What is a Span ID?

A span id is generated fresh every time a new span is opened.

The trace id stays constant while each span id changes per step.

A span id uniquely identifies one step even among many sibling spans.

> 💡 **Definition**
> 
> A span id is a unique identifier generated fresh for every new span so each step within a trace can be distinguished individually even while the trace id stays constant across the whole request.

---

## 2. Why Span IDs Matter

Reusing the same span id across multiple different steps makes it impossible to tell which step a specific timing belongs to.

Generating a fresh unique span id for every new step instead lets each step be identified and measured completely independently.

### What Unique Span IDs Provide

- Independent identification for every step within a trace
- Precise timing measurement isolated to one specific step
- A way to distinguish sibling spans running under the same trace
- The fine grained detail a trace id alone cannot provide

---

## 3. Analogy: A Seat Number On One Leg

Picture a seat number on one particular leg of a connecting flight where the booking reference stays the same across every leg of the trip and the seat number itself can differ on each individual leg boarded.

> 💡 **Analogy**
> 
> A seat number on one particular leg of a connecting flight has the booking reference stay the same across every leg of the trip. The seat number itself can differ on each individual leg boarded along the journey. A span id identifies one step that same individual way while the trace id stays constant.

![A seat number on one particular leg of a connecting flight where the booking reference stays the same across every leg of the trip and the seat number itself can differ on each individual leg boarded](../images/spring-boot-microservices-a-to-z-span-id/1788325365233-214307701.png)

---

## 4. Core Concepts

A few core ideas define exactly how a span id behaves.

### 4.1 Fresh Generation Per Span

A span id is generated fresh every time a new span is opened.

### 4.2 Constant Trace Id Versus Changing Span Id

The trace id stays constant while each span id changes per step.

### 4.3 Unique Among Siblings

A span id uniquely identifies one step even among many sibling spans.

![Core span id ideas including a span id is generated fresh every time a new span is opened the trace id stays constant while each span id changes per step and a span id uniquely identifies one step even among many sibling spans](../images/spring-boot-microservices-a-to-z-span-id/1788325365785-841522549.png)

---

## 5. How It Works

A receiving service keeps the inherited trace id while minting a brand new span id for its own work.

1. A service receives a request carrying an existing trace id
2. It opens a new span for its own work and generates a fresh span id
3. That new span keeps the original trace id while holding its own unique span id
4. The tracing backend uses both ids together to place that span correctly

![Service receiving a request carrying an existing trace id it opening a new span for its own work and generating a fresh span id that new span keeping the original trace id while holding its own unique span id and the tracing backend using both ids together to place that span correctly](../images/spring-boot-microservices-a-to-z-span-id/1788325366414-612862526.png)

---

## 6. Architecture & Components

Every span carries both a trace id and its own span id together as its complete context.

- A unique span id minted at the start of each span
- The inherited trace id carried alongside that span id
- A parent span id reference connecting nested spans
- The tracing backend combining both ids to render the full trace

| Span Id Strategy | Tradeoff |
|---|---|
| Reusing the same span id across multiple different steps | Makes it impossible to tell which step a specific timing belongs to |
| Generating a fresh unique span id for every new step instead | Lets each step be identified and measured completely independently |

---

## 7. Setup & Configuration

Span id generation happens automatically once tracing instrumentation is enabled.

**yaml**

```yaml
management:
  tracing:
    sampling:
      probability: 1.0
```

This exact configuration ensures every automatically created span receives its own unique span id under the active trace.

---

## 8. Basic Implementation

Reading the current span id alongside the trace id gives full context for logging.

**java**

```java
@Autowired
private Tracer tracer;

public void logCurrentContext() {
    var context = tracer.currentSpan().context();
    System.out.println("traceId=" + context.traceId() + " spanId=" + context.spanId());
}
```

This exact method logs both the shared trace id and the unique span id for the currently active span.

---

## 9. Advanced Concepts

Choosing reused span ids versus fresh unique ones dramatically affects how precisely individual steps can be measured.

### 9.1 Reused Span Ids

Reusing the same span id across multiple different steps makes it impossible to tell which step a specific timing belongs to.

### 9.2 Fresh Unique Span Ids

Generating a fresh unique span id for every new step instead lets each step be identified and measured completely independently.

![Reusing the same span id across multiple different steps making it impossible to tell which step a specific timing belongs to compared to generating a fresh unique span id for every new step instead letting each step be identified and measured completely independently](../images/spring-boot-microservices-a-to-z-span-id/1788325367032-403397104.png)

---

## 10. Practical / Real-World Usage

A checkout trace with four distinct spans shows exactly how span ids let each step be isolated.

- One trace for a checkout request contains four distinct spans
- Each of the four spans has its own unique span id under the same trace id
- An engineer can isolate timing for any single step using its own span id
- No confusion arises about which timing belongs to which step

![One trace for a checkout request containing four distinct spans with each of the four spans having its own unique span id under the same trace id so an engineer can isolate timing for any single step using its own span id](../images/spring-boot-microservices-a-to-z-span-id/1788325367599-407612035.png)

---

## 11. Error Handling & Troubleshooting

Most span id issues trace back to context that was not carried correctly between nested operations.

| Problem | Likely Cause | Fix |
|---|---|---|
| Two unrelated spans share the same span id | A span context was manually copied instead of freshly generated | Ensure each new span always generates its own fresh span id |
| A span appears with no connection to its parent | The parent span id reference was lost during propagation | Verify parent span context is passed correctly when nesting spans |
| Timing data is hard to attribute to a specific step | Too few spans were created leaving broad ambiguous ranges | Create additional spans around meaningful individual steps |
| Span ids appear malformed in the tracing backend | A custom span creation path bypassed the standard instrumentation | Use the standard tracing api for creating spans rather than custom logic |

> **Note**
> 
> Span ids only provide precise attribution when every meaningful step gets its own freshly generated identifier rather than reusing one across unrelated work.

---

## 12. Testing Performance & Security

### Testing

Verify each span within a trace carries a unique span id distinct from every sibling and parent span.

### Performance

Generating a span id is a lightweight operation adding negligible overhead compared to the operation it identifies.

### Security

Span ids carry no sensitive information on their own but should still be handled with the same care as other trace metadata.

---

## 13. Best Practices

- Always let the tracing library generate fresh span ids automatically
- Create meaningful spans for steps worth measuring independently
- Log trace id and span id together for full debugging context
- Verify parent span references stay intact through nested operations
- Use standard tracing apis rather than custom span creation logic

### Key Takeaway

1. A span id uniquely identifies one step within a shared trace
2. It changes with every new span while the trace id stays constant
3. Fresh unique span ids enable precise per step timing attribution
4. The next topic covers parent span the mechanism that connects nested spans together

