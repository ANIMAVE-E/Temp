# Feign Client

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-feign-client

*Feign Client lets you declare a call as a simple Java interface rather than building requests imperatively like RestClient and WebClient so no manual request building code is ever written by hand.*

![RestClient and WebClient build requests imperatively with feign client letting you declare a call as a simple java interface so no manual request building code is ever written by hand](../images/spring-boot-microservices-a-to-z-feign-client/1788170709950-613402512.png)

---

## 1. What is Feign Client?

Interface methods map directly to HTTP operations.

Spring generates the actual implementation at runtime.

Annotations describe the path method and parameters.

> 💡 **Definition**
> 
> Feign Client is a declarative HTTP client where a Java interface annotated with request mapping details is automatically implemented by Spring at runtime without any manual request building code.

---

## 2. Why Feign Client Matters

Manually building requests with RestClient or WebClient repeats boilerplate across every service to service call.

Feign's declarative style removes that boilerplate letting a call read like a plain local method.

### What Feign Client Provides

- A declarative interface instead of imperative request building
- Automatic implementation generated at runtime
- Calls that read like plain local methods
- Consistent integration with resilience patterns from earlier in this module

---

## 3. Analogy: Ordering Via A Printed Menu

Picture ordering via a printed menu with numbered items where you just name the item number rather than explaining how to cook it and the kitchen handles every detail of preparation behind the scenes.

> 💡 **Analogy**
> 
> Ordering via a printed menu with numbered items means you just name the item number rather than explaining how to cook it. The kitchen handles every detail of preparation behind the scenes without you writing out a recipe. Feign lets a developer call a service the exact same declarative way.

![Ordering via a printed menu with numbered items with you just naming the item number rather than explaining how to cook it and the kitchen handling every detail of preparation behind the scenes](../images/spring-boot-microservices-a-to-z-feign-client/1788170710716-709702759.png)

---

## 4. Core Concepts

A few core ideas define exactly how Feign Client behaves.

### 4.1 Interface Methods Map To HTTP Operations

Interface methods map directly to HTTP operations.

### 4.2 Runtime Generated Implementation

Spring generates the actual implementation at runtime.

### 4.3 Declarative Annotations

Annotations describe the path method and parameters.

![Core feign client ideas including interface methods map directly to http operations spring generates the actual implementation at runtime and annotations describe the path method and parameters](../images/spring-boot-microservices-a-to-z-feign-client/1788170711585-972083308.png)

---

## 5. How It Works

A generated proxy translates every interface method call into the equivalent HTTP request automatically.

1. A developer declares an interface annotated with FeignClient
2. Feign scans the interface at application startup
3. A proxy implementation is generated automatically
4. Calling a method triggers the equivalent HTTP request behind the scenes

![Developer declaring an interface annotated with feign client with feign scanning the interface at application startup a proxy implementation generated automatically and calling a method triggering the equivalent http request behind the scenes](../images/spring-boot-microservices-a-to-z-feign-client/1788170712386-707965490.png)

---

## 6. Architecture & Components

Feign Client relies on Spring Cloud OpenFeign's annotation processing covered in detail in the next topic.

- @FeignClient annotation as the interface's declaration
- @GetMapping or @PostMapping as the operation per method
- @PathVariable and @RequestBody as the parameter binding mechanism
- A generated proxy implementing the interface at runtime

| Client Style | Tradeoff |
|---|---|
| RestClient | Gives full imperative control being more verbose but every detail is explicit in code |
| Feign Client instead | Less code but requires learning its own annotation conventions |

---

## 7. Setup & Configuration

A Feign interface declares its target service's name and mapped operations.

**java**

```java
@FeignClient(name = "inventory-service", url = "http://inventory-service:8082")
public interface InventoryClient { @GetMapping("/internal/inventory/{id}/availability") AvailabilityResponse checkAvailability(@PathVariable String id);
}
```

This exact interface declares one operation that Spring will implement automatically at runtime.

---

## 8. Basic Implementation

Calling a Feign interface reads exactly like calling a plain local service.

**java**

```java
@Service
public class OrderService { private final InventoryClient inventoryClient; public OrderService(InventoryClient inventoryClient) { this.inventoryClient = inventoryClient; } public boolean checkStock(String productId) { return inventoryClient.checkAvailability(productId).isAvailable(); }
}
```

This exact service calls inventoryClient exactly like calling any other injected dependency.

---

## 9. Advanced Concepts

Choosing RestClient versus Feign Client depends on how much explicit control a call needs.

### 9.1 RestClient

RestClient gives full imperative control being more verbose but every detail is explicit in code.

### 9.2 Feign Client

Feign Client instead needs less code but requires learning its own annotation conventions.

![RestClient giving full imperative control being more verbose but every detail explicit in code compared to feign client instead needing less code but requiring learning its own annotation conventions](../images/spring-boot-microservices-a-to-z-feign-client/1788170713090-976788606.png)

---

## 10. Practical / Real-World Usage

Order service declaring a Feign interface for inventory shows exactly why this declarative style improves readability.

- Order service declares a Feign interface for inventory
- Calling it looks like a plain local method call
- Developers read the code without any network boilerplate in the way
- Adding a new operation means adding a new interface method

![Order service declaring a feign interface for inventory with calling it looking like a plain local method call so developers read the code without any network boilerplate in the way](../images/spring-boot-microservices-a-to-z-feign-client/1788170713746-399660011.png)

---

## 11. Error Handling & Troubleshooting

Most Feign Client related issues trace back to a mismatched annotation or a missing target service configuration.

| Problem | Likely Cause | Fix |
|---|---|---|
| A Feign call fails to resolve the target service | The url or name attribute was configured incorrectly | Verify the target service's URL or discovery name is correct |
| Deserialization mismatches on the response | The interface's return type does not match the actual response shape | Align the interface's return type with the actual API contract |
| A Feign interface is never implemented | @EnableFeignClients was never added to the application configuration | Add @EnableFeignClients to a configuration class |
| Errors from the target service are not handled gracefully | No custom error decoder configured for the Feign client | Configure a custom ErrorDecoder for meaningful error handling |

> **Note**
> 
> @EnableFeignClients must be present somewhere in a service's configuration or Feign interfaces never get implemented.

---

## 12. Testing Performance & Security

### Testing

Verify a Feign interface's generated implementation calls the correct target endpoint.

### Performance

Feign Client adds minimal overhead beyond the underlying HTTP client it delegates to.

### Security

Feign Client supports request interceptors for attaching service-to-service authentication credentials to every call.

---

## 13. Best Practices

- Choose Feign Client for cleaner more readable service to service code
- Keep Feign interfaces's return types aligned with actual API contracts
- Configure a custom error decoder for meaningful error handling
- Use request interceptors for consistent authentication propagation
- Enable Feign clients explicitly through @EnableFeignClients

### Key Takeaway

1. Feign Client declares service to service calls as a simple Java interface
2. Spring generates the actual implementation automatically at runtime
3. Calling a Feign interface reads exactly like calling a plain local method
4. It reduces boilerplate compared to imperative clients like RestClient

