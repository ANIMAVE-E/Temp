# Service Registration

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-service-registration

*Service registration is the specific lifecycle step Eureka Client performs first sending instance metadata to the registry before any traffic arrives so callers only ever see instances that announced themselves.*

![Eureka client covered the embedded library doing the work while service registration is the specific lifecycle step it performs first since it sends instance metadata to the registry before traffic arrives](../images/spring-boot-microservices-a-to-z-service-registration/1788179797519-980666211.png)

---

## 1. What is Service Registration?

Registration sends host port and metadata to the registry as one combined payload.

Registration happens once during application startup for each instance.

An unregistered instance is invisible to every caller no matter how healthy it is.

> 💡 **Definition**
> 
> Service registration is the act of a service instance announcing its host port and metadata to the registry so that it becomes discoverable to every other service on the platform.

---

## 2. Why Service Registration Matters

Registering before the application is ready to serve sends live traffic to an instance still warming up.

Registering only after health checks pass instead guarantees traffic only reaches a ready instance.

### What Service Registration Provides

- A clear announcement point where an instance becomes reachable
- A place to attach metadata such as version and zone information
- A gate that can be tied to readiness rather than just process startup
- The foundation every lookup and load balancing decision depends on

---

## 3. Analogy: A Conference Check In Desk

Picture a check in desk at a conference where attendees sign in before entering the main hall and only signed in attendees appear on the badge list.

> 💡 **Analogy**
> 
> A check in desk at a conference has attendees sign in before entering the main hall. Only signed in attendees appear on the badge list that staff use to verify who is present. Service registration is that same sign in step for a running instance.

![A check in desk at a conference where attendees sign in before entering the main hall and only signed in attendees appear on the badge list](../images/spring-boot-microservices-a-to-z-service-registration/1788179798174-139957599.png)

---

## 4. Core Concepts

A few core ideas define exactly how service registration behaves.

### 4.1 The Registration Payload

Registration sends host port and metadata to the registry as one combined payload.

### 4.2 A One Time Startup Step

Registration happens once during application startup for each instance.

### 4.3 Visibility Depends On Registration

An unregistered instance is invisible to every caller no matter how healthy it is.

![Core service registration ideas including registration sends host port and metadata to the registry registration happens once during application startup and an unregistered instance is invisible to every caller](../images/spring-boot-microservices-a-to-z-service-registration/1788179798790-340638943.png)

---

## 5. How It Works

A short sequence turns a starting application into a visible registered instance.

1. The application context finishes starting up
2. The Eureka client builds an instance info payload
3. That payload is sent to the registry as a registration call
4. The registry adds the instance to its available list

![Application context finishing starting up the Eureka client building an instance info payload that payload being sent to the registry as a registration call and the registry adding the instance to its available list](../images/spring-boot-microservices-a-to-z-service-registration/1788179799390-851925812.png)

---

## 6. Architecture & Components

Registration relies on a few pieces working together at startup.

- An instance info payload describing host port and metadata
- A registration call sent to the configured registry
- Application readiness signals that can gate when registration fires
- The registry's available instance list that lookups read from

| Registration Timing | Tradeoff |
|---|---|
| Registering before the application is ready to serve | Sends live traffic to an instance still warming up |
| Registering only after health checks pass instead | Guarantees traffic only reaches a ready instance |

---

## 7. Setup & Configuration

Delaying registration until a readiness signal passes avoids sending traffic too early.

**yaml**

```yaml
eureka: client: healthcheck: enabled: true instance: lease-renewal-interval-in-seconds: 10
```

This exact configuration ties registration status to actual application health rather than just process uptime.

---

## 8. Basic Implementation

Custom metadata can be attached to a registration to help downstream routing decisions.

**yaml**

```yaml
eureka: instance: metadata-map: zone: us-east-1a version: 2
```

This exact configuration attaches zone and version metadata to every registration from this instance.

---

## 9. Advanced Concepts

Choosing early registration versus readiness gated registration dramatically affects rollout safety.

### 9.1 Registering Before Readiness

Registering before the application is ready to serve sends live traffic to an instance still warming up.

### 9.2 Registering After Readiness

Registering only after health checks pass instead guarantees traffic only reaches a ready instance.

![Registering before the application is ready to serve sending live traffic to an instance still warming up compared to registering only after health checks pass instead guaranteeing traffic only reaches a ready instance](../images/spring-boot-microservices-a-to-z-service-registration/1788179799973-402408470.png)

---

## 10. Practical / Real-World Usage

A new instance warming up its caches before registering shows exactly why readiness gating matters.

- A new order service instance finishes warming up its caches
- It then registers and becomes visible to other services
- Traffic only starts arriving once it is ready
- No request ever hit a cold instance during the warm up window

![New order service instance finishing warming up its caches then registering and becoming visible to other services so traffic only starts arriving once it is ready](../images/spring-boot-microservices-a-to-z-service-registration/1788179800557-630274667.png)

---

## 11. Error Handling & Troubleshooting

Most service registration issues trace back to a mismatch between process startup and actual application readiness.

| Problem | Likely Cause | Fix |
|---|---|---|
| Requests fail right after a new instance appears | The instance registered before it finished warming up | Gate registration on a real readiness check rather than process start |
| An instance registers with the wrong host address | Network interface detection picked an unexpected address | Explicitly configure the preferred instance hostname or ip |
| Metadata never appears on other services' lookups | The metadata map was not set before registration occurred | Configure metadata before the client performs its initial registration |
| Registration silently fails with no visible error | The registry endpoint was unreachable at startup | Verify network connectivity and log registration failures explicitly |

> **Note**
> 
> Service registration only protects traffic quality when it is tied to genuine application readiness rather than simply to process startup.

---

## 12. Testing Performance & Security

### Testing

Verify an instance only becomes visible to other services after its actual readiness check passes.

### Performance

Registration itself is a single lightweight call and adds negligible overhead to application startup.

### Security

Metadata attached during registration should never include secrets since it is visible through the registry dashboard.

---

## 13. Best Practices

- Gate registration on real readiness checks not just process startup
- Attach useful metadata such as zone and version at registration time
- Explicitly configure instance hostname when network detection is unreliable
- Log registration failures loudly rather than letting them fail silently
- Never put secrets into registration metadata

### Key Takeaway

1. Service registration announces an instance to the registry before it becomes reachable
2. Timing registration against real readiness prevents traffic hitting a cold instance
3. Metadata attached at registration time helps downstream routing decisions
4. It is the first of the two lifecycle steps completed by deregistration later

