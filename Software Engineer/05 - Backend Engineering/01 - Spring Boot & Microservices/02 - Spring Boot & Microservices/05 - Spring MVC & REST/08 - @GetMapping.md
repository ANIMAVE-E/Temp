# @GetMapping

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-getmapping

*RequestMapping covered the general purpose mapping annotation every shortcut builds on. This topic and the four after it go one HTTP verb at a time starting with the most common one of all.*

![A GET request to orders handled by GetMapping returning an order list](../images/spring-boot-microservices-a-to-z-getmapping/1787211210168-197348274.png)

---

## 1. What is @GetMapping?

GetMapping is the shortcut annotation equivalent to RequestMapping with its method attribute fixed to GET used for any endpoint whose job is retrieving data without changing anything on the server.

> 💡 **Definition**
> 
> GetMapping is a shortcut annotation for RequestMapping with method fixed to GET used to map a controller method that retrieves data without producing any side effect on the server.

---

## 2. Why Do We Need It?

Retrieval is by far the most common operation any API performs which makes a dedicated short annotation for it worth having on its own rather than always spelling out RequestMapping with an explicit method attribute.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Reading A Book**
> 
> Reading a book from a shelf does not change the book at all. The exact same book stays exactly the same no matter how many times or how many people read it. GET behaves the same way by convention. Calling a GetMapping endpoint any number of times should never change anything on the server which is exactly why it is called safe.

![A reader reading a book which stays unchanged mirroring GET never modifying server state](../images/spring-boot-microservices-a-to-z-getmapping/1787211210427-405248618.png)

---

## 4. Core Concepts

- Safe meaning a GET request should never cause a side effect on the server
- Idempotent meaning calling it once or a hundred times produces the exact same result
- Cacheable meaning a GET response can often be stored and reused without a fresh request

![GET being safe idempotent and cacheable](../images/spring-boot-microservices-a-to-z-getmapping/1787211210564-428828981.png)

---

## 5. How It Works

GetMapping resolves through the exact same matching mechanism covered in the RequestMapping topic since it is nothing more than that same annotation with method already fixed.

![GetMapping shown as shorthand for RequestMapping with method fixed to GET](../images/spring-boot-microservices-a-to-z-getmapping/1787211210620-720641934.png)

---

## 6. Architecture & Components

GetMapping resolves through RequestMappingHandlerMapping exactly like every other mapping annotation covered in this module with no separate handling path of its own.

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3.

---

## 8. Basic Implementation

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController { @GetMapping("/{id}") public Order getOrder(@PathVariable Long id) { return orderService.findById(id); } @GetMapping public List<Order> listOrders() { return orderService.findAll(); }
}
```

---

## 9. Advanced Concepts

RequestParam covered later in this module commonly pairs with GetMapping to accept optional filters sorting and pagination controls directly through the query string rather than the URL path itself.

![GetMapping to orders narrowed by a RequestParam filter through the query string](../images/spring-boot-microservices-a-to-z-getmapping/1787211210673-387322749.png)

---

## 10. Practical / Real-World Usage

![A GET response carrying an ETag header letting a browser cache the result](../images/spring-boot-microservices-a-to-z-getmapping/1787211210730-237171043.png)

Because GET responses are safe to cache many real APIs attach caching headers like ETag to GetMapping endpoints letting a browser or CDN reuse a previous response instead of hitting the server again unnecessarily.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 404 for a resource that should exist | The service layer returned nothing for that identifier |
| 405 Method Not Allowed on a GET call | Only a mapping for a different HTTP method exists at that path |
| Unexpected caching of a changing resource | A caching header was applied to an endpoint whose data changes too frequently |
| Query parameters silently ignored | No RequestParam was declared to read them |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc get requests exercise a GetMapping endpoint directly without needing a real running server.

### 12.2 Performance

Because GET is safe and idempotent it is the one HTTP method safe to cache aggressively which is a real performance lever unavailable to the mutating methods covered in the next few topics.

### 12.3 Security

A GetMapping endpoint should never perform a mutating action since browsers prefetchers and crawlers can all trigger a GET request without explicit user intent.

---

## 13. Best Practices

- Never perform a mutating side effect inside a GetMapping method
- Use RequestParam for filtering sorting and pagination on collection endpoints
- Apply caching headers where appropriate for data that does not change often
- Keep response shapes for a GetMapping endpoint consistent across similar resources

### Key Takeaway

1. GetMapping is shorthand for RequestMapping with method fixed to GET
2. GET is expected to be safe idempotent and cacheable by convention
3. RequestParam commonly pairs with GetMapping for filtering and pagination
4. GetMapping endpoints should never trigger a mutating side effect

