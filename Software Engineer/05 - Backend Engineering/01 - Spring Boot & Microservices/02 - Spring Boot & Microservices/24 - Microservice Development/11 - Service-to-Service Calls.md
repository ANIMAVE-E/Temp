# Service-to-Service Calls

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-service-to-service-calls

*Service-to-service calls puts RestClient WebClient and Feign side by side for a choice since the right client depends on the actual calling scenario.*

![RestClient WebClient and Feign each explained separately with service to service calls putting them side by side for a choice since the right client depends on the actual calling scenario](../images/spring-boot-microservices-a-to-z-service-to-service-calls/1788171106876-504753134.png)

---

## 1. What Determines Which Client to Use?

RestClient suits straightforward blocking calls with full control.

WebClient suits high concurrency or reactive pipelines.

Feign suits teams wanting declarative low boilerplate code.

> 💡 **Definition**
> 
> Client selection for service-to-service calls is the deliberate choice between RestClient WebClient and Feign matched to each calling scenario's actual concurrency and readability needs.

---

## 2. Why This Decision Matters

Picking one client blindly everywhere ignores genuine differences between calling scenarios.

A deliberate per scenario choice matches each call to the tool that fits it best.

### What Deliberate Client Selection Provides

- A clear decision framework for choosing among three viable clients
- Better performance for high concurrency scenarios through WebClient
- Cleaner more readable code where Feign fits well
- Full explicit control where RestClient's flexibility matters most

---

## 3. Analogy: A Toolbox With Three Tools

Picture a toolbox with a screwdriver a wrench and a power drill where each tool handles a pattern of job best not every job and a good craftsperson reaches for the right tool every time.

> 💡 **Analogy**
> 
> A toolbox with a screwdriver a wrench and a power drill has each tool handle a pattern of job best not every job. A good craftsperson reaches for the right tool every time rather than forcing one tool onto every task. Choosing among RestClient WebClient and Feign works that exact same deliberate way.

![A toolbox with a screwdriver a wrench and a power drill with each tool handling a pattern of job best not every job and a good craftsperson reaching for the right tool every time](../images/spring-boot-microservices-a-to-z-service-to-service-calls/1788171107476-714015298.png)

---

## 4. Core Concepts

A few core ideas define exactly how each client fits different scenarios.

### 4.1 RestClient

RestClient suits straightforward blocking calls with full control.

### 4.2 WebClient

WebClient suits high concurrency or reactive pipelines.

### 4.3 Feign

Feign suits teams wanting declarative low boilerplate code.

![Core client selection ideas including restclient suits straightforward blocking calls with full control webclient suits high concurrency or reactive pipelines and feign suits teams wanting declarative low boilerplate code](../images/spring-boot-microservices-a-to-z-service-to-service-calls/1788171108060-672499610.png)

---

## 5. How It Works

A team evaluates the actual characteristics of a calling scenario before picking a client.

1. A team identifies the calling scenario's actual characteristics
2. High concurrency or reactive needs point toward WebClient
3. Simple readable declarative code points toward Feign
4. Full explicit control over every request detail points toward RestClient

![Team identifying the calling scenarios actual characteristics with high concurrency or reactive needs pointing toward webclient simple readable declarative code pointing toward feign and full explicit control over every request detail pointing toward restclient](../images/spring-boot-microservices-a-to-z-service-to-service-calls/1788171108907-381295619.png)

---

## 6. Architecture & Components

A single service can configure multiple clients side by side for different dependencies.

- RestClient bean for scenarios needing full control
- WebClient bean for scenarios needing concurrency
- Feign interfaces for scenarios valuing readability
- A shared decision framework guiding the choice per dependency

| Client Strategy | Tradeoff |
|---|---|
| Picking one client everywhere | Keeps the codebase uniform being simpler but ignores genuine differences between calling scenarios |
| Mixing clients deliberately instead | Matches each call to the tool that fits it best |

---

## 7. Setup & Configuration

A service can wire up multiple client beans simultaneously for different dependencies.

**java**

```java
@Configuration
public class ClientConfig { @Bean public WebClient notificationWebClient(WebClient.Builder builder) { return builder.baseUrl("http://notification-service:8085").build(); }
}
```

This exact configuration adds a WebClient bean specifically for the notification service alongside any Feign clients already declared elsewhere in the service.

---

## 8. Basic Implementation

One service mixes Feign and WebClient based on each dependency's actual needs.

**java**

```java
@Service
public class OrderService { private final InventoryClient inventoryClient; private final WebClient notificationWebClient; public void placeOrder(CreateOrderRequest request) { inventoryClient.checkAvailability(request.getProductId()); notificationWebClient.post().uri("/notify").bodyValue(request).retrieve().bodyToMono(Void.class).subscribe(); }
}
```

This exact service uses Feign for the readable inventory check and WebClient for the fire and forget notification call.

---

## 9. Advanced Concepts

Choosing one uniform client versus mixing clients deliberately shapes exactly how well each call fits its actual need.

### 9.1 One Client Everywhere

Picking one client everywhere keeps the codebase uniform being simpler but ignores genuine differences between calling scenarios.

### 9.2 Mixing Clients Deliberately

Mixing clients deliberately instead matches each call to the tool that fits it best.

![Picking one client everywhere keeping the codebase uniform being simpler but ignoring genuine differences between calling scenarios compared to mixing clients deliberately instead matching each call to the tool that fits it best](../images/spring-boot-microservices-a-to-z-service-to-service-calls/1788171109654-332970452.png)

---

## 10. Practical / Real-World Usage

Order service using Feign for inventory calls shows exactly how deliberate client selection plays out.

- Order service uses Feign for inventory calls
- It uses WebClient for fanning out to multiple notification providers
- Each client choice matches the actual shape of its own calling need
- No single client was forced onto every scenario blindly

![Order service using feign for inventory calls with it using webclient for fanning out to multiple notification providers so each client choice matches the actual shape of its own calling need](../images/spring-boot-microservices-a-to-z-service-to-service-calls/1788171110465-279739553.png)

---

## 11. Error Handling & Troubleshooting

Most service-to-service calls related issues trace back to a client mismatched to its actual scenario.

| Problem | Likely Cause | Fix |
|---|---|---|
| A high concurrency scenario performs poorly | RestClient was used where WebClient's concurrency would help more | Switch that specific scenario to WebClient |
| Code feels unnecessarily verbose for a simple call | RestClient was used where Feign's declarative style would simplify things | Switch that specific call to a Feign interface |
| A complex request needs manual control Feign cannot easily express | Feign was used where RestClient's flexibility was needed | Switch that specific call to RestClient for full control |
| Team confusion about which client to use for a new dependency | No documented decision framework exists | Establish clear guidelines mapping scenarios to client choice |

> **Note**
> 
> None of RestClient WebClient or Feign is universally best the right choice always depends on each calling scenario's actual needs.

---

## 12. Testing Performance & Security

### Testing

Verify each client choice delivers the expected behavior for its specific calling scenario.

### Performance

WebClient's non blocking nature meaningfully outperforms blocking clients under high concurrency.

### Security

Every client choice still needs the exact same service-to-service authentication discussed earlier in this course.

---

## 13. Best Practices

- Choose RestClient when full explicit control is needed
- Choose WebClient for high concurrency or reactive pipelines
- Choose Feign for readable low boilerplate declarative calls
- Document the decision framework guiding client selection for the team
- Avoid forcing one client onto every scenario without genuine justification

### Key Takeaway

1. RestClient WebClient and Feign each fit different calling scenarios best
2. The right choice depends on concurrency readability and control needs
3. A single service can mix clients deliberately
4. A documented decision framework keeps client selection consistent across a team

