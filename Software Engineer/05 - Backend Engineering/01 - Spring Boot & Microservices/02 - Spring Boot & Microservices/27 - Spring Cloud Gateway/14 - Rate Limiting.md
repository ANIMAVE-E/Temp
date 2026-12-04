# Rate Limiting

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-rate-limiting

*Rate limiting controls how often a caller can do it so requests beyond a configured threshold are rejected or delayed instead of every request being processed regardless of volume.*

![Authorization at gateway covered controlling what a caller can do while rate limiting controls how often a caller can do it since requests beyond a configured threshold are rejected or delayed](../images/spring-boot-microservices-a-to-z-rate-limiting/1788181418295-639454472.png)

---

## 1. What is Rate Limiting?

A request budget is defined per caller over a time window.

Each request consumes from that caller's remaining budget.

Exceeding the budget triggers a too many requests response.

> 💡 **Definition**
> 
> Rate limiting is a gateway control that assigns each caller a request budget over a time window and rejects requests that exceed it with a too many requests response.

---

## 2. Why Rate Limiting Matters

Leaving every client free to send unlimited requests at any rate lets one misbehaving client degrade service for everyone else.

Enforcing a per client rate limit at the gateway instead contains any one client's impact regardless of how much it sends.

### What Rate Limiting Provides

- Protection against any single client overwhelming shared infrastructure
- Predictable capacity planning based on defined per client budgets
- A clear signal to clients through the too many requests response
- Containment of buggy or malicious traffic before it spreads impact

---

## 3. Analogy: A Theatre Ticket Booth

Picture a theatre ticket booth letting in a fixed number of people per minute where a crowd arrives all at once outside the doors and the booth admits them at a steady manageable pace instead.

> 💡 **Analogy**
> 
> A theatre ticket booth letting in a fixed number of people per minute has a crowd arrive all at once outside the doors. The booth admits them at a steady manageable pace instead of letting everyone rush in together. Rate limiting paces incoming requests that exact same controlled way.

![A theatre ticket booth letting in a fixed number of people per minute where a crowd arrives all at once outside the doors and the booth admits them at a steady manageable pace instead](../images/spring-boot-microservices-a-to-z-rate-limiting/1788181419150-884202604.png)

---

## 4. Core Concepts

A few core ideas define exactly how rate limiting behaves.

### 4.1 Per Caller Budget

A request budget is defined per caller over a time window.

### 4.2 Budget Consumption

Each request consumes from that caller's remaining budget.

### 4.3 Rejection On Excess

Exceeding the budget triggers a too many requests response.

![Core rate limiting ideas including a request budget is defined per caller over a time window each request consumes from that caller's remaining budget and exceeding the budget triggers a too many requests response](../images/spring-boot-microservices-a-to-z-rate-limiting/1788181420427-135188745.png)

---

## 5. How It Works

Every request is checked against its caller's budget before being allowed through.

1. A request arrives identified by api key or user or ip address
2. The rate limiter checks that caller's remaining token budget
3. A request within budget is allowed and the budget is decremented
4. A request over budget is rejected with a too many requests status

![Request arriving identified by api key or user or ip address the rate limiter checking that caller's remaining token budget a request within budget being allowed and the budget being decremented and a request over budget being rejected with a too many requests status](../images/spring-boot-microservices-a-to-z-rate-limiting/1788181421138-937636875.png)

---

## 6. Architecture & Components

Spring Cloud Gateway's rate limiter is built around a token bucket style algorithm backed by a shared store.

- A key resolver identifying the caller for each request
- A shared store such as Redis tracking remaining tokens
- A configured replenish rate and burst capacity per caller
- A RequestRateLimiter filter enforcing the check on matching routes

| Rate Control Approach | Tradeoff |
|---|---|
| Leaving every client free to send unlimited requests at any rate | Lets one misbehaving client degrade service for everyone else |
| Enforcing a per client rate limit at the gateway instead | Contains any one client's impact regardless of how much it sends |

---

## 7. Setup & Configuration

The RequestRateLimiter filter is configured with a replenish rate and burst capacity per route.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: orders-route uri: lb://order-service predicates: - Path=/orders/** filters: - name: RequestRateLimiter args: redis-rate-limiter.replenishRate: 10 redis-rate-limiter.burstCapacity: 20
```

This exact configuration allows ten requests per second on average with bursts up to twenty for the orders route.

---

## 8. Basic Implementation

A custom key resolver identifies callers by api key rather than the default remote address.

**java**

```java
@Bean
public KeyResolver apiKeyResolver() { return exchange -> Mono.justOrEmpty( exchange.getRequest().getHeaders().getFirst("X-Api-Key"));
}
```

This exact resolver applies the configured rate limit per api key rather than per network address.

---

## 9. Advanced Concepts

Choosing unlimited client access versus enforced per client limits dramatically affects platform stability under abuse.

### 9.1 Unlimited Client Access

Leaving every client free to send unlimited requests at any rate lets one misbehaving client degrade service for everyone else.

### 9.2 Enforced Per Client Limits

Enforcing a per client rate limit at the gateway instead contains any one client's impact regardless of how much it sends.

![Leaving every client free to send unlimited requests at any rate letting one misbehaving client degrade service for everyone else compared to enforcing a per client rate limit at the gateway instead containing any one client's impact regardless of how much it sends](../images/spring-boot-microservices-a-to-z-rate-limiting/1788181421753-395693865.png)

---

## 10. Practical / Real-World Usage

A buggy integration firing requests in a tight loop shows exactly why rate limiting protects the whole platform.

- A buggy integration starts firing requests in a tight loop
- The gateway's rate limiter caps that client at its configured budget
- Every other client continues receiving normal response times
- The platform stays healthy despite the misbehaving integration

![Buggy integration starting to fire requests in a tight loop with the gateway's rate limiter capping that client at its configured budget so every other client continues receiving normal response times](../images/spring-boot-microservices-a-to-z-rate-limiting/1788181422321-805897397.png)

---

## 11. Error Handling & Troubleshooting

Most rate limiting issues trace back to key resolver misconfiguration or a store that is unavailable.

| Problem | Likely Cause | Fix |
|---|---|---|
| All clients share the same rate limit unexpectedly | The key resolver is not correctly identifying individual callers | Verify the key resolver extracts a unique identifier per caller |
| Legitimate traffic gets rejected too aggressively | Replenish rate and burst capacity are set too low for real usage | Tune replenish rate and burst capacity to match actual traffic patterns |
| Rate limiting stops working entirely | The backing store such as Redis became unreachable | Monitor and ensure high availability of the rate limiter's backing store |
| Rate limit responses lack useful client guidance | No retry after header or clear message is returned | Include a retry after header and clear message in rejection responses |

> **Note**
> 
> Rate limiting only protects a platform fairly when the key resolver identifies individual callers correctly rather than accidentally grouping unrelated clients together.

---

## 12. Testing Performance & Security

### Testing

Verify traffic within budget is allowed and traffic exceeding it is consistently rejected with the expected status.

### Performance

Rate limiter checks add a small lookup cost per request against the backing store which should be sized for the platform's traffic.

### Security

Rate limiting is an important defense against abusive or malicious traffic patterns beyond simple accidental overload.

---

## 13. Best Practices

- Choose a key resolver that identifies distinct callers
- Tune replenish rate and burst capacity against real traffic data
- Monitor the health and availability of the rate limiter's backing store
- Return clear rejection responses including retry guidance
- Apply rate limiting consistently across every externally facing route

### Key Takeaway

1. Rate limiting caps how often a caller can send requests over time
2. It contains the impact of any single misbehaving or malicious client
3. A shared store backs the token bucket algorithm across gateway instances
4. It completes the security and stability controls built into the gateway layer

