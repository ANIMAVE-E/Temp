# Response Body

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-response-body

*RequestBody covered how data gets into a controller method. This topic flips that around and covers exactly how the value a method returns turns into the actual bytes a client receives back.*

![A controller returning an object that gets serialized into the response body](../images/spring-boot-microservices-a-to-z-response-body/1787213715184-824777668.png)

---

## 1. What is a Response Body?

A response body is the actual data sent back to a caller as the result of a request as opposed to the status code and headers that travel alongside it.

> 💡 **Definition**
> 
> A response body is the payload of data returned to a client most commonly serialised as JSON in a REST API and produced from a controller method's return value through the ResponseBody semantics already bundled into RestController.

---

## 2. Why Do We Need It?

A caller usually needs more than just a success signal. Returning the actual resulting data directly is what makes an API useful beyond a simple acknowledgement.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Waiter Plating A Dish**
> 
> A kitchen finishes preparing a dish but a customer never eats straight out of the pot. A waiter plates that same dish properly before it ever reaches the table. Serialisation plays that exact same role for a response body. The raw Java object gets plated into JSON before it ever reaches the caller on the other end of the request.

![A waiter plating a finished dish before serving it to a customer](../images/spring-boot-microservices-a-to-z-response-body/1787213715438-509797799.png)

---

## 4. Core Concepts

ResponseBody as part of RestController earlier in this module is exactly what tells Spring MVC to serialise a return value directly rather than treating it as a logical view name.

![ResponseBody implied by RestController bypassing the ViewResolver entirely](../images/spring-boot-microservices-a-to-z-response-body/1787213715507-616744613.png)

---

## 5. How It Works

1. A controller method returns a plain Java object
2. A matching HttpMessageConverter is selected based on the object type and negotiated format
3. That converter serialises the object into bytes written directly to the response

![A return value passing through a selected HttpMessageConverter with bytes written to the response](../images/spring-boot-microservices-a-to-z-response-body/1787213715565-891167400.png)

---

## 6. Architecture & Components

Content negotiation compares the caller's Accept header against every registered HttpMessageConverter to pick the response format that best satisfies what the caller asked for.

![An Accept header driving content negotiation to choose the matching converter](../images/spring-boot-microservices-a-to-z-response-body/1787213715716-671182611.png)

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3 which includes JSON serialisation support by default.

---

## 8. Basic Implementation

**java**

```java
@GetMapping("/orders/{id}")
public Order getOrder(@PathVariable Long id) { return orderService.findById(id);
}
```

---

## 9. Advanced Concepts

ResponseEntity covered in the next topic wraps a response body together with an explicit status code and custom headers whenever a plain return value is not expressive enough on its own.

---

## 10. Practical / Real-World Usage

![An Order entity serialized as JSON and received by the client](../images/spring-boot-microservices-a-to-z-response-body/1787213715774-987220252.png)

Nearly every GetMapping endpoint written throughout this module relies on this exact same automatic serialisation to return real usable data.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 406 Not Acceptable | No registered converter satisfies the requested Accept header |
| Unexpected fields appear in the response | Jackson defaults expose every public getter unless explicitly excluded |
| Response body is empty for a non void method | The method returned null |
| Wrong content type in the response | Content negotiation resolved to a different format than expected |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc can assert directly on the serialised response body without needing a real running server or HTTP client.

### 12.2 Performance

Serialisation cost scales with response size and object complexity which matters for any endpoint returning a large collection.

### 12.3 Security

Returning a raw entity directly risks serialising fields never meant to leave the server which is exactly the problem the upcoming DTO topics in this module solve properly.

---

## 13. Best Practices

- Avoid returning a raw entity directly once this module reaches DTOs
- Use ResponseEntity when an explicit status code or custom header is needed
- Keep response shapes consistent across similar endpoints
- Exclude any sensitive field explicitly rather than relying on default serialisation behaviour

### Key Takeaway

1. A response body is the actual data returned as the result of a request
2. ResponseBody semantics already bundled into RestController drive automatic serialisation
3. Content negotiation picks the response format based on the Accept header
4. ResponseEntity adds explicit control over status and headers when needed

