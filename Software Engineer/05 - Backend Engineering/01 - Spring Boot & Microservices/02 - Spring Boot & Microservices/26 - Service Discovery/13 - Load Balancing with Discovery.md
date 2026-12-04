# Load Balancing with Discovery

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-load-balancing-with-discovery

*Load balancing with discovery focuses on how instances are chosen since different strategies spread traffic across instances differently once discovery hands back a list of candidates.*

![Service discovery with Spring Boot covered a working end to end setup while load balancing with discovery focuses on how instances are chosen since different strategies spread traffic across instances differently](../images/spring-boot-microservices-a-to-z-load-balancing-with-discovery/1788180228774-29925893.png)

---

## 1. What is Load Balancing with Discovery?

Discovery provides the candidate instance list each time a call needs to go out.

A balancing strategy picks one instance from that list.

The chosen instance changes as the registry changes over time.

> 💡 **Definition**
> 
> Load balancing with discovery is the combination of a discovery client returning candidate instances and a balancing strategy selecting one so calls automatically adapt as instances come and go.

---

## 2. Why Load Balancing with Discovery Matters

Picking an instance without considering zone or locality can route traffic across expensive or slower cross zone links.

Picking a zone aware instance instead prefers nearby instances before falling back to other zones.

### What Load Balancing with Discovery Provides

- Traffic distribution that automatically follows the current registry state
- Zone awareness that reduces unnecessary cross zone network cost
- No manual rebalancing required as instances scale up or down
- A pluggable strategy layer that can evolve independent of discovery itself

---

## 3. Analogy: A Taxi Dispatcher

Picture a taxi dispatcher assigning rides across available drivers where the dispatcher rotates requests rather than favoring one driver and every driver stays reasonably busy through the shift.

> 💡 **Analogy**
> 
> A taxi dispatcher assigning rides across available drivers rotates requests rather than favoring one driver. Every driver stays reasonably busy through the shift instead of one driver getting overloaded. Load balancing with discovery spreads requests across instances that exact same way.

![A taxi dispatcher assigning rides across available drivers where the dispatcher rotates requests rather than favoring one driver and every driver stays reasonably busy through the shift](../images/spring-boot-microservices-a-to-z-load-balancing-with-discovery/1788180229381-838225202.png)

---

## 4. Core Concepts

A few core ideas define exactly how load balancing with discovery behaves.

### 4.1 Candidate List From Discovery

Discovery provides the candidate instance list each time a call needs to go out.

### 4.2 Strategy Driven Selection

A balancing strategy picks one instance from that list.

### 4.3 Adapting Over Time

The chosen instance changes as the registry changes over time.

![Core load balancing with discovery ideas including discovery provides the candidate instance list each time a balancing strategy picks one instance from that list and the chosen instance changes as the registry changes over time](../images/spring-boot-microservices-a-to-z-load-balancing-with-discovery/1788180229978-841309670.png)

---

## 5. How It Works

Every outgoing discovery driven call repeats the same lookup and selection sequence.

1. A call goes out for order service through the load balanced client
2. The load balancer asks discovery for the current instance list
3. The configured strategy picks one instance from that list
4. The request is sent to whichever instance was chosen

![Call going out for order service through the load balanced client the load balancer asking discovery for the current instance list the configured strategy picking one instance from that list and the request being sent to whichever instance was chosen](../images/spring-boot-microservices-a-to-z-load-balancing-with-discovery/1788180230635-749112337.png)

---

## 6. Architecture & Components

Load balancing with discovery sits directly on top of the discovery client's lookup results.

- The discovery client returning the current candidate instance list
- A balancing strategy such as round robin or zone aware
- Zone metadata attached to each registered instance
- The load balanced client used by business code to make calls

| Selection Approach | Tradeoff |
|---|---|
| Picking an instance without considering zone or locality | Can route traffic across expensive or slower cross zone links |
| Picking a zone aware instance instead | Prefers nearby instances before falling back to other zones |

---

## 7. Setup & Configuration

Enabling zone awareness ties instance selection to the caller's own zone.

**yaml**

```yaml
eureka: instance: metadata-map: zone: us-east-1a
spring: cloud: loadbalancer: zone: us-east-1a
```

This exact configuration tags an instance with its zone and tells the load balancer to prefer same zone instances.

---

## 8. Basic Implementation

The default load balancer strategy needs no extra code beyond the LoadBalanced annotation on the client bean.

**java**

```java
@Bean
@LoadBalanced
public RestClient.Builder restClientBuilder() { return RestClient.builder();
}
```

This exact bean already applies the platform's configured balancing strategy to every discovery driven call it makes.

---

## 9. Advanced Concepts

Choosing zone unaware selection versus zone aware selection dramatically affects network cost and latency.

### 9.1 Zone Unaware Selection

Picking an instance without considering zone or locality can route traffic across expensive or slower cross zone links.

### 9.2 Zone Aware Selection

Picking a zone aware instance instead prefers nearby instances before falling back to other zones.

![Picking an instance without considering zone or locality potentially routing traffic across expensive or slower cross zone links compared to picking a zone aware instance instead preferring nearby instances before falling back to other zones](../images/spring-boot-microservices-a-to-z-load-balancing-with-discovery/1788180231276-479630360.png)

---

## 10. Practical / Real-World Usage

A platform spanning two zones shows exactly how zone aware balancing reduces unnecessary cross zone traffic.

- A platform runs four order service instances across two zones
- Zone aware load balancing prefers instances in the caller own zone
- Cross zone traffic only happens when the local zone is unavailable
- Latency and cross zone network cost both stay lower as a result

![Platform running four order service instances across two zones with zone aware load balancing preferring instances in the caller own zone so cross zone traffic only happens when the local zone is unavailable](../images/spring-boot-microservices-a-to-z-load-balancing-with-discovery/1788180231863-153106318.png)

---

## 11. Error Handling & Troubleshooting

Most load balancing with discovery issues trace back to missing zone metadata or an uneven instance distribution.

| Problem | Likely Cause | Fix |
|---|---|---|
| Zone aware balancing has no effect | Zone metadata was never set on registered instances | Add zone metadata consistently to every instance |
| Traffic stays skewed toward one instance | The chosen strategy does not fit the actual traffic pattern | Switch to a strategy better suited to the traffic shape |
| A whole zone loses traffic during a partial outage | Fallback to other zones was not configured correctly | Verify cross zone fallback behavior in the load balancer configuration |
| Selection ignores newly added instances for a while | The underlying discovery cache has not refreshed yet | Reduce the discovery client refresh interval for faster pickup |

> **Note**
> 
> Load balancing with discovery only behaves as expected when the instance metadata it relies on such as zone is populated consistently across the fleet.

---

## 12. Testing Performance & Security

### Testing

Verify traffic distribution matches the expected pattern for the configured balancing strategy.

### Performance

Zone aware balancing typically improves latency by avoiding unnecessary cross zone hops.

### Security

Zone and other instance metadata should stay limited to routing relevant information rather than anything sensitive.

---

## 13. Best Practices

- Tag every instance with accurate zone metadata
- Choose a balancing strategy that matches actual traffic patterns
- Monitor traffic distribution across instances for unexpected skew
- Test cross zone fallback behavior deliberately not just the happy path
- Keep discovery refresh intervals tight enough for balancing to stay accurate

### Key Takeaway

1. Load balancing with discovery combines a candidate list with a selection strategy
2. Zone awareness helps avoid unnecessary cross zone network cost
3. The chosen instance naturally adapts as the registry changes over time
4. Its accuracy depends entirely on metadata being populated correctly on every instance

