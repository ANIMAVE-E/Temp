# Spring Cloud LoadBalancer

*Spring Boot & Microservices › Spring Cloud Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-25-spring-cloud-fundamentals/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer

*Spring Cloud LoadBalancer is the actively maintained replacement for Ribbon which Spring Cloud Netflix named as the legacy choice so it picks which service instance handles each outgoing call.*

![Spring cloud netflix named ribbon as the legacy choice with spring cloud loadbalancer as the actively maintained replacement so it picks which service instance handles each outgoing call](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer/1788172567098-987411647.png)

---

## 1. What is Spring Cloud LoadBalancer?

Client side balancing picks an instance before sending the request.

Round robin is the default selection strategy out of the box.

It integrates directly with discovery clients like Eureka.

> 💡 **Definition**
> 
> Spring Cloud LoadBalancer is a client side load balancing library that picks which healthy service instance handles each outgoing call integrating directly with discovery clients like Eureka.

---

## 2. Why Spring Cloud LoadBalancer Matters

Without load balancing every call to a service would need to target one specific hardcoded instance.

Client side balancing spreads traffic evenly across every healthy instance automatically.

### What Spring Cloud LoadBalancer Provides

- Automatic traffic distribution across healthy instances
- Direct integration with discovery clients like Eureka
- No extra network hop unlike a dedicated proxy
- An actively maintained replacement for the legacy Ribbon

---

## 3. Analogy: A Hostess Directing Guests

Picture a hostess directing each new guest to a different open table where no single table ever gets overwhelmed with all the guests and every table stays served at a roughly even pace.

> 💡 **Analogy**
> 
> A hostess directing each new guest to a different open table ensures no single table ever gets overwhelmed with all the guests. Every table stays served at a roughly even pace throughout the shift. Spring Cloud LoadBalancer distributes requests that exact same balanced way.

![A hostess directing each new guest to a different open table with no single table ever getting overwhelmed with all the guests and every table staying served at a roughly even pace](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer/1788172567671-419037257.png)

---

## 4. Core Concepts

A few core ideas define exactly how Spring Cloud LoadBalancer behaves.

### 4.1 Client Side Balancing

Client side balancing picks an instance before sending the request.

### 4.2 Round Robin Default

Round robin is the default selection strategy out of the box.

### 4.3 Discovery Integration

It integrates directly with discovery clients like Eureka.

![Core spring cloud loadbalancer ideas including client side balancing picks an instance before sending the request round robin is the default selection strategy out of the box and integrates directly with discovery clients like eureka](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer/1788172568271-491006722.png)

---

## 5. How It Works

A logical service name is resolved into a specific instance before the request leaves.

1. A caller wants to reach a service by its logical name
2. LoadBalancer asks discovery for every healthy instance of it
3. A selection strategy picks one instance from that list
4. The actual request is sent directly to that chosen instance

![Caller wanting to reach a service by its logical name with loadbalancer asking discovery for every healthy instance of it a selection strategy picking one instance from that list and the actual request sent directly to that chosen instance](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer/1788172568892-1023661.png)

---

## 6. Architecture & Components

Spring Cloud LoadBalancer plugs directly into REST clients from Module 24.

- LoadBalancerClient as the core interface performing selection
- ServiceInstanceListSupplier as what supplies candidate instances
- Round robin algorithm as the default selection strategy
- Discovery client integration as the source of live instance data

| Balancing Approach | Tradeoff |
|---|---|
| Server side load balancing | Puts a dedicated proxy in front of instances being centralized but adds an extra network hop for every call |
| Client side load balancing instead | Skips the extra hop but requires each client to know the strategy |

---

## 7. Setup & Configuration

Adding the LoadBalancer starter dependency automatically enables client side balancing.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-loadbalancer' implementation 'org.springframework.cloud:spring-cloud-starter-netflix-eureka-client'
}
```

This exact dependency set enables client side load balancing driven by Eureka's live instance data.

---

## 8. Basic Implementation

A RestClient annotated with @LoadBalanced resolves a logical service name automatically.

**java**

```java
@Bean
@LoadBalanced
public RestClient.Builder loadBalancedRestClientBuilder() { return RestClient.builder();
}
```

This exact bean lets calls to http://inventory-service resolve automatically into a specific healthy instance.

---

## 9. Advanced Concepts

Choosing server side versus client side load balancing dramatically affects network topology.

### 9.1 Server Side Load Balancing

Server side load balancing puts a dedicated proxy in front of instances being centralized but adds an extra network hop for every call.

### 9.2 Client Side Load Balancing

Client side load balancing instead skips the extra hop but requires each client to know the strategy.

![Server side load balancing putting a dedicated proxy in front of instances being centralized but adding an extra network hop for every call compared to client side load balancing instead skipping the extra hop but requiring each client to know the strategy](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer/1788172569519-814563951.png)

---

## 10. Practical / Real-World Usage

Inventory service running four instances behind Eureka shows exactly how automatic distribution plays out.

- Inventory service runs four instances behind Eureka
- Order service calls it by name and LoadBalancer picks an instance
- Traffic spreads evenly across all four without manual routing
- No hardcoded instance address was ever configured

![Inventory service running four instances behind eureka with order service calling it by name and loadbalancer picking an instance so traffic spreads evenly across all four without manual routing](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer/1788172570125-408507195.png)

---

## 11. Error Handling & Troubleshooting

Most Spring Cloud LoadBalancer related issues trace back to a missing @LoadBalanced annotation or discovery mismatch.

| Problem | Likely Cause | Fix |
|---|---|---|
| A logical service name fails to resolve | The client was never annotated with @LoadBalanced | Add @LoadBalanced to the relevant client bean |
| Traffic concentrates on one instance | The discovery client returned a stale instance list | Verify discovery registration and refresh intervals are correctly configured |
| Requests are routed to an unhealthy instance | Health checks were not properly configured on the discovery server | Configure proper health checks so unhealthy instances are excluded |
| Load balancing behaves inconsistently across environments | Different environments used different discovery clients or configurations | Standardize discovery and load balancer configuration across environments |

> **Note**
> 
> A client missing the @LoadBalanced annotation will attempt a literal DNS lookup on a logical service name and fail.

---

## 12. Testing Performance & Security

### Testing

Verify traffic distributes evenly across every healthy instance under realistic load.

### Performance

Client side load balancing avoids the extra network hop a dedicated proxy would introduce.

### Security

Client side load balancing introduces no new security surface beyond the standard discovery mechanics elsewhere in this module.

---

## 13. Best Practices

- Always annotate client beans with @LoadBalanced when targeting logical service names
- Configure proper health checks so unhealthy instances are excluded automatically
- Prefer client side load balancing to avoid unnecessary network hops
- Keep discovery registration and refresh intervals tuned appropriately
- Monitor traffic distribution as a health signal across instances

### Key Takeaway

1. Spring Cloud LoadBalancer is the actively maintained replacement for Ribbon
2. It picks a healthy service instance client side before sending each request
3. It integrates directly with discovery clients like Eureka
4. Round robin is its default but pluggable selection strategy

