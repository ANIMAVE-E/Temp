# HTTP Basics

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-http-basics

fetch and WebSocket in the previous module both send data across a network without ever explaining the actual protocol underneath most of that communication.

HTTP is exactly that protocol since it's the standard set of rules a client and server both follow to exchange a request for a response in a predictable structured way.

![A client sends a request and a server sends back a response](../images/js-http-basics/1789454337987-519400028.png)

*HTTP is the shared protocol both sides follow to make that exchange work*

---

## 1. What HTTP Actually Is

HTTP stands for HyperText Transfer Protocol and it defines the structured format both a request and a response must follow so a client and server can reliably understand each other.

> 💡 **What Is HTTP?**
> 
> HTTP is the protocol defining how a client and server communicate over the web. It specifies the structure of a request including a method and URL along with the structure of a response including a status code so both sides can reliably interpret what the other one sends.

---

## 2. The Parts Of A Request

Every HTTP request carries a method describing the intended action a URL identifying the target resource and a set of headers along with an optional body carrying additional data.

![Every request carries a method URL headers and an optional body](../images/js-http-basics/1789454338786-453529097.png)

*These same pieces appear in every single HTTP request ever sent*

```javascript
// GET /users/42 HTTP/1.1
// Host: api.example.com
console.log("a request always carries a method a URL and a set of headers");
```

---

## 3. The Parts Of A Response

A response carries a status code reporting the outcome headers describing the response itself and an optional body containing the actual data being returned.

![Every response carries a status code headers and an optional body](../images/js-http-basics/1789454339386-483944481.png)

*The status code alone reports whether the request actually succeeded*

```javascript
// HTTP/1.1 200 OK
// Content-Type: application/json
console.log("a response always carries a status code headers and an optional body");
```

---

## 4. HTTP Is Stateless

Each HTTP request is handled independently since the protocol itself has no built in memory of any previous request which is exactly why cookies covered earlier in this course exist to carry state across separate requests.

![HTTP itself has no memory of any previous request](../images/js-http-basics/1789454339937-405383874.png)

*This is exactly why mechanisms like cookies exist to carry state*

> **Statelessness Is A Deliberate Design Choice**
> 
> Not remembering previous requests keeps HTTP simple and lets any server handle any request without needing to track ongoing state which is a large part of why the web scales as well as it does.

---

## 5. HTTP Methods Signal Intent

The method on a request signals what kind of action is actually intended and the next several topics in this module cover the most common ones in individual depth.

| Method | Typical Intent |
|---|---|
| GET | retrieving data without changing anything |
| POST | creating something new |
| PUT and PATCH | updating something that already exists |
| DELETE | removing something |

---

## 6. HTTPS Adds Encryption On Top Of HTTP

HTTPS is the exact same protocol running over an encrypted connection which protects the request and response from being read or tampered with by anyone intercepting the traffic in between.

```javascript
console.log("HTTPS encrypts the exact same HTTP request and response underneath it");
```

> 💡 **An Analogy For HTTP**
> 
> HTTP is like a standardized form used for every request submitted to an office regardless of what the request actually is. Everyone involved knows exactly where to look for the essential details since the format itself never changes.

---

## 7. HTTP Versions Worth Knowing

HTTP has evolved through several versions and while the core request and response model has stayed the same each newer version improved performance in a different way.

| Version | Notable Change |
|---|---|
| HTTP/1.1 | the long standing widely supported baseline version |
| HTTP/2 | allows multiple requests over a single connection at once |
| HTTP/3 | runs over a newer faster underlying transport protocol |

---

## 8. A Quick Reference Table

| Piece | Role |
|---|---|
| Method | signals what kind of action a request intends |
| URL | identifies exactly which resource the request targets |
| Status code | reports the outcome of the request in the response |
| Headers | carry metadata about the request or response itself |

---

## 9. Common Mistakes

- Assuming HTTP itself remembers a previous request without something like a cookie
- Confusing HTTP and HTTPS as if they were two entirely different protocols
- Forgetting a request's method signals intent rather than being purely cosmetic
- Overlooking headers as unimportant when they often carry essential metadata

---

## 10. Key Takeaways

- HTTP defines the structured format a request and response both follow
- Every request carries a method a URL headers and an optional body
- Every response carries a status code headers and an optional body
- HTTP itself is stateless with no built in memory of a previous request
- HTTPS is the same protocol running over an encrypted connection

