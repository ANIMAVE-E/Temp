# Instance Selection

*Spring Boot & Microservices › Load Balancing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-28-load-balancing/spring-boot-microservices-a-to-z-instance-selection

*Instance selection is the broader question of which strategy to pick since different strategies optimize for different traffic goals rather than one single approach fitting every service equally well.*

![Round robin covered one specific rotating selection strategy while instance selection is the broader question of which strategy to pick since different strategies optimize for different traffic goals](../images/spring-boot-microservices-a-to-z-instance-selection/1788239477250-312441829.png)

---

## 1. What is Instance Selection?

Round robin rotates through instances in fixed order.

Random picks an instance without tracking any order.

Weighted favors instances according to assigned capacity.

> 💡 **Definition**
> 
> Instance selection is the general category of algorithms that decide which single candidate instance handles a given request covering strategies such as round robin random and weighted selection.

---

## 2. Why Instance Selection Strategy Choice Matters

Picking one strategy for every service on the platform without thought ignores that different services have different traffic shapes.

Matching the strategy to each service's actual behavior instead gets noticeably better distribution for each specific service.

### What Deliberate Strategy Choice Provides

- Distribution behavior tuned to each service's actual traffic pattern
- Better handling of instances with different capacity
- A framework for reasoning about tradeoffs rather than guessing
- Flexibility to change strategy per service as needs evolve

---

## 3. Analogy: A Kitchen Manager Assigning Orders

Picture a kitchen manager deciding which chef gets the next order where sometimes it is whoever is free sometimes it is strict rotation and the right rule depends on how the kitchen works.

> 💡 **Analogy**
> 
> A kitchen manager deciding which chef gets the next order sometimes uses whoever is free and sometimes uses strict rotation. The right rule depends on how the kitchen works rather than one fixed rule for every kitchen. Instance selection picks its strategy that exact same situational way.

![A kitchen manager deciding which chef gets the next order where sometimes it is whoever is free sometimes it is strict rotation and the right rule depends on how the kitchen works](../images/spring-boot-microservices-a-to-z-instance-selection/1788239477810-821640577.png)

---

## 4. Core Concepts

A few core strategies cover most instance selection needs.

### 4.1 Round Robin

Round robin rotates through instances in fixed order.

### 4.2 Random

Random picks an instance without tracking any order.

### 4.3 Weighted

Weighted favors instances according to assigned capacity.

![Core instance selection ideas including round robin rotates through instances in fixed order random picks an instance without tracking any order and weighted favors instances according to assigned capacity](../images/spring-boot-microservices-a-to-z-instance-selection/1788239478375-801592745.png)

---

## 5. How It Works

Every strategy consumes the same candidate list but applies a different rule to it.

1. A calling service needs an instance from the candidate list
2. Its configured selection strategy evaluates that candidate list
3. The strategy applies its own rule to pick exactly one instance
4. Different strategies produce different distribution patterns over time

![Calling service needing an instance from the candidate list its configured selection strategy evaluating that candidate list the strategy applying its own rule to pick exactly one instance and different strategies producing different distribution patterns over time](../images/spring-boot-microservices-a-to-z-instance-selection/1788239478959-472411204.png)

---

## 6. Architecture & Components

Spring Cloud LoadBalancer exposes selection strategy as a pluggable ReactiveLoadBalancer implementation.

- RoundRobinLoadBalancer for fixed order rotation
- A random selection implementation for simple stateless picking
- Custom implementations for weighted or otherwise specialized logic
- Per service configuration through LoadBalancerClient scoping the choice

| Strategy Approach | Tradeoff |
|---|---|
| Picking one strategy for every service on the platform without thought | Ignores that different services have different traffic shapes |
| Matching the strategy to each service's actual behavior instead | Gets noticeably better distribution for each specific service |

---

## 7. Setup & Configuration

A custom ReactiveLoadBalancer bean can implement selection logic beyond the built in strategies.

**java**

```java
public class WeightedLoadBalancer implements ReactorLoadBalancer<ServiceInstance> { private final ObjectProvider<ServiceInstanceListSupplier> supplierProvider; public WeightedLoadBalancer(ObjectProvider<ServiceInstanceListSupplier> supplierProvider) { this.supplierProvider = supplierProvider; } public Mono<Response<ServiceInstance>> choose(Request request) { ServiceInstanceListSupplier supplier = supplierProvider.getIfAvailable(); return supplier.get(request).next().map(this::pickByWeight); }
}
```

This exact skeleton shows the extension point every custom instance selection strategy implements.

---

## 8. Basic Implementation

Selecting a strategy per service uses the same LoadBalancerClient scoping pattern regardless of which algorithm is chosen.

**java**

```java
@LoadBalancerClient(name = "order-service", configuration = WeightedBalancerConfig.class)
@SpringBootApplication
public class GatewayApplication { public static void main(String[] args) { SpringApplication.run(GatewayApplication.class, args); }
}
```

This exact annotation scopes a weighted selection strategy to calls against order-service specifically.

---

## 9. Advanced Concepts

Choosing one platform wide strategy versus deliberate per service choice dramatically affects how well distribution matches reality.

### 9.1 One Platform Wide Strategy

Picking one strategy for every service on the platform without thought ignores that different services have different traffic shapes.

### 9.2 Deliberate Per Service Choice

Matching the strategy to each service's actual behavior instead gets noticeably better distribution for each specific service.

![Picking one strategy for every service on the platform without thought ignoring that different services have different traffic shapes compared to matching the strategy to each service's actual behavior instead getting noticeably better distribution for each specific service](../images/spring-boot-microservices-a-to-z-instance-selection/1788239479541-551503923.png)

---

## 10. Practical / Real-World Usage

Two different services with different characteristics show exactly why the right strategy depends on context.

- One service handles short uniform requests across identical instances
- Another service has instances with varying hardware capacity
- Teams pick round robin for the first and weighted for the second
- Each service gets a strategy that fits its own shape

![One service handling short uniform requests across identical instances with another service having instances with varying hardware capacity so teams pick round robin for the first and weighted for the second](../images/spring-boot-microservices-a-to-z-instance-selection/1788239480111-507486517.png)

---

## 11. Error Handling & Troubleshooting

Most instance selection issues trace back to a strategy that does not fit the service it was applied to.

| Problem | Likely Cause | Fix |
|---|---|---|
| A weaker instance is overwhelmed under the current strategy | The strategy does not account for uneven instance capacity | Switch to a weighted or capacity aware selection strategy |
| Distribution feels random when consistency was expected | A random strategy was applied where round robin was intended | Verify the configured strategy matches the intended behavior |
| A custom strategy never activates for a target service | The LoadBalancerClient scoping targets the wrong service name | Confirm the scoping annotation matches the intended service exactly |
| Selection behavior differs unexpectedly across environments | Strategy configuration was not applied consistently everywhere | Standardize strategy configuration across every environment |

> **Note**
> 
> Instance selection only delivers good distribution when the chosen strategy matches the real characteristics of the instances it is applied to.

---

## 12. Testing Performance & Security

### Testing

Verify each configured strategy produces the distribution pattern it is expected to under representative traffic.

### Performance

Selection strategies range from nearly free such as round robin to slightly more costly such as weighted computation.

### Security

Instance selection logic itself carries limited direct security risk beyond correctly excluding unhealthy instances.

---

## 13. Best Practices

- Choose a strategy deliberately based on each service's actual traffic shape
- Prefer round robin as a safe default for uniform instances
- Use weighted or capacity aware strategies for uneven instance sizing
- Test strategy behavior directly rather than assuming correctness
- Revisit strategy choice as a service's instance profile changes over time

### Key Takeaway

1. Instance selection covers the family of algorithms deciding which candidate wins
2. Round robin random and weighted each fit different situations
3. Deliberate per service choice beats a single fixed platform wide default
4. The next topics build on this by adding health awareness to selection

