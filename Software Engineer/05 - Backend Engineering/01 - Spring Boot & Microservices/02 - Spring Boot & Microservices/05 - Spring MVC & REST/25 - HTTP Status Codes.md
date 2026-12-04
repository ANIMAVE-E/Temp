# HTTP Status Codes

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-http-status-codes

*ResponseEntity showed status codes being set explicitly without ever explaining the full system behind them. This topic covers that system directly since a status code carries real meaning a caller relies on.*

![A response carrying a status code that communicates the outcome of a request](../images/spring-boot-microservices-a-to-z-http-status-codes/1787214218422-640188586.png)

---

## 1. What are HTTP Status Codes?

HTTP status codes are the three digit numbers attached to every response that communicate exactly what happened whether that is success a client mistake or a server failure.

> 💡 **Definition**
> 
> An HTTP status code is a standardised three digit number attached to every response falling into one of five ranges each communicating a distinct category of outcome from success through redirection client error and server error.

---

## 2. Why Do We Need Them?

A client needs a reliable way to distinguish success from failure without parsing the body of every response. A standardised status code gives every client and every piece of tooling that answer instantly.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Traffic Light**
> 
> A traffic light communicates one of a small fixed set of outcomes instantly without anyone needing to read a sign. Green means go. Red means stop. A status code communicates that same kind of instant outcome. A caller does not need to read the entire response to know roughly what happened. The status code alone already says enough.

![A green light meaning success and a red light meaning failure communicated instantly](../images/spring-boot-microservices-a-to-z-http-status-codes/1787214218715-101816803.png)

---

## 4. Core Concepts

- 2xx codes signal success
- 3xx codes signal a redirection the client should follow
- 4xx codes signal a mistake the client made
- 5xx codes signal a failure on the server side

![2xx success 3xx redirection 4xx client error and 5xx server error as the five status code ranges](../images/spring-boot-microservices-a-to-z-http-status-codes/1787214218773-197453564.png)

---

## 5. How It Works

HttpStatus is the enum representing every standard status code and setting one on a ResponseEntity as in an earlier topic writes that exact status directly onto the response.

![The HttpStatus enum being set on a ResponseEntity and written as the response status line](../images/spring-boot-microservices-a-to-z-http-status-codes/1787214218844-126394514.png)

---

## 6. Architecture & Components

ExceptionHandler covered later in this module maps a specific exception type to a specific status code which keeps error responses consistent across an entire API rather than scattered across individual controller methods.

![ExceptionHandler mapping an exception to a status code for a consistent error response](../images/spring-boot-microservices-a-to-z-http-status-codes/1787214218919-746792040.png)

---

## 7. Setup & Configuration

No extra setup is required. HttpStatus is available immediately as part of spring-boot-starter-web covered in Module 3.

---

## 8. Basic Implementation

**java**

```java
@GetMapping("/orders/{id}")
public ResponseEntity<Order> getOrder(@PathVariable Long id) { return orderService.findById(id).map(order -> ResponseEntity.status(HttpStatus.OK).body(order)).orElse(ResponseEntity.status(HttpStatus.NOT_FOUND).build());
}
```

---

## 9. Advanced Concepts

204 No Content and 304 Not Modified both correctly carry no body at all which is intentional rather than an oversight since neither status leaves anything meaningful to return.

---

## 10. Practical / Real-World Usage

![200 OK 201 Created 404 Not Found and 500 Internal Server Error as the most common status codes in practice](../images/spring-boot-microservices-a-to-z-http-status-codes/1787214219057-119725407.png)

These four status codes alone cover the overwhelming majority of responses any typical REST API in this course returns.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| Success response returns 200 when 201 was expected | The creation endpoint never explicitly set HttpStatus.CREATED |
| Every error returns 500 regardless of cause | No ExceptionHandler exists to map specific exceptions to more accurate codes |
| Client misinterprets a 4xx as a server problem | The wrong status range was chosen for what was a client mistake |
| 204 response unexpectedly includes a body | A body was set alongside a status that should never carry one |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc assertions on status codes are usually the very first check in nearly every controller test since the status alone reveals a huge amount about correctness.

### 12.2 Performance

Correctly used 304 Not Modified responses let a client skip re-downloading unchanged data entirely which is a genuine bandwidth and performance win.

### 12.3 Security

Distinguishing 401 Unauthorized from 403 Forbidden correctly matters since the two carry different security meaning about whether identity or permission is the actual problem.

---

## 13. Best Practices

- Choose the most specific status code that accurately describes an outcome rather than defaulting to 200 or 500
- Use ExceptionHandler to keep error status mapping consistent across an entire API
- Never attach a body to a status that conventionally carries none
- Distinguish 401 from 403 correctly since they carry different meaning

### Key Takeaway

1. Status codes fall into five ranges each communicating a distinct category of outcome
2. HttpStatus is the enum representing every standard code available to a ResponseEntity
3. ExceptionHandler keeps error status mapping consistent across an entire API
4. 200 201 404 and 500 alone cover the overwhelming majority of real responses

