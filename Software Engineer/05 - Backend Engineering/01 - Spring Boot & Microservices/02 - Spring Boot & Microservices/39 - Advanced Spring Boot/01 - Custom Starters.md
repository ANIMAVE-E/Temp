# Custom Starters

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-custom-starters-m39

*A custom starter packages reusable dependencies and configuration into one dependency so an application gets working defaults just by adding it.*

![A consuming application adding a custom starter dependency that pulls in an autoconfigure module and wires beans automatically](../images/spring-boot-microservices-a-to-z-custom-starters-m39/1788507377290-832002565.png)

---

## 1. What is a Custom Starter?

A starter is a Spring Boot convention that bundles a set of related dependencies behind a single artifact.

A custom starter applies that same convention to an organization's own reusable capability such as shared logging or security defaults.

Adding the starter to a project brings in the right dependencies plus auto configuration that wires sensible beans automatically.

> 💡 **Definition**
> 
> A custom starter is a reusable dependency built following Spring Boot's own starter convention. It bundles the libraries a capability needs alongside auto configuration classes that wire beans for it automatically. A team adds one dependency to a project and gets a fully working feature with sensible defaults rather than copying configuration by hand.

---

## 2. Why Custom Starters Matter

Copying the same configuration class into every microservice in an organization invites drift and repeated bugs.

A custom starter centralizes that configuration once so every consuming service benefits from the same tested defaults.

### What Custom Starters Enable

- One dependency replacing dozens of lines of copied configuration across services
- Consistent defaults for logging tracing or security applied the same way everywhere
- A single place to fix a bug or improve a default that every consumer inherits
- Faster onboarding for a new service since common wiring already exists

---

## 3. Analogy: The Flat Pack Kit

A flat pack furniture kit bundles pre selected parts with an instruction sheet so assembly happens without sourcing pieces individually.

> 💡 **Analogy**
> 
> A flat pack furniture kit arrives with every screw panel and bracket already selected along with an instruction sheet describing exactly how they fit together. Nobody needs to visit a hardware store and figure out compatible parts from scratch. A custom starter works the same way for a Spring Boot application. It bundles the right dependencies with an instruction set in the form of auto configuration so the feature just works once added.

![A flat pack kit with pre selected parts and an instruction sheet resulting in fully assembled furniture](../images/spring-boot-microservices-a-to-z-custom-starters-m39/1788507378392-252035593.png)

---

## 4. Core Concepts

Spring Boot's own starters follow a two module convention that a custom starter should mirror.

### 4.1 The Two Module Convention

A thin starter module declares only dependencies while a separate autoconfigure module holds the actual configuration classes.

### 4.2 AutoConfiguration Registration

An imports file under META-INF tells Spring Boot which configuration classes to consider loading automatically.

![The two module convention splitting a starter module from an autoconfigure module registered through an imports file](../images/spring-boot-microservices-a-to-z-custom-starters-m39/1788507379076-327141020.png)

---

## 5. How It Works

Spring Boot discovers auto configuration classes automatically once the starter lands on the classpath.

1. A consuming application adds the custom starter as a dependency in its build file
2. Spring Boot scans the AutoConfiguration imports file on startup
3. Each listed configuration class is evaluated against its conditional annotations
4. A class whose conditions match gets its beans registered into the application context

![Spring Boot scanning the imports file on startup and registering beans for any configuration class whose conditions match](../images/spring-boot-microservices-a-to-z-custom-starters-m39/1788507379859-240292929.png)

---

## 6. Architecture & Components

A well structured custom starter separates concerns cleanly between its two modules.

- A starter module with no Java code that exists purely to declare dependencies
- An autoconfigure module holding the real configuration classes and beans
- ConditionalOnClass ensuring configuration only activates when relevant libraries are present
- ConfigurationProperties exposing tunable settings instead of hardcoded values

| Module | Responsibility |
|---|---|
| my-feature-spring-boot-starter | Declares dependencies only |
| my-feature-spring-boot-autoconfigure | Holds configuration classes and beans |
| AutoConfiguration.imports | Registers which classes Boot should evaluate |
| ConfigurationProperties class | Exposes settings a consumer can override |

---

## 7. Setup & Configuration

The autoconfigure module registers its configuration class through a plain text imports file.

**text**

```text
META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports

com.company.logging.autoconfigure.LoggingAutoConfiguration
```

Spring Boot reads this file at startup and considers LoggingAutoConfiguration for activation based on its conditional annotations.

---

## 8. Basic Implementation

An auto configuration class defines a bean guarded by a condition checking a required library is present.

**java**

```java
@AutoConfiguration
@ConditionalOnClass(Logger.class)
public class LoggingAutoConfiguration {

    @Bean
    @ConditionalOnMissingBean
    public RequestLoggingFilter requestLoggingFilter() {
        return new RequestLoggingFilter();
    }
}
```

This bean only registers when the required logging library is on the classpath and no consuming app already defined its own filter.

---

## 9. Advanced Concepts

A good custom starter stays flexible rather than forcing one fixed behavior on every consumer.

### 9.1 Allowing Overrides With ConditionalOnMissingBean

Guarding a default bean with ConditionalOnMissingBean lets any consuming application substitute its own implementation without conflict.

### 9.2 Tunable Defaults With ConfigurationProperties

Binding settings to a ConfigurationProperties class lets a consumer adjust behavior through application properties instead of forking the starter's code.

![A starter default bean either overridden by an app or applied and then exposed through configuration properties so its values can be tuned per application](../images/spring-boot-microservices-a-to-z-custom-starters-m39/1788507380529-738905171.png)

---

## 10. Practical / Real-World Usage

Custom starters shine anywhere the same wiring would otherwise be repeated across many services.

- A shared logging starter bundling consistent log formatting across every microservice
- A shared security starter applying a company's standard authentication defaults
- A shared tracing starter wiring distributed tracing the same way everywhere
- A shared error handling starter standardizing exception responses across services

![A company wide starter used by three separate services all inheriting the same consistent shared configuration](../images/spring-boot-microservices-a-to-z-custom-starters-m39/1788507381223-103942108.png)

---

## 11. Error Handling & Troubleshooting

Most custom starter issues come from a registration mistake or an overly rigid default.

| Problem | Likely Cause | Fix |
|---|---|---|
| Auto configuration never activates | The imports file path or class name has a typo | Verify the exact file path and fully qualified class name match |
| Consuming app cannot override a starter bean | The bean was missing a ConditionalOnMissingBean guard | Add the guard so an app supplied bean takes precedence |
| Bean creation conflicts appear on startup | Two starters both registered a bean of the same type unconditionally | Add appropriate conditional annotations to avoid unconditional registration |
| A starter breaks after a Spring Boot version upgrade | An internal Boot API the starter relied on changed | Pin compatible versions and test the starter against each new Boot release |

> **Note**
> 
> The starter module itself should stay free of Java code containing only dependency declarations. Real configuration classes belong exclusively in the autoconfigure module so the separation stays clean and testable.

---

## 12. Testing Performance & Security

### Testing

Test auto configuration activation using ApplicationContextRunner to confirm beans register correctly under different classpath conditions.

### Performance

Auto configuration adds negligible startup overhead as long as conditional checks stay simple and fast to evaluate.

### Security

Review any starter carrying default security settings carefully since a weak default could be inherited silently by every consuming service.

---

## 13. Best Practices

- Keep the starter module dependency only with all real code in the autoconfigure module
- Guard every default bean with ConditionalOnMissingBean so consumers can override it
- Expose tunable behavior through ConfigurationProperties rather than hardcoding values
- Version the starter deliberately and test it against each new Spring Boot release
- Document exactly what a starter configures so consuming teams understand what they inherit

### Key Takeaway

1. A custom starter bundles dependencies and auto configuration behind one reusable dependency
2. The two module convention separates a thin starter from its autoconfigure module
3. Conditional annotations let a starter activate safely and stay overridable by consumers
4. Shared starters keep configuration consistent across many services instead of copied by hand

