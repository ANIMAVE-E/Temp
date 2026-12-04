# Dynamic Configuration

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-dynamic-configuration

*Dynamic Configuration steps back to the overall pattern across a service so settings can shift while traffic keeps flowing through the service instead of requiring a stop and restart for every adjustment.*

![Refresh scope covered the annotation that makes one bean eligible while dynamic configuration steps back to the overall pattern across a service since settings can shift while traffic keeps flowing through the service](../images/spring-boot-microservices-a-to-z-dynamic-configuration/1788242292823-796536421.png)

---

## 1. What is Dynamic Configuration?

Some settings are designed to change while a service runs.

RefreshScope and Config Refresh together make that possible.

Not every setting needs this treatment only the ones that shift.

> 💡 **Definition**
> 
> Dynamic configuration is the pattern where selected settings are built as refresh scoped beans so operators can change their values in the configuration repository and apply them live across running instances.

---

## 2. Why Dynamic Configuration Matters

Treating dynamic configuration as the default for every setting adds unnecessary complexity to values that never change after deployment.

Limiting it to settings that truly shift at runtime instead keeps most configuration simple and reserves dynamism for where it matters.

### What Deliberate Dynamic Configuration Provides

- Fast response to operational needs without a redeploy
- Simplicity preserved for the majority of settings that never change
- A clear list of exactly which values support live adjustment
- Reduced risk since only intentionally dynamic settings carry that complexity

---

## 3. Analogy: A Dimmer Switch

Picture a dimmer switch that adjusts light level while the room stays occupied where no one has to leave the room for the brightness to change and the adjustment happens live while everyone keeps working.

> 💡 **Analogy**
> 
> A dimmer switch that adjusts light level while the room stays occupied has no one leave the room for the brightness to change. The adjustment happens live while everyone keeps working at their desks. Dynamic configuration adjusts a running service that same live way.

![A dimmer switch that adjusts light level while the room stays occupied where no one has to leave the room for the brightness to change and the adjustment happens live while everyone keeps working](../images/spring-boot-microservices-a-to-z-dynamic-configuration/1788242293384-798951725.png)

---

## 4. Core Concepts

A few core ideas define exactly what dynamic configuration means as a pattern.

### 4.1 Runtime Changeable Settings

Some settings are designed to change while a service runs.

### 4.2 The Underlying Mechanism

RefreshScope and Config Refresh together make that possible.

### 4.3 Selective Application

Not every setting needs this treatment only the ones that shift.

![Core dynamic configuration ideas including some settings are designed to change while a service runs refresh scope and config refresh together make that possible and not every setting needs this treatment only the ones that shift](../images/spring-boot-microservices-a-to-z-dynamic-configuration/1788242293954-864943248.png)

---

## 5. How It Works

Deliberately identifying volatile settings is the first step before any refresh mechanism gets involved.

1. A team identifies which settings change frequently in production
2. Those settings are backed by refresh scoped beans
3. Operators adjust values in the configuration repository as needed
4. A refresh trigger applies the change across running instances

![Team identifying which settings change frequently in production those settings being backed by refresh scoped beans operators adjusting values in the configuration repository as needed and a refresh trigger applying the change across running instances](../images/spring-boot-microservices-a-to-z-dynamic-configuration/1788242294533-896067733.png)

---

## 6. Architecture & Components

Dynamic configuration is a design practice built entirely from pieces covered earlier in this module.

- A deliberate list of settings identified as needing live changes
- Refresh scoped beans backing each of those settings
- The configuration repository as the source operators edit
- A refresh trigger propagating the change to running instances

| Application Scope | Tradeoff |
|---|---|
| Treating dynamic configuration as the default for every setting | Adds unnecessary complexity to values that never change after deployment |
| Limiting it to settings that truly shift at runtime instead | Keeps most configuration simple and reserves dynamism for where it matters |

---

## 7. Setup & Configuration

A single value in the repository becomes dynamic once its backing bean is refresh scoped.

**yaml**

```yaml
# order-service.yaml
rate-limiter:
  requests-per-second: 100
```

This exact value can change in the repository and apply live as long as the bean reading it is refresh scoped.

---

## 8. Basic Implementation

A dedicated properties class groups the settings a team has deliberately chosen to make dynamic.

**java**

```java
@RefreshScope
@ConfigurationProperties(prefix = "rate-limiter")
@Component
public class DynamicRateLimiterSettings {
    private int requestsPerSecond;

    public int getRequestsPerSecond() {
        return requestsPerSecond;
    }

    public void setRequestsPerSecond(int requestsPerSecond) {
        this.requestsPerSecond = requestsPerSecond;
    }
}
```

This exact class updates its requests-per-second value the next time a refresh runs after the repository changes.

---

## 9. Advanced Concepts

Choosing dynamic configuration as a blanket default versus a deliberate subset dramatically affects overall system complexity.

### 9.1 Dynamic As The Default

Treating dynamic configuration as the default for every setting adds unnecessary complexity to values that never change after deployment.

### 9.2 A Deliberate Subset

Limiting it to settings that truly shift at runtime instead keeps most configuration simple and reserves dynamism for where it matters.

![Treating dynamic configuration as the default for every setting adding unnecessary complexity to values that never change after deployment compared to limiting it to settings that truly shift at runtime instead keeping most configuration simple and reserving dynamism for where it matters](../images/spring-boot-microservices-a-to-z-dynamic-configuration/1788242295115-531150669.png)

---

## 10. Practical / Real-World Usage

A rate limit that needs a sudden increase shows exactly why dynamic configuration earns its place for the right settings.

- Black Friday traffic requires raising a rate limit on short notice
- The rate limit bean is already built as a refresh scoped dynamic setting
- Operations raises the limit and triggers refresh in under a minute
- No deployment pipeline or restart was needed to respond

![Black Friday traffic requiring raising a rate limit on short notice with the rate limit bean already built as a refresh scoped dynamic setting so operations raises the limit and triggers refresh in under a minute](../images/spring-boot-microservices-a-to-z-dynamic-configuration/1788242295666-386510611.png)

---

## 11. Error Handling & Troubleshooting

Most dynamic configuration issues trace back to a setting that was never deliberately built with refresh support.

| Problem | Likely Cause | Fix |
|---|---|---|
| A setting change has no effect on running instances | The setting's backing bean was never made refresh scoped | Add RefreshScope to the bean holding that setting |
| Too many beans carry refresh overhead unnecessarily | Dynamic configuration was applied broadly without a clear need | Review and limit refresh scoping to settings that truly need it |
| Operators are unsure which settings support live changes | No documented list of dynamic settings exists | Maintain a clear list of settings that are deliberately dynamic |
| A dynamic setting update causes unexpected downstream behavior | Dependent beans were not refreshed together consistently | Group related dynamic settings so they refresh together |

> **Note**
> 
> Dynamic configuration only pays off when a deliberate list of volatile settings is maintained rather than scattering refresh scoping across the codebase by habit.

---

## 12. Testing Performance & Security

### Testing

Verify each deliberately dynamic setting picks up a change after refresh without affecting unrelated settings.

### Performance

Limiting dynamic configuration to a deliberate subset keeps proxy overhead concentrated only where it delivers value.

### Security

Live changeable settings still need the same access controls as any other configuration value since they affect running behavior directly.

---

## 13. Best Practices

- Maintain a documented list of settings that are intentionally dynamic
- Limit refresh scoping to that deliberate list rather than applying it broadly
- Group related dynamic settings so they refresh together consistently
- Test live changes for every dynamic setting before relying on them in production
- Keep access controls consistent between dynamic and static settings

### Key Takeaway

1. Dynamic configuration is the deliberate practice of making selected settings live changeable
2. It builds directly on RefreshScope and Config Refresh covered earlier
3. Limiting scope to truly volatile settings keeps the rest of configuration simple
4. It gives operations fast response to change without redeploying a service

