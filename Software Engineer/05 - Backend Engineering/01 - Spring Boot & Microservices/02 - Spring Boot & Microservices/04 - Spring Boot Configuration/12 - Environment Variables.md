# Environment Variables

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-environment-variables-m4

*Custom properties in the previous topic lived inside a file shipped with the application. Environment variables move that same idea outside the application entirely letting whoever runs the jar supply values without touching a single file inside it.*

![An operating system environment variable flowing through the Environment into a resolved property value](../images/spring-boot-microservices-a-to-z-environment-variables-m4/1787206198471-969570643.png)

---

## 1. What are Environment Variables?

Environment variables are key value pairs set at the operating system or container level before a Java process even starts. Spring Boot reads them automatically as one more layer in the property source stack covered earlier in this module.

Nothing about an environment variable lives inside the deployed jar itself. It exists purely in the process environment the jar happens to run inside which is exactly what makes it so useful for anything that changes between deployments.

> 💡 **Definition**
> 
> An environment variable is a key value pair set outside the application at the operating system or container level that Spring Boot automatically reads as one of its layered property sources using a relaxed naming convention.

---

## 2. Why Do We Need Environment Variables?

A properties file bundled inside a jar is the same for every environment that jar runs in unless that file is edited and the jar rebuilt. Environment variables break that constraint completely.

### 2.1 What They Solve

- The exact same jar runs in development staging and production with different values in each
- Container platforms like Docker and Kubernetes already have a first class way to inject them
- No file inside the jar needs editing or rebuilding to change a value between environments
- A value can be swapped at deploy time without redeploying application code

### 2.2 Why Containers Favour This Approach

Every container orchestration platform already has a built in mechanism for injecting environment variables into a running container which makes this the path of least resistance for anything running inside Docker or Kubernetes.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Shipping Label Attached From Outside**
> 
> A shipping label carries the destination address printed right on the outside of a sealed box. Nobody needs to open the box to know where it is headed. An environment variable works the same way. It attaches configuration to a running process from the outside without ever needing to open up the jar and change anything packed inside it.

![A shipping label attached from outside a box that never gets opened mirroring an environment variable configuring a process from outside](../images/spring-boot-microservices-a-to-z-environment-variables-m4/1787206198816-825989141.png)

---

## 4. Core Concepts

### 4.1 Naming Convention

Environment variables conventionally use uppercase letters with underscores since most shells do not support dots or hyphens cleanly. Spring Boot's relaxed binding covered earlier in this module maps that shape back onto the standard dotted property key automatically.

| Environment Variable | Resolves To Property |
|---|---|
| SERVER_PORT | server.port |
| SPRING_DATASOURCE_URL | spring.datasource.url |
| APP_MAX_RETRIES | app.max-retries |
| APP_FEATURE_ENABLED | app.feature.enabled |

### 4.2 Precedence

Environment variables rank above application.properties and application.yml in the layered precedence order which means one can override a value baked into either file without touching that file at all.

![SERVER_PORT resolving through relaxed binding into server.port](../images/spring-boot-microservices-a-to-z-environment-variables-m4/1787206198870-862972852.png)

---

## 5. How It Works

1. A container or shell sets an environment variable before the Java process starts
2. SystemEnvironmentPropertySource reads every available environment variable at startup
3. Relaxed binding converts each variable name back into its dotted property key form
4. The resolved value becomes available through Value or ConfigurationProperties like any other property

![A container starting with an environment variable injected which the application then reads and resolves](../images/spring-boot-microservices-a-to-z-environment-variables-m4/1787206198926-217797306.png)

---

## 6. Architecture & Components

SystemEnvironmentPropertySource is the concrete PropertySource implementation responsible for exposing operating system environment variables into the same layered Environment abstraction every other property source feeds into.

It sits at a specific rank in that layered stack which is exactly why environment variables can override a properties file value but still lose to a command line argument passed at startup.

![SystemEnvironmentPropertySource alongside file properties and command line arguments all feeding into one layered Environment](../images/spring-boot-microservices-a-to-z-environment-variables-m4/1787206198978-49630511.png)

---

## 7. Setup & Configuration

**bash**

```bash
export SERVER_PORT=9090
export APP_FEATURE_ENABLED=true
java -jar app.jar
```

---

## 8. Basic Implementation

**java**

```java
@Component
public class FeatureFlags { @Value("${app.feature.enabled:false}") private boolean featureEnabled; public boolean isFeatureEnabled() { return featureEnabled; }
}
```

Setting APP_FEATURE_ENABLED to true before starting the jar flips featureEnabled to true with no change to this code at all since the same field also reads app.feature.enabled from any properties file.

---

## 9. Advanced Concepts

### 9.1 Case Sensitivity Across Operating Systems

Linux treats environment variable names as case sensitive while Windows does not. Sticking to uppercase with underscores avoids ever running into that inconsistency across environments.

### 9.2 Lists Through Environment Variables

A list property can be supplied through indexed variable names since shells cannot express YAML style list syntax directly.

**bash**

```bash
export APP_ALLOWED_ORIGINS_0=https://example.com
export APP_ALLOWED_ORIGINS_1=https://admin.example.com
```

---

## 10. Practical / Real-World Usage

![A Kubernetes ConfigMap injecting environment variables letting the same jar run with different values per cluster](../images/spring-boot-microservices-a-to-z-environment-variables-m4/1787206199034-414240517.png)

- Kubernetes ConfigMaps and Secrets inject values as environment variables into a pod
- Docker Compose sets environment variables per service in a compose file
- CI pipelines set environment variables per stage without ever touching application code
- Cloud platforms like AWS and Azure expose their own configuration through environment variables set on the running instance

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| Value not picked up at all | The variable was set after the process already started rather than before |
| Works locally but not in the container | The variable was exported in a shell but never passed into the container definition |
| Wrong value used despite setting the variable | A higher priority source such as a command line argument is overriding it |
| Boolean or number parses incorrectly | The variable value has surrounding whitespace or quotes the shell did not strip |

> **Debugging Tip**
> 
> Print or check the resolved value through the Environment interface directly at startup rather than guessing. This confirms exactly which source won without needing to trace through every layer by hand.

---

## 12. Testing Performance & Security

### 12.1 Testing

Tests can set environment variables through the test runner or CI configuration before the ApplicationContext ever starts which keeps test specific overrides completely separate from real deployment values.

### 12.2 Performance

Reading environment variables costs nothing measurable since they are captured once during Environment setup at startup rather than read repeatedly during the request lifecycle.

### 12.3 Security

Environment variables are visible to anything able to inspect a running process which makes them a step better than a plaintext file but still not the right home for highly sensitive values. The next topic covers the proper handling for exactly that case.

---

## 13. Best Practices

- Use uppercase with underscores consistently to avoid any cross platform casing surprises
- Rely on environment variables for anything that changes per deployment rather than editing a bundled file
- Always give a Value placeholder a sensible default so a missing variable fails safely rather than silently
- Keep sensitive values out of plain environment variables and follow the dedicated secrets approach instead

### Key Takeaway

1. Environment variables configure an application from outside the jar entirely
2. Relaxed binding maps an uppercase underscore name back onto the standard dotted property key
3. They rank above properties files but below command line arguments in precedence
4. Container platforms like Docker and Kubernetes already provide a native way to inject them

