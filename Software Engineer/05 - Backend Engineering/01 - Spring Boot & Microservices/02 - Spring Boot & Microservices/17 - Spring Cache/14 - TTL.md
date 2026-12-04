# TTL

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-ttl

*TTL attaches an automatic expiration timer to a cache entry so it disappears on its own after a set duration without requiring any manual eviction step.*

![An entry stored with a fixed timer counting down automatically expiring on its own with no manual step](../images/spring-boot-microservices-a-to-z-ttl/1788106599402-295907430.png)

---

## 1. What is TTL?

TTL stands for time to live and is the duration after which a cache entry expires automatically without any explicit eviction call.

It directly addresses the staleness risk already flagged all the way back in the why caching topic at the start of this module.

Both Caffeine and Redis support TTL natively as a built in configuration rather than something an application must implement manually.

Choosing an appropriate TTL requires understanding how often the underlying data changes.

> 💡 **Definition**
> 
> TTL is the configured duration after which a cache entry expires automatically without requiring any explicit eviction step.

---

## 2. Why TTL Matters

Manually evicting every entry at exactly the right moment would be impractical across a large and constantly changing dataset.

TTL solves this by letting each entry expire itself automatically based on a duration configured once.

### What TTL Provides

- Automatic expiration without any explicit eviction call needed
- A configurable balance between freshness and how often entries are recomputed
- Native support in both Caffeine and Redis
- A direct solution to the staleness risk flagged early in this module

---

## 3. Analogy: A Parking Meter

Think of TTL like a parking meter where the paid time simply runs out and the spot automatically becomes available again without anyone needing to manually clear the car away.

> 💡 **Analogy**
> 
> A parking meter does not need an attendant checking every single spot to enforce the time limit. The meter itself counts down and the spot frees up automatically once time runs out. TTL plays that exact same automatic role for a cache entry.

![A car parked at a meter with the time running out and the spot automatically becoming available again](../images/spring-boot-microservices-a-to-z-ttl/1788106599986-879911845.png)

---

## 4. Core Concepts

A few core ideas define the two common styles of TTL.

### 4.1 Fixed Expiration After Write

Expiration after write counts a fixed duration starting from the moment an entry was written regardless of how often it is read afterward.

### 4.2 Sliding Expiration After Access

Expiration after access resets the countdown every time the entry is read keeping frequently accessed entries alive longer.

### 4.3 No Manual Eviction Needed

Once a TTL is configured the cache handles removal entirely on its own without any explicit call from application code.

![Core TTL ideas including fixed duration after write sliding duration after access and no manual eviction call needed](../images/spring-boot-microservices-a-to-z-ttl/1788106600552-224222133.png)

---

## 5. How It Works

The configured TTL runs invisibly in the background from the moment an entry is written.

1. An entry is written into the cache with a configured TTL
2. A clock starts counting from that moment
3. The configured duration eventually elapses
4. The entry is removed automatically without any explicit eviction call

![An entry written with a TTL starting a clock that eventually elapses removing the entry automatically without any call](../images/spring-boot-microservices-a-to-z-ttl/1788106601118-449046453.png)

---

## 6. Architecture & Components

TTL integrates directly with both concrete providers.

- Caffeine supporting expireAfterWrite and expireAfterAccess directly
- Redis supporting TTL natively at the key level
- CacheEvict as the manual counterpart for explicit removal
- Cache eviction covered in the next topic as the broader concept TTL is one mechanism within

| Style | Behavior |
|---|---|
| Expiration after write | Fixed duration from the moment of write |
| Expiration after access | Duration resets on every read |

---

## 7. Setup & Configuration

A Caffeine configuration already introduced can add an expiration duration alongside its maximum size.

**java**

```java
Caffeine.newBuilder().maximumSize(1000).expireAfterWrite(Duration.ofMinutes(10)).build();
```

This bounds the cache by both size and by a ten minute expiration after each entry is written.

---

## 8. Basic Implementation

Redis supports TTL natively at the key level through its own configuration.

**java**

```java
RedisCacheConfiguration.defaultCacheConfig().entryTtl(Duration.ofMinutes(10));
```

This configures every entry in that Redis cache to expire automatically ten minutes after being written.

---

## 9. Advanced Concepts

Choosing the right TTL duration requires balancing two opposing risks.

### 9.1 TTL Set Too Short

A TTL set too short causes entries to expire before they are truly stale producing unnecessary cache misses and repeated expensive work.

### 9.2 TTL Set Too Long

A TTL set too long lets stale data linger longer than it should reintroducing the exact staleness risk already flagged in the why caching topic.

![TTL set too short causing unnecessary cache misses compared to TTL set too long causing stale data to linger](../images/spring-boot-microservices-a-to-z-ttl/1788106601680-252165442.png)

---

## 10. Practical / Real-World Usage

A product price cache shows a well chosen TTL balancing freshness against unnecessary recomputation.

- A product price is cached with a ten minute TTL
- Prices rarely change more than once or twice during a business day
- The cache stays reasonably fresh without producing excessive misses
- This duration was chosen deliberately based on how often the price changes

![A product price cached with a ten minute TTL staying reasonably fresh since the price rarely changes during the day](../images/spring-boot-microservices-a-to-z-ttl/1788106602234-132883318.png)

---

## 11. Error Handling & Troubleshooting

Most TTL related problems come from a mismatch between the chosen duration and how often the underlying data changes.

| Problem | Likely Cause | Fix |
|---|---|---|
| Cache hit rate is lower than expected | TTL is too short relative to how often the data changes | Increase the TTL duration as covered in the advanced section |
| Users occasionally see outdated data | TTL is too long relative to how often the data changes | Reduce the TTL duration or pair it with explicit CacheEvict |
| Frequently accessed data expires unexpectedly | Expiration after write was used where after access would fit better | Switch to expiration after access for frequently read data |
| No expiration seems to happen at all | No TTL was configured leaving entries to persist indefinitely | Configure an explicit TTL as shown in the setup and basic implementation |

> **Note**
> 
> Choose a TTL based on how often the underlying data changes rather than picking an arbitrary round number. A mismatched TTL either wastes work or serves stale data.

---

## 12. Testing Performance & Security

### Testing

Verify that an entry expires once its configured TTL elapses and remains available before that point.

### Performance

An appropriately sized TTL balances freshness against the cost of recomputing a value too frequently.

### Security

A shorter TTL limits how long sensitive data elsewhere in this module remains cached reducing exposure if it should not be cached indefinitely.

---

## 13. Best Practices

- Choose a TTL based on how frequently the underlying data changes
- Use expiration after access for frequently read but rarely changing data
- Pair TTL with explicit CacheEvict for urgent invalidation
- Monitor hit rate to detect a TTL that is set too short
- Review TTL duration periodically as usage patterns evolve

### Key Takeaway

1. TTL automatically expires an entry after a configured duration
2. Fixed expiration after write and sliding expiration after access serve different needs
3. Both Caffeine and Redis support TTL natively
4. A well chosen TTL directly addresses the staleness risk raised early in this module

