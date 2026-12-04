# Error Handling Between Services

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-error-handling-between-services

*Error handling between services focuses on translating the actual error beyond what failure handling covered as timeouts circuit breakers and fallbacks since a downstream error must become something the caller can act on.*

![Failure handling covered timeouts circuit breakers and fallbacks with error handling between services focusing on translating the actual error since a downstream error must become something the caller can act on](../images/spring-boot-microservices-a-to-z-error-handling-between-services/1788171417718-704041083.png)

---

## 1. What is Error Handling Between Services?

A raw HTTP status code alone rarely explains the actual problem.

Custom exceptions translate a downstream failure into domain meaning.

The calling service decides how to respond based on that meaning.

> 💡 **Definition**
> 
> Error handling between services is the practice of translating a raw downstream error such as an HTTP status code into a meaningful domain specific exception a calling service can respond to deliberately.

---

## 2. Why Error Handling Between Services Matters

A raw exception leaking directly from a downstream call gives calling code little to act on and can leak internal details.

Translating into a domain specific exception lets calling code respond deliberately with meaningful business logic.

### What Error Translation Provides

- Meaningful domain specific exception types for calling code
- Protection against leaking internal implementation details
- Consistent error handling patterns across every downstream dependency
- Clear customer facing messages derived from the translated exception

---

## 3. Analogy: A Translator Converting A Technical Report

Picture a translator converting a technical report into plain language where the original detail is preserved but reframed for the audience and the reader understands exactly what went wrong and what to do next.

> 💡 **Analogy**
> 
> A translator converting a technical report into plain language preserves the original detail but reframes it for the audience. The reader understands exactly what went wrong and what to do next without needing the raw technical source. Error translation between services plays that exact same clarifying role.

![A translator converting a technical report into plain language with the original detail preserved but reframed for the audience and the reader understanding exactly what went wrong and what to do next](../images/spring-boot-microservices-a-to-z-error-handling-between-services/1788171418410-748025210.png)

---

## 4. Core Concepts

A few core ideas define exactly how error handling between services should be designed.

### 4.1 Raw Status Codes Lack Meaning

A raw HTTP status code alone rarely explains the actual problem.

### 4.2 Custom Exceptions Translate Meaning

Custom exceptions translate a downstream failure into domain meaning.

### 4.3 Calling Service Decides The Response

The calling service decides how to respond based on that meaning.

![Core cross service error handling ideas including a raw http status code alone rarely explains the actual problem custom exceptions translate a downstream failure into domain meaning and the calling service decides how to respond based on that meaning](../images/spring-boot-microservices-a-to-z-error-handling-between-services/1788171419093-439938841.png)

---

## 5. How It Works

An error decoder intercepts the raw response and maps it into a domain specific exception locally.

1. A downstream call returns an error status or throws an exception
2. An error decoder or status handler intercepts that response
3. It is mapped into a domain specific exception type locally
4. Calling code catches that exception and responds appropriately

![Downstream call returning an error status or throwing an exception with an error decoder or status handler intercepting that response it mapped into a domain specific exception type locally and calling code catching that exception and responding appropriately](../images/spring-boot-microservices-a-to-z-error-handling-between-services/1788171419800-210467217.png)

---

## 6. Architecture & Components

Error translation plugs directly into the client configuration layer from earlier in this module.

- Feign ErrorDecoder as the pluggable translation hook
- RestClient onStatus handler as an alternative translation mechanism
- Domain specific exception types as the translated output
- A global exception handler mapping translated exceptions into responses

| Error Handling Approach | Tradeoff |
|---|---|
| Letting a raw HTTP exception propagate unchanged | Is the default but leaks internal details and gives callers little to act on |
| Translating into domain exceptions instead | Gives callers a meaningful type they can handle deliberately |

---

## 7. Setup & Configuration

A custom ErrorDecoder translates a Feign client's raw error into a domain exception.

**java**

```java
@Bean
public ErrorDecoder inventoryErrorDecoder() { return (methodKey, response) -> { if (response.status() == 404) { return new ProductNotFoundException("Product could not be found"); } return new RuntimeException("Inventory service call failed"); };
}
```

This exact decoder translates a raw 404 response into a meaningful ProductNotFoundException.

---

## 8. Basic Implementation

Calling code catches the translated exception and responds with domain appropriate logic.

**java**

```java
public void placeOrder(CreateOrderRequest request) { try { inventoryClient.reserveStock(request.getProductId()); } catch (ProductNotFoundException e) { throw new OrderRejectedException("Cannot order an unknown product"); }
}
```

This exact method catches ProductNotFoundException and translates it further into an order specific exception.

---

## 9. Advanced Concepts

Choosing to let raw exceptions propagate versus translating them dramatically affects how actionable an error is.

### 9.1 Letting Raw Exceptions Propagate

Letting a raw HTTP exception propagate unchanged is the default but leaks internal details and gives callers little to act on.

### 9.2 Translating Into Domain Exceptions

Translating into domain exceptions instead gives callers a meaningful type they can handle deliberately.

![Letting a raw http exception propagate unchanged being the default but leaking internal details and giving callers little to act on compared to translating into domain exceptions instead giving callers a meaningful type they can handle deliberately](../images/spring-boot-microservices-a-to-z-error-handling-between-services/1788171420494-79793253.png)

---

## 10. Practical / Real-World Usage

Inventory service returning a 404 for an unknown product shows exactly why error translation improves clarity.

- Inventory service returns a 404 for an unknown product
- Order service translates that into a ProductNotFoundException
- The checkout flow responds with a clear customer facing message
- No raw internal status code ever reaches the actual customer

![Inventory service returning a four oh four for an unknown product with order service translating that into a product not found exception so the checkout flow responds with a clear customer facing message](../images/spring-boot-microservices-a-to-z-error-handling-between-services/1788171421111-739679529.png)

---

## 11. Error Handling & Troubleshooting

Most cross service error handling related issues trace back to missing error translation.

| Problem | Likely Cause | Fix |
|---|---|---|
| A raw internal exception reaches an end user | No error decoder translated the downstream failure | Add explicit error translation for every downstream client |
| Calling code cannot distinguish different failure types | Every downstream error was mapped into the exact same generic exception | Design distinct domain exceptions per meaningful failure category |
| Sensitive internal details leak into an error response | The raw downstream error message was passed through unchanged | Translate into a sanitized domain exception message |
| Error handling logic is duplicated across many call sites | No centralized error decoder was configured for the client | Centralize translation logic in a single ErrorDecoder or status handler |

> **Note**
> 
> Letting a raw downstream exception propagate unchanged is one of the most common ways internal details accidentally leak to end users.

---

## 12. Testing Performance & Security

### Testing

Verify each downstream failure type translates into its expected domain specific exception.

### Performance

Error translation adds negligible overhead while significantly improving error clarity and debuggability.

### Security

Translated exceptions should always be sanitized to avoid leaking internal implementation details to end users.

---

## 13. Best Practices

- Always translate raw downstream errors into domain specific exceptions
- Centralize translation logic in a single error decoder per client
- Design distinct exception types per meaningful failure category
- Sanitize translated exception messages before exposing them
- Handle translated exceptions deliberately rather than letting them propagate unchecked

### Key Takeaway

1. Error handling between services translates raw downstream errors into domain meaning
2. Custom exceptions give calling code something meaningful to act on
3. Centralized error decoders keep translation logic consistent
4. This discipline prevents leaking internal details to end users

