# Correlation ID

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-correlation-id

*A correlation id is a single identifier that follows one logical request across every microservice it touches making it possible to trace the entire journey through scattered logs.*

![A single logical user action assigned one correlation id that flows across every service involved](../images/spring-boot-microservices-a-to-z-correlation-id/1788104426764-780581973.png)

---

## 1. What is a Correlation ID?

A correlation id is a unique identifier generated once for a single logical request and carried along with every downstream call that request triggers.

It builds directly on MDC since the correlation id is what gets placed into MDC on every service handling that request.

In a microservices architecture a single user action often fans out across many services making a shared identifier essential for tracing.

Without a correlation id reconstructing one request's journey across scattered service logs becomes nearly impossible.

> 💡 **Definition**
> 
> A correlation id is a single identifier generated once and carried across every service involved in handling one logical request enabling that request to be traced end to end.

---

## 2. Why Correlation ID Matters

A single user action in a microservices system can touch a gateway an order service a payment service and more.

Without a shared identifier reconstructing what happened across all of those services requires painstaking manual timestamp matching.

### What Correlation ID Provides

- A single searchable identifier that ties together logs from every involved service
- Dramatically faster root cause investigation across a distributed system
- A natural extension of MDC
- A foundation many centralized logging tools rely on for trace views

---

## 3. Analogy: A Package Tracking Number

Think of a correlation id like a tracking number assigned once to a shipped package that follows it through every warehouse and carrier along its entire journey to final delivery.

> 💡 **Analogy**
> 
> A package without a tracking number becomes nearly impossible to trace once it enters multiple warehouses. A single tracking number lets anyone follow its exact path from shipment to delivery. A correlation id plays that exact same role for a request crossing many microservices.

![A package shipped with one tracking number tracked through two warehouses and final delivery](../images/spring-boot-microservices-a-to-z-correlation-id/1788104427383-149154344.png)

---

## 4. Core Concepts

A few core ideas define how correlation ids work in practice.

### 4.1 Generated Once At The Edge

A correlation id is typically generated once at the system edge such as an API gateway or the first service that receives external traffic.

### 4.2 Propagated Downstream

The same id is passed along with every downstream service call typically as an HTTP header.

### 4.3 Same Id Appears In Every Service Log

Each service places the incoming correlation id into its own MDC so its logs carry the exact same identifier.

![Core correlation id ideas including generated once at the edge propagated downstream and appearing in every service log](../images/spring-boot-microservices-a-to-z-correlation-id/1788104428035-115174888.png)

---

## 5. How It Works

A typical flow begins at the gateway and carries the id through every subsequent service call.

1. The API gateway receives the incoming request
2. A correlation id is generated or read from an existing header
3. The order service is called with that id attached as a header
4. The payment service is called downstream with the exact same header

![An API gateway receiving a request with a correlation id generated then propagated to the order service and payment service](../images/spring-boot-microservices-a-to-z-correlation-id/1788104428699-311980659.png)

---

## 6. Architecture & Components

Correlation id propagation ties together several pieces earlier in this module.

- MDC holding the correlation id for the duration of each request
- A servlet filter in each service that reads or generates the header
- An HTTP client interceptor that forwards the header on outbound calls
- Structured logging making the id a dedicated searchable field

| Scope | Identifier |
|---|---|
| Single service | Request id covered in the next topic |
| Entire distributed request | Correlation id covered in this topic |

---

## 7. Setup & Configuration

The log pattern needs a placeholder to render the correlation id from MDC.

**xml**

```xml
<pattern>%d{ISO8601} [%thread] %-5level [correlationId=%X{correlationId}] %logger{36} - %msg%n</pattern>
```

This ensures every log line rendered through this pattern automatically includes the correlation id currently held in MDC.

---

## 8. Basic Implementation

A filter reads an existing header or generates a new correlation id and stores it in MDC.

**java**

```java
String correlationId = request.getHeader("X-Correlation-Id");
if (correlationId == null) { correlationId = UUID.randomUUID().toString();
}
MDC.put("correlationId", correlationId);
```

This ensures every service either reuses an existing id from upstream or generates a fresh one if it is truly the first service in the chain.

---

## 9. Advanced Concepts

Reusing an existing id rather than always generating a new one is what makes end to end tracing work.

### 9.1 Reusing An Incoming Id

When an incoming request already carries a correlation header a downstream service must reuse that exact value rather than generating its own.

### 9.2 Propagating Through Outbound Calls

An HTTP client interceptor that automatically attaches the current MDC correlation id to every outbound call keeps propagation consistent without manual effort in every call site.

![An incoming request that already has a correlation header reusing that existing id instead of generating a new one for a consistent trace](../images/spring-boot-microservices-a-to-z-correlation-id/1788104429283-512772539.png)

---

## 10. Practical / Real-World Usage

An order placement flowing across two services shows the full value of a correlation id.

- A customer places an order and the gateway assigns a correlation id
- The order service processes the request and logs are tagged with that id
- The payment service is called downstream and its logs carry the exact same id
- An engineer searches the aggregator by that one id to see the entire journey

![A customer placing an order with a correlation id assigned at the gateway tagging both order service and payment service logs](../images/spring-boot-microservices-a-to-z-correlation-id/1788104429899-601169030.png)

---

## 11. Error Handling & Troubleshooting

Most correlation id problems come from a break somewhere in the propagation chain.

| Problem | Likely Cause | Fix |
|---|---|---|
| Different services show different ids for one request | A downstream service generated its own id instead of reusing the incoming one | Always reuse an existing header as covered earlier |
| The id disappears partway through the chain | An outbound call did not forward the header | Add an interceptor that forwards the header automatically |
| The id is missing entirely from the first service | The generation fallback logic was never implemented at the edge | Generate a fresh id only when no header is present as shown earlier |
| Async processing loses the id | MDC does not automatically cross thread boundaries | Explicitly propagate the id into the async thread |

> **Note**
> 
> Reuse an incoming correlation id whenever one is present. Only generate a fresh one at the true edge of the system where no upstream header exists yet.

---

## 12. Testing Performance & Security

### Testing

Verify the same correlation id appears consistently across every service log for a single simulated request.

### Performance

Generating and forwarding a correlation id is a lightweight operation with negligible overhead on request latency.

### Security

A correlation id itself is safe to log but should remain a random opaque value rather than encoding any sensitive information directly.

---

## 13. Best Practices

- Generate a correlation id only at the true edge of the system
- Always reuse an incoming id rather than generating a new one downstream
- Forward the id automatically through an HTTP client interceptor
- Keep the header name consistent across every service
- Make the correlation id a dedicated structured field for easy searching

### Key Takeaway

1. A correlation id follows one logical request across every microservice it touches
2. It is generated once at the edge and reused consistently downstream
3. MDC is what carries the id through each service's logs
4. It turns scattered distributed logs into one traceable end to end journey

