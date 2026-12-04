# What is Load Balancing

*Spring Boot & Microservices › Load Balancing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-28-load-balancing/spring-boot-microservices-a-to-z-what-is-load-balancing

*Load balancing itself is the general practice of spreading traffic so it applies anywhere multiple instances serve the same request type not only at the gateway layer covered in the previous module.*

![Gateway with eureka covered routing level instance resolution while load balancing itself is the general practice of spreading traffic since it applies anywhere multiple instances serve the same request type](../images/spring-boot-microservices-a-to-z-what-is-load-balancing/1788182114662-264901863.png)

---

## 1. What is Load Balancing?

Multiple instances of the same service run together.

Incoming requests are distributed across those instances.

No single instance carries the entire platform's load alone.

> 💡 **Definition**
> 
> Load balancing is the general practice of distributing incoming requests across multiple running instances of the same service so no single instance ever carries the entire load alone.

---

## 2. Why Load Balancing Matters

Running only one instance of a service no matter the traffic caps that service's capacity at whatever one instance can handle.

Running multiple instances with load balancing instead lets capacity grow by adding instances rather than hitting a ceiling.

### What Load Balancing Provides

- Capacity that scales by adding instances rather than a hard ceiling
- Resilience since traffic naturally avoids a failed instance
- Better resource utilization across every running instance
- A foundation every specific balancing strategy in this module builds on

---

## 3. Analogy: Several Checkout Lanes

Picture several checkout lanes open at a grocery store where shoppers spread out across lanes rather than forming one huge queue and every lane moves faster because no single lane carries all the load.

> 💡 **Analogy**
> 
> Several checkout lanes open at a grocery store have shoppers spread out across lanes rather than forming one huge queue. Every lane moves faster because no single lane carries all the load by itself. Load balancing spreads requests across service instances that exact same way.

![Several checkout lanes open at a grocery store where shoppers spread out across lanes rather than forming one huge queue and every lane moves faster because no single lane carries all the load](../images/spring-boot-microservices-a-to-z-what-is-load-balancing/1788182115254-586113451.png)

---

## 4. Core Concepts

A few core ideas define exactly what load balancing means.

### 4.1 Multiple Instances

Multiple instances of the same service run together.

### 4.2 Distributed Requests

Incoming requests are distributed across those instances.

### 4.3 No Single Point Of Load

No single instance carries the entire platform's load alone.

![Core load balancing ideas including multiple instances of the same service run together incoming requests are distributed across those instances and no single instance carries the entire platform's load alone](../images/spring-boot-microservices-a-to-z-what-is-load-balancing/1788182115822-289939120.png)

---

## 5. How It Works

Every incoming request repeats the same independent selection decision.

1. A request arrives for a service that has several running instances
2. A balancing strategy picks one instance from the available set
3. The request is sent to that one chosen instance only
4. The next request repeats the same selection process independently

![Request arriving for a service that has several running instances a balancing strategy picking one instance from the available set the request being sent to that one chosen instance only and the next request repeating the same selection process independently](../images/spring-boot-microservices-a-to-z-what-is-load-balancing/1788182116420-619676859.png)

---

## 6. Architecture & Components

Load balancing can happen at several layers across a microservices platform.

- Client-side load balancing performed inside the calling service
- Server-side load balancing performed by a router in front of instances
- Gateway level load balancing
- A shared strategy such as round robin deciding which instance wins

| Scaling Approach | Tradeoff |
|---|---|
| Running only one instance of a service no matter the traffic | Caps that service's capacity at whatever one instance can handle |
| Running multiple instances with load balancing instead | Lets capacity grow by adding instances rather than hitting a ceiling |

---

## 7. Setup & Configuration

The load balancer starter is the common dependency behind every balancing approach covered in this module.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-loadbalancer'
}
```

This exact dependency enables the balancing infrastructure that the rest of this module's topics build on.

---

## 8. Basic Implementation

A load balanced client is the simplest way to see multiple instance distribution in action.

**java**

```java
@Bean
@LoadBalanced
public RestClient.Builder loadBalancedRestClientBuilder() { return RestClient.builder();
}
```

This exact bean lets calling code send requests to a service name while the balancer distributes them across every available instance.

---

## 9. Advanced Concepts

Choosing a single instance versus multiple balanced instances dramatically affects a platform's ability to scale.

### 9.1 A Single Instance

Running only one instance of a service no matter the traffic caps that service's capacity at whatever one instance can handle.

### 9.2 Multiple Balanced Instances

Running multiple instances with load balancing instead lets capacity grow by adding instances rather than hitting a ceiling.

![Running only one instance of a service no matter the traffic capping that service's capacity at whatever one instance can handle compared to running multiple instances with load balancing instead letting capacity grow by adding instances rather than hitting a ceiling](../images/spring-boot-microservices-a-to-z-what-is-load-balancing/1788182117022-747968128.png)

---

## 10. Practical / Real-World Usage

A platform preparing for a holiday sale shows exactly why load balancing matters for handling growth.

- A platform expects traffic to triple during a holiday sale
- Teams scale the order service from three instances to nine
- Load balancing spreads the tripled traffic across all nine smoothly
- No single instance is overwhelmed despite the surge in demand

![Platform expecting traffic to triple during a holiday sale with teams scaling the order service from three instances to nine so load balancing spreads the tripled traffic across all nine smoothly](../images/spring-boot-microservices-a-to-z-what-is-load-balancing/1788182117604-615856735.png)

---

## 11. Error Handling & Troubleshooting

Most load balancing issues trace back to missing balancer configuration or instances that never register properly.

| Problem | Likely Cause | Fix |
|---|---|---|
| Traffic keeps hitting only one instance | The load balanced client annotation or bean was never applied | Verify the calling client is load balanced |
| Adding instances does not increase throughput | A bottleneck exists elsewhere such as a shared database | Investigate whether a shared downstream dependency is the real limit |
| Newly added instances receive no traffic | They never registered successfully with the discovery registry | Verify instance registration before expecting balanced traffic |
| Load balancing behaves inconsistently across environments | Balancer configuration differs between environments | Align balancer configuration consistently across every environment |

> **Note**
> 
> Load balancing only increases real capacity when the actual bottleneck lives inside the balanced service rather than in a shared downstream dependency it still depends on.

---

## 12. Testing Performance & Security

### Testing

Verify traffic spreads across every available instance under representative load.

### Performance

Load balancing is one of the most effective tools for improving throughput as long as the service itself can scale horizontally.

### Security

Balanced instances should share identical security configuration so no instance becomes a weaker target than the others.

---

## 13. Best Practices

- Scale horizontally with load balancing before assuming a single instance limit is fixed
- Confirm shared downstream dependencies can handle the added instance count
- Keep every instance's configuration identical to avoid uneven behavior
- Monitor traffic distribution to catch imbalance early
- Design services to be stateless so any instance can serve any request

### Key Takeaway

1. Load balancing distributes traffic across multiple running instances
2. It lets capacity grow by adding instances instead of hitting a hard ceiling
3. It can happen at the client server or gateway layer
4. This module explores each specific load balancing pattern in depth

