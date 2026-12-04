# REST Communication

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-rest-communication

*REST communication is the most common concrete implementation of the general pattern synchronous communication named using the exact same HTTP verbs from Module 5.*

![Synchronous communication named the general pattern with rest communication as the most common concrete implementation using the exact same http verbs from module 5](../images/spring-boot-microservices-a-to-z-rest-communication/1788163147863-253975793.png)

---

## 1. What is REST Communication?

REST communication uses resource oriented URLs to identify what is being acted on.

Standard HTTP verbs express the intended operation exactly like every controller already built earlier in this course.

JSON payloads carry the actual request and response data.

> 💡 **Definition**
> 
> REST communication is a synchronous service to service pattern using resource oriented URLs standard HTTP verbs and JSON payloads to exchange data between services.

---

## 2. Why REST Communication Matters

REST's ubiquity means every developer already understands its conventions from building REST APIs earlier in this course.

Reusing those exact same conventions for service to service calls avoids inventing a new custom protocol.

### What REST Communication Provides

- Familiar conventions already used throughout this course
- Broad tooling and library support
- Human readable JSON payloads
- Straightforward debugging using standard HTTP tools

---

## 3. Analogy: A Standardized Restaurant Menu

Picture ordering from a standardized restaurant menu where every kitchen understands the same order format and you can order from any restaurant using the same approach.

> 💡 **Analogy**
> 
> Ordering from a standardized restaurant menu means every kitchen understands the same order format. You can order from any restaurant using the same approach without learning a new system each time. REST communication offers that exact same universal familiarity.

![Ordering from a standardized restaurant menu with every kitchen understanding the same order format and you being able to order from any restaurant using the same approach](../images/spring-boot-microservices-a-to-z-rest-communication/1788163148627-895755642.png)

---

## 4. Core Concepts

A few core ideas define exactly how REST communication works between services.

### 4.1 Resource Oriented URLs

Resource oriented URLs identify what is being acted on.

### 4.2 Standard HTTP Verbs

Standard HTTP verbs express the intended operation.

### 4.3 JSON Payloads

JSON payloads carry the actual request and response data.

![Core rest communication ideas including resource oriented urls identify what is being acted on standard http verbs express the intended operation and json payloads carry the actual request and response data](../images/spring-boot-microservices-a-to-z-rest-communication/1788163149246-768080041.png)

---

## 5. How It Works

A REST call between services behaves exactly like a REST call from any client.

1. The caller service builds an HTTP request with a verb and URL
2. The request is sent over the network to the target service
3. The target controller handles it like any other request
4. A JSON response is returned and deserialized by the caller

![Caller service building an http request with a verb and url with request sent over the network to the target service target controller handling it like any other request and json response returned and deserialized by the caller](../images/spring-boot-microservices-a-to-z-rest-communication/1788163149942-600230660.png)

---

## 6. Architecture & Components

REST communication between services reuses the exact same Spring components used for client facing APIs.

- RestController as the target service's endpoint
- RestClient or WebClient as the calling service's client
- DTOs as the shared payload contract
- HTTP status codes as the standard success and error signal

| Client Choice | Tradeoff |
|---|---|
| RestClient | Offered as Spring's modern blocking client with a simple fluent API for straightforward cases |
| WebClient instead | Supports both blocking and reactive non blocking usage |

---

## 7. Setup & Configuration

A RestClient bean targets a specific service by its base URL.

**java**

```java
@Bean
public RestClient inventoryClient() { return RestClient.builder().baseUrl("http://inventory-service:8082").build();
}
```

This exact bean configures a RestClient targeting inventory-service's base URL.

---

## 8. Basic Implementation

GET and POST calls follow the exact same conventions from earlier REST modules.

**java**

```java
public boolean checkStock(String productId) { return inventoryClient.get().uri("/inventory/{id}", productId).retrieve().body(InventoryResponse.class).isAvailable();
} public void reserveStock(String productId) { inventoryClient.post().uri("/inventory/{id}/reserve", productId).retrieve().toBodilessEntity();
}
```

This exact code uses GET for reading stock status and POST for reserving it.

---

## 9. Advanced Concepts

Choosing RestClient versus WebClient depends on whether reactive non blocking usage is needed.

### 9.1 RestClient

RestClient is offered as Spring's modern blocking client with a simple fluent API for straightforward cases.

### 9.2 WebClient

WebClient instead supports both blocking and reactive non blocking usage.

![RestClient offered as Springs modern blocking client with simple fluent api for straightforward cases compared to WebClient instead supporting both blocking and reactive non blocking usage](../images/spring-boot-microservices-a-to-z-rest-communication/1788163150715-286961803.png)

---

## 10. Practical / Real-World Usage

The order service calling inventory service over REST shows exactly how familiar conventions simplify integration.

- The order service calls inventory service over REST
- A GET request checks stock a POST request reserves stock
- No custom protocol was ever invented for this need
- Any developer familiar with REST can understand this integration instantly

![Order service calling inventory service over rest with get request check stock post request reserve stock so no custom protocol was ever invented for this need](../images/spring-boot-microservices-a-to-z-rest-communication/1788163151386-481477698.png)

---

## 11. Error Handling & Troubleshooting

Most REST communication related issues trace back to inconsistent contracts or missing timeouts.

| Problem | Likely Cause | Fix |
|---|---|---|
| Deserialization fails between services | Response DTO structure mismatch between caller and target | Align DTO contracts explicitly across both services |
| A caller hangs waiting for a slow target service | No timeout configured on the RestClient | Configure explicit connection and read timeouts |
| 4xx or 5xx errors are not handled gracefully | No error handling configured around the client call | Add explicit status handling or exception mapping |
| Cascading failures when a target service is down | No resilience patterns such as circuit breakers applied | Layer resilience patterns on top of REST calls |

> **Note**
> 
> REST communication between services carries the exact same failure modes as any synchronous call requiring the exact same resilience discipline.

---

## 12. Testing Performance & Security

### Testing

Verify a REST call between services correctly handles both success and failure responses.

### Performance

REST's JSON payloads carry more overhead than a compact binary protocol such as gRPC would.

### Security

REST calls between services need the exact same authentication propagation covered later in this module.

---

## 13. Best Practices

- Reuse familiar REST conventions for service to service calls
- Always configure explicit timeouts on every client
- Handle error status codes explicitly rather than assuming success
- Layer resilience patterns on top of REST calls
- Keep DTO contracts aligned between caller and target service

### Key Takeaway

1. REST communication is the most common synchronous service to service pattern
2. It reuses familiar resource oriented HTTP conventions
3. RestClient and WebClient offer different tradeoffs between simplicity and reactivity
4. It carries the exact same failure modes as any synchronous communication

