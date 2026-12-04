# Request Routing

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-request-routing

*Request routing steps back to the overall match and forward process since it ties routes predicates and filters into one complete flow that every incoming request follows through the gateway.*

![Route filters covered logic scoped to a single route while request routing steps back to the overall match and forward process since it ties routes predicates and filters into one complete flow](../images/spring-boot-microservices-a-to-z-request-routing/1788181007239-336239669.png)

---

## 1. What is Request Routing?

Matching selects exactly one route for a request.

Filtering transforms the request and later the response.

Forwarding sends the request to its destination.

> 💡 **Definition**
> 
> Request routing is the complete end to end flow a request follows through the gateway starting with predicate matching continuing through filter transformation and ending with forwarding to the destination service.

---

## 2. Why Request Routing Matters

Treating routing as a single opaque black box step makes debugging a misrouted request slow and confusing.

Understanding it as match filter forward instead lets an engineer pinpoint exactly which stage went wrong.

### What Understanding This Flow Provides

- A clear mental model for diagnosing any routing related issue
- The ability to reason about matching filtering and forwarding separately
- Faster root cause analysis when a request goes to the wrong place
- A foundation for every specific gateway feature covered elsewhere in this module

---

## 3. Analogy: A Post Office Delivering An Envelope

Picture a post office sorting and delivering an envelope where the address is read the route is planned and the envelope is delivered and every step happens in order before the envelope reaches its destination.

> 💡 **Analogy**
> 
> A post office sorting and delivering an envelope reads the address plans the route and delivers the envelope. Every step happens in order before the envelope reaches its destination rather than all at once. Request routing moves a request through the gateway that exact same staged way.

![A post office sorting and delivering an envelope where the address is read the route is planned and the envelope is delivered and every step happens in order before the envelope reaches its destination](../images/spring-boot-microservices-a-to-z-request-routing/1788181007875-855357994.png)

---

## 4. Core Concepts

A few core ideas define exactly what request routing consists of.

### 4.1 Matching

Matching selects exactly one route for a request.

### 4.2 Filtering

Filtering transforms the request and later the response.

### 4.3 Forwarding

Forwarding sends the request to its destination.

![Core request routing ideas including matching selects exactly one route for a request filtering transforms the request and later the response and forwarding sends the request to its destination](../images/spring-boot-microservices-a-to-z-request-routing/1788181008457-666550773.png)

---

## 5. How It Works

Every request follows the same three stage flow from entry to response.

1. A request enters the gateway from an external client
2. Predicates across the route table are evaluated for a match
3. The matched route's filter chain transforms the request
4. The gateway forwards it and returns the eventual response

![Request entering the gateway from an external client predicates across the route table being evaluated for a match the matched route's filter chain transforming the request and the gateway forwarding it and returning the eventual response](../images/spring-boot-microservices-a-to-z-request-routing/1788181009075-686962113.png)

---

## 6. Architecture & Components

Request routing is the composition of every piece covered earlier in this module working together.

- The route table holding every configured route
- Predicates deciding which single route matches a request
- Global and route specific filters transforming the request and response
- A forwarding client sending the final request to its destination

| Mental Model | Tradeoff |
|---|---|
| Treating routing as a single opaque black box step | Makes debugging a misrouted request slow and confusing |
| Understanding it as match filter forward instead | Lets an engineer pinpoint exactly which stage went wrong |

---

## 7. Setup & Configuration

Enabling gateway trace logging exposes each stage of request routing for debugging.

**yaml**

```yaml
logging: level: org.springframework.cloud.gateway: TRACE
```

This exact logging configuration reveals predicate evaluation filter execution and forwarding for every request.

---

## 8. Basic Implementation

A complete route definition demonstrates all three stages together in one place.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: orders-route uri: lb://order-service predicates: - Path=/orders/** filters: - StripPrefix=1
```

This exact route defines the matching predicate the transforming filter and the forwarding destination in a single unit.

---

## 9. Advanced Concepts

Choosing a black box view versus a staged view dramatically affects how fast a routing problem gets solved.

### 9.1 A Black Box View

Treating routing as a single opaque black box step makes debugging a misrouted request slow and confusing.

### 9.2 A Staged View

Understanding it as match filter forward instead lets an engineer pinpoint exactly which stage went wrong.

![Treating routing as a single opaque black box step making debugging a misrouted request slow and confusing compared to understanding it as match filter forward instead letting an engineer pinpoint exactly which stage went wrong](../images/spring-boot-microservices-a-to-z-request-routing/1788181009706-501143279.png)

---

## 10. Practical / Real-World Usage

A customer reported misrouted request shows exactly why the staged mental model speeds up diagnosis.

- A customer reports a request reaching the wrong service
- An engineer traces matching filtering and forwarding separately
- The issue is isolated to an overlapping predicate in minutes
- The fix is scoped precisely instead of guessing across the whole gateway

![Customer reporting a request reaching the wrong service with an engineer tracing matching filtering and forwarding separately so the issue is isolated to an overlapping predicate in minutes](../images/spring-boot-microservices-a-to-z-request-routing/1788181010383-747881242.png)

---

## 11. Error Handling & Troubleshooting

Most request routing issues fall cleanly into one of the three stages once traced deliberately.

| Problem | Likely Cause | Fix |
|---|---|---|
| A request never reaches any route | No predicate in the route table matches it | Review predicate configuration against the actual request |
| A request reaches the right route but wrong headers | A filter in the chain is misconfigured | Isolate and test the filter chain independently of matching |
| A request matches correctly but never arrives downstream | The forwarding destination uri is unreachable or misconfigured | Verify the destination uri and network path separately from matching |
| Debugging a routing issue takes far too long | The three stages were never separated during investigation | Trace matching filtering and forwarding as distinct steps |

> **Note**
> 
> Request routing only stays debuggable when engineers separate matching filtering and forwarding rather than treating the whole gateway as one indivisible black box.

---

## 12. Testing Performance & Security

### Testing

Test each stage of routing independently including predicate matching filter behavior and forwarding correctness.

### Performance

Every stage of request routing adds a small amount of latency so the full pipeline should be measured end to end under load.

### Security

Security relevant filters must complete before forwarding happens or protection is effectively bypassed.

---

## 13. Best Practices

- Enable trace logging when diagnosing a routing related issue
- Reason about matching filtering and forwarding as separate stages
- Test each stage independently rather than only end to end
- Document the intended flow for complex or unusual routes
- Keep the staged mental model in mind when adding new gateway features

### Key Takeaway

1. Request routing combines matching filtering and forwarding into one flow
2. Separating these stages makes debugging dramatically faster
3. Trace logging exposes each stage for direct inspection
4. This flow is the backbone every other gateway feature in this module attaches to

