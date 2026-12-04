# Global Filters

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-global-filters

*Global filters apply automatically to every route without attachment so they run on every request regardless of which route matched instead of needing to be wired into each route individually.*

![Filters covered logic attached to a specific route while global filters apply automatically to every route without attachment since they run on every request regardless of which route matched](../images/spring-boot-microservices-a-to-z-global-filters/1788180862276-528815078.png)

---

## 1. What is a Global Filter?

A global filter implements the GlobalFilter interface.

It applies to every route with no per route configuration.

Ordering controls where it runs relative to other global filters.

> 💡 **Definition**
> 
> A global filter is a filter implementing the GlobalFilter interface that runs automatically on every request through the gateway regardless of which specific route matched.

---

## 2. Why Global Filters Matter

Attaching the same logging filter to every route individually risks missing it on a route added later by mistake.

Registering it as a global filter instead guarantees every route including future ones is covered.

### What Global Filters Provide

- Guaranteed coverage across every route including ones added later
- One shared place for logic that should never depend on per route wiring
- Reduced risk of accidentally missing a route during configuration
- A clean separation between universal concerns and route specific ones

---

## 3. Analogy: A Building Wide Fire Alarm

Picture a building wide fire alarm system where every floor is covered without installing a separate alarm per room and one system protects the entire building uniformly.

> 💡 **Analogy**
> 
> A building wide fire alarm system covers every floor without installing a separate alarm per room. One system protects the entire building uniformly including rooms added in a later renovation. A global filter protects every route that exact same automatic way.

![A building wide fire alarm system where every floor is covered without installing a separate alarm per room and one system protects the entire building uniformly](../images/spring-boot-microservices-a-to-z-global-filters/1788180862944-130332833.png)

---

## 4. Core Concepts

A few core ideas define exactly how global filters behave.

### 4.1 The GlobalFilter Interface

A global filter implements the GlobalFilter interface.

### 4.2 Automatic Coverage

It applies to every route with no per route configuration.

### 4.3 Ordering

Ordering controls where it runs relative to other global filters.

![Core global filter ideas including a global filter implements the global filter interface it applies to every route with no per route configuration and ordering controls where it runs relative to other global filters](../images/spring-boot-microservices-a-to-z-global-filters/1788180863578-517780678.png)

---

## 5. How It Works

Global filters and route specific filters combine into one chain for every matched request.

1. A request arrives and a matching route is selected
2. Every registered global filter runs in its configured order
3. Route specific filters then run on top of that global chain
4. The combined chain determines the final request and response

![Request arriving and a matching route being selected every registered global filter running in its configured order route specific filters then running on top of that global chain and the combined chain determining the final request and response](../images/spring-boot-microservices-a-to-z-global-filters/1788180864192-393398017.png)

---

## 6. Architecture & Components

Global filters sit at the same level as the routing engine rather than inside any single route.

- GlobalFilter implementations registered as Spring beans
- An ordering mechanism deciding execution sequence among them
- Automatic combination with route specific filters at request time
- No per route configuration required to activate a global filter

| Filter Placement | Tradeoff |
|---|---|
| Attaching the same logging filter to every route individually | Risks missing it on a route added later by mistake |
| Registering it as a global filter instead | Guarantees every route including future ones is covered |

---

## 7. Setup & Configuration

A global filter is registered simply by being a Spring bean implementing GlobalFilter.

**java**

```java
@Component
public class TraceIdGlobalFilter implements GlobalFilter, Ordered { public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) { exchange.getRequest().mutate().header("X-Trace-Id", java.util.UUID.randomUUID().toString()); return chain.filter(exchange); } public int getOrder() { return -1; }
}
```

This exact bean attaches a trace id header to every request through the gateway with no route level wiring needed.

---

## 8. Basic Implementation

Multiple global filters coexist and run in the order their getOrder values define.

**java**

```java
@Component
public class LoggingGlobalFilter implements GlobalFilter, Ordered { public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) { System.out.println("Incoming request path: " + exchange.getRequest().getPath()); return chain.filter(exchange); } public int getOrder() { return 0; }
}
```

This exact filter logs every incoming request path and runs immediately after the trace id filter based on their relative order values.

---

## 9. Advanced Concepts

Choosing per route attachment versus a global filter dramatically affects long term coverage guarantees.

### 9.1 Per Route Attachment

Attaching the same logging filter to every route individually risks missing it on a route added later by mistake.

### 9.2 Global Registration

Registering it as a global filter instead guarantees every route including future ones is covered.

![Attaching the same logging filter to every route individually risking missing it on a route added later by mistake compared to registering it as a global filter instead guaranteeing every route including future ones is covered](../images/spring-boot-microservices-a-to-z-global-filters/1788180864896-668351924.png)

---

## 10. Practical / Real-World Usage

A platform wanting every request traced shows exactly why a global filter is the right tool for universal concerns.

- A platform wants every request tagged with a unique trace id
- A global filter adds that trace id header on every single request
- New routes added later automatically get trace ids too
- No developer had to remember to attach anything to new routes

![Platform wanting every request tagged with a unique trace id with a global filter adding that trace id header on every single request so new routes added later automatically get trace ids too](../images/spring-boot-microservices-a-to-z-global-filters/1788180865578-317620828.png)

---

## 11. Error Handling & Troubleshooting

Most global filter issues trace back to ordering conflicts or an accidentally expensive filter.

| Problem | Likely Cause | Fix |
|---|---|---|
| A global filter runs at the wrong point in the chain | Its Ordered value conflicts with another filter's expectations | Review and adjust order values across all global filters |
| Every request slows down after adding a global filter | The filter performs expensive work on the request path | Move expensive work off the hot path or make it asynchronous |
| A global filter accidentally affects only some routes | Conditional logic inside the filter unintentionally skips some paths | Review the filter's internal conditions for unintended exclusions |
| Two global filters conflict when modifying the same header | Ordering between them was never explicitly considered | Set explicit order values so the intended filter wins |

> **Note**
> 
> Global filters only stay safe when their logic is lightweight and universally applicable since they run unconditionally on every single request.

---

## 12. Testing Performance & Security

### Testing

Verify a global filter's effect appears consistently across requests to several different routes.

### Performance

Global filters run on every single request so their performance cost multiplies across the entire platform's traffic.

### Security

Global filters are a strong place to enforce universal security checks that must never be skipped for any route.

---

## 13. Best Practices

- Reserve global filters for logic that applies to every route
- Keep global filter logic lightweight given how often it runs
- Set explicit order values whenever multiple global filters interact
- Use global filters for security checks that must never be skipped
- Prefer route specific filters for anything that is not truly universal

### Key Takeaway

1. Global filters run on every request without any per route wiring
2. They guarantee coverage even for routes added later
3. Ordering controls how they interact with each other and with route specific filters
4. They complement route filters covered earlier by handling universal concerns

