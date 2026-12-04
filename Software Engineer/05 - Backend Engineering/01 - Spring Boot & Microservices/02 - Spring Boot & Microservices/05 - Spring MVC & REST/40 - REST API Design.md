# REST API Design

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-rest-api-design

*REST API Design is the set of conventions that make an API predictable and easy to use. It covers how resources are named how HTTP methods are applied and how responses communicate outcome.*

![REST API Design covering resources HTTP methods status codes and consistency](../images/spring-boot-microservices-a-to-z-rest-api-design/1787222379094-611900495.png)

---

## 1. What is REST API Design?

REST API Design is the practice of structuring an HTTP API around resources identified by URLs and manipulated using standard HTTP methods. It stays consistent and predictable across the whole API.

A well designed REST API reads almost like a sentence. The URL names a thing and the HTTP method describes what to do with it. GET /orders/5 reads naturally as get order five.

Spring Boot does not enforce REST conventions for you. They come from how you design your controllers URLs and response shapes which is why deliberate design matters.

> 💡 **Definition**
> 
> REST API Design is the discipline of modeling an API around resources and standard HTTP verbs kept consistent across every endpoint in the system.

---

## 2. Why REST API Design Matters

An inconsistent API forces every consumer to learn special cases for each endpoint. This slows integration and increases the chance of misuse.

### What good REST design gives you

- Predictability lets consumers guess an endpoint's shape correctly
- Reuse of standard HTTP semantics instead of inventing custom rules
- Easier caching since GET requests are naturally cacheable
- Clear communication of outcome through standard status codes
- A smaller learning curve for new developers joining the API

---

## 3. Analogy: The Library Catalog

Think of REST API Design like a well organized library. Every book has a predictable place based on its subject and title. Once you learn the system you can find any book without asking a librarian.

> 💡 **Analogy**
> 
> A consistent shelving system lets you predict where a new book will be just like consistent REST conventions let you predict how a new endpoint will behave.

![REST design analogy as a library catalog with predictable shelf naming](../images/spring-boot-microservices-a-to-z-rest-api-design/1787222379726-491371368.png)

---

## 4. Core Concepts

A handful of principles form the backbone of good REST API design.

- Nouns not verbs and URLs name resources while methods describe actions
- Statelessness means each request carries everything needed to process it
- Proper status codes communicate success and failure precisely
- Consistent naming and structure across every resource in the API

![REST core concepts nouns not verbs stateless requests proper status codes](../images/spring-boot-microservices-a-to-z-rest-api-design/1787222380359-873420268.png)

---

## 5. How It Works

A client identifies a resource through its URI such as /api/orders/5. Intent is then expressed through the HTTP method with GET to read POST to create PUT or PATCH to update and DELETE to remove.

The server responds with a status code that communicates the outcome plus a response body in the agreed format. This lets the client react appropriately without guessing.

![Resource identified by URI HTTP method determines action response with status code](../images/spring-boot-microservices-a-to-z-rest-api-design/1787222381073-447270491.png)

---

## 6. Architecture & Components

A well structured REST API organizes controllers around resources and not around individual operations. This keeps related endpoints grouped together.

- One controller per resource such as OrderController for /api/orders
- Plural resource names such as /orders rather than /order
- Nested paths for clearly owned sub resources such as an order's items
- Consistent DTOs shaping request and response bodies for that resource

---

## 7. Setup & Configuration

No special dependency is required. REST API Design is a set of conventions applied on top of the standard web starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A resource controller following standard REST conventions for a single resource.

**java**

```java
@RestController
@RequestMapping("/api/orders")
public class OrderController { @GetMapping public List<OrderDTO> getAll() { return orderService.findAll(); } @GetMapping("/{id}") public OrderDTO getOne(@PathVariable Long id) { return orderService.findById(id); } @PostMapping public ResponseEntity<OrderDTO> create(@Valid @RequestBody CreateOrderDTO request) { OrderDTO created = orderService.create(request); return ResponseEntity.status(HttpStatus.CREATED).body(created); } @DeleteMapping("/{id}") public ResponseEntity<Void> delete(@PathVariable Long id) { orderService.delete(id); return ResponseEntity.noContent().build(); }
}
```

---

## 9. Advanced Concepts

Collection endpoints often need filtering sorting and pagination to stay usable as data grows. These are typically expressed through query parameters like sort page and size rather than new endpoints.

HATEOAS takes REST further by embedding links to related actions directly in responses. Most practical Spring Boot APIs use a simpler link free style though and reserve HATEOAS for cases that truly benefit from it.

![Collection endpoint supporting filtering sorting and pagination](../images/spring-boot-microservices-a-to-z-rest-api-design/1787222381709-885793008.png)

---

## 10. Practical / Real-World Usage

Nested resources are a common real world pattern. An order's line items naturally live under that order's path such as /api/orders/5/items making the ownership relationship clear from the URL itself.

![api orders id extended with a nested items resource](../images/spring-boot-microservices-a-to-z-rest-api-design/1787222382376-355964483.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Endpoint names read like actions | URL uses a verb, such as /getOrders instead of /orders | Rename the URL to a plural noun and rely on the HTTP method |
| Clients unsure if a request succeeded | Generic 200 returned for both success and failure | Use precise status codes like 201, 204, 404, and 400 |
| Collection responses grow unbounded | No pagination on a large collection endpoint | Add page and size query parameters with sensible defaults |
| Nested resource path feels wrong | Sub resource does not belong to its parent | Only nest paths where true ownership exists, otherwise keep it flat |

> **Note**
> 
> Consistency matters more than any single rule. Pick conventions early and apply them uniformly across every resource in the API.

---

## 12. Testing, Performance & Security

### Testing

Test each endpoint against its documented status codes and not just the happy path. Confirm 404 for missing resources and 400 for invalid input.

### Performance

Pagination and filtering on collection endpoints are essential for performance as data grows. An unpaginated endpoint that returns everything will eventually become a bottleneck.

### Security

Apply authorization checks per resource and per action consistently. A well structured REST API also makes it easier to reason about what needs protecting.

---

## 13. Best Practices

- Use plural nouns for resource URLs and never verbs
- Match HTTP methods to their standard semantics consistently
- Return precise status codes for every distinct outcome
- Paginate collection endpoints from the start and not as an afterthought
- Keep nesting shallow and only where real ownership exists

### Key Takeaway

1. REST API Design centers on resources expressed as nouns and not actions
2. HTTP methods and status codes carry meaning so use them precisely
3. Consistency across endpoints matters more than any single convention
4. Filtering sorting and pagination keep collection endpoints usable at scale

