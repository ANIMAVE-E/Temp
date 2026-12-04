# Redis Cache

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-redis-cache

*Redis Cache moves cached data outside any single instance into a shared external store solving the not shared across instances limitation both earlier providers carry.*

![Multiple service instances sharing a Redis store outside any single instance for one consistent view across all instances](../images/spring-boot-microservices-a-to-z-redis-cache/1788106523770-311545378.png)

---

## 1. What is Redis Cache?

Redis Cache uses Redis an external in memory data store as the backing implementation for Spring's CacheManager.

Unlike both the basic in memory cache and Caffeine which live entirely inside a single JVM Redis runs as its own separate process.

Because it sits outside any individual application instance every instance sharing the same Redis store sees exactly the same cached data.

This topic covers the conceptual role Redis plays while the dedicated Redis Integration topic at the end of this module covers the full practical setup.

> 💡 **Definition**
> 
> Redis Cache is a caching approach backed by the external Redis data store giving every service instance a consistent shared view of cached data.

---

## 2. Why Redis Cache Matters

Both the basic in memory cache and Caffeine keep each instance's data completely separate from every other instance.

That separation becomes a genuine problem once a service scales horizontally across multiple instances behind a load balancer.

### What Redis Cache Provides

- One consistent cache shared across every scaled out service instance
- Cache entries that survive an individual instance restarting or being replaced
- A single source of truth removing the inconsistency risk of separate local caches
- The natural next step once single JVM caching is no longer enough

---

## 3. Analogy: A Shared Central Warehouse

Think of Redis Cache like a shared central warehouse that every retail branch store checks inventory against rather than each branch keeping its own separate stockroom that could easily disagree with the others.

> 💡 **Analogy**
> 
> Separate stockrooms for Caffeine can easily show different numbers at different branches. A shared central warehouse gives every branch the exact same inventory numbers even though reaching it takes slightly longer than checking the shelf right behind the counter. Redis plays that exact same shared source of truth role.

![Several retail branch stores checking inventory against a shared central warehouse seeing the same stock numbers](../images/spring-boot-microservices-a-to-z-redis-cache/1788106524352-750656734.png)

---

## 4. Core Concepts

A few core ideas define exactly how Redis Cache differs from the earlier providers.

### 4.1 Runs As An External Process

Redis runs as its own separate process outside any application JVM unlike both earlier providers.

### 4.2 Shared Across Instances

Every application instance pointed at the same Redis store sees the exact same cached data consistently.

### 4.3 A Small Network Hop Cost

Because Redis lives outside the JVM every access involves a small network hop unlike the instant in process access for Caffeine.

![Core Redis cache ideas including runs as an external process shared across instances and a small network hop cost per access](../images/spring-boot-microservices-a-to-z-redis-cache/1788106524920-980909044.png)

---

## 5. How It Works

A write from one instance becomes immediately visible to every other instance sharing the same Redis store.

1. One service instance writes a cache entry through the exact same annotations
2. The entry is stored in the shared external Redis store
3. A completely different instance later reads that same key
4. That second instance sees the exact same fresh value the first instance wrote

![One instance writing a cache entry stored in the shared Redis store with another instance reading the same key and seeing the same fresh value](../images/spring-boot-microservices-a-to-z-redis-cache/1788106525504-881493432.png)

---

## 6. Architecture & Components

Redis Cache plugs into the exact same CacheManager as a drop in alternative to the earlier providers.

- RedisCacheManager's replacement for Caffeine or a basic in memory implementation
- A running Redis server that every application instance connects to
- Serialization covered in the advanced section for converting objects to bytes
- The dedicated Redis Integration topic at the end of this module covering full practical setup

| Provider | Shared Across Instances |
|---|---|
| Basic in memory cache | No |
| Caffeine | No |
| Redis | Yes |

---

## 7. Setup & Configuration

A RedisCacheManager bean replaces a Caffeine or basic in memory implementation while every cache annotation stays unchanged.

**java**

```java
@Bean
public CacheManager cacheManager(RedisConnectionFactory connectionFactory) { return RedisCacheManager.create(connectionFactory);
}
```

This connects the application to a Redis server so every configured cache is now backed by that shared external store instead of local JVM memory.

---

## 8. Basic Implementation

The exact same cache annotations work identically with Redis underneath.

**java**

```java
@Cacheable("products")
public Product findById(Long id) { return productRepository.findById(id).orElseThrow();
}
```

This method behaves identically to every earlier example in this module while now sharing its cached data consistently across every scaled out instance.

---

## 9. Advanced Concepts

Storing data outside the JVM introduces a requirement neither earlier provider needed to worry about.

### 9.1 The Serialization Requirement

A Java object held in application memory must be serialized into bytes before it can leave the JVM and be stored in Redis.

### 9.2 Deserialization On Read

Those stored bytes are deserialized back into a usable object whenever a later read retrieves that same entry which the dedicated cache serialization topic later in this module explores fully.

![A Java object held in application memory serialized before leaving the JVM stored as bytes in Redis and deserialized back into an object on read](../images/spring-boot-microservices-a-to-z-redis-cache/1788106526086-990158308.png)

---

## 10. Practical / Real-World Usage

An order service scaled to several instances shows Redis delivering exactly the consistency the earlier providers could not.

- An order service is scaled out to several instances behind a load balancer
- All instances share the exact same Redis cache
- Inventory counts stay consistent regardless of which instance handled a given request
- No individual instance's local cache can ever silently disagree with another

![An order service scaled to several instances all sharing the same Redis cache with consistent inventory counts everywhere](../images/spring-boot-microservices-a-to-z-redis-cache/1788106526652-202216290.png)

---

## 11. Error Handling & Troubleshooting

Most Redis Cache related problems come from connectivity issues or serialization mismatches.

| Problem | Likely Cause | Fix |
|---|---|---|
| Cache operations suddenly fail entirely | The Redis server is unreachable from the application | Verify Redis connectivity as covered in the dedicated integration topic later |
| Deserialization errors appear in the logs | The stored object's class changed since it was cached | Align serialization format as covered in the cache serialization topic later |
| Latency increases noticeably compared to before | Every access now involves a real network hop unlike Caffeine | This is an expected trade off for distributed consistency |
| Two instances briefly disagree right after a write | Normal short lived propagation delay across the shared store | Design for eventual short lived consistency windows where relevant |

> **Note**
> 
> Redis trades a small amount of per access latency for genuine consistency across every scaled out instance. This trade off is exactly why it exists alongside the faster but unshared providers.

---

## 12. Testing Performance & Security

### Testing

Verify that a write from one simulated instance is visible to another instance reading the same key from the shared store.

### Performance

Redis adds a real network hop per access but its own in memory design keeps that hop fast compared to querying a full database directly.

### Security

Since Redis is a shared external service it needs its own network access controls and authentication which the dedicated integration topic later in this module addresses.

---

## 13. Best Practices

- Move to Redis once multiple scaled out instances need a consistent shared cache
- Design for a small network hop cost per access compared to Caffeine
- Keep serialization formats consistent across every deployed version
- Secure the Redis connection with proper network access controls
- Continue using Caffeine when a service runs as a single instance

### Key Takeaway

1. Redis Cache stores data in an external process shared across every instance
2. It solves the consistency gap both earlier providers could not
3. It trades a small network hop cost for genuine cross instance consistency
4. It requires serialization which the dedicated topic later in this module explores fully

