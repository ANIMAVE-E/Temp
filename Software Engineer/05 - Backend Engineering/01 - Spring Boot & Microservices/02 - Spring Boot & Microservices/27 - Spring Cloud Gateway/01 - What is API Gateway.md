# What is API Gateway

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-what-is-api-gateway

*An API Gateway is the single entry point external clients call instead of every internal service directly so it routes every incoming request to the right internal service on their behalf.*

![Service discovery covered how instances find each other internally while an api gateway is the single entry point external clients call instead since it routes every incoming request to the right internal service](../images/spring-boot-microservices-a-to-z-what-is-api-gateway/1788180405621-253544240.png)

---

## 1. What is an API Gateway?

A single external entry point hides internal service topology from the outside world.

Routing rules map incoming paths to internal services.

Cross cutting concerns can live at the gateway layer rather than in every service.

> 💡 **Definition**
> 
> An API Gateway is a single entry point that sits in front of a microservices platform routing every incoming external request to the correct internal service while hiding the platform's internal topology.

---

## 2. Why an API Gateway Matters

Exposing every internal service directly to external clients leaks internal topology and duplicates cross cutting concerns.

Placing an API Gateway in front instead hides internal topology and centralizes those concerns.

### What an API Gateway Provides

- One stable address external clients depend on
- Freedom to reorganize internal services without breaking clients
- A natural place to centralize authentication and rate limiting
- Simpler client code that never needs to know internal service layout

---

## 3. Analogy: A Hotel Concierge Desk

Picture a hotel concierge desk where guests ask the concierge instead of wandering every department and the concierge directs each request to the right staff member.

> 💡 **Analogy**
> 
> A hotel concierge desk has guests ask the concierge instead of wandering every department. The concierge directs each request to the right staff member without the guest needing to know the hotel's internal layout. An API Gateway routes external requests that exact same way.

![A hotel concierge desk where guests ask the concierge instead of wandering every department and the concierge directs each request to the right staff member](../images/spring-boot-microservices-a-to-z-what-is-api-gateway/1788180406209-743314403.png)

---

## 4. Core Concepts

A few core ideas define exactly what an API Gateway is.

### 4.1 A Single Entry Point

A single external entry point hides internal service topology from the outside world.

### 4.2 Routing Rules

Routing rules map incoming paths to internal services.

### 4.3 Cross Cutting Concerns

Cross cutting concerns can live at the gateway layer rather than in every service.

![Core api gateway ideas including a single external entry point hides internal service topology routing rules map incoming paths to internal services and cross cutting concerns can live at the gateway layer](../images/spring-boot-microservices-a-to-z-what-is-api-gateway/1788180406793-260413615.png)

---

## 5. How It Works

Every external request passes through the same match and forward sequence.

1. An external client sends a request to the gateway address
2. The gateway matches the request against its configured routes
3. The matched route forwards the request to the right service
4. The service response flows back through the gateway to the client

![External client sending a request to the gateway address the gateway matching the request against its configured routes the matched route forwarding the request to the right service and the service response flowing back through the gateway to the client](../images/spring-boot-microservices-a-to-z-what-is-api-gateway/1788180407374-707133447.png)

---

## 6. Architecture & Components

An API Gateway sits as a distinct layer between external clients and every internal service.

- A route table mapping incoming paths to internal destinations
- A matching engine evaluating each incoming request against that table
- A forwarding layer proxying the matched request downstream
- Optional filters applying cross cutting concerns along the way

| Exposure Approach | Tradeoff |
|---|---|
| Exposing every internal service directly to external clients | Leaks internal topology and duplicates cross cutting concerns |
| Placing an API Gateway in front instead | Hides internal topology and centralizes those concerns |

---

## 7. Setup & Configuration

Adding the gateway starter is the first step toward standing up an API Gateway with Spring Cloud.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-gateway'
}
```

This exact dependency provides the routing engine that later topics in this module build on.

---

## 8. Basic Implementation

A minimal route definition already demonstrates the gateway acting as a single entry point.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: orders-route uri: http://localhost:8081 predicates: - Path=/orders/**
```

This exact route sends every request under /orders through the gateway to the order service running on port 8081.

---

## 9. Advanced Concepts

Choosing direct service exposure versus a gateway layer dramatically affects how a platform can evolve over time.

### 9.1 Direct Service Exposure

Exposing every internal service directly to external clients leaks internal topology and duplicates cross cutting concerns.

### 9.2 An API Gateway In Front

Placing an API Gateway in front instead hides internal topology and centralizes those concerns.

![Exposing every internal service directly to external clients leaking internal topology and duplicating cross cutting concerns compared to placing an api gateway in front instead hiding internal topology and centralizing those concerns](../images/spring-boot-microservices-a-to-z-what-is-api-gateway/1788180407974-205495448.png)

---

## 10. Practical / Real-World Usage

A mobile app calling one gateway address shows exactly why hiding internal topology matters for client simplicity.

- A mobile app calls one gateway address for every feature
- The gateway routes orders profile and payments to different services
- The app never needs to know how many services exist behind it
- New services can be added or split without any app update

![Mobile app calling one gateway address for every feature with the gateway routing orders profile and payments to different services so the app never needs to know how many services exist behind it](../images/spring-boot-microservices-a-to-z-what-is-api-gateway/1788180408541-63498684.png)

---

## 11. Error Handling & Troubleshooting

Most API Gateway issues trace back to a route that never matches or points at the wrong destination.

| Problem | Likely Cause | Fix |
|---|---|---|
| A request returns not found through the gateway | No configured route matches the incoming path | Review route predicates against the actual request path |
| Requests reach the wrong internal service | A route's destination uri points at the wrong service | Verify each route's destination configuration carefully |
| The gateway itself becomes a bottleneck | Only a single gateway instance was deployed | Run the gateway as a horizontally scaled fleet |
| A cross cutting concern is duplicated across services anyway | That concern was never moved into the gateway | Consolidate cross cutting logic into gateway filters |

> **Note**
> 
> An API Gateway only delivers its benefits when routing and cross cutting concerns move there instead of staying duplicated across every internal service.

---

## 12. Testing Performance & Security

### Testing

Verify each configured route forwards to the correct internal service under realistic paths.

### Performance

The gateway adds one network hop so its own scaling and latency directly affect every request through the platform.

### Security

The gateway becomes the natural place to enforce authentication so internal services can trust requests that reach them.

---

## 13. Best Practices

- Run the gateway as a redundant scaled fleet rather than a single instance
- Keep route definitions organized and reviewed regularly
- Move cross cutting concerns into the gateway rather than duplicating them
- Monitor gateway latency since it sits on every external request
- Never let internal services be reachable directly once a gateway exists

### Key Takeaway

1. An API Gateway is the single external entry point for a microservices platform
2. It hides internal topology and centralizes cross cutting concerns
3. Routing rules are what connect external requests to internal services
4. It becomes the foundation the rest of this module builds features on top of

