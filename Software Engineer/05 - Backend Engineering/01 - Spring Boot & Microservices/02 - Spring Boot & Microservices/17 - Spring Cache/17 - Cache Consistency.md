# Cache Consistency

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-cache-consistency

*Cache consistency is the design question of how closely a cache should track its true underlying source and the deliberate strategy chosen to manage that relationship.*

![A cache and true source that can drift apart addressed by deliberately choosing a consistency strategy for a predictable freshness guarantee](../images/spring-boot-microservices-a-to-z-cache-consistency/1788106879518-526221935.png)

---

## 1. What is Cache Consistency?

Cache consistency is the broader design question of how closely a cache reflects the true state of the underlying data source at any given moment.

This differs from eviction and invalidation which are the specific mechanics of removing an entry rather than the overall strategy governing how reads and writes interact with the cache.

Three common strategies already implicit in earlier topics are cache aside write through and write behind each making a different trade off.

Every Cacheable example has been using the cache aside strategy without naming it explicitly until now.

> 💡 **Definition**
> 
> Cache consistency is the design question of how closely a cache tracks its true underlying source addressed through a deliberately chosen read and write strategy.

---

## 2. Why Cache Consistency Matters

Without a deliberate strategy a cache and its underlying source can silently drift apart in unpredictable ways.

Choosing a strategy deliberately gives a predictable and well understood freshness guarantee rather than an accidental one.

### What Understanding Cache Consistency Provides

- A clear name for the pattern already used implicitly throughout this module
- A deliberate choice between freshness and write performance
- Vocabulary for discussing trade offs across a distributed system
- The conceptual foundation the distributed cache topic covered next builds directly on

---

## 3. Analogy: A Personal Contact List And A Shared Directory

Think of cache consistency like keeping your own phone contact list in sync with a shared company directory where different strategies decide exactly when and how those two lists stay aligned with each other.

> 💡 **Analogy**
> 
> Checking the shared directory only when a number is needed and jotting it down afterward is one approach. Updating both the phone and the directory at the exact same moment is another. Cache consistency strategies play that exact same role deciding when a private copy and the true source align.

![A person managing a personal phone contact list alongside a shared company directory that can drift apart](../images/spring-boot-microservices-a-to-z-cache-consistency/1788106880103-267354280.png)

---

## 4. Core Concepts

Three strategies cover most real world caching designs.

### 4.1 Cache Aside

Cache aside loads data lazily on a miss which is exactly the pattern every Cacheable example has been using throughout this module.

### 4.2 Write Through

Write through updates the cache and the underlying source together synchronously which is exactly what CachePut achieves.

### 4.3 Write Behind

Write behind updates the cache immediately and writes to the underlying source asynchronously afterward trading some risk for lower write latency.

![Core consistency strategy ideas including cache aside loading lazily write through updating both together and write behind updating the cache first](../images/spring-boot-microservices-a-to-z-cache-consistency/1788106880669-456845964.png)

---

## 5. How It Works

Cache aside already used implicitly throughout this module shows the most common flow clearly.

1. A read request arrives under the cache aside strategy
2. The cache is checked first
3. A hit returns the cached value immediately
4. A miss loads the value from the underlying source and then caches it for next time

![A read request under cache aside checking the cache first with a hit returning immediately or a miss loading from the source and caching it](../images/spring-boot-microservices-a-to-z-cache-consistency/1788106881236-204250100.png)

---

## 6. Architecture & Components

Cache consistency ties together several annotations and concepts.

- Cacheable as the concrete implementation of cache aside
- CachePut as the concrete implementation of write through
- TTL and invalidation as safety nets regardless of strategy
- Distributed cache covered in the next topic adding a multi instance dimension to this question

| Strategy | Write Behavior |
|---|---|
| Cache aside | Loads lazily only on a read miss |
| Write through | Updates cache and source together synchronously |
| Write behind | Updates cache immediately source asynchronously later |

---

## 7. Setup & Configuration

No dedicated configuration exists for choosing a strategy since it emerges from how annotations are used.

**java**

```java
@Cacheable("products")
public Product findById(Long id) {... }
```

This alone already implements the cache aside strategy simply by using Cacheable as the sole point of interaction with the cache.

---

## 8. Basic Implementation

Pairing CachePut with the underlying write implements write through explicitly.

**java**

```java
@CachePut(value = "products", key = "#product.id")
public Product updateProduct(Product product) { return productRepository.save(product);
}
```

This updates the database and the cache together in one synchronous call which is exactly what write through means in practice.

---

## 9. Advanced Concepts

Distributed systems add a further consistency dimension beyond just choosing among the three strategies.

### 9.1 Strong Consistency

Strong consistency requires every read to see the latest write immediately which typically requires costlier coordination across instances.

### 9.2 Eventual Consistency

Eventual consistency accepts a brief delay before every reader sees the latest write in exchange for cheaper and higher throughput operation.

![Strong consistency requiring costlier coordination compared to eventual consistency accepting a brief delay for cheaper higher throughput](../images/spring-boot-microservices-a-to-z-cache-consistency/1788106881819-715843435.png)

---

## 10. Practical / Real-World Usage

A product price update shows write through chosen deliberately for data where staleness is unacceptable.

- An admin updates a product's price through an admin interface
- The write through strategy is chosen deliberately for pricing data
- The cache and database are updated together in the same synchronous call
- No customer can ever see a stale price even for a brief moment

![A product price update with the write through strategy chosen updating the cache and database together synchronously](../images/spring-boot-microservices-a-to-z-cache-consistency/1788106882382-647933144.png)

---

## 11. Error Handling & Troubleshooting

Most cache consistency related problems come from an implicit strategy that does not fit the data.

| Problem | Likely Cause | Fix |
|---|---|---|
| Stale reads appear right after an update | Cache aside was used where write through was needed | Switch to CachePut for that specific update path |
| Write latency is higher than expected | Write through was used where eventual freshness would have been acceptable | Consider write behind or cache aside if brief staleness is tolerable |
| Data occasionally appears lost after a crash | Write behind was used and the async write to source had not completed yet | Reserve write behind for data where this risk is acceptable |
| Different instances briefly disagree after a write | Eventual consistency was chosen and a propagation delay is expected | This is expected behavior under eventual consistency as covered earlier |

> **Note**
> 
> Choose a consistency strategy deliberately based on how much staleness is acceptable for that specific data rather than defaulting to the same approach everywhere.

---

## 12. Testing Performance & Security

### Testing

Verify that the chosen strategy delivers the freshness guarantee expected for that specific data.

### Performance

Write through trades write latency for freshness while write behind trades some risk for lower write latency.

### Security

Consistency strategy has no direct security implication on its own but interacts with the invalidation and sensitive data considerations elsewhere.

---

## 13. Best Practices

- Choose a strategy deliberately based on how acceptable staleness is
- Use write through for data where staleness is unacceptable
- Reserve write behind for data where its risk profile is acceptable
- Default to cache aside for the majority of read heavy data
- Understand whether strong or eventual consistency fits a given distributed use case

### Key Takeaway

1. Cache consistency is the deliberate strategy governing how a cache tracks its source
2. Cache aside write through and write behind each make a different trade off
3. Cacheable and CachePut are the concrete implementations of two of these
4. Distributed systems add a further strong versus eventual consistency dimension

