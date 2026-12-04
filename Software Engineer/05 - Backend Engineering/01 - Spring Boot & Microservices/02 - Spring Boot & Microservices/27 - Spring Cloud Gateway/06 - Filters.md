# Filters

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-filters

*Filters cover what happens to the request once it is matched since a filter can modify the request or the response or both as it passes through the gateway.*

![Predicates covered how a request is matched to a route while filters cover what happens to the request once it is matched since a filter can modify the request or the response or both](../images/spring-boot-microservices-a-to-z-filters/1788180771018-180766527.png)

---

## 1. What is a Filter?

A pre filter runs before the request is forwarded to its destination.

A post filter runs after the response comes back from the destination.

Filters chain together in a configured order.

> 💡 **Definition**
> 
> A filter is a piece of gateway logic that runs either before a request is forwarded or after its response returns letting the gateway modify headers paths or bodies along the way.

---

## 2. Why Filters Matter

Duplicating the same filter logic inside every individual route makes updating that logic an error prone multi place change.

Defining a reusable custom filter instead lets every route apply the same logic from one shared definition.

### What Filters Provide

- A place to transform requests and responses without touching services
- Reusable logic shared across many routes from one definition
- Separate hooks for pre processing and post processing concerns
- A natural home for cross cutting behavior like logging and headers

---

## 3. Analogy: A Sorting Facility

Picture a package going through a sorting facility where each station adds a label or checks something before passing it on and the package leaves different from how it arrived.

> 💡 **Analogy**
> 
> A package going through a sorting facility has each station add a label or check something before passing it on. The package leaves different from how it arrived after passing through every station. A filter chain transforms a request that exact same stepwise way.

![A package going through a sorting facility where each station adds a label or checks something before passing it on and the package leaves different from how it arrived](../images/spring-boot-microservices-a-to-z-filters/1788180771625-400767408.png)

---

## 4. Core Concepts

A few core ideas define exactly how filters behave.

### 4.1 Pre Filters

A pre filter runs before the request is forwarded to its destination.

### 4.2 Post Filters

A post filter runs after the response comes back from the destination.

### 4.3 Filter Chaining

Filters chain together in a configured order.

![Core filter ideas including a pre filter runs before the request is forwarded a post filter runs after the response comes back and filters chain together in a configured order](../images/spring-boot-microservices-a-to-z-filters/1788180772225-634376874.png)

---

## 5. How It Works

A matched route runs its filter chain both before and after the actual forwarded call.

1. A route matches an incoming request
2. Its pre filters run in order modifying the outgoing request
3. The modified request is forwarded to the destination
4. Post filters run on the way back modifying the response

![Route matching an incoming request its pre filters running in order modifying the outgoing request the modified request being forwarded to the destination and post filters running on the way back modifying the response](../images/spring-boot-microservices-a-to-z-filters/1788180772826-39594508.png)

---

## 6. Architecture & Components

Spring Cloud Gateway ships many built in filters and supports writing custom ones.

- Built in filters such as AddRequestHeader and StripPrefix
- Custom GatewayFilterFactory implementations for bespoke logic
- Route scoped filters applied only to a specific route
- Global filters applied automatically across every route

| Filter Design | Tradeoff |
|---|---|
| Duplicating the same filter logic inside every individual route | Makes updating that logic an error prone multi place change |
| Defining a reusable custom filter instead | Lets every route apply the same logic from one shared definition |

---

## 7. Setup & Configuration

A built in filter can be attached to a route declaratively without any custom code.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: orders-route uri: lb://order-service predicates: - Path=/orders/** filters: - StripPrefix=1 - AddRequestHeader=X-Gateway-Routed, true
```

This exact route strips the leading path segment and adds a header before forwarding to order-service.

---

## 8. Basic Implementation

A custom filter factory encapsulates reusable logic beyond what built in filters cover.

**java**

```java
@Component
public class RequestIdFilterFactory extends AbstractGatewayFilterFactory<Object> { public RequestIdFilterFactory() { super(Object.class); } public GatewayFilter apply(Object config) { return (exchange, chain) -> { exchange.getRequest().mutate().header("X-Request-Id", java.util.UUID.randomUUID().toString()); return chain.filter(exchange); }; }
}
```

This exact filter factory attaches a unique request id header to every request that passes through a route using it.

---

## 9. Advanced Concepts

Choosing duplicated route level logic versus a reusable filter dramatically affects maintainability.

### 9.1 Duplicated Route Logic

Duplicating the same filter logic inside every individual route makes updating that logic an error prone multi place change.

### 9.2 A Reusable Custom Filter

Defining a reusable custom filter instead lets every route apply the same logic from one shared definition.

![Duplicating the same filter logic inside every individual route making updating that logic an error prone multi place change compared to defining a reusable custom filter instead letting every route apply the same logic from one shared definition](../images/spring-boot-microservices-a-to-z-filters/1788180773424-106863105.png)

---

## 10. Practical / Real-World Usage

A gateway stripping an internal prefix shows exactly how a shared filter simplifies every downstream route.

- A gateway needs to strip an internal prefix from every route
- A StripPrefix filter is attached to each relevant route
- Downstream services receive clean paths without the gateway prefix
- The same filter definition is reused consistently across routes

![Gateway needing to strip an internal prefix from every route with a strip prefix filter attached to each relevant route so downstream services receive clean paths without the gateway prefix](../images/spring-boot-microservices-a-to-z-filters/1788180774026-188700572.png)

---

## 11. Error Handling & Troubleshooting

Most filter issues trace back to ordering problems or a filter applied to the wrong scope.

| Problem | Likely Cause | Fix |
|---|---|---|
| A header added by a filter never reaches the destination | The filter ran after forwarding rather than before | Verify the filter is a pre filter and correctly ordered |
| Path rewriting produces an unexpected downstream path | StripPrefix or rewrite filter counts do not match the route's path depth | Trace the exact path transformation step by step against the filter configuration |
| A custom filter never seems to run | It was registered globally when it should be route scoped or vice versa | Confirm the filter's registration scope matches its intended usage |
| Filters run in an unexpected order | Filter ordering was left implicit rather than explicitly configured | Set explicit order values on filters where sequencing matters |

> **Note**
> 
> Filters only stay maintainable when shared logic lives in one reusable definition rather than being copied across every route that needs it.

---

## 12. Testing Performance & Security

### Testing

Verify each filter's transformation on both the request and response for representative test calls.

### Performance

Filters run on every matching request so expensive filter logic can add measurable latency across the whole platform.

### Security

Filters are the natural place to strip sensitive internal headers before a response reaches an external client.

---

## 13. Best Practices

- Prefer built in filters over custom ones when they cover the need
- Extract shared logic into a reusable custom filter
- Set explicit ordering when filter sequence matters
- Keep filter logic lightweight since it runs on every matching request
- Use post filters to strip sensitive internal details before responses leave the gateway

### Key Takeaway

1. Filters modify requests before forwarding and responses on the way back
2. Pre filters and post filters serve distinct purposes in the pipeline
3. Reusable custom filters avoid duplicating logic across many routes
4. They complete the routes and predicates trio covered earlier in this module

