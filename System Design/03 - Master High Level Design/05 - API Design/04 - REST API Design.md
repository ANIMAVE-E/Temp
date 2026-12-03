# REST API Design

*Master High Level Design › API Design*

Source: https://algorithmxlr8.io/hld/rest-api-design

Writing an API that works is easy. Writing one that's **clean, consistent, and scales with your team **is the real skill. REST API design is a set of conventions not laws that make your API predictable for any developer who uses it.

![A REST API that also communicates clearly is what separates working code from good design](../images/rest-api-design/1785275208629-822736728.png)

A well-designed REST API should feel intuitive almost predictable. Developers shouldn’t need to rely on documentation for every action; instead, they should be able to infer* endpoints naturally from consistent patterns.

**For example**, if someone wants to fetch all comments on post `5`, they should be able to confidently guess:

**javascript**

```javascript
GET /posts/5/comments
```

This kind of clarity comes from thoughtful, uniform design across the API. When naming conventions, resource structures, and HTTP methods are applied consistently, the **API becomes self-explanatory** reducing friction, speeding up development, and minimizing errors.

In short, great APIs don’t just work they communicate.

---

## 1. URL naming: resources, not actions

The most common mistake: putting verbs in URLs. REST URLs should identify **resources (nouns)**, not actions (verbs). The HTTP method is the verb don't repeat it in the path.

### Correct Approach: Use Nouns (Usually Plural)

Good APIs are structured around resources like: users, orders, products

- `GET /users` → retrieve all users
- `GET /users/42` → retrieve a specific user
- `POST /orders` → create a new order
- `DELETE /orders/9` → delete an order
- `GET /users/42/orders` → retrieve all orders for a user

### Incorrect Approach: Avoid Verbs in URLs

- `GET /getUsers`
- `POST /createOrder`
- `GET /fetchUserById/42`
- `DELETE /deleteOrder?id=9`
- `GET /user/orders/get`

##### Problems

- Redundant: the HTTP method already describes the action
- Inconsistent naming patterns
- Harder to scale and maintain
- Breaks REST conventions

### Nested resources for relationships

When a resource belongs to another resource, nest the URL to express that ownership clearly. Keep nesting to 2 levels max deeper gets messy.

It shows how APIs structure URLs to represent relationships between resources (like users → orders, posts → comments).

![Nesting a URL expresses ownership between resources, like an order belonging to a user](../images/rest-api-design/1785275210657-211886215.png)

**  
**

1. GET**`/users/42/orders`→ All orders by user 42
2. GET**`/users/42/orders/9`→ Order 9 belonging to user 42
3. GET**`/posts/7/comments`→ All comments on post 7
4. POST**`/posts/7/comments`→ Add a comment to post 7
5. DELETE**`/posts/7/comments/3`→ Delete comment 3 on post 7

Nesting makes ownership clear (e.g., **an order belongs to a user**), but should be limited to 2 levels to keep endpoints simple.

---

## 2. HTTP methods

Each method has a specific meaning. Using the wrong method breaks the contract and causes bugs (like caching a POST response, or losing data on a GET).

![The HTTP method carries the verb, so the URL only ever needs to name the resource](../images/rest-api-design/1785275212161-764462370.png)

1. GET**`/products`→ Fetch data, never changes server state, safe to cache
2. POST**`/products`→ Create resource, not idempotent (calling twice creates duplicates)
3. PUT**`/products/5`→ Replace entire resource, idempotent
4. PATCH**`/products/5`→ Update partial fields only (e.g., price)
5. DELETE**`/products/5`→ Remove resource, idempotent

HTTP methods define**what action you're performing on a resource**, and using them correctly ensures predictable, bug-free APIs.

Each method has rules (like **GET** = read only, **POST** = create, **PUT/PATCH** = update, DELETE = remove) and violating them can break caching, idempotency, or data consistency.

---

##### PUT vs PATCH

### PUT: replace entire object

Replace the full resource. You must send all fields every time. If any field is missing, it may get overwritten (e.g., set to null). Idempotent (same request → same result).

**javascript**

```javascript
{
  "name": "Laptop",
  "price": 55000,
  "stock": 10
}
```

### PATCH: update only what changed

Update specific fields only. You send only the fields you want to change. Other fields remain unchanged.

**javascript**

```javascript
{
  "price": 49999
}
```

---

## 3. Status codes  ( Always be specific )

![A specific status code tells the client what happened before it even reads the response body](../images/rest-api-design/1785275213879-696734819.png)

Returning 200 for everything even errors is one of the biggest REST API sins. The status code tells the client what happened before they even parse the body.

- 200: OK** → GET or PATCH succeeded, response contains the resource  

- 201: Created** → POST succeeded, new resource created and returned  

- 204: No Content** → DELETE succeeded, no response body  

- 400: Bad Request** → Validation failed, missing/invalid fields  

- 401: Unauthorized** → No valid authentication token provided  

- 403: Forbidden** → Authenticated but not allowed (insufficient permissions)  

- 404: Not Found** → Resource with given ID does not exist  

- 409: Conflict** → Duplicate or conflicting data (e.g., email already exists)  

- 422: Unprocessable Entity** → Valid JSON but business rule failed  

- 429: Too Many Requests** → Rate limit exceeded  

- 500: Internal Server Error** → Server crashed or unexpected failure

#### 

## 4. API Error Response Design

In a well-designed API, errors should be consistent in structure, easy to understand, machine-readable (for frontend/clients), and human-readable (for debugging).

### Standard Error Format

**javascript**

```javascript
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Human readable message",
    "...additional context"
  }
}
```

##### Why this structure?

- `"error"` wrapper → keeps responses consistent
- `"code"` → used by frontend/backend logic
- `"message"` → for developers or logs
- extra fields → provide context (like `field`, `id`)

---

### 400 Bad Request  ( Validation Error )

**javascript**

```javascript
{
  "error": {
    "code": "VALIDATION_FAILED",
    "message": "email is required",
    "field": "email"
  }
}
```

##### What it means

- The request sent by the client is **invalid**
- Something is missing or incorrectly formatted

##### Why include `field`?

- Helps frontend highlight the exact input issue
- Makes debugging faster

##### When to use 400

- Missing required fields
- Invalid formats (email, phone, etc.)
- Wrong data types

---

### 404 Not Found (Resource Missing)

**javascript**

```javascript
{
  "error": {
    "code": "USER_NOT_FOUND",
    "message": "No user with id 42",
    "id": 42
  }
}
```

##### What it means

- The request is valid
- But the resource does not exist

##### Why include `id`?

- Helps identify what was searched
- Useful for logging and debugging

##### When to use 404

- Resource doesn’t exist
- Wrong ID passed
- Deleted or unavailable entity

---

## 5. Versioning

![URL versioning is the easiest to test and debug, which is why most real-world APIs use it](../images/rest-api-design/1785275215512-677139385.png)

APIs evolve. If you change a response shape without versioning, you break every client using your API. Version your API from day one even if you only have v1 for years.

### URL Versioning (Recommended)

**javascript**

```javascript
GET /v1/users
GET /v2/users
```

Here the version is part of the URL itself.

This makes it very easy to see which version you are using, even directly in the browser. It’s simple to test, debug, and maintain. That’s why most real-world APIs use this approach.

### Header Versioning

**javascript**

```javascript
GET /users
Accept: application/vnd.api.v2+json
```

Here the version is sent in the request header instead of the URL. The URL looks clean, but the version is hidden.

Because of that, it’s harder to test and debug, especially in a browser, since you can’t easily set headers there.

### Query Parameter Versioning

**javascript**

```javascript
GET /users?version=2
```

Here the version is passed as a query parameter. It’s easy to implement and test, but not considered a strong standard. Over time it can make APIs messy, so it’s used less often.

**javascript**

```javascript
// v1 — original shape

GET /v1/users/42
→ { "name": "Rahul Sharma", "email": "rahul@example.com" }

// v2 — restructured, new fields added

GET /v2/users/42
→ { "id": 42, "profile": { "name": "Rahul Sharma", "email": "..." }, "role": "admin" }

// Both versions live simultaneously
// Old clients keep using v1, new clients use v2
// Deprecate v1 only after giving clients time to migrate
```

---

## 6. Pagination

Never return an unlimited list. If your GET /products returns all 2 million products at once, you'll crash the server and the client. Always paginate collections.

### Cursor-based Pagination (Best for large data)

**javascript**

```javascript
GET /orders?limit=20&cursor=eyJpZCI6MTAwfQ
```

Here, instead of asking for page numbers, you ask for data **after a specific point (cursor)**.

The cursor is usually an encoded value (like last item’s id).

***Response***:

**javascript**

```javascript
{
  "data": [ /* 20 orders */ ],
  "pagination": {
    "limit": 20,
    "nextCursor": "eyJpZCI6MTIwfQ",
    "hasMore": true
  }
}
```

You get 20 items, and a`nextCursor`. To get the next set, you pass that cursor again.

This is **stable ** even if new data is added, results don’t shift or break.

### Offset-based Pagination (Simple, but limited)

**javascript**

```javascript
GET /products?page=3&limit=10
```

Here, you request data using page number and limit.

***Response***:

**javascript**

```javascript
{
  "data": [ /* 10 products */ ],
  "pagination": {
    "page": 3,
    "limit": 10,
    "total": 2480,
    "totalPages": 248
  }
}
```

You directly jump to page 3 and get 10 items. Easy to understand and implement.

> Problem**: If new items are added, pages shift → you may see duplicates or miss data.

---

## 7. Filtering, sorting, and searching

![Filtering, sorting, and searching are all handled through query parameters on the same endpoint](../images/rest-api-design/1785275217076-80945020.png)

Use query parameters** for all of these never create separate endpoints for each filter combination.

These are **query parameters** used to control what data you get from an API. Filtering narrows results, sorting orders them, and search finds matching records. You can combine all for precise and efficient queries.

- GET** /orders?status=shipped

→ returns only shipped orders

- GET** /orders?status=shipped&userId=42&year=2024

→ returns shipped orders for user 42 in 2024

- GET** /products?sortBy=createdAt&order=desc

→ returns products sorted by newest first

- GET** /products?search=laptop

→ returns products matching "laptop"

- GET** /products search=laptop&sortBy=price&order=asc&page=1&limit=20

→ search + sort by price (low to high) + paginated results

---

## 8. Authentication

Most APIs need to know who is making the request. The standard approach today is **Bearer tokens** passed in the Authorization header, not in the URL.

> Send tokens in request headers to keep them secure. URLs can get logged, cached, and stored in browser history, exposing sensitive data.

**javascript**

```javascript
fetch('/api/v1/orders', {
  headers: {
    'Authorization': 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
    'Content-Type': 'application/json'
  }
})
```

**Why URL is bad (insecure)**

- Tokens in URLs (`/orders?token=abc123`) get stored in browser history, server logs, proxies, and analytics tools. Anyone with access to these can steal the token.Why headers are good (secure)**
- `Authorization: Bearer abc123`is sent in HTTP headers, not stored in URLs. It’s less exposed, not cached by default, and safer for sensitive data like tokens.

**Authentication Types**

- **API Key**  
Simple static token for developers. No expiry unless changed.  
`x-api-key: abc123`
- **JWT (JSON Web Token)**  
Token with expiry that contains user data inside. No need to store on server.
- **OAuth 2.0**  
Login via third party (e.g., Google). You get a token without handling user passwords.

---

## 9. Response envelope

![A single consistent wrapper shape for every response keeps client-side parsing predictable](../images/rest-api-design/1785275218563-997087988.png)

Every response** from your API success or error should follow the same wrapper shape. This makes client code predictable and error handling uniform.

### Standard API Response Format

- **Success response** → Request worked, data is returned

**javascript**

```javascript
{
  "success": true,
  "data": {
    "id": 42,
    "name": "Rahul Sharma",
    "email": "rahul@example.com"
  },
  "meta": {
    "requestId": "req-7f3a",
    "timestamp": "2024-04-20T10:30:00Z"
  }
}
```

- Error response**→ Request failed, error details returned

**javascript**

```javascript
{
  "success": false,
  "error": {
    "code": "USER_NOT_FOUND",
    "message": "No user with id 42",
    "details": null
  },
  "meta": {
    "requestId": "req-7f3a",
    "timestamp": "2024-04-20T10:30:00Z"
  }
}
```
