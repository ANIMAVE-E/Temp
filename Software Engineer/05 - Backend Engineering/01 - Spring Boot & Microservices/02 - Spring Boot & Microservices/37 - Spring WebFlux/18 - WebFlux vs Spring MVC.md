# WebFlux vs Spring MVC

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-webflux-vs-spring-mvc

*Spring MVC and Spring WebFlux are two distinct web stacks trading a simple blocking model against a more complex non blocking one.*

![An incoming request choosing between Spring MVC's thread per request model and WebFlux's event loop model producing a simple blocking model or a high concurrency non blocking model](../images/spring-boot-microservices-a-to-z-webflux-vs-spring-mvc/1788503760444-999107645.png)

---

## 1. What is the Difference Between WebFlux and Spring MVC?

Spring MVC uses a traditional thread per request model running on a servlet container such as Tomcat.

Spring WebFlux uses a non blocking event loop model built on Reactor and running on Netty by default.

Both share Spring's core annotations and programming style but differ fundamentally in how they execute requests underneath.

> 💡 **Definition**
> 
> Spring MVC is Spring's traditional blocking web framework where each request is handled by a dedicated thread for its full duration. Spring WebFlux is Spring's reactive non blocking web framework where a small pool of event loop threads handle many concurrent requests by never waiting idle on IO. They are separate stacks rather than one being an upgrade of the other.

---

## 2. Why the Difference Matters

Choosing the wrong stack for a given workload either adds unnecessary complexity or leaves real performance on the table.

Understanding the tradeoffs clearly prevents a team from adopting WebFlux where it adds no benefit or sticking with Spring MVC where it becomes a genuine bottleneck.

### What Understanding The Difference Enables

- Choosing the stack that matches a service's real concurrency profile
- Avoiding unnecessary reactive complexity for simple low traffic services
- Recognizing when a blocking thread per request model has become a genuine bottleneck
- Making an informed decision instead of following a trend without real justification

---

## 3. Analogy: Sit Down Service Versus A Buffet

Sit down table service dedicates one waiter per table. A self serve buffet lets a few staff serve many guests at once.

> 💡 **Analogy**
> 
> A fine dining restaurant assigns a dedicated waiter to each table for a personal attentive experience. A buffet instead lets a handful of staff keep many guests fed simultaneously without one to one attention. Spring MVC works like the sit down restaurant with one thread per request. WebFlux works like the buffet with a small crew serving far more guests concurrently.

![Sit down table service dedicating one waiter per table compared against a self serve buffet where few staff serve many guests at once](../images/spring-boot-microservices-a-to-z-webflux-vs-spring-mvc/1788503761525-477470188.png)

---

## 4. Core Concepts

The two stacks differ across several practical axes beyond just threading.

### 4.1 Threading And Learning Curve

Spring MVC's blocking model is simpler to reason about and debug while WebFlux demands understanding reactive operators and asynchronous execution.

### 4.2 Ecosystem Maturity

Spring MVC benefits from decades of mature blocking libraries while the reactive ecosystem though solid is comparatively younger with fewer libraries offering native reactive support.

![A comparison across threading model learning curve and library ecosystem maturity all depending on real concurrency needs to decide a clear winner](../images/spring-boot-microservices-a-to-z-webflux-vs-spring-mvc/1788503762258-658358357.png)

---

## 5. How It Works

The same logical endpoint behaves very differently underneath depending on which stack implements it.

1. The same get order endpoint is implemented once in Spring MVC and once in WebFlux
2. The Spring MVC version returns an OrderResponse directly blocking its thread until the repository call finishes
3. The WebFlux version returns a Mono freeing its thread immediately
4. Both eventually send the same response though the underlying resource usage differs significantly

![The same get order endpoint implemented in Spring MVC blocking until the repository call finishes and in WebFlux freeing the thread immediately both eventually sending a response](../images/spring-boot-microservices-a-to-z-webflux-vs-spring-mvc/1788503762928-901067400.png)

---

## 6. Architecture & Components

Each stack brings its own default server and its own data access story.

- Spring MVC running by default on Tomcat with JDBC based data access
- Spring WebFlux running by default on Netty with R2DBC based data access
- Distinct client libraries with RestTemplate for MVC and WebClient for WebFlux
- Distinct security models with SecurityFilterChain for MVC and SecurityWebFilterChain for WebFlux

| Aspect | Spring MVC | Spring WebFlux |
|---|---|---|
| Default server | Tomcat | Netty |
| Data access | JDBC | R2DBC |
| HTTP client | RestTemplate | WebClient |

---

## 7. Setup & Configuration

Choosing a stack is as simple as picking the corresponding starter dependency.

**xml**

```xml
<!-- Spring MVC -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>

<!-- Spring WebFlux -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

Including both together defaults Spring Boot to the servlet based Spring MVC stack so a project should only ever include one.

---

## 8. Basic Implementation

The same endpoint looks nearly identical between the two stacks aside from its return type.

**java**

```java
// Spring MVC
@GetMapping("/orders/{id}")
public OrderResponse getOrder(@PathVariable Long id) {
    return orderRepository.findById(id)
        .map(order -> new OrderResponse(order.getId(), order.getStatus()))
        .orElseThrow(() -> new OrderNotFoundException(id));
}
```

**java**

```java
// Spring WebFlux
@GetMapping("/orders/{id}")
public Mono<OrderResponse> getOrder(@PathVariable Long id) {
    return orderRepository.findById(id)
        .map(order -> new OrderResponse(order.getId(), order.getStatus()))
        .switchIfEmpty(Mono.error(new OrderNotFoundException(id)));
}
```

---

## 9. Advanced Concepts

The decision between the two stacks ultimately comes down to a service's actual concurrency and IO profile.

### 9.1 When WebFlux Wins

High concurrency services with significant time spent waiting on downstream IO see the clearest benefit from WebFlux's thread efficiency.

### 9.2 When Spring MVC Wins

Simple low traffic CRUD services or teams without reactive experience often ship faster and debug more easily on Spring MVC.

![A team deciding between stacks choosing WebFlux for high concurrency with slow IO and choosing Spring MVC for a simple low traffic CRUD service](../images/spring-boot-microservices-a-to-z-webflux-vs-spring-mvc/1788503763623-943853944.png)

---

## 10. Practical / Real-World Usage

A real time notification platform shows a team choosing WebFlux deliberately based on its connection profile.

- The platform maintains thousands of simultaneously open connections
- The team chooses WebFlux specifically for this reason
- A small thread footprint is sustained regardless of connection count
- The resulting infrastructure stays cost efficient at scale

![A real time notification platform with thousands of open connections choosing WebFlux to sustain a small thread footprint and stay cost efficient at scale](../images/spring-boot-microservices-a-to-z-webflux-vs-spring-mvc/1788503764297-816593501.png)

---

## 11. Error Handling & Troubleshooting

Most problems in this area come from picking a stack for the wrong reason or mixing the two together.

| Problem | Likely Cause | Fix |
|---|---|---|
| WebFlux adopted but throughput never improves | The team adopted WebFlux without the workload being IO bound at high concurrency | Reassess whether the workload profile truly benefits from a reactive stack |
| Confusing errors after adding both web starters | Both spring-boot-starter-web and spring-boot-starter-webflux are present together | Keep only the starter matching the intended stack |
| Team velocity slows significantly after switching to WebFlux | Insufficient reactive programming experience on the team | Invest in training or stick with Spring MVC until the team is ready |
| A blocking call silently degrades a WebFlux service | Legacy blocking code was carried over without adaptation | Audit and replace every blocking call in the reactive path |

> **Note**
> 
> Neither stack is universally better. The right choice depends entirely on a service's real concurrency needs and the team's comfort with reactive programming.

---

## 12. Testing Performance & Security

### Testing

MockMvc tests Spring MVC controllers while WebTestClient tests WebFlux controllers each matching its respective stack's execution model.

### Performance

Load test both stacks under the actual production traffic profile rather than assuming WebFlux is automatically faster in every scenario.

### Security

Spring Security supports both stacks fully but their configuration styles differ and must not be mixed within one application.

---

## 13. Best Practices

- Choose WebFlux for truly high concurrency IO bound workloads
- Choose Spring MVC for simple services or teams without reactive experience
- Never include both web starters in the same application
- Load test under realistic traffic before committing to either stack
- Invest in reactive training before adopting WebFlux at scale

### Key Takeaway

1. Spring MVC and WebFlux are distinct stacks not one being a strict upgrade of the other
2. Spring MVC uses a simpler thread per request blocking model on Tomcat
3. WebFlux uses a non blocking event loop model on Netty for higher concurrency
4. The right choice depends on real concurrency needs and team reactive experience not trend

