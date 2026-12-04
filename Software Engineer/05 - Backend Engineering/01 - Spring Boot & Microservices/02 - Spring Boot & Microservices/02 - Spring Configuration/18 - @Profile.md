# @Profile

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-profile

*Module 1 covered Profiles as a general concept explaining why an environment needs different configuration. This topic covers the exact annotation that puts that concept into practice by deciding whether a bean definition even exists for a given startup.*

![Profile dev on DevDataSourceConfig and Profile prod on ProdDataSourceConfig with only the matching config becoming a bean based on the active profile](../images/spring-boot-microservices-a-to-z-profile/1787198679224-59603744.png)

---

## 1. What is @Profile?

Profile is an annotation placed on a class or a bean method that restricts that bean definition to only register when a matching profile is active during startup.

A DevDataSourceConfig class marked with Profile dev never even becomes a candidate bean unless the dev profile happens to be active for that particular run.

Two separate datasource configuration classes each tagged for its own environment with only one ever registering for a given run is a realistic picture of this annotation used well.

Nothing about either class needs to know the other one exists since the container alone decides which one applies for a given startup.

> 💡 **Definition**
> 
> Profile is an annotation placed on a class or a bean method that restricts that bean definition to only register when a matching profile is active during startup.

---

## 2. Why Do We Need It?

A project that behaves differently across environments benefits from choosing entire bean definitions conditionally rather than branching inside a single class.

This benefit grows clearer the more an implementation diverges between environments since a single branching class quickly becomes hard to follow.

### 2.1 What @Profile Makes Possible

- Registering a completely different bean implementation per environment
- Keeping environment specific code cleanly separated into its own class
- Avoiding a tangle of conditional logic inside a single shared bean
- Letting the container decide at startup rather than at runtime which bean applies

### 2.2 What Would Be Lost Without It

Without Profile a developer would need manual conditional logic scattered inside a bean method just to pick the right implementation for the current environment.

| Without @Profile | With @Profile |
|---|---|
| A single bean method branches internally per environment | Each environment gets its own clean bean definition |
| Unused environment logic still loads inside the same class | An unmatched bean definition never even gets created |
| Testing one environment often drags in another's logic | Each environment's beans stay fully isolated from the others |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Costume Rack Sorted By Show Time**
> 
> A theatre company keeps two separate costume sets ready backstage for the very same actor. Before the curtain rises the stage manager checks whether today's performance is the afternoon matinee or the evening show and only pulls the matching costume set off the rack. The other costume set never leaves the rack at all for that particular performance. Profile plays the exact same stage manager role for a Spring application. Before the container finishes starting it checks which profile is active and only pulls the matching bean definition off the rack letting the other definition sit completely untouched for that run.

![A stage manager checking whether the matinee or evening show is scheduled pulling only the matching costume set off the rack while the other costume never leaves the rack](../images/spring-boot-microservices-a-to-z-profile/1787198679655-414313839.png)

---

## 4. Core Concepts

A handful of rules explain exactly how Profile behaves once the container encounters it.

### 4.1 Can Annotate A Class Or A Single Bean Method

Profile can sit on an entire Configuration class or on just one individual Bean method inside a class that otherwise has no restriction.

### 4.2 Evaluated During Bean Registration Not At Runtime

The check happens once while the container is building its list of bean definitions rather than being re-evaluated every time the bean gets used later.

### 4.3 Matched Against spring.profiles.active

The profile name written inside the annotation gets compared directly against whatever profiles were activated for that particular startup.

### 4.4 An Exclamation Mark Negates A Profile

Writing an exclamation mark before a profile name registers that bean whenever that specific profile is not active rather than when it is.

### 4.5 A Class Level Restriction Applies To Every Bean Inside

Placing Profile on a Configuration class restricts every single Bean method defined inside that class rather than needing the annotation repeated on each one.

![Can annotate a class or a single bean method evaluated during bean registration not at runtime matched against spring.profiles.active and an exclamation mark negating a profile as the core rules](../images/spring-boot-microservices-a-to-z-profile/1787198679790-432117110.png)

---

## 5. How It Works

A short sequence explains exactly how the container decides which Profile annotated bean ends up registering.

1. The container starts and reads every active profile for this run
2. Every candidate bean definition carrying Profile gets checked
3. Its profile condition gets compared against the active profile list
4. Only a bean definition whose condition matches ever becomes a real bean

![The container starting and reading active profiles every candidate bean definition being checked its condition being compared against the active list and only a matching definition becoming a bean](../images/spring-boot-microservices-a-to-z-profile/1787198679892-506389442.png)

---

## 6. Architecture & Components

Two small configuration classes show exactly how two competing bean definitions coexist safely.

**java**

```java
@Configuration
@Profile("dev")
public class DevDataSourceConfig { @Bean public DataSource dataSource() { return new EmbeddedDatabaseBuilder().build(); }
}
```

Nothing about this class prevents a completely separate ProdDataSourceConfig from also defining its own DataSource bean since only one of the two ever registers for a given run.

**java**

```java
@Configuration
@Profile("prod")
public class ProdDataSourceConfig { @Bean public DataSource dataSource() { return DataSourceBuilder.create().url("jdbc:postgresql://prod-host:5432/orders").build(); }
}
```

Both classes can define a method with the exact same name and return type since the container only ever activates one of them for a given run.

Keeping this exact pair of classes side by side in the same package makes it easy for a new developer to see both environments at a glance.

---

## 7. Setup & Configuration

Activating a profile follows the exact same mechanisms earlier in this module such as an environment variable or a system property.

**bash**

```bash
java -Dspring.profiles.active=dev -jar orders-service.jar
```

Launching with this flag guarantees DevDataSourceConfig registers while any class tagged Profile prod stays completely out of the picture for this run.

Switching that same flag to prod instead flips which class registers without touching a single line of application code.

---

## 8. Basic Implementation

Applying Profile to a single Bean method inside an otherwise unrestricted class is also a common pattern.

**java**

```java
@Configuration
public class MessagingConfig { @Bean @Profile("!prod") public MessageSender fakeMessageSender() { return new FakeMessageSender(); }
}
```

This particular bean only registers when the prod profile is not active letting every non production environment share a single harmless fake implementation.

Sharing one fake implementation across every non production environment this way avoids maintaining a separate fake for development staging and testing individually.

A fake client built this way often returns canned responses instantly making a test suite run noticeably faster than one hitting a real service.

---

## 9. Advanced Concepts

Two details are worth understanding clearly before relying heavily on this annotation.

### 9.1 A Bean With No Profile Always Registers

A bean carrying no Profile annotation at all registers regardless of whatever profile happens to be active since it was never restricted in the first place.

![A bean with no profile at all always registering regardless of the active profile compared to no profile matching at startup causing a NoSuchBeanDefinitionException to surface later](../images/spring-boot-microservices-a-to-z-profile/1787198679979-524962594.png)

### 9.2 No Matching Profile Can Cause A Missing Bean Error

If no active profile matches any Profile tagged candidate for a required type the container can fail later with a bean not found error rather than at the exact point of the mismatch.

This delayed failure is exactly why checking which profiles are active early during startup is worth the small extra effort.

A relaxed CORS policy scoped only to local development through this same pattern is another common real world example.

---

## 10. Practical / Real-World Usage

Real projects reach for Profile whenever an entire implementation truly differs across environments.

- A local embedded database for development against a managed cloud database for production
- A fake external service client for testing against the real client for every other environment
- A verbose logging configuration for development against a quieter one for production
- A relaxed security configuration for local development against a strict one everywhere else

![DevDataSourceConfig pointing to local Postgres and ProdDataSourceConfig pointing to the managed cloud database with the active profile selecting one and zero code changes between environments](../images/spring-boot-microservices-a-to-z-profile/1787198680057-892960297.png)

---

## 11. Error Handling & Troubleshooting

Profile related problems usually trace back to the wrong profile being active or no profile being active at all.

| Symptom | What It Usually Means |
|---|---|
| A required bean is missing at startup | No active profile matched any Profile tagged candidate for that type |
| The wrong implementation gets wired in | A different profile than expected was active for that run |
| A bean seems to be missing only in one environment | That environment never had the correct profile activated |
| Two beans of the same type conflict unexpectedly | Both happened to match the same active profile simultaneously |

Reviewing exactly which profiles were active for that specific run usually reveals how two beans ended up matching at the same time.

> **Debugging Tip**
> 
> A required bean missing at startup almost always means no active profile matched any of the Profile tagged candidates that could have supplied that type.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can activate a dedicated test profile to pull in lightweight fake beans instead of the real production implementations.

This pattern keeps a test suite fast and predictable since it never accidentally depends on a real external system.

### 12.2 Performance

Checking a Profile condition adds a negligible cost since it only happens once per bean definition while the container is starting up.

This cost stays roughly the same no matter how many Profile tagged classes a project ends up accumulating over time.

This pairing keeps a developer's console readable locally while still avoiding a flood of noisy logs once the same code runs in production.

### 12.3 Security

A relaxed security configuration meant only for local development must carry a Profile restriction carefully to avoid it ever accidentally activating in production.

A short review of every security related Profile restriction before a production release is a simple habit that catches this kind of mistake early.

---

## 13. Best Practices

- Keep each environment's bean definitions in their own clearly named class
- Double check that a relaxed development only bean can never accidentally activate in production
- Prefer a default bean with no Profile restriction for shared behaviour across every environment
- Document which profile a deployment expects to activate clearly for the next engineer
- Avoid stacking too many Profile variants for a single bean type since it becomes hard to track

### Key Takeaway

1. Profile restricts a bean definition to only register when a matching profile is active
2. It can annotate a whole class or just a single bean method inside one
3. A bean with no Profile annotation always registers regardless of the active profile
4. No matching profile for a required type can cause a missing bean error at startup

