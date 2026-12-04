# Cache Manager

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-cache-manager

*CacheManager is the central interface every cache annotation covered so far ultimately delegates to and it is what decides which provider stores the data.*

![Every cache annotation delegating to the CacheManager as the central SPI with the actual provider handling the real storage](../images/spring-boot-microservices-a-to-z-cache-manager/1788106266743-55107155.png)

---

## 1. What is a CacheManager?

CacheManager is the interface every cache annotation covered earlier in this module ultimately relies on to store and retrieve data.

It was briefly introduced back in the cache abstraction topic and this topic explores it in full depth.

Different concrete implementations back this same interface such as simple in memory caching Caffeine and Redis covered in the following topics.

Spring Boot automatically configures one based on what caching library it finds on the classpath unless a developer defines a custom bean explicitly.

> 💡 **Definition**
> 
> CacheManager is the central interface every cache annotation delegates to responsible for managing the actual named caches and their underlying storage.

---

## 2. Why CacheManager Matters

Every cache name referenced by Cacheable CachePut and CacheEvict has to resolve to somewhere real.

CacheManager is that single resolution point making the entire annotation based system function.

### What CacheManager Provides

- A single central point every cache annotation ultimately relies on
- Management of multiple distinct named caches within one application
- Automatic configuration based on whichever caching library is present
- The foundation the following provider specific topics build directly on

---

## 3. Analogy: A Hotel Central Reservation System

Think of CacheManager like a hotel's central reservation system that every front desk clerk checks into with each named cache representing a different wing of rooms managed by that same central system.

> 💡 **Analogy**
> 
> Different front desk clerks handle different guests but they all rely on the same central reservation system to know which room is which. CacheManager plays that exact same central role letting every cache annotation covered earlier rely on one consistent source of truth.

![Hotel front desk clerks relying on a central reservation system managing two different wings of rooms](../images/spring-boot-microservices-a-to-z-cache-manager/1788106267313-188413421.png)

---

## 4. Core Concepts

A few core ideas define exactly how CacheManager fits into a Spring Boot application.

### 4.1 Central Interface

CacheManager is the one interface every concrete caching provider implements consistently.

### 4.2 Auto Configured By Default

Spring Boot automatically configures a suitable CacheManager based on the caching library detected on the classpath.

### 4.3 Multiple Named Caches

A single CacheManager manages many distinct named caches such as products and sessions within the same application.

![Core CacheManager ideas including central interface auto configured by default and multiple named caches managed inside it](../images/spring-boot-microservices-a-to-z-cache-manager/1788106267906-13659148.png)

---

## 5. How It Works

A cache annotation asks the CacheManager for a named cache whenever it needs to read or write.

1. A cache annotation needs access to a specific named cache
2. It asks the CacheManager for that cache by name
3. An existing cache is returned directly if it was already created
4. A new cache is created automatically if that name had not been used yet

![A cache annotation asking the CacheManager for a named cache with an existing cache returned or a new one created if missing](../images/spring-boot-microservices-a-to-z-cache-manager/1788106268518-636905499.png)

---

## 6. Architecture & Components

CacheManager sits at the very center of everything covered so far in this module.

- EnableCaching as the required prerequisite
- Every annotation relying on this interface to store data
- In memory caching Caffeine and Redis covered in the following topics as concrete implementations
- Cache specific configuration for tuning settings like expiration on a per cache basis

| Implementation | Typical Fit |
|---|---|
| ConcurrentMapCacheManager | Simple local development |
| CaffeineCacheManager | Production grade single instance caching |
| RedisCacheManager | Distributed caching across multiple instances |

---

## 7. Setup & Configuration

A custom CacheManager bean overrides whatever Spring Boot would otherwise auto configure.

**java**

```java
@Bean
public CacheManager cacheManager() { return new ConcurrentMapCacheManager("products", "sessions");
}
```

This explicitly registers a CacheManager with two named caches ready for use by any annotation.

---

## 8. Basic Implementation

Multiple features naturally share the same CacheManager while using distinct named caches.

**java**

```java
@Cacheable("products")
public Product findProduct(Long id) {... } @Cacheable("sessions")
public UserSession findSession(String token) {... }
```

Both methods rely on the exact same CacheManager underneath while keeping their entries fully separate through distinct cache names.

---

## 9. Advanced Concepts

Spring Boot's auto configuration relies entirely on classpath detection to choose a sensible default.

### 9.1 Classpath Based Detection

Spring Boot scans the classpath at startup looking for a recognized caching provider library.

### 9.2 Automatic Selection

Whichever matching provider library is found determines exactly which CacheManager implementation gets auto configured without any explicit bean needed.

![Spring Boot scanning the classpath at startup finding a matching provider library and auto configuring that specific CacheManager](../images/spring-boot-microservices-a-to-z-cache-manager/1788106269107-133280338.png)

---

## 10. Practical / Real-World Usage

Two unrelated features sharing one CacheManager shows exactly how named caches keep things organized.

- A product catalog feature and a user session feature both need caching
- Both rely on the exact same CacheManager configured for the application
- The product catalog uses a products named cache
- The session feature uses a completely separate sessions named cache

![Two different features both relying on the same CacheManager with a products named cache and a separate sessions named cache](../images/spring-boot-microservices-a-to-z-cache-manager/1788106269673-997441589.png)

---

## 11. Error Handling & Troubleshooting

Most CacheManager related problems come from missing dependencies or unintended default selection.

| Problem | Likely Cause | Fix |
|---|---|---|
| No CacheManager bean found at startup | No caching library was present on the classpath and none was defined manually | Add a caching dependency or define a CacheManager bean explicitly |
| An unexpected simple provider was auto configured | No specific provider dependency was added so Spring Boot fell back to a basic default | Add the intended provider dependency to guide auto configuration |
| A named cache never seems to exist | The name used in an annotation does not match the configured cache names | Verify the cache name matches exactly across annotations and configuration |
| Different environments behave inconsistently | Different CacheManager implementations were auto configured per environment | Define an explicit CacheManager bean to guarantee consistency |

> **Note**
> 
> Relying purely on auto configuration is convenient but can lead to a different provider being selected across different environments. Define an explicit bean when consistency matters.

---

## 12. Testing Performance & Security

### Testing

Verify a test context resolves the expected CacheManager implementation especially when a custom bean is defined.

### Performance

The CacheManager itself adds negligible overhead with actual performance characteristics coming entirely from the concrete provider it delegates to.

### Security

A CacheManager backed by a shared external store such as Redis covered later in this module needs its own access control considered separately.

---

## 13. Best Practices

- Define an explicit CacheManager bean when consistency across environments matters
- Use distinct meaningful names for each logically separate cache
- Choose a provider dependency deliberately rather than relying purely on auto configuration
- Keep cache names consistent across every annotation referencing the same data
- Consider access control separately for any provider backed by a shared external store

### Key Takeaway

1. CacheManager is the central interface every cache annotation ultimately relies on
2. Spring Boot auto configures one based on classpath detection by default
3. A single CacheManager can manage many distinct named caches
4. It is the foundation the provider specific topics covered next build directly on

