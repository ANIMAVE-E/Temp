# Resilience4j Configuration

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-resilience4j-configuration

*Resilience4j Configuration steps back to how settings are organized across modules since shared defaults and per instance overrides work together platform wide instead of every protected call needing its own full configuration block.*

![Bulkhead strategies covered one module specific configuration choice while resilience4j configuration steps back to how settings are organized across modules since shared defaults and per instance overrides work together platform wide](../images/spring-boot-microservices-a-to-z-resilience4j-configuration/1788280609542-147394358.png)

---

## 1. What is Resilience4j Configuration?

A shared default configuration defines baseline settings for every instance.

Named instances override only the specific keys they need to differ on.

Each Resilience4j module maintains its own separate configuration block.

> 💡 **Definition**
> 
> Resilience4j configuration is the layered structure where a shared default block defines baseline settings for a module and named instances override only the specific keys where their behavior needs to differ.

---

## 2. Why Resilience4j Configuration Organization Matters

Repeating the full configuration block for every named instance separately means a platform wide tuning change has to be copied into every duplicate block.

Defining a shared default and overriding only real differences instead lets a platform wide tuning change apply everywhere from one edited place.

### What Layered Configuration Provides

- One shared place to apply platform wide tuning changes
- Overrides limited to only the settings that truly differ per instance
- Less duplication across a growing number of protected calls
- Clear visibility into what makes each instance's configuration unique

---

## 3. Analogy: A Company Wide Dress Code

Picture a company wide dress code with department specific exceptions where most employees follow the same shared baseline policy and specific teams can override just the rules they need different.

> 💡 **Analogy**
> 
> A company wide dress code with department specific exceptions has most employees follow the same shared baseline policy. Specific teams can override just the rules they need different without rewriting the whole policy. Resilience4j configuration layers settings that same efficient way.

![A company wide dress code with department specific exceptions where most employees follow the same shared baseline policy and specific teams can override just the rules they need different](../images/spring-boot-microservices-a-to-z-resilience4j-configuration/1788280610136-628995030.png)

---

## 4. Core Concepts

A few core ideas define exactly how Resilience4j configuration is structured.

### 4.1 Shared Defaults

A shared default configuration defines baseline settings for every instance.

### 4.2 Named Instance Overrides

Named instances override only the specific keys they need to differ on.

### 4.3 Independent Module Blocks

Each Resilience4j module maintains its own separate configuration block.

![Core resilience4j configuration ideas including a shared default configuration defines baseline settings for every instance named instances override only the specific keys they need to differ on and each resilience4j module maintains its own separate configuration block](../images/spring-boot-microservices-a-to-z-resilience4j-configuration/1788280610761-537692672.png)

---

## 5. How It Works

Every named instance inherits from the shared default and layers its own overrides on top.

1. A service defines a shared default block for a circuit breaker module
2. A named instance is declared that references that shared default
3. Only the settings explicitly overridden on that instance change
4. Every other setting is inherited directly from the shared default

![Service defining a shared default block for a circuit breaker module a named instance being declared that references that shared default only the settings explicitly overridden on that instance changing and every other setting being inherited directly from the shared default](../images/spring-boot-microservices-a-to-z-resilience4j-configuration/1788280611357-584944813.png)

---

## 6. Architecture & Components

Resilience4j configuration is organized consistently across every module covered throughout this course.

- A shared configs block defining named default profiles
- Named instances under each module referencing a shared default
- Per instance override keys for settings that truly differ
- Independent configuration namespaces for retry circuitbreaker bulkhead and others

| Configuration Structure | Tradeoff |
|---|---|
| Repeating the full configuration block for every named instance separately | Means a platform wide tuning change has to be copied into every duplicate block |
| Defining a shared default and overriding only real differences instead | Lets a platform wide tuning change apply everywhere from one edited place |

---

## 7. Setup & Configuration

A shared configs block is referenced by name from any number of named instances.

**yaml**

```yaml
resilience4j:
  circuitbreaker:
    configs:
      default:
        failure-rate-threshold: 50
        sliding-window-size: 20
    instances:
      inventoryDatabase:
        base-config: default
      paymentGateway:
        base-config: default
        failure-rate-threshold: 30
```

This exact configuration shares one default across both instances while paymentGateway overrides only its failure rate threshold.

---

## 8. Basic Implementation

The same layered pattern applies consistently across every other Resilience4j module.

**yaml**

```yaml
resilience4j:
  retry:
    configs:
      default:
        max-attempts: 3
        wait-duration: 200ms
    instances:
      inventoryService:
        base-config: default
      orderService:
        base-config: default
        max-attempts: 5
```

This exact configuration shares one retry default while orderService overrides only its max attempts value.

---

## 9. Advanced Concepts

Choosing full duplication versus shared defaults with overrides dramatically affects how much upkeep configuration requires as a platform grows.

### 9.1 Full Duplication

Repeating the full configuration block for every named instance separately means a platform wide tuning change has to be copied into every duplicate block.

### 9.2 Shared Defaults With Overrides

Defining a shared default and overriding only real differences instead lets a platform wide tuning change apply everywhere from one edited place.

![Repeating the full configuration block for every named instance separately meaning a platform wide tuning change has to be copied into every duplicate block compared to defining a shared default and overriding only real differences instead letting a platform wide tuning change apply everywhere from one edited place](../images/spring-boot-microservices-a-to-z-resilience4j-configuration/1788280611976-300850668.png)

---

## 10. Practical / Real-World Usage

A platform with twenty protected calls shows exactly how shared defaults simplify a broad tuning change.

- A platform runs twenty different circuit breaker protected calls
- Nineteen share one common default while one critical call overrides its threshold
- Updating the shared default instantly tunes nineteen calls at once
- Only the one truly different call needed its own separate setting

![Platform running twenty different circuit breaker protected calls with nineteen sharing one common default while one critical call overrides its threshold so updating the shared default instantly tunes nineteen calls at once](../images/spring-boot-microservices-a-to-z-resilience4j-configuration/1788280612542-822492723.png)

---

## 11. Error Handling & Troubleshooting

Most Resilience4j configuration issues trace back to a missing base config reference or an unintended override.

| Problem | Likely Cause | Fix |
|---|---|---|
| An instance ignores its expected shared default settings | The base-config reference was never declared for that instance | Add the base-config reference pointing at the intended shared default |
| Updating a shared default did not affect one instance | That instance had its own duplicated full block instead of an override | Convert the duplicated block into an override on the shared default |
| An instance behaves unexpectedly different from its peers | An override was added that was not intended | Review override keys against the instance's intended configuration |
| Different Resilience4j modules seem inconsistently configured | Each module's configuration block was maintained independently without review | Periodically review shared defaults across every module together |

> **Note**
> 
> Resilience4j configuration stays maintainable only when shared defaults truly capture common settings and overrides stay limited to real differences.

---

## 12. Testing Performance & Security

### Testing

Verify each named instance resolves the expected combination of shared default and override values.

### Performance

Configuration resolution happens once at startup so the layered structure has no runtime performance impact.

### Security

Consistent shared defaults help avoid an accidentally under protected instance slipping through with weaker settings.

---

## 13. Best Practices

- Define shared defaults for settings common across most instances
- Override only the specific keys that truly need to differ
- Review shared defaults across modules periodically for consistency
- Document why any override deviates from the shared default
- Avoid duplicating full configuration blocks unless truly necessary

### Key Takeaway

1. Resilience4j configuration layers shared defaults with per instance overrides
2. This structure applies consistently across every module in the library
3. Platform wide tuning changes apply from one edited shared default
4. It is the organizational pattern behind every configuration example in this module

