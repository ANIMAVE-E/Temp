# Lazy Initialization

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-lazy-initialization-m40

*Lazy initialization delays creating a bean until something actually asks for it.*

![An application starting and only creating a bean once it is actually requested otherwise startup stays fast](../images/spring-boot-microservices-a-to-z-lazy-initialization-m40/1788694668029-75667491.png)

---

## 1. What is Lazy Initialization?

Lazy initialization is a mode where beans are created on first use instead of during application startup.

By default Spring Boot creates every singleton bean eagerly while the context is still refreshing.

Lazy initialization flips that default so bean creation is spread out over the life of the application instead.

The previous topic in this module walked through what actually happens during bean initialization.

Lazy initialization changes when that pipeline runs rather than what it does.

> 💡 **Definition**
> 
> Lazy initialization is a configuration that defers creating a bean until the first time it is actually needed instead of during startup.

---

## 2. Why Lazy Initialization Matters

Not every bean in a large application is needed the moment the application starts.

Deferring the ones that are not helps startup finish faster.

### What Lazy Initialization Provides

- A faster path to a ready application on every restart
- Reduced startup cost for rarely used beans
- A useful tool for local development where fast restarts matter
- A way to trim startup time without removing any functionality

---

## 3. Analogy: A Library That Fetches Books On Request

A library does not need every single book sitting out on a reading table before it opens its doors.

> 💡 **Analogy**
> 
> A library opens for the day with its doors unlocked and its front desk staffed. Most books stay on the shelves in the back until a visitor actually asks for one. Only then does a librarian go fetch that specific book. A Spring Boot application configured for lazy initialization behaves the same way. It becomes ready to accept requests quickly while many of its beans stay uncreated until the first request that actually needs them arrives.

![A library opening and only fetching a book once a visitor actually requests it](../images/spring-boot-microservices-a-to-z-lazy-initialization-m40/1788694668696-724699360.png)

---

## 4. Core Concepts

Lazy initialization can be applied globally or to a single bean.

### 4.1 Global Lazy Initialization

The property spring.main.lazy-initialization set to true switches every bean in the application to lazy mode at once.

### 4.2 Per Bean Lazy Initialization

The @Lazy annotation marks a single bean or a single injection point as lazy without touching the rest of the application.

### 4.3 First Use Trigger

A lazy bean is created the very first time it is injected somewhere or explicitly requested from the context.

### 4.4 Trade Offs

Faster startup shifts the creation cost onto the first request that actually needs the deferred bean.

---

## 5. How It Works

Enabling lazy mode changes when bean creation happens without changing the pipeline itself.

1. The application starts and the context begins refreshing
2. Beans marked lazy are registered as definitions but not yet instantiated
3. The context finishes refreshing and the application reports itself ready
4. The first piece of code that actually needs a lazy bean triggers its creation
5. That first request or call pays the cost of the full initialization pipeline
6. Every later request reuses the already created singleton instance

---

## 6. Architecture & Components

Lazy initialization sits entirely inside the existing bean lifecycle rather than adding a new mechanism.

- The spring.main.lazy-initialization property for a global switch
- The @Lazy annotation for a targeted per bean switch
- The BeanFactory which defers actual instantiation until first lookup
- Any code path that first injects or requests the lazy bean

| Aspect | Eager Bean | Lazy Bean |
|---|---|---|
| Creation timing | During context refresh | On first actual use |
| Startup impact | Adds to startup time | Removed from startup time |
| First request impact | None | Pays the creation cost once |

---

## 7. Setup & Configuration

Global lazy initialization is a single property in the application configuration.

**yaml**

```yaml
spring:
  main:
    lazy-initialization: true
```

This is often applied only in local development profiles to speed up restart cycles without touching production.

---

## 8. Basic Implementation

A rarely used bean can be marked lazy directly without changing global behavior.

**java**

```java
@Lazy
@Component
public class MonthlyReportGenerator {

    public MonthlyReportGenerator() {
        // heavy setup work that most requests never need
    }

    public Report generate() {
        return new Report();
    }
}
```

This bean is only constructed the first time something actually injects or looks it up. Every other request never pays that cost.

---

## 9. Advanced Concepts

Lazy initialization is a genuine trade off rather than a pure improvement.

### 9.1 Masking Startup Errors

A bean that would fail to construct properly might not reveal that failure until well after startup succeeds.

### 9.2 First Request Latency

The very first user to trigger a lazy bean absorbs its full construction cost as extra request latency.

---

## 10. Practical / Real-World Usage

Picture a local development team frustrated by a slow restart cycle during everyday feature work.

- The team enables spring.main.lazy-initialization only in the local profile
- Restart time drops noticeably since most beans no longer initialize up front
- The team keeps lazy initialization disabled in production to avoid surprise first request delays
- Startup errors in production still surface immediately rather than being deferred

---

## 11. Error Handling & Troubleshooting

Lazy initialization issues usually show up as delayed errors or unexpected first request latency.

| Problem | Likely Cause | Fix |
|---|---|---|
| A configuration error only appears after startup succeeded | A lazy bean with a bad configuration was never actually constructed at boot | Test lazy beans explicitly or disable lazy mode before deploying |
| The first request to an endpoint is unusually slow | The endpoint triggered a lazy bean's first construction | Warm up known heavy lazy beans deliberately after startup if needed |
| Lazy mode makes a health check falsely pass | The health check never touches the lazy dependency it should verify | Ensure health checks exercise the real dependency chain |

> **Note**
> 
> Lazy initialization trades a faster startup for a small risk of hiding real problems until later.

---

## 12. Testing Performance & Security

### Testing

Test lazy beans by explicitly requesting them in an integration test to confirm they still construct correctly.

### Performance

Lazy initialization improves startup time but can add latency to whichever request triggers a given bean first.

### Security

A lazy security related bean should still be verified at startup rather than deferred silently.

---

## 13. Best Practices

- Use lazy initialization for local development where fast restarts matter most
- Be cautious enabling it broadly in production without measuring first request impact
- Never defer beans responsible for critical startup validation
- Warm up known expensive lazy beans deliberately when needed
- Measure both startup time and first request latency before and after enabling it

### Key Takeaway

1. Lazy initialization defers bean creation until first actual use
2. It can be applied globally or to a single bean with @Lazy
3. Faster startup comes at the cost of extra latency on the first real use
4. It pairs naturally with the bean initialization pipeline covered earlier in this module

