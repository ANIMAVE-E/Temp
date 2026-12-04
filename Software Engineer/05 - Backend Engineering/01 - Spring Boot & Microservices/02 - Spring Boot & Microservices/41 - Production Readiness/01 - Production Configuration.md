# Production Configuration

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-production-configuration

*Production configuration is the set of settings that make a Spring Boot application behave safely and efficiently once real traffic and real consequences are involved.*

![Local defaults being overridden by profile specific settings to reach production ready settings](../images/spring-boot-microservices-a-to-z-production-configuration/1788694564882-452143292.png)

---

## 1. What is Production Configuration?

Production configuration is the collection of properties and profiles a Spring Boot application uses when it runs in a live environment.

It covers things like database connections logging levels thread pools and security rules.

During development an application often runs with relaxed settings and loud output.

In production those same settings need to shift toward safety performance and restraint.

Spring Boot supports this shift through profiles and externalized properties rather than values baked into the jar.

> 💡 **Definition**
> 
> Production configuration is the specific set of Spring Boot properties and profile activated overrides an application uses while running in a live production environment.

---

## 2. Why Production Configuration Matters

An application that behaves perfectly on a developer laptop can fail badly under real load with default settings still in place.

Production configuration exists to close that gap before real users are affected.

### What Production Configuration Provides

- A clear separation between development and production behavior
- Safer defaults for logging security and error exposure
- Tuned resource settings that match the real infrastructure
- A single place to adjust behavior without touching code

---

## 3. Analogy: A Theater Moving From Rehearsal To Opening Night

Think of production configuration like the difference between a theater rehearsal and the actual opening night performance.

> 💡 **Analogy**
> 
> During rehearsal the house lights stay on and actors can stop mid scene whenever a mistake happens. On opening night the house goes dark the safety curtain gets tested and every cue is locked in ahead of time. The play itself never changed at all. What changed is the set of settings around it that match the seriousness of a live audience. Production configuration plays that same role for a Spring Boot application moving from a laptop to real traffic.

![Rehearsal settings being checked before moving to a production ready opening night show](../images/spring-boot-microservices-a-to-z-production-configuration/1788694565911-409533295.png)

---

## 4. Core Concepts

A few building blocks make production configuration possible in Spring Boot.

### 4.1 Profile Specific Property Files

Files like application-prod.yml hold values that only apply once the prod profile is active.

### 4.2 Property Precedence

Spring Boot resolves properties from many sources using a defined order of priority. Command line arguments and environment variables normally win over packaged property files.

### 4.3 Actuator Exposure

Production configuration usually narrows which Actuator endpoints get exposed compared to a wide open development setup.

### 4.4 Logging And Error Detail

Stack traces and verbose logs that help during development often get dialed back in production to avoid leaking internal detail.

---

## 5. How It Works

Spring Boot builds the final configuration by layering several sources together at startup.

1. The application starts and Spring Boot loads application.yml as the base layer
2. It checks which profile or profiles are active through spring.profiles.active
3. It loads any matching application-{profile}.yml file on top of the base layer
4. It applies environment variables and command line arguments above that
5. The final merged set of properties becomes the running configuration

---

## 6. Architecture & Components

Several pieces work together to produce a coherent production configuration.

- application.yml holding shared defaults for every environment
- application-prod.yml holding overrides specific to production
- Environment variables supplied by the deployment platform
- The Spring Environment abstraction that merges every source together

| Setting | Development Default | Production Recommendation |
|---|---|---|
| Logging level | DEBUG for application packages | INFO or WARN for application packages |
| Actuator exposure | Most endpoints open | Only health and metrics exposed |
| Error detail | Full stack trace in the response | Generic message with no stack trace |

---

## 7. Setup & Configuration

A typical production profile file narrows logging and locks down actuator exposure.

**yaml**

```yaml
spring:
  profiles:
    active: prod
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics
  endpoint:
    health:
      show-details: never
logging:
  level:
    root: WARN
    com.example.orders: INFO
server:
  error:
    include-stacktrace: never
```

---

## 8. Basic Implementation

A configuration class can read environment specific values through a typed properties object.

**java**

```java
@ConfigurationProperties(prefix = "orders")
public record OrdersProperties(int pageSize, boolean auditEnabled) {
}
```

This same record picks up different values automatically depending on which property file is active.

---

## 9. Advanced Concepts

Two refinements matter once an application runs across several environments.

### 9.1 Config Trees And Mounted Files

Container platforms often mount configuration as files rather than environment variables. Spring Boot can read these through config tree support.

### 9.2 Externalized Config Servers

Larger systems often pull production values from a dedicated config server instead of packaging them with the jar. This pattern is covered later in this module under externalized configuration.

---

## 10. Practical / Real-World Usage

A typical rollout moves an order service from a laptop through staging and into production.

- A developer runs the service locally with the default profile and verbose logging
- A staging deployment activates a staging profile pointed at a shared test database
- The production deployment activates the prod profile through an environment variable
- Actuator exposure narrows automatically because the prod property file restricts it

---

## 11. Error Handling & Troubleshooting

Most production configuration problems come down to the wrong profile being active or a value not overriding the way it was expected to.

| Problem | Likely Cause | Fix |
|---|---|---|
| Production still shows debug logs | The prod profile never actually activated | Confirm spring.profiles.active is set through an environment variable |
| An old database url is used | A packaged property file overrides the environment variable | Check the property source order and remove the conflicting packaged value |
| Actuator exposes too much in production | The exposure include list was left at its wide default | Set management.endpoints.web.exposure.include to a narrow list |

> **Note**
> 
> Always confirm the active profile with a startup log line rather than assuming it. A missing environment variable silently falls back to a value nobody intended.

---

## 12. Testing Performance & Security

### Testing

Run a startup test with spring.profiles.active set to prod to confirm the application still boots cleanly with production settings.

### Performance

Trimming verbose logging in production reduces disk pressure and keeps a log shipping pipeline from becoming a bottleneck.

### Security

Never let a production deployment run with the same wide open actuator exposure used during local development.

---

## 13. Best Practices

- Keep environment specific values in dedicated profile files instead of scattering them across code
- Set spring.profiles.active through the deployment environment rather than baking it into the jar
- Narrow actuator exposure before an application ever reaches production
- Review logging levels regularly as new packages get added to the codebase
- Treat every production property change with the same review rigor as a code change

### Key Takeaway

1. Production configuration adapts a Spring Boot application safely for real traffic
2. Profile specific property files let settings change without touching code
3. Spring Boot layers configuration sources using a clear order of priority
4. Narrowing logging and actuator exposure are two of the simplest high value changes

