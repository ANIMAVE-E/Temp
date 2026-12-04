# HTTP Methods

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-http-methods

*GetMapping through DeleteMapping each got their own dedicated topic earlier in this module covering one HTTP method at a time. This topic finally puts all of them side by side as one complete picture including two methods never covered individually.*

![GET POST PUT PATCH and DELETE shown together as the core HTTP methods](../images/spring-boot-microservices-a-to-z-http-methods/1787214041000-151249537.png)

---

## 1. What are HTTP Methods?

HTTP methods are the fixed set of verbs a request declares to describe the kind of operation it intends to perform against a resource such as reading creating replacing updating or removing it.

> 💡 **Definition**
> 
> HTTP methods are the small fixed set of verbs GET POST PUT PATCH DELETE HEAD and OPTIONS that every HTTP request declares to describe what kind of operation it intends to perform against the targeted resource.

---

## 2. Why Do We Need Distinct Methods?

A single generic verb for every operation would leave every client guessing at intent. Distinct methods with well known guarantees let tooling caches and clients all reason about a request without inspecting its body.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Toolbox With Separate Tools**
> 
> A toolbox holds a separate tool for every distinct job. A screwdriver drives screws. A hammer drives nails. Using the wrong tool for a job usually still sort of works but never as cleanly as the one built for it. HTTP methods work the same way. Each one is purpose built for a specific kind of operation and reaching for the wrong one for convenience always costs some of that built in clarity.

![A toolbox holding a different tool for every job rather than one tool for everything](../images/spring-boot-microservices-a-to-z-http-methods/1787214041212-913150365.png)

---

## 4. Core Concepts

| Method | Safe | Idempotent | Typical Use |
|---|---|---|---|
| GET | Yes | Yes | Retrieve a resource |
| POST | No | No | Create a resource or trigger an action |
| PUT | No | Yes | Replace a resource in full |
| PATCH | No | Not guaranteed | Apply a partial update |
| DELETE | No | Yes | Remove a resource |
| HEAD | Yes | Yes | Retrieve headers only, no body |
| OPTIONS | Yes | Yes | Discover which methods are allowed |

![GET HEAD and OPTIONS being safe while GET PUT and DELETE are idempotent](../images/spring-boot-microservices-a-to-z-http-methods/1787214041314-627441935.png)

---

## 5. How It Works

Every request carries its method as a first class part of the HTTP request line and that method gets checked against a mapping's method attribute exactly as covered in the RequestMapping topic earlier in this module.

![A request having its method checked against a mapping before a handler is selected](../images/spring-boot-microservices-a-to-z-http-methods/1787214041371-167044924.png)

---

## 6. Architecture & Components

HEAD is handled automatically for any endpoint already mapped to GET returning the same headers with no body. OPTIONS is handled automatically as well reporting exactly which methods a given path supports.

![HEAD handled automatically for every GET and OPTIONS listing allowed methods](../images/spring-boot-microservices-a-to-z-http-methods/1787214041425-821546715.png)

---

## 7. Setup & Configuration

No extra setup is required. Every method covered in this topic works automatically as part of spring-boot-starter-web covered in Module 3.

---

## 8. Basic Implementation

**bash**

```bash
curl -I http://localhost:8080/orders
curl -X OPTIONS http://localhost:8080/orders
```

The first command returns just the headers a GET on that path would return. The second lists exactly which methods that same path supports.

---

## 9. Advanced Concepts

Caches and browsers rely heavily on the safe and idempotent guarantees covered in this topic. A cache can safely reuse a GET response and a browser can safely retry a PUT after a dropped connection precisely because those guarantees hold by convention.

---

## 10. Practical / Real-World Usage

![Create Read Update and Delete mapped onto POST GET PUT or PATCH and DELETE](../images/spring-boot-microservices-a-to-z-http-methods/1787214041482-383217764.png)

This full method table maps directly onto the classic create read update delete pattern nearly every resource oriented REST API in this course follows.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 405 Method Not Allowed | The path exists but no mapping accepts the HTTP method used |
| A cache serves a stale result unexpectedly | A mutating operation was implemented using GET breaking its safe guarantee |
| A client retry causes duplicate side effects | A non idempotent method like POST was retried assuming PUT style safety |
| OPTIONS request returns an unexpected method list | A mapping was registered with a broader method set than intended |

---

## 12. Testing Performance & Security

### 12.1 Testing

Tests covering every supported method against a resource confirm each one produces exactly the response its guarantees promise.

### 12.2 Performance

Respecting the safe guarantee on GET unlocks real caching benefits at every layer from the browser through any intermediate proxy or CDN.

### 12.3 Security

A mutating operation implemented as GET can be triggered unintentionally by a crawler or a browser prefetch which makes correctly matching method to intent a genuine security concern rather than only a style preference.

---

## 13. Best Practices

- Never perform a mutating side effect through GET HEAD or OPTIONS
- Choose PUT over PATCH only when the client sends the full resource every time
- Respect the idempotency guarantee for any method claiming it since clients and caches rely on it
- Let HEAD and OPTIONS work automatically rather than implementing them manually

### Key Takeaway

1. Every HTTP method carries its own safe and idempotent guarantees by convention
2. GET HEAD and OPTIONS are safe while GET PUT and DELETE are idempotent
3. HEAD and OPTIONS are handled automatically for any already mapped GET endpoint
4. Choosing the right method correctly enables caching and safe client retries

