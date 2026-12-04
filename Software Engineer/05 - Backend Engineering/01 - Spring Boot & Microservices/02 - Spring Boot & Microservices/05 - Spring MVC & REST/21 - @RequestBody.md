# @RequestBody

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-requestbody

*The previous topic covered what a request body is. This topic covers the annotation already used casually throughout the PostMapping PutMapping and PatchMapping topics earlier in this module now explained directly on its own terms.*

![A JSON body bound to an Order method parameter through RequestBody](../images/spring-boot-microservices-a-to-z-requestbody/1787213176672-97691534.png)

---

## 1. What is @RequestBody?

RequestBody is the annotation that deserialises the entire raw request body into a Java object and binds it directly onto a controller method parameter.

> 💡 **Definition**
> 
> RequestBody is the annotation that tells Spring MVC to read the entire incoming request body deserialise it through a matching HttpMessageConverter and bind the resulting object directly onto a controller method parameter.

---

## 2. Why Do We Need It?

A request body is raw text or bytes by default. RequestBody is what turns that raw payload into a real typed Java object a controller method can work with directly.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Translator**
> 
> A letter written in a foreign language carries real meaning but stays unusable until someone translates it into a language the reader understands. RequestBody is that translator. It takes raw JSON text and produces a fully usable Java object a controller method can work with directly without ever parsing text by hand.

![A foreign language letter translated by a translator into an understandable message](../images/spring-boot-microservices-a-to-z-requestbody/1787213176897-889959154.png)

---

## 4. Core Concepts

RequestBody combines naturally with Valid covered in the earlier Validated topic so an incoming payload gets deserialised and validated together in one clean step.

![RequestBody combining with Valid so validation runs right after deserialization](../images/spring-boot-microservices-a-to-z-requestbody/1787213176950-514485416.png)

---

## 5. How It Works

1. The raw request body bytes are read
2. A matching HttpMessageConverter deserialises those bytes based on the Content-Type header
3. The resulting object is bound directly onto the RequestBody annotated method parameter

![Body bytes read deserialized by an HttpMessageConverter and bound to the method parameter](../images/spring-boot-microservices-a-to-z-requestbody/1787213177007-176834142.png)

---

## 6. Architecture & Components

RequestResponseBodyMethodProcessor already introduced in the RestController topic earlier in this module is the same component handling RequestBody parameter resolution as well as response serialisation.

![RequestResponseBodyMethodProcessor resolving RequestBody parameters and handling the response the same way](../images/spring-boot-microservices-a-to-z-requestbody/1787213177060-257253877.png)

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3.

---

## 8. Basic Implementation

**java**

```java
@PostMapping("/orders")
public ResponseEntity<Order> createOrder(@RequestBody Order order) { return ResponseEntity.status(HttpStatus.CREATED).body(orderService.create(order));
}
```

---

## 9. Advanced Concepts

**java**

```java
@PostMapping("/orders/bulk")
public List<Order> createMany(@RequestBody List<Order> orders) { }
```

RequestBody handles a generic collection type just as easily as a single object when the incoming payload is a JSON array.

---

## 10. Practical / Real-World Usage

![Valid RequestBody OrderRequest deserializing and validating together to reject a bad payload early](../images/spring-boot-microservices-a-to-z-requestbody/1787213177117-565897463.png)

Combining Valid with RequestBody exactly as shown here is the standard pattern for nearly every creation and update endpoint written throughout the rest of this course.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| HttpMessageNotReadableException | The body is missing entirely or its JSON is malformed |
| MethodArgumentNotValidException | Valid was combined with RequestBody and a constraint failed |
| Extra fields in the payload silently ignored | Default Jackson behaviour ignores unknown properties unless configured otherwise |
| Field always null after deserialization | The JSON key does not match the target field name or its Jackson mapping |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc requests can attach a JSON body directly to exercise both successful deserialization and a deliberately invalid payload.

### 12.2 Performance

Deserialization cost scales with payload size which is exactly why the maximum request size limit covered in the previous topic matters.

### 12.3 Security

Deserialising directly into a strict typed class rather than a generic Map or Object avoids a whole category of deserialization based attacks that looser typing can expose.

---

## 13. Best Practices

- Always combine RequestBody with Valid on any endpoint accepting meaningful data
- Deserialise into a strict typed class rather than a generic Map whenever possible
- Keep the target class shaped around exactly what the endpoint needs as the upcoming DTO topics in this module cover
- Handle HttpMessageNotReadableException gracefully rather than letting a malformed payload produce an unclear error

### Key Takeaway

1. RequestBody deserialises the entire request body into a Java object
2. It pairs naturally with Valid for combined deserialization and validation
3. RequestResponseBodyMethodProcessor handles both RequestBody parameters and response serialisation
4. Generic types like List work just as well as a single object with RequestBody

