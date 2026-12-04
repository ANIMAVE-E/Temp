# Health-aware Selection

*Spring Boot & Microservices › Load Balancing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-28-load-balancing/spring-boot-microservices-a-to-z-health-aware-selection

*Health-aware selection filters the candidate list before that choice happens so only healthy instances are ever offered to the strategy regardless of which selection algorithm runs afterward.*

![Instance selection covered how a strategy chooses among candidates while health aware selection filters the candidate list before that choice happens since only healthy instances are ever offered to the strategy](../images/spring-boot-microservices-a-to-z-health-aware-selection/1788239554821-30808444.png)

---

## 1. What is Health-aware Selection?

Health checks continuously monitor each candidate instance.

Unhealthy instances are excluded before any strategy runs.

The remaining healthy list is what selection chooses from.

> 💡 **Definition**
> 
> Health-aware selection is a filtering step that removes unhealthy instances from the candidate list before any selection strategy runs so only healthy instances are ever eligible to receive traffic.

---

## 2. Why Health-aware Selection Matters

Letting the selection strategy pick from every registered instance risks routing traffic to an instance that is alive but not serving well.

Filtering by health before selection runs instead keeps traffic away from instances that are struggling right now.

### What Health-aware Selection Provides

- Protection from routing traffic toward a struggling instance
- Faster automatic recovery from a partial instance degradation
- A cleaner separation between registration health and serving health
- Confidence that any strategy applied afterward only sees viable candidates

---

## 3. Analogy: A Taxi Dispatcher Checking Vehicles

Picture a taxi dispatcher only assigning rides to running vehicles where a broken down car is removed from the available list immediately and the dispatcher never even considers it when picking the next ride.

> 💡 **Analogy**
> 
> A taxi dispatcher only assigning rides to running vehicles has a broken down car removed from the available list immediately. The dispatcher never even considers it when picking the next ride regardless of how the assignment logic works. Health-aware selection filters instances that exact same protective way.

![A taxi dispatcher only assigning rides to running vehicles where a broken down car is removed from the available list immediately and the dispatcher never even considers it when picking the next ride](../images/spring-boot-microservices-a-to-z-health-aware-selection/1788239555411-824151582.png)

---

## 4. Core Concepts

A few core ideas define exactly how health-aware selection behaves.

### 4.1 Continuous Health Checks

Health checks continuously monitor each candidate instance.

### 4.2 Exclusion Before Selection

Unhealthy instances are excluded before any strategy runs.

### 4.3 A Filtered Candidate List

The remaining healthy list is what selection chooses from.

![Core health aware selection ideas including health checks continuously monitor each candidate instance unhealthy instances are excluded before any strategy runs and the remaining healthy list is what selection chooses from](../images/spring-boot-microservices-a-to-z-health-aware-selection/1788239555983-578019056.png)

---

## 5. How It Works

A filtering step runs between discovery's raw list and the selection strategy's final choice.

1. Discovery returns the full list of registered instances
2. A health filtering supplier checks each instance's current status
3. Instances failing the health check are dropped from the list
4. The selection strategy only sees the remaining healthy instances

![Discovery returning the full list of registered instances a health filtering supplier checking each instance's current status instances failing the health check being dropped from the list and the selection strategy only seeing the remaining healthy instances](../images/spring-boot-microservices-a-to-z-health-aware-selection/1788239556574-942814432.png)

---

## 6. Architecture & Components

Health-aware selection is implemented as a decorator around the base discovery supplied candidate list.

- A HealthCheckServiceInstanceListSupplier wrapping the base supplier
- A configured health check path polled against each instance
- A filtering step removing failing instances before selection
- Integration with any downstream selection strategy transparently

| Filtering Approach | Tradeoff |
|---|---|
| Letting the selection strategy pick from every registered instance | Risks routing traffic to an instance that is alive but not serving well |
| Filtering by health before selection runs instead | Keeps traffic away from instances that are struggling right now |

---

## 7. Setup & Configuration

Wrapping the discovery supplier with health checks activates health-aware filtering.

**java**

```java
@Bean
public ServiceInstanceListSupplier discoveryClientServiceInstanceListSupplier( ConfigurableApplicationContext context) { return ServiceInstanceListSupplier.builder().withDiscoveryClient().withHealthChecks().build(context);
}
```

This exact bean filters out unhealthy instances before any selection strategy ever evaluates the candidate list.

---

## 8. Basic Implementation

The health check path polled against each candidate can be customized to match a service's actual health endpoint.

**yaml**

```yaml
spring: cloud: loadbalancer: health-check: path: default: /actuator/health interval: 5s
```

This exact configuration polls each candidate's actuator health endpoint every five seconds to keep the filtered list current.

---

## 9. Advanced Concepts

Choosing unfiltered selection versus health filtered selection dramatically affects how well a platform avoids struggling instances.

### 9.1 Unfiltered Selection

Letting the selection strategy pick from every registered instance risks routing traffic to an instance that is alive but not serving well.

### 9.2 Health Filtered Selection

Filtering by health before selection runs instead keeps traffic away from instances that are struggling right now.

![Letting the selection strategy pick from every registered instance risking routing traffic to an instance that is alive but not serving well compared to filtering by health before selection runs instead keeping traffic away from instances that are struggling right now](../images/spring-boot-microservices-a-to-z-health-aware-selection/1788239557157-547139398.png)

---

## 10. Practical / Real-World Usage

An instance failing its health endpoint shows exactly how quickly health-aware selection protects traffic.

- One order service instance starts failing its health endpoint
- Health-aware selection removes it from the candidate list within seconds
- New traffic flows only to the remaining healthy instances
- The struggling instance gets a chance to recover without added load

![Order service instance starting to fail its health endpoint with health aware selection removing it from the candidate list within seconds so new traffic flows only to the remaining healthy instances](../images/spring-boot-microservices-a-to-z-health-aware-selection/1788239557725-820268354.png)

---

## 11. Error Handling & Troubleshooting

Most health-aware selection issues trace back to a misconfigured health check path or polling interval.

| Problem | Likely Cause | Fix |
|---|---|---|
| A healthy instance never receives traffic | The configured health check path does not match its actual endpoint | Verify the health check path matches the service's real endpoint |
| A struggling instance keeps receiving traffic for too long | The polling interval is too long for the desired reaction speed | Reduce the health check interval to detect problems faster |
| Every instance appears unhealthy simultaneously | A shared dependency the health check itself relies on failed | Investigate whether the health check has a shared point of failure |
| Health filtering adds noticeable latency | Health checks are synchronous and block the selection path | Ensure health check polling runs asynchronously in the background |

> **Note**
> 
> Health-aware selection only protects traffic when the configured health check path reflects genuine serving readiness rather than a shallow always healthy response.

---

## 12. Testing Performance & Security

### Testing

Simulate an instance failing its health check and verify it is excluded from new selection decisions.

### Performance

Background polling keeps health-aware filtering from adding latency to the hot request path.

### Security

Health check endpoints should avoid exposing sensitive internal diagnostic details to unauthenticated callers.

---

## 13. Best Practices

- Use a health check that reflects genuine serving readiness not just process uptime
- Poll health checks asynchronously to avoid adding request latency
- Tune the polling interval to match how quickly failures need detecting
- Combine health-aware selection with any downstream selection strategy
- Monitor health check failures as an early signal of instance degradation

### Key Takeaway

1. Health-aware selection filters the candidate list before any strategy runs
2. It protects traffic from instances that are alive but not serving well
3. Background polling keeps the filtering current without adding latency
4. It works transparently underneath whichever selection strategy a service uses

