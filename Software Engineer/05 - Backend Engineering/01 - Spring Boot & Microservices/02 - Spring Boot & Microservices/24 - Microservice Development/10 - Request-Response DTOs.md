# Request/Response DTOs

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-requestresponse-dtos

*Request/Response DTOs focuses on designing the pairs themselves beyond the general principle DTOs between services explained since each operation gets its own dedicated request and response shape.*

![Dtos between services explained the general principle with request response dtos focusing on designing the pairs themselves so each operation gets its own dedicated request and response shape](../images/spring-boot-microservices-a-to-z-requestresponse-dtos/1788170962031-959602635.png)

---

## 1. What are Request/Response DTOs?

A request DTO contains only fields the operation needs.

A response DTO is separate from the request DTO even when similar.

Validation annotations live directly on the request DTO's fields.

> 💡 **Definition**
> 
> Request/Response DTOs are the dedicated pair of shapes designed per operation with a request DTO carrying only necessary input and a separate response DTO carrying only what the caller needs back.

---

## 2. Why Request/Response DTOs Matter

Reusing one shape for both directions risks leaking fields meant only for one side into the other.

Separate dedicated shapes keep each direction precisely scoped to its own genuine needs.

### What Dedicated Request/Response DTOs Provide

- Precise scoping per direction of communication
- Validation rules that only apply to actual input fields
- Reduced risk of accidentally leaking response only fields into requests
- Clearer contracts for each specific operation

---

## 3. Analogy: An Order Form Paired With Its Own Receipt

Picture an order form paired with its own dedicated receipt where the form asks for exactly what is needed to place the order and the receipt confirms exactly what was delivered.

> 💡 **Analogy**
> 
> An order form paired with its own dedicated receipt has the form ask for exactly what is needed to place the order. The receipt confirms exactly what was delivered rather than repeating the original form. Request and response DTOs play those exact same distinct roles.

![An order form paired with its own dedicated receipt with the form asking for exactly what is needed to place the order and the receipt confirming exactly what was delivered](../images/spring-boot-microservices-a-to-z-requestresponse-dtos/1788170962662-6155715.png)

---

## 4. Core Concepts

A few core ideas define exactly how request response DTOs should be designed.

### 4.1 Request DTO Scope

A request DTO contains only fields the operation needs.

### 4.2 Response DTO Separation

A response DTO is separate from the request DTO even when similar.

### 4.3 Validation On Request Fields

Validation annotations live directly on the request DTO's fields.

![Core request response dto ideas including request dto contains only fields the operation needs response dto is separate from the request dto even when similar and validation annotations live directly on the request dto fields](../images/spring-boot-microservices-a-to-z-requestresponse-dtos/1788170963279-763706591.png)

---

## 5. How It Works

A dedicated response DTO is built fresh rather than echoing the request's own shape.

1. The caller builds a request DTO containing only necessary input fields
2. It is serialized and sent over the chosen communication style
3. The target service processes it and builds a dedicated response DTO
4. The response DTO is returned containing only what the caller needs back

![Caller building a request dto containing only necessary input fields with it serialized and sent over the chosen communication style target service processing it and building a dedicated response dto and response dto returned containing only what the caller needs back](../images/spring-boot-microservices-a-to-z-requestresponse-dtos/1788170963875-711675579.png)

---

## 6. Architecture & Components

Request response DTOs pair naturally with every communication style from earlier in this module.

- Request DTO class as the input shape
- Response DTO class as the output shape
- Jakarta Bean Validation annotations on request fields
- A mapper translating internal entities into a dedicated response DTO

| DTO Design Approach | Tradeoff |
|---|---|
| Reusing one DTO for both request and response | Seems convenient but fields meant only for responses can leak into request validation |
| Separate request and response DTOs instead | Each shape stays precisely scoped to its own direction |

---

## 7. Setup & Configuration

A request DTO declares validation constraints directly on its own fields.

**java**

```java
public class ReserveStockRequest { @NotBlank private String productId; @Positive private int quantity;
}
```

This exact request DTO declares validation constraints scoped entirely to the fields it needs.

---

## 8. Basic Implementation

A separate response DTO returns only what the caller needs back.

**java**

```java
public class ReserveStockResponse { private String reservationId; private String status;
}
```

This exact response DTO contains entirely different fields than the request DTO scoped to what the caller needs back.

---

## 9. Advanced Concepts

Choosing to reuse one shape versus designing separate DTOs dramatically affects contract clarity.

### 9.1 Reusing One DTO

Reusing one DTO for both request and response seems convenient but fields meant only for responses can leak into request validation.

### 9.2 Separate DTOs

Separate request and response DTOs instead keep each shape precisely scoped to its own direction.

![Reusing one dto for both request and response seeming convenient but fields meant only for responses can leak into request validation compared to separate request and response dtos instead keeping each shape precisely scoped to its own direction](../images/spring-boot-microservices-a-to-z-requestresponse-dtos/1788170964474-402945766.png)

---

## 10. Practical / Real-World Usage

The ReserveStockRequest carrying only productId and quantity shows exactly why precise scoping matters.

- ReserveStockRequest carries only productId and quantity
- ReserveStockResponse returns only the reservationId and status
- Neither side ever sees fields it has no genuine need for
- Each shape can evolve independently as needs change

![Reserve stock request carrying only product id and quantity with reserve stock response returning only the reservation id and status so neither side ever sees fields it has no genuine need for](../images/spring-boot-microservices-a-to-z-requestresponse-dtos/1788170965041-284374189.png)

---

## 11. Error Handling & Troubleshooting

Most request response DTO related issues trace back to a shared shape used for both directions.

| Problem | Likely Cause | Fix |
|---|---|---|
| A response field accidentally becomes required on requests | A single DTO was reused for both request and response | Split into separate request and response DTOs |
| Validation rejects a valid response payload | Request validation annotations were applied to a shared shape used for responses too | Move validation annotations onto a dedicated request only DTO |
| Sensitive internal fields leak into a response | The response DTO mirrored an internal entity too closely | Design the response DTO explicitly around what the caller needs |
| Two teams disagree about a shared DTO's evolving shape | One shared DTO was used across multiple unrelated operations | Give each operation its own dedicated request and response pair |

> **Note**
> 
> Reusing a single DTO across both directions is one of the most common sources of accidental contract ambiguity.

---

## 12. Testing Performance & Security

### Testing

Verify a request DTO's validation rejects invalid input while a response DTO never leaks unintended fields.

### Performance

Lean dedicated DTOs on both sides keep payload sizes minimal improving network efficiency.

### Security

A dedicated response DTO is a key defense against accidentally exposing sensitive internal fields.

---

## 13. Best Practices

- Design a dedicated request DTO and response DTO per operation
- Never reuse one DTO across both directions of communication
- Apply validation annotations only on request DTOs
- Keep response DTOs scoped explicitly to what a caller needs
- Review DTO field additions for accidental cross direction leakage

### Key Takeaway

1. Request DTOs and response DTOs should always be designed separately
2. Each shape stays precisely scoped to its own genuine direction
3. Validation belongs only on request DTOs
4. This discipline prevents accidental field leakage across directions

