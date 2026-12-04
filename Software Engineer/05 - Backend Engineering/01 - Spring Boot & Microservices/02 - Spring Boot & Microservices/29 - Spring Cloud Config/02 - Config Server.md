# Config Server

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-config-server

*Config Server is the standalone application serving centralized configuration and it exposes settings over HTTP to any requesting client instead of every service reading files from its own local disk.*

![Why centralized configuration covered the general motivation while config server is the standalone application serving that configuration since it exposes settings over http to any requesting client](../images/spring-boot-microservices-a-to-z-config-server/1788241324992-975040101.png)

---

## 1. What is Config Server?

The EnableConfigServer annotation activates this role.

It reads settings from a configured backing repository.

It serves those settings through a REST api keyed by service and profile.

> 💡 **Definition**
> 
> Config Server is a dedicated Spring Boot application annotated with EnableConfigServer that reads settings from a backing repository and serves them over a REST api keyed by application name and profile.

---

## 2. Why Config Server Matters

Running one standalone Config Server instance creates a single point of failure every other service depends on.

Running Config Server as a scaled cluster instead removes that single point of failure for startup dependent services.

### What Config Server Provides

- A single well defined place every service pulls settings from
- A REST api that any config client can query directly
- Support for multiple backing repository types including git
- Clustering support for production grade availability

---

## 3. Analogy: A Library Circulation Desk

Picture a library circulation desk handing out requested books where patrons ask for a book by title rather than browsing the stacks themselves and the desk fetches exactly what was requested from organized shelves.

> 💡 **Analogy**
> 
> A library circulation desk handing out requested books has patrons ask for a book by title rather than browsing the stacks themselves. The desk fetches exactly what was requested from organized shelves without the patron needing to know the layout. Config Server hands out settings that same requested way.

![A library circulation desk handing out requested books where patrons ask for a book by title rather than browsing the stacks themselves and the desk fetches exactly what was requested from organized shelves](../images/spring-boot-microservices-a-to-z-config-server/1788241325590-123343565.png)

---

## 4. Core Concepts

A few core ideas define exactly how Config Server behaves.

### 4.1 The Activation Annotation

The EnableConfigServer annotation activates this role.

### 4.2 The Backing Repository

It reads settings from a configured backing repository.

### 4.3 The Rest Api

It serves those settings through a REST api keyed by service and profile.

![Core config server ideas including the enable config server annotation activates this role it reads settings from a configured backing repository and it serves those settings through a rest api keyed by service and profile](../images/spring-boot-microservices-a-to-z-config-server/1788241326173-200705747.png)

---

## 5. How It Works

A single request identifies exactly which settings a service should receive.

1. A service requests its configuration from the Config Server
2. The server looks up the requested application name and profile
3. It reads the matching settings from the backing repository
4. It returns those settings as a structured JSON response

![Service requesting its configuration from the config server the server looking up the requested application name and profile it reading the matching settings from the backing repository and it returning those settings as a structured json response](../images/spring-boot-microservices-a-to-z-config-server/1788241326789-365369015.png)

---

## 6. Architecture & Components

Config Server is itself a Spring Boot application built from a small set of moving parts.

- The Config Server starter dependency enabling server behavior
- The EnableConfigServer annotation on the main application class
- A backing repository configuration such as a git url
- A REST endpoint pattern exposing settings by application and profile

| Deployment Style | Tradeoff |
|---|---|
| Running one standalone Config Server instance | Creates a single point of failure every other service depends on |
| Running Config Server as a scaled cluster instead | Removes that single point of failure for startup dependent services |

---

## 7. Setup & Configuration

The server starter dependency is the first step toward a working Config Server application.

**gradle**

```gradle
dependencies {
    implementation 'org.springframework.cloud:spring-cloud-config-server'
}
```

This exact dependency provides everything needed once the activation annotation is added to the main class.

---

## 8. Basic Implementation

A single annotation on the main application class activates the server behavior.

**java**

```java
@SpringBootApplication
@EnableConfigServer
public class ConfigServerApplication {
    public static void main(String[] args) {
        SpringApplication.run(ConfigServerApplication.class, args);
    }
}
```

This exact class is a complete standalone Config Server ready to serve settings once it starts and a backing repository is configured.

---

## 9. Advanced Concepts

Choosing a standalone server versus a scaled cluster dramatically affects production resilience.

### 9.1 Standalone Server

Running one standalone Config Server instance creates a single point of failure every other service depends on.

### 9.2 Scaled Cluster

Running Config Server as a scaled cluster instead removes that single point of failure for startup dependent services.

![Running one standalone config server instance creating a single point of failure every other service depends on compared to running config server as a scaled cluster instead removing that single point of failure for startup dependent services](../images/spring-boot-microservices-a-to-z-config-server/1788241327405-871056281.png)

---

## 10. Practical / Real-World Usage

Twenty services starting up during a rolling deployment show exactly how Config Server serves every request correctly.

- Twenty services start up during a rolling deployment
- Each one requests its own settings from the same Config Server
- Every service receives exactly the settings its name and profile match
- No settings were ever copied or hardcoded into any service package

![Twenty services starting up during a rolling deployment with each one requesting its own settings from the same config server so every service receives exactly the settings its name and profile match](../images/spring-boot-microservices-a-to-z-config-server/1788241327989-145804483.png)

---

## 11. Error Handling & Troubleshooting

Most Config Server issues trace back to a backing repository that cannot be reached or a mismatched application name.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service cannot fetch its settings at startup | The Config Server is unreachable or the backing repository is misconfigured | Verify network connectivity and the backing repository configuration |
| A service receives the wrong settings | The application name or profile does not match what was requested | Confirm the service's application name and active profile match the repository structure |
| Config Server itself becomes unavailable | Only a single instance was deployed | Run Config Server as a scaled cluster for redundancy |
| Settings changes never appear on the server | The backing repository was never updated | Verify changes were committed and pushed to the backing repository |

> **Note**
> 
> Config Server only stays reliable when it is deployed with real redundancy since every dependent service can fail to start if it becomes unreachable.

---

## 12. Testing Performance & Security

### Testing

Verify a request for a specific application name and profile returns exactly the expected settings.

### Performance

Config Server requests happen at startup so its performance mainly affects deployment speed rather than steady state traffic.

### Security

Access to Config Server should stay restricted to the internal network since it can expose sensitive settings.

---

## 13. Best Practices

- Run Config Server as a redundant cluster in production
- Restrict Config Server access to trusted internal services
- Keep the backing repository well organized by application and profile
- Monitor Config Server availability since services depend on it at startup
- Test settings retrieval for every application and profile combination

### Key Takeaway

1. Config Server is the standalone application that hosts and serves shared configuration
2. It exposes settings over REST keyed by application name and profile
3. Running it as a redundant cluster removes it as a single point of failure
4. It pairs directly with the config client every consuming service embeds

