# Distributed Cache

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-distributed-cache-m38

*A distributed cache is a shared cache layer that every instance of an application can read and write instead of each instance keeping its own private copy.*

![Three application instances all reading and writing the same shared Redis cache so every instance sees identical data](../images/spring-boot-microservices-a-to-z-distributed-cache-m38/1788505600514-101916300.png)

---

## 1. What is a Distributed Cache?

A distributed cache lives outside any single application process and is shared across every running instance.

Redis commonly serves this role since it runs as a separate service reachable over the network by every instance.

A value written by one instance becomes immediately visible to every other instance reading the same key.

> 💡 **Definition**
> 
> A distributed cache is a shared caching layer accessible by multiple application instances at once rather than a private cache local to each process. Redis fills this role by storing cached data outside any single instance so scaling out the application does not fragment the cache. Every instance benefits from a value computed once by any other instance.

---

## 2. Why Distributed Cache Matters

A local in process cache only helps the exact instance that populated it leaving every other instance to recompute the same result.

A distributed cache turns that duplicated work into a single shared computation the whole cluster benefits from.

### What Distributed Cache Enables

- A value computed once by any instance becomes available to every other instance instantly
- Horizontal scaling without multiplying the total amount of cached work across instances
- Consistent data seen by every instance rather than each one drifting independently
- A single place to invalidate a cache entry that immediately affects the whole cluster

---

## 3. Analogy: The Shared Community Fridge

A private home fridge only feeds one household while a shared community fridge feeds every household that uses it.

> 💡 **Analogy**
> 
> A private home fridge only ever benefits the one household that stocked it. A shared community fridge in a building lobby benefits every household that walks past it once someone stocks it. A distributed cache works the same way across application instances. Whatever one instance stores in Redis becomes available to every other instance instead of staying locked inside one process.

![Two private home fridges each benefiting only one household compared to a shared community fridge benefiting every household](../images/spring-boot-microservices-a-to-z-distributed-cache-m38/1788505601600-338515901.png)

---

## 4. Core Concepts

Understanding distributed caching starts with contrasting it against a purely local cache.

### 4.1 Local Cache Vs Distributed Cache

A local cache such as Caffeine lives inside one process while a distributed cache such as Redis lives outside every process and is shared.

### 4.2 Cache Consistency Across Instances

Because every instance reads and writes the same shared store there is no drift between what different instances see.

![A local cache visible only to one instance compared to a distributed cache visible to every instance in the cluster](../images/spring-boot-microservices-a-to-z-distributed-cache-m38/1788505602349-205454644.png)

---

## 5. How It Works

A shared store naturally keeps every instance in sync without any extra coordination logic.

1. One instance computes a result and writes it into the shared Redis cache
2. A second instance requests the same key shortly after
3. That second instance finds the value already present since it reads from the same store
4. No recomputation happens because every instance shares one source of cached truth

![One instance writing a value that every other instance immediately reads back consistently from the shared store](../images/spring-boot-microservices-a-to-z-distributed-cache-m38/1788505603178-497975601.png)

---

## 6. Architecture & Components

Many production systems combine a fast local cache with a shared distributed cache in two tiers.

- A local first level cache such as Caffeine for sub millisecond in process reads
- A shared second level cache in Redis reachable by every instance over the network
- A local cache miss falling through to the distributed cache before hitting the real data source
- Invalidation applied at the distributed layer so every instance eventually converges

| Aspect | Local Cache | Distributed Cache |
|---|---|---|
| Visibility | One process only | Every application instance |
| Speed | Fastest possible in process access | Slightly slower due to a network hop |
| Consistency | Can drift between instances | One shared source of truth |
| Capacity | Bounded by process memory | Scales independently of any instance |

---

## 7. Setup & Configuration

The same Redis starter dependency and RedisCacheManager configuration used for a single instance work unchanged across a cluster.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

No per instance configuration is required since every application instance simply points at the same Redis deployment.

---

## 8. Basic Implementation

A cached service method behaves identically to a single instance setup but now benefits every replica running behind a load balancer.

**java**

```java
@Service
public class PricingService {

    @Cacheable(value = "pricing", key = "#productId")
    public Price calculatePrice(String productId) {
        return expensivePricingEngine.compute(productId);
    }
}
```

The first request from any replica computes the price and every other replica that later asks for the same product gets it directly from Redis.

---

## 9. Advanced Concepts

Combining a local cache with Redis can reduce network calls while keeping the cluster consistent.

### 9.1 Two Level Caching

A short lived local cache in front of Redis absorbs the hottest keys locally while Redis still keeps the whole cluster aligned.

### 9.2 Cache Stampede Protection

A distributed lock around a cache miss prevents many instances from recomputing the same expensive value at the exact same moment.

![A request checking a local cache first then falling through to the shared Redis cache before finally computing and storing a fresh value](../images/spring-boot-microservices-a-to-z-distributed-cache-m38/1788505603968-317650927.png)

---

## 10. Practical / Real-World Usage

Distributed caching is what makes stateless horizontally scaled services practical in production.

- Session data shared across every instance behind a load balancer
- A product catalog cache shared by every replica of an ordering service
- Shared configuration values read by many microservices without a repeated lookup
- A computed report cached once and reused across every instance handling requests

![A microservice cluster sharing session data a product catalog and configuration through one distributed Redis cache](../images/spring-boot-microservices-a-to-z-distributed-cache-m38/1788505604822-23923654.png)

---

## 11. Error Handling & Troubleshooting

Most distributed cache incidents come from a shared dependency becoming a shared point of failure.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every instance recomputes the same value at once | A popular key expired and many requests raced to rebuild it simultaneously | Add a short lock or a stale while revalidate pattern around the recompute step |
| A network partition causes a spike in cache misses | Instances temporarily lost connectivity to the shared Redis deployment | Add a local fallback cache and monitor Redis availability closely |
| Instances briefly show inconsistent data during a rolling deploy | Old and new instance versions cached data under different key shapes | Version cache keys when a change alters the cached data's shape |
| One instance evicts a key but others still show stale local data | A two level cache's local layer was not invalidated alongside the distributed layer | Propagate invalidation to the local layer using a pub sub message or a short local TTL |

> **Note**
> 
> A distributed cache turns Redis into a shared dependency the whole cluster relies on. Redis becoming unavailable affects every instance at once rather than just one which makes its own availability and monitoring especially important.

---

## 12. Testing Performance & Security

### Testing

Test cache sharing behavior with multiple application instances pointed at the same Redis deployment to confirm consistency.

### Performance

A distributed cache adds a small network hop compared to a local cache but eliminates duplicated computation across every other instance.

### Security

Secure the shared Redis deployment carefully since it now holds cached data that every instance in the cluster depends on.

---

## 13. Best Practices

- Prefer a distributed cache over a local one for any data multiple instances would otherwise recompute separately
- Guard expensive recomputation behind a lock to avoid a stampede after a popular key expires
- Consider a two level cache when local speed matters and Redis network cost is measurable
- Version cache keys whenever a deployment changes the shape of cached data
- Monitor the shared Redis deployment closely since every instance now depends on it

### Key Takeaway

1. A distributed cache is shared across every application instance rather than private to one
2. Redis lets a value computed once by any instance benefit the whole cluster instantly
3. Two level caching combines local speed with distributed consistency
4. A shared cache becomes a shared dependency so its availability affects every instance at once

