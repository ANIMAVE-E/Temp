# Auto Configuration

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-auto-configuration-m39

*Auto Configuration is the Spring Boot mechanism that wires beans automatically based on what is on the classpath what properties are set and what beans already exist.*

![Classpath contents properties and existing beans all feeding into evaluated conditions that produce automatically applied configuration](../images/spring-boot-microservices-a-to-z-auto-configuration-m39/1788507472184-413472102.png)

---

## 1. What is Auto Configuration?

Auto Configuration evaluates a large set of candidate configuration classes every time an application starts.

Each candidate carries conditional annotations that decide whether it should truly activate.

A candidate whose conditions match registers its beans while one that does not match is skipped entirely.

> 💡 **Definition**
> 
> Auto Configuration is Spring Boot's mechanism for wiring beans automatically based on the current classpath properties and existing bean definitions. Conditional annotations such as ConditionalOnClass and ConditionalOnMissingBean decide whether each candidate configuration class activates. This is what lets a Spring Boot application start working with almost no manual configuration for common scenarios.

---

## 2. Why Auto Configuration Matters

Manually wiring a DataSource a JSON converter and an embedded server for every new project wastes significant setup time.

Auto Configuration handles all of that automatically the moment the relevant dependency appears on the classpath.

### What Auto Configuration Enables

- A working application with almost no manual bean configuration for common needs
- Sensible defaults that still respect any bean an application explicitly defines itself
- Configuration that reacts to the classpath instead of requiring a separate setup step
- A consistent foundation every Spring Boot application shares out of the box

---

## 3. Analogy: The Smart Thermostat

A smart thermostat senses room conditions and adjusts settings automatically without anyone programming it by hand.

> 💡 **Analogy**
> 
> A smart thermostat senses the current room temperature and humidity and adjusts heating or cooling automatically to reach a comfortable setting. Nobody has to manually calculate and set the exact right values every single day. Auto Configuration behaves the same way for a Spring Boot application. It senses the classpath and properties present and configures beans automatically while still allowing a manual override when needed.

![A thermostat sensing room conditions and adjusting settings automatically while still allowing a manual override](../images/spring-boot-microservices-a-to-z-auto-configuration-m39/1788507473276-946140083.png)

---

## 4. Core Concepts

Conditions and ordering together determine exactly which configuration ends up active.

### 4.1 Conditional Annotations

ConditionalOnClass ConditionalOnMissingBean and ConditionalOnProperty each gate activation based on a different signal.

### 4.2 Auto Configuration Ordering

AutoConfigureBefore and AutoConfigureAfter control the relative order candidate configuration classes are considered in.

![Conditional annotations and ordering annotations both feeding into the final configuration decision for an application](../images/spring-boot-microservices-a-to-z-auto-configuration-m39/1788507473959-744120496.png)

---

## 5. How It Works

Every candidate on the classpath goes through the same evaluation process at startup.

1. The application starts and Spring Boot reads every registered imports file on the classpath
2. Each candidate configuration class is evaluated against its conditional annotations
3. A class whose conditions all match has its beans registered into the context
4. A class whose conditions do not match is skipped with no beans registered from it

![Spring Boot reading every imports file at startup and registering beans only for classes whose conditions match](../images/spring-boot-microservices-a-to-z-auto-configuration-m39/1788507474625-850756000.png)

---

## 6. Architecture & Components

Several conditional annotations each answer a different question about the current environment.

- ConditionalOnClass checking whether a specific library class is present on the classpath
- ConditionalOnMissingBean checking whether the application already defined its own bean
- ConditionalOnProperty checking whether a specific property is set to a required value
- ConditionalOnWebApplication checking whether the application is running in a web context

| Annotation | Checks |
|---|---|
| @ConditionalOnClass | A given class is present on the classpath |
| @ConditionalOnMissingBean | No bean of that type already exists |
| @ConditionalOnProperty | A property matches an expected value |
| @ConditionalOnWebApplication | The application is running as a web application |

---

## 7. Setup & Configuration

Enabling the auto configuration debug report reveals exactly which candidates matched or were excluded.

**properties**

```properties
# application.properties
debug=true
```

Starting the application with this flag prints a full report listing every positive and negative auto configuration match.

---

## 8. Basic Implementation

A custom auto configuration class can activate only when a specific property enables it.

**java**

```java
@AutoConfiguration
@ConditionalOnProperty(prefix = "app.feature", name = "enabled", havingValue = "true")
public class FeatureAutoConfiguration {

    @Bean
    public FeatureService featureService() {
        return new FeatureService();
    }
}
```

FeatureService only registers when app.feature.enabled is explicitly set to true leaving the feature off by default.

---

## 9. Advanced Concepts

Real applications sometimes need to influence ordering or explicitly turn off an unwanted candidate.

### 9.1 Controlling Ordering

AutoConfigureAfter ensures one configuration class only runs once another it depends on has already been considered.

### 9.2 Excluding Unwanted Auto Configuration

The exclude attribute on SpringBootApplication turns off a specific auto configuration class an application does not want.

![One configuration ordered to run after another alongside an unwanted configuration explicitly excluded before the final bean set is decided](../images/spring-boot-microservices-a-to-z-auto-configuration-m39/1788507475325-960880228.png)

---

## 10. Practical / Real-World Usage

Built in auto configuration classes are what make a fresh Spring Boot project functional almost immediately.

- DataSourceAutoConfiguration wiring a database connection pool once a driver dependency is present
- JacksonAutoConfiguration wiring JSON serialization for REST controllers automatically
- Embedded server auto configuration starting Tomcat or Netty with no manual server setup
- Security auto configuration applying a sensible baseline once Spring Security is on the classpath

![A Spring Boot application relying on data source Jackson and embedded server auto configuration to become a working application](../images/spring-boot-microservices-a-to-z-auto-configuration-m39/1788507475976-765367024.png)

---

## 11. Error Handling & Troubleshooting

Most Auto Configuration confusion comes from an unexpected match or an unexpected miss.

| Problem | Likely Cause | Fix |
|---|---|---|
| An unwanted bean type gets configured automatically | A library dependency on the classpath triggered configuration nobody intended to use | Exclude the specific auto configuration class or remove the unused dependency |
| Expected auto configuration never activates | A required condition such as a property or class was not truly satisfied | Enable the debug report to see exactly why a candidate was excluded |
| Bean definition conflict on startup | Both an auto configured bean and a manual bean of the same type were registered unconditionally | Guard the auto configured bean with ConditionalOnMissingBean |
| Configuration order affects behavior unexpectedly | Two related configuration classes activated in the wrong relative order | Use AutoConfigureBefore or AutoConfigureAfter to enforce the needed order |

> **Note**
> 
> The debug property prints a full positive and negative match report at startup. This report is the fastest way to understand exactly why any given auto configuration class did or did not activate.

---

## 12. Testing Performance & Security

### Testing

Test custom auto configuration with ApplicationContextRunner under different simulated classpath and property conditions.

### Performance

Condition evaluation adds a small one time cost at startup that stays negligible compared to overall application boot time.

### Security

Review any auto configured security default carefully since an unexpectedly permissive default could be silently inherited.

---

## 13. Best Practices

- Enable the debug report when auto configuration behavior is unclear
- Always guard a default bean with ConditionalOnMissingBean so it stays overridable
- Exclude a specific unwanted auto configuration class rather than removing a needed dependency
- Use ConditionalOnProperty for any feature that should default to off
- Order related configuration classes explicitly instead of relying on incidental load order

### Key Takeaway

1. Auto Configuration wires beans automatically based on classpath properties and existing beans
2. Conditional annotations decide exactly which candidate configuration classes activate
3. The debug report is the fastest way to understand what activated and why
4. Explicit exclusion and ordering give full control when the defaults are not the right fit

