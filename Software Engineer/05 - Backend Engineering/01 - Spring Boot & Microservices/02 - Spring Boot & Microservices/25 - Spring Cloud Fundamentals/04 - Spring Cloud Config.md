# Spring Cloud Config

*Spring Boot & Microservices › Spring Cloud Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-25-spring-cloud-fundamentals/spring-boot-microservices-a-to-z-spring-cloud-config

*Spring Cloud Config centralizes those settings across every service beyond what service configuration externalized as settings per service since one Git repository becomes the source of truth for all configuration.*

![Service configuration externalized settings per service with spring cloud config centralizing those settings across every service since one git repository becomes the source of truth for all configuration](../images/spring-boot-microservices-a-to-z-spring-cloud-config/1788172315784-671946140.png)

---

## 1. What is Spring Cloud Config?

A config server serves properties from a Git backed repository.

Each service pulls its own settings by application name and profile.

A refresh endpoint can apply changes without a restart.

> 💡 **Definition**
> 
> Spring Cloud Config is a centralized configuration subproject serving properties from a Git backed repository where each service pulls its own settings by application name and profile.

---

## 2. Why Spring Cloud Config Matters

Per service config files scattered across each repository separately make shared settings painful to change consistently.

A centralized config repository lets one edit propagate to every service that shares that setting.

### What Spring Cloud Config Provides

- A single source of truth for configuration across every service
- Consistent settings without duplicating values per repository
- Runtime refresh of properties without a restart
- Version controlled configuration history through Git

---

## 3. Analogy: A Head Office Price List

Picture a head office issuing the price list every store branch must follow where no branch maintains its own separate copy of prices and a price change at head office propagates to every branch at once.

> 💡 **Analogy**
> 
> A head office issuing the price list every store branch must follow has no branch maintain its own separate copy of prices. A price change at head office propagates to every branch at once without manual updates. Spring Cloud Config centralizes settings that exact same unified way.

![A head office issuing the price list every store branch must follow with no branch maintaining its own separate copy of prices and a price change at head office propagating to every branch at once](../images/spring-boot-microservices-a-to-z-spring-cloud-config/1788172316357-85004823.png)

---

## 4. Core Concepts

A few core ideas define exactly how Spring Cloud Config behaves.

### 4.1 Config Server

A config server serves properties from a Git backed repository.

### 4.2 Per Service Settings

Each service pulls its own settings by application name and profile.

### 4.3 Runtime Refresh

A refresh endpoint can apply changes without a restart.

![Core spring cloud config ideas including a config server serves properties from a git backed repository each service pulls its own settings by application name and profile and a refresh endpoint can apply changes without a restart](../images/spring-boot-microservices-a-to-z-spring-cloud-config/1788172316926-153896406.png)

---

## 5. How It Works

A service's startup sequence fetches its properties from the config server before fully starting.

1. A service starts up and contacts the config server first
2. It requests settings using its own application name and profile
3. The config server reads the matching file from the Git repository
4. Properties are returned and applied before the service fully starts

![Service starting up and contacting the config server first with it requesting settings using its own application name and profile config server reading the matching file from the git repository and properties returned and applied before the service fully starts](../images/spring-boot-microservices-a-to-z-spring-cloud-config/1788172317522-921554071.png)

---

## 6. Architecture & Components

Spring Cloud Config introduces a dedicated server role alongside a shared Git repository.

- Config server application as the actual serving process
- A Git repository as the version controlled source of truth
- Config client dependency on every consuming service
- A refresh endpoint for applying updated properties dynamically

| Configuration Approach | Tradeoff |
|---|---|
| Per service config files scattered across each repository separately | Changing a shared setting requires editing many files in many places |
| Centralized config repository instead | One edit propagates to every service that shares that setting |

---

## 7. Setup & Configuration

A config server is declared pointing at a shared Git repository.

**yaml**

```yaml
spring: application: name: config-server cloud: config: server: git: uri: https://github.com/org/order-platform-config
```

This exact configuration declares a config server serving properties from the order-platform-config Git repository.

---

## 8. Basic Implementation

A consuming service configures itself to pull settings from the config server.

**yaml**

```yaml
spring: application: name: inventory-service config: import: optional:configserver:http://config-server:8888
```

This exact configuration lets inventory-service import its settings from the centralized config server.

---

## 9. Advanced Concepts

Choosing per service scattered config files versus a centralized repository dramatically affects change consistency.

### 9.1 Per Service Config Files

Per service config files scattered across each repository separately makes changing a shared setting require editing many files in many places.

### 9.2 Centralized Config Repository

A centralized config repository instead has one edit propagate to every service that shares that setting.

![Per service config files scattered across each repository separately requiring editing many files in many places to change a shared setting compared to centralized config repository instead having one edit propagate to every service that shares that setting](../images/spring-boot-microservices-a-to-z-spring-cloud-config/1788172318106-356958937.png)

---

## 10. Practical / Real-World Usage

The order platform storing all service settings in one repo shows exactly why centralization pays off during a rotation.

- The order platform stores all service settings in one repo
- A rotated API key is updated once in the config repository
- Every dependent service picks up the new value automatically
- No service required a manual redeploy just to pick up the rotated key

![Order platform storing all service settings in one repo with a rotated api key updated once in the config repository so every dependent service picks up the new value automatically](../images/spring-boot-microservices-a-to-z-spring-cloud-config/1788172318671-651194940.png)

---

## 11. Error Handling & Troubleshooting

Most Spring Cloud Config related issues trace back to a misconfigured application name or profile mismatch.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service fails to start unable to reach the config server | The config server was unreachable or misconfigured | Verify network connectivity and the configured config server URL |
| A service receives the wrong settings | Its application name or active profile did not match the expected file in the repository | Verify the application name and profile align with the config repository's file naming |
| Updated properties do not take effect without a restart | No refresh mechanism was triggered after the config change | Trigger the refresh endpoint or adopt Spring Cloud Bus covered later |
| Secrets accidentally committed to the config repository | Sensitive values were stored in plain text rather than encrypted | Use encrypted properties or a dedicated secrets manager |

> **Note**
> 
> The config server itself becomes a critical dependency every other service relies on at startup so it deserves its own high availability planning.

---

## 12. Testing Performance & Security

### Testing

Verify a service receives the expected properties from the config server for its declared profile.

### Performance

Config lookups happen once at startup adding minimal ongoing runtime overhead.

### Security

Sensitive values in the config repository should always be encrypted rather than stored in plain text.

---

## 13. Best Practices

- Centralize configuration in one Git backed repository
- Encrypt sensitive values rather than storing them in plain text
- Plan for the config server's own high availability since every service depends on it
- Adopt a refresh mechanism for applying changes without restarts
- Keep application name and profile conventions consistent across every service

### Key Takeaway

1. Spring Cloud Config centralizes configuration in a Git backed repository
2. Each service pulls its own settings by application name and profile
3. A refresh endpoint can apply changes without a restart
4. The config server becomes a critical shared dependency deserving careful availability planning

