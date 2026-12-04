# Monolith

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-monolith

*A monolith is the opposite single deployable style from the many small services what are microservices introduced with every module already built in this course living inside one monolith.*

![What are microservices introduced many small services with monolith as the opposite single deployable style since every module already built in this course lives inside one monolith](../images/spring-boot-microservices-a-to-z-monolith/1788162013345-154404367.png)

---

## 1. What is a Monolith?

A monolith is a single codebase built into a single deployable artifact running as one process.

Internal communication happens through in process method calls rather than network calls.

It usually shares one database across every internal module.

> 💡 **Definition**
> 
> A monolith is an application built and deployed as a single artifact running as one process where internal modules communicate through in process method calls and typically share one database.

---

## 2. Why Understanding The Monolith Matters

Every topic so far in this entire course was built inside a monolith making it the actual baseline every comparison in this module measures against.

Understanding its genuine strengths clarifies exactly when splitting into microservices is worth the added complexity.

### What A Monolith Provides

- A single codebase that is simple to build test and run
- Fast in process method calls with no network overhead
- Simpler transactional consistency through one shared database
- Lower operational complexity for small teams

---

## 3. Analogy: A One Stop Department Store

Picture a one stop department store under one roof where every department shares the same building and staff already and one renovation affects the whole store at once.

> 💡 **Analogy**
> 
> A one stop department store under one roof has every department share the same building and staff already. One renovation affects the whole store at once since everything sits under that single roof. A monolith organizes application code the exact same unified way.

![A one stop department store under one roof with every department sharing the same building and staff already and one renovation affecting the whole store at once](../images/spring-boot-microservices-a-to-z-monolith/1788162014002-712755235.png)

---

## 4. Core Concepts

A few core ideas define exactly what makes an application a monolith.

### 4.1 Single Codebase And Artifact

A single codebase and single deployable artifact define the fundamental unit of a monolith.

### 4.2 In Process Method Calls

In process method calls replace network calls entirely for internal module communication.

### 4.3 Usually One Shared Database

A monolith usually shares one database across every internal module.

![Core monolith ideas including single codebase and single deployable artifact in process method calls instead of network calls and usually one shared database across every module](../images/spring-boot-microservices-a-to-z-monolith/1788162014584-627683663.png)

---

## 5. How It Works

Every feature lives together inside one shared codebase from the very first line of code.

1. Every feature lives inside one shared codebase
2. The application is built into one single deployable artifact
3. That artifact is deployed as one running process
4. Every module inside it shares the exact same runtime

![Every feature living inside one shared codebase with application built into one single deployable artifact that artifact deployed as one running process and every module inside it sharing the exact same runtime](../images/spring-boot-microservices-a-to-z-monolith/1788162015205-644814217.png)

---

## 6. Architecture & Components

A monolith's internal structure organizes modules logically but still deploys them together.

- Package or module boundaries as the internal organizational structure
- A single build artifact such as a jar or war file
- One shared database accessible to every internal module
- One running process hosting the entire application

| Team Size | Monolith Fit |
|---|---|
| Small teams | Get simpler development and deployment since one codebase is easy to run test and reason about |
| Large teams instead | Face growing coordination overhead since every change risks affecting unrelated parts of the system |

---

## 7. Setup & Configuration

A monolith's configuration is centralized in one application.yml file exactly like every earlier module.

**yaml**

```yaml
spring: application: name: order-platform-monolith datasource: url: jdbc:postgresql://localhost:5432/order_platform
```

This exact configuration describes one application with one shared database exactly how a monolith is typically structured.

---

## 8. Basic Implementation

Internal collaboration happens through simple dependency injection rather than any network client.

**java**

```java
@Service
public class OrderService { private final InventoryService inventoryService; public OrderService(InventoryService inventoryService) { this.inventoryService = inventoryService; } public void placeOrder(CreateOrderRequest request) { inventoryService.reserveStock(request.getProductId()); }
}
```

This exact service calls InventoryService directly through a simple in process method call with no network involved at all.

---

## 9. Advanced Concepts

Choosing a monolith versus splitting into microservices depends heavily on team size.

### 9.1 Small Teams

Small teams get simpler development and deployment since one codebase is easy to run test and reason about.

### 9.2 Large Teams

Large teams instead face growing coordination overhead since every change risks affecting unrelated parts of the system.

![Small teams getting simpler development and deployment since one codebase is easy to run test and reason about compared to large teams instead facing growing coordination overhead since every change risks affecting unrelated parts](../images/spring-boot-microservices-a-to-z-monolith/1788162015893-867321474.png)

---

## 10. Practical / Real-World Usage

An early stage startup building one monolith shows exactly why this architecture choice often makes sense early on.

- The early stage startup builds one monolith
- A small team ships features quickly without coordination overhead
- Splitting into services can happen later once needed
- No premature operational complexity slows the team down early

![Early stage startup building one monolith with small team shipping features quickly without coordination overhead so splitting into services can happen later once needed](../images/spring-boot-microservices-a-to-z-monolith/1788162016484-737531517.png)

---

## 11. Error Handling & Troubleshooting

Most monolith related issues trace back to it growing too large without adequate internal boundaries.

| Problem | Likely Cause | Fix |
|---|---|---|
| Builds and deployments become slow | The codebase grew too large without modular boundaries | Introduce clear internal module boundaries or consider splitting some parts out |
| Unrelated features break together during a change | Tight internal coupling between unrelated modules | Enforce stricter internal boundaries even within the monolith |
| Scaling requires scaling the entire application | Everything shares one deployable artifact | Consider extracting high load components into their own service |
| Onboarding new developers takes too long | The codebase has grown too complex to understand quickly | Improve internal documentation and modular organization |

> **Note**
> 
> A monolith is not inherently bad it simply carries different tradeoffs than microservices depending on team size and scale.

---

## 12. Testing Performance & Security

### Testing

A monolith's single process makes end to end testing simpler than testing across many separate services.

### Performance

In process method calls are dramatically faster than any equivalent network call a microservice would need.

### Security

A monolith has a smaller network attack surface since internal communication never crosses the network.

---

## 13. Best Practices

- Maintain clear internal module boundaries even within a monolith
- Start with a monolith unless genuine independence needs are already clear
- Invest in modular organization before the codebase grows too large
- Reassess whether splitting into microservices is justified before doing it
- Document internal boundaries clearly for onboarding and maintenance

### Key Takeaway

1. A monolith is a single codebase deployed as one artifact running as one process
2. Internal modules communicate through fast in process method calls
3. It suits small teams well but can strain as team size grows
4. It remains a legitimate and often correct starting architecture choice

