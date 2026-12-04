# Load Balancing

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-load-balancing

*Load balancing at the gateway decides which instance receives each call since the lb scheme triggers that decision on every load balanced route instead of the gateway ever hardcoding a single destination.*

![Retry covered resending a failed forwarded call automatically while load balancing at the gateway decides which instance receives each call since the lb scheme triggers that decision on every load balanced route](../images/spring-boot-microservices-a-to-z-load-balancing/1788181943699-42139780.png)

---

## 1. What is Load Balancing at the Gateway?

The lb scheme marks a destination as discovery backed.

Spring Cloud LoadBalancer resolves the actual instance each call.

The gateway never hardcodes which instance handles a request.

> 💡 **Definition**
> 
> Load balancing at the gateway is the automatic selection of a specific service instance for each forwarded request using the lb uri scheme and Spring Cloud LoadBalancer instead of a single fixed destination address.

---

## 2. Why Gateway Load Balancing Matters

Pointing gateway routes at one fixed instance address directly sends all traffic to that single instance regardless of load.

Using the lb scheme with discovery instead spreads traffic across every healthy instance automatically.

### What Gateway Load Balancing Provides

- Automatic traffic distribution across every healthy instance
- No route reconfiguration needed as a service scales up or down
- Consistency with the balancing strategy already used elsewhere on the platform
- Resilience since traffic naturally shifts away from unhealthy instances

---

## 3. Analogy: A Host Seating Walk In Guests

Picture a host seating walk in guests across several open tables where guests just ask for a table without picking one themselves and the host spreads them evenly so no server gets overwhelmed.

> 💡 **Analogy**
> 
> A host seating walk in guests across several open tables has guests just ask for a table without picking one themselves. The host spreads them evenly so no server gets overwhelmed by too many tables at once. Gateway load balancing spreads requests across instances that exact same automatic way.

![A host seating walk in guests across several open tables where guests just ask for a table without picking one themselves and the host spreads them evenly so no server gets overwhelmed](../images/spring-boot-microservices-a-to-z-load-balancing/1788181944322-257454040.png)

---

## 4. Core Concepts

A few core ideas define exactly how gateway load balancing behaves.

### 4.1 The Lb Scheme

The lb scheme marks a destination as discovery backed.

### 4.2 Instance Resolution

Spring Cloud LoadBalancer resolves the actual instance each call.

### 4.3 No Hardcoded Destination

The gateway never hardcodes which instance handles a request.

![Core gateway load balancing ideas including the lb scheme marks a destination as discovery backed spring cloud loadbalancer resolves the actual instance each call and the gateway never hardcodes which instance handles a request](../images/spring-boot-microservices-a-to-z-load-balancing/1788181944905-261599068.png)

---

## 5. How It Works

Every matching request triggers a fresh instance selection rather than reusing a fixed address.

1. A route is defined with an lb scheme uri pointing at a service name
2. A matching request triggers a lookup of healthy instances
3. Spring Cloud LoadBalancer picks one instance using its strategy
4. The request is forwarded to that chosen instance address

![Route defined with an lb scheme uri pointing at a service name a matching request triggering a lookup of healthy instances spring cloud loadbalancer picking one instance using its strategy and the request being forwarded to that chosen instance address](../images/spring-boot-microservices-a-to-z-load-balancing/1788181945502-521187487.png)

---

## 6. Architecture & Components

Gateway load balancing sits on top of the discovery and load balancer infrastructure earlier in this course.

- The lb uri scheme signaling a discovery backed destination
- Spring Cloud LoadBalancer performing instance selection
- The discovery client supplying the current healthy instance list
- Route configuration referencing a service name rather than a fixed address

| Destination Style | Tradeoff |
|---|---|
| Pointing gateway routes at one fixed instance address directly | Sends all traffic to that single instance regardless of load |
| Using the lb scheme with discovery instead | Spreads traffic across every healthy instance automatically |

---

## 7. Setup & Configuration

The lb scheme is the only change needed to turn a route into a load balanced one.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: orders-route uri: lb://order-service predicates: - Path=/orders/**
```

This exact route resolves order-service to a specific healthy instance on every matching request.

---

## 8. Basic Implementation

Both the discovery client and load balancer starters must be present for lb scheme routes to resolve correctly.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-gateway' implementation 'org.springframework.cloud:spring-cloud-starter-netflix-eureka-client' implementation 'org.springframework.cloud:spring-cloud-starter-loadbalancer'
}
```

This exact dependency set gives the gateway both discovery awareness and the load balancing logic that lb scheme routes rely on.

---

## 9. Advanced Concepts

Choosing a fixed destination versus the lb scheme dramatically affects how well the platform absorbs scaling and instance failures.

### 9.1 A Fixed Instance Address

Pointing gateway routes at one fixed instance address directly sends all traffic to that single instance regardless of load.

### 9.2 The Lb Scheme With Discovery

Using the lb scheme with discovery instead spreads traffic across every healthy instance automatically.

![Pointing gateway routes at one fixed instance address directly sending all traffic to that single instance regardless of load compared to using the lb scheme with discovery instead spreading traffic across every healthy instance automatically](../images/spring-boot-microservices-a-to-z-load-balancing/1788181946085-64246159.png)

---

## 10. Practical / Real-World Usage

The order service scaling during a sale shows exactly how gateway load balancing absorbs growth without configuration changes.

- The order service scales from two instances to six during a sale
- The gateway's lb route automatically includes the four new instances
- Traffic spreads across all six without any route config change
- No operator had to update the gateway when instances were added

![Order service scaling from two instances to six during a sale with the gateway's lb route automatically including the four new instances so traffic spreads across all six without any route config change](../images/spring-boot-microservices-a-to-z-load-balancing/1788181946652-618097668.png)

---

## 11. Error Handling & Troubleshooting

Most gateway load balancing issues trace back to a missing scheme or a discovery client that is not properly wired.

| Problem | Likely Cause | Fix |
|---|---|---|
| A route fails with an unknown host error | The lb scheme is missing or the service name is misspelled | Use the lb scheme and match the exact registered service name |
| Traffic never reaches newly scaled instances | The discovery client cache has not refreshed recently | Reduce the discovery client refresh interval for faster pickup |
| All traffic goes to just one instance | Instance resolution is not happening per request | Verify the loadbalancer starter dependency is present and active |
| Requests fail when one instance goes down | Unhealthy instances were not excluded from the balanced list | Confirm health check integration removes unhealthy instances promptly |

> **Note**
> 
> Gateway load balancing only delivers its resilience benefits when the discovery client and load balancer are both configured correctly behind every lb scheme route.

---

## 12. Testing Performance & Security

### Testing

Verify traffic through an lb scheme route spreads across multiple instances rather than favoring one.

### Performance

Instance resolution adds negligible overhead once the local discovery cache is warm since lookups avoid network calls.

### Security

Discovery backed routes keep internal instance addresses hidden from clients who only ever see the gateway address.

---

## 13. Best Practices

- Always use the lb scheme for routes pointing at discoverable services
- Keep discovery and load balancer dependencies present on the gateway
- Monitor traffic distribution across instances for unexpected imbalance
- Rely on discovery to absorb scaling rather than editing route configuration
- Verify unhealthy instances are excluded from balancing decisions

### Key Takeaway

1. Gateway load balancing uses the lb scheme to resolve a discovery backed destination
2. It spreads traffic automatically without any manual route updates
3. It builds directly on the discovery and load balancer infrastructure covered earlier
4. It completes the gateway's ability to route reliably as services scale

