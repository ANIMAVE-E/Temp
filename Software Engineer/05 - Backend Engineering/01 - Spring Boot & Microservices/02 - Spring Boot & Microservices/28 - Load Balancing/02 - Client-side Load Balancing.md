# Client-side Load Balancing

*Spring Boot & Microservices › Load Balancing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-28-load-balancing/spring-boot-microservices-a-to-z-client-side-load-balancing

*Client-side load balancing focuses on the strategy decision itself so the calling service runs that decision logic inside its own process instead of delegating instance selection to any intermediary.*

![What is load balancing covered the general idea of spreading traffic while client side load balancing focuses on the strategy decision itself since the calling service runs that decision logic inside its own process](../images/spring-boot-microservices-a-to-z-client-side-load-balancing/1788182190598-231960075.png)

---

## 1. What is Client-side Load Balancing?

A strategy such as round robin runs inside the calling service.

No intermediary hop sits between the decision and the call.

Each calling instance makes its own independent selection.

> 💡 **Definition**
> 
> Client-side load balancing is the execution of an instance selection strategy directly inside the calling service so the decision and the outgoing call both happen without any intermediary hop.

---

## 2. Why Client-side Load Balancing Matters

Using the same fixed strategy for every different calling service ignores that different callers might need different selection logic.

Configuring the strategy per calling service instead lets each service tune selection to its own traffic pattern.

### What Client-side Load Balancing Provides

- Lower latency since no extra network hop sits between decision and call
- Per service tuning of the selection strategy where it matters
- No shared intermediary that could become a bottleneck or failure point
- Direct visibility for the caller into which instance handled a request

---

## 3. Analogy: A Driver Choosing A Toll Lane

Picture a driver choosing which of several open toll lanes to enter where the driver picks a lane without anyone directing them to one and the choice happens inside the driver's own car not at the toll booth.

> 💡 **Analogy**
> 
> A driver choosing which of several open toll lanes to enter picks a lane without anyone directing them to one. The choice happens inside the driver's own car not at the toll booth itself. Client-side load balancing makes an instance selection decision that exact same self contained way.

![A driver choosing which of several open toll lanes to enter where the driver picks a lane without anyone directing them to one and the choice happens inside the driver's own car not at the toll booth](../images/spring-boot-microservices-a-to-z-client-side-load-balancing/1788182191252-310750010.png)

---

## 4. Core Concepts

A few core ideas define exactly how client-side load balancing behaves.

### 4.1 An In Process Strategy

A strategy such as round robin runs inside the calling service.

### 4.2 No Intermediary Hop

No intermediary hop sits between the decision and the call.

### 4.3 Independent Selection Per Caller

Each calling instance makes its own independent selection.

![Core client side load balancing ideas including a strategy such as round robin runs inside the calling service no intermediary hop sits between the decision and the call and each calling instance makes its own independent selection](../images/spring-boot-microservices-a-to-z-client-side-load-balancing/1788182191893-302782682.png)

---

## 5. How It Works

The selection strategy and the outgoing call both happen inside the caller with nothing in between.

1. A calling service needs to reach the payment service
2. Its embedded balancer applies its configured selection strategy
3. That strategy picks one instance from the current candidate list
4. The request goes directly to that instance with no extra hop

![Calling service needing to reach the payment service its embedded balancer applying its configured selection strategy that strategy picking one instance from the current candidate list and the request going directly to that instance with no extra hop](../images/spring-boot-microservices-a-to-z-client-side-load-balancing/1788182192520-376775549.png)

---

## 6. Architecture & Components

Client-side load balancing embeds every moving part directly inside the calling service.

- A configured balancing strategy such as round robin or weighted
- A candidate instance list supplied by the discovery client
- An in process decision step with no network round trip of its own
- Per service configuration overriding the platform default strategy

| Strategy Scope | Tradeoff |
|---|---|
| Using the same fixed strategy for every different calling service | Ignores that different callers might need different selection logic |
| Configuring the strategy per calling service instead | Lets each service tune selection to its own traffic pattern |

---

## 7. Setup & Configuration

A per service balancer configuration class overrides the default strategy for one specific target service.

**java**

```java
@Configuration
public class PaymentServiceLoadBalancerConfig { @Bean public ReactorLoadBalancer<ServiceInstance> reactorServiceInstanceLoadBalancer( Environment environment, LoadBalancerClientFactory factory) { String name = environment.getProperty(LoadBalancerClientFactory.PROPERTY_NAME); return new RoundRobinLoadBalancer( factory.getLazyProvider(name, ServiceInstanceListSupplier.class), name); }
}
```

This exact configuration applies a round robin strategy scoped specifically to calls targeting the payment service.

---

## 8. Basic Implementation

The LoadBalancerClient annotation activates the custom strategy only for the annotated target service.

**java**

```java
@LoadBalancerClient(name = "payment-service", configuration = PaymentServiceLoadBalancerConfig.class)
@SpringBootApplication
public class OrderServiceApplication { public static void main(String[] args) { SpringApplication.run(OrderServiceApplication.class, args); }
}
```

This exact annotation scopes the custom balancing configuration to calls against payment-service only.

---

## 9. Advanced Concepts

Choosing a fixed platform wide strategy versus per service configuration dramatically affects how well balancing fits real traffic patterns.

### 9.1 A Fixed Platform Wide Strategy

Using the same fixed strategy for every different calling service ignores that different callers might need different selection logic.

### 9.2 Per Service Configuration

Configuring the strategy per calling service instead lets each service tune selection to its own traffic pattern.

![Using the same fixed strategy for every different calling service ignoring that different callers might need different selection logic compared to configuring the strategy per calling service instead letting each service tune selection to its own traffic pattern](../images/spring-boot-microservices-a-to-z-client-side-load-balancing/1788182193128-511640869.png)

---

## 10. Practical / Real-World Usage

The order service calling payment service at high volume shows exactly why client-side balancing keeps latency low.

- The order service calls payment service hundreds of times per second
- Its embedded balancer spreads those calls with no extra network hop
- Latency stays lower than if a router sat between them
- Every call reaches an instance with the minimum possible overhead

![Order service calling payment service hundreds of times per second with its embedded balancer spreading those calls with no extra network hop so latency stays lower than if a router sat between them](../images/spring-boot-microservices-a-to-z-client-side-load-balancing/1788182193755-247685059.png)

---

## 11. Error Handling & Troubleshooting

Most client-side load balancing issues trace back to a stale candidate list or a strategy mismatch.

| Problem | Likely Cause | Fix |
|---|---|---|
| Traffic stays skewed toward a small subset of instances | The chosen strategy does not fit the actual traffic pattern | Switch to a strategy that better matches real traffic behavior |
| Newly scaled instances receive no traffic for a while | The local candidate list has not refreshed recently | Reduce the discovery client refresh interval for faster pickup |
| A custom strategy configuration has no effect | The LoadBalancerClient annotation targets the wrong service name | Verify the annotation's name matches the intended target service exactly |
| Different services show inconsistent balancing behavior | Strategy configuration was applied inconsistently across services | Standardize strategy configuration unless a genuine difference is needed |

> **Note**
> 
> Client-side load balancing only performs well when its candidate instance list stays reasonably fresh since a stale list undermines even the best selection strategy.

---

## 12. Testing Performance & Security

### Testing

Verify traffic spreads across instances according to the configured strategy under realistic load.

### Performance

Client-side load balancing avoids the extra network hop a server-side router would add keeping latency lower for high volume internal calls.

### Security

Every calling instance embeds the same balancing logic so security patches to that logic must be rolled out consistently across all callers.

---

## 13. Best Practices

- Choose a balancing strategy that matches each service's real traffic pattern
- Keep discovery refresh intervals tight enough for balancing accuracy
- Scope custom strategies to specific target services rather than globally
- Monitor per instance traffic distribution for unexpected imbalance
- Prefer client-side balancing for latency sensitive internal calls

### Key Takeaway

1. Client-side load balancing runs the selection strategy inside the caller
2. It avoids the extra network hop a server-side router would introduce
3. Strategy can be configured per target service for better fit
4. It complements the gateway level balancing 27

