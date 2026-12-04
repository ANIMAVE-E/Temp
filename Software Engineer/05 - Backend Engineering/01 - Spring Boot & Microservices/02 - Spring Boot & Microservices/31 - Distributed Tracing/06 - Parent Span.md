# Parent Span

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-parent-span

*Parent Span is what ties each child span back to the step that triggered it and that link is what turns a loose set of spans into an ordered tree instead of a flat unrelated collection.*

![Span id covered how each step gets its own unique identifier while parent span is what ties each child span back to the step that triggered it since that link is what turns a loose set of spans into an ordered tree](../images/spring-boot-microservices-a-to-z-parent-span/1788325467111-713684040.png)

---

## 1. What is a Parent Span?

A child span stores the span id of whichever span created it.

The root span of a trace has no parent since it started the journey.

Following parent links upward reconstructs the full call hierarchy.

> 💡 **Definition**
> 
> A parent span is the reference a child span stores pointing back to whichever span created it letting the full nested call hierarchy be reconstructed by following those links upward to the root.

---

## 2. Why Parent Span Matters

Storing only a trace id with no parent span reference at all leaves spans flat with no way to show which step called which other.

Recording a parent span reference on every child span instead lets the tracing backend render the exact nested call structure.

### What Parent Span References Provide

- An ordered nested view instead of a flat unrelated list of spans
- Clear visibility into which step triggered which other step
- The structure that powers waterfall style trace visualizations
- A way to reconstruct the full call hierarchy from individual spans

---

## 3. Analogy: A Family Tree

Picture a family tree showing who descends from whom where each person's entry points back to exactly one parent above and following those links upward reveals the full ancestry at a glance.

> 💡 **Analogy**
> 
> A family tree showing who descends from whom has each person's entry point back to exactly one parent above. Following those links upward reveals the full ancestry at a glance without any confusion. A parent span connects nested spans that exact same traceable way.

![A family tree showing who descends from whom where each person's entry points back to exactly one parent above and following those links upward reveals the full ancestry at a glance](../images/spring-boot-microservices-a-to-z-parent-span/1788325467683-721016887.png)

---

## 4. Core Concepts

A few core ideas define exactly how parent span references behave.

### 4.1 Storing The Creator's Span Id

A child span stores the span id of whichever span created it.

### 4.2 The Root Span Has No Parent

The root span of a trace has no parent since it started the journey.

### 4.3 Reconstructing The Hierarchy

Following parent links upward reconstructs the full call hierarchy.

![Core parent span ideas including a child span stores the span id of whichever span created it the root span of a trace has no parent since it started the journey and following parent links upward reconstructs the full call hierarchy](../images/spring-boot-microservices-a-to-z-parent-span/1788325468255-482265527.png)

---

## 5. How It Works

Every new span records exactly which span it descended from before joining the trace.

1. A service receives a request carrying an active span context
2. It opens a new child span and records the incoming span as its parent
3. That child span may in turn become the parent of further nested spans
4. The tracing backend uses every parent link to draw the full span tree

![Service receiving a request carrying an active span context it opening a new child span and recording the incoming span as its parent that child span in turn becoming the parent of further nested spans and the tracing backend using every parent link to draw the full span tree](../images/spring-boot-microservices-a-to-z-parent-span/1788325468837-487553566.png)

---

## 6. Architecture & Components

Parent span references are what let a tracing backend render a proper nested waterfall rather than a flat list.

- A parent span id field carried alongside every child span
- A root span marked with no parent reference at all
- A tracing backend traversing parent links to build the tree
- Waterfall visualizations rendered directly from that reconstructed tree

| Span Relationship Tracking | Tradeoff |
|---|---|
| Storing only a trace id with no parent span reference at all | Leaves spans flat with no way to show which step called which other |
| Recording a parent span reference on every child span instead | Lets the tracing backend render the exact nested call structure |

---

## 7. Setup & Configuration

Parent span linkage happens automatically whenever tracing instrumentation creates a new span within an active context.

**yaml**

```yaml
management:
  tracing:
    sampling:
      probability: 1.0
```

This exact configuration ensures every automatically created span correctly records its parent within the active tracing context.

---

## 8. Basic Implementation

Creating a child span explicitly within an active parent context demonstrates the linkage directly.

**java**

```java
@Autowired
private Tracer tracer;

public void processPayment(Order order) {
    Span parent = tracer.currentSpan();
    Span child = tracer.nextSpan(parent).name("charge-payment").start();
    try (Tracer.SpanInScope ws = tracer.withSpan(child)) {
        paymentClient.charge(order);
    } finally {
        child.end();
    }
}
```

This exact code opens a new child span explicitly linked to the currently active parent span.

---

## 9. Advanced Concepts

Choosing no parent tracking versus recording parent references dramatically affects whether a trace's structure can be understood.

### 9.1 No Parent Tracking

Storing only a trace id with no parent span reference at all leaves spans flat with no way to show which step called which other.

### 9.2 Recording Parent References

Recording a parent span reference on every child span instead lets the tracing backend render the exact nested call structure.

![Storing only a trace id with no parent span reference at all leaving spans flat with no way to show which step called which other compared to recording a parent span reference on every child span instead letting the tracing backend render the exact nested call structure](../images/spring-boot-microservices-a-to-z-parent-span/1788325469417-542415923.png)

---

## 10. Practical / Real-World Usage

A three level call chain shows exactly how parent span references build a readable nested view.

- A gateway span calls an order service span which calls a payment service span
- Each child span records the step that directly called it as its parent
- The dashboard renders this as a clear three level nested waterfall
- Anyone viewing the trace immediately understands the full call structure

![Gateway span calling an order service span which calls a payment service span with each child span recording the step that directly called it as its parent so the dashboard renders this as a clear three level nested waterfall](../images/spring-boot-microservices-a-to-z-parent-span/1788325469983-904341587.png)

---

## 11. Error Handling & Troubleshooting

Most parent span issues trace back to a context that was lost across an asynchronous boundary.

| Problem | Likely Cause | Fix |
|---|---|---|
| A span appears disconnected from its expected parent | The parent context was not carried across an async boundary | Propagate the span context explicitly into asynchronous tasks |
| A trace renders as flat instead of nested | Child spans were created without referencing the active parent | Verify new spans are opened using the current active span as parent |
| Multiple root spans appear for what should be one trace | Context propagation failed somewhere between services | Check propagation headers are forwarded correctly across service calls |
| The rendered call tree looks structurally wrong | Spans were closed out of order relative to their nesting | Ensure child spans close before their parent span closes |

> **Note**
> 
> Parent span references only produce a correct call tree when context propagates cleanly across every boundary a request crosses including asynchronous ones.

---

## 12. Testing Performance & Security

### Testing

Verify nested spans in a multi service call render with the correct parent child relationships in the tracing backend.

### Performance

Recording a parent reference adds negligible overhead since it is simply one additional field carried alongside each span.

### Security

Parent span references reveal internal call structure so trace access should stay restricted to trusted internal teams.

---

## 13. Best Practices

- Always create child spans from the currently active parent context
- Propagate span context explicitly across asynchronous boundaries
- Close child spans before their parent span closes
- Verify nested trace structure looks correct during testing
- Restrict trace access to trusted internal teams given the structural detail it reveals

### Key Takeaway

1. A parent span reference links every child span back to its creator
2. The root span alone has no parent since it starts the trace
3. This linkage is what turns individual spans into a readable nested tree
4. The next topic covers context propagation the mechanism that carries this linkage forward

