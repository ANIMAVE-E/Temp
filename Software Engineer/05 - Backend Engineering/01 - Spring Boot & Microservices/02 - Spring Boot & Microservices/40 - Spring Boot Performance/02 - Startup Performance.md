# Startup Performance

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-startup-performance

*Startup performance is how quickly a Spring Boot application goes from a cold process to a ready service.*

![The JVM launching then classes loading and beans initializing then the context refreshing into a ready application](../images/spring-boot-microservices-a-to-z-startup-performance/1788694665563-268444210.png)

---

## 1. What is Startup Performance?

Startup performance measures the time between launching the application and it being ready to serve traffic.

It includes JVM launch class loading component scanning autoconfiguration and every bean being created and wired.

The previous topic in this module covered performance in general terms.

Startup is often the very first place a team notices a performance problem because it happens on every restart.

A slow startup also directly delays rolling deployments and horizontal scaling events.

> 💡 **Definition**
> 
> Startup performance is the time a Spring Boot application takes to move from process launch to a fully ready state able to serve requests.

---

## 2. Why Startup Performance Matters

Modern deployments restart services constantly during rolling updates and autoscaling events.

A slow boot turns every deployment into a longer outage window and every scale up event into a delayed response to load.

### What Fast Startup Provides

- Faster rolling deployments with less downtime
- Quicker reaction to autoscaling triggers under load
- Shorter feedback loops for developers restarting locally
- Lower cold start cost in serverless or container based platforms

---

## 3. Analogy: An Airliner Pre-Flight Checklist

Getting a plane into the air takes far more than starting the engines.

> 💡 **Analogy**
> 
> A pilot works through a long checklist before a single passenger boards. Fuel gets loaded systems get tested and every instrument gets verified. A airline that trims unnecessary steps from that checklist gets planes into the air faster without skipping anything that actually matters for safety. A Spring Boot application goes through its own checklist during startup. Classes load beans get created and every autoconfiguration condition gets evaluated before the very first request can be served.

![A preflight checklist being verified before the engines start and the plane departs](../images/spring-boot-microservices-a-to-z-startup-performance/1788694666213-860274688.png)

---

## 4. Core Concepts

A few stages account for almost all of a typical Spring Boot startup time.

### 4.1 Class Loading

The JVM loads and verifies every class the application actually touches during startup.

### 4.2 Component Scanning

Spring scans the classpath for annotated components and builds a picture of what needs to be created.

### 4.3 Autoconfiguration

Spring Boot evaluates a long list of conditional autoconfiguration classes and activates only the ones that match the classpath and configuration.

### 4.4 Bean Creation

Every bean gets instantiated wired and initialized. The next topic in this module covers this stage in detail.

---

## 5. How It Works

A typical Spring Boot startup moves through the same broad stages every time.

1. The JVM launches and loads the application's main class
2. Spring Boot builds an ApplicationContext and prepares the environment
3. Component scanning discovers every candidate bean definition
4. Autoconfiguration classes evaluate their conditions and register matching beans
5. Every bean is created wired and initialized in dependency order
6. The context is refreshed and the embedded server starts accepting traffic

---

## 6. Architecture & Components

Several moving parts combine to determine total startup time.

- The JVM responsible for class loading and JIT warmup
- The Spring container responsible for the bean lifecycle
- Autoconfiguration classes contributed by every starter on the classpath
- The embedded web server such as Tomcat or Netty

| Stage | Typical Cost |
|---|---|
| JVM launch and class loading | Fixed cost tied to classpath size |
| Component scanning | Grows with the number of packages scanned |
| Autoconfiguration | Grows with the number of starters on the classpath |
| Bean creation | Grows with the number and complexity of beans |

---

## 7. Setup & Configuration

The Actuator startup endpoint reports exactly which steps took the longest during boot.

**yaml**

```yaml
management:
  endpoint:
    startup:
      access: unrestricted
spring:
  application:
    admin:
      enabled: true
```

Enabling this endpoint turns a vague sense of slow startup into a concrete ordered timeline.

---

## 8. Basic Implementation

Buffering the startup timeline is enabled through the application context itself before the run method executes.

**java**

```java
@SpringBootApplication
public class CatalogApplication {
    public static void main(String[] args) {
        SpringApplication app = new SpringApplication(CatalogApplication.class);
        app.setApplicationStartup(new BufferingApplicationStartup(2048));
        app.run(args);
    }
}
```

BufferingApplicationStartup records timing data for each startup step so it can later be inspected through the startup Actuator endpoint.

---

## 9. Advanced Concepts

Two techniques go beyond simple measurement and actually cut real startup time.

### 9.1 Lazy Initialization

Deferring bean creation until first use trims startup time. The next topic but one in this module covers this in full.

### 9.2 Class Data Sharing and AOT

Class Data Sharing reduces class loading cost by reusing a prebuilt archive across restarts. Spring Boot's ahead of time processing goes further by precomputing much of the autoconfiguration work at build time.

---

## 10. Practical / Real-World Usage

Picture a team whose container based deployment takes far too long to pass its readiness probe.

- The startup Actuator endpoint shows one autoconfiguration class dominating the timeline
- The team discovers an unused starter dependency pulling in that slow autoconfiguration
- Removing the unused dependency trims a meaningful chunk of startup time
- The remaining time is addressed with lazy initialization on rarely used beans

---

## 11. Error Handling & Troubleshooting

Startup slowness almost always traces back to one of a small handful of causes.

| Problem | Likely Cause | Fix |
|---|---|---|
| Startup takes far longer than expected | An unused starter is pulling in heavy autoconfiguration | Remove dependencies that are not actually needed |
| Startup time grows every sprint | New beans keep adding synchronous setup work | Profile with the startup endpoint after every noticeable regression |
| Readiness probes fail during rolling deploys | The application is not actually ready when the probe fires | Align probe timing with the real measured startup time |

> **Note**
> 
> Always measure startup with the Actuator startup endpoint before guessing which bean is slow.

---

## 12. Testing Performance & Security

### Testing

Track startup time in CI so a regression gets caught before it reaches production.

### Performance

Startup time compounds across every instance during a rolling deployment or a scale out event.

### Security

Restrict the startup Actuator endpoint in production since it can reveal internal package structure.

---

## 13. Best Practices

- Measure startup with the Actuator startup endpoint before making changes
- Remove unused starter dependencies that pull in unnecessary autoconfiguration
- Apply lazy initialization to beans that are rarely used on the request path
- Track startup time over time so regressions get caught early
- Consider Class Data Sharing or ahead of time processing for latency sensitive deployments

### Key Takeaway

1. Startup performance covers everything between process launch and a ready application
2. Class loading scanning autoconfiguration and bean creation each contribute real time
3. The startup Actuator endpoint turns guessing into a concrete measured timeline
4. Later topics in this module build directly on these startup fundamentals

