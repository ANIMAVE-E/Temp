# Gateway Authentication

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-gateway-authentication

*Gateway authentication is the first identity check for external clients since those clients never reach a service directly without passing the gateway.*

![Service to service authentication covered identity between internal services while gateway authentication is the first identity check for external clients since those clients never reach a service directly without passing the gateway](../images/spring-boot-microservices-a-to-z-gateway-authentication/1788327543172-765283674.png)

---

## 1. What is Gateway Authentication?

The gateway sits in front of every downstream service at the edge.

It validates credentials or tokens before routing any request onward.

Rejected requests never consume any downstream service capacity.

> 💡 **Definition**
> 
> Gateway authentication is the practice where the gateway sits in front of every downstream service at the edge it validates credentials or tokens before routing any request onward and rejected requests never consume any downstream service capacity.

---

## 2. Why Gateway Authentication Matters

Skipping gateway level authentication and letting every service handle it alone duplicates validation logic and lets unauthenticated traffic reach every service.

Enforcing authentication at the gateway edge instead stops invalid requests before they ever consume downstream capacity.

### What Gateway Level Authentication Provides

- One consistent place where identity checks happen for external traffic
- Protection for downstream capacity from invalid or malicious requests
- Less duplicated validation logic spread across every service
- A natural place to apply rate limiting alongside authentication

---

## 3. Analogy: An Airport Security Checkpoint

Picture an airport security checkpoint before any gate is reachable where every passenger passes through the same checkpoint regardless of destination and no one walks directly onto a tarmac without clearing that first check.

> 💡 **Analogy**
> 
> An airport security checkpoint before any gate is reachable has every passenger pass through the same checkpoint regardless of destination. No one walks directly onto a tarmac without clearing that first check. A gateway plays that same checkpoint role for every external request entering the system.

![An airport security checkpoint before any gate is reachable where every passenger passes through the same checkpoint regardless of destination and no one walks directly onto a tarmac without clearing that first check](../images/spring-boot-microservices-a-to-z-gateway-authentication/1788327543818-907072360.png)

---

## 4. Core Concepts

A few core ideas define exactly how gateway authentication behaves.

### 4.1 Edge Positioning

The gateway sits in front of every downstream service at the edge.

### 4.2 Validation Before Routing

It validates credentials or tokens before routing any request onward.

### 4.3 Protecting Downstream Capacity

Rejected requests never consume any downstream service capacity.

![Core gateway authentication ideas including the gateway sits in front of every downstream service at the edge it validates credentials or tokens before routing any request onward and rejected requests never consume any downstream service capacity](../images/spring-boot-microservices-a-to-z-gateway-authentication/1788327544426-436726125.png)

---

## 5. How It Works

A single validation step at the edge decides whether a request is even allowed to continue toward any service.

1. An external client sends a request carrying a bearer token
2. The gateway intercepts the request before it reaches any service
3. The gateway validates the token signature and expiry
4. A valid request is forwarded onward while an invalid one is rejected immediately

![External client sending a request carrying a bearer token the gateway intercepting the request before it reaches any service the gateway validating the token signature and expiry and a valid request being forwarded onward while an invalid one is rejected immediately](../images/spring-boot-microservices-a-to-z-gateway-authentication/1788327545042-864932818.png)

---

## 6. Architecture & Components

Gateway authentication needs a single filter positioned in front of every routed request.

- A gateway filter that intercepts every incoming external request
- A token validation step shared across all routed traffic
- A rejection path that returns before any routing decision happens
- Routing rules that only apply once authentication has passed

| Authentication Placement | Tradeoff |
|---|---|
| Skipping gateway level authentication and letting every service handle it alone | Duplicates validation logic and lets unauthenticated traffic reach every service |
| Enforcing authentication at the gateway edge instead | Stops invalid requests before they ever consume downstream capacity |

---

## 7. Setup & Configuration

Enabling token validation on a Spring Cloud Gateway route needs only a security filter added to the gateway application.

**yaml**

```yaml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: https://auth-server/realms/platform
```

This exact configuration turns the gateway itself into a resource server validating every incoming token before routing.

---

## 8. Basic Implementation

Requiring authentication for every route while permitting a health check is a common minimal gateway security setup.

**java**

```java
http.authorizeExchange(auth -> auth
    .pathMatchers("/actuator/health").permitAll()
    .anyExchange().authenticated()
).oauth2ResourceServer(oauth2 -> oauth2.jwt());
```

This exact configuration blocks every route behind token validation except the exempted health check path.

---

## 9. Advanced Concepts

Choosing per service authentication only versus gateway level enforcement changes how far invalid traffic can travel.

### 9.1 Per Service Only

Skipping gateway level authentication and letting every service handle it alone duplicates validation logic and lets unauthenticated traffic reach every service.

### 9.2 Gateway Level Enforcement

Enforcing authentication at the gateway edge instead stops invalid requests before they ever consume downstream capacity.

![Skipping gateway level authentication and letting every service handle it alone duplicating validation logic and letting unauthenticated traffic reach every service compared to enforcing authentication at the gateway edge instead which stops invalid requests before they ever consume downstream capacity](../images/spring-boot-microservices-a-to-z-gateway-authentication/1788327545772-438956709.png)

---

## 10. Practical / Real-World Usage

A bot flooding the system with invalid requests shows exactly how a gateway shields downstream services from unauthenticated traffic.

- A bot begins flooding the system with requests carrying no valid token
- The gateway rejects every one of those requests at the edge immediately
- Downstream services never notice the flood and keep serving real traffic
- The incident stays invisible to customers using the platform normally

![Bot beginning to flood the system with requests carrying no valid token the gateway rejecting every one of those requests at the edge immediately and downstream services never noticing the flood and keeping serving real traffic](../images/spring-boot-microservices-a-to-z-gateway-authentication/1788327546639-313180445.png)

---

## 11. Error Handling & Troubleshooting

Most gateway authentication issues trace back to a misconfigured issuer a missing filter or a route that bypasses validation.

| Problem | Likely Cause | Fix |
|---|---|---|
| Valid requests are rejected at the gateway | The gateway issuer uri does not match the actual auth server | Verify the gateway issuer uri matches the auth server exactly |
| Requests reach services without any token check | A route was defined without the authentication filter applied | Apply the authentication filter consistently across every route |
| The gateway becomes a bottleneck under high load | Token validation cost is not accounted for in capacity planning | Scale gateway instances to match expected authentication load |
| A new route unexpectedly skips authentication | The route was added after the default deny rule was defined | Order route rules so the default deny rule always applies last |

> **Note**
> 
> Gateway authentication only protects the system when every route is covered and no path is accidentally left open.

---

## 12. Testing Performance & Security

### Testing

Verify a request without a valid token is rejected at the gateway before reaching any downstream service.

### Performance

Gateway level token validation adds a small fixed cost per request but saves far more by blocking invalid traffic early.

### Security

Keep gateway authentication rules explicit so no new route is ever exposed by accident.

---

## 13. Best Practices

- Enforce authentication at the gateway for all external traffic
- Keep authentication rules explicit rather than relying on defaults
- Scale gateway capacity to match expected authentication load
- Combine gateway authentication with per service checks for depth
- Test that every new route inherits the default authentication rule

### Key Takeaway

1. Gateway authentication is the first identity check for external clients
2. Edge validation protects downstream capacity from invalid traffic
3. Explicit route rules prevent accidental gaps in coverage
4. The next topic covers authorization decisions enforced at the gateway

