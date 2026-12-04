# Spring Cloud Bus

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-spring-cloud-bus-m29

*Spring Cloud Bus extends that live refresh idea to the entire fleet at once so one refresh call reaches every instance through a message broker instead of an operator visiting each instance in turn.*

![Dynamic configuration covered making one service respond live while spring cloud bus extends that to the entire fleet at once since one refresh call reaches every instance through a message broker](../images/spring-boot-microservices-a-to-z-spring-cloud-bus-m29/1788242403742-790608241.png)

---

## 1. What is Spring Cloud Bus for Configuration?

The bus refresh endpoint replaces calling every instance one by one.

A message broker carries the refresh event to every connected service.

Every receiving instance runs its own local refresh automatically.

> 💡 **Definition**
> 
> Spring Cloud Bus applied to configuration is a broadcast mechanism where one bus refresh call publishes an event onto a shared message broker so every connected instance receives it and runs its own local configuration refresh.

---

## 2. Why Spring Cloud Bus Matters for Configuration

Calling the refresh endpoint on each instance individually becomes slow and easy to miss an instance as a fleet grows.

Broadcasting one refresh event through the bus instead reaches every instance at once regardless of fleet size.

### What Bus Driven Refresh Provides

- One call updating an entire fleet instead of many manual calls
- No risk of accidentally skipping an instance during a rollout
- Refresh time that stays roughly constant as the fleet scales up
- Reuse of messaging infrastructure a platform likely already runs

---

## 3. Analogy: A Fire Alarm On Every Floor

Picture a fire alarm that sounds on every floor from one pulled lever where no one has to walk to each floor and trigger it separately and one action propagates instantly through the shared alarm system.

> 💡 **Analogy**
> 
> A fire alarm that sounds on every floor from one pulled lever has no one walk to each floor and trigger it separately. One action propagates instantly through the shared alarm system to every floor at once. Spring Cloud Bus propagates a refresh event that same instant way.

![A fire alarm that sounds on every floor from one pulled lever where no one has to walk to each floor and trigger it separately and one action propagates instantly through the shared alarm system](../images/spring-boot-microservices-a-to-z-spring-cloud-bus-m29/1788242404319-832469490.png)

---

## 4. Core Concepts

A few core ideas define exactly how Spring Cloud Bus handles configuration refresh.

### 4.1 The Bus Refresh Endpoint

The bus refresh endpoint replaces calling every instance one by one.

### 4.2 Broker Carried Events

A message broker carries the refresh event to every connected service.

### 4.3 Automatic Local Refresh

Every receiving instance runs its own local refresh automatically.

![Core spring cloud bus for config ideas including the bus refresh endpoint replaces calling every instance one by one a message broker carries the refresh event to every connected service and every receiving instance runs its own local refresh automatically](../images/spring-boot-microservices-a-to-z-spring-cloud-bus-m29/1788242404890-140613346.png)

---

## 5. How It Works

A single bus refresh call is all that is needed to reach the whole fleet.

1. A configuration value changes in the backing repository
2. An operator calls bus refresh on any single instance
3. That instance publishes a refresh event onto the shared bus
4. Every other connected instance receives the event and refreshes itself

![Configuration value changing in the backing repository an operator calling bus refresh on any single instance that instance publishing a refresh event onto the shared bus and every other connected instance receiving the event and refreshing itself](../images/spring-boot-microservices-a-to-z-spring-cloud-bus-m29/1788242405467-235404347.png)

---

## 6. Architecture & Components

Spring Cloud Bus for configuration connects a shared broker to Config Refresh.

- The busrefresh endpoint exposed by each connected instance
- A shared message broker such as RabbitMQ or Kafka
- A bus destination topic every instance subscribes to
- RefreshScope beans reacting to the event once it arrives locally

| Refresh Approach | Tradeoff |
|---|---|
| Calling the refresh endpoint on each instance individually | Becomes slow and easy to miss an instance as a fleet grows |
| Broadcasting one refresh event through the bus instead | Reaches every instance at once regardless of fleet size |

---

## 7. Setup & Configuration

Adding the bus starter connects an instance to the shared broker for broadcast events.

**gradle**

```gradle
dependencies {
    implementation 'org.springframework.cloud:spring-cloud-starter-bus-amqp'
}
```

```
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-bus-amqp'
}
```

This exact starter wires the instance onto the bus using RabbitMQ so it can both receive and forward refresh events.

---

## 8. Basic Implementation

Exposing the busrefresh endpoint lets an operator trigger a fleet wide reload from any single instance.

**yaml**

```yaml
management:
  endpoints:
    web:
      exposure:
        include: busrefresh
```

```
management: endpoints: web: exposure: include: busrefresh
```

This exact configuration exposes busrefresh so calling it on any one instance refreshes the entire connected fleet.

---

## 9. Advanced Concepts

Choosing per instance refresh calls versus a broadcast bus dramatically affects how refresh time scales with fleet size.

### 9.1 Per Instance Calls

Calling the refresh endpoint on each instance individually becomes slow and easy to miss an instance as a fleet grows.

### 9.2 A Broadcast Bus

Broadcasting one refresh event through the bus instead reaches every instance at once regardless of fleet size.

![Calling the refresh endpoint on each instance individually becoming slow and easy to miss an instance as a fleet grows compared to broadcasting one refresh event through the bus instead reaching every instance at once regardless of fleet size](../images/spring-boot-microservices-a-to-z-spring-cloud-bus-m29/1788242406049-857306214.png)

---

## 10. Practical / Real-World Usage

Forty instances across three regions show exactly how the bus scales refresh with almost no added effort.

- A platform runs forty instances of order service across three regions
- A pricing config change is pushed and bus refresh is called once
- All forty instances pick up the new pricing within seconds
- No operator had to track down each individual instance address

![Platform running forty instances of order service across three regions with a pricing config change pushed and bus refresh called once so all forty instances pick up the new pricing within seconds](../images/spring-boot-microservices-a-to-z-spring-cloud-bus-m29/1788242406601-843977600.png)

---

## 11. Error Handling & Troubleshooting

Most bus refresh issues trace back to a broken broker connection or an instance not connected to the bus.

| Problem | Likely Cause | Fix |
|---|---|---|
| Some instances never receive the refresh event | Those instances are not connected to the shared broker | Verify broker connection settings on every instance |
| Refresh events reach the wrong subset of instances | Instances point at different bus destination topics | Align every instance on the same bus destination |
| The busrefresh endpoint returns not found | The endpoint was never exposed in management configuration | Add busrefresh to the exposed management endpoints |
| A fleet wide refresh causes a coordinated spike | Every instance reloads its configuration at nearly the same moment | Accept the brief coordinated reload or stagger listeners if needed |

> **Note**
> 
> Spring Cloud Bus only reaches instances connected to the same broker and subscribed to the same destination so both must be verified after any deployment change.

---

## 12. Testing Performance & Security

### Testing

Verify a single bus refresh call reloads configuration on every connected instance across the fleet.

### Performance

Refresh events stay lightweight since they only signal a reload rather than shipping the full configuration payload.

### Security

The busrefresh endpoint should stay restricted to trusted callers since anyone able to reach it can force a fleet wide reload.

---

## 13. Best Practices

- Restrict the busrefresh endpoint to trusted internal callers
- Reuse the messaging broker already running for other domain events
- Monitor broker health since it becomes critical for configuration propagation
- Confirm every instance reloaded after a broadcast
- Prefer one bus refresh call over manually refreshing every instance

### Key Takeaway

1. Spring Cloud Bus broadcasts a refresh event to every connected instance
2. One call reaches the whole fleet instead of only one instance
3. It removes the risk of missing an instance during a rolling refresh
4. It closes the loop on dynamic configuration by making updates fleet wide

