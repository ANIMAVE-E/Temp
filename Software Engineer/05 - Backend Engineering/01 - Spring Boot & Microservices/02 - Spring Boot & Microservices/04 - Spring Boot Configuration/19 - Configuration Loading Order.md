# Configuration Loading Order

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-configuration-loading-order

*Configuration Precedence answered which source wins when two sources define the same key. This topic answers a different question entirely which is exactly when during startup each of those sources gets read in the first place.*

![SpringApplication starting the environment being prepared the context being created and beans finally being bound](../images/spring-boot-microservices-a-to-z-configuration-loading-order/1787209429289-217904638.png)

---

## 1. What is Configuration Loading Order?

Configuration loading order is the fixed sequence of startup phases Spring Boot moves through where configuration becomes available before the ApplicationContext itself even exists.

This matters because a surprising amount of configuration reading happens before a single bean gets created which explains why some things like logging setup can react to configuration that no bean has ever touched.

> 💡 **Definition**
> 
> Configuration loading order is the fixed sequence of phases Spring Boot moves through during startup in which the Environment is prepared and fully populated with every property source before the ApplicationContext is created and beans begin binding to those same values.

---

## 2. Why Do We Need This?

Understanding when configuration becomes available explains a handful of behaviours that otherwise look mysterious such as why logging levels can be controlled through a property despite the logging framework starting before any bean does.

### 2.1 What Confusion This Prevents

- Why a property can influence logging before any bean has been created
- Why injecting Environment directly sometimes works in places a regular bean cannot reach yet
- Why a custom EnvironmentPostProcessor can add a property source before anything else even starts
- Why the exact same property value stays consistent no matter which bean eventually reads it

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Factory Assembly Line**
> 
> A factory assembly line moves a product through a fixed sequence of stations. The frame station always runs before the paint station and the paint station always runs before the final inspection station no matter which product happens to be moving through that day. Spring Boot startup follows the same fixed sequence. The Environment always finishes preparing before the ApplicationContext exists and the ApplicationContext always exists before a single bean gets its properties bound.

![A frame station a paint station and an inspection station always running in the same fixed order](../images/spring-boot-microservices-a-to-z-configuration-loading-order/1787209429720-330453475.png)

---

## 4. Core Concepts

The earliest phases of startup exist purely to build a fully resolved Environment before anything resembling a bean even enters the picture.

1. SpringApplicationRunListeners are registered and notified of each phase as it happens
2. Configuration files and any spring.config.import sources are located and read
3. Active profiles are resolved and their matching files are merged in
4. An ApplicationEnvironmentPreparedEvent fires signalling the Environment is now fully built

![Listeners registered files and imports resolved profiles activated and an environment prepared event firing before context creation begins](../images/spring-boot-microservices-a-to-z-configuration-loading-order/1787209429782-853534785.png)

---

## 5. How It Works

Only after that fully built Environment exists does the rest of the familiar startup sequence begin.

1. The ApplicationContext is created as an empty container
2. The already prepared Environment is attached directly onto that new context
3. Bean definitions are loaded from component scanning and configuration classes
4. Properties finally bind onto ConfigurationProperties beans and Value fields as those beans get created

![The prepared environment attaching to a newly created context before bean definitions load and properties bind](../images/spring-boot-microservices-a-to-z-configuration-loading-order/1787209429849-938318907.png)

---

## 6. Architecture & Components

EnvironmentPostProcessor is a hook that runs during the earliest Environment preparation phase before the ApplicationContext exists at all which is exactly what lets it register a completely custom property source ahead of everything else.

![EnvironmentPostProcessor hooking in before context creation to add a custom property source early](../images/spring-boot-microservices-a-to-z-configuration-loading-order/1787209429913-415690691.png)

---

## 7. Setup & Configuration

**java**

```java
public class TenantEnvironmentPostProcessor implements EnvironmentPostProcessor { public void postProcessEnvironment(ConfigurableEnvironment environment, SpringApplication application) { Map<String, Object> tenantDefaults = Map.of("tenant.region", "us-east"); environment.getPropertySources().addLast(new MapPropertySource("tenantDefaults", tenantDefaults)); }
}
```

**properties**

```properties
# src/main/resources/META-INF/spring.factories
org.springframework.boot.env.EnvironmentPostProcessor=com.example.TenantEnvironmentPostProcessor
```

---

## 8. Basic Implementation

**java**

```java
@RestController
public class TenantProbe { @Value("${tenant.region}") private String region; @GetMapping("/tenant-region") public String getRegion() { return region; }
}
```

The value us-east resolves correctly since the EnvironmentPostProcessor added it long before this bean was ever created letting an ordinary Value injection pick it up exactly like any other property.

---

## 9. Advanced Concepts

### 9.1 Ordering Multiple Post Processors

Several registered EnvironmentPostProcessor implementations run in a defined order controlled through the Ordered interface which matters whenever more than one of them touches the same property.

### 9.2 Why Logging Configures So Early

Logging setup reads its configuration during this same early Environment preparation phase which is exactly why a logging level property takes effect before the very first bean level log statement ever runs.

---

## 10. Practical / Real-World Usage

![Logging configuration needing to be available before the context exists so it gets read during environment preparation](../images/spring-boot-microservices-a-to-z-configuration-loading-order/1787209430067-659060025.png)

- Logging level configuration reacting to a property before any bean has been created
- A custom EnvironmentPostProcessor injecting tenant or region specific defaults before startup continues
- A multi module application ensuring a shared property source loads before any module specific configuration
- Diagnostic tooling reading the Environment directly during ApplicationEnvironmentPreparedEvent for early validation

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| A custom property source seems to have no effect | It was added after context creation rather than during Environment preparation |
| EnvironmentPostProcessor never runs | It was never registered correctly through the spring.factories file |
| Logging behaves differently than a property suggests | A logging specific configuration file is overriding the property read during preparation |
| NullPointerException accessing a bean too early | Code tried to reach a bean before the ApplicationContext phase had begun |

> **Debugging Tip**
> 
> Anything needing to run before a single bean exists belongs in an EnvironmentPostProcessor rather than inside a bean constructor which simply cannot run early enough for that purpose.

---

## 12. Testing Performance & Security

### 12.1 Testing

A custom EnvironmentPostProcessor can be tested directly against a ConfigurableEnvironment instance without ever needing a full ApplicationContext for that specific check.

### 12.2 Performance

Environment preparation happens once near the very start of the process and adds a small fixed cost regardless of how many custom post processors are registered.

### 12.3 Security

A custom EnvironmentPostProcessor running this early has broad ability to shape configuration for the rest of startup which makes it worth reviewing carefully in any project that relies on one.

---

## 13. Best Practices

- Use an EnvironmentPostProcessor only for early configuration needs rather than convenience
- Keep a custom post processor simple since debugging anything this early in startup is harder than debugging a normal bean
- Respect the Ordered interface when more than one post processor touches related properties
- Remember the Environment is fully built before a single bean exists which explains most early configuration questions

### Key Takeaway

1. The Environment finishes preparing completely before the ApplicationContext is even created
2. ApplicationEnvironmentPreparedEvent marks the exact moment that preparation finishes
3. EnvironmentPostProcessor hooks into this earliest phase to add custom property sources
4. Beans only bind their properties well after this entire sequence has already completed

