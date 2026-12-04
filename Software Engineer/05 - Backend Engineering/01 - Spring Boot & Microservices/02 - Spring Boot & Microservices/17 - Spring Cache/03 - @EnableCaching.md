# @EnableCaching

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-enablecaching

*EnableCaching is the single annotation that turns on Spring's entire caching infrastructure without it every other cache annotation covered in this module simply does nothing.*

![An application starting up with the EnableCaching annotation detected wiring the caching infrastructure application wide](../images/spring-boot-microservices-a-to-z-enablecaching/1788105602919-580214165.png)

---

## 1. What is @EnableCaching?

EnableCaching is the annotation that activates Spring's cache abstraction across the entire application.

It was briefly introduced in the setup section of the previous topic and this topic explores it in full depth.

Without this annotation the abstraction remains dormant and every annotation covered later in this module such as the caching methods themselves has no effect.

It is typically placed once on a configuration class or directly on the main Spring Boot application class.

> 💡 **Definition**
> 
> EnableCaching is the annotation that activates Spring's caching infrastructure application wide making every other cache annotation covered in this module functional.

---

## 2. Why @EnableCaching Matters

Caching infrastructure is not free to run continuously so Spring requires an explicit opt in rather than enabling it by default.

This one annotation is the single point that turns that infrastructure on for the whole application.

### What @EnableCaching Provides

- A single explicit switch that activates caching for the entire application
- The prerequisite every other cache annotation in this module depends on
- Control over the underlying interception mode used to apply caching
- A clear opt in step avoiding unnecessary overhead when caching is not needed

---

## 3. Analogy: A Master Breaker Panel

Think of EnableCaching like the master breaker in an electrical panel that must be turned on first before any individual room light switch can do anything.

> 💡 **Analogy**
> 
> Flipping an individual room light switch does nothing if the master breaker is off. Once the master breaker is on every individual switch works exactly as expected. EnableCaching plays that exact same master switch role for every cache annotation covered in this module.

![An electrical breaker panel with the master breaker turned on first making individual room light switches usable](../images/spring-boot-microservices-a-to-z-enablecaching/1788105603516-527263292.png)

---

## 4. Core Concepts

A few core ideas define exactly how EnableCaching behaves.

### 4.1 One Time Application Wide Switch

EnableCaching is typically applied once and its effect spans the entire application context.

### 4.2 Placed On A Configuration Class

It is commonly placed on the main Spring Boot application class or a dedicated configuration class.

### 4.3 Prerequisite For Every Other Cache Annotation

Every cache annotation covered later in this module depends entirely on this one being present first.

![Core EnableCaching ideas including one time application wide switch placed on a configuration class and prerequisite for every other cache annotation](../images/spring-boot-microservices-a-to-z-enablecaching/1788105604101-638271414.png)

---

## 5. How It Works

Under the hood EnableCaching triggers Spring to build the proxy infrastructure needed to intercept annotated methods.

1. The annotation is detected during application startup
2. Proxy infrastructure is created around beans containing cache annotated methods
3. Cache annotated methods become intercepted transparently
4. Every other cache annotation covered later in this module can now take effect

![The EnableCaching annotation detected at startup creating proxy infrastructure that intercepts cache annotated methods](../images/spring-boot-microservices-a-to-z-enablecaching/1788105604742-488852185.png)

---

## 6. Architecture & Components

EnableCaching sits at the very foundation of every remaining topic in this module.

- The CacheManager supplying the actual storage behind the interception
- Proxy based AOP infrastructure that Spring builds when this annotation is present
- Every method level cache annotation covered in the following topics
- The mode attribute controlling whether proxy based or AspectJ based interception is used

| State | Effect |
|---|---|
| Without EnableCaching | Every other cache annotation has no effect |
| With EnableCaching | Cache annotated methods are intercepted and cached normally |

---

## 7. Setup & Configuration

The annotation is placed once directly on the main application class.

**java**

```java
@SpringBootApplication
@EnableCaching
public class Application { public static void main(String[] args) { SpringApplication.run(Application.class, args); }
}
```

This single line is all that is required to activate caching infrastructure for the entire application.

---

## 8. Basic Implementation

A dedicated configuration class is an equally valid place to put the annotation instead of the main class.

**java**

```java
@Configuration
@EnableCaching
public class CachingConfig {
}
```

Placing it on a dedicated configuration class keeps caching concerns separate from the main application bootstrap class.

---

## 9. Advanced Concepts

The default interception mode has an important limitation worth understanding.

### 9.1 Default Proxy Based Mode

By default EnableCaching uses proxy based interception which only intercepts calls arriving from outside the bean itself.

### 9.2 AspectJ Mode For Internal Calls

An AspectJ based mode is available as an alternative that also intercepts internal self invocation which the default proxy mode misses entirely.

![The default proxy based mode only intercepting external calls compared to AspectJ mode also intercepting internal self invocation](../images/spring-boot-microservices-a-to-z-enablecaching/1788105605337-102852436.png)

---

## 10. Practical / Real-World Usage

A new Spring Boot application shows exactly why this annotation always comes first.

- A new Spring Boot application is created for a product catalog service
- EnableCaching is added to the main configuration class immediately
- The cacheable annotation covered in the next topic can now be applied to methods
- Without this first step every cacheable annotation would silently do nothing

![A new Spring Boot application with EnableCaching added to the main configuration class making cacheable annotations take effect](../images/spring-boot-microservices-a-to-z-enablecaching/1788105605918-386156919.png)

---

## 11. Error Handling & Troubleshooting

Most EnableCaching related problems come from it simply being missing or misplaced.

| Problem | Likely Cause | Fix |
|---|---|---|
| Cache annotations appear to do nothing at all | EnableCaching was never added anywhere in the application | Add the annotation as shown in the setup section |
| Caching works for external calls but not internal ones | The default proxy mode does not intercept self invocation | Switch to AspectJ mode as covered in the advanced section |
| The annotation seems to have no effect after adding it | It was placed on a class that is not scanned as configuration | Place it on the main application class or a proper configuration class |
| Multiple conflicting cache configurations appear | EnableCaching was accidentally declared more than once with different settings | Declare it exactly once for the entire application |

> **Note**
> 
> EnableCaching must be present before any other cache annotation in this module can do anything at all. It is always the first step.

---

## 12. Testing Performance & Security

### Testing

Verify that a cache annotated method is intercepted only after EnableCaching is present in the test context.

### Performance

Enabling caching infrastructure itself adds negligible startup overhead with the real performance impact coming from the caching behavior it enables.

### Security

This annotation itself carries no direct security concern though it enables the caching behavior whose security implications are covered throughout this module.

---

## 13. Best Practices

- Add EnableCaching exactly once for the entire application
- Place it on the main application class or a dedicated configuration class
- Use the default proxy mode unless internal self invocation needs interception
- Confirm it is present before troubleshooting any other cache annotation
- Keep it as the very first step whenever introducing caching to a new service

### Key Takeaway

1. EnableCaching activates Spring's caching infrastructure application wide
2. Every other cache annotation covered in this module depends on it being present
3. It is typically placed once on the main class or a configuration class
4. The default proxy mode has a known limitation around internal self invocation

