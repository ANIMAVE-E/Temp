# Round Robin

*Spring Boot & Microservices › Load Balancing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-28-load-balancing/spring-boot-microservices-a-to-z-round-robin

*Round Robin is the default strategy that picks instances in turn so each instance gets an equal share of requests over time through a simple repeating sequence.*

![Discovery plus balancing covered the two stage pipeline in general while round robin is the default strategy that picks instances in turn since each instance gets an equal share of requests over time](../images/spring-boot-microservices-a-to-z-round-robin/1788239397151-72554562.png)

---

## 1. What is Round Robin?

A position counter tracks which instance is next in line.

Each request advances that counter to the following instance.

The counter wraps back to the start after the last instance.

> 💡 **Definition**
> 
> Round Robin is a load balancing strategy that maintains a position counter cycling through every candidate instance in a fixed repeating order so each one receives roughly an equal share of traffic.

---

## 2. Why Round Robin Matters

Using round robin when instances have wildly different capacity sends the same share of traffic to a weak instance as a strong one.

Using round robin only when instances are roughly uniform instead keeps the equal sharing assumption valid.

### What Round Robin Provides

- A simple predictable rotation with almost no computation overhead
- Roughly equal traffic distribution across uniform instances
- A sensible default when there is no strong reason to prefer another strategy
- Easy reasoning about which instance handled which request

---

## 3. Analogy: Dealing Cards Around A Table

Picture dealing cards one at a time around a card table where every player gets the next card in strict rotating order and no player is skipped and no player gets two in a row.

> 💡 **Analogy**
> 
> Dealing cards one at a time around a card table has every player get the next card in strict rotating order. No player is skipped and no player gets two in a row during the deal. Round Robin hands out requests across instances that exact same strict rotating way.

![Dealing cards one at a time around a card table where every player gets the next card in strict rotating order and no player is skipped and no player gets two in a row](../images/spring-boot-microservices-a-to-z-round-robin/1788239397708-233070640.png)

---

## 4. Core Concepts

A few core ideas define exactly how Round Robin behaves.

### 4.1 The Position Counter

A position counter tracks which instance is next in line.

### 4.2 Advancing Per Request

Each request advances that counter to the following instance.

### 4.3 Wrapping Around

The counter wraps back to the start after the last instance.

![Core round robin ideas including a position counter tracks which instance is next in line each request advances that counter to the following instance and the counter wraps back to the start after the last instance](../images/spring-boot-microservices-a-to-z-round-robin/1788239398275-873752828.png)

---

## 5. How It Works

Every request advances the same shared counter by exactly one position.

1. A request arrives needing an instance of order service
2. The round robin counter points at the next instance in sequence
3. That instance is returned and the counter moves forward by one
4. The very next request gets a different instance in the same sequence

![Request arriving needing an instance of order service the round robin counter pointing at the next instance in sequence that instance being returned and the counter moving forward by one and the very next request getting a different instance in the same sequence](../images/spring-boot-microservices-a-to-z-round-robin/1788239398857-705735363.png)

---

## 6. Architecture & Components

Round Robin is implemented as one of the built in ReactiveLoadBalancer strategies in Spring Cloud LoadBalancer.

- A RoundRobinLoadBalancer implementation provided out of the box
- An internal counter tracking sequence position per service
- The candidate list supplied by the ServiceInstanceListSupplier
- Thread safe counter updates for concurrent request handling

| Instance Uniformity | Tradeoff |
|---|---|
| Using round robin when instances have wildly different capacity | Sends the same share of traffic to a weak instance as a strong one |
| Using round robin only when instances are roughly uniform instead | Keeps the equal sharing assumption valid |

---

## 7. Setup & Configuration

Round Robin is already the default strategy so no explicit configuration is usually needed.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-loadbalancer'
}
```

This exact dependency activates round robin automatically for every LoadBalanced client without any additional bean configuration.

---

## 8. Basic Implementation

Round Robin can also be wired explicitly when a service needs its balancer behavior spelled out clearly.

**java**

```java
@Bean
public ReactorLoadBalancer<ServiceInstance> reactorServiceInstanceLoadBalancer( Environment environment, LoadBalancerClientFactory factory) { String name = environment.getProperty(LoadBalancerClientFactory.PROPERTY_NAME); return new RoundRobinLoadBalancer( factory.getLazyProvider(name, ServiceInstanceListSupplier.class), name);
}
```

This exact bean explicitly wires a RoundRobinLoadBalancer for the target service rather than relying on the implicit default.

---

## 9. Advanced Concepts

Choosing round robin for uneven instances versus round robin for uniform instances dramatically affects whether the equal sharing assumption holds.

### 9.1 Uneven Instance Capacity

Using round robin when instances have wildly different capacity sends the same share of traffic to a weak instance as a strong one.

### 9.2 Uniform Instance Capacity

Using round robin only when instances are roughly uniform instead keeps the equal sharing assumption valid.

![Using round robin when instances have wildly different capacity sending the same share of traffic to a weak instance as a strong one compared to using round robin only when instances are roughly uniform instead keeping the equal sharing assumption valid](../images/spring-boot-microservices-a-to-z-round-robin/1788239399440-531374322.png)

---

## 10. Practical / Real-World Usage

Five identically sized instances show exactly why round robin is such a natural default for uniform deployments.

- Five identically sized order service instances run behind the balancer
- Round robin cycles through all five in strict repeating order
- Each instance ends up handling almost exactly one fifth of traffic
- No special configuration was needed to achieve that even split

![Five identically sized order service instances running behind the balancer with round robin cycling through all five in strict repeating order so each instance ends up handling almost exactly one fifth of traffic](../images/spring-boot-microservices-a-to-z-round-robin/1788239400061-388916894.png)

---

## 11. Error Handling & Troubleshooting

Most round robin issues trace back to instances that are not equivalent in capacity or health.

| Problem | Likely Cause | Fix |
|---|---|---|
| A weaker instance becomes overloaded under round robin | Instances have unequal capacity but share equal traffic | Switch to a capacity aware strategy or scale weaker instances up |
| Traffic distribution looks uneven despite round robin | An unhealthy instance is still receiving its turn in rotation | Confirm unhealthy instances are excluded before rotation |
| Requests seem to favor certain instances | Multiple balancer instances each maintain their own separate counter | Understand that per client counters are independent and expected |
| Round robin behaves inconsistently across environments | Configuration was overridden differently across environments | Align balancer configuration consistently across environments |

> **Note**
> 
> Round Robin only delivers equal load when the underlying instances are equivalent in capacity and health rather than merely equal in count.

---

## 12. Testing Performance & Security

### Testing

Verify traffic distribution across instances is close to even under representative load.

### Performance

Round Robin is extremely cheap computationally since it only requires incrementing a simple counter.

### Security

Round Robin itself carries no direct security implications beyond the discovery data it depends on.

---

## 13. Best Practices

- Use round robin as the default when instances are roughly uniform
- Switch strategies when instance capacity differs
- Confirm unhealthy instances are excluded before rotation reaches them
- Monitor actual traffic distribution rather than assuming it is even
- Keep instance sizing consistent to preserve the equal sharing assumption

### Key Takeaway

1. Round Robin cycles through candidate instances in a fixed repeating order
2. It works best when every instance has roughly equal capacity
3. It is the default strategy in Spring Cloud LoadBalancer requiring no extra setup
4. Other strategies covered later in this module fit less uniform situations

