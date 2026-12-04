# Spring Cloud LoadBalancer

*Spring Boot & Microservices › Load Balancing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-28-load-balancing/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer-m28

*Spring Cloud LoadBalancer is the concrete library implementing both client-side and server-side balancing patterns and it replaced the older Netflix Ribbon project as the default choice across the Spring Cloud ecosystem.*

![Client and server side covered two general balancing patterns while Spring Cloud LoadBalancer is the concrete library implementing both since it replaced the older Netflix Ribbon project as the default choice](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer-m28/1788239208452-996492034.png)

---

## 1. What is Spring Cloud LoadBalancer?

A ServiceInstanceListSupplier provides the candidate instances.

A ReactiveLoadBalancer implements the actual selection algorithm.

It integrates directly with load balanced RestClients and Feign.

> 💡 **Definition**
> 
> Spring Cloud LoadBalancer is the library that supplies candidate instances through a ServiceInstanceListSupplier and selects among them through a ReactiveLoadBalancer integrating directly with load balanced RestClients and Feign clients.

---

## 2. Why Spring Cloud LoadBalancer Matters

Staying on the older Ribbon library for existing projects misses out on reactive support and ongoing maintenance.

Migrating to Spring Cloud LoadBalancer instead gains reactive support and aligns with the actively maintained default.

### What Spring Cloud LoadBalancer Provides

- Native reactive support unlike its predecessor Ribbon
- Ongoing maintenance as the actively supported default choice
- A pluggable ServiceInstanceListSupplier for custom candidate filtering
- Seamless integration with existing LoadBalanced client code

---

## 3. Analogy: A Modern Traffic Signal Controller

Picture a modern traffic signal controller replacing a manual traffic cop where both direct traffic at an intersection toward the same goal and the newer system is more reliable and easier to maintain.

> 💡 **Analogy**
> 
> A modern traffic signal controller replacing a manual traffic cop has both direct traffic at an intersection toward the same goal. The newer system is more reliable and easier to maintain over the long run. Spring Cloud LoadBalancer replaced Ribbon that exact same evolutionary way.

![A modern traffic signal controller replacing a manual traffic cop where both direct traffic at an intersection toward the same goal and the newer system is more reliable and easier to maintain](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer-m28/1788239209193-421475460.png)

---

## 4. Core Concepts

A few core ideas define exactly how Spring Cloud LoadBalancer is structured.

### 4.1 ServiceInstanceListSupplier

A ServiceInstanceListSupplier provides the candidate instances.

### 4.2 ReactiveLoadBalancer

A ReactiveLoadBalancer implements the actual selection algorithm.

### 4.3 Client Integration

It integrates directly with load balanced RestClients and Feign.

![Core spring cloud loadbalancer ideas including a service instance list supplier provides the candidate instances a reactive load balancer implements the actual selection algorithm and it integrates directly with load balanced rest clients and feign](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer-m28/1788239209864-674069073.png)

---

## 5. How It Works

Candidate supply and algorithm selection work together for every balanced call.

1. A load balanced client needs to call a service by name
2. The ServiceInstanceListSupplier fetches candidates from discovery
3. The ReactiveLoadBalancer applies its selection algorithm
4. The chosen instance receives the actual forwarded request

![Load balanced client needing to call a service by name the service instance list supplier fetching candidates from discovery the reactive load balancer applying its selection algorithm and the chosen instance receiving the actual forwarded request](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer-m28/1788239210519-995249417.png)

---

## 6. Architecture & Components

Spring Cloud LoadBalancer separates candidate supply from selection algorithm as two distinct pluggable pieces.

- ServiceInstanceListSupplier beans supplying candidate instances
- ReactiveLoadBalancer implementations such as RoundRobinLoadBalancer
- Integration hooks for LoadBalanced RestClient and Feign clients
- Per service configuration through LoadBalancerClient

| Library Choice | Tradeoff |
|---|---|
| Staying on the older Ribbon library for existing projects | Misses out on reactive support and ongoing maintenance |
| Migrating to Spring Cloud LoadBalancer instead | Gains reactive support and aligns with the actively maintained default |

---

## 7. Setup & Configuration

Adding the loadbalancer starter is the only step needed for most services since it is the Spring Cloud default.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-loadbalancer'
}
```

This exact dependency enables Spring Cloud LoadBalancer automatically for every LoadBalanced client bean in the application.

---

## 8. Basic Implementation

A custom ServiceInstanceListSupplier can filter candidates before the balancer ever selects among them.

**java**

```java
@Bean
public ServiceInstanceListSupplier discoveryClientServiceInstanceListSupplier( ConfigurableApplicationContext context) { return ServiceInstanceListSupplier.builder().withDiscoveryClient().withHealthChecks().build(context);
}
```

This exact bean wraps the standard discovery backed supplier with health check filtering before the load balancer picks an instance.

---

## 9. Advanced Concepts

Choosing to stay on Ribbon versus migrating dramatically affects long term maintainability and reactive compatibility.

### 9.1 Staying On Ribbon

Staying on the older Ribbon library for existing projects misses out on reactive support and ongoing maintenance.

### 9.2 Migrating To Spring Cloud LoadBalancer

Migrating to Spring Cloud LoadBalancer instead gains reactive support and aligns with the actively maintained default.

![Staying on the older Ribbon library for existing projects missing out on reactive support and ongoing maintenance compared to migrating to Spring Cloud LoadBalancer instead gaining reactive support and aligning with the actively maintained default](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer-m28/1788239211212-266727577.png)

---

## 10. Practical / Real-World Usage

A team upgrading an older Ribbon based service shows exactly how smooth the migration to Spring Cloud LoadBalancer can be.

- A team upgrades an older service still configured for Ribbon
- Switching to Spring Cloud LoadBalancer needs no business code changes
- The LoadBalanced annotation keeps working exactly as before
- Only the underlying dependency changed

![Team upgrading an older service still configured for Ribbon with switching to Spring Cloud LoadBalancer needing no business code changes so the load balanced annotation keeps working exactly as before](../images/spring-boot-microservices-a-to-z-spring-cloud-loadbalancer-m28/1788239211869-889208239.png)

---

## 11. Error Handling & Troubleshooting

Most Spring Cloud LoadBalancer issues trace back to a missing dependency or a supplier that returns no candidates.

| Problem | Likely Cause | Fix |
|---|---|---|
| Load balanced calls fail with no available instances | The ServiceInstanceListSupplier returned an empty candidate list | Verify discovery registration and health check filtering are correct |
| Both Ribbon and Spring Cloud LoadBalancer are on the classpath | An old Ribbon dependency was never removed during migration | Remove the legacy Ribbon dependency to avoid conflicting behavior |
| A custom selection algorithm never activates | The ReactiveLoadBalancer bean was not scoped to the right service | Verify the LoadBalancerClient configuration targets the correct service name |
| Balancing feels inconsistent across reactive and blocking calls | Different client types were configured with different balancer setups | Standardize load balancer configuration across all client types |

> **Note**
> 
> Spring Cloud LoadBalancer only behaves predictably when legacy Ribbon dependencies are fully removed rather than left coexisting on the classpath.

---

## 12. Testing Performance & Security

### Testing

Verify balanced calls spread across instances and that health check filtering excludes unhealthy candidates.

### Performance

Reactive support means the library adds minimal overhead even under high concurrency compared to blocking alternatives.

### Security

Keeping the library up to date matters since it sits in the critical path of every internal service to service call.

---

## 13. Best Practices

- Remove legacy Ribbon dependencies fully when migrating
- Enable health check filtering in the ServiceInstanceListSupplier
- Scope custom configuration to specific services using LoadBalancerClient
- Keep the loadbalancer dependency version current with the platform
- Test balancing behavior explicitly rather than assuming defaults are sufficient

### Key Takeaway

1. Spring Cloud LoadBalancer is the concrete library behind client and server side balancing patterns
2. It separates candidate supply from selection algorithm as pluggable pieces
3. It replaced Ribbon as the actively maintained reactive capable default
4. Migration typically needs no changes to existing LoadBalanced client code

