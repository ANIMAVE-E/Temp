# Config Client

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-config-client

*Config Client is the library embedded in every other service and it fetches settings automatically before the application context starts so business code never has to read configuration files by hand.*

![Config server covered the standalone application hosting settings while config client is the library embedded in every other service since it fetches settings automatically before the application context starts](../images/spring-boot-microservices-a-to-z-config-client/1788241426808-491873725.png)

---

## 1. What is Config Client?

Bootstrap or import properties point at the Config Server address.

The client requests settings before any bean is fully initialized.

Fetched settings behave just like any other Spring property source.

> 💡 **Definition**
> 
> Config Client is the library embedded in a Spring Boot service that requests settings from the Config Server before the application context finishes starting and merges them into the environment like any other property source.

---

## 2. Why Config Client Matters

Making Config Server a hard required dependency for every startup blocks a service from starting at all if the server is unreachable.

Marking the config import as optional where appropriate instead lets a service start with local defaults if the server cannot be reached.

### What Config Client Provides

- Automatic settings retrieval with no manual file reading code
- Settings that integrate directly into Spring's existing property system
- A choice between required and optional dependency on the Config Server
- Consistent startup behavior across every service on the platform

---

## 3. Analogy: A New Employee Picking Up A Badge

Picture a new employee picking up their badge before the first shift where the employee cannot start working until that badge is issued and once issued the badge quietly handles access for the rest of the day.

> 💡 **Analogy**
> 
> A new employee picking up their badge before the first shift cannot start working until that badge is issued. Once issued the badge quietly handles access for the rest of the day without any further thought. Config Client fetches settings before startup that same quiet upfront way.

![A new employee picking up their badge before the first shift where the employee cannot start working until that badge is issued and once issued the badge quietly handles access for the rest of the day](../images/spring-boot-microservices-a-to-z-config-client/1788241427370-457982729.png)

---

## 4. Core Concepts

A few core ideas define exactly how Config Client behaves.

### 4.1 Pointing At The Server

Bootstrap or import properties point at the Config Server address.

### 4.2 Early Fetching

The client requests settings before any bean is fully initialized.

### 4.3 Integration With Spring Properties

Fetched settings behave just like any other Spring property source.

![Core config client ideas including bootstrap or import properties point at the config server address the client requests settings before any bean is fully initialized and fetched settings behave just like any other spring property source](../images/spring-boot-microservices-a-to-z-config-client/1788241427921-707225769.png)

---

## 5. How It Works

Settings retrieval happens automatically as one of the earliest steps of application startup.

1. A service begins starting up with the Config Client on the classpath
2. The client reads the configured Config Server address
3. It requests settings for its own application name and profile
4. Those settings are merged into the application's environment

![Service beginning starting up with the config client on the classpath the client reading the configured config server address it requesting settings for its own application name and profile and those settings being merged into the application's environment](../images/spring-boot-microservices-a-to-z-config-client/1788241428505-162585367.png)

---

## 6. Architecture & Components

Config Client wraps the fetch and merge process into one early startup step.

- A configured Config Server address the client connects to
- An application name and active profile identifying the request
- A merge step folding fetched settings into the Spring environment
- An optional flag controlling whether the fetch is required for startup

| Dependency Style | Tradeoff |
|---|---|
| Making Config Server a hard required dependency for every startup | Blocks a service from starting at all if the server is unreachable |
| Marking the config import as optional where appropriate instead | Lets a service start with local defaults if the server cannot be reached |

---

## 7. Setup & Configuration

The config import property is what triggers the client to fetch settings at startup.

**yaml**

```yaml
spring:
  application:
    name: order-service
  config:
    import: configserver:http://localhost:8888
```

This exact configuration requires order-service to successfully fetch its settings from the Config Server before startup can complete.

---

## 8. Basic Implementation

Marking the import as optional lets a service fall back gracefully when the server is unreachable.

**yaml**

```yaml
spring:
  config:
    import: optional:configserver:http://localhost:8888
```

This exact configuration lets the service start with whatever local defaults exist even if the Config Server cannot be reached.

---

## 9. Advanced Concepts

Choosing a required dependency versus an optional one dramatically affects how a service behaves during a Config Server outage.

### 9.1 A Hard Required Dependency

Making Config Server a hard required dependency for every startup blocks a service from starting at all if the server is unreachable.

### 9.2 An Optional Dependency

Marking the config import as optional where appropriate instead lets a service start with local defaults if the server cannot be reached.

![Making config server a hard required dependency for every startup blocking a service from starting at all if the server is unreachable compared to marking the config import as optional where appropriate instead letting a service start with local defaults if the server cannot be reached](../images/spring-boot-microservices-a-to-z-config-client/1788241429104-554258712.png)

---

## 10. Practical / Real-World Usage

An order service instance restarting during a deployment shows exactly how Config Client keeps a fleet aligned.

- An order service instance restarts during a deployment
- Its Config Client pulls the latest database and feature flag settings
- The instance starts already aligned with the rest of the fleet
- No manual configuration step was needed during the restart

![Order service instance restarting during a deployment with its config client pulling the latest database and feature flag settings so the instance starts already aligned with the rest of the fleet](../images/spring-boot-microservices-a-to-z-config-client/1788241429652-112431612.png)

---

## 11. Error Handling & Troubleshooting

Most Config Client issues trace back to a startup dependency choice that does not fit how critical fresh settings are.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service fails to start entirely | A required config import could not reach the Config Server | Verify network access or mark the import as optional if appropriate |
| A service starts with stale or missing settings | The config import was optional and silently fell back to defaults | Review whether that service truly needs an optional fallback |
| Settings differ from what the repository holds | The application name or profile used by the client is wrong | Match the client's application name and profile to the repository structure |
| Startup time increases noticeably | The Config Server itself responds slowly under load | Investigate Config Server performance and scale it if needed |

> **Note**
> 
> Config Client only behaves safely during an outage when the required versus optional choice was made deliberately for each service rather than left at a single default everywhere.

---

## 12. Testing Performance & Security

### Testing

Verify a service starts with the correct settings and behaves as expected when the Config Server is unreachable.

### Performance

Config Client fetching happens once at startup so it affects deployment speed far more than steady state request handling.

### Security

The connection between a Config Client and the Config Server should be encrypted and authenticated in production.

---

## 13. Best Practices

- Decide deliberately between required and optional config import per service
- Secure the connection between Config Client and Config Server
- Keep application name and profile configuration consistent and clear
- Monitor startup failures tied to Config Server unavailability
- Test startup behavior explicitly during a simulated Config Server outage

### Key Takeaway

1. Config Client fetches settings automatically before startup completes
2. It merges fetched settings into Spring's existing property system
3. Required versus optional import is a deliberate choice per service
4. It is the counterpart to Config Server that makes centralized configuration work end to end

