# Environment-specific Configuration

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-environment-specific-configuration

*Environment-specific configuration covers how settings differ by deployment target so the same service runs with different values in dev and production without maintaining separate copies of the whole codebase.*

![Git backed configuration covered where settings physically live while environment specific configuration covers how settings differ by deployment target since the same service runs with different values in dev and production](../images/spring-boot-microservices-a-to-z-environment-specific-configuration/1788241720301-303826017.png)

---

## 1. What is Environment-specific Configuration?

Base settings apply regardless of which environment is active.

An active profile selects which override file is also applied.

Overrides replace only the specific keys that differ by environment.

> 💡 **Definition**
> 
> Environment-specific configuration is a layered structure where base settings apply everywhere and an active profile selects an override file that replaces only the specific keys that differ between environments.

---

## 2. Why Environment-specific Configuration Matters

Duplicating every full settings file for each environment separately means an unrelated change has to be copied into every duplicate file.

Overriding only the values that differ per environment instead keeps shared settings in one place while still allowing real differences.

### What Layered Overrides Provide

- One shared source for settings that stay identical everywhere
- Overrides limited to the small set of values that truly differ
- Fewer files to update when a shared setting changes
- Clear visibility into exactly what differs between environments

---

## 3. Analogy: A Recipe Scaled For Different Occasions

Picture a recipe scaled differently for a family dinner versus a catering where the core dish stays the same but quantities change with scale and the cook never rewrites the recipe itself for each occasion.

> 💡 **Analogy**
> 
> A recipe scaled differently for a family dinner versus a catering has the core dish stay the same but quantities change with scale. The cook never rewrites the recipe itself for each occasion just the amounts. Environment-specific configuration scales settings that same efficient way.

![A recipe scaled differently for a family dinner versus a catering where the core dish stays the same but quantities change with scale and the cook never rewrites the recipe itself for each occasion](../images/spring-boot-microservices-a-to-z-environment-specific-configuration/1788241720871-807024667.png)

---

## 4. Core Concepts

A few core ideas define exactly how environment-specific configuration is layered.

### 4.1 Base Settings

Base settings apply regardless of which environment is active.

### 4.2 Profile Selected Overrides

An active profile selects which override file is also applied.

### 4.3 Targeted Replacement

Overrides replace only the specific keys that differ by environment.

![Core environment specific configuration ideas including base settings apply regardless of which environment is active an active profile selects which override file is also applied and overrides replace only the specific keys that differ by environment](../images/spring-boot-microservices-a-to-z-environment-specific-configuration/1788241721443-661446829.png)

---

## 5. How It Works

The active profile is what tells Config Server which override file to layer on top of the base.

1. A service starts with an active profile set for its environment
2. Config Server loads the base file for that service first
3. It then loads the profile specific file matching that environment
4. The two are merged with profile values taking priority

![Service starting with an active profile set for its environment config server loading the base file for that service first it then loading the profile specific file matching that environment and the two being merged with profile values taking priority](../images/spring-boot-microservices-a-to-z-environment-specific-configuration/1788241722036-931923453.png)

---

## 6. Architecture & Components

Environment-specific configuration relies on the same file naming convention already used across the repository.

- A base file holding settings shared across every environment
- Profile specific files named after each environment such as dev or prod
- An active profile setting on each running instance
- A merge step layering profile overrides on top of the base

| File Strategy | Tradeoff |
|---|---|
| Duplicating every full settings file for each environment separately | Means an unrelated change has to be copied into every duplicate file |
| Overriding only the values that differ per environment instead | Keeps shared settings in one place while still allowing real differences |

---

## 7. Setup & Configuration

Setting the active profile is what selects which environment specific file gets layered in.

**yaml**

```yaml
spring:
  application:
    name: order-service
  profiles:
    active: prod
```

This exact configuration tells Config Server to layer order-service-prod.yaml on top of order-service.yaml.

---

## 8. Basic Implementation

The base and override files together show how little needs to differ between environments.

**yaml**

```yaml
# order-service.yaml
database:
  url: jdbc:postgresql://dev-db:5432/orders
  pool-size: 5

# order-service-prod.yaml
database:
  url: jdbc:postgresql://prod-db:5432/orders
  pool-size: 50
```

This exact pair shares every setting except database url and pool size between the two environments.

---

## 9. Advanced Concepts

Choosing full file duplication versus targeted overrides dramatically affects how much upkeep configuration requires over time.

### 9.1 Full File Duplication

Duplicating every full settings file for each environment separately means an unrelated change has to be copied into every duplicate file.

### 9.2 Targeted Overrides

Overriding only the values that differ per environment instead keeps shared settings in one place while still allowing real differences.

![Duplicating every full settings file for each environment separately meaning an unrelated change has to be copied into every duplicate file compared to overriding only the values that differ per environment instead keeping shared settings in one place while still allowing real differences](../images/spring-boot-microservices-a-to-z-environment-specific-configuration/1788241722619-631087887.png)

---

## 10. Practical / Real-World Usage

Order service running with different profiles shows exactly how minimal the actual differences between environments can be.

- Order service runs with a dev profile on a developer's laptop
- The same service runs with a prod profile in the live cluster
- Only database urls and pool sizes differ between the two runs
- Every other setting comes from the shared base file

![Order service running with a dev profile on a developer's laptop with the same service running with a prod profile in the live cluster so only database urls and pool sizes differ between the two runs](../images/spring-boot-microservices-a-to-z-environment-specific-configuration/1788241723169-115575114.png)

---

## 11. Error Handling & Troubleshooting

Most environment-specific configuration issues trace back to a missing or mismatched active profile.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service starts with unexpected values in production | The active profile was not set or defaulted incorrectly | Verify the active profile is set correctly for that environment |
| A production only override never applies | The profile file name does not match the active profile | Confirm the file name suffix matches the active profile exactly |
| Two environments unexpectedly share a value that should differ | The value was never placed in an override file | Move the differing value into the correct environment specific file |
| Configuration drifts between environments over time | Shared settings were duplicated instead of kept in the base file | Consolidate shared settings back into the base file |

> **Note**
> 
> Environment-specific configuration stays maintainable only when shared values live in the base file and overrides stay limited to what truly differs per environment.

---

## 12. Testing Performance & Security

### Testing

Verify each environment's active profile produces the expected merged configuration when tested independently.

### Performance

Layered file merging happens once at startup so it has no measurable effect on steady state request performance.

### Security

Production specific overrides often carry sensitive values and deserve tighter access control than shared base settings.

---

## 13. Best Practices

- Keep shared settings in the base file and override only what differs
- Name profile specific files consistently with the active profile
- Restrict access to production specific override files more tightly
- Review environment differences periodically to catch unintended drift
- Test configuration loading for every environment before a release

### Key Takeaway

1. Environment-specific configuration layers profile overrides on top of shared base settings
2. Only the values that truly differ need to live in an override file
3. The active profile is what selects which override applies at startup
4. This layering is what the next topic on Config Profiles builds on directly

