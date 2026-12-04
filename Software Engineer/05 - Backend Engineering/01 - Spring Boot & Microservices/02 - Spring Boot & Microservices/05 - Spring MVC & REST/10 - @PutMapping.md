# @PutMapping

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-putmapping

*PostMapping covered creating something new. This topic covers replacing something that already exists in full which comes with its own distinct guarantee that the next topic on PatchMapping deliberately does not share.*

![A PUT request to orders 5 handled by PutMapping replacing the entire order](../images/spring-boot-microservices-a-to-z-putmapping/1787211480025-380873668.png)

---

## 1. What is @PutMapping?

PutMapping is the shortcut annotation equivalent to RequestMapping with method fixed to PUT used for an endpoint that replaces an entire existing resource with the data supplied in the request.

> 💡 **Definition**
> 
> PutMapping is a shortcut annotation for RequestMapping with method fixed to PUT conventionally used to replace an existing resource in full with the exact data supplied in the request body.

---

## 2. Why Do We Need It?

Replacing an entire resource is a different operation from creating a new one or adjusting a single field and HTTP gives that operation its own dedicated method with its own guarantee.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Repainting A Wall The Same Colour**
> 
> Painting a wall blue once changes it. Painting that exact same wall blue again a second time leaves it in exactly the same final state as after the first coat. PUT behaves the same way by convention. Sending the exact same replacement data twice leaves the resource in exactly the same final state either way which is exactly why PUT is idempotent even though it is not safe.

![A wall painted blue and repainted blue again ending in the same final state mirroring PUT being idempotent](../images/spring-boot-microservices-a-to-z-putmapping/1787211480281-384650520.png)

---

## 4. Core Concepts

- Idempotent meaning repeating the exact same PUT request produces the exact same end state
- Full replacement meaning the entire resource is expected to match what was sent
- Same end state every call which is the practical consequence of both properties together

![PUT being idempotent replacing the full resource and producing the same end state every call](../images/spring-boot-microservices-a-to-z-putmapping/1787211480351-44058804.png)

---

## 5. How It Works

PutMapping resolves through the exact same matching mechanism covered in the RequestMapping topic since it is nothing more than that same annotation with method already fixed.

![PutMapping shown as shorthand for RequestMapping with method fixed to PUT](../images/spring-boot-microservices-a-to-z-putmapping/1787211480413-214734122.png)

---

## 6. Architecture & Components

A field missing from a PUT request body should be treated as intentionally cleared rather than left untouched since the entire point of PUT is a full replacement rather than a partial one.

![A missing field in a PUT body being treated as cleared rather than left unchanged](../images/spring-boot-microservices-a-to-z-putmapping/1787211480471-621863441.png)

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3.

---

## 8. Basic Implementation

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController { @PutMapping("/{id}") public Order replaceOrder(@PathVariable Long id, @RequestBody Order order) { return orderService.replace(id, order); }
}
```

---

## 9. Advanced Concepts

Some APIs use PUT for both creating a resource at a known identifier and replacing one that already exists differing only in whether that identifier previously existed which is a valid pattern as long as the idempotency guarantee holds either way.

---

## 10. Practical / Real-World Usage

![A full profile update form replacing the entire profile on save](../images/spring-boot-microservices-a-to-z-putmapping/1787211480582-801000284.png)

A profile edit form that submits every field at once regardless of what changed is a natural fit for PUT since the entire resource gets replaced with each submission.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| A field unexpectedly cleared after an update | This is expected PUT behaviour when that field is missing from the request body |
| 404 for a resource that should exist | The path variable identifier does not match any existing resource |
| Two clients overwrite each other silently | No optimistic locking or version check exists to catch a concurrent update |
| Client expects a partial update but data disappears | PatchMapping should have been used instead of PutMapping for this case |

---

## 12. Testing Performance & Security

### 12.1 Testing

A useful test sends the exact same PUT request twice and asserts the resulting resource state is identical after each call confirming the idempotency guarantee holds.

### 12.2 Performance

Because PUT is idempotent a client can safely retry a failed request without fear of duplicating anything which is a real reliability advantage over POST for network unreliable environments.

### 12.3 Security

A full replacement endpoint needs the same authorisation check as any other mutating endpoint confirming the caller owns or is allowed to modify the specific resource being replaced.

---

## 13. Best Practices

- Use PUT only when the client intends to replace the entire resource
- Reach for PatchMapping covered next when only a partial update is needed
- Confirm idempotency holds by testing the same request twice
- Consider optimistic locking to catch concurrent replacements safely

### Key Takeaway

1. PutMapping is shorthand for RequestMapping with method fixed to PUT
2. PUT is idempotent but not safe by convention
3. A missing field in a PUT request body should be treated as cleared rather than untouched
4. PUT suits full resource replacement while PatchMapping suits partial updates

