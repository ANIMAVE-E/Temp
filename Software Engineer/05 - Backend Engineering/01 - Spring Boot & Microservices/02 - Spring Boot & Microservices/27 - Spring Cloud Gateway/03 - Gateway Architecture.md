# Gateway Architecture

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-gateway-architecture

*Gateway architecture examines the internal pieces that make an API Gateway work since routes predicates and filters form a three part pipeline every request flows through.*

![Why api gateway covered the concrete benefits it delivers while gateway architecture examines the internal pieces that make it work since routes predicates and filters form a three part pipeline](../images/spring-boot-microservices-a-to-z-gateway-architecture/1788180552583-734105527.png)

---

## 1. What is Gateway Architecture?

A route defines a destination for matching requests.

A predicate decides whether a request matches that route.

A filter modifies the request or response along the way.

> 💡 **Definition**
> 
> Gateway architecture is the internal structure of routes predicates and filters that Spring Cloud Gateway composes together to match forward and transform every incoming request.

---

## 2. Why Gateway Architecture Matters

Building routing logic as one monolithic block of code becomes hard to read and hard to reuse across routes.

Composing routes from predicates and filters instead keeps each piece small reusable and independently testable.

### What This Architecture Provides

- Small composable pieces instead of one large routing block
- Reuse of the same predicate and filter types across many routes
- Independent testability for each piece of the pipeline
- A clear mental model for how a request flows through the gateway

---

## 3. Analogy: An Airport Security Checkpoint

Picture an airport security checkpoint pipeline where travelers pass through id check scanning and boarding in order and each stage decides whether and how the traveler continues.

> 💡 **Analogy**
> 
> An airport security checkpoint pipeline has travelers pass through id check scanning and boarding in order. Each stage decides whether and how the traveler continues rather than one giant undivided process. Gateway architecture routes a request through predicates and filters that exact same staged way.

![An airport security checkpoint pipeline where travelers pass through id check scanning and boarding in order and each stage decides whether and how the traveler continues](../images/spring-boot-microservices-a-to-z-gateway-architecture/1788180553207-917639213.png)

---

## 4. Core Concepts

A few core ideas define exactly how gateway architecture is structured.

### 4.1 Routes

A route defines a destination for matching requests.

### 4.2 Predicates

A predicate decides whether a request matches that route.

### 4.3 Filters

A filter modifies the request or response along the way.

![Core gateway architecture ideas including a route defines a destination for matching requests a predicate decides whether a request matches that route and a filter modifies the request or response along the way](../images/spring-boot-microservices-a-to-z-gateway-architecture/1788180553814-28727452.png)

---

## 5. How It Works

Every request follows the same matching and filtering sequence through the gateway.

1. A request arrives at the gateway's handler mapping
2. Every route is checked until one predicate matches
3. That route's filter chain runs before and after forwarding
4. The request reaches the destination and the response returns

![Request arriving at the gateway's handler mapping every route being checked until one predicate matches that route's filter chain running before and after forwarding and the request reaching the destination and the response returning](../images/spring-boot-microservices-a-to-z-gateway-architecture/1788180554410-577318489.png)

---

## 6. Architecture & Components

Spring Cloud Gateway is built from a small number of composable building blocks.

- A route table holding every configured route definition
- Predicate factories such as Path and Header matching
- Filter factories that transform requests and responses
- A handler mapping tying incoming requests to the right route

| Design Approach | Tradeoff |
|---|---|
| Building routing logic as one monolithic block of code | Becomes hard to read and hard to reuse across routes |
| Composing routes from predicates and filters instead | Keeps each piece small reusable and independently testable |

---

## 7. Setup & Configuration

A route combining a predicate and a filter shows the three architectural pieces working together.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: orders-route uri: lb://order-service predicates: - Path=/orders/** filters: - StripPrefix=1
```

This exact route matches requests under /orders and strips the prefix before forwarding to order-service.

---

## 8. Basic Implementation

The same routing structure can also be expressed programmatically for more dynamic scenarios.

**java**

```java
@Bean
public RouteLocator routes(RouteLocatorBuilder builder) { return builder.routes().route("orders", r -> r.path("/orders/**").filters(f -> f.stripPrefix(1)).uri("lb://order-service")).build();
}
```

This exact bean defines the identical route using the programmatic RouteLocatorBuilder api instead of yaml.

---

## 9. Advanced Concepts

Choosing monolithic routing logic versus composable pieces dramatically affects long term maintainability.

### 9.1 Monolithic Routing Logic

Building routing logic as one monolithic block of code becomes hard to read and hard to reuse across routes.

### 9.2 Composable Predicates And Filters

Composing routes from predicates and filters instead keeps each piece small reusable and independently testable.

![Building routing logic as one monolithic block of code becoming hard to read and hard to reuse across routes compared to composing routes from predicates and filters instead keeping each piece small reusable and independently testable](../images/spring-boot-microservices-a-to-z-gateway-architecture/1788180555024-494091501.png)

---

## 10. Practical / Real-World Usage

A platform defining twenty different routes shows exactly how reusable building blocks scale.

- A platform defines twenty different routes for its services
- Each route reuses the same small set of predicate and filter types
- New routes are added by composing existing building blocks
- No route requires writing brand new low level routing code

![Platform defining twenty different routes for its services with each route reusing the same small set of predicate and filter types so new routes are added by composing existing building blocks](../images/spring-boot-microservices-a-to-z-gateway-architecture/1788180555610-860373163.png)

---

## 11. Error Handling & Troubleshooting

Most gateway architecture issues trace back to predicate ordering or a misconfigured filter chain.

| Problem | Likely Cause | Fix |
|---|---|---|
| A request matches the wrong route | Two routes have overlapping predicates in the wrong order | Reorder routes so more specific predicates are checked first |
| A filter never seems to apply | The filter was attached to a route the request never matches | Verify the request matches the route holding that filter |
| Path rewriting produces an unexpected downstream path | Prefix stripping or rewrite filters are misconfigured | Trace the exact path transformation through each filter step by step |
| Adding a new route breaks an existing one | Route definitions were not composed cleanly from shared pieces | Refactor overlapping routes to share predicate and filter definitions |

> **Note**
> 
> Gateway architecture only stays maintainable when routes are composed from small reusable predicates and filters rather than accumulating as ad hoc special cases.

---

## 12. Testing Performance & Security

### Testing

Verify each route's predicate matches exactly the requests it should and no others.

### Performance

Predicate evaluation runs on every request so keeping the route table well organized avoids unnecessary matching overhead.

### Security

Filters are the natural place to enforce security checks before a request ever reaches an internal service.

---

## 13. Best Practices

- Order routes from most specific to least specific predicates
- Reuse common filters across routes rather than duplicating logic
- Keep route definitions organized as the platform grows
- Test predicate matching explicitly for overlapping route cases
- Document the purpose of each custom filter clearly

### Key Takeaway

1. Gateway architecture is built from routes predicates and filters
2. Predicates decide whether a route matches and filters transform the request
3. Composable pieces keep routing logic maintainable as a platform grows
4. This structure is what every later topic in this module builds on directly

