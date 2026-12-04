# Request ID

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-request-id

*A request id uniquely identifies one single request handled by one single service distinguishing it from the correlation id which spans an entire multi service journey.*

![A single HTTP request to one service given a request id scoped only to this one service](../images/spring-boot-microservices-a-to-z-request-id/1788104498384-228590707.png)

---

## 1. What is a Request ID?

A request id is a unique identifier generated fresh for a single request handled by a single service.

This differs from the correlation id which follows a request across many services while a request id is scoped to just one hop.

A request id is commonly returned to the client in a response header so it can be referenced later when reporting an issue.

Both identifiers typically live in MDC simultaneously since a single log line can carry both a broader correlation id and a narrower request id.

> 💡 **Definition**
> 
> A request id is a unique identifier generated for one single request to one single service distinct from the correlation id which spans an entire multi service journey.

---

## 2. Why Request ID Matters

Even within one service many similar requests can arrive close together making it hard to isolate a specific one.

A request id lets an engineer or a client pinpoint one exact request out of thousands handled by the same service.

### What Request ID Provides

- A precise identifier for a single request within a single service
- A reference a client can quote back when reporting an issue
- Fine grained tracing that complements the broader correlation id
- A natural pairing with response headers for client visibility

---

## 3. Analogy: A Bank Teller Ticket Number

Think of a request id like the ticket number given to a customer at a single bank teller counter valid only for that one counter visit rather than the entire bank visit which might involve several counters.

> 💡 **Analogy**
> 
> A visit to the bank might involve several counters each giving its own ticket number for that specific interaction. A request id plays that exact same role scoped to one service hop while a correlation id covers the entire visit across every counter.

![A customer visiting the bank given a ticket number valid only for this one teller counter visit](../images/spring-boot-microservices-a-to-z-request-id/1788104499021-801679834.png)

---

## 4. Core Concepts

A few core ideas define how a request id differs from the correlation id.

### 4.1 Scoped To A Single Hop

A request id belongs to exactly one service handling exactly one request rather than an entire distributed journey.

### 4.2 Generated Fresh Per Request

Unlike the correlation id which may be reused from an incoming header a request id is always generated fresh for each individual request.

### 4.3 Returned In The Response Header

Returning the request id to the client makes it possible for that client to reference the exact request later.

![Core request id ideas including scoped to a single hop generated fresh per request and returned in the response header](../images/spring-boot-microservices-a-to-z-request-id/1788104499786-206620665.png)

---

## 5. How It Works

A request id is typically generated and returned entirely within a single service.

1. A request arrives at this specific service
2. A fresh request id is generated for this single request
3. The id is put into MDC for this service's logs
4. The id is included in the response header for the calling client

![A request arriving at a service with a request id generated put into MDC and included in the response header](../images/spring-boot-microservices-a-to-z-request-id/1788104500364-954171187.png)

---

## 6. Architecture & Components

A request id typically coexists with the correlation id rather than replacing it.

- MDC holding both the correlation id and the request id together
- A servlet filter that generates the request id fresh for each request
- Response headers that expose the request id back to the client
- Structured logging making the request id a dedicated field

| Identifier | Scope |
|---|---|
| Correlation id | Entire multi service request journey |
| Request id | One single request to one single service |

---

## 7. Setup & Configuration

The log pattern includes both identifiers side by side once both are placed into MDC.

**xml**

```xml
<pattern>%d{ISO8601} [correlationId=%X{correlationId}] [requestId=%X{requestId}] %-5level - %msg%n</pattern>
```

This gives every log line both the broader journey level context and the precise single request context together.

---

## 8. Basic Implementation

A filter generates a fresh request id and returns it in the response header.

**java**

```java
String requestId = UUID.randomUUID().toString();
MDC.put("requestId", requestId);
response.setHeader("X-Request-Id", requestId);
```

Unlike the correlation id shown in the previous topic this value is always generated fresh regardless of any incoming header.

---

## 9. Advanced Concepts

Using the returned request id for support workflows is where this pattern delivers most of its value.

### 9.1 Client Side Reporting

A client that captures the returned request id can quote it back when reporting a problem letting an engineer find the exact matching log entry instantly.

### 9.2 Combining With The Correlation ID

Searching by correlation id shows the whole distributed journey while searching by request id pinpoints one specific hop within that journey.

![A client reporting an issue and supplying the returned request id to find the exact matching log entry instantly](../images/spring-boot-microservices-a-to-z-request-id/1788104501169-418036779.png)

---

## 10. Practical / Real-World Usage

A payment service call shows exactly how a request id supports a support workflow.

- The payment service receives a call as part of a larger checkout flow
- A request id is assigned for this specific call only
- The response header carries that request id back to the calling service
- A support ticket later references that exact id to locate the precise log entry

![A payment service call assigned a request id returned in the response header and later referenced by a support ticket](../images/spring-boot-microservices-a-to-z-request-id/1788104501950-368718356.png)

---

## 11. Error Handling & Troubleshooting

Most request id related problems come from confusing it with the correlation id.

| Problem | Likely Cause | Fix |
|---|---|---|
| The wrong log entry is found from a client report | The client quoted the correlation id instead of the request id or vice versa | Clearly label both identifiers in the response and documentation |
| The request id is missing from the response | The filter never set the response header | Set the header explicitly as shown earlier |
| The request id changes unexpectedly within one request | It was regenerated somewhere mid request instead of set once | Generate it once at the start of request handling |
| Two identifiers get merged into one confusing value | The correlation id and request id were not kept as separate MDC keys | Keep them as two distinct MDC keys as shown in the setup section |

> **Note**
> 
> A request id and a correlation id serve different purposes. Keep them as two distinct fields rather than merging them into one identifier.

---

## 12. Testing Performance & Security

### Testing

Verify a fresh request id appears in both the logs and the response header for every request.

### Performance

Generating a request id is a lightweight operation with negligible overhead per request.

### Security

Keep the request id a random opaque value and avoid encoding any sensitive information directly inside it.

---

## 13. Best Practices

- Generate a fresh request id for every single request
- Always return the request id in the response header
- Keep the request id and correlation id as distinct MDC keys
- Document both identifiers clearly so clients know which to quote
- Use the request id for precise single hop troubleshooting

### Key Takeaway

1. A request id uniquely identifies one single request to one single service
2. It differs from the correlation id which spans an entire multi service journey
3. Returning it in the response header supports precise client side reporting
4. It typically coexists with the correlation id inside the same MDC context

