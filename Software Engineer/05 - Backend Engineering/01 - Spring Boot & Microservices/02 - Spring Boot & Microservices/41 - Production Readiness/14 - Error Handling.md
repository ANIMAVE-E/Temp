# Error Handling

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-error-handling-m41

*Error handling turns an unexpected exception into a clear consistent response instead of letting a raw stack trace leak out to a caller.*

![An exception being thrown and caught by a global handler that produces a consistent error response](../images/spring-boot-microservices-a-to-z-error-handling-m41/1788694581060-913609484.png)

---

## 1. What is Error Handling?

Every application eventually hits an exception whether from bad input a failed dependency or a bug.

Error handling is the layer that decides what a caller actually sees when that happens.

Spring provides @ControllerAdvice combined with @ExceptionHandler as the standard way to centralize this logic.

Modern Spring Boot applications can also return a standardized ProblemDetail body following RFC 7807.

This connects directly back to the production configuration covered earlier in this module since hiding a raw stack trace from callers is one of its core recommendations.

> 💡 **Definition**
> 
> Error handling is the centralized logic a Spring Boot application uses to translate an exception into a consistent structured response.

---

## 2. Why Error Handling Matters

A raw unhandled exception can leak internal class names and stack traces straight into an API response.

Centralized error handling replaces that leak with a predictable response every client can parse reliably.

### What Error Handling Provides

- A single place to map exceptions to appropriate HTTP status codes
- A consistent response shape every client can rely on
- Protection against leaking internal implementation detail
- A natural place to log failures with enough context for later investigation

---

## 3. Analogy: A Hotel Front Desk Handling Complaints

Think of centralized error handling like a hotel that routes every guest complaint through one trained front desk team.

> 💡 **Analogy**
> 
> A hotel does not let every department handle guest complaints in its own inconsistent way. Housekeeping maintenance and the restaurant all route complaints through one trained front desk team that responds with a calm consistent message and a clear next step. The guest never sees the internal chaos happening behind the scenes. A Spring Boot application handles exceptions the exact same way once a centralized handler intercepts every failure and returns one consistent response.

![A guest complaint being routed through the front desk producing a consistent response](../images/spring-boot-microservices-a-to-z-error-handling-m41/1788694581662-858447815.png)

---

## 4. Core Concepts

A small set of annotations and types make centralized error handling possible.

### 4.1 @ControllerAdvice

This marks a class as a global component that can intercept exceptions thrown from any controller in the application.

### 4.2 @ExceptionHandler

This maps a specific exception type to a method that builds the response returned to the caller.

### 4.3 ProblemDetail

This standard type follows RFC 7807 and provides a consistent shape with fields like title status and detail.

### 4.4 ErrorAttributes

This lower level interface controls what appears in the default whitelabel error response when no specific handler matches.

---

## 5. How It Works

A thrown exception travels up through a defined resolution chain before a response is finally produced.

1. A controller method throws an exception during request processing
2. Spring checks for a matching @ExceptionHandler method on a @ControllerAdvice class
3. If a match exists that method builds and returns the response body and status
4. If no specific match exists a default fallback handler produces a generic error response
5. The response returns to the caller with a consistent structure either way

---

## 6. Architecture & Components

Centralized error handling sits above every individual controller in the request pipeline.

- One or more @ControllerAdvice classes covering the whole application
- Individual @ExceptionHandler methods mapped to specific exception types
- ProblemDetail as the standardized response body format
- A fallback handler covering any exception type without a specific match

| Exception Type | Typical Status | Response Detail |
|---|---|---|
| MethodArgumentNotValidException | 400 | Field level validation failure detail |
| EntityNotFoundException | 404 | A message naming the missing resource |
| Unhandled RuntimeException | 500 | A generic message with no internal detail exposed |

---

## 7. Setup & Configuration

Error response detail can be tuned globally through a few properties in addition to any custom handler.

**yaml**

```yaml
server:
  error:
    include-message: always
    include-binding-errors: always
    include-stacktrace: never
    include-exception: false
```

---

## 8. Basic Implementation

A global handler can map a domain exception directly to a ProblemDetail response.

**java**

```java
@ControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @ExceptionHandler(OrderNotFoundException.class)
    public ProblemDetail handleNotFound(OrderNotFoundException ex) {
        log.warn("Order lookup failed: {}", ex.getMessage());
        ProblemDetail problem = ProblemDetail.forStatus(HttpStatus.NOT_FOUND);
        problem.setTitle("Order Not Found");
        problem.setDetail(ex.getMessage());
        return problem;
    }
}
```

Every controller in the application now returns the same consistent shape whenever this specific exception occurs.

---

## 9. Advanced Concepts

Two refinements matter once error handling needs to scale across a larger application.

### 9.1 Layered Handlers

A broad handler for generic exceptions can coexist with narrower handlers for specific domain exceptions since Spring resolves the most specific match first.

### 9.2 Correlating With Logging

Logging the exception inside the handler using the logging practices covered earlier in this module keeps the full detail available internally while the response to the caller stays intentionally minimal.

---

## 10. Practical / Real-World Usage

An order API returns clean predictable errors across a wide variety of failure scenarios.

- A client sends an order request missing a required field
- Validation fails and the global handler returns a 400 with field level detail
- A different client requests an order id that does not exist
- The global handler returns a 404 with a clear message naming the missing order

---

## 11. Error Handling & Troubleshooting

Error handling itself can fail quietly when a handler is missing or misconfigured.

| Problem | Likely Cause | Fix |
|---|---|---|
| A raw stack trace reaches the client | include-stacktrace was left at its permissive default | Set server.error.include-stacktrace to never |
| A specific exception still returns the generic fallback response | No @ExceptionHandler exists for that exception type | Add a handler method covering that specific exception |
| Validation errors return with no field detail | include-binding-errors is disabled | Enable include-binding-errors for validation heavy endpoints |

> **Note**
> 
> Every unhandled exception should still get logged with full detail internally even while the caller only sees a generic safe message.

---

## 12. Testing Performance & Security

### Testing

Trigger each mapped exception in an integration test and assert on the exact status code and response body shape.

### Performance

Exception handling itself is not a performance concern but excessive exception usage for normal control flow can be since throwing is comparatively expensive.

### Security

Never let an internal exception message describing database schema or infrastructure detail reach an external client.

---

## 13. Best Practices

- Centralize exception handling through @ControllerAdvice rather than duplicating try blocks everywhere
- Prefer ProblemDetail for a consistent standardized response shape
- Always disable stack trace exposure in production
- Log full exception detail internally even when the client response stays minimal
- Map domain specific exceptions to specific meaningful status codes

### Key Takeaway

1. Centralized error handling turns exceptions into consistent predictable responses
2. @ControllerAdvice and @ExceptionHandler are the standard building blocks
3. ProblemDetail provides a standardized response shape following RFC 7807
4. Internal detail should stay in logs while callers receive only safe minimal information

