# Load Balancing with OpenFeign

*Spring Boot & Microservices › Load Balancing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-28-load-balancing/spring-boot-microservices-a-to-z-load-balancing-with-openfeign

*Feign clients get balancing automatically without any extra setup so the service name in a Feign client is all that is needed for Spring Cloud LoadBalancer to resolve and distribute every call.*

![Health aware selection covered filtering instances before any choice while feign clients get balancing automatically without any extra setup since the service name in a feign client is all that is needed](../images/spring-boot-microservices-a-to-z-load-balancing-with-openfeign/1788239632391-27651526.png)

---

## 1. What is Load Balancing with OpenFeign?

The EnableFeignClients annotation activates Feign support.

A Feign client interface names the target service directly.

Spring Cloud LoadBalancer resolves that name on every call.

> 💡 **Definition**
> 
> Load balancing with OpenFeign is the automatic integration where a Feign client interface declares its target by service name and Spring Cloud LoadBalancer resolves that name to a specific instance on every single call.

---

## 2. Why Load Balancing with OpenFeign Matters

Hardcoding a fixed url inside a Feign client declaration bypasses balancing entirely and targets one address only.

Declaring the Feign client by service name instead automatically gets balancing across every healthy instance.

### What Feign's Automatic Balancing Provides

- Balancing with zero extra configuration beyond naming the service
- Automatic adaptation as instances scale up or down over time
- Consistency with the balancing behavior used by other client types
- A declarative interface that reads clearly as business intent

---

## 3. Analogy: Ordering By Restaurant Name

Picture ordering by restaurant name through a delivery app without picking a branch where the app automatically routes the order to the best available branch and the customer never thinks about which physical location handles it.

> 💡 **Analogy**
> 
> Ordering by restaurant name through a delivery app without picking a branch has the app automatically route the order to the best available branch. The customer never thinks about which physical location handles it at all. A Feign client resolves a service name that exact same effortless way.

![Ordering by restaurant name through a delivery app without picking a branch where the app automatically routes the order to the best available branch and the customer never thinks about which physical location handles it](../images/spring-boot-microservices-a-to-z-load-balancing-with-openfeign/1788239632960-935048215.png)

---

## 4. Core Concepts

A few core ideas define exactly how load balancing with OpenFeign works.

### 4.1 Enabling Feign Support

The EnableFeignClients annotation activates Feign support.

### 4.2 Naming The Target By Service

A Feign client interface names the target service directly.

### 4.3 Automatic Resolution

Spring Cloud LoadBalancer resolves that name on every call.

![Core feign load balancing ideas including the enable feign clients annotation activates feign support a feign client interface names the target service directly and spring cloud loadbalancer resolves that name on every call](../images/spring-boot-microservices-a-to-z-load-balancing-with-openfeign/1788239633528-148856140.png)

---

## 5. How It Works

Every Feign method call triggers a fresh instance resolution behind the scenes.

1. A developer calls a method on a Feign client interface
2. Feign builds the http request using the declared service name
3. Spring Cloud LoadBalancer resolves that name to an actual instance
4. The request is sent to that chosen instance transparently

![Developer calling a method on a feign client interface feign building the http request using the declared service name spring cloud loadbalancer resolving that name to an actual instance and the request being sent to that chosen instance transparently](../images/spring-boot-microservices-a-to-z-load-balancing-with-openfeign/1788239634106-274166532.png)

---

## 6. Architecture & Components

OpenFeign integrates with Spring Cloud LoadBalancer as a first class supported client type.

- The Feign client starter enabling declarative http clients
- A Feign client interface annotated with the target service name
- Automatic integration with Spring Cloud LoadBalancer under the hood
- The same discovery and health check infrastructure other clients share

| Client Declaration | Tradeoff |
|---|---|
| Hardcoding a fixed url inside a Feign client declaration | Bypasses balancing entirely and targets one address only |
| Declaring the Feign client by service name instead | Automatically gets balancing across every healthy instance |

---

## 7. Setup & Configuration

The Feign client starter plus the loadbalancer starter is all that is needed for balanced Feign calls.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-openfeign' implementation 'org.springframework.cloud:spring-cloud-starter-loadbalancer'
}
```

This exact dependency pair enables both declarative Feign clients and automatic load balancing for every call they make.

---

## 8. Basic Implementation

A Feign client interface named after the target service resolves and balances automatically.

**java**

```java
@FeignClient(name = "payment-service")
public interface PaymentClient { @PostMapping("/charges") PaymentResult charge(@RequestBody Order order);
}
```

This exact interface routes every call through discovery and balancing simply by naming payment-service as the target.

---

## 9. Advanced Concepts

Choosing a hardcoded url versus a named service dramatically affects whether Feign calls benefit from balancing.

### 9.1 A Hardcoded Url

Hardcoding a fixed url inside a Feign client declaration bypasses balancing entirely and targets one address only.

### 9.2 A Named Service

Declaring the Feign client by service name instead automatically gets balancing across every healthy instance.

![Hardcoding a fixed url inside a feign client declaration bypassing balancing entirely and targeting one address only compared to declaring the feign client by service name instead automatically getting balancing across every healthy instance](../images/spring-boot-microservices-a-to-z-load-balancing-with-openfeign/1788239634690-398536566.png)

---

## 10. Practical / Real-World Usage

A Feign client scaling alongside its target service shows exactly why naming by service pays off.

- An order service uses a Feign client interface for payment service
- Payment service scales from two instances to five over time
- The Feign client keeps balancing correctly with no code change
- No developer had to touch the client when the instance count grew

![Order service using a feign client interface for payment service with payment service scaling from two instances to five over time so the feign client keeps balancing correctly with no code change](../images/spring-boot-microservices-a-to-z-load-balancing-with-openfeign/1788239635239-41513105.png)

---

## 11. Error Handling & Troubleshooting

Most Feign load balancing issues trace back to a hardcoded url or a missing discovery registration.

| Problem | Likely Cause | Fix |
|---|---|---|
| Feign calls always hit the same instance | The client was declared with a fixed url instead of a service name | Remove the hardcoded url and declare the client by service name |
| A Feign client fails with unknown host | The declared service name does not match the registered name | Match the FeignClient name exactly to the target's registered service name |
| Balancing works for other clients but not Feign | The loadbalancer starter was never added alongside Feign | Add the loadbalancer starter dependency to the project |
| Feign calls succeed locally but fail after deployment | The target service was not registered with discovery in that environment | Verify discovery registration for the target service per environment |

> **Note**
> 
> Load balancing with OpenFeign only works automatically when the client interface is declared by service name rather than any fixed address.

---

## 12. Testing Performance & Security

### Testing

Verify Feign calls spread across multiple instances of the target service under representative load.

### Performance

Feign's balancing overhead is identical to any other load balanced client since it shares the same underlying resolution mechanism.

### Security

Feign clients should stay scoped to internal service names never resolving arbitrary external addresses from untrusted input.

---

## 13. Best Practices

- Always declare Feign clients by service name rather than a fixed url
- Keep the loadbalancer starter present alongside every Feign client
- Match the FeignClient name exactly to the target's registered service name
- Test balancing behavior for Feign clients same as any other client type
- Avoid resolving Feign targets from untrusted dynamic input

### Key Takeaway

1. Feign clients declared by service name get load balancing automatically
2. The EnableFeignClients annotation and a named interface are all that is required
3. No manual balancing code is ever needed inside a Feign client
4. It behaves consistently with the same discovery and health infrastructure other clients use

