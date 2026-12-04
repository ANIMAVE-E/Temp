# @PostMapping

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-postmapping

*GetMapping covered retrieval. This topic covers the opposite side of that coin where a request creates something new on the server and the semantics that come with that responsibility.*

![A POST request to orders handled by PostMapping creating a new order](../images/spring-boot-microservices-a-to-z-postmapping/1787211353622-863245386.png)

---

## 1. What is @PostMapping?

PostMapping is the shortcut annotation equivalent to RequestMapping with method fixed to POST used for any endpoint that creates a new resource or triggers some other meaningful action on the server.

> 💡 **Definition**
> 
> PostMapping is a shortcut annotation for RequestMapping with method fixed to POST typically used to create a new resource by accepting a request body and returning details about what was created.

---

## 2. Why Do We Need It?

Creating something is fundamentally different from reading something and HTTP itself models that difference through a separate method with its own distinct guarantees.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Submitting An Order Form**
> 
> Submitting the exact same order form twice at a counter does not produce one order. It produces two separate orders each with its own ticket number. POST behaves the same way by convention. Calling a PostMapping endpoint twice with identical data typically creates two separate resources rather than one which is exactly why POST is not idempotent.

![A customer submitting an order form and getting a new ticket issued each time mirroring how POST is not idempotent](../images/spring-boot-microservices-a-to-z-postmapping/1787211353902-612236009.png)

---

## 4. Core Concepts

- Not safe since a POST request is expected to cause a real change on the server
- Not idempotent since repeating the same request can create multiple separate resources
- A request body is expected to carry the data needed to create whatever is being created

![POST being not safe not idempotent and expecting a request body](../images/spring-boot-microservices-a-to-z-postmapping/1787211353974-555649734.png)

---

## 5. How It Works

PostMapping resolves through the exact same matching mechanism covered in the RequestMapping topic since it is nothing more than that same annotation with method already fixed.

![PostMapping shown as shorthand for RequestMapping with method fixed to POST](../images/spring-boot-microservices-a-to-z-postmapping/1787211354033-576057137.png)

---

## 6. Architecture & Components

RequestBody covered later in this module pairs naturally with PostMapping to deserialise the incoming payload into a Java object before it ever reaches the actual creation logic.

![RequestBody deserialising into a Java object before being passed to the service layer](../images/spring-boot-microservices-a-to-z-postmapping/1787211354088-724850135.png)

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3.

---

## 8. Basic Implementation

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController { @PostMapping public ResponseEntity<Order> createOrder(@RequestBody Order order) { Order saved = orderService.create(order); return ResponseEntity.status(HttpStatus.CREATED).body(saved); }
}
```

---

## 9. Advanced Concepts

PostMapping is not always about creation specifically. An action endpoint like triggering a password reset also commonly uses POST since it causes a real server side effect without fitting the PUT or PATCH semantics covered in the next two topics.

---

## 10. Practical / Real-World Usage

![A new order created returning 201 Created with a Location header pointing to the new resource](../images/spring-boot-microservices-a-to-z-postmapping/1787211354223-622057523.png)

A well behaved creation endpoint returns 201 Created along with a Location header pointing directly at the newly created resource's own URL letting a client immediately know exactly where to find it.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 400 Bad Request on a valid looking payload | The request body shape does not match the target class fields |
| Duplicate resources created unexpectedly | A client retried the same POST request assuming it was safe to repeat |
| 415 Unsupported Media Type | The request Content-Type header does not match what the endpoint expects |
| Location header missing from the response | The creation endpoint never set it on the returned ResponseEntity |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc post requests exercise a PostMapping endpoint including the request body directly without needing a real running server.

### 12.2 Performance

Because POST is neither safe nor idempotent it cannot be cached the way a GetMapping response often can which is worth keeping in mind for anything performance sensitive.

### 12.3 Security

Because a POST request can change server state validating every field of the incoming request body matters even more here than on a read only endpoint.

---

## 13. Best Practices

- Return 201 Created along with a Location header for a genuine creation endpoint
- Validate the incoming request body thoroughly before acting on it
- Never assume a client will not accidentally retry a POST request
- Reserve POST for genuine creation or action endpoints rather than using it as a catch all for anything mutating

### Key Takeaway

1. PostMapping is shorthand for RequestMapping with method fixed to POST
2. POST is neither safe nor idempotent by convention
3. RequestBody commonly pairs with PostMapping to accept the data needed for creation
4. A creation endpoint should return 201 Created with a Location header pointing at the new resource

