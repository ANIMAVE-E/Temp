# Why Centralized Configuration

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-why-centralized-configuration

*Centralized configuration solves a different problem than routing or balancing by managing settings so one place holds configuration for every service on the platform instead of each service packaging its own copy.*

![Failure handling closed out the load balancing module while centralized configuration solves a different problem managing settings since one place holds configuration for every service on the platform](../images/spring-boot-microservices-a-to-z-why-centralized-configuration/1788241250532-568564906.png)

---

## 1. What is Centralized Configuration?

Configuration lives outside each service's own packaged artifact.

Every service fetches its settings from one shared source.

Changes propagate without rebuilding or redeploying services.

> 💡 **Definition**
> 
> Centralized configuration is the practice of storing settings outside a service's packaged artifact in one shared source so every instance fetches its configuration at startup and changes can propagate without a rebuild.

---

## 2. Why Centralized Configuration Matters

Packaging configuration inside each service's own jar file requires a rebuild and redeploy just to change one setting.

Keeping configuration external in a central source instead lets a setting change take effect without touching any built artifact.

### What Centralized Configuration Provides

- Setting changes that take effect without a rebuild or redeploy
- One consistent source of truth instead of settings scattered per service
- Faster incident response when a setting needs an urgent fix
- Easier auditing since configuration history lives in one repository

---

## 3. Analogy: A Head Office Setting Policy

Picture a head office setting policy for every branch store at once where no individual store manager edits their own pricing rules separately and one policy update reaches every store the same day.

> 💡 **Analogy**
> 
> A head office setting policy for every branch store at once has no individual store manager edit their own pricing rules separately. One policy update reaches every store the same day without visiting each location. Centralized configuration updates every service that exact same coordinated way.

![A head office setting policy for every branch store at once where no individual store manager edits their own pricing rules separately and one policy update reaches every store the same day](../images/spring-boot-microservices-a-to-z-why-centralized-configuration/1788241251122-733919041.png)

---

## 4. Core Concepts

A few core ideas define what centralized configuration means.

### 4.1 External Storage

Configuration lives outside each service's own packaged artifact.

### 4.2 A Shared Source

Every service fetches its settings from one shared source.

### 4.3 Propagation Without Redeployment

Changes propagate without rebuilding or redeploying services.

![Core centralized configuration ideas including configuration lives outside each service's own packaged artifact every service fetches its settings from one shared source and changes propagate without rebuilding or redeploying services](../images/spring-boot-microservices-a-to-z-why-centralized-configuration/1788241251724-728380986.png)

---

## 5. How It Works

Every service resolves its own configuration from the same central source at startup.

1. A service starts up and needs its runtime configuration
2. It requests that configuration from a central config source
3. The central source returns settings specific to that service and environment
4. The service starts with configuration it never hardcoded itself

![Service starting up and needing its runtime configuration it requesting that configuration from a central config source the central source returning settings specific to that service and environment and the service starting with configuration it never hardcoded itself](../images/spring-boot-microservices-a-to-z-why-centralized-configuration/1788241252323-503530324.png)

---

## 6. Architecture & Components

Centralized configuration introduces a dedicated layer between raw settings and the services that consume them.

- A configuration repository holding settings for every service
- A config server exposing that repository over an api
- Config clients embedded in each service fetching settings at startup
- Environment specific overlays for values that differ by deployment target

| Configuration Approach | Tradeoff |
|---|---|
| Packaging configuration inside each service's own jar file | Requires a rebuild and redeploy just to change one setting |
| Keeping configuration external in a central source instead | Lets a setting change take effect without touching any built artifact |

---

## 7. Setup & Configuration

A config client dependency is the starting point for any service consuming centralized configuration.

**gradle**

```gradle
dependencies {
    implementation 'org.springframework.cloud:spring-cloud-starter-config'
}
```

This exact dependency lets a Spring Boot service fetch its settings from a config server at startup.

---

## 8. Basic Implementation

Pointing a service at the config server address is enough to begin consuming centralized settings.

**yaml**

```yaml
spring:
  application:
    name: order-service
  config:
    import: optional:configserver:http://localhost:8888
```

This exact configuration tells order-service to import its settings from the config server before finishing startup.

---

## 9. Advanced Concepts

Choosing packaged configuration versus external configuration changes how flexible a platform can be during an operational change.

### 9.1 Packaged Configuration

Packaging configuration inside each service's own jar file requires a rebuild and redeploy just to change one setting.

### 9.2 External Configuration

Keeping configuration external in a central source instead lets a setting change take effect without touching any built artifact.

![Packaging configuration inside each service's own jar file requiring a rebuild and redeploy just to change one setting compared to keeping configuration external in a central source instead letting a setting change take effect without touching any built artifact](../images/spring-boot-microservices-a-to-z-why-centralized-configuration/1788241252922-454061783.png)

---

## 10. Practical / Real-World Usage

A platform with forty microservices shows exactly how much time centralized configuration saves during a coordinated change.

- A platform runs forty microservices each with its own settings
- A database connection limit needs to change across ten of them
- One edit to the central config repository updates all ten
- No engineer had to rebuild or redeploy a single service

![Platform running forty microservices each with its own settings with a database connection limit needing to change across ten of them so one edit to the central config repository updates all ten](../images/spring-boot-microservices-a-to-z-why-centralized-configuration/1788241253506-74378241.png)

---

## 11. Error Handling & Troubleshooting

Most centralized configuration issues trace back to a service unable to reach the config source at startup.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service fails to start with a config import error | The config server address is unreachable or misconfigured | Verify network access and the configured config server address |
| A service starts with unexpected default values | The config import was marked optional and silently skipped | Review whether optional config import is appropriate for that service |
| Different environments load the wrong configuration | Environment specific overlays were not applied correctly | Verify environment profile activation matches the intended overlay |
| A config change does not reach a running service | That service has not refreshed its configuration since the change | Trigger a refresh or restart to pick up the updated configuration |

> **Note**
> 
> Centralized configuration only delivers its benefits when every service consistently fetches settings from the shared source rather than falling back to locally packaged defaults.

---

## 12. Testing Performance & Security

### Testing

Verify a service starts correctly using values pulled from the central source rather than any local fallback.

### Performance

Configuration is fetched once at startup so centralized configuration adds negligible overhead once a service is running.

### Security

Centralizing configuration also centralizes risk so access to the config source needs careful protection.

---

## 13. Best Practices

- Move settings out of packaged artifacts into a shared config source
- Restrict config source access to trusted services and operators
- Keep environment specific overlays clearly separated from shared defaults
- Monitor for services that fail to fetch configuration at startup
- Document what belongs in central configuration versus local defaults

### Key Takeaway

1. Centralized configuration moves settings outside each service's own artifact
2. It lets a change take effect without a rebuild or redeploy
3. One shared source becomes the platform's single point of truth for settings
4. This module builds the server client and security pieces behind that idea

