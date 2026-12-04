# @RefreshScope

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-refreshscope

*RefreshScope is the specific annotation that makes a bean eligible for a live update since without it a bean keeps its original values forever once created regardless of how many refresh events fire.*

![Config refresh covered the trigger and overall flow while refresh scope is the specific annotation that makes a bean eligible since without it a bean keeps its original values forever once created](../images/spring-boot-microservices-a-to-z-refreshscope/1788242085626-726259044.png)

---

## 1. What is @RefreshScope?

The annotation wraps a bean in a proxy that can be recreated.

A refresh event discards the old instance and builds a fresh one.

Callers holding a reference to the proxy see the new values automatically.

> 💡 **Definition**
> 
> RefreshScope is an annotation that wraps a bean in a proxy so a refresh event can discard its old instance and build a fresh one letting any caller holding the proxy pick up the updated values.

---

## 2. Why @RefreshScope Matters

Annotating every bean with RefreshScope out of habit adds proxy overhead to beans that never need to change.

Reserving RefreshScope for beans holding volatile settings instead keeps proxy overhead limited to where it pays off.

### What Deliberate Refresh Scope Use Provides

- Proxy overhead limited to beans that benefit from it
- Clear signal to other engineers about which settings are meant to change live
- Predictable behavior since unrelated beans stay simple singletons
- A targeted mechanism instead of a blanket default applied everywhere

---

## 3. Analogy: A Sticky Note Versus Printed Text

Picture a removable sticky note versus text printed directly on a page where the sticky note can be swapped for an updated one any time and printed text stays fixed no matter what happens around it.

> 💡 **Analogy**
> 
> A removable sticky note versus text printed directly on a page has the sticky note swapped for an updated one any time. Printed text stays fixed no matter what happens around it since it was never designed to change. RefreshScope turns a bean into that swappable sticky note instead of fixed print.

![A removable sticky note versus text printed directly on a page where the sticky note can be swapped for an updated one any time and printed text stays fixed no matter what happens around it](../images/spring-boot-microservices-a-to-z-refreshscope/1788242086183-743287401.png)

---

## 4. Core Concepts

A few core ideas define exactly how RefreshScope works.

### 4.1 The Proxy Wrapper

The annotation wraps a bean in a proxy that can be recreated.

### 4.2 Discard And Rebuild

A refresh event discards the old instance and builds a fresh one.

### 4.3 Transparent To Callers

Callers holding a reference to the proxy see the new values automatically.

![Core refresh scope ideas including the annotation wraps a bean in a proxy that can be recreated a refresh event discards the old instance and builds a fresh one and callers holding a reference to the proxy see the new values automatically](../images/spring-boot-microservices-a-to-z-refreshscope/1788242086773-744420376.png)

---

## 5. How It Works

The proxy is what lets a bean be replaced without invalidating references other code already holds.

1. A bean is declared with the RefreshScope annotation
2. Spring wraps it in a proxy instead of a plain singleton
3. A refresh event arrives and the proxy discards the old target
4. The next method call creates a fresh target with updated values

![Bean declared with the refresh scope annotation spring wrapping it in a proxy instead of a plain singleton a refresh event arriving and the proxy discarding the old target and the next method call creating a fresh target with updated values](../images/spring-boot-microservices-a-to-z-refreshscope/1788242087350-154036302.png)

---

## 6. Architecture & Components

RefreshScope is implemented as a custom bean scope backed by a lazily initialized proxy.

- The RefreshScope annotation marking eligible beans
- A proxy standing in for the real bean instance
- A refresh event listener discarding stale proxy targets
- Lazy recreation of the target on the next method invocation

| Annotation Usage | Tradeoff |
|---|---|
| Annotating every bean with RefreshScope out of habit | Adds proxy overhead to beans that never need to change |
| Reserving RefreshScope for beans holding volatile settings instead | Keeps proxy overhead limited to where it pays off |

---

## 7. Setup & Configuration

The RefreshScope annotation is applied directly on the bean definition that should support live updates.

**java**

```java
@RefreshScope
@Component
public class RateLimiterSettings {
    @Value("${rate-limiter.requests-per-second}")
    private int requestsPerSecond;

    public int getRequestsPerSecond() {
        return requestsPerSecond;
    }
}
```

This exact bean rebuilds itself with the latest requests-per-second value the next time a refresh is triggered.

---

## 8. Basic Implementation

A configuration properties class can also be marked with RefreshScope for grouped settings.

**java**

```java
@RefreshScope
@Configuration
@ConfigurationProperties(prefix = "checkout")
public class CheckoutProperties {
    private int timeoutSeconds;

    public int getTimeoutSeconds() {
        return timeoutSeconds;
    }

    public void setTimeoutSeconds(int timeoutSeconds) {
        this.timeoutSeconds = timeoutSeconds;
    }
}
```

This exact class refreshes its entire group of checkout related settings together on a single refresh trigger.

---

## 9. Advanced Concepts

Choosing broad annotation versus deliberate targeted use dramatically affects overhead and clarity across a service.

### 9.1 Broad Annotation Out Of Habit

Annotating every bean with RefreshScope out of habit adds proxy overhead to beans that never need to change.

### 9.2 Deliberate Targeted Use

Reserving RefreshScope for beans holding volatile settings instead keeps proxy overhead limited to where it pays off.

![Annotating every bean with refresh scope out of habit adding proxy overhead to beans that never need to change compared to reserving refresh scope for beans holding volatile settings instead keeping proxy overhead limited to where it pays off](../images/spring-boot-microservices-a-to-z-refreshscope/1788242087933-474047289.png)

---

## 10. Practical / Real-World Usage

A rate limiter bean holding a configurable limit shows exactly why RefreshScope fits a frequently adjusted setting.

- A rate limiter bean holds a configurable requests per second limit
- It is annotated with RefreshScope since operators adjust that limit often
- A refresh event updates the limit without any service restart
- The change takes effect the next time the bean is accessed

![Rate limiter bean holding a configurable requests per second limit annotated with refresh scope since operators adjust that limit often so a refresh event updates the limit without any service restart](../images/spring-boot-microservices-a-to-z-refreshscope/1788242088499-810331174.png)

---

## 11. Error Handling & Troubleshooting

Most RefreshScope issues trace back to a missing annotation or a proxy limitation with certain bean types.

| Problem | Likely Cause | Fix |
|---|---|---|
| A bean's setting never updates after a refresh | The bean was never annotated with RefreshScope | Add the RefreshScope annotation to the bean holding that setting |
| A refresh scoped bean fails to proxy correctly | The bean's class is final or otherwise not proxyable | Remove the final modifier or expose the bean through an interface |
| A refresh causes a noticeable pause on the next call | The proxy lazily rebuilds the target on first access after refresh | Expect a small rebuild cost immediately following a refresh |
| Two beans get out of sync after a refresh | One bean was refresh scoped and a dependent bean was not | Ensure dependent beans are refresh scoped consistently together |

> **Note**
> 
> RefreshScope only updates a setting when its bean is annotated correctly and remains eligible for proxying by the framework.

---

## 12. Testing Performance & Security

### Testing

Verify a refresh scoped bean picks up a changed value after a refresh event without a restart.

### Performance

Proxy overhead from RefreshScope is small per bean but should stay limited to beans that need live updates.

### Security

Settings exposed through refresh scoped beans should still go through the same access controls as any other configuration value.

---

## 13. Best Practices

- Reserve RefreshScope for beans holding settings that change frequently
- Avoid marking beans as refresh scoped without a real need
- Group related refreshable settings into one properties class
- Test refresh behavior for every bean marked with the annotation
- Document which beans support live updates versus startup only values

### Key Takeaway

1. RefreshScope wraps a bean in a proxy that can be rebuilt on refresh
2. Only annotated beans pick up a live settings update
3. Deliberate targeted use avoids unnecessary proxy overhead
4. It is the specific mechanism that makes the broader Config Refresh flow work

