# Service Boundaries

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-service-boundaries

*Service boundaries are that same idea modular monolith introduced with module boundaries applied across actual services drawn around business capabilities rather than technical layers.*

![Modular monolith introduced module boundaries with service boundaries as that same idea applied across services drawn around business capabilities rather than technical layers](../images/spring-boot-microservices-a-to-z-service-boundaries/1788162334455-6387695.png)

---

## 1. What are Service Boundaries?

A service boundary is drawn around a single cohesive business capability rather than a technical layer.

High cohesion inside a boundary and low coupling across it define a well drawn boundary.

Wrong boundaries cause chatty cross service communication that constantly slows a system down.

> 💡 **Definition**
> 
> A service boundary is drawn around a single cohesive business capability achieving high cohesion inside and low coupling across services rather than following technical layers.

---

## 2. Why Service Boundaries Matter

Poorly drawn boundaries force constant chatty communication between services undermining the independence microservices were supposed to provide.

Well drawn boundaries let each service evolve and deploy independently.

### What Well Drawn Boundaries Provide

- Genuine independence between services
- Reduced cross service coordination overhead
- Clear ownership aligned to a real business capability
- Lower coupling making each service easier to reason about

---

## 3. Analogy: A Property Line

Picture a property line between two neighboring houses where each owner controls decisions within their own line and disputes shrink when the line is clearly marked.

> 💡 **Analogy**
> 
> A property line between two neighboring houses has each owner control decisions within their own line. Disputes shrink when the line is clearly marked rather than left ambiguous. A service boundary separates ownership the exact same clarifying way.

![A property line between two neighboring houses with each owner controlling decisions within their own line and disputes shrinking when the line is clearly marked](../images/spring-boot-microservices-a-to-z-service-boundaries/1788162335165-860777126.png)

---

## 4. Core Concepts

A few core ideas define exactly how a good service boundary is drawn.

### 4.1 Drawn Around A Business Capability

A boundary is drawn around a single cohesive business capability rather than an arbitrary technical split.

### 4.2 High Cohesion Low Coupling

High cohesion inside a boundary paired with low coupling across it defines a good boundary.

### 4.3 Wrong Boundaries Cause Chattiness

Wrong boundaries cause chatty cross service communication that undermines independence.

![Core service boundary ideas including drawn around a single cohesive business capability high cohesion inside low coupling across the boundary and wrong boundaries cause chatty cross service communication](../images/spring-boot-microservices-a-to-z-service-boundaries/1788162335919-172261947.png)

---

## 5. How It Works

A team identifies distinct business capabilities before drawing any actual boundary.

1. A team identifies distinct business capabilities in a domain
2. Each capability is checked for cohesion and independence
3. A clean boundary is drawn around each capability
4. Services communicate only through explicit contracts across it

![Team identifying distinct business capabilities in a domain with each capability checked for cohesion and independence a clean boundary drawn around each capability and services communicating only through explicit contracts across it](../images/spring-boot-microservices-a-to-z-service-boundaries/1788162336602-685859248.png)

---

## 6. Architecture & Components

Service boundaries rely on domain analysis rather than any purely technical decomposition.

- Business capability as the unit boundaries are drawn around
- Cohesion as the internal consistency within a boundary
- Coupling as the dependency strength across a boundary
- Explicit contracts as the only allowed cross boundary communication path

| Boundary Style | Tradeoff |
|---|---|
| Technical layer boundaries split by frontend backend and data | Every feature still requires changes across all layers |
| Business capability boundaries instead | Each service owns its full vertical slice end to end |

---

## 7. Setup & Configuration

A service's boundary is expressed structurally through its own independent codebase and API.

**yaml**

```yaml
spring: application: name: order-service
server: port: 8081
```

This exact configuration identifies order-service as its own bounded unit scoped entirely to order related capability.

---

## 8. Basic Implementation

A service's API surface should stay narrow and cohesive reflecting its actual capability.

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController { @PostMapping public ResponseEntity<OrderResponse> createOrder(@RequestBody CreateOrderRequest request) { return ResponseEntity.ok(orderService.createOrder(request)); }
}
```

This exact controller exposes only order related operations staying tightly scoped to its own boundary.

---

## 9. Advanced Concepts

Choosing technical layer boundaries versus business capability boundaries dramatically changes how independently a system can evolve.

### 9.1 Technical Layer Boundaries

Technical layer boundaries split by frontend backend and data mean every feature still requires changes across all layers.

### 9.2 Business Capability Boundaries

Business capability boundaries instead give each service ownership of its full vertical slice end to end.

![Technical layer boundaries split by frontend backend and data meaning every feature still requires changes across all layers compared to business capability boundaries instead giving each service ownership of its full vertical slice end to end](../images/spring-boot-microservices-a-to-z-service-boundaries/1788162337183-520224574.png)

---

## 10. Practical / Real-World Usage

The order platform drawing boundaries around capabilities shows exactly why this approach reduces friction.

- The order platform draws boundaries around capabilities
- Ordering inventory and payment each own their full slice
- Cross service changes become rare rather than constant
- Each team can move quickly within its own boundary

![Order platform drawing boundaries around capabilities with ordering inventory and payment each owning their full slice so cross service changes become rare rather than constant](../images/spring-boot-microservices-a-to-z-service-boundaries/1788162337764-180960300.png)

---

## 11. Error Handling & Troubleshooting

Most service boundary related issues trace back to boundaries drawn along the wrong lines.

| Problem | Likely Cause | Fix |
|---|---|---|
| Two services constantly call each other back and forth | A boundary split a single cohesive capability in half | Reevaluate whether these should be one service |
| A single feature requires touching many services at once | Boundaries were drawn along technical layers rather than capabilities | Redraw boundaries around vertical business capabilities instead |
| Ownership of a capability is unclear across teams | No team was assigned clear ownership of that boundary | Assign explicit ownership aligned to each service boundary |
| Excessive network chatter degrades performance | Boundaries are too fine grained for the actual coupling involved | Consolidate overly fine grained boundaries where genuine independence is not needed |

> **Note**
> 
> A service boundary drawn along the wrong lines can undermine most of the independence benefit microservices are meant to deliver.

---

## 12. Testing Performance & Security

### Testing

Verify a candidate boundary minimizes cross service calls needed to fulfill a typical request.

### Performance

Chatty communication across a poorly drawn boundary can dominate a request's total latency.

### Security

Clear boundaries make it easier to reason about exactly where sensitive data crosses a network boundary.

---

## 13. Best Practices

- Draw boundaries around genuine business capabilities rather than technical layers
- Aim for high cohesion inside and low coupling across every boundary
- Watch for chatty cross service communication as a sign of misdrawn boundaries
- Assign clear ownership aligned to each boundary
- Reevaluate boundaries as a domain's understanding deepens over time

### Key Takeaway

1. Service boundaries should be drawn around business capabilities not technical layers
2. Good boundaries achieve high cohesion inside and low coupling across
3. Wrong boundaries cause excessive chatty cross service communication
4. Getting boundaries right is essential to realizing microservices's benefits

