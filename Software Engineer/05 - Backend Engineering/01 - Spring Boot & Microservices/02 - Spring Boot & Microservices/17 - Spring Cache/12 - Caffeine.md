# Caffeine

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-caffeine

*Caffeine is a high performance in memory caching library that solves the unbounded growth risk already flagged for a basic in memory cache with proper size limits and expiration.*

![Basic in memory cache limits addressed by Caffeine added as a full featured library producing a bounded and well controlled cache](../images/spring-boot-microservices-a-to-z-caffeine/1788106446791-802189569.png)

---

## 1. What is Caffeine?

Caffeine is a full featured in memory caching library for Java that directly addresses the unbounded growth risk already flagged in the previous topic.

It integrates with Spring's cache abstraction through a dedicated CaffeineCacheManager implementation.

Caffeine supports maximum size limits and expiration policies making it dramatically safer for production use than the basic in memory cache.

It still runs entirely inside a single JVM which distinguishes it from Redis covered later in this module for distributed caching.

> 💡 **Definition**
> 
> Caffeine is a high performance in memory caching library that adds proper size bounds and expiration policies on top of the basic in memory idea.

---

## 2. Why Caffeine Matters

A basic in memory cache has no protection against unbounded growth which becomes a real risk under production traffic.

Caffeine solves this properly while still preserving the same fast in process access as its core advantage.

### What Caffeine Provides

- A configurable maximum size that bounds memory usage predictably
- Expiration policies controlling exactly how long an entry stays fresh
- A high hit rate eviction algorithm that keeps useful entries
- The same fast in process access for a basic in memory cache

---

## 3. Analogy: A Smart Personal Assistant

Think of Caffeine like upgrading from remembering things purely in your own head to a smart personal assistant who takes notes for you and automatically discards old ones once the notebook gets full while still keeping everything private and unshared.

> 💡 **Analogy**
> 
> Remembering everything in your own head works until you simply run out of room to hold it all. A smart personal assistant takes notes reliably and discards old ones automatically once full while the notebook still stays entirely private. Caffeine plays that exact same smarter but still single owner role.

![A busy professional with a smart personal assistant taking notes and automatically discarding old ones while the notebook stays private](../images/spring-boot-microservices-a-to-z-caffeine/1788106447405-915577397.png)

---

## 4. Core Concepts

A few core ideas define what makes Caffeine production ready.

### 4.1 Maximum Size Eviction

A configured maximum size bounds the cache preventing the unbounded growth already flagged as a risk earlier.

### 4.2 Expiration Policies

Expiration after write or after access controls how long an entry stays fresh which the dedicated TTL topic right after this one explores in full.

### 4.3 High Hit Rate Algorithm

Caffeine uses a sophisticated eviction algorithm designed to keep valuable entries rather than evicting arbitrarily.

![Core Caffeine ideas including maximum size eviction expiration policies and a high hit rate eviction algorithm](../images/spring-boot-microservices-a-to-z-caffeine/1788106447988-780521736.png)

---

## 5. How It Works

When a full cache receives a new entry Caffeine decides intelligently what to remove.

1. A new entry is added to a cache that has already reached its configured limit
2. The least valuable existing entry is identified using Caffeine's eviction algorithm
3. That entry is evicted to make room
4. The new entry is stored in its place

![A new entry added to a full cache with the least valuable existing entry identified evicted and the new entry stored in its place](../images/spring-boot-microservices-a-to-z-caffeine/1788106448606-20082373.png)

---

## 6. Architecture & Components

Caffeine integrates directly with the CacheManager as a drop in replacement for a basic in memory cache.

- CaffeineCacheManager's replacement for a basic implementation
- Maximum size configuration bounding memory usage predictably
- Expiration policies covered fully in the dedicated TTL topic next
- Redis covered later in this module as the distributed alternative once single JVM caching is not enough

| Property | Basic In-Memory Cache | Caffeine |
|---|---|---|
| Size control | None by default | Configurable maximum size |
| Expiration | None by default | Configurable expiration policies |
| Eviction quality | None | High hit rate algorithm |

---

## 7. Setup & Configuration

A CaffeineCacheManager bean configures a bounded cache with a specific maximum size.

**java**

```java
@Bean
public CacheManager cacheManager() { CaffeineCacheManager manager = new CaffeineCacheManager("products"); manager.setCaffeine(Caffeine.newBuilder().maximumSize(1000)); return manager;
}
```

This bounds the products cache to a maximum of one thousand entries automatically evicting the least valuable ones once that limit is reached.

---

## 8. Basic Implementation

The exact same cache annotations work unchanged with Caffeine underneath.

**java**

```java
@Cacheable("products")
public Product findById(Long id) { return productRepository.findById(id).orElseThrow();
}
```

This method behaves identically to every earlier example in this module while now benefiting from Caffeine's proper size bounds and eviction underneath.

---

## 9. Advanced Concepts

Caffeine's core limitation remains the same single JVM boundary for a basic in memory cache.

### 9.1 Still A Single JVM Boundary

Despite its improvements Caffeine still lives entirely within one JVM process just like the basic in memory cache.

### 9.2 When Redis Becomes Necessary

Once multiple service instances need a shared and consistent cache Redis covered later in this module becomes the appropriate choice instead.

![Caffeine still bound to a single JVM process not shared across multiple service instances with Redis needed for distributed consistency](../images/spring-boot-microservices-a-to-z-caffeine/1788106449222-492997377.png)

---

## 10. Practical / Real-World Usage

A product catalog service under real traffic shows Caffeine delivering both speed and safety together.

- A product catalog service handles genuine production traffic
- Caffeine bounds the cache to a fixed manageable size
- Frequently accessed hot products stay fast to access
- Rarely accessed cold entries are evicted automatically making room for useful data

![A product catalog service under real traffic with Caffeine bounding the cache so hot products stay fast and cold entries are evicted automatically](../images/spring-boot-microservices-a-to-z-caffeine/1788106449804-308462049.png)

---

## 11. Error Handling & Troubleshooting

Most Caffeine related problems come from misconfigured limits or expecting distributed behavior it does not provide.

| Problem | Likely Cause | Fix |
|---|---|---|
| Hit rate is lower than expected | The maximum size is configured too small for the workload | Increase the maximum size configuration as shown in the setup section |
| Different instances show inconsistent cached data | Caffeine is still a single JVM cache just like a basic in memory cache | Use Redis covered later if genuine cross instance consistency is needed |
| Memory usage still grows unexpectedly | No maximum size was configured leaving the cache effectively unbounded | Always set a maximum size as shown in the setup section |
| Stale data lingers longer than expected | No expiration policy was configured for that cache | Configure an expiration policy as covered in the dedicated TTL topic next |

> **Note**
> 
> Always configure a maximum size when using Caffeine. Without one the memory safety benefit Caffeine is meant to provide over a basic in memory cache is lost entirely.

---

## 12. Testing Performance & Security

### Testing

Verify that a configured maximum size bounds the cache and that eviction happens once that limit is reached.

### Performance

Caffeine is specifically engineered for high throughput and a strong hit rate making it well suited for production workloads within a single instance.

### Security

Like any in process cache data never leaves the application boundary though the same sensitive data considerations elsewhere in this module still apply.

---

## 13. Best Practices

- Always configure a maximum size to bound memory usage predictably
- Configure an appropriate expiration policy covered fully in the next topic
- Use Caffeine as the default choice for single instance production caching
- Move to Redis covered later once genuine cross instance consistency is needed
- Monitor hit rate to confirm the configured size fits the actual workload

### Key Takeaway

1. Caffeine adds proper size bounds and expiration to the basic in memory idea
2. Its sophisticated eviction algorithm keeps a strong hit rate under real load
3. It still runs entirely within a single JVM unlike Redis covered later
4. It is the natural default choice for production grade single instance caching

