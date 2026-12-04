# Header Manipulation

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-header-manipulation

*Header manipulation covers adding removing and changing headers since headers carry metadata separate from the path or body that a gateway can transform independently as a request passes through.*

![Path rewrite covered transforming the url itself while header manipulation covers adding removing and changing headers since headers carry metadata separate from the path or body](../images/spring-boot-microservices-a-to-z-header-manipulation/1788181171967-46201149.png)

---

## 1. What is Header Manipulation?

AddRequestHeader attaches a header before forwarding.

RemoveRequestHeader strips a header before forwarding.

AddResponseHeader attaches a header on the way back.

> 💡 **Definition**
> 
> Header manipulation is the use of gateway filters to add remove or modify request and response headers as they pass through the gateway independent of the path or body.

---

## 2. Why Header Manipulation Matters

Letting client supplied headers reach internal services unfiltered risks spoofed or trusted internal headers being forged by clients.

Stripping and readding trusted headers at the gateway instead guarantees internal services only see gateway verified values.

### What Header Manipulation Provides

- Protection against clients forging trusted internal headers
- A place to attach tracing or routing metadata automatically
- The ability to strip sensitive internal headers from responses
- Consistent header handling across every route in one place

---

## 3. Analogy: A Shipping Label With Stamps

Picture a shipping label with stamps added at each warehouse where each warehouse adds or crosses out a stamp without touching the package and the contents inside never change throughout the journey.

> 💡 **Analogy**
> 
> A shipping label with stamps added at each warehouse has each warehouse add or cross out a stamp without touching the package. The contents inside never change throughout the journey even as the label accumulates new stamps. Header manipulation changes a request's headers that exact same way without touching the body.

![A shipping label with stamps added at each warehouse where each warehouse adds or crosses out a stamp without touching the package and the contents inside never change throughout the journey](../images/spring-boot-microservices-a-to-z-header-manipulation/1788181172558-997017378.png)

---

## 4. Core Concepts

A few core ideas define exactly how header manipulation behaves.

### 4.1 Adding Request Headers

AddRequestHeader attaches a header before forwarding.

### 4.2 Removing Request Headers

RemoveRequestHeader strips a header before forwarding.

### 4.3 Adding Response Headers

AddResponseHeader attaches a header on the way back.

![Core header manipulation ideas including add request header attaches a header before forwarding remove request header strips a header before forwarding and add response header attaches a header on the way back](../images/spring-boot-microservices-a-to-z-header-manipulation/1788181173205-559708891.png)

---

## 5. How It Works

Header filters run at both the pre forward and post response stages of the filter chain.

1. A request matches a route with header filters attached
2. Pre filters add or remove headers before forwarding
3. The destination service receives the modified header set
4. Post filters can modify headers on the response going back

![Request matching a route with header filters attached pre filters adding or removing headers before forwarding the destination service receiving the modified header set and post filters modifying headers on the response going back](../images/spring-boot-microservices-a-to-z-header-manipulation/1788181174275-783275452.png)

---

## 6. Architecture & Components

Spring Cloud Gateway ships several built in filters dedicated specifically to header manipulation.

- AddRequestHeader and RemoveRequestHeader built in filters
- AddResponseHeader and RemoveResponseHeader built in filters
- Custom filters for conditional or computed header values
- Global filters applying consistent headers across every route

| Header Trust Model | Tradeoff |
|---|---|
| Letting client supplied headers reach internal services unfiltered | Risks spoofed or trusted internal headers being forged by clients |
| Stripping and readding trusted headers at the gateway instead | Guarantees internal services only see gateway verified values |

---

## 7. Setup & Configuration

Removing a client supplied header before adding a trusted one is a common security pattern.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: orders-route uri: lb://order-service predicates: - Path=/orders/** filters: - RemoveRequestHeader=X-User-Id - AddRequestHeader=X-Gateway-Verified, true
```

This exact route strips any client supplied user id header and adds a verified marker before forwarding.

---

## 8. Basic Implementation

A custom filter can compute a header value dynamically based on authenticated request context.

**java**

```java
@Component
public class UserIdHeaderFilterFactory extends AbstractGatewayFilterFactory<Object> { public UserIdHeaderFilterFactory() { super(Object.class); } public GatewayFilter apply(Object config) { return (exchange, chain) -> { String userId = resolveAuthenticatedUserId(exchange); exchange.getRequest().mutate().header("X-User-Id", userId); return chain.filter(exchange); }; }
}
```

This exact filter replaces any client supplied user id header with the value resolved from the authenticated session.

---

## 9. Advanced Concepts

Choosing unfiltered client headers versus gateway verified headers dramatically affects internal trust guarantees.

### 9.1 Unfiltered Client Headers

Letting client supplied headers reach internal services unfiltered risks spoofed or trusted internal headers being forged by clients.

### 9.2 Gateway Verified Headers

Stripping and readding trusted headers at the gateway instead guarantees internal services only see gateway verified values.

![Letting client supplied headers reach internal services unfiltered risking spoofed or trusted internal headers being forged by clients compared to stripping and readding trusted headers at the gateway instead guaranteeing internal services only see gateway verified values](../images/spring-boot-microservices-a-to-z-header-manipulation/1788181175131-203062112.png)

---

## 10. Practical / Real-World Usage

Internal services trusting an authenticated user id header shows exactly why stripping client supplied values matters.

- Internal services trust an authenticated user id header
- The gateway strips any client supplied version then adds its own
- No client can ever forge its way into another user's identity
- Every internal service can safely trust that header's value

![Internal services trusting an authenticated user id header with the gateway stripping any client supplied version then adding its own so no client can ever forge its way into another user's identity](../images/spring-boot-microservices-a-to-z-header-manipulation/1788181175775-854811326.png)

---

## 11. Error Handling & Troubleshooting

Most header manipulation issues trace back to filter ordering or a header that was never stripped.

| Problem | Likely Cause | Fix |
|---|---|---|
| A trusted header can be forged by clients | The client supplied value was never removed first | Always remove before re adding any trusted header |
| An added header never reaches the destination | The add filter ran after forwarding instead of before | Verify the filter runs as a pre filter in the correct order |
| A response header leaks internal implementation details | No filter strips it before the response reaches the client | Add a RemoveResponseHeader filter for that sensitive header |
| Header values differ unexpectedly between routes | Header filters were configured inconsistently across routes | Centralize common header logic into a shared or global filter |

> **Note**
> 
> Header manipulation only protects internal services when trusted headers are stripped before being reset rather than simply appended alongside whatever the client sent.

---

## 12. Testing Performance & Security

### Testing

Verify a forged client header is overwritten and never trusted downstream.

### Performance

Header manipulation is lightweight and adds negligible overhead compared to the network call itself.

### Security

Any header internal services trust for identity or authorization must be stripped and reset at the gateway boundary.

---

## 13. Best Practices

- Always remove before re adding any header internal services trust
- Strip sensitive internal headers from responses before they leave the gateway
- Centralize common header logic in shared or global filters
- Document which headers are gateway verified versus client supplied
- Test header manipulation explicitly against forged client input

### Key Takeaway

1. Header manipulation adds removes and changes headers independent of the path
2. Stripping and re adding trusted headers protects internal services from forgery
3. Built in filters cover most common request and response header needs
4. It works alongside path rewrite to fully control what a downstream service sees

