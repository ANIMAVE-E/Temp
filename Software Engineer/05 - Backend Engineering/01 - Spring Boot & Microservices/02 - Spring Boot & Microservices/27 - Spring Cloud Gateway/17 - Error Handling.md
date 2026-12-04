# Error Handling

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-error-handling-m27

*Error handling at the gateway covers what callers see on failure so a consistent error format replaces raw internal stack traces regardless of which downstream service failed.*

![Logging covered recording what happened to every request while error handling at the gateway covers what callers see on failure since a consistent error format replaces raw internal stack traces](../images/spring-boot-microservices-a-to-z-error-handling-m27/1788181718531-449581599.png)

---

## 1. What is Error Handling at the Gateway?

A global error handler catches failures from any route.

A structured error body replaces raw exception details.

Appropriate status codes reflect what went wrong.

> 💡 **Definition**
> 
> Error handling at the gateway is a centralized mechanism that catches failures from any route and returns a structured error body with an appropriate status code instead of leaking raw internal exception details.

---

## 2. Why Error Handling at the Gateway Matters

Letting raw internal exception details leak through to clients exposes implementation details and confuses every calling client.

Translating failures into a consistent error contract instead gives every client one predictable format to handle uniformly.

### What Centralized Error Handling Provides

- One consistent error format regardless of which service failed
- Protection against leaking internal implementation details
- Simpler client code since error handling stays predictable
- A single place to fix error formatting rather than many services

---

## 3. Analogy: A Receptionist Explaining A Delay

Picture a receptionist explaining a delay instead of staying silent where visitors get a clear polite explanation rather than confusion and no one is left guessing why something went wrong behind the scenes.

> 💡 **Analogy**
> 
> A receptionist explaining a delay instead of staying silent gives visitors a clear polite explanation rather than confusion. No one is left guessing why something went wrong behind the scenes since the explanation is always consistent. Gateway error handling gives callers that exact same clarity when something fails.

![A receptionist explaining a delay instead of staying silent where visitors get a clear polite explanation rather than confusion and no one is left guessing why something went wrong behind the scenes](../images/spring-boot-microservices-a-to-z-error-handling-m27/1788181719154-848793240.png)

---

## 4. Core Concepts

A few core ideas define exactly how gateway error handling behaves.

### 4.1 A Global Error Handler

A global error handler catches failures from any route.

### 4.2 A Structured Error Body

A structured error body replaces raw exception details.

### 4.3 Appropriate Status Codes

Appropriate status codes reflect what went wrong.

![Core gateway error handling ideas including a global error handler catches failures from any route a structured error body replaces raw exception details and appropriate status codes reflect what went wrong](../images/spring-boot-microservices-a-to-z-error-handling-m27/1788181719755-463867886.png)

---

## 5. How It Works

Any downstream failure is intercepted and reshaped before it ever reaches the client.

1. A downstream service fails or becomes unreachable
2. The gateway's error handler intercepts that failure
3. It builds a structured error response with an appropriate status
4. The client receives a consistent predictable error format

![Downstream service failing or becoming unreachable the gateway's error handler intercepting that failure it building a structured error response with an appropriate status and the client receiving a consistent predictable error format](../images/spring-boot-microservices-a-to-z-error-handling-m27/1788181720372-368116730.png)

---

## 6. Architecture & Components

Gateway error handling wraps every downstream call with a consistent failure translation layer.

- A global exception handler implementing ErrorWebExceptionHandler
- A structured error body format shared across every route
- Mapping logic converting internal exceptions to appropriate status codes
- Fallback handling for unreachable or timed out destinations

| Error Exposure | Tradeoff |
|---|---|
| Letting raw internal exception details leak through to clients | Exposes implementation details and confuses every calling client |
| Translating failures into a consistent error contract instead | Gives every client one predictable format to handle uniformly |

---

## 7. Setup & Configuration

Disabling detailed error output at the framework level is the first step toward a controlled error response.

**yaml**

```yaml
server: error: include-message: never include-stacktrace: never
```

This exact configuration prevents raw internal messages and stack traces from ever reaching a client response.

---

## 8. Basic Implementation

A custom error attributes bean shapes every gateway error into a consistent structured format.

**java**

```java
@Component
public class GatewayErrorAttributes extends DefaultErrorAttributes { public Map<String, Object> getErrorAttributes(ServerRequest request, ErrorAttributeOptions options) { Map<String, Object> attributes = new java.util.LinkedHashMap<>(); attributes.put("status", 502); attributes.put("error", "Bad Gateway"); attributes.put("message", "The requested service is temporarily unavailable"); return attributes; }
}
```

This exact bean replaces default error output with a consistent structured body across every route.

---

## 9. Advanced Concepts

Choosing leaked internal errors versus a consistent error contract dramatically affects both security and client experience.

### 9.1 Leaked Internal Errors

Letting raw internal exception details leak through to clients exposes implementation details and confuses every calling client.

### 9.2 A Consistent Error Contract

Translating failures into a consistent error contract instead gives every client one predictable format to handle uniformly.

![Letting raw internal exception details leak through to clients exposing implementation details and confusing every calling client compared to translating failures into a consistent error contract instead giving every client one predictable format to handle uniformly](../images/spring-boot-microservices-a-to-z-error-handling-m27/1788181721012-276894263.png)

---

## 10. Practical / Real-World Usage

A payment service crash during checkout shows exactly how gateway error handling protects the customer experience.

- The payment service crashes during a customer checkout
- The gateway returns a consistent json error instead of a raw stack trace
- The mobile app shows a friendly retry message to the customer
- No internal implementation detail was ever exposed to the client

![Payment service crashing during a customer checkout with the gateway returning a consistent json error instead of a raw stack trace so the mobile app shows a friendly retry message to the customer](../images/spring-boot-microservices-a-to-z-error-handling-m27/1788181721692-356756719.png)

---

## 11. Error Handling & Troubleshooting

Most gateway error handling issues trace back to inconsistent status mapping or an unhandled edge case.

| Problem | Likely Cause | Fix |
|---|---|---|
| Clients receive raw stack traces occasionally | An exception type was not covered by the error handler mapping | Add explicit mapping for every exception type that can occur |
| Error responses use inconsistent status codes | Status mapping logic differs across routes or filters | Centralize status mapping in one shared error handler |
| A timeout produces a confusing generic error | Timeout specific handling was never implemented separately | Add distinct handling for timeout failures with a clear message |
| Error responses accidentally include sensitive data | Error attributes were not filtered before being returned | Strip sensitive fields from every error response body |

> **Note**
> 
> Gateway error handling only protects clients and internals when every possible failure path is mapped to the consistent error contract rather than falling through to default framework behavior.

---

## 12. Testing Performance & Security

### Testing

Verify every failure scenario including timeouts and unreachable services produces the expected structured error response.

### Performance

Error handling logic runs only on the failure path so it adds no overhead to successful requests.

### Security

Structured error responses are a critical defense against leaking internal implementation details to external clients.

---

## 13. Best Practices

- Disable detailed stack trace output at the framework level
- Centralize error status mapping in one shared handler
- Cover every realistic failure type including timeouts explicitly
- Strip sensitive fields from every error response body
- Test error paths as thoroughly as successful request paths

### Key Takeaway

1. Gateway error handling replaces raw failures with a consistent structured contract
2. It protects internal implementation details from leaking to external clients
3. Appropriate status codes give clients a predictable way to react
4. It works alongside logging to give operators full visibility into failures

