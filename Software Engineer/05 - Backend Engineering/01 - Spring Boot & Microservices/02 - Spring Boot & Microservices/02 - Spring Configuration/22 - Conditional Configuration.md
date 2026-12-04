# Conditional Configuration

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-conditional-configuration

*Profile already restricted a bean based on which environment was active but that is really just one narrow example of a much bigger idea. This topic introduces Conditional Configuration as the general mechanism Profile itself is quietly built on top of.*

![A candidate bean definition passing through any arbitrary condition check with a matching result registering the bean and a failing result skipping it entirely](../images/spring-boot-microservices-a-to-z-conditional-configuration/1787199035757-829311102.png)

---

## 1. What is Conditional Configuration?

Conditional Configuration is the general mechanism that lets a bean definition register only when an arbitrary custom check written in plain Java returns true.

Profile is really just one specific example of this broader mechanism checking active profile names while Conditional itself can check absolutely anything a developer writes logic for.

A custom OnCloudPlatformCondition checking an environment variable to decide whether a set of cloud specific beans should register is a realistic picture of this broader mechanism in action.

Nothing about this custom class needed any special support from the container beyond implementing one simple interface correctly.

> 💡 **Definition**
> 
> Conditional Configuration is the general mechanism that lets a bean definition register only when an arbitrary custom check written in plain Java returns true.

---

## 2. Why Do We Need It?

A project sometimes needs to decide whether a bean should exist based on something far more specific than just which profile happens to be active.

This need becomes clear the moment a team runs into a situation none of the existing profile based rules were ever designed to handle.

### 2.1 What Conditional Configuration Makes Possible

- Registering a bean based on absolutely any custom logic a developer can express in code
- Checking whether a specific class is present on the classpath before registering a bean
- Checking whether another bean already exists before registering a competing one
- Building an entirely new family of reusable conditional annotations for a specific need

### 2.2 What Would Be Lost Without It

Without this general mechanism every specialized conditional annotation such as ConditionalOnProperty would need its own completely separate implementation from scratch.

| Without Conditional Configuration | With Conditional Configuration |
|---|---|
| Only profile based conditions would be possible | Any custom logic can decide whether a bean registers |
| Every specialized check needs its own separate mechanism | Every specialized check reuses the same underlying interface |
| A brand new kind of check requires deep container changes | A brand new kind of check just implements one simple interface |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Bouncer Enforcing Whatever Rule Is Posted That Night**
> 
> A nightclub bouncer never enforces just one fixed rule forever. Some nights the rule posted at the door is a strict dress code other nights it is a guest list and other nights it is simply checking for a valid member card. The bouncer's job never changes only the specific rule being checked changes from night to night. Conditional Configuration gives the container this exact same flexible bouncer role. Profile is like one specific rule the bouncer already knows how to check but Conditional lets a developer hand the bouncer a completely different rule to check instead whatever that particular situation calls for.

![A bouncer checking outfits on a dress code night names on a guest list night and cards on a member card night mirroring Conditional letting any custom rule decide whether a bean registers](../images/spring-boot-microservices-a-to-z-conditional-configuration/1787199036236-104978568.png)

---

## 4. Core Concepts

A handful of rules explain exactly how this general mechanism works underneath every specialized conditional annotation.

### 4.1 The Condition Interface Has One matches Method

Any class implementing the Condition interface only needs to provide one method named matches that returns true or false for a given context.

### 4.2 Conditional Plugs A Custom Condition Onto A Bean

Writing Conditional with a reference to a custom Condition class ties that bean's registration directly to whatever logic that class's matches method contains.

### 4.3 Profile Itself Is Built On Top Of This Mechanism

Profile internally uses its own Condition implementation checking active profile names meaning it was never a separate special case to begin with.

### 4.4 Spring Boot Ships Many Ready Made Conditions

Spring Boot already provides several polished conditional annotations built on this exact mechanism covering property checks bean presence checks and more.

### 4.5 The Next Few Topics Cover These Ready Made Conditions

ConditionalOnProperty ConditionalOnBean and ConditionalOnMissingBean each get their own dedicated topic right after this one since each solves a distinct common need.

![The Condition interface having one matches method Conditional plugging a custom Condition onto a bean Profile being built on this mechanism and Spring Boot shipping many ready made conditions](../images/spring-boot-microservices-a-to-z-conditional-configuration/1787199036319-194690942.png)

---

## 5. How It Works

A short sequence explains exactly how the container evaluates a Conditional annotated bean.

1. The container finds a candidate bean definition carrying Conditional
2. It instantiates the referenced Condition class
3. It calls matches passing the current evaluation context
4. A true result registers the bean while a false result skips it entirely

![The container finding a bean carrying Conditional instantiating the referenced Condition class calling matches with the current context and a true result registering the bean while false skips it](../images/spring-boot-microservices-a-to-z-conditional-configuration/1787199036461-513395984.png)

---

## 6. Architecture & Components

A minimal custom Condition class shows exactly how this interface gets implemented in practice.

**java**

```java
public class OnCloudPlatformCondition implements Condition { @Override public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata) { return context.getEnvironment().containsProperty("CLOUD_PLATFORM"); }
}
```

This class checks for one specific environment variable using the exact Environment interface in an earlier topic this module.

**java**

```java
context.getEnvironment().getProperty("CLOUD_PLATFORM");
```

A slightly more detailed check like this one could inspect the exact value of that variable rather than only confirming it exists.

---

## 7. Setup & Configuration

Attaching this custom Condition to a bean only needs the Conditional annotation referencing the class directly.

**java**

```java
@Bean
@Conditional(OnCloudPlatformCondition.class)
public CloudMetricsPublisher cloudMetricsPublisher() { return new CloudMetricsPublisher();
}
```

This bean only registers when the CLOUD dash PLATFORM environment variable is present exactly as the custom Condition class decided.

Removing that environment variable from a local machine is an easy way to confirm this bean correctly disappears from the application context.

This same pattern extends naturally to detecting a specific container orchestration platform rather than only a cloud provider.

---

## 8. Basic Implementation

Combining Conditional with a class check shows how flexible a custom Condition can be beyond just checking a property.

**java**

```java
public class OnDatabaseDriverPresentCondition implements Condition { @Override public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata) { return ClassUtils.isPresent("org.postgresql.Driver", context.getClassLoader()); }
}
```

This particular check inspects the classpath itself deciding whether a bean should register based on whether a specific driver class happens to be available.

A project supporting more than one database driver could use a matching pair of these classpath checks to register exactly the right implementation automatically.

This kind of check is especially useful for a library that supports several optional integrations without forcing every user to depend on all of them.

---

## 9. Advanced Concepts

Two details are worth understanding clearly before writing a custom Condition class of your own.

### 9.1 A Custom Condition Class Needs A No Arg Constructor

The container instantiates a Condition class fresh through reflection meaning it needs a no arg constructor and should stay stateless between calls.

![A custom Condition class needing a no arg constructor and staying stateless compared to Conditional used as a meta annotation building a reusable annotation like ConditionalOnProperty](../images/spring-boot-microservices-a-to-z-conditional-configuration/1787199036545-905408541.png)

### 9.2 Conditional Can Power A Whole Family Of Annotations

Using Conditional as a meta annotation on a brand new custom annotation is exactly how Spring Boot built ConditionalOnProperty and every other specialized conditional annotation covered in upcoming topics.

Building a team's own reusable annotation this way keeps a recurring conditional pattern from being copy pasted across many separate bean definitions.

A rule like this often exists temporarily during a migration letting old and new implementations coexist safely until the migration finishes.

Sharing a custom annotation like this across several projects at the same organization saves every team from reinventing the same conditional logic separately.

---

## 10. Practical / Real-World Usage

Real projects reach for a custom Condition whenever none of the ready made conditional annotations quite fit a specific need.

- A cloud platform detection condition enabling platform specific beans automatically
- A classpath presence check choosing between two competing driver implementations
- A custom business rule deciding whether a legacy compatibility bean should register
- A reusable custom annotation built on Conditional for a team's own recurring pattern

![OnCloudPlatformCondition checking an environment variable that detects the platform with cloud specific beans registering only when running on that platform](../images/spring-boot-microservices-a-to-z-conditional-configuration/1787199036635-50274540.png)

---

## 11. Error Handling & Troubleshooting

Problems with a custom Condition usually trace back to a missing constructor or unexpected evaluation timing.

| Symptom | What It Usually Means |
|---|---|
| The container fails to instantiate the Condition class | That class is missing the required no arg constructor |
| A bean never registers despite the condition looking correct | The matches method itself contains a logic mistake |
| A condition behaves inconsistently across runs | The Condition class accidentally holds mutable state between calls |
| A custom annotation built on Conditional does not work as expected | The underlying Condition class referenced by the meta annotation is incorrect |

Tracing back to the exact Condition class the meta annotation references usually reveals where the actual mistake lives.

> **Debugging Tip**
> 
> A bean that never registers despite an apparently correct condition almost always means the matches method itself contains a small logic mistake worth stepping through directly.

---

## 12. Testing Performance & Security

### 12.1 Testing

A custom Condition class can be unit tested directly by calling matches with a mocked context completely independent of the Spring container.

This kind of test runs extremely fast since it never needs to start any part of the actual application to verify the logic.

### 12.2 Performance

Evaluating a custom Condition adds a small one time cost during bean registration that stays negligible compared to overall application startup time.

This cost stays negligible even for a project relying on several custom Condition classes across its configuration.

### 12.3 Security

A Condition that checks a sensitive environment variable should avoid logging that variable's value even while explaining why a bean did or did not register.

Logging only whether the check passed or failed rather than the underlying value keeps a debugging message useful without exposing anything sensitive.

---

## 13. Best Practices

- Keep a custom Condition class stateless since the container may instantiate it repeatedly
- Prefer a ready made Spring Boot conditional annotation before writing a custom Condition
- Use Conditional as a meta annotation to build a clean reusable annotation for a recurring need
- Write a focused unit test directly against a custom Condition class's matches method
- Document clearly what a custom Condition checks since its logic is not always obvious from the name

### Key Takeaway

1. Conditional Configuration is the general mechanism every specialized conditional annotation builds on
2. The Condition interface only requires one matches method returning true or false
3. Profile itself is built on top of this exact same underlying mechanism
4. Conditional can serve as a meta annotation to build an entirely new reusable annotation

