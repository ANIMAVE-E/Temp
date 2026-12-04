# Heartbeats

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-heartbeats

*Heartbeats are the ongoing proof an instance is still alive so missing heartbeats eventually trigger automatic removal from the registry even when an instance never sent an explicit deregistration call.*

![Registration covered the one time announcement at startup while heartbeats are the ongoing proof an instance is still alive since missing heartbeats eventually trigger automatic removal](../images/spring-boot-microservices-a-to-z-heartbeats/1788180011657-72505460.png)

---

## 1. What is a Heartbeat?

Each instance sends a renewal signal on a fixed interval after it registers.

The registry tracks the last successful renewal per instance.

An expired lease marks an instance as unhealthy and eventually removes it.

> 💡 **Definition**
> 
> A heartbeat is a periodic renewal signal a registered instance sends to the registry proving it is still alive so the registry can evict it automatically once those signals stop arriving.

---

## 2. Why Heartbeats Matter

Setting a very short heartbeat interval for fast detection increases registry traffic and risk of false positives.

Setting a longer interval with sensible thresholds instead balances detection speed against noise and load.

### What Heartbeats Provide

- A safety net that catches crashes explicit deregistration cannot
- A tunable balance between fast detection and registry load
- Continuous confirmation that a registered instance is alive
- The mechanism behind Eureka's self preservation logic

---

## 3. Analogy: A Worker Checking In

Picture a worker checking in with a supervisor every few minutes where silence for too long means something went wrong and the supervisor sends help only after a missed check in.

> 💡 **Analogy**
> 
> A worker checking in with a supervisor every few minutes has silence for too long mean something went wrong. The supervisor sends help only after a missed check in rather than assuming trouble on a single delay. Heartbeats let the registry judge instance health that exact same way.

![A worker checking in with a supervisor every few minutes where silence for too long means something went wrong and the supervisor sends help only after a missed check in](../images/spring-boot-microservices-a-to-z-heartbeats/1788180012332-824858842.png)

---

## 4. Core Concepts

A few core ideas define exactly how heartbeats behave.

### 4.1 Periodic Renewal

Each instance sends a renewal signal on a fixed interval after it registers.

### 4.2 Lease Tracking

The registry tracks the last successful renewal per instance.

### 4.3 Expiration

An expired lease marks an instance as unhealthy and eventually removes it.

![Core heartbeat ideas including each instance sends a renewal signal on a fixed interval the registry tracks the last successful renewal per instance and an expired lease marks an instance as unhealthy](../images/spring-boot-microservices-a-to-z-heartbeats/1788180012976-636721895.png)

---

## 5. How It Works

Renewal calls and expiration checks run continuously in the background for every registered instance.

1. A registered instance sends a renewal call on a timer
2. The registry updates the last renewal timestamp for that instance
3. The registry checks for instances past their expiration threshold
4. Expired instances are removed from the available list

![Registered instance sending a renewal call on a timer the registry updating the last renewal timestamp for that instance the registry checking for instances past their expiration threshold and expired instances being removed](../images/spring-boot-microservices-a-to-z-heartbeats/1788180013625-776136483.png)

---

## 6. Architecture & Components

Heartbeats rely on a renewal timer on the client side and an expiration check on the server side.

- A renewal timer running inside the client library
- A lease timestamp maintained per instance on the registry
- An expiration threshold configured on the registry
- Self preservation logic guarding against mass renewal drops

| Interval Choice | Tradeoff |
|---|---|
| Setting a very short heartbeat interval for fast detection | Increases registry traffic and risk of false positives |
| Setting a longer interval with sensible thresholds instead | Balances detection speed against noise and load |

---

## 7. Setup & Configuration

Renewal interval and expiration duration are both configurable per instance.

**yaml**

```yaml
eureka: instance: lease-renewal-interval-in-seconds: 10 lease-expiration-duration-in-seconds: 30
```

This exact configuration sends a heartbeat every ten seconds and evicts an instance after thirty seconds of silence.

---

## 8. Basic Implementation

Enabling the client side health check ties heartbeats to actual application health rather than just process uptime.

**yaml**

```yaml
eureka: client: healthcheck: enabled: true
```

This exact configuration makes heartbeat status reflect the application's actual health indicator rather than a fixed always healthy signal.

---

## 9. Advanced Concepts

Choosing a very short interval versus a longer sensible interval dramatically affects registry load and stability.

### 9.1 Very Short Intervals

Setting a very short heartbeat interval for fast detection increases registry traffic and risk of false positives.

### 9.2 Longer Sensible Intervals

Setting a longer interval with sensible thresholds instead balances detection speed against noise and load.

![Setting a very short heartbeat interval for fast detection increasing registry traffic and risk of false positives compared to setting a longer interval with sensible thresholds instead balancing detection speed against noise and load](../images/spring-boot-microservices-a-to-z-heartbeats/1788180014314-866197910.png)

---

## 10. Practical / Real-World Usage

An instance crashing without a graceful shutdown shows exactly why heartbeats exist as a safety net.

- An instance crashes without a graceful shutdown
- It stops sending heartbeats immediately
- The registry evicts it after the configured expiration window
- Callers stop being routed to it without anyone manually intervening

![Instance crashing without a graceful shutdown stopping sending heartbeats immediately so the registry evicts it after the configured expiration window](../images/spring-boot-microservices-a-to-z-heartbeats/1788180015153-525964453.png)

---

## 11. Error Handling & Troubleshooting

Most heartbeat issues trace back to a mismatch between renewal interval and expiration threshold.

| Problem | Likely Cause | Fix |
|---|---|---|
| Healthy instances get evicted under brief network hiccups | Expiration threshold is too close to the renewal interval | Widen the gap between renewal interval and expiration duration |
| Crashed instances stay listed far too long | Expiration duration is set unnecessarily high | Lower the expiration duration to match acceptable detection delay |
| The registry shows a self preservation warning | Renewal rate across many instances dropped at once | Investigate a shared cause such as a network partition before disabling self preservation |
| Heartbeats succeed even though the application is unhealthy | Client side health check integration was never enabled | Enable the client healthcheck so heartbeats reflect real health |

> **Note**
> 
> Heartbeats only detect real failures reliably when the renewal interval and expiration threshold are tuned together rather than left at unrelated arbitrary values.

---

## 12. Testing Performance & Security

### Testing

Verify an instance killed abruptly gets evicted within the expected expiration window.

### Performance

Heartbeat traffic scales with instance count so overly short intervals can meaningfully load a large registry.

### Security

Heartbeat and registration endpoints should only accept calls from trusted instances on the internal network.

---

## 13. Best Practices

- Keep a sensible gap between renewal interval and expiration duration
- Enable client side health check integration for meaningful heartbeats
- Monitor renewal rate to catch platform wide issues early
- Understand self preservation before disabling it under pressure
- Test eviction timing under simulated crash scenarios

### Key Takeaway

1. Heartbeats are the ongoing proof an instance is still alive
2. They act as the safety net that catches crashes explicit deregistration cannot
3. Renewal interval and expiration threshold must be tuned together
4. They are what feeds Eureka's self preservation logic during widespread outages

