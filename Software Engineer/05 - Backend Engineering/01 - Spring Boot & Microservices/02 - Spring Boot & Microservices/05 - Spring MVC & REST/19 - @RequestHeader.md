# @RequestHeader

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-requestheader

*Request Headers covered what header metadata is and mentioned HttpServletRequest as the raw way to read one. This topic covers the cleaner annotation based way every controller method in this course uses instead.*

![An Authorization header bound to a method parameter through RequestHeader](../images/spring-boot-microservices-a-to-z-requestheader/1787212894885-838190260.png)

---

## 1. What is @RequestHeader?

RequestHeader is the annotation that binds a named HTTP header value directly onto a controller method parameter with the same required defaultValue and type conversion support already familiar from RequestParam.

> 💡 **Definition**
> 
> RequestHeader is the annotation that extracts a named HTTP header and binds it onto a controller method parameter supporting a required flag a default value and automatic type conversion just like RequestParam does for query parameters.

---

## 2. Why Do We Need It?

Reading a header through raw HttpServletRequest works but scatters string based lookups throughout controller code. RequestHeader keeps that same information declarative right on the method signature.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Reading A Sealed Envelope's Label**
> 
> A mail clerk sorting envelopes never opens each one to identify the sender. Reading the label on the outside is enough to know exactly where it needs to go. RequestHeader works the same way. It reads exactly the header it needs without the controller method ever needing to touch the raw request object directly.

![A sealed envelope read by its label without ever being opened identifying the sender](../images/spring-boot-microservices-a-to-z-requestheader/1787212895178-758400015.png)

---

## 4. Core Concepts

- required controls whether the request fails when the header is missing
- defaultValue supplies a fallback used whenever the header is absent
- name or value names the actual header key when it differs from the parameter name

![RequestHeader carrying required defaultValue and name attributes](../images/spring-boot-microservices-a-to-z-requestheader/1787212895239-725132069.png)

---

## 5. How It Works

RequestHeader extracts the named header value and converts it into the declared parameter type exactly the same way RequestParam does for a query parameter.

![A header extracted by name converted to the target type and bound to the method parameter](../images/spring-boot-microservices-a-to-z-requestheader/1787212895294-92007807.png)

---

## 6. Architecture & Components

RequestHeaderMethodArgumentResolver handles RequestHeader annotated parameters as part of the exact same argument resolution chain PathVariable and RequestParam.

![RequestHeaderMethodArgumentResolver as part of the same resolution chain as PathVariable and RequestParam](../images/spring-boot-microservices-a-to-z-requestheader/1787212895351-899286065.png)

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3.

---

## 8. Basic Implementation

**java**

```java
@GetMapping("/orders")
public List<Order> listOrders(@RequestHeader("Authorization") String auth) { return orderService.findForCaller(auth);
}
```

---

## 9. Advanced Concepts

**java**

```java
@GetMapping("/debug")
public Map<String, String> allHeaders(@RequestHeader HttpHeaders headers) { return headers.toSingleValueMap();
}
```

Binding to HttpHeaders instead of a single named header captures every header attached to the request at once.

![RequestHeader bound to HttpHeaders capturing every header at once without needing to list each one](../images/spring-boot-microservices-a-to-z-requestheader/1787212895412-626653233.png)

---

## 10. Practical / Real-World Usage

Reading the Authorization header to identify a caller is one of the most common uses of RequestHeader across nearly every secured REST endpoint written in a real Spring Boot application.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 400 Bad Request for a missing optional header | required was left at its default true instead of being set false |
| Value is always the default even when the header is sent | A typo in the header name does not match what the client sends |
| Header appears missing despite being sent by the client | A proxy or gateway between client and server stripped it before it arrived |
| HttpHeaders parameter is empty | No headers were attached to that specific request |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc requests can attach a specific header directly to verify a controller method reads and reacts to it correctly.

### 12.2 Performance

Header extraction and conversion costs a negligible amount of work per request just like RequestParam.

### 12.3 Security

A parameter bound from the Authorization header should never end up in a log statement or an error message since it commonly carries a real credential.

---

## 13. Best Practices

- Bind directly to the specific header a method needs rather than the full HttpHeaders object by default
- Never log a parameter bound from a credential carrying header
- Mark a optional header as required false with a sensible default
- Prefer RequestHeader over raw HttpServletRequest access for readable declarative controller code

### Key Takeaway

1. RequestHeader binds a named HTTP header onto a controller method parameter
2. required and defaultValue handle a optional header gracefully
3. Binding to HttpHeaders captures every header on the request at once
4. A credential carrying header like Authorization deserves the same care as any other secret

