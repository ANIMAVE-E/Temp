# Config Refresh

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-config-refresh

*Config Refresh covers how settings can change while a running instance keeps going so a running service does not have to restart to pick up new values from the configuration repository.*

![Config profiles covered which settings load at startup while config refresh covers how settings can change while a running instance keeps going since a running service does not have to restart to pick up new values](../images/spring-boot-microservices-a-to-z-config-refresh/1788241944661-269347513.png)

---

## 1. What is Config Refresh?

A refresh endpoint triggers a reread of current settings.

Only beans marked for refresh pick up the updated values.

Unmarked beans keep whatever values they loaded at startup.

> 💡 **Definition**
> 
> Config Refresh is the mechanism where a running instance rereads its configuration from Config Server on demand so beans marked for refresh pick up new values without a restart.

---

## 2. Why Config Refresh Matters

Restarting a service for every single small setting change causes unnecessary downtime and disrupts in flight requests.

Triggering a refresh on the running instance instead updates eligible settings without any restart or lost requests.

### What Config Refresh Provides

- Setting changes that take effect without a service restart
- No disruption to in flight requests during a settings update
- Faster response to urgent operational changes such as a feature toggle
- Reduced deployment overhead for configuration only changes

---

## 3. Analogy: A Thermostat Accepting A New Target

Picture a thermostat accepting a new target temperature without rebooting where the household dials in a new setting while the system keeps running and heating resumes immediately under the updated target.

> 💡 **Analogy**
> 
> A thermostat accepting a new target temperature without rebooting has the household dial in a new setting while the system keeps running. Heating resumes immediately under the updated target with no interruption at all. Config Refresh updates a running service that same uninterrupted way.

![A thermostat accepting a new target temperature without rebooting where the household dials in a new setting while the system keeps running and heating resumes immediately under the updated target](../images/spring-boot-microservices-a-to-z-config-refresh/1788241945231-299062045.png)

---

## 4. Core Concepts

A few core ideas define exactly how config refresh behaves.

### 4.1 The Refresh Endpoint

A refresh endpoint triggers a reread of current settings.

### 4.2 Refresh Scoped Beans

Only beans marked for refresh pick up the updated values.

### 4.3 Unmarked Beans

Unmarked beans keep whatever values they loaded at startup.

![Core config refresh ideas including a refresh endpoint triggers a reread of current settings only beans marked for refresh pick up the updated values and unmarked beans keep whatever values they loaded at startup](../images/spring-boot-microservices-a-to-z-config-refresh/1788241945781-768389201.png)

---

## 5. How It Works

A backing repository change becomes visible on a running instance only after a refresh is triggered.

1. A setting changes in the backing configuration repository
2. An operator or event triggers the refresh endpoint on a running instance
3. The instance rereads its configuration from Config Server
4. Beans marked for refresh rebuild themselves with the new values

![Setting changing in the backing configuration repository an operator or event triggering the refresh endpoint on a running instance the instance rereading its configuration from config server and beans marked for refresh rebuilding themselves with the new values](../images/spring-boot-microservices-a-to-z-config-refresh/1788241946367-929361152.png)

---

## 6. Architecture & Components

Config Refresh relies on an actuator endpoint plus refresh scoped beans working together.

- The exposed busrefresh or refresh actuator endpoint
- Refresh scoped beans that rebuild on a triggered refresh
- The Config Server connection used to reread current settings
- Optional integration with Spring Cloud Bus for fleet wide refresh

| Update Strategy | Tradeoff |
|---|---|
| Restarting a service for every single small setting change | Causes unnecessary downtime and disrupts in flight requests |
| Triggering a refresh on the running instance instead | Updates eligible settings without any restart or lost requests |

---

## 7. Setup & Configuration

Exposing the refresh endpoint is the first step toward enabling config refresh.

**yaml**

```yaml
management:
  endpoints:
    web:
      exposure:
        include: refresh
```

This exact configuration exposes the refresh endpoint so an operator can trigger a reread of settings on demand.

---

## 8. Basic Implementation

A bean marked with RefreshScope rebuilds itself the next time a refresh is triggered.

**java**

```java
@RefreshScope
@Component
public class FeatureFlags {
    @Value("${feature.checkout-v2-percentage}")
    private int checkoutV2Percentage;

    public int getCheckoutV2Percentage() {
        return checkoutV2Percentage;
    }
}
```

This exact bean picks up an updated feature.checkout-v2-percentage value the next time a refresh is triggered without any restart.

---

## 9. Advanced Concepts

Choosing full restarts versus targeted refresh dramatically affects how disruptive small setting changes are.

### 9.1 Full Restarts

Restarting a service for every single small setting change causes unnecessary downtime and disrupts in flight requests.

### 9.2 Targeted Refresh

Triggering a refresh on the running instance instead updates eligible settings without any restart or lost requests.

![Restarting a service for every single small setting change causing unnecessary downtime and disrupting in flight requests compared to triggering a refresh on the running instance instead updating eligible settings without any restart or lost requests](../images/spring-boot-microservices-a-to-z-config-refresh/1788241946947-13326903.png)

---

## 10. Practical / Real-World Usage

A feature flag percentage needing an urgent change shows exactly how refresh avoids costly downtime.

- A feature flag percentage needs to change during a busy trading window
- An operator triggers refresh instead of scheduling a restart
- The flag updates instantly with zero disruption to active traffic
- No in flight request was ever interrupted by the change

![Feature flag percentage needing to change during a busy trading window with an operator triggering refresh instead of scheduling a restart so the flag updates instantly with zero disruption to active traffic](../images/spring-boot-microservices-a-to-z-config-refresh/1788241947497-671042713.png)

---

## 11. Error Handling & Troubleshooting

Most config refresh issues trace back to a bean that was never marked as refresh scoped.

| Problem | Likely Cause | Fix |
|---|---|---|
| A setting change does not appear after refresh | The bean holding that value was never marked with RefreshScope | Add RefreshScope to the bean that reads the changed setting |
| The refresh endpoint returns not found | The endpoint was never exposed in management configuration | Add refresh to the exposed management endpoints |
| A refresh causes a brief spike in initialization work | Many refresh scoped beans rebuild simultaneously | Expect a small cost proportional to the number of refresh scoped beans |
| Refresh works on one instance but not the whole fleet | Only a single instance received the refresh trigger | Use Spring Cloud Bus to broadcast refresh across every instance |

> **Note**
> 
> Config refresh only updates a setting when the bean reading it was marked for refresh rather than relying on a plain unscoped field.

---

## 12. Testing Performance & Security

### Testing

Verify a changed setting reaches a refresh scoped bean after triggering the refresh endpoint.

### Performance

Refresh scoped beans rebuild lazily on next access after a refresh so the immediate cost of triggering refresh stays low.

### Security

The refresh endpoint should stay restricted to trusted operators since anyone able to call it can reload configuration at will.

---

## 13. Best Practices

- Mark beans holding frequently changed settings with RefreshScope
- Restrict the refresh endpoint to trusted internal callers
- Combine refresh with Spring Cloud Bus for fleet wide updates
- Test refresh behavior explicitly rather than assuming it works
- Document which settings are refreshable versus startup only

### Key Takeaway

1. Config Refresh lets a running instance pick up new settings without a restart
2. Only beans marked with RefreshScope rebuild on a triggered refresh
3. It avoids the downtime a full restart would cause for a small setting change
4. The next topic on RefreshScope covers this annotation in full depth

