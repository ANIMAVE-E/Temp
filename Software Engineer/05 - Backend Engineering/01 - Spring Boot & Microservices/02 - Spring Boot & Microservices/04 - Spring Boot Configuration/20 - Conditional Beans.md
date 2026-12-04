# Conditional Beans

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-conditional-beans

*Conditional ConditionalOnProperty ConditionalOnBean and ConditionalOnMissingBean each got their own dedicated topic earlier in this course focused mostly on how Spring Boot's own auto configuration uses them internally. This topic covers using those exact same annotations directly in ordinary application code.*

![ConditionalOnProperty and ConditionalOnMissingBean both contributing to whether a bean gets registered](../images/spring-boot-microservices-a-to-z-conditional-beans/1787209623065-72739530.png)

---

## 1. What are Conditional Beans?

A conditional bean is any bean whose registration depends on a runtime condition rather than always registering unconditionally. Every annotation covered individually earlier in this course can be applied directly to a project's own beans rather than only inside library auto configuration.

> 💡 **Definition**
> 
> A conditional bean is a bean guarded by one or more condition annotations such as ConditionalOnProperty ConditionalOnBean or ConditionalOnMissingBean so that it only registers when its underlying conditions are satisfied at startup.

---

## 2. Why Do We Need This In Application Code?

Auto configuration is not the only place conditional registration is useful. Ordinary application code regularly needs the exact same flexibility.

### 2.1 Common Reasons To Reach For This

- A feature flag that should fully remove a bean from the container rather than merely disabling it internally
- A sensible default bean that should back off automatically the moment a developer supplies their own
- An optional integration bean that should only register when its supporting dependency is also present
- A debug or diagnostic bean that should exist only in specific configurations

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Vault Requiring Two Keys**
> 
> A dual key vault will not open unless both keys turn together. Either key alone does nothing at all. Only the combination of both conditions being satisfied opens the vault. Stacking condition annotations on one bean works the same way. Every single condition attached to that bean needs to pass before the bean registers. One passing condition alongside one failing condition still keeps the bean out entirely.

![A vault requiring two keys turned together before it opens mirroring how every stacked condition must pass before a bean registers](../images/spring-boot-microservices-a-to-z-conditional-beans/1787209623344-546217259.png)

---

## 4. Core Concepts

Three combinations show up repeatedly enough in real projects to deserve naming directly.

### 4.1 Feature Toggle Pattern

ConditionalOnProperty alone lets a single property fully remove a bean and everything depending on it from the container rather than only disabling behaviour internally.

### 4.2 Opt-In Default Pattern

ConditionalOnMissingBean provides a sensible fallback implementation that quietly steps aside the moment a developer registers their own bean of the same type.

### 4.3 Plugin Pattern

ConditionalOnBean only registers a bean when some other specific bean already exists which is exactly how an optional integration can safely depend on another optional piece.

![ConditionalOnProperty for feature toggles ConditionalOnMissingBean for opt in defaults and ConditionalOnBean for the plugin pattern](../images/spring-boot-microservices-a-to-z-conditional-beans/1787209623474-919687086.png)

---

## 5. How It Works

Every condition attached to a bean gets evaluated and every single one has to pass before that bean registers at all.

1. The container reaches a candidate bean method carrying one or more condition annotations
2. Every attached condition is evaluated in turn
3. A bean whose every condition passes gets registered normally
4. A bean where even one condition fails gets skipped entirely with no partial registration

![A candidate bean method having every condition checked with a bean registered only when all pass and skipped when any fail](../images/spring-boot-microservices-a-to-z-conditional-beans/1787209623531-556637637.png)

---

## 6. Architecture & Components

ConditionEvaluator runs during the same configuration class processing phase covered in the Conditional topic earlier in this course. ConditionalOnBean specifically depends on bean definition order since it can only see beans already registered by the point it runs.

![ConditionEvaluator running during the configuration phase where bean definition order matters](../images/spring-boot-microservices-a-to-z-conditional-beans/1787209623585-210468449.png)

---

## 7. Setup & Configuration

**properties**

```properties
app.feature.beta-search=true
```

---

## 8. Basic Implementation

**java**

```java
@Configuration
public class SearchConfig { @Bean @ConditionalOnProperty(name = "app.feature.beta-search", havingValue = "true") public SearchService betaSearchService() { return new BetaSearchService(); } @Bean @ConditionalOnMissingBean(SearchService.class) public SearchService defaultSearchService() { return new DefaultSearchService(); }
}
```

Setting the beta search property registers BetaSearchService which then satisfies ConditionalOnMissingBean on defaultSearchService and quietly keeps it out of the container.

---

## 9. Advanced Concepts

### 9.1 Order Sensitivity

ConditionalOnMissingBean and ConditionalOnBean only see beans already processed by the point they run which means declaration order inside the same configuration class matters for these two annotations specifically.

### 9.2 Combining With @Profile

Profile and a Conditional annotation can sit on the same bean together and both still need to pass since Profile is itself just another condition under the hood as covered in the Profile Management topic.

---

## 10. Practical / Real-World Usage

![app.feature.beta-search guarded by ConditionalOnProperty registering BetaSearchService](../images/spring-boot-microservices-a-to-z-conditional-beans/1787209623641-252276537.png)

- A beta feature bean removed entirely from production through one property
- A default implementation stepping aside automatically once a developer provides their own
- An optional metrics bean that only registers when a metrics client bean is already present
- A debug only bean guarded so it never accidentally ships to production

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| Bean silently missing at runtime | One of its stacked conditions quietly failed with no obvious error |
| ConditionalOnMissingBean does not back off as expected | Declaration order placed it before the bean it was supposed to detect |
| Feature flag has no effect | A typo in the property name or the expected havingValue |
| Two beans of the same type both register unexpectedly | A ConditionalOnMissingBean guard was left off one of the candidates |

> **Debugging Tip**
> 
> The debug startup flag covered in an earlier module prints a full condition evaluation report explaining exactly why every conditional bean did or did not register which beats guessing every time.

---

## 12. Testing Performance & Security

### 12.1 Testing

ApplicationContextRunner lets a test load a minimal context with specific properties set which is the cleanest way to verify a conditional bean registers or backs off exactly as expected.

### 12.2 Performance

Condition evaluation runs once during startup and a skipped bean costs nothing at runtime since it is never created in the first place.

### 12.3 Security

A debug or diagnostic bean left without a proper condition guard can leak into production the same way an unguarded Profile bean can which makes this worth the same review discipline.

---

## 13. Best Practices

- Reach for ConditionalOnProperty when a feature needs to disappear rather than merely toggle internally
- Reach for ConditionalOnMissingBean when providing a default a developer should be free to override
- Keep condition heavy configuration classes small and focused since stacked conditions get harder to reason about at scale
- Use the debug startup flag whenever a conditional bean behaves unexpectedly rather than guessing

### Key Takeaway

1. Conditional annotations work exactly the same in application code as they do inside auto configuration
2. Every stacked condition on one bean must pass together before it registers
3. ConditionalOnMissingBean and ConditionalOnBean are sensitive to declaration order
4. The debug startup flag explains exactly why any conditional bean did or did not register

