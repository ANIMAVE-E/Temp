# Error Response Documentation

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-error-response-documentation

*Error response documentation standardizes and describes the exact shape of every failure an API can return so clients can handle errors programmatically instead of parsing free text.*

![A global exception handler producing a standard error shape documented once in components and referenced by every endpoint](../images/spring-boot-microservices-a-to-z-error-response-documentation/1788501687857-844678507.png)

---

## 1. What is Error Response Documentation?

Error response documentation describes the consistent shape an API uses for every failure response regardless of which endpoint produced it.

It typically documents a single shared error schema referenced across the entire API instead of one bespoke shape per endpoint.

This documentation is what lets a client branch its logic on a stable error code rather than fragile message text.

> 💡 **Definition**
> 
> Error response documentation describes the standardized shape an API's failures take including fields like an error code a human readable message and a timestamp. It is usually backed by one GlobalExceptionHandler producing a consistent shape and one shared schema referenced across every endpoint. This consistency is what allows clients to handle errors programmatically.

---

## 2. Why Error Response Documentation Matters

An API where every endpoint returns a differently shaped error forces clients to write custom handling per endpoint.

A documented consistent error shape lets a client write one generic error handler that works everywhere.

### What Standardized Error Documentation Enables

- One generic client side error handler instead of one per endpoint
- Programmatic branching on a stable error code rather than parsing message text
- Consistent user facing error messages mapped from a documented code catalog
- Faster debugging since every failure carries the same recognizable structure

---

## 3. Analogy: The Hospital Intake Form

A hospital intake form uses the same fields for every patient. Any nurse reads it the same way for fast consistent triage.

> 💡 **Analogy**
> 
> A hospital does not use a different intake form for every patient. The same standard fields appear every time letting any nurse triage quickly without relearning a new format. A standardized error response works the same way for a client application. The same fields appear in every failure letting the client handle it quickly without special casing.

![A hospital intake form using the same standard fields for every patient letting any nurse read it the same way for fast triage](../images/spring-boot-microservices-a-to-z-error-response-documentation/1788501688871-827126130.png)

---

## 4. Core Concepts

A well documented error response separates machine readable and human readable information clearly.

### 4.1 Machine Readable Error Code

A stable error code lets client code branch on exact failure type without depending on message wording that might change.

### 4.2 Human Readable Message And Timestamp

A message field gives a readable explanation while a timestamp helps correlate the error with logs during debugging.

![Standard error fields covering a machine readable error code a human readable message and a timestamp all supporting programmatic handling by the client](../images/spring-boot-microservices-a-to-z-error-response-documentation/1788501689721-843958596.png)

---

## 5. How It Works

One centralized exception handler is what makes a consistent documented error shape possible.

1. An exception is thrown somewhere inside a service method
2. A GlobalExceptionHandler annotated with ControllerAdvice catches it
3. A standard ErrorResponse object is built with the same fields every time
4. That same schema is referenced in every endpoint's documented ApiResponses

![An exception thrown in a service caught by a GlobalExceptionHandler building a standard ErrorResponse referenced in every endpoint's documentation](../images/spring-boot-microservices-a-to-z-error-response-documentation/1788501690954-694639412.png)

---

## 6. Architecture & Components

A documented error response relies on both a real centralized handler and a shared schema definition.

- A GlobalExceptionHandler producing the same error shape from every exception type
- One shared ErrorResponse or ProblemDetail schema defined once in components
- ApiResponses entries on every endpoint referencing that shared schema
- A documented catalog mapping each error code to its meaning

| Field | Purpose |
|---|---|
| errorCode | Stable machine readable identifier for the failure type |
| message | Human readable explanation of what went wrong |
| timestamp | When the failure occurred for correlating with logs |

---

## 7. Setup & Configuration

A shared error schema is defined once and referenced across the API through the OpenAPI bean or per endpoint annotations.

**java**

```java
@Schema(description = "Standard error response returned by every endpoint on failure")
public class ErrorResponse {

    @Schema(description = "Stable machine readable error code", example = "ORDER_NOT_FOUND")
    private String errorCode;

    @Schema(description = "Human readable explanation", example = "Order with id 1024 was not found")
    private String message;

    @Schema(description = "Timestamp when the error occurred")
    private Instant timestamp;
}
```

This one schema now documents every error response consistently once referenced across endpoints.

---

## 8. Basic Implementation

The GlobalExceptionHandler produces this exact shape for every handled exception type.

**java**

```java
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(OrderNotFoundException.class)
    public ResponseEntity<ErrorResponse> handleNotFound(OrderNotFoundException ex) {
        ErrorResponse error = new ErrorResponse("ORDER_NOT_FOUND", ex.getMessage(), Instant.now());
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(error);
    }
}
```

Every endpoint's documentation then references this same ErrorResponse schema for its error status codes.

**java**

```java
@ApiResponse(responseCode = "404", description = "Order not found", content = @Content(schema = @Schema(implementation = ErrorResponse.class)))
```

---

## 9. Advanced Concepts

A well known standard exists for structuring error responses in an interoperable way.

### 9.1 RFC 7807 Problem Detail

Spring's built in ProblemDetail class follows the RFC 7807 standard with fields like type title and detail letting error responses interoperate cleanly with tooling built against that standard.

### 9.2 A Documented Error Code Catalog

A separate reference table listing every possible error code and its meaning gives client teams a complete picture beyond what any single endpoint's documentation shows.

![An RFC 7807 problem detail with type title and detail fields producing an interoperable error shape across different clients](../images/spring-boot-microservices-a-to-z-error-response-documentation/1788501691812-70991455.png)

---

## 10. Practical / Real-World Usage

A client team building error handling UI shows a documented error catalog turning raw codes into a polished user experience.

- The client team reads the documented catalog of every possible error code
- They map ORDER_NOT_FOUND and similar codes to friendly user facing messages
- Their error handling UI works consistently across every endpoint in the API
- Users see a polished experience on failure rather than a raw technical message

![A client team reading a documented error code catalog mapping codes to friendly messages resulting in a polished user experience on failure](../images/spring-boot-microservices-a-to-z-error-response-documentation/1788501692591-294469584.png)

---

## 11. Error Handling & Troubleshooting

Error documentation problems usually mean the real handler output has drifted from what is documented.

| Problem | Likely Cause | Fix |
|---|---|---|
| Real error responses do not match the documented schema | The GlobalExceptionHandler was changed without updating the schema | Keep the ErrorResponse schema and handler implementation synchronized |
| Different endpoints return inconsistent error shapes | Some exceptions are not routed through the centralized handler | Route every exception type through the shared GlobalExceptionHandler |
| Client cannot find documentation for a specific error code | The error code catalog is missing that code | Add every new error code to the documented catalog when introduced |
| Sensitive internal details leak into error messages | Raw exception messages are exposed directly instead of a sanitized message | Return a sanitized message and log the raw detail separately |

> **Note**
> 
> The value of a documented error shape comes entirely from consistency. One endpoint that bypasses the shared schema undermines the benefit for every client relying on it.

---

## 12. Testing Performance & Security

### Testing

Assert that every endpoint's error responses match the documented ErrorResponse schema through contract tests.

### Performance

Error response documentation adds no runtime cost since the shape itself is already produced by the exception handler regardless of documentation.

### Security

Never document or return raw stack traces or internal exception messages in a response exposed to external consumers.

---

## 13. Best Practices

- Route every exception through one centralized handler producing a consistent shape
- Define one shared error schema and reference it across every endpoint
- Maintain a documented catalog mapping every error code to its meaning
- Sanitize error messages before they reach an external facing response
- Consider RFC 7807 Problem Detail for interoperability with standard tooling

### Key Takeaway

1. Error response documentation standardizes and describes the shape of every API failure
2. A centralized exception handler and one shared schema make that consistency possible
3. A documented error code catalog lets clients handle failures programmatically
4. Keeping documentation synchronized with real handler output preserves its value

