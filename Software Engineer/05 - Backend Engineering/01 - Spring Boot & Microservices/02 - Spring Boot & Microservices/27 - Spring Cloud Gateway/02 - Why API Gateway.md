# Why API Gateway

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-why-api-gateway

*Why API Gateway examines the concrete problems it solves since it delivers fewer client calls simpler clients and centralized control that would otherwise be scattered across every service.*

![What is api gateway covered the single entry point concept while why api gateway examines the concrete problems it solves since it delivers fewer client calls simpler clients and centralized control](../images/spring-boot-microservices-a-to-z-why-api-gateway/1788180480098-306466265.png)

---

## 1. What Problems Does an API Gateway Solve?

It reduces the number of round trips a client must make.

It removes the need for clients to know internal service addresses.

It gives operators one central place to enforce policy.

> 💡 **Definition**
> 
> An API Gateway exists to solve three concrete problems at once by reducing client round trips removing the need for clients to know internal addresses and giving operators one central place to enforce policy.

---

## 2. Why This Matters

Enforcing authentication separately inside every service risks inconsistent rules and duplicated security code.

Enforcing authentication once at the gateway instead guarantees one consistent policy applied before any service is reached.

### What Centralized Enforcement Provides

- One consistent security policy instead of scattered per service rules
- Fewer places where a security gap could accidentally slip in
- Simpler service code since common concerns move upstream
- Faster platform wide policy changes since only one place needs updating

---

## 3. Analogy: A Universal Remote Control

Picture a universal remote control for several devices where one remote replaces five separate ones on the coffee table and the user presses one button instead of hunting for five remotes.

> 💡 **Analogy**
> 
> A universal remote control for several devices lets one remote replace five separate ones on the coffee table. The user presses one button instead of hunting for five remotes every time. An API Gateway gives clients that exact same single point of control.

![A universal remote control for several devices where one remote replaces five separate ones on the coffee table and the user presses one button instead of hunting for five remotes](../images/spring-boot-microservices-a-to-z-why-api-gateway/1788180480725-509170796.png)

---

## 4. Core Concepts

A few core reasons explain exactly why an API Gateway helps a platform.

### 4.1 Fewer Round Trips

It reduces the number of round trips a client must make.

### 4.2 No Internal Address Knowledge Needed

It removes the need for clients to know internal service addresses.

### 4.3 Central Policy Enforcement

It gives operators one central place to enforce policy.

![Core reasons an api gateway helps including it reduces the number of round trips a client must make it removes the need for clients to know internal service addresses and it gives operators one central place to enforce policy](../images/spring-boot-microservices-a-to-z-why-api-gateway/1788180481307-572332545.png)

---

## 5. How It Works

A mobile client needing data from several services shows the round trip savings directly.

1. A mobile client needs data from three different services
2. Without a gateway it makes three separate network calls
3. With a gateway it calls one address and the gateway aggregates or routes
4. Battery life and perceived speed both improve for the client

![Mobile client needing data from three different services without a gateway making three separate network calls with a gateway calling one address and the gateway aggregating or routing so battery life and perceived speed both improve](../images/spring-boot-microservices-a-to-z-why-api-gateway/1788180481912-289920372.png)

---

## 6. Architecture & Components

The benefits of an API Gateway show up across client simplicity operational control and platform evolution.

- Fewer network calls needed by any external client
- One address clients depend on regardless of internal changes
- A single place to add authentication rate limiting and logging
- Freedom for the platform team to reorganize services behind the scenes

| Enforcement Location | Tradeoff |
|---|---|
| Enforcing authentication separately inside every service | Risks inconsistent rules and duplicated security code |
| Enforcing authentication once at the gateway instead | Guarantees one consistent policy applied before any service is reached |

---

## 7. Setup & Configuration

A shared filter applied at the route level demonstrates centralizing a concern at the gateway.

**yaml**

```yaml
spring: cloud: gateway: default-filters: - AddRequestHeader=X-Gateway-Verified, true
```

This exact configuration applies a header to every routed request without touching any individual service.

---

## 8. Basic Implementation

Comparing client code with and without a gateway makes the round trip reduction concrete.

**java**

```java
// Without a gateway a client calls three services directly
// With a gateway the client calls one address
String baseUrl = "https://api.example.com";
restClient.get().uri(baseUrl + "/dashboard").retrieve().body(Dashboard.class);
```

This exact call pattern replaces three separate service calls with one request through the gateway.

---

## 9. Advanced Concepts

Choosing per service enforcement versus gateway level enforcement dramatically affects security consistency.

### 9.1 Per Service Enforcement

Enforcing authentication separately inside every service risks inconsistent rules and duplicated security code.

### 9.2 Gateway Level Enforcement

Enforcing authentication once at the gateway instead guarantees one consistent policy applied before any service is reached.

![Enforcing authentication separately inside every service risking inconsistent rules and duplicated security code compared to enforcing authentication once at the gateway instead guaranteeing one consistent policy applied before any service is reached](../images/spring-boot-microservices-a-to-z-why-api-gateway/1788180482524-809763204.png)

---

## 10. Practical / Real-World Usage

A platform splitting a monolith into many microservices shows exactly why client stability matters.

- A platform splits one monolith into twelve microservices
- External clients still call the same single gateway address
- No existing client integration ever had to change
- The migration happened entirely behind the gateway boundary

![Platform splitting one monolith into twelve microservices with external clients still calling the same single gateway address so no existing client integration ever had to change](../images/spring-boot-microservices-a-to-z-why-api-gateway/1788180483091-622440946.png)

---

## 11. Error Handling & Troubleshooting

Most issues that motivate adopting a gateway trace back to inconsistency across services before it was introduced.

| Problem | Likely Cause | Fix |
|---|---|---|
| Security rules differ subtly between services | Each service implemented authentication independently | Move authentication enforcement to the gateway layer |
| Clients break whenever internal services move | Clients call internal services directly instead of through a gateway | Introduce a gateway as the only address clients depend on |
| Rate limiting behaves inconsistently across endpoints | Each service defines its own separate rate limiting rules | Centralize rate limiting policy at the gateway |
| Mobile clients suffer from excessive battery drain | Multiple separate network calls are made per screen | Reduce round trips by routing or aggregating through the gateway |

> **Note**
> 
> The case for an API Gateway only holds when cross cutting concerns move there rather than staying duplicated behind it out of habit.

---

## 12. Testing Performance & Security

### Testing

Verify a policy enforced at the gateway blocks a request before any internal service is reached.

### Performance

Fewer round trips from the client directly translate into lower perceived latency for end users.

### Security

A gateway centralizing authentication reduces the attack surface compared to many independently secured services.

---

## 13. Best Practices

- Move authentication and rate limiting to the gateway rather than duplicating them
- Design client integrations around the gateway address not internal services
- Reassess which concerns belong at the gateway versus in services
- Track round trip counts as a concrete client experience metric
- Treat the gateway as a first class piece of platform infrastructure

### Key Takeaway

1. An API Gateway earns its place by reducing round trips and centralizing policy
2. Centralized enforcement avoids the inconsistency risk of per service rules
3. Clients gain stability since internal services can change behind the gateway
4. These concrete benefits are why nearly every microservices platform adopts one

