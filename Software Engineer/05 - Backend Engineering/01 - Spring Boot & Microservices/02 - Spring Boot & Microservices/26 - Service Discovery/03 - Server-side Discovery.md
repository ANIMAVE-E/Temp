# Server-side Discovery

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-server-side-discovery

*Server-side discovery moves the registry lookup off the caller and onto a router in front of every instance so callers only ever talk to the router and never touch the registry directly.*

![Client side discovery covered caller queries registry itself while server side discovery moves that lookup to a router in front since callers only ever talk to the router not the registry](../images/spring-boot-microservices-a-to-z-server-side-discovery/1788179503000-550299377.png)

---

## 1. What is Server-side Discovery?

A router or load balancer sits in front of every instance a caller might reach.

The router queries the registry on the caller behalf for every incoming request.

Callers never talk to the registry directly at any point.

> 💡 **Definition**
> 
> Server-side discovery is a pattern where a router sits between callers and instances querying the registry and forwarding each request on behalf of the caller so the caller never needs any discovery logic of its own.

---

## 2. Why Server-side Discovery Matters

Embedding discovery and balancing logic in every caller duplicates that logic across every language and framework in use.

Centralizing discovery behind one router instead keeps callers simple at the cost of an extra network hop.

### What Server-side Discovery Provides

- One shared router instead of duplicated discovery logic in every caller
- Callers stay simple with no registry client dependency at all
- Consistent balancing behavior enforced in a single place
- Natural support for calling services written in different languages

---

## 3. Analogy: A Hotel Front Desk

Picture a hotel front desk routing guest calls where guests dial one front desk number for anything and the front desk connects them to the right room or department.

> 💡 **Analogy**
> 
> A hotel front desk routing guest calls lets guests dial one front desk number for anything. The front desk connects them to the right room or department without the guest ever needing a direct extension. Server-side discovery routes a request that exact same way through one shared router.

![A hotel front desk routing guest calls where guests dial one front desk number for anything and the front desk connects them to the right room or department](../images/spring-boot-microservices-a-to-z-server-side-discovery/1788179503576-882278891.png)

---

## 4. Core Concepts

A few core ideas define exactly how server-side discovery behaves.

### 4.1 The Router

A router or load balancer sits in front of every instance a caller might reach.

### 4.2 Lookup On Behalf Of The Caller

The router queries the registry on the caller behalf for every incoming request.

### 4.3 No Direct Registry Access

Callers never talk to the registry directly at any point.

![Core server side discovery ideas including a router or load balancer sits in front of every instance the router queries the registry on the caller behalf and callers never talk to the registry directly](../images/spring-boot-microservices-a-to-z-server-side-discovery/1788179504161-681438775.png)

---

## 5. How It Works

Every step of discovery and balancing happens inside the router rather than inside the caller.

1. A calling service sends a request to the router address
2. The router queries the registry for healthy instances
3. The router picks one instance using its own balancing strategy
4. The router forwards the request to that chosen instance

![Calling service sending a request to the router address the router querying the registry for healthy instances the router picking one instance using its own balancing strategy and the router forwarding the request to that chosen instance](../images/spring-boot-microservices-a-to-z-server-side-discovery/1788179504778-993990146.png)

---

## 6. Architecture & Components

Server-side discovery centralizes every discovery concern inside one routing layer.

- A router or gateway positioned in front of every service
- The registry the router queries on every request
- A balancing strategy applied consistently inside the router
- Calling services that only know the router address

| Approach | Tradeoff |
|---|---|
| Embedding discovery and balancing logic in every caller | Duplicates that logic across every language and framework |
| Centralizing discovery behind one router instead | Keeps callers simple at the cost of an extra network hop |

---

## 7. Setup & Configuration

A Spring Cloud Gateway route pointing at a discovery driven destination is enough to enable server-side discovery.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: order-route uri: lb://order-service predicates: - Path=/orders/**
```

This exact route sends every matching request through the gateway which resolves order-service through the registry on the caller behalf.

---

## 8. Basic Implementation

The gateway dependency plus discovery client is enough to stand up a working router.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-gateway' implementation 'org.springframework.cloud:spring-cloud-starter-netflix-eureka-client'
}
```

This exact dependency pair lets a gateway instance both register itself and resolve other services through the shared registry.

---

## 9. Advanced Concepts

Choosing embedded discovery versus centralized routing dramatically affects how consistent balancing stays across a platform.

### 9.1 Embedded Discovery In Every Caller

Embedding discovery and balancing logic in every caller duplicates that logic across every language and framework.

### 9.2 Centralized Router

Centralizing discovery behind one router instead keeps callers simple at the cost of an extra network hop.

![Embedding discovery and balancing logic in every caller duplicating that logic across every language and framework compared to centralizing discovery behind one router instead keeping callers simple at the cost of an extra hop](../images/spring-boot-microservices-a-to-z-server-side-discovery/1788179505376-805734947.png)

---

## 10. Practical / Real-World Usage

A polyglot platform with services in several languages shows exactly why server-side discovery pays off.

- A polyglot platform has services written in several languages
- Every caller simply points at one router address
- No language specific discovery client is ever needed
- New languages can join the platform without adding discovery code

![Polyglot platform with services written in several languages with every caller simply pointing at one router address so no language specific discovery client is ever needed](../images/spring-boot-microservices-a-to-z-server-side-discovery/1788179505943-350616147.png)

---

## 11. Error Handling & Troubleshooting

Most server-side discovery issues trace back to the router itself becoming a bottleneck or a single point of failure.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every request fails when the router goes down | Only one router instance was ever deployed | Run the router as a horizontally scaled fleet behind its own balancer |
| The router adds noticeable latency to every call | The extra hop and registry query add overhead per request | Cache recent registry lookups briefly inside the router |
| The router keeps sending traffic to a failed instance | The router's registry view has not refreshed recently | Reduce the router's registry refresh interval |
| Routing rules become hard to reason about | Too many overlapping route definitions accumulated over time | Regularly review and simplify the router's route configuration |

> **Note**
> 
> Server-side discovery only stays reliable when the router itself is deployed with the same redundancy as the services it fronts.

---

## 12. Testing Performance & Security

### Testing

Verify the router spreads traffic across every healthy instance rather than favoring just one.

### Performance

The extra network hop through the router is the main performance cost compared to client-side discovery.

### Security

Centralizing discovery in the router makes it a natural place to enforce authentication and rate limiting consistently.

---

## 13. Best Practices

- Run the router itself as a redundant scaled fleet not a single instance
- Cache registry lookups briefly inside the router to reduce overhead
- Keep route definitions simple and reviewed regularly
- Use server-side discovery when calling services span multiple languages
- Prefer client-side discovery for latency sensitive internal calls

### Key Takeaway

1. Server-side discovery moves registry lookup into a router in front of every instance
2. Callers stay simple since they never talk to the registry directly
3. The tradeoff is an extra network hop through the router on every call
4. It fits polyglot platforms better than embedding discovery in every caller

