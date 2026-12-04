# What are Microservices

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-what-are-microservices

*Microservices split an application into many small services where each service owns one narrow business capability rather than everything living inside one large application.*

![Twenty two modules so far built within one application with microservices splitting that application into many small services where each service owns one narrow business capability](../images/spring-boot-microservices-a-to-z-what-are-microservices/1788161869996-698181979.png)

---

## 1. What are Microservices?

Microservices are an architectural style where an application is composed of many small independently deployable services.

Each service is independently deployable on its own release cycle.

Services communicate over a network rather than through in process method calls.

> 💡 **Definition**
> 
> Microservices are an architectural style composing an application from many small independently deployable services each owning a narrow business capability and communicating over a network.

---

## 2. Why Microservices Matter

As an application grows a single deployable unit becomes harder to scale change and reason about safely.

Microservices let different teams own and evolve their own service independently at their own pace.

### What Microservices Provide

- Independent deployability per service
- Independent scalability matching each service's actual load
- Clear ownership boundaries for individual teams
- The ability to use different technology choices per service where needed

---

## 3. Analogy: A Restaurant With Separate Stations

Picture a restaurant with separate specialist stations where the grill station only grills and the salad station only assembles salads and each station can be staffed or upgraded independently.

> 💡 **Analogy**
> 
> A restaurant with separate specialist stations has the grill station only grill and the salad station only assemble salads. Each station can be staffed or upgraded independently based on demand. Microservices organize application capabilities the exact same specialized way.

![A restaurant with separate specialist stations with grill station only grilling salad station only assembling salads and each station able to be staffed or upgraded independently](../images/spring-boot-microservices-a-to-z-what-are-microservices/1788161870620-774333042.png)

---

## 4. Core Concepts

A few core ideas define exactly what makes a service a genuine microservice.

### 4.1 Independently Deployable

Each service is independently deployable on its own without requiring a coordinated release with other services.

### 4.2 Network Communication

Services communicate over a network rather than through in process method calls within a single application.

### 4.3 Owns Its Own Data

Each service typically owns its own data store rather than sharing a database with other services.

![Core microservices ideas including each service is independently deployable on its own services communicate over a network rather than in process and each service typically owns its own data store](../images/spring-boot-microservices-a-to-z-what-are-microservices/1788161871304-308353213.png)

---

## 5. How It Works

A large business domain is broken down into narrow independent capabilities each becoming its own service.

1. A large business domain is identified
2. The domain is split into narrow independent capabilities
3. Each capability becomes its own deployable service
4. Services collaborate over the network to fulfill requests

![A large business domain identified with domain split into narrow independent capabilities each capability becoming its own deployable service and services collaborating over the network to fulfill requests](../images/spring-boot-microservices-a-to-z-what-are-microservices/1788161871955-855654756.png)

---

## 6. Architecture & Components

A microservices architecture introduces new concerns beyond what a single application ever needed.

- Individual services as the deployable unit themselves
- A network as the communication medium between services
- Independent data stores per service
- Service boundaries as the design decision separating capabilities

| Architecture Choice | Tradeoff |
|---|---|
| One application deployed as a single unit | Simpler operations but harder to scale parts independently |
| Many services deployed independently instead | Flexible scaling but far more operational complexity |

---

## 7. Setup & Configuration

A minimal microservice starts as its own independent Spring Boot application with its own build.

**yaml**

```yaml
spring: application: name: order-service
server: port: 8081
```

This exact configuration identifies this specific service as order-service running independently on its own port.

---

## 8. Basic Implementation

A service exposes its own narrow API scoped entirely to its own capability.

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController { @PostMapping public ResponseEntity<OrderResponse> createOrder(@RequestBody CreateOrderRequest request) { return ResponseEntity.ok(orderService.createOrder(request)); }
}
```

This exact controller exposes only order related operations scoped to this one service's narrow responsibility.

---

## 9. Advanced Concepts

Choosing a single application versus many independent services depends on how much operational complexity a team can handle.

### 9.1 Single Application

One application deployed as a single unit is simpler operations but harder to scale parts independently.

### 9.2 Many Independent Services

Many services deployed independently instead give flexible scaling but far more operational complexity.

![One application deployed as a single unit being simpler operations but harder to scale parts independently compared to many services deployed independently instead giving flexible scaling but far more operational complexity](../images/spring-boot-microservices-a-to-z-what-are-microservices/1788161872590-264080386.png)

---

## 10. Practical / Real-World Usage

The order platform splitting into focused services shows exactly how this architectural style plays out in practice.

- The order platform splits into focused services
- Order service inventory service and payment service each separate
- Teams ship and scale their own service independently
- A change to one service no longer requires redeploying the others

![Order platform splitting into focused services with order service inventory service and payment service each separate so teams ship and scale their own service independently](../images/spring-boot-microservices-a-to-z-what-are-microservices/1788161873681-643879799.png)

---

## 11. Error Handling & Troubleshooting

Most microservices adoption issues trace back to splitting too early or too finely without genuine justification.

| Problem | Likely Cause | Fix |
|---|---|---|
| Services constantly need coordinated deployments | Boundaries drawn incorrectly leaving tight coupling between services | Reevaluate service boundaries around actual business capabilities |
| Operational overhead exceeds any real benefit gained | Too many overly small services adopted prematurely | Consolidate overly fine grained services where genuine independence is not needed |
| Data inconsistencies appear across services | Shared database access instead of proper service ownership | Enforce a strict database per service boundary |
| Debugging a request across services is difficult | No distributed tracing or correlation id strategy in place | Adopt correlation ids and distributed tracing tooling |

> **Note**
> 
> Microservices are not automatically better than a single application they trade simplicity for independent scalability and ownership.

---

## 12. Testing Performance & Security

### Testing

Verify each service's narrow API behaves correctly in isolation and also when collaborating with other services.

### Performance

Network calls between services introduce latency that in process calls within a single application never had.

### Security

Each service boundary introduces a new network surface requiring its own access controls.

---

## 13. Best Practices

- Draw service boundaries around genuine business capabilities
- Avoid splitting services prematurely before real independence needs emerge
- Enforce a strict database per service boundary
- Invest in distributed tracing and observability from the start
- Accept the operational complexity tradeoff deliberately rather than by accident

### Key Takeaway

1. Microservices compose an application from many small independently deployable services
2. Each service owns a narrow business capability and typically its own data
3. Services communicate over a network rather than in process
4. This tradeoff gives independent scalability and ownership at the cost of operational complexity

