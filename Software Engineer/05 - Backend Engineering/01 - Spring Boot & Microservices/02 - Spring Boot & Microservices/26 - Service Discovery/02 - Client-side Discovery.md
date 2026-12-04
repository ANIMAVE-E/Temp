# Client-side Discovery

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-client-side-discovery

*Client-side discovery has the caller query the registry directly and then pick an instance and load balance itself instead of routing every request through a separate intermediary.*

![Why service discovery covered registry tracks live instances while client side discovery has the caller query the registry directly since the caller then picks an instance and load balances itself](../images/spring-boot-microservices-a-to-z-client-side-discovery/1788179434563-539134403.png)

---

## 1. What is Client-side Discovery?

The caller holds the registry lookup logic directly inside its own code.

The caller applies its own load balancing strategy after that lookup.

No intermediary router sits between the caller and the chosen instance.

> 💡 **Definition**
> 
> Client-side discovery is a pattern where the calling service itself queries the registry for healthy instances and then picks one using its own embedded load balancing strategy before sending the request directly.

---

## 2. Why Client-side Discovery Matters

Routing every request through a central load balancer instead adds an extra network hop and a central point of failure.

Letting each caller query and balance itself removes the extra hop but pushes that logic into every service.

### What Client-side Discovery Provides

- One less network hop compared to routing through a central balancer
- No single shared load balancer becoming a bottleneck for every call
- Fine grained control over load balancing strategy per calling service
- Direct visibility into which exact instance handled a request

---

## 3. Analogy: A Restaurant Review App

Picture a diner looking up restaurants in a review app where the app lists every open location nearby and the diner personally picks which one to visit.

> 💡 **Analogy**
> 
> A diner looking up restaurants in a review app sees the app list every open location nearby. The diner then personally picks which one to visit rather than being routed there by someone else. Client-side discovery lets a calling service pick its own instance that exact same way.

![A diner looking up restaurants in a review app where the app lists every open location nearby and the diner personally picks which one to visit](../images/spring-boot-microservices-a-to-z-client-side-discovery/1788179435467-860164566.png)

---

## 4. Core Concepts

A few core ideas define exactly how client-side discovery behaves.

### 4.1 Embedded Lookup Logic

The caller holds the registry lookup logic directly inside its own code.

### 4.2 Client Owned Balancing

The caller applies its own load balancing strategy after that lookup.

### 4.3 No Intermediary

No intermediary router sits between the caller and the chosen instance.

![Core client side discovery ideas including the caller holds the registry lookup logic directly the caller applies its own load balancing strategy and no intermediary router sits between caller and instance](../images/spring-boot-microservices-a-to-z-client-side-discovery/1788179436389-575574490.png)

---

## 5. How It Works

The full flow stays inside the calling service with no separate routing tier involved.

1. A calling service wants to reach the order service
2. It queries the registry for all healthy order service instances
3. Its embedded load balancer picks one instance from the list
4. It sends the request directly to that chosen instance

![Calling service wanting to reach the order service querying the registry for all healthy order service instances its embedded load balancer picking one instance from the list and sending the request directly to that chosen instance](../images/spring-boot-microservices-a-to-z-client-side-discovery/1788179437214-766621654.png)

---

## 6. Architecture & Components

Client-side discovery keeps every moving part inside the calling service itself.

- A registry client used to query for healthy instances
- An embedded load balancer applying a strategy such as round robin
- The registry server holding the current instance list
- A direct network path from caller straight to the chosen instance

| Approach | Tradeoff |
|---|---|
| Routing every request through a central load balancer instead | Adds an extra network hop and a central point of failure |
| Letting each caller query and balance itself | Removes the extra hop but pushes logic into every service |

---

## 7. Setup & Configuration

Adding the discovery client and load balancer starter is enough for a service to discover and balance across instances itself.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-netflix-eureka-client' implementation 'org.springframework.cloud:spring-cloud-starter-loadbalancer'
}
```

This exact dependency pair gives a service both registry access and client side load balancing out of the box.

---

## 8. Basic Implementation

A load balanced RestClient uses the service name instead of a fixed address.

**java**

```java
@Bean
@LoadBalanced
public RestClient.Builder loadBalancedRestClientBuilder() { return RestClient.builder();
}
```

This exact bean lets calling code send requests to order-service by name while the load balancer resolves the actual instance.

---

## 9. Advanced Concepts

Choosing a central load balancer versus client-side discovery dramatically affects request path latency.

### 9.1 Central Load Balancer

Routing every request through a central load balancer instead adds an extra network hop and a central point of failure.

### 9.2 Client-side Discovery

Letting each caller query and balance itself removes the extra hop but pushes logic into every service.

![Routing every request through a central load balancer instead adding an extra network hop and a central point of failure compared to letting each caller query and balance itself removing the extra hop](../images/spring-boot-microservices-a-to-z-client-side-discovery/1788179437896-1352947.png)

---

## 10. Practical / Real-World Usage

An order service calling the payment service directly shows exactly how client-side discovery removes an entire tier.

- An order service calls the payment service directly
- Its load balancer spreads calls across five payment instances
- No separate routing tier is needed in the request path
- Each call reaches an instance with the fewest network hops possible

![Order service calling the payment service directly with its load balancer spreading calls across five payment instances so no separate routing tier is needed in the request path](../images/spring-boot-microservices-a-to-z-client-side-discovery/1788179438562-185924163.png)

---

## 11. Error Handling & Troubleshooting

Most client-side discovery issues trace back to a stale or empty instance list on the caller.

| Problem | Likely Cause | Fix |
|---|---|---|
| A caller cannot find any instances for a service | The registry client cache has not refreshed recently | Reduce the registry client refresh interval for faster updates |
| Traffic keeps going to an instance that just crashed | The client cache still lists that instance as healthy | Tune eviction timing so unhealthy instances drop out faster |
| Load spreads unevenly across instances | The chosen balancing strategy does not fit the traffic pattern | Switch to a balancing strategy that better matches actual load |
| Every service embeds duplicate discovery logic | Discovery and balancing code was copied rather than shared | Extract a shared client library used consistently across services |

> **Note**
> 
> Client-side discovery only stays fast when the caller's local view of the registry stays close to real time.

---

## 12. Testing Performance & Security

### Testing

Verify a caller spreads requests across multiple instances rather than always hitting the same one.

### Performance

Removing a central routing hop typically lowers latency compared to server-side discovery for high volume internal calls.

### Security

Every service embedding discovery logic means registry credentials must be managed consistently across the whole fleet.

---

## 13. Best Practices

- Share one discovery client library across services rather than duplicating logic
- Tune registry refresh intervals to balance freshness against load
- Pick a balancing strategy that fits actual traffic patterns
- Monitor per instance traffic distribution for imbalance
- Keep registry credentials consistent and secured across every service

### Key Takeaway

1. Client-side discovery has the caller query the registry and balance itself
2. It removes an extra network hop compared to routing through a central balancer
3. That convenience means every service carries its own discovery logic
4. It pairs naturally with a load balanced RestClient using service names

