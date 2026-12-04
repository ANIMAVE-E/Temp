# Server-side Load Balancing

*Spring Boot & Microservices › Load Balancing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-28-load-balancing/spring-boot-microservices-a-to-z-server-side-load-balancing

*Server-side load balancing moves that decision to a router in front so callers send every request to the router and never pick an instance themselves regardless of what language or framework the caller uses.*

![Client side load balancing covered the decision running inside the caller while server side load balancing moves that decision to a router in front since callers send every request to the router and never pick an instance themselves](../images/spring-boot-microservices-a-to-z-server-side-load-balancing/1788182260844-881430433.png)

---

## 1. What is Server-side Load Balancing?

A router or proxy sits between every caller and the instances.

The router applies the balancing strategy on the caller's behalf.

Callers only ever know the router's address not any instance.

> 💡 **Definition**
> 
> Server-side load balancing is a pattern where a router or proxy positioned between callers and instances applies the balancing strategy itself so every caller only ever needs to know the router's single address.

---

## 2. Why Server-side Load Balancing Matters

Embedding balancing logic in every language and framework a caller uses duplicates that logic across every different technology stack.

Centralizing balancing inside a router instead works for any caller and lets callers in any language benefit without embedded logic.

### What Server-side Load Balancing Provides

- Balancing that works identically regardless of caller language or framework
- No embedded balancing library needed inside every calling service
- Consistent balancing behavior enforced in one central place
- A natural fit for platforms with a mix of technology stacks

---

## 3. Analogy: An Airport Shuttle Dispatcher

Picture an airport shuttle dispatcher assigning passengers to vans where passengers just board whichever van the dispatcher points them to and the passenger never chooses a van on their own.

> 💡 **Analogy**
> 
> An airport shuttle dispatcher assigning passengers to vans has passengers just board whichever van the dispatcher points them to. The passenger never chooses a van on their own regardless of where they came from. Server-side load balancing assigns a request to an instance that exact same centralized way.

![An airport shuttle dispatcher assigning passengers to vans where passengers just board whichever van the dispatcher points them to and the passenger never chooses a van on their own](../images/spring-boot-microservices-a-to-z-server-side-load-balancing/1788182261454-683518459.png)

---

## 4. Core Concepts

A few core ideas define exactly how server-side load balancing behaves.

### 4.1 A Router In The Middle

A router or proxy sits between every caller and the instances.

### 4.2 Balancing On The Caller's Behalf

The router applies the balancing strategy on the caller's behalf.

### 4.3 One Known Address

Callers only ever know the router's address not any instance.

![Core server side load balancing ideas including a router or proxy sits between every caller and the instances the router applies the balancing strategy on the caller behalf and callers only ever know the router's address not any instance](../images/spring-boot-microservices-a-to-z-server-side-load-balancing/1788182262078-249600225.png)

---

## 5. How It Works

Every step of instance selection happens inside the router rather than inside the caller.

1. A caller sends a request to the router address only
2. The router applies its own balancing strategy to pick an instance
3. The router forwards the request to that chosen instance
4. The response flows back through the router to the original caller

![Caller sending a request to the router address only the router applying its own balancing strategy to pick an instance the router forwarding the request to that chosen instance and the response flowing back through the router to the original caller](../images/spring-boot-microservices-a-to-z-server-side-load-balancing/1788182262772-36071491.png)

---

## 6. Architecture & Components

Server-side load balancing centralizes every moving part inside one routing layer callers never bypass.

- A router or proxy such as a gateway or dedicated load balancer
- A balancing strategy applied consistently inside that router
- Calling services that only know the router's stable address
- The router's own connection to discovery for instance resolution

| Balancing Location | Tradeoff |
|---|---|
| Embedding balancing logic in every language and framework a caller uses | Duplicates that logic across every different technology stack |
| Centralizing balancing inside a router instead | Lets callers in any language benefit without embedded logic |

---

## 7. Setup & Configuration

A gateway route configured with an lb scheme uri is one common implementation of server-side load balancing.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: order-route uri: lb://order-service predicates: - Path=/orders/**
```

This exact route lets any caller reach order-service through the gateway without embedding any balancing logic of its own.

---

## 8. Basic Implementation

A non java caller can reach the same balanced destination using nothing more than a plain http call.

**java**

```java
// Any client in any language simply calls the gateway address
// curl -X GET https://gateway.internal/orders/123
// The gateway resolves and balances the destination internally
```

This exact interaction shows that a caller in any language needs no special balancing library since the router handles that entirely.

---

## 9. Advanced Concepts

Choosing embedded per language balancing logic versus a centralized router dramatically affects how well a polyglot platform scales.

### 9.1 Embedded Per Language Logic

Embedding balancing logic in every language and framework a caller uses duplicates that logic across every different technology stack.

### 9.2 A Centralized Router

Centralizing balancing inside a router instead lets callers in any language benefit without embedded logic.

![Embedding balancing logic in every language and framework a caller uses duplicating that logic across every different technology stack compared to centralizing balancing inside a router instead letting callers in any language benefit without embedded logic](../images/spring-boot-microservices-a-to-z-server-side-load-balancing/1788182263440-184349311.png)

---

## 10. Practical / Real-World Usage

A platform with services in several languages shows exactly how server-side balancing avoids per language duplication.

- A platform has services written in Java Python and Go
- Every one of them calls the same router address for order service
- None of them need any language specific balancing library
- Balancing behavior stays consistent regardless of caller technology

![Platform having services written in Java Python and Go with every one of them calling the same router address for order service so none of them need any language specific balancing library](../images/spring-boot-microservices-a-to-z-server-side-load-balancing/1788182264070-287797503.png)

---

## 11. Error Handling & Troubleshooting

Most server-side load balancing issues trace back to the router becoming a bottleneck or single point of failure.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every request fails when the router goes down | Only one router instance was deployed | Run the router as a redundant scaled fleet |
| The router adds noticeable latency to every call | The extra hop and instance resolution add overhead per request | Cache recent resolution results briefly inside the router |
| The router keeps sending traffic to a failed instance | The router's registry view has not refreshed recently | Reduce the router's refresh interval for faster updates |
| Different callers see inconsistent balancing behavior | Some callers bypass the router and call instances directly | Ensure every caller routes exclusively through the router |

> **Note**
> 
> Server-side load balancing only stays reliable when the router itself is deployed with the same redundancy as the services it fronts.

---

## 12. Testing Performance & Security

### Testing

Verify the router spreads traffic across every healthy instance rather than favoring just one.

### Performance

The extra network hop through the router is the primary performance cost compared to client-side balancing.

### Security

Centralizing balancing in a router makes it a natural place to also enforce authentication and rate limiting consistently.

---

## 13. Best Practices

- Run the router itself as a redundant scaled fleet not a single instance
- Cache instance resolution briefly inside the router to reduce overhead
- Ensure every caller routes exclusively through the router rather than bypassing it
- Use server-side balancing when calling services span multiple languages
- Prefer client-side balancing for latency sensitive internal calls within the same stack

### Key Takeaway

1. Server-side load balancing moves instance selection into a router in front of every instance
2. It works identically regardless of the calling service's language or framework
3. Callers only ever need to know the router's stable address
4. It complements client-side balancing depending on a platform's technology mix

