# Spring Boot Architecture

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-spring-boot-architecture

*Why Spring Boot explained the reasoning behind adopting it while every topic before that covered individual pieces in isolation. This topic finally zooms out to show how a typical Spring Boot application organizes itself into clear layers working together.*

![A Controller layer feeding into a Service layer feeding into a Repository layer feeding into a database with the embedded server and auto configuration supporting everything from below](../images/spring-boot-microservices-a-to-z-spring-boot-architecture/1787199754432-938284613.png)

---

## 1. What is Spring Boot Architecture?

Spring Boot Architecture describes the typical layered structure a Spring Boot application organizes itself into with a Controller layer a Service layer and a Repository layer each handling one clear responsibility.

An incoming request always flows downward through these layers in order while the returned data flows back upward through those same layers in reverse.

An OrderController receiving a request delegating to OrderService for business logic and OrderService calling OrderRepository to reach the database is a realistic picture of this architecture in practice.

Nothing about OrderController needs to know how OrderService reaches the database since that detail stays fully hidden one layer further down.

> 💡 **Definition**
> 
> Spring Boot Architecture describes the typical layered structure a Spring Boot application organizes itself into with a Controller layer a Service layer and a Repository layer each handling one clear responsibility.

---

## 2. Why Do We Need This Layered Architecture?

Separating a request handling class from the business logic that processes it and the code that talks to a database keeps each piece focused and easy to reason about.

This focus pays off most clearly the moment a project grows past a handful of endpoints into dozens or hundreds of them.

### 2.1 What This Layered Architecture Makes Possible

- Testing business logic without needing a real HTTP request or a real database
- Changing how data gets stored without touching any business logic
- Changing how a request gets exposed without touching any business logic
- Understanding exactly where a specific piece of logic belongs at a glance

### 2.2 What Would Be Lost Without It

Without this separation a single class would end up handling HTTP parsing business rules and database queries all tangled together making it fragile and hard to change safely.

| Without Layered Architecture | With Layered Architecture |
|---|---|
| One class mixes HTTP handling business rules and data access | Each concern lives in its own clearly focused class |
| Testing business logic requires a real HTTP request | Business logic tests run directly against the Service layer alone |
| Changing the database technology risks breaking request handling | Changing the database technology only touches the Repository layer |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Multi-Story Office Building With Each Floor Doing One Job**
> 
> A well designed office building never crams reception decision making and record keeping into one single room. A reception floor greets every visitor and directs them onward a business floor further up makes the actual decisions and an archive floor down in the basement stores every record safely with an elevator connecting all three floors together smoothly. Spring Boot Architecture organizes a running application the exact same way. The Controller layer plays the reception floor's role greeting every incoming request the Service layer plays the business floor's role making the real decisions and the Repository layer plays the archive floor's role storing and retrieving every record with dependency injection acting as the elevator connecting all three.

![A reception floor greeting visitors a business floor making decisions and an archive floor storing records all connected by one elevator mirroring the Controller Service and Repository layers connected through dependency injection](../images/spring-boot-microservices-a-to-z-spring-boot-architecture/1787199754775-815582137.png)

---

## 4. Core Concepts

A handful of rules define exactly what belongs in each layer of this architecture.

### 4.1 Controller Handles HTTP Request And Response Only

A Controller class should only ever concern itself with receiving a request extracting its input and returning a response never with the business logic behind that response.

### 4.2 Service Holds The Business Logic

A Service class holds the actual business rules and decisions that make an application do what it is truly meant to do.

### 4.3 Repository Handles Data Access Only

A Repository class concerns itself purely with reading and writing data leaving every business decision to the Service layer above it.

### 4.4 Each Layer Only Talks To The One Below It

A well structured application never lets a Controller skip straight to a Repository since each layer should only ever call directly into the layer immediately below it.

### 4.5 A Data Transfer Object Often Crosses The Controller Boundary

A dedicated request or response object frequently sits at the Controller boundary keeping the raw HTTP shape separate from whatever shape the Service layer works with internally.

![Controller handling HTTP request and response only Service holding the business logic Repository handling data access only and each layer only talking to the one below it as what each layer owns](../images/spring-boot-microservices-a-to-z-spring-boot-architecture/1787199754921-91637756.png)

---

## 5. How It Works

A short sequence explains exactly how a single request travels through this layered architecture.

1. A request enters through the embedded server covered in an earlier topic
2. The DispatcherServlet routes that request to the matching Controller
3. The Controller delegates the real work to the Service layer
4. The Service calls the Repository and the resulting data flows back up as the HTTP response

![A request entering the embedded server the DispatcherServlet routing it to the right Controller the Controller delegating to the Service the Service calling the Repository and data flowing back up as the response](../images/spring-boot-microservices-a-to-z-spring-boot-architecture/1787199755012-5917880.png)

---

## 6. Architecture & Components

Three small classes together show exactly how this layered structure looks in real code.

**java**

```java
@RestController
public class OrderController { private final OrderService orderService; public OrderController(OrderService orderService) { this.orderService = orderService; } @PostMapping("/orders") public Order createOrder(@RequestBody OrderRequest request) { return orderService.createOrder(request); }
}
```

This Controller never touches a database directly it simply hands the request straight to the Service layer and returns whatever comes back.

**java**

```java
@GetMapping("/orders/{id}")
public Order getOrder(@PathVariable Long id) { return orderService.findOrder(id);
}
```

This second endpoint follows the exact same thin Controller pattern delegating the actual lookup work entirely to the Service layer.

This same isolation is what lets a team swap out a database technology entirely without touching a single Controller or Service class.

---

## 7. Setup & Configuration

The Service layer beneath that Controller is where the actual business decision making happens.

**java**

```java
@Service
public class OrderService { private final OrderRepository orderRepository; public OrderService(OrderRepository orderRepository) { this.orderRepository = orderRepository; } public Order createOrder(OrderRequest request) { Order order = new Order(request.getItems()); return orderRepository.save(order); }
}
```

This class alone decides how a raw request becomes a real Order leaving both the HTTP details above and the storage details below to their own dedicated layers.

Adding a validation rule or a pricing calculation here never requires touching the Controller or the Repository at all.

Following this same trio pattern consistently across every feature makes a codebase far easier for a new developer to navigate.

---

## 8. Basic Implementation

The Repository layer at the very bottom finally reaches the actual database.

**java**

```java
public interface OrderRepository extends JpaRepository<Order, Long> {
}
```

This interface alone handles every detail of talking to the database letting the Service layer above it stay completely unaware of how that storage works underneath.

A later module in this course covers Spring Data JPA in full detail building directly on top of this exact Repository pattern.

This isolation is exactly what makes a pricing or eligibility rule safe to change without worrying about breaking request handling elsewhere.

---

## 9. Advanced Concepts

Two common mistakes are worth recognizing clearly before they creep into a real project.

### 9.1 A Controller Calling The Repository Directly Breaks Separation

Letting a Controller reach straight into a Repository skips the Service layer entirely making business logic harder to test and impossible to reuse from anywhere else.

![A Controller calling the Repository directly skipping the Service layer and breaking separation of concerns compared to a fat Controller or fat Repository letting business logic leak into the wrong layer](../images/spring-boot-microservices-a-to-z-spring-boot-architecture/1787199755104-850679256.png)

### 9.2 A Fat Controller Or Fat Repository Signals Leaking Logic

A Controller or Repository class that keeps growing unusually large is often a sign business logic has quietly leaked into the wrong layer and belongs in the Service instead.

Reviewing a class's size occasionally is a simple habit that catches this kind of drift before it becomes difficult to untangle.

A test written against the Service layer alone runs in milliseconds since it never needs to spin up an embedded server or touch a real database at all.

---

## 10. Practical / Real-World Usage

Real projects rely on this exact layered structure across nearly every feature they build.

- A REST API where each feature gets its own Controller Service and Repository trio
- A business rule change that only ever touches the Service layer
- A database migration that only ever touches the Repository layer
- A unit test targeting the Service layer directly without starting any real server

![OrderController feeding into OrderService feeding into OrderRepository feeding into the database as three focused classes each doing exactly one job](../images/spring-boot-microservices-a-to-z-spring-boot-architecture/1787199755188-611388119.png)

---

## 11. Error Handling & Troubleshooting

Problems with this architecture usually trace back to a layer taking on responsibility that belongs somewhere else.

| Symptom | What It Usually Means |
|---|---|
| A Controller class keeps growing unusually large | Business logic has leaked into the Controller instead of the Service |
| Testing business logic requires starting an entire web server | The Controller and Service layers have become too tightly coupled |
| Changing the database breaks unrelated request handling code | The Repository layer is not properly isolated from the layers above it |
| The same business rule is duplicated across several Controllers | That rule belongs in a shared Service rather than repeated per Controller |

Extracting that duplicated rule into one shared Service method removes the risk of the two copies quietly drifting apart over time.

> **Debugging Tip**
> 
> A Controller class that keeps growing unusually large almost always means business logic has quietly leaked into it rather than staying inside the Service layer where it belongs.

---

## 12. Testing Performance & Security

### 12.1 Testing

This layered structure lets a test target exactly one layer at a time such as testing the Service alone with a mocked Repository.

Mocking the Repository this way keeps a Service level test focused purely on business logic without any real database involved.

### 12.2 Performance

A clean layered structure adds no measurable runtime overhead since each layer simply calls directly into the next without any unnecessary indirection.

This holds true even for an application with dozens of Controller Service and Repository trios working together.

### 12.3 Security

Keeping authorization checks inside the Service layer rather than scattered across Controllers ensures a business rule stays enforced no matter which Controller happens to trigger it.

A security review focused specifically on the Service layer is often the most efficient way to confirm every business rule stays properly enforced.

---

## 13. Best Practices

- Keep a Controller thin delegating nearly everything to its Service
- Keep business logic exclusively inside the Service layer
- Keep a Repository focused purely on data access with no business rules inside it
- Never let a Controller call a Repository directly skipping the Service layer
- Watch for a growing class as an early signal that a layer is taking on the wrong responsibility

### Key Takeaway

1. Spring Boot Architecture organizes an application into Controller Service and Repository layers
2. Each layer owns exactly one responsibility and only calls directly into the layer below it
3. A Controller calling a Repository directly breaks this separation of concerns
4. A growing Controller or Repository often signals business logic leaking into the wrong layer

