# Micrometer Tracing

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-micrometer-tracing

*Micrometer Tracing is the concrete library powering full tracing in Spring and it sits between application code and whichever tracing backend is chosen instead of tying business code to one specific tool.*

![Correlation id covered the simpler log based approach while micrometer tracing is the concrete library powering full tracing in spring since it sits between application code and whichever tracing backend is chosen](../images/spring-boot-microservices-a-to-z-micrometer-tracing/1788325920927-426990989.png)

---

## 1. What is Micrometer Tracing?

Application code uses one consistent tracing api regardless of backend.

A bridge implementation translates that api to a specific backend library.

Swapping the bridge swaps the backend without touching business code.

> 💡 **Definition**
> 
> Micrometer Tracing is a facade library giving application code one consistent tracing api while a pluggable bridge implementation translates it to a specific underlying tracing library and backend.

---

## 2. Why Micrometer Tracing Matters

Writing application code directly against one specific tracing library locks every service to that one library and makes switching costly.

Writing against Micrometer Tracing's abstraction instead lets the underlying bridge change without touching any business code.

### What Micrometer Tracing Provides

- Freedom to switch tracing backends without rewriting application code
- One consistent api shared across every service on a platform
- Compatibility with multiple bridge implementations and backends
- A stable abstraction insulating business code from tooling changes

---

## 3. Analogy: A Universal Power Adapter

Picture a universal power adapter between an appliance and any wall socket where the appliance never needs to know which country socket it is plugged into and swapping the adapter alone lets it work anywhere without changing the appliance.

> 💡 **Analogy**
> 
> A universal power adapter between an appliance and any wall socket has the appliance never need to know which country socket it is plugged into. Swapping the adapter alone lets it work anywhere without changing the appliance itself. Micrometer Tracing insulates application code that same adaptable way.

![A universal power adapter between an appliance and any wall socket where the appliance never needs to know which country socket it is plugged into and swapping the adapter alone lets it work anywhere without changing the appliance](../images/spring-boot-microservices-a-to-z-micrometer-tracing/1788325921499-756734504.png)

---

## 4. Core Concepts

A few core ideas define exactly how Micrometer Tracing is structured.

### 4.1 One Consistent Api

Application code uses one consistent tracing api regardless of backend.

### 4.2 A Bridge Implementation

A bridge implementation translates that api to a specific backend library.

### 4.3 Swappable Backends

Swapping the bridge swaps the backend without touching business code.

![Core micrometer tracing ideas including application code uses one consistent tracing api regardless of backend a bridge implementation translates that api to a specific backend library and swapping the bridge swaps the backend without touching business code](../images/spring-boot-microservices-a-to-z-micrometer-tracing/1788325922099-781326699.png)

---

## 5. How It Works

Application calls flow through the bridge to the underlying library and finally out to the configured backend.

1. Application code calls the Micrometer Tracing api to create or read spans
2. The configured bridge translates those calls into the underlying library's format
3. The underlying library handles actual span creation and reporting
4. Finished spans are sent to whichever backend the reporter is configured for

![Application code calling the micrometer tracing api to create or read spans the configured bridge translating those calls into the underlying library's format the underlying library handling actual span creation and reporting and finished spans being sent to whichever backend the reporter is configured for](../images/spring-boot-microservices-a-to-z-micrometer-tracing/1788325922701-129808326.png)

---

## 6. Architecture & Components

Micrometer Tracing sits as a facade layer above the actual tracing implementation libraries covered later in this module.

- The Micrometer Tracing api used consistently by application code
- Bridge implementations such as the Brave or OpenTelemetry bridge
- A reporter sending finished spans to a specific backend
- Auto configuration wiring the chosen bridge into a Spring Boot application

| Coupling Choice | Tradeoff |
|---|---|
| Writing application code directly against one specific tracing library | Locks every service to that one library and makes switching costly |
| Writing against Micrometer Tracing's abstraction instead | Lets the underlying bridge change without touching any business code |

---

## 7. Setup & Configuration

Choosing a bridge dependency is the only decision needed to select the underlying tracing implementation.

**gradle**

```gradle
dependencies {
    implementation 'io.micrometer:micrometer-tracing-bridge-brave'
    implementation 'io.zipkin.reporter2:zipkin-reporter-brave'
}
```

This exact dependency pair selects the Brave bridge and reports finished spans to a Zipkin backend without any change to application code.

---

## 8. Basic Implementation

Application code interacts only with the Tracer interface regardless of which bridge is active.

**java**

```java
@Autowired
private Tracer tracer;

public void processOrder(Order order) {
    Span span = tracer.nextSpan().name("process-order").start();
    try (Tracer.SpanInScope ws = tracer.withSpan(span)) {
        orderProcessor.handle(order);
    } finally {
        span.end();
    }
}
```

This exact code works identically regardless of whether the Brave or OpenTelemetry bridge is configured underneath.

---

## 9. Advanced Concepts

Choosing direct library coupling versus the Micrometer Tracing abstraction dramatically affects how easily a platform can change tracing tools later.

### 9.1 Direct Library Coupling

Writing application code directly against one specific tracing library locks every service to that one library and makes switching costly.

### 9.2 The Micrometer Tracing Abstraction

Writing against Micrometer Tracing's abstraction instead lets the underlying bridge change without touching any business code.

![Writing application code directly against one specific tracing library locking every service to that one library and making switching costly compared to writing against micrometer tracing's abstraction instead letting the underlying bridge change without touching any business code](../images/spring-boot-microservices-a-to-z-micrometer-tracing/1788325923281-522438577.png)

---

## 10. Practical / Real-World Usage

A platform switching bridges shows exactly how the abstraction pays off during a real migration.

- A platform starts on the Brave bridge reporting to Zipkin
- It later switches to the OpenTelemetry bridge reporting to Jaeger
- Every service's application code never changed through the switch
- Only the bridge dependency and configuration were updated

![Platform starting on the Brave bridge reporting to Zipkin with it later switching to the OpenTelemetry bridge reporting to Jaeger so every service's application code never changed through the switch](../images/spring-boot-microservices-a-to-z-micrometer-tracing/1788325923844-377537580.png)

---

## 11. Error Handling & Troubleshooting

Most Micrometer Tracing issues trace back to a missing or conflicting bridge dependency.

| Problem | Likely Cause | Fix |
|---|---|---|
| No spans are ever created or reported | No bridge implementation was added to the classpath | Add a bridge dependency such as the Brave or OpenTelemetry bridge |
| Both Brave and OpenTelemetry bridges are on the classpath together | Two bridge dependencies were accidentally added at once | Keep only the single bridge implementation intended for use |
| Spans are created but never reach the backend | The reporter was never configured with the correct backend endpoint | Verify reporter configuration points at the correct backend address |
| Application code fails to compile after switching bridges | Code referenced bridge specific classes instead of the Micrometer api | Refactor code to use only the Micrometer Tracing abstraction |

> **Note**
> 
> Micrometer Tracing only delivers backend flexibility when application code consistently uses its abstraction rather than reaching into bridge specific classes.

---

## 12. Testing Performance & Security

### Testing

Verify spans created through the Micrometer Tracing api are correctly reported regardless of which bridge is active.

### Performance

The abstraction layer adds negligible overhead since it delegates directly to the underlying bridge implementation.

### Security

Keeping tracing dependencies up to date matters since they sit in the request path of every traced call.

---

## 13. Best Practices

- Write application code against the Micrometer Tracing api only
- Keep exactly one bridge implementation on the classpath
- Verify reporter configuration points at the correct backend
- Test tracing behavior after any bridge or backend change
- Keep tracing dependencies current across the platform

### Key Takeaway

1. Micrometer Tracing gives application code one consistent tracing api
2. A pluggable bridge translates that api to a specific underlying library
3. Switching backends requires no changes to application code
4. The next topics cover OpenTelemetry Zipkin and Jaeger the concrete tools it can bridge to

