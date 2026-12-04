# @ConditionalOnBean

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-conditionalonbean

*ConditionalOnProperty checked a configuration value while the earlier Conditional topic mentioned that a REGISTER_BEAN phase condition can safely inspect other beans. ConditionalOnBean is exactly that kind of condition registering a bean only when another specific bean already exists in the container.*

![A DataSource bean already registered with ConditionalOnBean DataSource.class letting a new bean register only because DataSource exists](../images/spring-boot-microservices-a-to-z-conditionalonbean/1787199299544-560490145.png)

---

## 1. What is @ConditionalOnBean?

ConditionalOnBean is a ready made conditional annotation that registers a bean only when another specified bean already exists inside the application context.

Unlike a property based check this annotation depends entirely on the state of the container itself rather than any configuration value.

A MetricsExporter bean that only registers when a MeterRegistry bean is already present is a realistic picture of this annotation used well.

Nothing about MetricsExporter needs to guard against a missing dependency manually since the annotation already handles that entire concern.

> 💡 **Definition**
> 
> ConditionalOnBean is a ready made conditional annotation that registers a bean only when another specified bean already exists inside the application context.

---

## 2. Why Do We Need It?

A bean that only makes sense alongside another bean benefits from a direct dependency check rather than relying on a fragile assumption.

This kind of direct check replaces what would otherwise be a risky assumption baked silently into a constructor or an init method.

### 2.1 What @ConditionalOnBean Makes Possible

- Registering a bean only when another bean it truly depends on already exists
- Avoiding a broken dependency when an expected bean was never configured
- Building an add on bean that automatically activates alongside its base bean
- Keeping optional integration beans from registering when their target is absent

### 2.2 What Would Be Lost Without It

Without this annotation a bean depending on another optional bean would either fail to start entirely or need clumsy manual null checks scattered through its code.

| Without @ConditionalOnBean | With @ConditionalOnBean |
|---|---|
| A dependent bean may fail to start if its target is missing | The dependent bean simply never registers when its target is missing |
| Checking for another bean needs manual container inspection | One attribute names exactly which bean to check for |
| An add on bean risks breaking a project that never wanted it | An add on bean stays inactive automatically without its target |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Garnish Added Only If The Main Dish Is Already Plated**
> 
> A chef finishing a plate never adds a delicate garnish before the main dish itself is truly sitting there. The garnish only makes sense resting on top of something that already exists on the plate so the chef always checks first whether the main dish has been plated before reaching for that final touch. ConditionalOnBean gives a bean this exact same garnish like behaviour. A MetricsExporter bean only makes sense once a MeterRegistry bean is already sitting in the container so the annotation checks for that existing bean first before ever adding its own dependent bean on top.

![A chef checking whether the main dish is already plated before adding the garnish with the garnish only added when the main dish already exists mirroring ConditionalOnBean checking for an existing bean first](../images/spring-boot-microservices-a-to-z-conditionalonbean/1787199299922-685993721.png)

---

## 4. Core Concepts

A handful of rules explain exactly how this annotation checks the container's existing state.

### 4.1 value Or type Names The Bean To Check For

The value or type attribute names exactly which bean class this annotation should look for already existing in the container.

### 4.2 Evaluated Late During The REGISTER_BEAN Phase

Unlike a Profile check this condition runs late enough during startup that other beans have already had a chance to register before this check happens.

### 4.3 Checks By Type Or By Bean Name

Besides checking by type this annotation can also check for a bean matching a specific name through its separate name attribute.

### 4.4 Registration Order Across Classes Matters

Since this check depends on another bean already existing the order Configuration classes get processed in can directly affect whether this condition passes.

### 4.5 ConditionalOnMissingBean Is The Natural Opposite

The very next topic covers ConditionalOnMissingBean which checks for the exact opposite condition letting the two annotations work together as a matched pair.

![value or type naming the bean to check for evaluation happening late during the REGISTER_BEAN phase checking by type or by bean name and registration order across classes mattering](../images/spring-boot-microservices-a-to-z-conditionalonbean/1787199300012-940976836.png)

---

## 5. How It Works

A short sequence explains exactly how the container evaluates this annotation.

1. The container reaches a candidate bean carrying ConditionalOnBean
2. It checks the current bean registry for a bean matching the named type
3. A matching bean already present lets the new bean register successfully
4. No matching bean present means the new bean is simply skipped

![The container reaching a bean carrying ConditionalOnBean checking the registry for the named bean and registering the new bean only when a matching bean already exists](../images/spring-boot-microservices-a-to-z-conditionalonbean/1787199300156-772873831.png)

---

## 6. Architecture & Components

A small bean guarded by this annotation shows the pattern in its simplest realistic form.

**java**

```java
@Bean
@ConditionalOnBean(MeterRegistry.class)
public MetricsExporter metricsExporter(MeterRegistry meterRegistry) { return new MetricsExporter(meterRegistry);
}
```

This bean only registers when a MeterRegistry bean is already present letting it safely receive that bean as a constructor argument without any risk of a missing dependency.

**java**

```java
@Bean
@ConditionalOnBean(CacheManager.class)
public CacheMetricsBinder cacheMetricsBinder(CacheManager cacheManager) { return new CacheMetricsBinder(cacheManager);
}
```

This second example follows the exact same pattern binding metrics onto a cache manager only when that cache manager already exists.

This exact pairing mirrors how many observability libraries stay silent entirely until their required registry bean shows up.

---

## 7. Setup & Configuration

A separate Configuration class supplying the checked bean shows exactly what makes this condition pass.

**java**

```java
@Configuration
public class MetricsConfig { @Bean public MeterRegistry meterRegistry() { return new SimpleMeterRegistry(); }
}
```

As long as this class gets processed before MetricsExporter's own condition runs the MeterRegistry bean will already exist making the check pass cleanly.

Placing both classes inside the same package makes this dependency relationship easy for a developer to spot at a glance.

A health check registered this way never reports on a service the application was never configured to call in the first place.

---

## 8. Basic Implementation

Checking for a bean by its exact name rather than its type shows the annotation's alternate matching mode.

**java**

```java
@Bean
@ConditionalOnBean(name = "primaryDataSource")
public ConnectionPoolMonitor connectionPoolMonitor() { return new ConnectionPoolMonitor();
}
```

This bean only registers when a bean specifically named primaryDataSource already exists regardless of how many other DataSource beans might also be present.

Checking by name this way avoids any ambiguity that could arise if several DataSource beans of the same type happened to exist together.

Staying silent this way is almost always preferable to throwing a confusing startup error over an optional integration nobody intended to use.

---

## 9. Advanced Concepts

Two details are worth understanding clearly before relying on this annotation across several Configuration classes.

### 9.1 A Not Yet Registered Bean Can Cause An Unexpected Failure

If the checked bean has not been registered yet by the time this condition runs due to processing order the check can unexpectedly return false.

![The checked bean not yet being registered causing the condition to unexpectedly fail compared to AutoConfigureAfter managing this exact ordering problem](../images/spring-boot-microservices-a-to-z-conditionalonbean/1787199300228-731423921.png)

### 9.2 AutoConfigureAfter Manages This Exact Ordering Problem

Spring Boot's own AutoConfigureAfter annotation exists specifically to guarantee one Configuration class processes after another solving this ordering concern directly.

Spring Boot's own autoconfiguration classes rely heavily on this exact annotation to keep their many interdependent conditions resolving correctly.

This decorator pattern keeps caching entirely optional letting a project add or remove cache support without touching the decorated bean itself.

---

## 10. Practical / Real-World Usage

Real projects reach for this annotation whenever a bean's usefulness depends entirely on another bean already being present.

- A metrics exporter that only activates when a metrics registry is already configured
- An add on health check that only registers when its target service client already exists
- A caching decorator that only wraps a bean when a cache manager is already present
- An optional integration bean that stays silent when its required dependency is missing

![A MeterRegistry bean already present with ConditionalOnBean MeterRegistry.class letting MetricsExporter register safely](../images/spring-boot-microservices-a-to-z-conditionalonbean/1787199300315-558464281.png)

---

## 11. Error Handling & Troubleshooting

Problems with this annotation usually trace back to processing order or a mismatched bean name.

| Symptom | What It Usually Means |
|---|---|
| A bean never registers despite its target clearly being configured | The target bean has not been processed yet due to class ordering |
| A name based check never matches | The referenced bean name does not exactly match the real bean's name |
| A bean registers inconsistently across different runs | Component scanning discovered classes in a different order that run |
| Two beans checking for each other never resolve | A circular dependency exists between the two conditional checks |

Redesigning one of the two beans to depend on something less circular almost always resolves this kind of deadlock cleanly.

> **Debugging Tip**
> 
> A bean that never registers despite its target clearly being configured almost always means that target bean has not been processed yet due to class ordering.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can include or exclude the target Configuration class to deliberately control whether a ConditionalOnBean guarded bean registers for that specific test.

This deliberate control lets a test verify both the presence and the absence outcome without needing two entirely separate test setups.

### 12.2 Performance

Checking the bean registry through this annotation adds a small one time cost during startup that stays negligible compared to overall application boot time.

This cost stays negligible even across several ConditionalOnBean guarded classes layered throughout a larger application.

### 12.3 Security

An add on bean guarded this way should still validate its dependency properly at runtime rather than assuming the conditional check alone guarantees a fully correct setup.

A quick runtime check inside the bean's own constructor adds an extra layer of safety beyond what the conditional annotation alone provides.

---

## 13. Best Practices

- Prefer checking by type unless a specific bean name truly needs to be targeted
- Use AutoConfigureAfter whenever registration order could realistically become a problem
- Keep an add on bean's logic tolerant of its dependency changing shape over time
- Document clearly which bean a ConditionalOnBean guarded class depends on
- Test both the presence and absence of the target bean to confirm both outcomes behave correctly

### Key Takeaway

1. ConditionalOnBean registers a bean only when another specified bean already exists
2. It evaluates late enough during startup that other beans may already be registered
3. It can check by bean type or by an exact bean name
4. Registration order across Configuration classes can directly affect whether this check passes

