# REST API

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-rest-api

HTTP basics in the previous topic covered the underlying protocol without describing any particular way of organizing an API built on top of it.

REST is exactly that organizing convention since it's a widely adopted style for designing HTTP based APIs around resources identified by URLs and manipulated through standard HTTP methods.

![REST is a convention for designing HTTP based APIs](../images/js-rest-api/1789454412639-85850276.png)

*It's not a protocol itself but a widely adopted style built on top of HTTP*

---

## 1. What REST Actually Is

REST stands for representational state transfer and it describes an architectural style where an API is organized around resources each identified by its own distinct URL.

> 💡 **What Is A REST API?**
> 
> A REST API is an HTTP based API organized around resources such as users or products each identified by its own URL. Standard HTTP methods like GET and POST map onto reading creating updating and deleting those resources in a predictable consistent way.

---

## 2. Resources Are Identified By URLs

A REST API organizes everything around resources which are typically plural nouns like users or orders and each individual resource or collection gets its own dedicated URL.

![Each resource is identified by its own distinct URL](../images/js-rest-api/1789454413420-328279543.png)

*This is the foundational organizing idea behind REST*

```javascript
// GET /users returns a collection of users
// GET /users/42 returns one specific user
console.log("a REST API organizes URLs around resources like users or orders");
```

---

## 3. HTTP Methods Map Onto Actions

Rather than inventing custom actions REST reuses the standard HTTP methods where each one maps onto a predictable kind of operation against a resource.

![Standard HTTP methods map onto predictable REST actions](../images/js-rest-api/1789454414052-235353767.png)

*This mapping is what makes a well designed REST API feel consistent*

| Method | REST Action |
|---|---|
| GET /users | list every user |
| POST /users | create a new user |
| PUT or PATCH /users/42 | update an existing user |
| DELETE /users/42 | remove a specific user |

---

## 4. REST APIs Are Stateless

Consistent with HTTP itself a REST API doesn't rely on the server remembering anything from a previous request since every single request must carry everything needed to be understood entirely on its own.

![Every REST request carries everything the server needs on its own](../images/js-rest-api/1789454414652-351653957.png)

*The server never relies on remembering a previous request*

> **Statelessness Keeps A REST API Scalable**
> 
> Since no server needs to remember a specific client's previous requests any server behind a load balancer can handle any incoming request which is a large part of why REST APIs scale so well.

---

## 5. Nested Resources

A resource can be nested inside another to represent a genuine relationship such as the comments belonging to a specific post which is reflected directly in the URL's own structure.

```javascript
// GET /posts/7/comments returns every comment belonging to post 7
// POST /posts/7/comments creates a new comment under that same post
console.log("nested URLs represent a genuine relationship between two resources");
```

---

## 6. Responses Typically Use JSON

Modern REST APIs almost universally return JSON as their response body format since it's lightweight and maps naturally onto JavaScript objects and arrays.

```javascript
let responseBody = { id: 42, name: "Maya", email: "maya@example.com" };
console.log(JSON.stringify(responseBody));
```

> 💡 **An Analogy For REST**
> 
> REST is like a library organized so every book has its own catalog number and the same standard checkout return and renew actions apply consistently across every single book. Learning the system once means understanding how to interact with any resource in it.

---

## 7. Filtering Sorting And Pagination With Query Parameters

Query parameters covered back in the URL API topic are the standard way a REST endpoint accepts optional filtering sorting or pagination without needing a completely separate URL for every possible combination.

```javascript
// GET /users?role=admin&sort=name&page=2
console.log("query parameters handle filtering sorting and pagination on a REST endpoint");
```

---

## 8. A Quick Reference Table

| Concept | Meaning |
|---|---|
| Resource | a noun like users or orders identified by its own URL |
| Method mapping | GET POST PUT PATCH and DELETE map onto predictable actions |
| Statelessness | every request carries everything needed on its own |
| JSON | the near universal format for a REST response body |

---

## 9. Common Mistakes

- Using a verb in a URL like /getUsers instead of the resource noun with the right method
- Forgetting a REST API is expected to be stateless across separate requests
- Designing inconsistent URL patterns across different resources in the same API
- Returning wildly different response shapes for similar resources without a consistent structure

---

## 10. Key Takeaways

- REST organizes an API around resources each identified by its own URL
- Standard HTTP methods map onto predictable actions against those resources
- A REST API is expected to be stateless just like HTTP itself
- Nested URLs represent genuine relationships between related resources
- JSON is the near universal format for a modern REST API's response body

