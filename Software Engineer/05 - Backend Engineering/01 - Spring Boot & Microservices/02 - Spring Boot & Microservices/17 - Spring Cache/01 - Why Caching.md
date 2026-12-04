# Why Caching

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-why-caching

*Caching stores the result of an expensive operation once so future requests for the same result return instantly without repeating that expensive work.*

![An expensive operation repeated often with the result stored after first computation so future calls return instantly](../images/spring-boot-microservices-a-to-z-why-caching/1788105451826-40097744.png)

---

## 1. What is Caching?

Caching is the practice of storing the result of an expensive computation or lookup so it can be reused without repeating the original work.

A cache sits closer to the requester than the original source whether that source is a database an external service or a heavy computation.

This module builds on this foundational idea starting with the underlying motivation before introducing Spring's concrete cache abstraction in the next topic.

Caching always involves a trade off between speed and the risk of serving data that has since changed at the original source.

> 💡 **Definition**
> 
> Caching is the practice of storing the result of an expensive operation so future requests for the same result can be served instantly without repeating that work.

---

## 2. Why Caching Matters

Many operations such as complex database queries or calls to a slow external service are far more expensive than simply reading a stored value.

Repeating that expensive work for every single request wastes resources and adds unnecessary latency for users.

### What Caching Provides

- Dramatically faster responses for data that does not change on every request
- Reduced load on databases and external services under high traffic
- Better resource utilization by avoiding repeated expensive computation
- A foundation the rest of this module builds on with Spring's cache abstraction

---

## 3. Analogy: A Book Kept On Your Desk

Think of caching like keeping a frequently used reference book right on your desk rather than walking to a filing cabinet across the room every single time you need it.

> 💡 **Analogy**
> 
> Walking to a filing cabinet for a rarely needed document is perfectly fine. But making that same trip for a book you reach for constantly wastes real time and effort. Caching plays that exact same role keeping frequently needed results within instant reach.

![A desk with a frequently used reference book kept nearby compared to a rare book requiring a trip to the filing cabinet](../images/spring-boot-microservices-a-to-z-why-caching/1788105452419-542186040.png)

---

## 4. Core Concepts

A few core ideas define the fundamental trade off caching makes.

### 4.1 Avoid Repeated Expensive Work

The core motivation for caching is avoiding the same expensive computation or lookup more than once for the same input.

### 4.2 Trade Memory For Speed

Caching trades memory or storage capacity for significantly faster response times.

### 4.3 Risk Of Stale Data

A cached value can become stale if the underlying data changes after it was stored.

![Core caching ideas including avoid repeated expensive work trade memory for speed and risk of stale data](../images/spring-boot-microservices-a-to-z-why-caching/1788105453002-674581787.png)

---

## 5. How It Works

A simple caching flow shows the first request paying the cost while later requests benefit from it.

1. The first request computes the result the normal expensive way
2. The result is stored somewhere fast to reach afterward
3. A second request for the same input checks that store first
4. The result is returned directly without recomputing anything

![The first request computing a result stored nearby with a second request checking the store and returning the result without recomputing](../images/spring-boot-microservices-a-to-z-why-caching/1788105453684-172025924.png)

---

## 6. Architecture & Components

Caching touches several layers that this module explores topic by topic.

- Spring's cache abstraction covered in the next topic providing a consistent API
- In memory cache providers covered later in this module for simple local caching
- Distributed cache providers covered later in this module for multi instance consistency
- Eviction and invalidation strategies covered later in this module for handling staleness

| Without Caching | With Caching |
|---|---|
| Every request repeats the expensive work | Only the first request pays the full cost |
| Response time scales with the expensive operation | Response time stays fast for cached results |

---

## 7. Setup & Configuration

This topic focuses on the underlying motivation. Actual configuration begins with the cache abstraction covered in the next topic.

**java**

```java
// A repeated expensive lookup without any caching
Product lookupProduct(Long id) { return expensiveDatabaseQuery(id);
}
```

Without caching this method repeats the exact same expensive query every single time even for an identical id requested moments apart.

---

## 8. Basic Implementation

A simple manual cache using a map illustrates the underlying idea before Spring's dedicated abstraction is introduced.

**java**

```java
Map<Long, Product> cache = new HashMap<>(); Product lookupProduct(Long id) { return cache.computeIfAbsent(id, this::expensiveDatabaseQuery);
}
```

This manual approach captures the core idea but lacks eviction expiration and thread safety concerns that Spring's cache abstraction handles properly.

---

## 9. Advanced Concepts

The staleness risk introduced earlier deserves closer attention before diving into implementation details.

### 9.1 When Underlying Data Changes

If the underlying data changes after a value was cached the cached copy becomes stale and no longer reflects reality.

### 9.2 Invalidation Becomes Necessary

A cache must be invalidated or refreshed whenever the underlying data changes which the eviction and invalidation topics later in this module address directly.

![Underlying data changing after caching making the cached value stale and requiring invalidation or refresh](../images/spring-boot-microservices-a-to-z-why-caching/1788105454317-254208893.png)

---

## 10. Practical / Real-World Usage

A product catalog lookup shows exactly why caching pays off for read heavy data.

- A customer looks up a product for the very first time
- That first lookup hits the database and pays the full query cost
- The result is cached for reuse
- Every subsequent lookup for that same product hits the cache instead of the database

![A product catalog lookup where the first lookup hits the database and later lookups hit the cache instead](../images/spring-boot-microservices-a-to-z-why-caching/1788105454915-658184859.png)

---

## 11. Error Handling & Troubleshooting

Most caching problems at this conceptual level come from misjudging what should and should not be cached.

| Problem | Likely Cause | Fix |
|---|---|---|
| Users see outdated data | Frequently changing data was cached without a short enough expiration | Choose an appropriate expiration or invalidation strategy covered later |
| Memory usage grows unexpectedly | Too much data was cached without any eviction policy | Apply an eviction strategy covered later in this module |
| Caching provides no measurable benefit | The cached operation was already cheap to begin with | Reserve caching for expensive operations as covered earlier |
| Different instances show different cached values | A local cache was used where a distributed cache was needed | Consider a distributed cache as covered later in this module |

> **Note**
> 
> Cache data that is expensive to produce and does not change on every request. Caching cheap or constantly changing data adds complexity without real benefit.

---

## 12. Testing Performance & Security

### Testing

Verify that a second identical request avoids repeating the expensive underlying work.

### Performance

The performance benefit of caching depends entirely on how expensive the original operation was and how often the same result is requested.

### Security

Avoid caching sensitive data without appropriate expiration and access controls since a cache can outlive the context that made a value appropriate to expose.

---

## 13. Best Practices

- Cache expensive operations rather than cheap ones
- Choose an expiration or invalidation strategy appropriate to how often data changes
- Watch memory usage and apply an eviction policy where needed
- Consider a distributed cache when running multiple service instances
- Avoid caching sensitive data without proper expiration and access controls

### Key Takeaway

1. Caching stores the result of expensive work so it can be reused instantly
2. It trades memory for speed and introduces a staleness risk to manage
3. It pays off most for expensive operations that repeat with the same input
4. This module builds on this foundation starting with Spring's cache abstraction next

