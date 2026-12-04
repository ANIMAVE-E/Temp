# Environment Profiles

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-environment-profiles

*Environment profiles are named configuration groups Spring Boot activates to change behavior without changing a single line of code.*

![A profile name being chosen which leads to matching beans being registered producing an environment ready application](../images/spring-boot-microservices-a-to-z-environment-profiles/1788694566578-916707032.png)

---

## 1. What is Environment Profiles?

A profile is simply a label such as dev test or prod.

Beans and properties can be tied to one or more of these labels.

Only the properties and beans matching an active profile actually take effect at runtime.

This topic builds directly on the production configuration covered earlier in this module.

> 💡 **Definition**
> 
> An environment profile is a named label Spring Boot uses to activate a specific set of beans and properties for a given environment.

---

## 2. Why Environment Profiles Matter

Without profiles every environment difference needs its own conditional check scattered through the codebase.

Profiles let a single codebase adapt cleanly to many environments instead.

### What Profiles Provide

- A clean way to swap beans per environment
- A clean way to swap property values per environment
- Support for combining several profiles at once
- A single spring.profiles.active switch that controls everything

---

## 3. Analogy: A Video Game Difficulty Setting

Think of a profile like a difficulty setting chosen before a game starts.

> 💡 **Analogy**
> 
> A video game ships with one set of code but several difficulty settings such as easy normal and hard. Choosing a difficulty never changes the game code itself. It only changes which values and rules are active such as how much damage an enemy deals. Spring profiles work the same way for an application. The packaged jar never changes between environments only the active profile does.

![A chosen profile leading to its matching property file being loaded so the app behaves for that environment](../images/spring-boot-microservices-a-to-z-environment-profiles/1788694567182-816214361.png)

---

## 4. Core Concepts

A handful of pieces make profile based configuration work.

### 4.1 The @Profile Annotation

A bean marked with @Profile only gets created when a matching profile is active.

### 4.2 spring.profiles.active

This property declares which profile or profiles are active for a given run.

### 4.3 Profile Groups

spring.profiles.group lets one umbrella profile activate several underlying profiles together.

### 4.4 The Default Profile

The default profile applies whenever nothing else has been explicitly activated.

---

## 5. How It Works

Spring Boot resolves the active profile set early during startup before most beans are created.

1. The application starts and Spring Boot reads spring.profiles.active from any configured source
2. It resolves any profile groups into their underlying profile names
3. It loads application-{profile}.yml for each active profile in order
4. It evaluates every @Profile annotated bean against the active profile set
5. Only beans whose profile actually matches get registered in the context

---

## 6. Architecture & Components

A few moving parts cooperate to make profile selection possible.

- @Profile annotated beans representing environment specific behavior
- application-{profile}.yml files holding environment specific values
- spring.profiles.active and spring.profiles.group
- The Environment abstraction that tracks which profiles are active

| Aspect | Single Profile | Profile Group |
|---|---|---|
| Activation | One name activates one file | One umbrella name activates several |
| Typical use | A simple dev test or prod split | Grouping related profiles like cloud and aws |
| Declared with | spring.profiles.active | spring.profiles.group |

---

## 7. Setup & Configuration

A base file can declare which profile activates by default and define a group.

**yaml**

```yaml
spring:
  profiles:
    active: dev
    group:
      cloud:
        - aws
        - metrics
---
spring:
  config:
    activate:
      on-profile: dev
  datasource:
    url: jdbc:h2:mem:orders
```

---

## 8. Basic Implementation

A notification interface can have two implementations chosen by profile.

**java**

```java
public interface NotificationSender {
    void send(String message);
}

@Profile("dev")
@Component
class ConsoleNotificationSender implements NotificationSender {
    public void send(String message) {
        System.out.println("DEV: " + message);
    }
}

@Profile("prod")
@Component
class EmailNotificationSender implements NotificationSender {
    public void send(String message) {
        // real delivery logic
    }
}
```

Spring picks the right implementation automatically based on whichever profile is active.

---

## 9. Advanced Concepts

Two refinements go beyond a simple dev versus prod split.

### 9.1 Combining Profiles

Multiple profiles can be active at once such as prod and metrics together.

### 9.2 Profile Expressions

@Profile supports expressions using an exclamation mark for negation and an ampersand for combining conditions.

---

## 10. Practical / Real-World Usage

A team maintains dev test and prod profiles for an order service.

- Local development activates dev which points at an embedded database
- The CI pipeline activates test which points at a disposable test container
- The live deployment activates prod which points at the real managed database
- A shared metrics profile layers monitoring beans on top of any of the above

---

## 11. Error Handling & Troubleshooting

Profile issues almost always trace back to a naming mismatch or the wrong value taking effect.

| Problem | Likely Cause | Fix |
|---|---|---|
| The wrong beans load at startup | An unexpected profile was active | Log the active profiles at startup and confirm the value |
| A profile specific property never applies | The file name does not match the profile name exactly | Rename the file to application-{profile}.yml |
| Two conflicting beans both register | Their @Profile expressions overlap | Tighten the expressions so only one profile matches at a time |

> **Note**
> 
> Log the active profile set once at startup so a misconfigured deployment is obvious immediately instead of discovered hours later.

---

## 12. Testing Performance & Security

### Testing

@ActiveProfiles on a test class activates a chosen profile for that test run only.

### Performance

Profiles carry no meaningful runtime cost since bean selection happens once during startup.

### Security

Keep a locked down security profile active in every environment that is reachable from outside a trusted network.

---

## 13. Best Practices

- Name profiles consistently such as dev test and prod across every service
- Avoid scattering environment checks in code once a profile can do the job
- Log the active profile set on every startup
- Use profile groups once more than a couple of profiles typically activate together
- Keep the default profile safe in case no profile ever gets set

### Key Takeaway

1. Environment profiles let one codebase adapt to many environments without branching logic
2. @Profile controls which beans register for a given environment
3. spring.profiles.active chooses which profile or profiles are active
4. Logging the active profile set at startup avoids silent misconfiguration

