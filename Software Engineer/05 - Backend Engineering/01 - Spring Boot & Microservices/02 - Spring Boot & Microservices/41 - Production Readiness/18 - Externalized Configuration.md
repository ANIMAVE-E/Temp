# Externalized Configuration

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-externalized-configuration-m41

*Externalized configuration moves an application's settings out of its packaged jar and into a source that can change independently of a deployment.*

![A config server whose values a service fetches leading to the service being configured at startup](../images/spring-boot-microservices-a-to-z-externalized-configuration-m41/1788694585779-413359461.png)

---

## 1. What is Externalized Configuration?

Spring Cloud Config Server centralizes configuration for many services in one place typically backed by a git repository.

A service points at that config server using spring.config.import instead of only reading its own packaged property files.

This builds directly on the configuration validation covered in the previous topic since externally sourced values still need to be validated the same way.

It also sets up the secrets handling covered later in this module since a config server is a natural place to source non secret values from while secrets stay elsewhere.

Externalizing configuration lets an operations team change a running fleet of services without rebuilding or redeploying any of them.

> 💡 **Definition**
> 
> Externalized configuration is the practice of sourcing a Spring Boot application's properties from a centralized system such as Spring Cloud Config Server rather than only from files packaged inside the jar.

---

## 2. Why Externalized Configuration Matters

Packaging every property inside a jar means changing a single value requires a full rebuild and redeploy.

Centralizing configuration lets many services share consistent values and lets an operator adjust behavior quickly across a whole fleet.

### What Externalized Configuration Provides

- A single source of truth for configuration shared across many services
- The ability to change a running application's behavior without a redeploy
- Version history for configuration changes when backed by git
- Consistent configuration across every instance of a given service

---

## 3. Analogy: A Franchise Headquarters Updating Store Policy

Think of externalized configuration like a franchise headquarters that updates store policy for every location at once.

> 💡 **Analogy**
> 
> A franchise with hundreds of locations does not print a new policy manual and mail it to every store whenever a small rule changes. Headquarters updates one central policy document and every location checks it for the latest rules. A pricing change or a new procedure rolls out everywhere at once without anyone needing to reprint anything locally. A config server plays that exact same central role for a fleet of Spring Boot services each pulling the current configuration from one shared source.

![A central policy update that stores check leading to stores following the new policy](../images/spring-boot-microservices-a-to-z-externalized-configuration-m41/1788694586362-458921363.png)

---

## 4. Core Concepts

A handful of pieces make centralized configuration work in a Spring Cloud environment.

### 4.1 Spring Cloud Config Server

This is a standalone application that serves configuration to other services typically backed by a git repository.

### 4.2 spring.config.import

This property tells a client application to pull its configuration from a configserver location during startup.

### 4.3 @RefreshScope

A bean annotated with this can pick up updated configuration values without a full application restart.

### 4.4 /actuator/refresh

Calling this endpoint tells a running instance to reload its configuration and reinitialize any @RefreshScope beans.

---

## 5. How It Works

A client application resolves its configuration from the config server early during startup.

1. The application starts and reads spring.config.import pointing at the config server
2. It requests configuration for its own application name and active profile
3. The config server reads the matching values from its backing git repository
4. Those values merge into the application's environment alongside any local property files
5. The application continues starting using this combined configuration

---

## 6. Architecture & Components

Externalized configuration introduces a dedicated service into the overall system architecture.

- Spring Cloud Config Server as the centralized configuration source
- A backing git repository holding versioned property files
- Client applications importing configuration from the server at startup
- Optionally Spring Cloud Bus broadcasting refresh events to many instances at once

| Approach | Config First | Discovery First |
|---|---|---|
| How the config server is located | A fixed url configured directly | Located dynamically through a service registry |
| Typical use | Simple setups with a stable config server address | Larger systems already using service discovery |
| Startup dependency | Requires the config server url to be reachable directly | Requires the discovery service to be reachable first |

---

## 7. Setup & Configuration

A client application points at the config server through a single import property.

**yaml**

```yaml
spring:
  application:
    name: order-service
  config:
    import: configserver:http://config-server:8888
management:
  endpoints:
    web:
      exposure:
        include: health,info,refresh
```

---

## 8. Basic Implementation

A bean can be marked to pick up refreshed configuration without a full restart.

**java**

```java
@RefreshScope
@Component
public class FeatureFlags {

    @Value("${orders.new-checkout-enabled:false}")
    private boolean newCheckoutEnabled;

    public boolean isNewCheckoutEnabled() {
        return newCheckoutEnabled;
    }
}
```

A call to /actuator/refresh after a config change reloads this bean with the latest value without restarting the whole application.

---

## 9. Advanced Concepts

Two refinements matter once externalized configuration runs across a real fleet of services.

### 9.1 Broadcasting Refresh Events

Spring Cloud Bus can broadcast a single refresh trigger across every instance of a service at once instead of calling /actuator/refresh on each one manually.

### 9.2 Combining With Configuration Validation

Values pulled from a config server still flow through the same validated @ConfigurationProperties classes covered in the previous topic so a bad centralized value still fails fast.

---

## 10. Practical / Real-World Usage

An operations team rolls out a feature flag change across a whole fleet without touching any code.

- A new checkout flow needs to be enabled gradually across the fleet
- An engineer updates the flag value in the config server's backing git repository
- Spring Cloud Bus broadcasts a refresh event to every running instance
- Every instance picks up the new flag value within seconds with no redeploy required

---

## 11. Error Handling & Troubleshooting

Most externalized configuration problems come down to connectivity or a mismatch in expected names.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service fails to start entirely | The config server is unreachable at startup | Verify network connectivity and the configured config server url |
| A refreshed value never takes effect | The bean holding that value is missing @RefreshScope | Add @RefreshScope to beans that need to pick up live updates |
| The wrong configuration set gets applied | The application name or active profile does not match the expected file in the repository | Confirm spring.application.name and the active profile match the config repository layout |

> **Note**
> 
> A config server becomes a critical dependency the moment services rely on it to even start. Treat its own availability with the same seriousness as any other production system.

---

## 12. Testing Performance & Security

### Testing

Point a test instance at a local config server backed by a temporary git repository to verify configuration resolves as expected.

### Performance

Configuration fetch happens once at startup and again only on an explicit refresh so it adds negligible ongoing overhead.

### Security

Restrict access to the config server itself since it can expose configuration for every service in the fleet at once.

---

## 13. Best Practices

- Version configuration in git to get a clear history of every change
- Use @RefreshScope deliberately only on beans that genuinely need live updates
- Broadcast refresh events with Spring Cloud Bus rather than calling every instance manually
- Keep the config server itself highly available since services depend on it at startup
- Continue validating externally sourced values the same way local ones are validated

### Key Takeaway

1. Externalized configuration centralizes settings outside a service's own packaged jar
2. Spring Cloud Config Server typically serves this configuration backed by git
3. @RefreshScope and /actuator/refresh allow live updates without a restart
4. Centralized values still flow through the same validation rules as local configuration

