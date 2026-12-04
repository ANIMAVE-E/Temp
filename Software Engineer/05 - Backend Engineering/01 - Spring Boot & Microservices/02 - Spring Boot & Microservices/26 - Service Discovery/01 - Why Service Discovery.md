# Why Service Discovery

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-why-service-discovery

*Service discovery tracks live instance locations automatically so callers always reach a healthy running instance instead of relying on static host and port configuration that breaks as instances scale.*

![Static host and port configuration breaking as instances scale while service discovery tracks live instance locations automatically so callers always reach a healthy running instance](../images/spring-boot-microservices-a-to-z-why-service-discovery/1788179363035-936655951.png)

---

## 1. What is Service Discovery?

Instances register themselves the moment they start up.

A registry tracks every currently healthy instance across the platform.

Callers look up instances by service name rather than by a fixed address.

> 💡 **Definition**
> 
> Service discovery is the mechanism by which running instances register themselves with a shared registry so callers can look up healthy instances by service name instead of relying on a hardcoded address.

---

## 2. Why Service Discovery Matters

Hardcoding instance addresses in every calling service breaks the moment an instance restarts on a new address.

Querying a registry at call time instead always returns whichever instances are healthy right now.

### What Service Discovery Provides

- Automatic tracking of every instance as it starts and stops
- No manual configuration updates when instances move or scale
- Callers always reach a currently healthy instance
- A foundation that client side load balancing builds directly on top of

---

## 3. Analogy: A Directory Assistance Operator

Picture a directory assistance operator where callers ask for a business by name not by phone number and the operator always has the current number on file.

> 💡 **Analogy**
> 
> A directory assistance operator lets callers ask for a business by name not by phone number. The operator always has the current number on file even after the business moves. Service discovery lets calling services reach the right instance that exact same way.

![A directory assistance operator where callers ask for a business by name not by phone number and the operator always has the current number on file](../images/spring-boot-microservices-a-to-z-why-service-discovery/1788179363613-36130424.png)

---

## 4. Core Concepts

A few core ideas define exactly how service discovery behaves.

### 4.1 Self Registration

Instances register themselves the moment they start up.

### 4.2 The Registry

A registry tracks every currently healthy instance across the platform.

### 4.3 Lookup By Name

Callers look up instances by service name rather than by a fixed address.

![Core service discovery ideas including instances register themselves when they start up a registry tracks every currently healthy instance and callers look up instances by service name not address](../images/spring-boot-microservices-a-to-z-why-service-discovery/1788179364198-492277217.png)

---

## 5. How It Works

Registration and lookup work together as one continuous cycle.

1. A service instance starts up and registers with the registry
2. The instance sends periodic heartbeats to stay listed
3. A caller asks the registry for healthy instances of a service
4. The caller picks one instance and sends the request directly

![Service instance starting up and registering with the registry sending periodic heartbeats to stay listed a caller asking the registry for healthy instances and the caller picking one instance and sending the request directly](../images/spring-boot-microservices-a-to-z-why-service-discovery/1788179364796-800585596.png)

---

## 6. Architecture & Components

Service discovery sits between every calling service and every instance it might need to reach.

- A registry server holding the current list of instances per service
- A registration client embedded in each service instance
- A heartbeat mechanism proving an instance is still healthy
- A lookup client used by callers before sending a request

| Approach | Tradeoff |
|---|---|
| Hardcoding instance addresses in every calling service | Breaks the moment an instance restarts on a new address |
| Querying a registry at call time instead | Always returns whichever instances are healthy right now |

---

## 7. Setup & Configuration

A discovery client dependency is the starting point for any service that wants to register or look up instances.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-netflix-eureka-client'
}
```

This exact dependency lets a Spring Boot service register itself with a Eureka style registry with almost no extra code.

---

## 8. Basic Implementation

Pointing an instance at the registry address is enough to start registering.

**yaml**

```yaml
eureka: client: service-url: defaultZone: http://localhost:8761/eureka
```

This exact configuration tells the instance where the registry lives so it can register and send heartbeats automatically.

---

## 9. Advanced Concepts

Choosing hardcoded addresses versus registry driven lookup dramatically affects how a platform scales.

### 9.1 Hardcoded Addresses

Hardcoding instance addresses in every calling service breaks the moment an instance restarts on a new address.

### 9.2 Registry Driven Lookup

Querying a registry at call time instead always returns whichever instances are healthy right now.

![Hardcoding instance addresses in every calling service breaking the moment an instance restarts compared to querying a registry at call time instead always returning whichever instances are healthy right now](../images/spring-boot-microservices-a-to-z-why-service-discovery/1788179365394-497932053.png)

---

## 10. Practical / Real-World Usage

An auto scaler adding new instances shows exactly why automatic registration matters.

- An auto scaler adds three new order service instances
- Each new instance registers itself within seconds of startup
- Callers start routing traffic to them without any redeploy
- No operator had to update a single configuration file

![Auto scaler adding three new order service instances with each new instance registering itself within seconds of startup so callers start routing traffic to them without any redeploy](../images/spring-boot-microservices-a-to-z-why-service-discovery/1788179365961-209121886.png)

---

## 11. Error Handling & Troubleshooting

Most service discovery issues trace back to a registration or heartbeat that never reaches the registry.

| Problem | Likely Cause | Fix |
|---|---|---|
| An instance never appears in the registry | The registry address was misconfigured on that instance | Verify the service url configuration points at the correct registry |
| An instance stays listed after it has crashed | Heartbeats stopped but the registry has not yet expired the entry | Tune the heartbeat and eviction timing to match traffic patterns |
| Callers intermittently fail to find any instance | The registry itself became a single point of failure | Run the registry as a clustered set of peer instances |
| Newly started instances receive no traffic for a while | Registration and propagation delay before the caller sees them | Account for propagation delay in rollout and scaling plans |

> **Note**
> 
> Service discovery only helps as long as every instance registers and every caller looks up through the registry instead of falling back to a hardcoded address.

---

## 12. Testing Performance & Security

### Testing

Verify a freshly started instance appears in lookup results within the expected propagation window.

### Performance

Caching lookup results briefly on the caller side avoids hitting the registry on every single outgoing call.

### Security

Registry access should stay restricted to trusted internal services since it exposes the internal network map of the platform.

---

## 13. Best Practices

- Never hardcode instance addresses once discovery is available
- Tune heartbeat intervals to match how quickly failures should be detected
- Run the registry itself as a resilient clustered deployment
- Cache lookup results briefly rather than querying on every call
- Restrict registry access to trusted services on the internal network

### Key Takeaway

1. Service discovery replaces hardcoded addresses with automatic registration and lookup
2. Instances register themselves and prove liveness through heartbeats
3. Callers always reach a currently healthy instance through the registry
4. It is the foundation every client side load balancing pattern builds on

