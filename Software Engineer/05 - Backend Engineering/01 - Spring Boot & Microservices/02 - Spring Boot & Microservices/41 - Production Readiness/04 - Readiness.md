# Readiness

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-readiness

*Readiness tells the outside world whether a Spring Boot application is currently prepared to accept real traffic.*

![Startup tasks running then a check for readiness for traffic leading to accepting traffic](../images/spring-boot-microservices-a-to-z-readiness/1788694569028-767821295.png)

---

## 1. What is Readiness?

Readiness is one of the two availability states Spring Boot tracks alongside liveness.

It answers a narrow question. Can this instance handle a request right now.

An application can be alive and running yet still not ready such as while it is loading a cache.

This distinction is what makes readiness different from the plain health check covered earlier in this module.

Kubernetes and similar platforms use readiness to decide whether to route traffic to a given instance.

> 💡 **Definition**
> 
> Readiness is an availability state that reports whether a Spring Boot instance is currently able to accept and process traffic.

---

## 2. Why Readiness Matters

Sending traffic to an instance that has not finished starting up leads to failed requests and confused clients.

Readiness gives the platform a reliable signal for exactly when to start sending traffic and when to briefly pull it back.

### What Readiness Provides

- A dedicated signal separate from whether the process is simply alive
- A way to briefly pause traffic without restarting the instance
- Integration with Kubernetes readiness probes out of the box
- A foundation that graceful shutdown covered later in this module also relies on

---

## 3. Analogy: A Restaurant Hostess Seating Guests

Think of readiness like a hostess deciding whether a table can actually seat new guests.

> 💡 **Analogy**
> 
> A restaurant might be open and fully staffed yet a specific table still needs to be cleared and reset. The hostess will not seat new guests at that table until it is actually ready even though the restaurant itself is clearly open for business. The moment the table is reset she waves the next party over. Spring Boot readiness works the same way for an instance. The process is running the whole time but new traffic only gets routed once it truly can handle it.

![A table being cleared then a hostess check leading to guests being seated](../images/spring-boot-microservices-a-to-z-readiness/1788694569594-575159782.png)

---

## 4. Core Concepts

A small set of pieces implement readiness inside Spring Boot.

### 4.1 ReadinessState

This enum has two values. ACCEPTING_TRAFFIC and REFUSING_TRAFFIC.

### 4.2 The Readiness Health Group

Actuator exposes this state at /actuator/health/readiness as its own dedicated group.

### 4.3 AvailabilityChangeEvent

Application code can publish this event to explicitly flip the readiness state at a chosen moment.

### 4.4 Kubernetes Probes

management.endpoint.health.probes.enabled turns on the readiness and liveness groups for exactly this kind of platform integration.

---

## 5. How It Works

Spring Boot ties readiness directly into the application lifecycle without any extra setup.

1. The application starts and readiness begins as REFUSING_TRAFFIC
2. Spring Boot finishes preparing the context and any startup tasks
3. Once startup completes Spring Boot publishes an AvailabilityChangeEvent marking readiness as ACCEPTING_TRAFFIC
4. The readiness health group reflects that new state immediately
5. A platform polling /actuator/health/readiness begins routing traffic once it sees that state

---

## 6. Architecture & Components

Readiness sits inside the broader availability system Spring Boot exposes through Actuator.

- The AvailabilityState abstraction readiness is built on top of
- The readiness health group exposed at its own endpoint
- Application code that can publish custom AvailabilityChangeEvent instances
- The platform probe that polls the endpoint and routes traffic accordingly

| State | Meaning | Platform Reaction |
|---|---|---|
| ACCEPTING_TRAFFIC | The instance can handle requests right now | Traffic gets routed to this instance |
| REFUSING_TRAFFIC | The instance is temporarily unable to handle requests | Traffic is withheld until the state flips back |

---

## 7. Setup & Configuration

Enabling the dedicated probe groups is a single property in most Spring Boot applications.

**yaml**

```yaml
management:
  endpoint:
    health:
      probes:
        enabled: true
  health:
    readinessstate:
      enabled: true
```

---

## 8. Basic Implementation

Application code can pause traffic manually while it loads a required cache.

**java**

```java
@Component
public class CacheWarmupRunner implements ApplicationRunner {

    private final ApplicationEventPublisher publisher;
    private final CacheLoader cacheLoader;

    public CacheWarmupRunner(ApplicationEventPublisher publisher, CacheLoader cacheLoader) {
        this.publisher = publisher;
        this.cacheLoader = cacheLoader;
    }

    @Override
    public void run(ApplicationArguments args) {
        AvailabilityChangeEvent.publish(publisher, this, ReadinessState.REFUSING_TRAFFIC);
        cacheLoader.warmUp();
        AvailabilityChangeEvent.publish(publisher, this, ReadinessState.ACCEPTING_TRAFFIC);
    }
}
```

Traffic gets withheld for the exact duration of the warmup and resumes the moment it finishes.

---

## 9. Advanced Concepts

Two refinements come up once readiness feeds real infrastructure decisions.

### 9.1 Draining Before Refusing

Flipping readiness to REFUSING_TRAFFIC does not stop requests already in flight. It only stops new ones from being routed in.

### 9.2 Coordinating With Graceful Shutdown

A well behaved shutdown sequence flips readiness first and only stops the process afterward. This handoff is covered in detail in the next topic.

---

## 10. Practical / Real-World Usage

A payment service uses readiness to protect itself during a slow dependency reconnect.

- The service detects that its database connection pool has been exhausted
- It publishes an AvailabilityChangeEvent marking itself REFUSING_TRAFFIC
- Kubernetes stops routing new requests to that specific pod
- Once the pool recovers the service flips back to ACCEPTING_TRAFFIC and traffic resumes

---

## 11. Error Handling & Troubleshooting

Readiness problems usually show up as traffic reaching an instance before it can actually serve it well.

| Problem | Likely Cause | Fix |
|---|---|---|
| Requests fail right after a new instance starts | The readiness probe was never configured on the platform side | Point the platform readiness probe at /actuator/health/readiness |
| An instance never receives traffic | Readiness got stuck on REFUSING_TRAFFIC | Check for a startup task that never completes or never publishes the change event |
| Traffic keeps arriving during a known slow dependency issue | The application never flips its own readiness state | Publish an AvailabilityChangeEvent when a critical dependency becomes unavailable |

> **Note**
> 
> Readiness answers can this instance serve traffic right now. It says nothing about whether the process itself should keep running. That question belongs to liveness covered next.

---

## 12. Testing Performance & Security

### Testing

Publish an AvailabilityChangeEvent in a test and assert the readiness health group reflects the expected state.

### Performance

Checking readiness state is effectively free since it is just an in memory enum value being read.

### Security

Restrict the probe endpoints to internal network access only since they can reveal operational detail about the instance.

---

## 13. Best Practices

- Enable the dedicated probe groups instead of reusing the general health endpoint for platform probes
- Flip readiness explicitly around any operation that should temporarily pause traffic
- Never confuse a slow dependency with an unhealthy process. Use readiness for the former
- Coordinate readiness changes with graceful shutdown for a clean handoff
- Keep readiness logic simple and fast since the platform polls it constantly

### Key Takeaway

1. Readiness reports whether an instance can currently accept traffic
2. It is distinct from liveness which reports whether the process should keep running at all
3. AvailabilityChangeEvent lets application code control the readiness state directly
4. Kubernetes and similar platforms route traffic based directly on this signal

