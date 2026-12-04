# Request Body

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-request-body

*Path variables query parameters and headers all covered metadata riding alongside a request. This topic finally covers the actual payload itself which is what a PostMapping or PutMapping method is there to receive.*

![A JSON payload as the request body deserialised into a Java object](../images/spring-boot-microservices-a-to-z-request-body/1787213046389-296648430.png)

---

## 1. What is a Request Body?

A request body is the actual payload of data sent with a request as opposed to the metadata carried in the path query string or headers.

> 💡 **Definition**
> 
> A request body is the raw data payload transmitted with an HTTP request most commonly formatted as JSON in a modern REST API and distinct from the metadata carried in the URL or headers.

---

## 2. Why Do We Need It?

Path variables and query parameters are both fine for small pieces of information but a genuine creation or update operation usually needs to carry a whole structured object which a body handles naturally.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Shipping Label Versus The Box Contents**
> 
> A shipping label carries the sender the destination and the weight printed on the outside. None of that tells you what is inside the box. The headers path and query string covered earlier in this module are that label. The request body is the box itself carrying the actual items someone ordered.

![A shipping label carrying sender address and weight compared to the box contents carrying the actual items ordered](../images/spring-boot-microservices-a-to-z-request-body/1787213046774-710026199.png)

---

## 4. Core Concepts

The Content-Type header covered earlier in this module signals exactly how a body should be interpreted whether that is JSON XML or a form encoded payload.

![Content-Type signaling body format as JSON XML or form data](../images/spring-boot-microservices-a-to-z-request-body/1787213046829-651803058.png)

---

## 5. How It Works

The raw bytes of a request body get parsed according to whatever format the Content-Type header declares before ever becoming a usable Java object.

![Raw bytes read and parsed according to the declared content type producing a Java object](../images/spring-boot-microservices-a-to-z-request-body/1787213046886-843099090.png)

---

## 6. Architecture & Components

HttpMessageConverter is the component responsible for reading a request body and producing a typed Java object which the next topic builds a clean annotation on top of.

![HttpMessageConverter reading the raw body and producing a typed object](../images/spring-boot-microservices-a-to-z-request-body/1787213046937-48445760.png)

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3 which includes JSON support by default.

---

## 8. Basic Implementation

**text**

```text
POST /orders
Content-Type: application/json { "sku": "ABC123", "quantity": 2
}
```

---

## 9. Advanced Concepts

A body can be streamed rather than fully buffered for large payloads which avoids holding an entire large upload in memory at once though this remains uncommon for typical REST API payloads.

---

## 10. Practical / Real-World Usage

![A POST request carrying a JSON body with sku and quantity creating a new order](../images/spring-boot-microservices-a-to-z-request-body/1787213046990-200526823.png)

Nearly every creation and update endpoint written throughout the rest of this module relies on a JSON request body exactly like this example.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 400 Bad Request on a valid looking payload | The body shape does not match what the endpoint expects |
| 415 Unsupported Media Type | The Content-Type header does not match any registered HttpMessageConverter |
| Empty body causes an unexpected error | No body was sent at all for an endpoint that requires one |
| Large payload times out or fails | The body exceeds a configured maximum size limit |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc requests can attach a JSON body directly to exercise the exact same parsing path a real client request would trigger.

### 12.2 Performance

A configured maximum request size protects an application from an unreasonably large payload consuming excessive memory or bandwidth.

### 12.3 Security

Every field in a request body needs the same validation discipline covered in the earlier Validated topic since it is direct untrusted client input.

---

## 13. Best Practices

- Validate every field of an incoming request body rather than trusting it blindly
- Configure a sensible maximum request size for any endpoint accepting a body
- Match the Content-Type header to the format the body contains
- Keep a request body shaped around exactly what the endpoint needs rather than an entire internal entity

### Key Takeaway

1. A request body carries the actual payload as opposed to path query or header metadata
2. Content-Type signals exactly how the body should be interpreted
3. HttpMessageConverter is what turns raw bytes into a typed Java object
4. Every field in a request body deserves the same validation as any other untrusted input

