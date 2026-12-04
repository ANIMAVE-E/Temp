# Service Configuration

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-service-configuration

*Service configuration organizes everything that varies by environment on top of what service project structure organized as the code itself so the same jar runs differently in dev staging and production.*

![Service project structure organized the code itself with service configuration organizing everything that varies by environment so same jar runs differently in dev staging and production](../images/spring-boot-microservices-a-to-z-service-configuration/1788170189725-93639337.png)

---

## 1. What is Service Configuration?

Profile specific files override defaults per environment.

Environment variables inject secrets without touching code.

Externalized configuration keeps the same artifact portable.

> 💡 **Definition**
> 
> Service configuration is the practice of externalizing environment specific values such as profile specific files and environment variables so the exact same built artifact runs correctly across every environment.

---

## 2. Why Service Configuration Matters

Hardcoding environment specific values would require rebuilding a service for every environment it runs in.

Externalized configuration lets the exact same artifact deploy unchanged everywhere.

### What Service Configuration Provides

- A single build artifact reused across every environment
- Secrets kept out of source code entirely
- Environment specific overrides without any rebuild
- Consistent behavior guaranteed by the exact same jar running everywhere

---

## 3. Analogy: A Thermostat Dial

Picture a thermostat dial that adjusts to each room's own needs where the device stays the same only the setting changes and no room needs its own custom built thermostat hardware.

> 💡 **Analogy**
> 
> A thermostat dial that adjusts to each room's own needs has the device stay the same only the setting changes. No room needs its own custom built thermostat hardware for every different temperature. Service configuration lets one artifact adjust the exact same way.

![A thermostat dial that adjusts to each rooms own needs with the device staying the same only the setting changes and no room needing its own custom built thermostat hardware](../images/spring-boot-microservices-a-to-z-service-configuration/1788170190419-753964108.png)

---

## 4. Core Concepts

A few core ideas define exactly how service configuration behaves.

### 4.1 Profile Specific Files

Profile specific files override defaults per environment.

### 4.2 Environment Variables

Environment variables inject secrets without touching code.

### 4.3 Externalized Configuration

Externalized configuration keeps the same artifact portable across environments.

![Core service configuration ideas including profile specific files override defaults per environment environment variables inject secrets without touching code and externalized configuration keeps the same artifact portable](../images/spring-boot-microservices-a-to-z-service-configuration/1788170191122-955200927.png)

---

## 5. How It Works

The active profile chosen at startup decides exactly which override values apply.

1. The built jar contains only baseline default configuration
2. An active profile is selected at startup per environment
3. Profile specific values override the baseline defaults
4. Secrets arrive separately through environment variables

![Built jar containing only baseline default configuration with active profile selected at startup per environment profile specific values overriding the baseline defaults and secrets arriving separately through environment variables](../images/spring-boot-microservices-a-to-z-service-configuration/1788170191805-645458289.png)

---

## 6. Architecture & Components

Service configuration relies on Spring Boot's built in externalized configuration support.

- application.yml as the baseline default configuration
- Profile specific files such as application-prod.yml
- Environment variables as the secret injection mechanism
- SPRING_PROFILES_ACTIVE as what selects the active profile at startup

| Configuration Approach | Tradeoff |
|---|---|
| Hardcoded configuration baked directly into the jar | Requires a rebuild for every environment specific change |
| Externalized configuration instead | The exact same artifact deploys unchanged across environments |

---

## 7. Setup & Configuration

A profile specific file overrides the database URL for a given environment.

**yaml**

```yaml
# application-prod.yml
spring: datasource: url: jdbc:postgresql://prod-db:5432/inventory username: ${DB_USERNAME} password: ${DB_PASSWORD}
```

This exact file overrides the baseline database settings while pulling credentials from environment variables rather than hardcoding them.

---

## 8. Basic Implementation

A service is started with an explicit active profile selecting which override applies.

**bash**

```bash
java -jar inventory-service.jar --spring.profiles.active=prod
```

This exact command activates the prod profile letting application-prod.yml override the baseline configuration.

---

## 9. Advanced Concepts

Choosing hardcoded versus externalized configuration dramatically affects how portable a built artifact is.

### 9.1 Hardcoded Configuration

Hardcoded configuration baked directly into the jar requires a rebuild for every environment specific change.

### 9.2 Externalized Configuration

Externalized configuration instead lets the exact same artifact deploy unchanged across environments.

![Hardcoded configuration baked directly into the jar requiring a rebuild for every environment specific change compared to externalized configuration instead having the exact same artifact deploy unchanged across environments](../images/spring-boot-microservices-a-to-z-service-configuration/1788170192498-648217673.png)

---

## 10. Practical / Real-World Usage

Inventory service running an identical jar everywhere shows exactly why externalized configuration matters.

- Inventory service runs an identical jar everywhere
- Staging uses a different database URL than production
- No code change or rebuild is ever needed between environments
- Deployment pipelines stay simple since only configuration varies

![Inventory service running identical jar everywhere with staging using a different database url than production so no code change or rebuild is ever needed between environments](../images/spring-boot-microservices-a-to-z-service-configuration/1788170193188-321829477.png)

---

## 11. Error Handling & Troubleshooting

Most service configuration related issues trace back to a missing profile or an exposed secret.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service connects to the wrong environment's resources | The wrong active profile was configured at startup | Verify the correct SPRING_PROFILES_ACTIVE value for each environment |
| Secrets accidentally committed to source control | Credentials were hardcoded in a profile file instead of environment variables | Move all secrets into environment variables never committed files |
| A service fails to start due to a missing configuration value | A required environment variable was never set for that environment | Verify every required environment variable is set before deployment |
| Different environments behave inconsistently despite the same code | Profile specific overrides diverged unexpectedly between environments | Audit profile files for unintended divergence |

> **Note**
> 
> Secrets should always arrive through environment variables never hardcoded inside a profile file committed to source control.

---

## 12. Testing Performance & Security

### Testing

Verify a service starts correctly under every relevant profile with its expected overrides applied.

### Performance

Externalized configuration introduces negligible startup overhead while providing significant deployment flexibility.

### Security

Secrets must always flow through environment variables or a dedicated secrets manager never hardcoded configuration files.

---

## 13. Best Practices

- Externalize every environment specific value rather than hardcoding it
- Keep secrets in environment variables or a secrets manager never in committed files
- Build one artifact and deploy the exact same jar across every environment
- Use profile specific files for non secret environment overrides
- Audit configuration files regularly for accidentally committed secrets

### Key Takeaway

1. Service configuration externalizes everything that varies by environment
2. Profile specific files override defaults while environment variables inject secrets
3. The exact same built artifact deploys unchanged across every environment
4. Secrets should never be hardcoded or committed to source control

