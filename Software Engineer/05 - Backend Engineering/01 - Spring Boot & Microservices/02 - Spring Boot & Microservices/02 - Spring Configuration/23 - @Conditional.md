# @Conditional

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-conditional

*Conditional Configuration introduced the general idea of a custom Condition class deciding whether a bean registers. This topic goes deeper into the Conditional annotation itself covering combining several conditions together and the rich context every condition can inspect.*

![Conditional with an array of ConditionA and ConditionB where both must return true for the bean to register](../images/spring-boot-microservices-a-to-z-conditional/1787199123361-520511773.png)

---

## 1. What is @Conditional in Full Detail?

Conditional accepts an array of Condition classes rather than just one meaning every single class listed must return true before the annotated bean is allowed to register.

Each Condition class receives a ConditionContext object giving it access to the Environment the BeanFactory the ClassLoader and more depending on exactly what that condition needs to check.

A bean requiring both a specific driver class on the classpath and a specific feature flag enabled together through two separate Condition classes is a realistic picture of this deeper usage.

Neither Condition class needs to know the other exists since the container alone combines their individual results together.

> 💡 **Definition**
> 
> Conditional in full detail accepts an array of Condition classes requiring every one to return true and gives each class a rich ConditionContext to inspect the environment the bean factory and more.

---

## 2. Why Do We Need This Deeper Usage?

A single Condition class rarely captures every real requirement a bean might have making combined conditions and a richer context truly necessary.

Recognizing when one Condition class has grown too broad and should split into two focused ones is a useful skill to develop over time.

### 2.1 What This Deeper Usage Makes Possible

- Requiring several independent checks to all pass before a bean registers
- Reading the active Environment directly from inside a custom condition
- Inspecting the BeanFactory to check what other beans already exist
- Controlling exactly when during startup a condition gets evaluated

### 2.2 What Would Be Lost Without It

Without combining conditions and a rich context a developer would need to cram several unrelated checks into one single Condition class making it harder to reuse any of them individually.

| Without Deeper Conditional Usage | With Deeper Conditional Usage |
|---|---|
| Several checks get tangled inside one Condition class | Each check stays its own small reusable Condition class |
| A condition has no clean way to inspect other beans | ConditionContext exposes the BeanFactory directly |
| Every condition evaluates at the same fixed moment | ConfigurationPhase controls exactly when evaluation happens |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: An Airport Security Checkpoint With Several Independent Scanners**
> 
> An airport security checkpoint never relies on just one scanner to clear a passenger. A metal detector checks for hidden objects a baggage scanner checks the contents of a bag and an ID check confirms identity each scanner focused on its own single concern using its own specialized tool. A passenger only continues through the checkpoint once every single scanner has cleared them. Conditional with an array of Condition classes works exactly like this checkpoint. Each Condition class plays the role of one scanner focused on its own check using whatever tool from ConditionContext it needs while a bean only registers once every single one of those conditions has returned true.

![A passenger clearing a metal detector a baggage scanner and an ID check in sequence with clearing every scanner allowing entry mirroring an array of Condition classes all needing to return true](../images/spring-boot-microservices-a-to-z-conditional/1787199123787-317462919.png)

---

## 4. Core Concepts

A handful of rules explain exactly how this deeper form of Conditional behaves.

### 4.1 An Array Of Condition Classes Means AND

Listing several Condition classes inside Conditional requires every single one to return true since the array combines with AND logic rather than OR.

### 4.2 ConditionContext Exposes Environment BeanFactory And More

The ConditionContext parameter passed into matches gives a condition access to getEnvironment getBeanFactory getClassLoader getResourceLoader and getRegistry.

### 4.3 AnnotatedTypeMetadata Reads The Class's Own Attributes

The second parameter passed into matches lets a condition inspect the annotations and attributes present on the exact class or method currently being evaluated.

### 4.4 ConfigurationPhase Controls When Evaluation Happens

A Condition can implement ConfigurationCondition to declare whether it should be evaluated during configuration parsing or later during bean registration.

### 4.5 getRegistry Exposes The Raw BeanDefinitionRegistry

Beyond the BeanFactory the registry accessor gives a condition direct access to every registered bean definition for an even lower level inspection when needed.

![An array of Condition classes meaning AND ConditionContext exposing environment and bean factory AnnotatedTypeMetadata reading the class's own attributes and ConfigurationPhase controlling when evaluation happens](../images/spring-boot-microservices-a-to-z-conditional/1787199123873-483863436.png)

---

## 5. How It Works

A short sequence explains exactly how the container evaluates an array of Condition classes.

1. The container reaches a bean carrying Conditional with several listed classes
2. It evaluates each Condition class's matches method in order
3. It short circuits the moment any single condition returns false
4. The bean only registers once every listed condition has returned true

![The container reaching the Conditional array evaluating each Condition class in order short circuiting on the first false result and only registering the bean when every condition passes](../images/spring-boot-microservices-a-to-z-conditional/1787199123999-69220690.png)

---

## 6. Architecture & Components

Two small Condition classes combined together show exactly how this AND logic looks in practice.

**java**

```java
@Bean
@Conditional({DriverPresentCondition.class, FeatureEnabledCondition.class})
public AdvancedReportingService advancedReportingService() { return new AdvancedReportingService();
}
```

This bean only registers when both the driver is present on the classpath and the feature flag is enabled since either condition alone is not enough.

**java**

```java
public class DriverPresentCondition implements Condition { @Override public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata) { return ClassUtils.isPresent("org.postgresql.Driver", context.getClassLoader()); }
}
```

This second class checks only the classpath leaving the feature flag check entirely to the other class listed alongside it.

This exact pairing is one of the most common combinations a team reaches for once a feature depends on an optional external library.

---

## 7. Setup & Configuration

Reading the Environment directly from inside a Condition class shows ConditionContext used for a property based check.

**java**

```java
public class FeatureEnabledCondition implements Condition { @Override public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata) { return context.getEnvironment().getProperty("reporting.advanced.enabled", Boolean.class, false); }
}
```

This class reuses the exact typed getProperty method in the earlier Environment topic this module revisited.

Reusing a familiar method here keeps a custom condition's logic easy to follow for anyone who already understands Environment.

---

## 8. Basic Implementation

Reading annotation attributes through AnnotatedTypeMetadata shows a more advanced Condition class inspecting the class it is evaluating.

**java**

```java
public class RequiresRoleCondition implements Condition { @Override public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata) { Map<String, Object> attrs = metadata.getAnnotationAttributes("com.example.RequiresRole"); return attrs!= null && "admin".equals(attrs.get("value")); }
}
```

This class reads a custom RequiresRole annotation's own attribute value directly off the class being evaluated rather than checking an external source at all.

This pattern is especially useful when a bean's registration should depend on how it was itself annotated rather than on any outside configuration.

This self referential style of check keeps a bean's registration logic tightly coupled to how that bean itself was annotated.

---

## 9. Advanced Concepts

Two details are worth understanding clearly before writing a condition that depends on evaluation timing.

### 9.1 PARSE_CONFIGURATION Runs Before Bean Methods Are Considered

A condition returning PARSE dash CONFIGURATION from getConfigurationPhase gets evaluated very early before the container even looks at that class's individual bean methods.

![PARSE_CONFIGURATION phase being evaluated before bean methods are even considered compared to REGISTER_BEAN phase safely inspecting other beans already in the registry](../images/spring-boot-microservices-a-to-z-conditional/1787199124080-193748040.png)

### 9.2 REGISTER_BEAN Runs Late Enough To Inspect Other Beans

A condition returning REGISTER dash BEAN instead runs later during actual bean registration making it safe to inspect the BeanFactory for beans that may already exist.

ConditionalOnBean covered in the very next topic relies on exactly this later timing to safely check for an existing bean.

Building a small library of these focused classes lets a team mix and match them across many beans without duplicating any logic.

---

## 10. Practical / Real-World Usage

Real projects reach for combined conditions and a rich context whenever a single simple check is not quite enough.

- A bean requiring both a classpath dependency and an enabled feature flag together
- A condition reading a custom annotation's own attribute to decide its outcome
- A condition timed to run late enough to safely check whether another bean already exists
- A reusable set of small focused Condition classes combined differently across several beans

![DriverPresentCondition and FeatureEnabledCondition both checked together with the bean registering only when both are satisfied](../images/spring-boot-microservices-a-to-z-conditional/1787199124164-986921652.png)

---

## 11. Error Handling & Troubleshooting

Problems with combined conditions usually trace back to evaluation order or an unexpected phase mismatch.

| Symptom | What It Usually Means |
|---|---|
| A bean never registers despite one condition clearly passing | A different condition in the same array is quietly returning false |
| A REGISTER_BEAN condition throws while checking another bean | That other bean was not registered yet at that point |
| An annotation attribute read through metadata returns null | The annotation name string does not exactly match the real annotation |
| A condition behaves differently depending on class ordering | The condition incorrectly assumed a PARSE_CONFIGURATION timing guarantee |

Reviewing whether that condition truly needs PARSE_CONFIGURATION timing or could safely move to REGISTER_BEAN often resolves this kind of ordering issue.

Getting this timing choice right avoids a subtle race where a condition checks for a bean before the container has created it yet.

> **Debugging Tip**
> 
> A bean that never registers despite one condition clearly passing almost always means a different condition inside the same array is quietly returning false.

---

## 12. Testing Performance & Security

### 12.1 Testing

Each small Condition class in an array can be unit tested completely independently before ever combining them together on a real bean.

This independent testing keeps a mistake in one condition from hiding behind a passing result from another condition in the same array.

### 12.2 Performance

Evaluating several small conditions together costs about the same as one larger condition since the total amount of logic executed stays roughly equal.

This holds true even for a bean combining three or four separate Condition classes together in its array.

### 12.3 Security

A RequiresRole style condition reading an annotation attribute should never be treated as a full authorization mechanism since it only controls bean registration not runtime access.

A proper authorization framework still belongs at the request handling layer regardless of how a bean happened to be conditionally registered.

---

## 13. Best Practices

- Keep each Condition class in an array focused on exactly one independent check
- Choose REGISTER_BEAN whenever a condition truly needs to inspect other beans
- Use AnnotatedTypeMetadata sparingly and only when a class's own attributes truly matter
- Test each Condition class in isolation before combining several together
- Document which phase a custom condition runs in whenever that choice is not obvious

### Key Takeaway

1. An array of Condition classes inside Conditional combines with AND logic
2. ConditionContext exposes the Environment BeanFactory ClassLoader and more
3. AnnotatedTypeMetadata lets a condition read the evaluated class's own attributes
4. ConfigurationPhase controls whether a condition runs early or late during startup

