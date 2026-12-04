# Expiration

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-expiration

*Expiration in Redis covers both keys that expire naturally through a TTL and keys that get evicted because memory reached its configured limit.*

![Memory reaching its configured limit and an eviction policy selecting a key to remove and free space](../images/spring-boot-microservices-a-to-z-expiration/1788505185102-791225761.png)

---

## 1. What is Expiration?

Expiration is the broader mechanism covering every way a key leaves Redis without an explicit delete command.

A key can leave naturally once its TTL runs out or it can be evicted early if Redis runs low on memory.

Which behavior applies is controlled by a server side setting called the maxmemory policy.

> 💡 **Definition**
> 
> Expiration is the combined set of rules that determine when a key is removed from Redis without a direct delete call. TTL based expiration removes a key once its countdown reaches zero. Eviction removes a key early when Redis hits its memory limit and the configured maxmemory policy chooses which key to sacrifice.

---

## 2. Why Expiration Matters

Redis keeps every key in memory so an unbounded amount of data will eventually exhaust available RAM.

A clear expiration strategy keeps memory usage predictable instead of letting the server crash under pressure.

### What Expiration Enables

- A memory ceiling that Redis respects instead of growing without bound
- A configurable policy for exactly which keys get sacrificed under pressure
- Safe operation as a pure cache where old data can be evicted without harm
- Predictable behavior under load instead of an unexpected out of memory crash

---

## 3. Analogy: The Overflowing Library Shelf

A library shelf has a fixed capacity. Once it fills up the librarian must remove a book to make room for a new one.

> 💡 **Analogy**
> 
> A library shelf can only hold so many books before it runs out of room. Once it fills up the librarian follows a rule such as removing the least recently borrowed book to make space for a new arrival. Redis behaves the same way under memory pressure. The maxmemory policy is that rule and it decides exactly which key gets removed to make room.

![A full library shelf where the librarian removes the least borrowed book to make room for a new one](../images/spring-boot-microservices-a-to-z-expiration/1788505185968-270523620.png)

---

## 4. Core Concepts

Two distinct mechanisms both fall under the umbrella of expiration.

### 4.1 Natural Expiration Via TTL

A key with a TTL is removed once its countdown reaches zero regardless of how much memory is available.

### 4.2 Eviction Under Memory Pressure

A key can be removed early once Redis hits its memory limit even before its own TTL would have expired it.

![TTL based expiry removing a key on schedule while memory pressure eviction can remove a key earlier](../images/spring-boot-microservices-a-to-z-expiration/1788505186713-586316717.png)

---

## 5. How It Works

Eviction only kicks in once a write would push memory usage past the configured limit.

1. A new write arrives and Redis checks current memory usage against the limit
2. A write within the limit is stored normally with no eviction involved
3. A write that would exceed the limit triggers the configured maxmemory policy
4. The policy selects a candidate key removes it and frees enough space for the new write

![A new write checked against the memory limit and either stored normally or triggering the maxmemory policy to free space](../images/spring-boot-microservices-a-to-z-expiration/1788505187414-483294208.png)

---

## 6. Architecture & Components

Redis offers several maxmemory policies each picking eviction candidates differently.

- noeviction which rejects new writes once the limit is reached instead of evicting anything
- allkeys-lru and volatile-lru which remove the least recently used key across all keys or only expiring keys
- allkeys-lfu and volatile-lfu which remove the least frequently used key
- volatile-ttl which removes the key with the shortest remaining TTL first

| Policy | Behavior |
|---|---|
| noeviction | Rejects new writes once memory is full |
| allkeys-lru | Evicts the least recently used key from all keys |
| volatile-lru | Evicts the least recently used key among keys with a TTL |
| volatile-ttl | Evicts the key with the shortest remaining TTL |

---

## 7. Setup & Configuration

The eviction policy is a Redis server setting rather than a Spring Boot property.

**bash**

```bash
# Set a memory limit and an eviction policy on the running server
redis-cli CONFIG SET maxmemory 256mb
redis-cli CONFIG SET maxmemory-policy allkeys-lru
```

A Spring Boot application does not choose the policy directly but should design its keys assuming eviction can happen.

---

## 8. Basic Implementation

A cache manager can set a sensible default TTL so entries are natural eviction candidates under volatile policies.

**java**

```java
@Bean
public RedisCacheManager cacheManager(RedisConnectionFactory factory) {
    RedisCacheConfiguration config = RedisCacheConfiguration.defaultCacheConfig()
            .entryTtl(Duration.ofMinutes(30));
    return RedisCacheManager.builder(factory)
            .cacheDefaults(config)
            .build();
}
```

Every cache entry created through this manager carries a TTL which makes it eligible for a volatile eviction policy on the server.

---

## 9. Advanced Concepts

An application can react to expiration events rather than only being affected by them silently.

### 9.1 Keyspace Notifications For Expiry

Enabling keyspace notifications lets Redis publish an event whenever a key expires so application code can react to it.

### 9.2 Listening With RedisMessageListenerContainer

RedisMessageListenerContainer subscribes to the expired event channel and invokes application logic when a key disappears.

![A key expiring on the Redis server publishing a keyspace notification consumed by a listener that runs application cleanup logic](../images/spring-boot-microservices-a-to-z-expiration/1788505188131-179985614.png)

---

## 10. Practical / Real-World Usage

Expiration policy choices shape how an entire cache layer behaves under real load.

- A pure cache deployment using allkeys-lru so any key can be evicted when memory is tight
- A mixed deployment using volatile-lru so only cache style keys with a TTL are evicted
- A session store reacting to expired events to clean up related resources
- A strict data store using noeviction so nothing is ever silently lost

![A microservice relying on cache eviction session cleanup and expiry notifications all backed by Redis](../images/spring-boot-microservices-a-to-z-expiration/1788505188814-235010435.png)

---

## 11. Error Handling & Troubleshooting

Most expiration related incidents trace back to a mismatch between the policy and the actual usage pattern.

| Problem | Likely Cause | Fix |
|---|---|---|
| Writes suddenly start failing under load | The policy is noeviction and memory hit its configured limit | Switch to an eviction policy or raise the memory limit if data cannot be lost |
| Important permanent keys disappear unexpectedly | allkeys-lru was used while some keys were meant to never expire | Switch to a volatile policy so only keys with a TTL are eligible for eviction |
| Cache hit rate drops after a deployment | A tighter memory limit is evicting entries faster than expected | Review the memory limit and TTL values against real traffic patterns |
| Expired event listener never fires | Keyspace notifications were never enabled on the server | Enable notify-keyspace-events with the Ex flag on the Redis server |

> **Note**
> 
> Keyspace notifications for expired events are delivered on a best effort basis. A busy server can occasionally miss firing the event even though the key itself is truly gone so critical cleanup logic should not depend on it exclusively.

---

## 12. Testing Performance & Security

### Testing

Test application behavior under a simulated memory limit to confirm the chosen eviction policy behaves as expected.

### Performance

LRU and LFU tracking add a small constant overhead per access which is a reasonable tradeoff for predictable memory usage.

### Security

Choose noeviction deliberately for any deployment where silently losing data under memory pressure would be unacceptable.

---

## 13. Best Practices

- Pick a maxmemory policy that matches whether Redis is a pure cache or a store of record
- Set a TTL on cache style keys so a volatile policy can evict them safely
- Never rely on noeviction for a cache workload since it will simply reject writes
- Monitor eviction counts to catch a memory limit that is too small for real traffic
- Treat expired event notifications as a best effort signal rather than a guarantee

### Key Takeaway

1. Expiration covers both natural TTL based removal and eviction under memory pressure
2. The maxmemory policy decides which key gets sacrificed once the memory limit is reached
3. volatile policies only touch keys with a TTL while allkeys policies can touch any key
4. Keyspace notifications let an application react to expiry rather than only being affected by it

