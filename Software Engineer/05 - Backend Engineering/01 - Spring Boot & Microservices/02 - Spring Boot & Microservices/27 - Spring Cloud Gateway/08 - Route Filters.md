# Route Filters

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-route-filters

*Route filters focus on logic scoped to one specific route so they only run when that particular route handles a request instead of applying broadly like a global filter.*

![Global filters covered logic that runs on every route while route filters focus on logic scoped to one specific route since they only run when that particular route handles a request](../images/spring-boot-microservices-a-to-z-route-filters/1788180934480-262528467.png)

---

## 1. What is a Route Filter?

A route filter is listed inside that route's own definition.

It runs only for requests that match that specific route.

It can carry route specific arguments like a prefix count.

> 💡 **Definition**
> 
> A route filter is a filter declared inside a specific route's configuration so it only executes for requests that match that particular route rather than applying across the whole gateway.

---

## 2. Why Route Filters Matter

Putting route specific logic into a global filter with conditionals forces every request through unnecessary branching logic.

Keeping that logic as a route filter instead limits it naturally to only the requests that need it.

### What Route Filters Provide

- Logic naturally scoped to only the requests that need it
- No unnecessary branching added to unrelated requests
- Clear ownership since a route filter lives inside its route definition
- Fine grained arguments tailored to that specific route's needs

---

## 3. Analogy: A Room Specific Thermostat

Picture a room specific thermostat instead of one building wide setting where each room is tuned to its own needs independently and changing one room's setting never affects any other room.

> 💡 **Analogy**
> 
> A room specific thermostat instead of one building wide setting lets each room be tuned to its own needs independently. Changing one room's setting never affects any other room in the building. A route filter tunes one route independently that exact same way.

![A room specific thermostat instead of one building wide setting where each room is tuned to its own needs independently and changing one room's setting never affects any other room](../images/spring-boot-microservices-a-to-z-route-filters/1788180935106-58468634.png)

---

## 4. Core Concepts

A few core ideas define exactly how route filters behave.

### 4.1 Declared Inside The Route

A route filter is listed inside that route's own definition.

### 4.2 Scoped Execution

It runs only for requests that match that specific route.

### 4.3 Route Specific Arguments

It can carry route specific arguments like a prefix count.

![Core route filter ideas including a route filter is listed inside that route's own definition it runs only for requests that match that specific route and it can carry route specific arguments like a prefix count](../images/spring-boot-microservices-a-to-z-route-filters/1788180935695-932319479.png)

---

## 5. How It Works

A matched route's own filter list combines with global filters for that single request.

1. A request matches one specific route among many
2. Only that route's own filter list is applied to the request
3. Global filters run alongside those route specific ones
4. The combined result produces the final forwarded request

![Request matching one specific route among many only that route's own filter list being applied to the request global filters running alongside those route specific ones and the combined result producing the final forwarded request](../images/spring-boot-microservices-a-to-z-route-filters/1788180936308-823577070.png)

---

## 6. Architecture & Components

Route filters live directly inside each route's own configuration block.

- A filters list nested inside a single route definition
- Built in filter factories accepting route specific arguments
- Custom filter factories scoped to the routes that reference them
- Combination with global filters at request time without conflict

| Logic Placement | Tradeoff |
|---|---|
| Putting route specific logic into a global filter with conditionals | Forces every request through unnecessary branching logic |
| Keeping that logic as a route filter instead | Limits it naturally to only the requests that need it |

---

## 7. Setup & Configuration

A route filter with an argument is declared directly under that route's filters list.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: reports-route uri: http://reports.internal:9090 predicates: - Path=/api/reports/** filters: - RewritePath=/api/reports/(?<segment>.*), /reports/${segment}
```

This exact filter only affects the reports route and rewrites its path before forwarding.

---

## 8. Basic Implementation

A custom route filter factory can accept configuration unique to the route that uses it.

**java**

```java
@Component
public class AddApiVersionGatewayFilterFactory extends AbstractGatewayFilterFactory<AddApiVersionGatewayFilterFactory.Config> { public static class Config { public String version; } public AddApiVersionGatewayFilterFactory() { super(Config.class); } public GatewayFilter apply(Config config) { return (exchange, chain) -> { exchange.getRequest().mutate().header("X-Api-Version", config.version); return chain.filter(exchange); }; }
}
```

This exact filter factory lets each route pass its own version argument rather than sharing one fixed value globally.

---

## 9. Advanced Concepts

Choosing conditional global logic versus a scoped route filter dramatically affects clarity and performance.

### 9.1 Conditional Global Logic

Putting route specific logic into a global filter with conditionals forces every request through unnecessary branching logic.

### 9.2 A Scoped Route Filter

Keeping that logic as a route filter instead limits it naturally to only the requests that need it.

![Putting route specific logic into a global filter with conditionals forcing every request through unnecessary branching logic compared to keeping that logic as a route filter instead limiting it naturally to only the requests that need it](../images/spring-boot-microservices-a-to-z-route-filters/1788180936908-837609400.png)

---

## 10. Practical / Real-World Usage

A legacy reports route needing a unique rewrite rule shows exactly why route scoped filters keep other routes simple.

- The legacy reports route needs a unique path rewrite rule
- That rewrite filter is attached only to the reports route
- Every other route continues forwarding paths unchanged
- No unrelated route carries logic it never needed

![Legacy reports route needing a unique path rewrite rule with that rewrite filter attached only to the reports route so every other route continues forwarding paths unchanged](../images/spring-boot-microservices-a-to-z-route-filters/1788180937510-443871910.png)

---

## 11. Error Handling & Troubleshooting

Most route filter issues trace back to a filter attached to the wrong route or a misconfigured argument.

| Problem | Likely Cause | Fix |
|---|---|---|
| A filter's effect appears on the wrong route | The filter was copied into a route it does not belong to | Verify the filter list matches only the intended route |
| A route specific rewrite produces an unexpected path | The regex or replacement pattern in the filter is incorrect | Test the rewrite pattern in isolation against sample paths |
| A custom route filter's argument seems ignored | The configuration key does not match the filter factory's expected field | Align yaml configuration keys exactly with the filter's config class |
| Adding a route filter breaks an unrelated route | The filter was mistakenly added at the global level instead | Move the filter back into the specific route's own filter list |

> **Note**
> 
> Route filters only stay clean when logic that is route specific stays scoped to that route rather than leaking into shared global configuration.

---

## 12. Testing Performance & Security

### Testing

Verify a route filter's effect appears only on requests matching its own route and never on others.

### Performance

Scoping filters to specific routes avoids the overhead of running unnecessary logic against unrelated requests.

### Security

Route filters are a good place for security rules that only make sense for one particular sensitive route.

---

## 13. Best Practices

- Keep route specific logic inside that route's own filter list
- Avoid global filters with heavy per route conditional branching
- Give custom filter factories clear well named configuration fields
- Test route filters against both matching and non matching requests
- Document why a route needs a filter that no other route uses

### Key Takeaway

1. Route filters apply only to the single route that declares them
2. They avoid unnecessary branching that a conditional global filter would need
3. They combine with global filters at request time without conflict
4. Together with global filters they give the gateway a full flexible filtering model

