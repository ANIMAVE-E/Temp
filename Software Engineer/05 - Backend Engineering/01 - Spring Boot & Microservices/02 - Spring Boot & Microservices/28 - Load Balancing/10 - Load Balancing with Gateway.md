# Load Balancing with Gateway

*Spring Boot & Microservices › Load Balancing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-28-load-balancing/spring-boot-microservices-a-to-z-load-balancing-with-gateway

*This topic revisits how the gateway applies that same mechanism externally so every external request through the gateway benefits from balancing too using the identical engine internal Feign and RestClient calls rely on.*

![Feign covered balancing for internal service to service calls while this topic revisits how the gateway applies that same mechanism externally since every external request through the gateway benefits from balancing too](../images/spring-boot-microservices-a-to-z-load-balancing-with-gateway/1788239713370-553500664.png)

---

## 1. What is Load Balancing with Gateway?

Routes using the lb scheme are automatically load balanced.

The same Spring Cloud LoadBalancer engine runs inside the gateway.

External clients never see any individual instance address.

> 💡 **Definition**
> 
> Load balancing with gateway is the application of the same Spring Cloud LoadBalancer engine used by internal clients to routes defined with the lb scheme so external requests through the gateway spread across every healthy instance automatically.

---

## 2. Why Load Balancing with Gateway Matters

Treating gateway balancing as a completely separate system from internal balancing leads to duplicated mental models and inconsistent tuning.

Recognizing both run on the same underlying engine instead lets one set of tuning knowledge apply everywhere consistently.

### What A Shared Engine Provides

- One consistent balancing behavior across internal and external traffic
- Shared tuning knowledge that applies to every entry point
- Less duplicated configuration to maintain across the platform
- A simpler mental model for anyone reasoning about traffic distribution

---

## 3. Analogy: A Front Desk Routing Every Visitor

Picture a front desk that routes every visitor to whichever counter is free where visitors only ever see the front desk not the counters behind it and the same spreading logic applies no matter who walks in.

> 💡 **Analogy**
> 
> A front desk that routes every visitor to whichever counter is free has visitors only ever see the front desk not the counters behind it. The same spreading logic applies no matter who walks in through the door. Gateway balancing uses that exact same shared logic for every external request.

![A front desk that routes every visitor to whichever counter is free where visitors only ever see the front desk not the counters behind it and the same spreading logic applies no matter who walks in](../images/spring-boot-microservices-a-to-z-load-balancing-with-gateway/1788239713940-121134751.png)

---

## 4. Core Concepts

A few core ideas define exactly how load balancing with gateway behaves.

### 4.1 The Lb Scheme Triggers Balancing

Routes using the lb scheme are automatically load balanced.

### 4.2 A Shared Engine

The same Spring Cloud LoadBalancer engine runs inside the gateway.

### 4.3 Hidden Instance Addresses

External clients never see any individual instance address.

![Core load balancing with gateway ideas including routes using the lb scheme are automatically load balanced the same spring cloud loadbalancer engine runs inside the gateway and external clients never see any individual instance address](../images/spring-boot-microservices-a-to-z-load-balancing-with-gateway/1788239714514-616380460.png)

---

## 5. How It Works

External requests flow through the exact same selection engine internal calls already rely on.

1. An external client sends a request to the gateway address
2. A matching route with an lb scheme uri triggers balancing
3. The same selection engine used by Feign and RestClients runs
4. The chosen internal instance receives the forwarded request

![External client sending a request to the gateway address a matching route with an lb scheme uri triggering balancing the same selection engine used by feign and rest clients running and the chosen internal instance receiving the forwarded request](../images/spring-boot-microservices-a-to-z-load-balancing-with-gateway/1788239715106-626518981.png)

---

## 6. Architecture & Components

The gateway is simply one more consumer of the same balancing infrastructure the rest of the platform shares.

- The gateway's lb scheme routes triggering balancing per request
- Spring Cloud LoadBalancer shared across gateway and internal clients
- One discovery client feeding candidate instances to both
- Consistent health check filtering applied regardless of entry point

| Mental Model | Tradeoff |
|---|---|
| Treating gateway balancing as a completely separate system from internal balancing | Leads to duplicated mental models and inconsistent tuning |
| Recognizing both run on the same underlying engine instead | Lets one set of tuning knowledge apply everywhere consistently |

---

## 7. Setup & Configuration

A gateway route configuration and a Feign client rely on the exact same balancer configuration underneath.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: order-route uri: lb://order-service predicates: - Path=/orders/** loadbalancer: health-check: interval: 5s
```

This exact configuration applies the same health check interval to both the gateway route and any internal Feign call targeting order-service.

---

## 8. Basic Implementation

A custom ServiceInstanceListSupplier bean applies identically whether the caller is the gateway or an internal client.

**java**

```java
@Bean
public ServiceInstanceListSupplier discoveryClientServiceInstanceListSupplier( ConfigurableApplicationContext context) { return ServiceInstanceListSupplier.builder().withDiscoveryClient().withHealthChecks().build(context);
}
```

This exact bean filters unhealthy instances consistently whether it backs a gateway route or a Feign client in a different service.

---

## 9. Advanced Concepts

Choosing to treat gateway balancing as separate versus shared dramatically affects how consistent tuning stays across a platform.

### 9.1 Treating Them As Separate Systems

Treating gateway balancing as a completely separate system from internal balancing leads to duplicated mental models and inconsistent tuning.

### 9.2 Recognizing A Shared Engine

Recognizing both run on the same underlying engine instead lets one set of tuning knowledge apply everywhere consistently.

![Treating gateway balancing as a completely separate system from internal balancing leading to duplicated mental models and inconsistent tuning compared to recognizing both run on the same underlying engine instead letting one set of tuning knowledge apply everywhere consistently](../images/spring-boot-microservices-a-to-z-load-balancing-with-gateway/1788239715693-381426496.png)

---

## 10. Practical / Real-World Usage

Tuning health check intervals once shows exactly why the shared engine matters in practice.

- A platform tunes health check intervals once for its balancer config
- Both internal Feign calls and external gateway routes inherit that tuning
- No separate gateway specific balancing configuration was ever needed
- One change automatically improved behavior across the whole platform

![Platform tuning health check intervals once for its balancer config with both internal feign calls and external gateway routes inheriting that tuning so no separate gateway specific balancing configuration was ever needed](../images/spring-boot-microservices-a-to-z-load-balancing-with-gateway/1788239716256-825850972.png)

---

## 11. Error Handling & Troubleshooting

Most gateway balancing issues trace back to the exact same causes covered for internal client balancing since they share infrastructure.

| Problem | Likely Cause | Fix |
|---|---|---|
| A gateway route fails with unknown host | The lb scheme is missing or the service name is misspelled | Use the lb scheme and match the exact registered service name |
| Gateway and internal calls behave inconsistently | Balancer configuration was duplicated and drifted between them | Consolidate balancer configuration into one shared source |
| Traffic imbalance shows up only through the gateway | A gateway specific override was accidentally introduced | Remove unnecessary gateway specific balancer overrides |
| A fix applied to internal calls does not help gateway traffic | The fix was applied to the wrong configuration scope | Apply shared fixes at the level both consumers read from |

> **Note**
> 
> Load balancing with gateway only stays consistent when engineers treat it as the same shared engine internal clients use rather than debugging it as an unrelated separate system.

---

## 12. Testing Performance & Security

### Testing

Verify gateway routed traffic and internal client traffic both distribute consistently across the same instance pool.

### Performance

Since the gateway shares the same engine its balancing overhead is identical to any other load balanced client type.

### Security

The gateway hides instance addresses from external clients the same way client-side balancing hides them from internal callers.

---

## 13. Best Practices

- Configure balancing behavior once in a shared place rather than duplicating it
- Treat gateway and internal balancing as the same system when debugging
- Apply health check tuning consistently across both consumers
- Test gateway routed and internal client traffic distribution together
- Avoid gateway specific balancer overrides unless a genuine difference is needed

### Key Takeaway

1. Gateway routes using the lb scheme share the exact same balancing engine as internal clients
2. One consistent configuration applies across both entry points
3. This completes Module 28 by tying gateway routing back to every balancing concept covered
4. It reinforces that discovery and balancing are platform wide concerns not gateway specific ones

