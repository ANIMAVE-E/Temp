# Spring Cloud Gateway

*Spring Boot & Microservices › Spring Cloud Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-25-spring-cloud-fundamentals/spring-boot-microservices-a-to-z-spring-cloud-gateway

*Spring Cloud Gateway is the actual subproject implementing that role beyond what Spring Cloud Architecture named as the gateway as entry point built on Reactor Netty for fully non blocking request handling.*

![Spring cloud architecture named the gateway as entry point with spring cloud gateway as the actual subproject implementing that role built on reactor netty for fully non blocking request handling](../images/spring-boot-microservices-a-to-z-spring-cloud-gateway/1788172718377-230777551.png)

---

## 1. What is Spring Cloud Gateway?

Routes match incoming requests to a predicate then forward them.

Filters modify a request or response as it passes through.

Cross cutting concerns like auth and rate limiting live in one layer.

> 💡 **Definition**
> 
> Spring Cloud Gateway is a non blocking API gateway subproject where routes match incoming requests by predicate and filters modify them as they pass through.

---

## 2. Why Spring Cloud Gateway Matters

Duplicating authentication and rate limiting logic inside every service is repetitive and error prone.

Centralizing those concerns in the gateway applies the same policy consistently before any service is ever reached.

### What Spring Cloud Gateway Provides

- A single entry point for all external traffic
- Declarative routing based on predicates
- Composable filters for cross cutting concerns
- Fully non blocking request handling built on Reactor Netty

---

## 3. Analogy: A Front Desk Checking Every Visitor

Picture a front desk that checks every visitor before any meeting begins where the desk routes each visitor to their correct department automatically and no visitor ever wanders the building looking for the right room.

> 💡 **Analogy**
> 
> A front desk that checks every visitor before any meeting begins routes each visitor to their correct department automatically. No visitor ever wanders the building looking for the right room on their own. Spring Cloud Gateway routes requests that exact same directed way.

![A front desk that checks every visitor before any meeting begins with the desk routing each visitor to their correct department automatically and no visitor ever wandering the building looking for the right room](../images/spring-boot-microservices-a-to-z-spring-cloud-gateway/1788172718953-877305132.png)

---

## 4. Core Concepts

A few core ideas define exactly how Spring Cloud Gateway behaves.

### 4.1 Routes And Predicates

Routes match incoming requests to a predicate then forward them.

### 4.2 Filters

Filters modify a request or response as it passes through.

### 4.3 Centralized Cross Cutting Concerns

Cross cutting concerns like auth and rate limiting live in one layer.

![Core spring cloud gateway ideas including routes match incoming requests to a predicate then forward them filters modify a request or response as it passes through and cross cutting concerns like auth and rate limiting live in one layer](../images/spring-boot-microservices-a-to-z-spring-cloud-gateway/1788172719520-450998743.png)

---

## 5. How It Works

A matching route's filters run in order before the request is finally forwarded.

1. An external request arrives at the gateway first
2. The gateway matches it against each route's predicate
3. Filters attached to the matching route run in order
4. The request is forwarded to the resolved target service instance

![External request arriving at the gateway first with the gateway matching it against each routes predicate filters attached to the matching route running in order and the request forwarded to the resolved target service instance](../images/spring-boot-microservices-a-to-z-spring-cloud-gateway/1788172720101-88254991.png)

---

## 6. Architecture & Components

Spring Cloud Gateway composes routes predicates and filters into a declarative routing configuration.

- Route as the fundamental building block
- Predicate as the matching condition per route
- Filter as the request or response transformation logic
- Discovery driven locator as an alternative to explicit route declarations

| Cross Cutting Approach | Tradeoff |
|---|---|
| Duplicating auth and rate limiting logic inside every service | Repetitive and easy for one service to drift out of sync |
| Centralizing those concerns in the gateway instead | Applies the same policy consistently before any service is reached |

---

## 7. Setup & Configuration

A route is declared with a predicate and a target URI.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: order-service-route uri: lb://order-service predicates: - Path=/orders/**
```

This exact route forwards any request under /orders to order-service resolved through load balancing.

---

## 8. Basic Implementation

A filter can be attached to a route to strip a path prefix before forwarding.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: order-service-route uri: lb://order-service predicates: - Path=/api/orders/** filters: - StripPrefix=1
```

This exact route strips the /api prefix before forwarding the request onward to order-service.

---

## 9. Advanced Concepts

Choosing to duplicate cross cutting logic versus centralizing it in the gateway dramatically affects consistency.

### 9.1 Duplicating Logic

Duplicating auth and rate limiting logic inside every service is repetitive and easy for one service to drift out of sync.

### 9.2 Centralizing In The Gateway

Centralizing those concerns in the gateway instead applies the same policy consistently before any service is reached.

![Duplicating auth and rate limiting logic inside every service being repetitive and easy for one service to drift out of sync compared to centralizing those concerns in the gateway instead applying the same policy consistently before any service is reached](../images/spring-boot-microservices-a-to-z-spring-cloud-gateway/1788172720684-153916986.png)

---

## 10. Practical / Real-World Usage

The order platform routing /orders to order service and /inventory to inventory service through one gateway shows exactly how consolidated entry simplifies a system.

- The order platform routes /orders to order service
- And /inventory to inventory service through one gateway
- External clients never know how many services exist behind it
- Adding a new service means adding a new route without touching existing clients

![Order platform routing slash orders to order service and slash inventory to inventory service through one gateway so external clients never know how many services exist behind it](../images/spring-boot-microservices-a-to-z-spring-cloud-gateway/1788172721250-976523373.png)

---

## 11. Error Handling & Troubleshooting

Most Spring Cloud Gateway related issues trace back to a misconfigured predicate or missing filter.

| Problem | Likely Cause | Fix |
|---|---|---|
| A request never reaches its intended service | No route predicate matched the incoming path | Verify the route's predicate matches the actual request path |
| A path prefix leaks through to the target service | No StripPrefix filter was applied on the route | Add a StripPrefix filter where the target service does not expect the prefix |
| Authentication is bypassed for some routes | A shared authentication filter was not applied consistently across every route | Apply a global filter enforcing authentication on every route |
| Load balanced routing fails to resolve an instance | The lb:// URI scheme was used without proper discovery integration | Verify discovery client configuration supports the lb:// scheme |

> **Note**
> 
> Every cross cutting concern centralized in the gateway must be applied consistently across every route or it offers no real protection.

---

## 12. Testing Performance & Security

### Testing

Verify each route correctly forwards matching requests while rejecting non matching ones.

### Performance

Spring Cloud Gateway's non blocking foundation lets it handle very high concurrent traffic efficiently.

### Security

The gateway is the natural place to centralize authentication rate limiting and request validation.

---

## 13. Best Practices

- Centralize authentication and rate limiting in the gateway rather than duplicating per service
- Use discovery driven routing for automatic adaptation as services scale
- Keep route predicates and filters well documented for the team
- Apply global filters for concerns needing consistency across every route
- Monitor gateway latency since it sits on every external request's path

### Key Takeaway

1. Spring Cloud Gateway implements the entry point role from Spring Cloud Architecture
2. Routes match requests by predicate while filters transform them
3. Centralizing cross cutting concerns in the gateway keeps policy consistent
4. It is built on Reactor Netty for fully non blocking request handling

