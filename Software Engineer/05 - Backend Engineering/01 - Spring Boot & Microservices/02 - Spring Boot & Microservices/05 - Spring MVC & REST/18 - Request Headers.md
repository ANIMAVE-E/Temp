# Request Headers

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-request-headers

*Path variables and query parameters both covered pieces of information carried inside a URL. This topic covers a third channel entirely where information rides alongside a request without ever touching the URL or the body at all.*

![An Authorization header carrying a bearer token as metadata about the request](../images/spring-boot-microservices-a-to-z-request-headers/1787212740596-80664937.png)

---

## 1. What are Request Headers?

Request headers are key value pairs sent alongside an HTTP request that carry metadata about the request itself such as authentication content type and client information rather than the actual data being submitted.

> 💡 **Definition**
> 
> A request header is a key value pair transmitted separately from the request body that describes something about the request itself such as who is making it what format the body is in or what response format the caller expects back.

---

## 2. Why Do We Need Them?

Some information describes the request rather than being part of what the request is asking for. Mixing that metadata into the URL or body would blur a distinction worth keeping clean.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: An Envelope Versus Its Letter**
> 
> An envelope carries the sender's address and the postage stamp on the outside without anyone needing to open it. The actual letter inside stays completely separate from that outer information. Request headers are that envelope. They describe the request from the outside while the actual request body stays a completely separate concern carried inside.

![An envelope carrying sender address and postage on the outside while the letter stays unopened inside](../images/spring-boot-microservices-a-to-z-request-headers/1787212740868-843908529.png)

---

## 4. Core Concepts

Standard headers like Authorization Content-Type and Accept follow a well known HTTP specification while custom headers let an application define its own metadata beyond what the standard covers.

![Standard headers like Authorization Content-Type and Accept alongside custom X-prefixed or app specific headers](../images/spring-boot-microservices-a-to-z-request-headers/1787212740923-547306806.png)

---

## 5. How It Works

Headers travel alongside the request body as a distinct block a server parses separately from the body itself well before it ever reaches application code.

![A request sending headers alongside the body with the server parsing headers separately](../images/spring-boot-microservices-a-to-z-request-headers/1787212741021-302952063.png)

---

## 6. Architecture & Components

HttpServletRequest exposes getHeader letting any registered header be read directly which the next topic builds a cleaner annotation based binding on top of.

![HttpServletRequest getHeader making any registered header readable](../images/spring-boot-microservices-a-to-z-request-headers/1787212741082-12222738.png)

---

## 7. Setup & Configuration

No extra setup is required. Headers are always available on every incoming request without any additional configuration.

---

## 8. Basic Implementation

**text**

```text
GET /orders
Authorization: Bearer abc123
Accept: application/json
```

---

## 9. Advanced Concepts

Custom headers conventionally use an application specific prefix to clearly separate them from standard HTTP headers and avoid any future collision with a header the specification later standardises.

---

## 10. Practical / Real-World Usage

![An Authorization header verifying identity before the request body is ever read](../images/spring-boot-microservices-a-to-z-request-headers/1787212741147-60292394.png)

Authentication tokens correlation identifiers and API versioning signals are all common real world uses of request headers that this module covers in more depth in the topics that follow.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| Authorization header seemingly ignored | A proxy or gateway stripped the header before it ever reached the application |
| Header value has unexpected casing | HTTP header names are case insensitive and should never be compared with exact casing |
| Custom header missing entirely | A CORS configuration never exposed that header to the calling client |
| Content negotiation fails despite a correct Accept header | No matching HttpMessageConverter exists for that requested format |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc requests can attach any header directly to verify an endpoint reacts correctly to its presence or absence.

### 12.2 Performance

Reading a header costs nothing measurable since headers are already parsed by the time application code ever runs.

### 12.3 Security

The Authorization header specifically deserves careful handling since it commonly carries a credential that should never be logged or exposed in an error message.

---

## 13. Best Practices

- Treat header names as case insensitive rather than relying on exact casing
- Prefix any custom header clearly to avoid future collision with a standardised one
- Never log a header carrying a credential such as Authorization
- Reserve headers for request metadata rather than data that belongs in the body or query string

### Key Takeaway

1. Request headers carry metadata about a request separately from its body
2. Standard headers follow the HTTP specification while custom headers are application defined
3. Headers are parsed before application code runs and can be read through HttpServletRequest
4. Authorization and similar credential carrying headers deserve careful handling

