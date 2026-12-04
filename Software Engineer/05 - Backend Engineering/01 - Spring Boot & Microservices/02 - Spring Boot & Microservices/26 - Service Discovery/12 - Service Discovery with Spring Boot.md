# Service Discovery with Spring Boot

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-service-discovery-with-spring-boot

*Service discovery with Spring Boot ties every earlier piece into one working setup where a full example shows server and clients running together instead of each concept staying isolated on its own.*

![Eureka dashboard covered operator visibility into the registry while service discovery with Spring Boot ties every piece into one working setup since a full example shows server and clients running together](../images/spring-boot-microservices-a-to-z-service-discovery-with-spring-boot/1788180156130-715942691.png)

---

## 1. What is Service Discovery with Spring Boot?

A Eureka server project runs as the shared registry for the whole platform.

Each business service runs as a Eureka client registering against that server.

A load balanced RestClient ties lookup and calls together for business logic.

> 💡 **Definition**
> 
> Service discovery with Spring Boot is the end to end combination of a running Eureka server plus Eureka client services plus a load balanced client used together to make discovery driven calls work in practice.

---

## 2. Why This End To End Setup Matters

Wiring discovery into only one service as a proof of concept leaves every other service still on hardcoded addresses.

Wiring discovery consistently across every service instead gives the platform one uniform discovery driven calling pattern.

### What Full Setup Provides

- A working reference other services can be modeled after
- Consistency across every service instead of mixed calling styles
- Confidence that discovery works before wider rollout
- A concrete starting point for onboarding new services

---

## 3. Analogy: Assembling A Furniture Kit

Picture assembling a furniture kit from separate parts into one piece where each piece makes sense only once it is put together and the finished furniture is what gets used.

> 💡 **Analogy**
> 
> Assembling a furniture kit from separate parts into one piece has each piece make sense only once it is put together. The finished furniture is what gets used rather than the individual parts sitting apart. Service discovery with Spring Boot is that same assembly step for registry client and load balancer.

![Assembling a furniture kit from separate parts into one piece where each piece makes sense only once it is put together and the finished furniture is what gets used](../images/spring-boot-microservices-a-to-z-service-discovery-with-spring-boot/1788180157057-316777073.png)

---

## 4. Core Concepts

A few core ideas define exactly what a working end to end setup looks like.

### 4.1 The Shared Registry

A Eureka server project runs as the shared registry for the whole platform.

### 4.2 Registered Business Services

Each business service runs as a Eureka client registering against that server.

### 4.3 Discovery Driven Calls

A load balanced RestClient ties lookup and calls together for business logic.

![Core end to end setup ideas including a Eureka server project runs as the shared registry each business service runs as a Eureka client and a load balanced rest client ties lookup and calls together](../images/spring-boot-microservices-a-to-z-service-discovery-with-spring-boot/1788180157773-414480990.png)

---

## 5. How It Works

Startup order and registration flow the same way across every service in a working setup.

1. The Eureka server project starts first and opens its dashboard
2. The order service starts and registers against that server
3. The payment service starts and registers the same way
4. The order service calls payment service by name through discovery

![Eureka server project starting first and opening its dashboard the order service starting and registering against that server the payment service starting and registering the same way and the order service calling payment service by name](../images/spring-boot-microservices-a-to-z-service-discovery-with-spring-boot/1788180158446-739335003.png)

---

## 6. Architecture & Components

A working end to end setup pulls together every piece covered earlier in this module.

- One Eureka server application as the registry
- Multiple business services each embedding a Eureka client
- Load balanced RestClient beans used for outgoing calls
- The dashboard used to confirm every service registered

| Rollout Approach | Tradeoff |
|---|---|
| Wiring discovery into only one service as a proof of concept | Leaves every other service still on hardcoded addresses |
| Wiring discovery consistently across every service instead | Gives the platform one uniform discovery driven calling pattern |

---

## 7. Setup & Configuration

Each business service needs the same client dependency and registry address configuration.

**yaml**

```yaml
spring: application: name: order-service
eureka: client: service-url: defaultZone: http://localhost:8761/eureka
```

This exact configuration is repeated with a different application name for every business service joining the platform.

---

## 8. Basic Implementation

The load balanced client bean is what lets business code call another service by name.

**java**

```java
@Bean
@LoadBalanced
public RestClient.Builder restClientBuilder() { return RestClient.builder();
} public PaymentResult charge(Order order) { return restClientBuilder.build().post().uri("http://payment-service/charges").body(order).retrieve().body(PaymentResult.class);
}
```

This exact code lets the order service call payment-service purely by name relying entirely on discovery underneath.

---

## 9. Advanced Concepts

Choosing a partial rollout versus consistent rollout dramatically affects long term platform coherence.

### 9.1 Partial Rollout

Wiring discovery into only one service as a proof of concept leaves every other service still on hardcoded addresses.

### 9.2 Consistent Rollout

Wiring discovery consistently across every service instead gives the platform one uniform discovery driven calling pattern.

![Wiring discovery into only one service as a proof of concept leaving every other service still on hardcoded addresses compared to wiring discovery consistently across every service instead giving one uniform calling pattern](../images/spring-boot-microservices-a-to-z-service-discovery-with-spring-boot/1788180159125-156191461.png)

---

## 10. Practical / Real-World Usage

A three service local setup shows exactly how discovery driven calling behaves once instances scale.

- A three service setup runs Eureka server order and payment together
- The order service scales to three instances locally
- Payment service calls spread across all three automatically
- No configuration changed anywhere when the extra instances joined

![Three service setup running Eureka server order and payment together with the order service scaling to three instances locally so payment service calls spread across all three automatically](../images/spring-boot-microservices-a-to-z-service-discovery-with-spring-boot/1788180160327-518910541.png)

---

## 11. Error Handling & Troubleshooting

Most end to end discovery issues trace back to a service missing from the dashboard or a naming mismatch.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service never shows up on the dashboard | Its registry service url points at the wrong server address | Verify every service points at the same Eureka server url |
| A load balanced call fails with an unknown host error | The target service name in the uri does not match its registered name | Match the uri's host segment exactly to the target's spring application name |
| Calls succeed locally but fail after deployment | Deployment environment points services at a different registry | Confirm registry address configuration per environment |
| Only one instance out of several ever receives traffic | The load balanced client was not used for that call | Verify the RestClient bean used for the call is the load balanced one |

> **Note**
> 
> This end to end setup only pays off once every service in the platform follows the same discovery pattern rather than mixing discovery driven and hardcoded calls.

---

## 12. Testing Performance & Security

### Testing

Verify a full local run of server plus multiple services completes a discovery driven call end to end.

### Performance

Once the local registry cache warms up call performance matches direct calls closely since lookup adds negligible overhead.

### Security

Every service in the setup should reach the registry over the internal network only never across a public boundary.

---

## 13. Best Practices

- Give every service a clear consistent spring application name
- Roll discovery out consistently across every service rather than partially
- Use the dashboard to confirm registration before testing calls
- Keep registry address configuration consistent and environment aware
- Always use the load balanced client for cross service calls

### Key Takeaway

1. Service discovery with Spring Boot combines server client and load balanced calls into one working setup
2. Consistent rollout across every service avoids mixed calling patterns
3. The dashboard is the fastest way to confirm the setup is working
4. This end to end pattern is the foundation the rest of the platform builds on

