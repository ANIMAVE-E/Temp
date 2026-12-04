# Service Deregistration

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-service-deregistration

*Service deregistration removes an instance from the registry on shutdown so callers stop being routed to an instance that is going away instead of waiting for missed heartbeats to notice it is gone.*

![Service registration covered announcing an instance on startup while service deregistration removes that instance on shutdown since callers stop being routed to an instance that is going away](../images/spring-boot-microservices-a-to-z-service-deregistration/1788179869407-436237586.png)

---

## 1. What is Service Deregistration?

Graceful shutdown sends an explicit deregistration call to the registry.

The registry removes the instance immediately on that call.

Missed heartbeats eventually trigger automatic eviction as a fallback path.

> 💡 **Definition**
> 
> Service deregistration is the act of removing a shutting down instance from the registry either through an explicit call sent during graceful shutdown or through automatic eviction after missed heartbeats.

---

## 2. Why Service Deregistration Matters

Relying only on missed heartbeats to detect shutdown leaves a window where traffic still reaches a dead instance.

Sending an explicit deregistration call instead removes the instance immediately with no waiting window.

### What Service Deregistration Provides

- Immediate removal of an instance instead of waiting for eviction timeout
- Fewer failed requests during rolling deployments and scale downs
- A predictable shutdown sequence tied to actual process lifecycle
- A fallback path through eviction when explicit deregistration fails

---

## 3. Analogy: A Hotel Checkout

Picture a guest checking out of a hotel where the front desk marks the room as vacant immediately and no new guest is ever directed to an already departed guest.

> 💡 **Analogy**
> 
> A guest checking out of a hotel has the front desk mark the room as vacant immediately. No new guest is ever directed to an already departed guest's old room. Service deregistration updates the registry that exact same way the moment an instance leaves.

![A guest checking out of a hotel where the front desk marks the room as vacant immediately and no new guest is ever directed to an already departed guest](../images/spring-boot-microservices-a-to-z-service-deregistration/1788179870038-826453521.png)

---

## 4. Core Concepts

A few core ideas define exactly how service deregistration behaves.

### 4.1 Explicit Deregistration

Graceful shutdown sends an explicit deregistration call to the registry.

### 4.2 Immediate Removal

The registry removes the instance immediately on that call.

### 4.3 Eviction As A Fallback

Missed heartbeats eventually trigger automatic eviction as a fallback path.

![Core service deregistration ideas including graceful shutdown sends an explicit deregistration call the registry removes the instance immediately and missed heartbeats eventually trigger automatic eviction](../images/spring-boot-microservices-a-to-z-service-deregistration/1788179870868-80134470.png)

---

## 5. How It Works

A shutdown hook is what turns a stopping process into a clean registry update.

1. An operator triggers a graceful shutdown of an instance
2. The shutdown hook sends a deregistration call to the registry
3. The registry removes the instance from its available list
4. Other clients stop routing new requests to it on their next refresh

![Operator triggering a graceful shutdown of an instance the shutdown hook sending a deregistration call to the registry the registry removing the instance from its available list and other clients stopping routing new requests to it](../images/spring-boot-microservices-a-to-z-service-deregistration/1788179871883-663904361.png)

---

## 6. Architecture & Components

Deregistration relies on a shutdown hook cooperating with the registry's removal logic.

- A shutdown hook that fires during application context close
- An explicit deregistration call sent to the registry
- An eviction timer covering cases where the explicit call never arrives
- Client side caches that pick up the removal on their next refresh

| Shutdown Detection | Tradeoff |
|---|---|
| Relying only on missed heartbeats to detect shutdown | Leaves a window where traffic still reaches a dead instance |
| Sending an explicit deregistration call instead | Removes the instance immediately with no waiting window |

---

## 7. Setup & Configuration

Enabling graceful shutdown ensures the deregistration hook gets a chance to run.

**yaml**

```yaml
server: shutdown: graceful
spring: lifecycle: timeout-per-shutdown-phase: 20s
```

This exact configuration gives the application enough time to deregister cleanly before the process exits.

---

## 8. Basic Implementation

The Eureka client automatically wires a shutdown hook once its starter is on the classpath.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-netflix-eureka-client'
}
```

This exact dependency registers a shutdown hook that sends deregistration automatically during a graceful application stop.

---

## 9. Advanced Concepts

Choosing eviction only detection versus explicit deregistration dramatically affects failed request rates during deploys.

### 9.1 Eviction Only Detection

Relying only on missed heartbeats to detect shutdown leaves a window where traffic still reaches a dead instance.

### 9.2 Explicit Deregistration

Sending an explicit deregistration call instead removes the instance immediately with no waiting window.

![Relying only on missed heartbeats to detect shutdown leaving a window where traffic still reaches a dead instance compared to sending an explicit deregistration call instead removing the instance immediately with no waiting window](../images/spring-boot-microservices-a-to-z-service-deregistration/1788179872938-17397251.png)

---

## 10. Practical / Real-World Usage

A rolling deployment shutting down old instances shows exactly why explicit deregistration matters.

- A rolling deployment begins shutting down old instances
- Each old instance deregisters before its process exits
- No request is ever routed to an instance that has already stopped
- The deployment completes without a spike in failed requests

![Rolling deployment beginning shutting down old instances with each old instance deregistering before its process exits so no request is ever routed to an instance that has already stopped](../images/spring-boot-microservices-a-to-z-service-deregistration/1788179874018-138651080.png)

---

## 11. Error Handling & Troubleshooting

Most service deregistration issues trace back to a shutdown that never gave the hook time to run.

| Problem | Likely Cause | Fix |
|---|---|---|
| Requests fail briefly right after a deployment | The process was killed before deregistration could complete | Increase the shutdown timeout so deregistration has time to run |
| Stopped instances linger in the registry for a while | Deregistration failed and eviction is the only cleanup path | Investigate why the deregistration call did not reach the registry |
| A container orchestrator kills instances too abruptly | Termination grace period is shorter than the shutdown timeout | Align the orchestrator grace period with the application shutdown timeout |
| Clients keep routing to a recently removed instance | The client's local cache has not refreshed since the removal | Reduce the client registry fetch interval for faster propagation |

> **Note**
> 
> Service deregistration only prevents failed requests when the shutdown process gives the deregistration hook enough time to complete before the instance disappears.

---

## 12. Testing Performance & Security

### Testing

Verify a gracefully stopped instance disappears from the registry immediately rather than after an eviction delay.

### Performance

Explicit deregistration avoids the wasted retries and failures that happen when traffic keeps hitting a dead instance.

### Security

Deregistration calls should only be accepted from the instance they claim to represent to avoid spoofed removal requests.

---

## 13. Best Practices

- Always enable graceful shutdown so deregistration hooks get to run
- Align orchestrator termination grace periods with application shutdown timeouts
- Monitor for instances that linger past their expected shutdown time
- Keep client registry refresh intervals short enough for timely propagation
- Test rolling deployments specifically for failed request spikes

### Key Takeaway

1. Service deregistration removes an instance from the registry on shutdown
2. Explicit deregistration is far faster than waiting for eviction through missed heartbeats
3. Graceful shutdown timing is what makes explicit deregistration work
4. It is the closing half of the lifecycle that service registration opens

