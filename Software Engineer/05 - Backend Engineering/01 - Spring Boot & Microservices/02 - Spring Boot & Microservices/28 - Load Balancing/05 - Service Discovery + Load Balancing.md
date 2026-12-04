# Service Discovery + Load Balancing

*Spring Boot & Microservices › Load Balancing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-28-load-balancing/spring-boot-microservices-a-to-z-service-discovery-load-balancing

*This topic shows how discovery and balancing fit together as one pipeline where discovery finds candidates and balancing picks one from them turning a plain service name into a concrete network target.*

![Spring Cloud LoadBalancer supplies the selection algorithm itself while this topic shows how discovery and balancing fit together as one pipeline since discovery finds candidates and balancing picks one from them](../images/spring-boot-microservices-a-to-z-service-discovery-load-balancing/1788239316299-823630323.png)

---

## 1. What is Service Discovery Plus Load Balancing?

Discovery answers which instances exist right now.

Balancing answers which one of them should handle this call.

Together they turn a service name into a concrete target.

> 💡 **Definition**
> 
> Service discovery plus load balancing is the two stage pipeline where discovery answers which instances currently exist and balancing answers which single one of them should handle a given call.

---

## 2. Why Combining Discovery and Balancing Matters

Treating discovery and balancing as one inseparable step makes it hard to debug which part of the chain failed.

Keeping the two stages conceptually separate instead lets an engineer check the candidate list before blaming the strategy.

### What Separating The Two Stages Provides

- Faster diagnosis by isolating which stage caused a problem
- Independent tuning of discovery freshness and balancing strategy
- A clean mental model that maps directly onto the actual code path
- Easier testing since each stage can be verified on its own

---

## 3. Analogy: A Ride Share App

Picture a ride share app finding nearby drivers then picking one where finding who is available is a separate step from choosing who to assign and both steps happen in seconds but they are distinct jobs.

> 💡 **Analogy**
> 
> A ride share app finding nearby drivers then picking one treats finding who is available as a separate step from choosing who to assign. Both steps happen in seconds but they are distinct jobs handled by different logic. Discovery and balancing work that exact same two step way.

![A ride share app finding nearby drivers then picking one where finding who is available is a separate step from choosing who to assign and both steps happen in seconds but they are distinct jobs](../images/spring-boot-microservices-a-to-z-service-discovery-load-balancing/1788239316940-751011736.png)

---

## 4. Core Concepts

A few core ideas define exactly how the two stages divide responsibility.

### 4.1 Discovery's Job

Discovery answers which instances exist right now.

### 4.2 Balancing's Job

Balancing answers which one of them should handle this call.

### 4.3 The Combined Result

Together they turn a service name into a concrete target.

![Core discovery plus balancing ideas including discovery answers which instances exist right now balancing answers which one of them should handle this call and together they turn a service name into a concrete target](../images/spring-boot-microservices-a-to-z-service-discovery-load-balancing/1788239317528-139283918.png)

---

## 5. How It Works

The pipeline runs the same two stages for every single outgoing call.

1. Calling code asks for payment service by name only
2. The discovery client returns every currently healthy instance
3. The balancer applies its strategy to that returned list
4. One instance is handed back and the call goes there directly

![Calling code asking for payment service by name only the discovery client returning every currently healthy instance the balancer applying its strategy to that returned list and one instance being handed back and the call going there directly](../images/spring-boot-microservices-a-to-z-service-discovery-load-balancing/1788239318106-289826591.png)

---

## 6. Architecture & Components

Discovery and balancing are implemented as two distinct layers that hand data from one to the other.

- A discovery client maintaining the current instance registry cache
- A ServiceInstanceListSupplier exposing that cache to the balancer
- A balancing strategy consuming the supplied candidate list
- A resolved instance address handed back to the calling client

| Mental Model | Tradeoff |
|---|---|
| Treating discovery and balancing as one inseparable step | Makes it hard to debug which part of the chain failed |
| Keeping the two stages conceptually separate instead | Lets an engineer check the candidate list before blaming the strategy |

---

## 7. Setup & Configuration

Both the discovery client and the load balancer starter must be present for the pipeline to function.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-netflix-eureka-client' implementation 'org.springframework.cloud:spring-cloud-starter-loadbalancer'
}
```

This exact dependency pair gives a service both a live candidate list from discovery and a strategy to choose among that list.

---

## 8. Basic Implementation

A load balanced client resolves a service name through this exact two stage pipeline without extra code.

**java**

```java
@Bean
@LoadBalanced
public RestClient.Builder restClientBuilder() { return RestClient.builder();
} public PaymentResult charge(Order order) { return restClientBuilder.build().post().uri("http://payment-service/charges").body(order).retrieve().body(PaymentResult.class);
}
```

This exact code triggers a discovery lookup followed by a balancing decision every time it resolves payment-service.

---

## 9. Advanced Concepts

Choosing to treat the pipeline as one step versus two dramatically affects how fast a problem gets isolated.

### 9.1 One Inseparable Step

Treating discovery and balancing as one inseparable step makes it hard to debug which part of the chain failed.

### 9.2 Two Separate Stages

Keeping the two stages conceptually separate instead lets an engineer check the candidate list before blaming the strategy.

![Treating discovery and balancing as one inseparable step making it hard to debug which part of the chain failed compared to keeping the two stages conceptually separate instead letting an engineer check the candidate list before blaming the strategy](../images/spring-boot-microservices-a-to-z-service-discovery-load-balancing/1788239318690-378689174.png)

---

## 10. Practical / Real-World Usage

An instance crashing shows exactly how the two stages hand off responsibility cleanly.

- An instance crashes and stops sending heartbeats
- Discovery eventually drops it from the candidate list
- The balancer never gets a chance to pick it again
- The failure was caught entirely at the discovery stage not the balancing stage

![Instance crashing and stopping sending heartbeats with discovery eventually dropping it from the candidate list so the balancer never gets a chance to pick it again](../images/spring-boot-microservices-a-to-z-service-discovery-load-balancing/1788239319307-833308935.png)

---

## 11. Error Handling & Troubleshooting

Most pipeline issues become clear once each stage is checked independently rather than treated as one opaque failure.

| Problem | Likely Cause | Fix |
|---|---|---|
| No traffic reaches a service at all | Discovery returned zero candidates for that service name | Verify the target service registered successfully |
| Traffic is skewed toward one instance | The balancing strategy does not fit the traffic pattern | Adjust the balancing strategy independent of discovery configuration |
| Removed instances still receive occasional traffic | The discovery cache has not refreshed since removal | Reduce the discovery client refresh interval |
| The pipeline seems to fail intermittently | Discovery and balancing were debugged together rather than separately | Isolate each stage with direct queries before assuming the other stage is at fault |

> **Note**
> 
> The discovery plus balancing pipeline stays easy to reason about only when engineers keep checking each stage separately rather than treating the whole thing as one black box.

---

## 12. Testing Performance & Security

### Testing

Verify the candidate list returned by discovery matches expectations before separately verifying the balancer's selection behavior.

### Performance

Both stages rely on a local cache so the combined pipeline stays fast even under heavy call volume.

### Security

Neither stage should expose internal instance addresses to anything outside the trusted internal network.

---

## 13. Best Practices

- Debug discovery and balancing as two separate stages not one
- Tune discovery refresh interval and balancing strategy independently
- Verify candidate lists directly when investigating routing issues
- Keep both dependencies current since they work as one coordinated pipeline
- Test the full pipeline end to end in addition to each stage alone

### Key Takeaway

1. Discovery finds candidates and balancing picks one from them
2. Keeping the two stages conceptually distinct speeds up debugging
3. Both stages rely on local caching to stay fast under load
4. This pipeline is what every load balanced client relies on underneath

