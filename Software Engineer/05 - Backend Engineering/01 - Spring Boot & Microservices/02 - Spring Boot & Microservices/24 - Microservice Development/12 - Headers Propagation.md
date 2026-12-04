# Headers Propagation

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-headers-propagation

*Headers propagation carries context along every hop automatically beyond what service-to-service calls chose as how services connect since without it tracing and context information silently disappears.*

![Service to service calls chose how services connect with headers propagation carrying context along every hop automatically since without it tracing and context information silently disappears](../images/spring-boot-microservices-a-to-z-headers-propagation/1788171190957-800872657.png)

---

## 1. What is Headers Propagation?

A correlation id ties together every hop of one original request.

Tracing headers enable distributed request visualization.

Propagation must happen at every outgoing call explicitly.

> 💡 **Definition**
> 
> Headers propagation is the practice of carrying context such as a correlation id or tracing headers forward from an incoming request onto every outgoing call a service makes.

---

## 2. Why Headers Propagation Matters

Without headers propagation a request's journey across multiple services becomes impossible to trace end to end.

Propagating context consistently lets an operator follow one request's full path through an entire distributed system.

### What Headers Propagation Provides

- End to end traceability across every service a request touches
- Faster debugging through a shared correlation id
- A foundation for distributed tracing tooling
- Consistent context available at every hop

---

## 3. Analogy: A Tracking Number Through Courier Handoffs

Picture a tracking number that follows a package through every courier handoff where each courier reads and forwards the same number onward and the original sender can trace the full journey at the end.

> 💡 **Analogy**
> 
> A tracking number that follows a package through every courier handoff has each courier read and forward the same number onward. The original sender can trace the full journey at the end using that one consistent number. Headers propagation carries a correlation id the exact same consistent way.

![A tracking number that follows a package through every courier handoff with each courier reading and forwarding the same number onward and the original sender able to trace the full journey at the end](../images/spring-boot-microservices-a-to-z-headers-propagation/1788171191557-691853447.png)

---

## 4. Core Concepts

A few core ideas define exactly how headers propagation behaves.

### 4.1 Correlation Id

A correlation id ties together every hop of one original request.

### 4.2 Tracing Headers

Tracing headers enable distributed request visualization.

### 4.3 Explicit Propagation

Propagation must happen at every outgoing call explicitly.

![Core headers propagation ideas including correlation id ties together every hop of one original request tracing headers enable distributed request visualization and propagation must happen at every outgoing call explicitly](../images/spring-boot-microservices-a-to-z-headers-propagation/1788171192141-568272701.png)

---

## 5. How It Works

An interceptor captures incoming headers and reattaches them to every outgoing call.

1. An incoming request arrives carrying a correlation id header
2. An interceptor captures that header from the incoming context
3. It is attached to every outgoing call that service makes next
4. The full chain stays traceable across every hop involved

![Incoming request arriving carrying a correlation id header with an interceptor capturing that header from the incoming context it attached to every outgoing call that service makes next and the full chain staying traceable across every hop involved](../images/spring-boot-microservices-a-to-z-headers-propagation/1788171192741-896423670.png)

---

## 6. Architecture & Components

Headers propagation relies on interceptors layered onto every client from earlier in this module.

- Correlation id header as the shared identifier across a request's journey
- Client interceptor as what captures and forwards context
- MDC as the mechanism making context available for logging
- Distributed tracing tooling as what visualizes the propagated context

| Propagation Approach | Tradeoff |
|---|---|
| Manual header copying per call | Is easy to forget somewhere so one missed call breaks the trace at that exact point |
| Centralized interceptor based propagation instead | Applies consistently across every outgoing call automatically |

---

## 7. Setup & Configuration

A RestClient interceptor automatically propagates the correlation id from the current request's context.

**java**

```java
@Bean
public RestClient inventoryClient(RestClient.Builder builder) { return builder.baseUrl("http://inventory-service:8082").requestInterceptor((request, body, execution) -> { request.getHeaders().add("X-Correlation-Id", MDC.get("correlationId")); return execution.execute(request, body); }).build();
}
```

This exact interceptor attaches the correlation id stored in MDC to every outgoing call automatically.

---

## 8. Basic Implementation

A servlet filter captures the incoming correlation id header and stores it in MDC.

**java**

```java
@Component
public class CorrelationIdFilter extends OncePerRequestFilter { protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain) throws ServletException, IOException { String correlationId = request.getHeader("X-Correlation-Id"); MDC.put("correlationId", correlationId!= null? correlationId: UUID.randomUUID().toString()); chain.doFilter(request, response); MDC.clear(); }
}
```

This exact filter captures or generates a correlation id making it available for every downstream outgoing call.

---

## 9. Advanced Concepts

Choosing manual header copying versus centralized interceptor based propagation dramatically affects trace reliability.

### 9.1 Manual Header Copying

Manual header copying per call is easy to forget somewhere so one missed call breaks the trace at that exact point.

### 9.2 Centralized Interceptor Based Propagation

Centralized interceptor based propagation instead applies consistently across every outgoing call automatically.

![Manual header copying per call being easy to forget somewhere so one missed call breaks the trace at that exact point compared to centralized interceptor based propagation instead applying consistently across every outgoing call automatically](../images/spring-boot-microservices-a-to-z-headers-propagation/1788171193384-327501435.png)

---

## 10. Practical / Real-World Usage

A customer reporting a slow checkout shows exactly why headers propagation matters operationally.

- A customer reports a slow checkout
- Support searches logs across services by one correlation id
- The exact slow hop is identified within minutes
- No manual reconstruction of the request's journey was needed

![Customer reporting a slow checkout with support searching logs across services by one correlation id so the exact slow hop is identified within minutes](../images/spring-boot-microservices-a-to-z-headers-propagation/1788171194040-152175851.png)

---

## 11. Error Handling & Troubleshooting

Most headers propagation related issues trace back to a client missing the interceptor.

| Problem | Likely Cause | Fix |
|---|---|---|
| A trace breaks partway through a request's journey | One service's client was missing the propagation interceptor | Add the propagation interceptor to every configured client |
| Logs across services cannot be correlated | The correlation id was never captured into MDC | Add a filter capturing the correlation id into MDC on every request |
| A new correlation id is generated at every hop | The incoming header was ignored rather than reused | Reuse the incoming correlation id header when present |
| Async processing loses the correlation id | MDC context does not automatically propagate across threads | Explicitly propagate MDC context into async tasks |

> **Note**
> 
> A single missed client without the propagation interceptor can silently break end to end traceability for that entire hop.

---

## 12. Testing Performance & Security

### Testing

Verify a correlation id propagates correctly across a full multi service request chain.

### Performance

Header propagation adds negligible overhead while dramatically improving debugging efficiency.

### Security

Propagated headers should never carry sensitive data since they are often logged more casually than the payload.

---

## 13. Best Practices

- Adopt centralized interceptor based propagation rather than manual header copying
- Capture and reuse incoming correlation ids rather than always generating new ones
- Ensure MDC context propagates correctly into async tasks
- Never place sensitive data inside propagated headers
- Integrate propagation with distributed tracing tooling for full visibility

### Key Takeaway

1. Headers propagation carries context forward across every service to service call
2. A correlation id ties together every hop of one original request
3. Centralized interceptor based propagation is far more reliable than manual copying
4. It is essential for effective debugging in a distributed system

