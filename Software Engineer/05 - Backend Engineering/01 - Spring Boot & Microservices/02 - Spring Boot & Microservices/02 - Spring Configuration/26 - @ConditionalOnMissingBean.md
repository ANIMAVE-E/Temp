# @ConditionalOnMissingBean

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-conditionalonmissingbean

*ConditionalOnBean registered a bean only when another bean already existed. This closing topic of the module covers its exact mirror image registering a bean only when a bean of that type does not already exist letting an application quietly override any Spring Boot default.*

![No ObjectMapper bean existing yet with ConditionalOnMissingBean ObjectMapper.class letting the default ObjectMapper register](../images/spring-boot-microservices-a-to-z-conditionalonmissingbean/1787199386737-741648387.png)

---

## 1. What is @ConditionalOnMissingBean?

ConditionalOnMissingBean is a ready made conditional annotation that registers a bean only when no bean of the specified type already exists inside the application context.

This exact mechanism is what lets Spring Boot ship a sensible default for almost everything while still stepping aside the instant a developer defines their own version.

Spring Boot's own default ObjectMapper bean backing off automatically the moment an application defines its own custom ObjectMapper is a realistic picture of this annotation used well.

Nothing about an application's own ObjectMapper bean needs any special marker since simply existing as the right type is enough to win.

> 💡 **Definition**
> 
> ConditionalOnMissingBean is a ready made conditional annotation that registers a bean only when no bean of the specified type already exists inside the application context.

---

## 2. Why Do We Need It?

A framework or a library providing a sensible default needs a clean way to step aside the moment an application supplies its own custom implementation.

This exact need is why almost every popular Spring Boot starter ships at least one bean guarded by this very annotation.

### 2.1 What @ConditionalOnMissingBean Makes Possible

- Shipping a sensible default bean that just works without any configuration
- Letting an application override that default simply by defining its own bean
- Avoiding two competing beans of the same type causing an ambiguous wiring error
- Building a library that feels customizable without forcing every user to configure it

### 2.2 What Would Be Lost Without It

Without this annotation a library would either force every user to configure everything manually or risk clashing with any custom bean a user tried to define.

| Without @ConditionalOnMissingBean | With @ConditionalOnMissingBean |
|---|---|
| A default bean always registers causing a conflict with a custom one | A default bean automatically steps aside for a custom one |
| Every user must configure even the most basic setup manually | A sensible default just works until someone chooses to override it |
| Overriding a default needs excluding an entire autoconfiguration class | Overriding a default needs only defining one bean of the same type |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Spare Tire Used Only When No Other Tire Is Already Mounted**
> 
> A car always carries a spare tire in its trunk ready to be used the moment it is needed. That spare only ever gets mounted onto the wheel when no regular tire is already sitting there doing the job. The instant a driver installs their own proper tire the spare goes right back into the trunk completely untouched. ConditionalOnMissingBean gives a default bean this exact same spare tire role. Spring Boot's own default bean sits ready in the trunk so to speak only getting mounted onto the container when no custom bean of that type is already doing the job letting a developer's own bean always take priority the moment it exists.

![A driver checking whether a regular tire is already mounted with the spare staying in the trunk when one exists and getting mounted only when none does mirroring ConditionalOnMissingBean stepping aside for a custom bean](../images/spring-boot-microservices-a-to-z-conditionalonmissingbean/1787199387147-519262894.png)

---

## 4. Core Concepts

A handful of rules explain exactly how this annotation checks for the absence of a bean.

### 4.1 value Or type Names The Bean To Check For Absence

The value or type attribute names exactly which bean class this annotation should confirm is completely absent from the container.

### 4.2 Registers Only When That Type Is Completely Absent

The annotated bean only registers when the container holds no bean at all matching the specified type at the moment this condition gets evaluated.

### 4.3 Powers Spring Boot's Override Friendly Defaults

Nearly every default bean Spring Boot's own autoconfiguration provides relies on exactly this annotation to stay overridable by any application.

### 4.4 Bean Method Order Inside One Class Matters

Since bean methods inside the very same class process from top to bottom an earlier method in that class already counts as an existing bean for a later check.

### 4.5 A Pair With ConditionalOnBean Forms A Common Pattern

Pairing this annotation with ConditionalOnBean from the previous topic lets a team express both a required dependency and an overridable default together cleanly.

This exact example is one nearly every Spring Boot developer eventually runs into the first time they customize JSON serialization.

![value or type naming the bean to check for absence registering only when that type is completely absent powering Spring Boot's override friendly defaults and bean method order inside one class mattering](../images/spring-boot-microservices-a-to-z-conditionalonmissingbean/1787199387283-302871878.png)

---

## 5. How It Works

A short sequence explains exactly how the container evaluates this annotation.

1. The container reaches the default bean definition carrying ConditionalOnMissingBean
2. It checks the current bean registry for the named type
3. A bean of that type already existing means the default simply backs off
4. No bean of that type existing yet means the default registers normally

![The container reaching the default bean checking the registry for the named type the default backing off when a bean already exists and the default registering when none does](../images/spring-boot-microservices-a-to-z-conditionalonmissingbean/1787199387411-506341372.png)

---

## 6. Architecture & Components

A small default bean guarded by this annotation shows the pattern in its simplest realistic form.

**java**

```java
@Configuration
public class JacksonAutoConfiguration { @Bean @ConditionalOnMissingBean public ObjectMapper objectMapper() { return new ObjectMapper(); }
}
```

This default ObjectMapper only registers when no other ObjectMapper bean already exists letting any application quietly supply its own instead.

**java**

```java
@Bean
@ConditionalOnMissingBean
public PasswordEncoder passwordEncoder() { return new BCryptPasswordEncoder();
}
```

This second default follows the exact same pattern letting a security conscious application override the encoder without touching this class at all.

An application customizing connection timeouts or interceptors on a similar default bean relies entirely on this same override mechanism to take effect.

---

## 7. Setup & Configuration

Defining a custom bean of the exact same type is all it takes to override the default automatically.

**java**

```java
@Configuration
public class AppJacksonConfig { @Bean public ObjectMapper objectMapper() { ObjectMapper mapper = new ObjectMapper(); mapper.registerModule(new JavaTimeModule()); return mapper; }
}
```

The moment this class registers its own ObjectMapper the default one guarded by ConditionalOnMissingBean simply never registers at all.

Nothing about the default class needs to change here since the override happens entirely through the container's own bean resolution.

---

## 8. Basic Implementation

Naming the type explicitly rather than relying on the return type shows the annotation used a bit more defensively.

**java**

```java
@Bean
@ConditionalOnMissingBean(RestTemplate.class)
public RestTemplate restTemplate() { return new RestTemplate();
}
```

Naming the type explicitly here avoids any ambiguity that could arise if the method's own declared return type ever changed unexpectedly.

This small habit costs nothing to adopt and quietly protects against a subtle bug appearing much later during a refactor.

This fallback pattern keeps a majority of applications working with zero configuration while still respecting the few that need something different.

---

## 9. Advanced Concepts

Two details commonly trip up a developer relying on this annotation across several beans.

### 9.1 Earlier Methods In The Same Class Already Count

A bean method defined earlier inside the very same class already counts as an existing bean by the time a later method's ConditionalOnMissingBean check runs.

![Bean methods inside one class processing top to bottom with an earlier method already counting as existing compared to checking a concrete class versus an interface silently causing two beans to register](../images/spring-boot-microservices-a-to-z-conditionalonmissingbean/1787199387491-137295834.png)

### 9.2 A Concrete Class Versus An Interface Mismatch

Checking for a concrete class when a user's custom bean was declared against an interface type can silently fail to detect that custom bean at all.

Reviewing exactly which type a library's default checks against before declaring a custom override helps avoid this exact mismatch.

This pattern is exactly how a team can publish a reusable starter that works immediately while still remaining fully customizable.

---

## 10. Practical / Real-World Usage

Real projects and libraries lean on this annotation constantly wherever a sensible default needs to stay fully overridable.

- A default ObjectMapper that steps aside the moment an application customizes its own
- A default RestTemplate or WebClient bean any application can freely replace
- A starter library shipping a default implementation of its own core interface
- A fallback bean covering a common case while still allowing a specialized override

![Spring Boot's default ObjectMapper backing off automatically the moment an application defines its own custom ObjectMapper](../images/spring-boot-microservices-a-to-z-conditionalonmissingbean/1787199387574-561532042.png)

---

## 11. Error Handling & Troubleshooting

Problems with this annotation usually trace back to bean method ordering or a type mismatch.

| Symptom | What It Usually Means |
|---|---|
| A custom bean never overrides the default | A type or interface mismatch kept the check from detecting the custom bean |
| Two beans of the same type both register unexpectedly | The default and the custom bean were declared against slightly different types |
| A default backs off even though no custom bean was intended | An earlier bean method in the same class unintentionally already supplied that type |
| Overriding a default from a third party library does not work | That library's default was not guarded by ConditionalOnMissingBean at all |

Checking that library's own source or documentation to confirm the default is truly guarded this way usually clears up the confusion.

> **Debugging Tip**
> 
> A custom bean that never overrides a default almost always means a type or interface mismatch kept the ConditionalOnMissingBean check from detecting it.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can deliberately define its own bean of the guarded type to confirm the default correctly steps aside exactly as expected.

This kind of test gives a team confidence that their override mechanism keeps working correctly across future Spring Boot upgrades.

### 12.2 Performance

Checking the bean registry for an absent type costs no more than the equivalent presence check.

This cost stays negligible even across the many default beans a typical Spring Boot application ends up relying on.

### 12.3 Security

A default security related bean guarded this way should still enforce a safe baseline since any application forgetting to override it will end up relying on that default.

Choosing a truly safe default is one of the most important decisions a library author makes when using this annotation for anything security related.

---

## 13. Best Practices

- Name the type explicitly rather than relying only on the method's declared return type
- Keep a default bean's own logic safe and sensible since many applications will simply use it
- Place a fallback bean method carefully relative to other methods in the same class
- Match the checked type exactly against whatever type a custom override is likely to use
- Document clearly which bean type an application needs to define to override a given default

### Key Takeaway

1. ConditionalOnMissingBean registers a bean only when no bean of that type already exists
2. It is the exact mechanism behind Spring Boot's overridable sensible defaults
3. An earlier bean method in the same class already counts as an existing bean
4. A concrete class versus interface mismatch can silently break the override

