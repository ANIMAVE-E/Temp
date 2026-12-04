# Startup Hooks

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-startup-hooks

*A startup hook is any piece of code Spring Boot runs automatically right after the application context is ready but before the application starts serving real traffic.*

![Beans created and wired leading to context refreshed leading to the startup hook running leading to the application being ready for traffic](../images/spring-boot-microservices-a-to-z-startup-hooks/1788688112367-330161762.png)

---

## 1. What are Startup Hooks?

ApplicationContext Events covered just before this topic are one way to react to the container becoming ready.

Startup hooks describe the broader idea. They cover every mechanism Spring Boot gives you to run code exactly once right as the application comes up.

That includes listening for lifecycle events. It also includes two simpler more direct interfaces built specifically for this purpose.

The next two topics in this module are CommandLineRunner and ApplicationRunner. Those are the two concrete tools most developers reach for first.

> 💡 **Definition**
> 
> A startup hook is any code Spring Boot guarantees to run exactly once after every bean has been created and wired but before the application counts as fully up.

---

## 2. Why Startup Hooks Matter

Some work only makes sense once at boot time rather than lazily on the first request.

Without a proper startup hook that kind of work tends to get bolted onto a constructor or a @PostConstruct method somewhere. That often happens before all the beans it actually depends on are even ready.

### What Startup Hooks Provide

- A guaranteed point in time where the entire application is fully wired
- A natural place for one time setup like seeding data or validating configuration
- A way to fail fast at boot instead of failing later on a random incoming request
- A clear separation between application wiring and application startup behavior

---

## 3. Analogy: A Pilot's Pre-Flight Checklist

Think of a startup hook like the checklist a pilot runs through after boarding but before ever taxiing onto the runway.

> 💡 **Analogy**
> 
> A pilot never starts taxiing the moment they sit down in the cockpit. They run through a fixed checklist first. Fuel levels instruments and every system get confirmed as working correctly. Only once that checklist passes does the plane actually move. A startup hook plays the exact same role for an application. The application is fully built and every system already exists. It still runs one last checklist before anyone trusts it with real traffic.

![A pilot boarding a plane running a pre flight checklist and either taking off or delaying the flight based on the result](../images/spring-boot-microservices-a-to-z-startup-hooks/1788688113292-592301083.png)

---

## 4. Core Concepts

A few different mechanisms all count as startup hooks. Each one suits a slightly different need.

### 4.1 CommandLineRunner and ApplicationRunner

Two dedicated interfaces covered next. Spring Boot calls both automatically right after startup completes.

### 4.2 ContextRefreshedEvent Listeners

An event based alternative covered in the previous topic. It helps when the same logic might need to run more than once across a context's lifecycle.

### 4.3 @PostConstruct on Individual Beans

This runs at the level of a single bean right after its own dependencies are injected. That makes it earlier and narrower than a true application wide startup hook.

### 4.4 Execution Order

Multiple startup hooks can coexist in the same application. Their relative order can be controlled with @Order whenever that genuinely matters.

---

## 5. How It Works

Spring Boot's own startup sequence decides exactly where each kind of hook fits in.

1. The application starts and Spring Boot begins creating the ApplicationContext
2. Every bean is created and every dependency is injected while any @PostConstruct methods run along the way
3. The ApplicationContext is marked as fully refreshed and ContextRefreshedEvent listeners run
4. SpringApplication.run continues and invokes every CommandLineRunner and ApplicationRunner bean in the context
5. Once all of that completes without error the application counts as fully started and ready for traffic

![Context refreshed leading to one hook running at order one then another hook running at order two then the application being marked ready](../images/spring-boot-microservices-a-to-z-startup-hooks/1788688113990-278592767.png)

---

## 6. Architecture & Components

Startup hooks sit at the boundary between the container finishing its wiring and the application actually accepting work.

- The ApplicationContext which must be fully refreshed before any hook runs
- SpringApplication which is responsible for invoking CommandLineRunner and ApplicationRunner beans
- The event publishing mechanism which drives ContextRefreshedEvent listeners
- Individual beans using @PostConstruct for narrower bean scoped setup

| Mechanism | Scope | Runs Relative To Startup |
|---|---|---|
| @PostConstruct | Single bean | Right after that bean's own dependencies are injected |
| ContextRefreshedEvent | Whole application | Once the entire context is refreshed |
| CommandLineRunner / ApplicationRunner | Whole application | After the context is refreshed as the very last startup step |

---

## 7. Setup & Configuration

No special configuration flips startup hooks on. Declaring a bean of the right type is enough on its own.

**yaml**

```yaml
spring:
  main:
    banner-mode: off
```

There is no dedicated configuration property for startup hooks themselves. Ordering between multiple hooks lives in code through @Order rather than in application.yml.

---

## 8. Basic Implementation

A simple readiness check bean shows the general shape any startup hook implementation follows.

**java**

```java
@Component
@Order(1)
public class ConfigurationSanityCheck implements CommandLineRunner {

    private final AppProperties appProperties;

    public ConfigurationSanityCheck(AppProperties appProperties) {
        this.appProperties = appProperties;
    }

    @Override
    public void run(String... args) {
        if (appProperties.getApiKey() == null) {
            throw new IllegalStateException("Required API key is missing from configuration");
        }
    }
}
```

Throwing an exception here stops the application from starting at all. That is exactly the point when the goal is failing fast on bad configuration.

---

## 9. Advanced Concepts

Two considerations start to matter once an application has more than one startup hook.

### 9.1 Ordering Multiple Hooks

When several hooks exist @Order controls which one runs first. This matters whenever one hook's work depends on another having already completed such as a sanity check running before a cache warmer.

### 9.2 Blocking Startup vs Background Work

A startup hook runs synchronously and delays the application from being marked ready. Long running work is often better kicked off asynchronously from within the hook rather than blocking startup entirely.

---

## 10. Practical / Real-World Usage

A microservice that depends on a message broker being reachable is a typical case where a startup hook earns its place.

- The application finishes building every bean including its Kafka producer configuration
- A startup hook attempts a lightweight connectivity check against the configured broker
- An unreachable broker makes the hook throw an exception and the application refuses to start
- This surfaces a misconfigured broker address immediately in deployment logs instead of on the first real message

---

## 11. Error Handling & Troubleshooting

Most startup hook issues come down to timing or an unhandled exception stopping the application in a confusing way.

| Problem | Likely Cause | Fix |
|---|---|---|
| Application fails to start with no clear reason in the logs | An exception thrown inside a startup hook aborted the boot process | Check the full stack trace for the hook's class name and log a clear message before rethrowing |
| Two hooks run in the wrong relative order | No explicit ordering was declared between them | Add @Order annotations reflecting the actual dependency between the hooks |
| Startup takes far longer than expected | A hook is doing slow synchronous work such as a large data migration | Move genuinely slow work to a background task kicked off from the hook instead of blocking it |
| A hook runs before a dependency it needs is ready | The dependency is created lazily and was never actually resolved yet | Inject the dependency directly so its own creation is forced before the hook runs |

> **Note**
> 
> A failing startup hook counts as a feature rather than a bug. Letting the application refuse to start on bad configuration beats letting it start broken and fail confusingly on the first request.

---

## 12. Testing Performance & Security

### Testing

Test a startup hook directly by calling its run method in a unit test. Separately confirm with a @SpringBootTest that genuinely bad configuration actually prevents the context from loading.

### Performance

Every synchronous startup hook adds directly to how long the application takes to become ready. Keep them lean or move heavy work off the critical startup path entirely.

### Security

Avoid logging full configuration objects from a startup hook. That is an easy way for secrets to end up in application logs by accident.

---

## 13. Best Practices

- Reserve startup hooks for work that genuinely must happen once at boot before serving traffic
- Fail fast with a clear exception rather than letting bad configuration slip through silently
- Use @Order only when a real dependency exists between two hooks
- Move slow work to a background task instead of blocking the entire startup sequence
- Keep logging inside a hook free of sensitive configuration values

### Key Takeaway

1. A startup hook is any mechanism that runs code exactly once as an application boots
2. CommandLineRunner ApplicationRunner and ContextRefreshedEvent listeners are the main tools for it
3. Startup hooks are the right place for validation and setup that must happen before real traffic arrives
4. Keeping them fast and fail-fast keeps startup both quick and trustworthy

