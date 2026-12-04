# Error Response Structure

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-error-response-structure

*Error Response Structure is the fixed shape every error from an API returns so a client can parse and handle failures the same way no matter what went wrong.*

![status message timestamp and path forming a consistent shape across every error](../images/spring-boot-microservices-a-to-z-error-response-structure/1787257552009-392299007.png)

---

## 1. What is Error Response Structure?

Error Response Structure is the agreed shape of the JSON body every error handler returns instead of each exception producing a differently structured response.

It is typically represented by one shared ErrorResponse DTO reused by every ExceptionHandler method inside a global exception handler class.

A consistent structure means a client can write one piece of error handling logic that works for every endpoint rather than special casing each one.

> 💡 **Definition**
> 
> Error Response Structure is the fixed consistent JSON shape used to represent every error response returned by an API.

---

## 2. Why Error Response Structure Matters

Without a consistent structure every endpoint might format its errors slightly differently forcing client developers to write custom parsing logic per endpoint.

### What a consistent Error Response Structure gives you

- One parsing strategy that works across the entire API
- Predictable fields clients can always rely on being present
- Easier debugging since every error carries the same core information
- A clear contract documented once instead of per endpoint
- Room to extend with extra fields like field level validation details

---

## 3. Analogy: The Standard Incident Report

Think of Error Response Structure like a standardized incident report form used across an entire company. Every department fills in the same fields no matter what the incident was.

> 💡 **Analogy**
> 
> Anyone reading the report knows exactly where to look for the date the description and the severity just like a client knows exactly where to look in an error response.

![Standard incident report using the same fields every time across every department](../images/spring-boot-microservices-a-to-z-error-response-structure/1787257552573-605270129.png)

---

## 4. Core Concepts

A well designed error response usually includes a small consistent set of fields.

- status carrying the numeric HTTP status code
- message describing what went wrong in plain readable terms
- timestamp recording exactly when the error occurred
- path identifying which endpoint produced the error

![status and message timestamp and path with an optional field errors list](../images/spring-boot-microservices-a-to-z-error-response-structure/1787257552672-674740949.png)

---

## 5. How It Works

When an exception is caught by a handler its details are mapped into the fields of the shared ErrorResponse object.

That object is then returned from the handler method and serialized as JSON by Jackson exactly like any other response body.

![Exception caught mapped into ErrorResponse fields and serialized as JSON](../images/spring-boot-microservices-a-to-z-error-response-structure/1787257552754-231585032.png)

---

## 6. Architecture & Components

The ErrorResponse DTO sits at the center of the whole error handling strategy shared by every handler method in the application.

- A single ErrorResponse DTO used across every handler
- Common fields for status message timestamp and path
- An optional nested list for field level validation errors
- Every ExceptionHandler method building and returning this same type

---

## 7. Setup & Configuration

No extra dependency is needed since the ErrorResponse is just a plain DTO serialized automatically by the web starter's Jackson support.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A simple shared ErrorResponse DTO used across handlers.

**java**

```java
public class ErrorResponse { private int status; private String message; private LocalDateTime timestamp; private String path; public ErrorResponse(int status, String message, String path) { this.status = status; this.message = message; this.timestamp = LocalDateTime.now(); this.path = path; } // getters
}
```

---

## 9. Advanced Concepts

Validation failures need more than one message. A nested field errors list naming each invalid field alongside its specific message gives the client everything needed to fix the request.

Some teams also add a stable error code field separate from the human readable message letting client applications branch on the code without parsing free text.

![Validation failure producing a nested field errors list with each field named individually](../images/spring-boot-microservices-a-to-z-error-response-structure/1787257552838-138767207.png)

---

## 10. Practical / Real-World Usage

A 404 not found response and a 400 validation failure both using the exact same ErrorResponse shape is the standard real world expectation for a well built API.

![404 response and 400 validation response sharing the same ErrorResponse shape](../images/spring-boot-microservices-a-to-z-error-response-structure/1787257552955-752350789.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Different endpoints return different shapes | Some handlers build a plain string instead of the shared DTO | Ensure every handler returns the same ErrorResponse type |
| Validation errors lack per field detail | No nested field errors list included in the response | Add a nested list naming each invalid field and its message |
| Timestamp missing or inconsistent format | Timestamp set manually instead of inside the DTO constructor | Set the timestamp automatically inside the ErrorResponse constructor |
| Clients cannot branch on error type reliably | Only a free text message returned with no stable code | Add a stable error code field alongside the human readable message |

> **Note**
> 
> Document the ErrorResponse shape once in the API documentation. Every client integration then relies on that single documented contract.

---

## 12. Testing, Performance & Security

### Testing

Test that every handler across the application returns the exact same ErrorResponse fields regardless of which exception triggered it.

### Performance

Building and serializing a small ErrorResponse DTO has negligible cost compared to whatever failure triggered the error.

### Security

Keep the message field sanitized. Detailed exception internals belong in server side logs and never inside the ErrorResponse sent to the client.

---

## 13. Best Practices

- Use one shared ErrorResponse DTO across the entire application
- Include status message timestamp and path as a baseline
- Add a nested field errors list specifically for validation failures
- Document the structure once as part of the API contract
- Never let raw exception details leak into the message field

### Key Takeaway

1. Error Response Structure is the shared JSON shape for every API error
2. It typically includes status message timestamp and path
3. Validation errors extend it with a nested field level errors list
4. Consistency here is what makes an API predictable to integrate with

