# Caching

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-caching-m40

*Caching stores the result of expensive work so a later request can reuse it instead of redoing the same work.*

![A request checking the cache and either returning a cached value or running expensive work and caching the result](../images/spring-boot-microservices-a-to-z-caching-m40/1788694679161-785825688.png)

---

## 1. What is Caching?

Caching stores the result of an expensive operation so future requests can skip redoing that same work.

Spring provides a cache abstraction through annotations like @Cacheable that work with any underlying cache provider.

The previous several topics in this module reduced database cost directly. Caching removes database work entirely for repeated requests.

A cache can live inside the application process itself or in a separate distributed store like Redis covered in the next topic.

Choosing what to cache and for how long is just as important as the caching mechanism itself.

> 💡 **Definition**
> 
> Caching is a technique that stores the result of an expensive operation so a later request with the same input can reuse that result instead of recomputing it.

---

## 2. Why Caching Matters

Many requests ask for the exact same data or perform the exact same expensive computation repeatedly.

Caching turns that repeated cost into a single computation followed by many cheap lookups.

### What Caching Provides

- Much faster responses for frequently requested data
- Reduced load on the database or any other slow backing service
- Better throughput from the same amount of hardware
- A natural way to protect a slow downstream dependency from repeated calls

---

## 3. Analogy: Tools Kept On The Workbench

Walking to a distant storage shed for the same tool every single time wastes an enormous amount of time.

> 💡 **Analogy**
> 
> A carpenter who uses the same hammer constantly does not walk to a distant storage shed and back for every single nail. That hammer stays right on the workbench within arm's reach for as long as it keeps getting used. Tools that are rarely needed can stay in the shed since fetching them occasionally is not a real problem. Caching applies this exact same idea to data. Frequently requested values stay close by in a fast cache while rarely requested values are simply fetched from the slower source each time.

![A tool being needed and either grabbed instantly from the workbench or fetched from the distant shed](../images/spring-boot-microservices-a-to-z-caching-m40/1788694679793-1716185.png)

---

## 4. Core Concepts

Spring's cache abstraction is built around a small set of annotations and concepts.

### 4.1 @Cacheable

This annotation caches the return value of a method keyed by its arguments and skips the method entirely on a cache hit.

### 4.2 @CacheEvict

This annotation removes an entry from the cache typically when the underlying data changes.

### 4.3 @CachePut

This annotation always runs the method but also updates the cache with the fresh result.

### 4.4 CacheManager

A CacheManager bean provides the actual storage backing every cache whether that is an in memory map or an external store.

---

## 5. How It Works

A cached method call follows a consistent decision path on every invocation.

1. A request calls a method annotated with @Cacheable
2. Spring computes a cache key from the method's arguments
3. The configured CacheManager checks whether that key already has a cached value
4. On a cache hit the cached value is returned immediately without running the method body
5. On a cache miss the method actually runs and its result is stored under that key
6. Later calls with the same arguments reuse the cached result until it expires or is evicted

---

## 6. Architecture & Components

A few pieces cooperate to make Spring's caching abstraction work end to end.

- @EnableCaching activating the caching infrastructure on startup
- @Cacheable @CacheEvict and @CachePut applied to individual methods
- A CacheManager bean providing the actual cache storage
- A cache key generation strategy based on method arguments

| Without Caching | With Caching |
|---|---|
| Every request repeats the expensive work | Only the first request per key pays the real cost |
| Database load scales directly with request volume | Database load stays low for cached data |
| Response time is constant but always slow | Response time drops sharply after the first request |

---

## 7. Setup & Configuration

Caching starts with enabling it and choosing a CacheManager implementation.

**yaml**

```yaml
spring:
  cache:
    type: simple
    cache-names: products categories
```

The simple cache type uses an in memory ConcurrentMap which is a fine starting point before introducing a distributed store.

---

## 8. Basic Implementation

Annotating a slow lookup method is often all it takes to add meaningful caching.

**java**

```java
@Service
public class ProductService {

    private final ProductRepository repository;

    public ProductService(ProductRepository repository) {
        this.repository = repository;
    }

    @Cacheable("products")
    public Product findById(Long id) {
        return repository.findById(id).orElseThrow();
    }

    @CacheEvict(value = "products", key = "#product.id")
    public void update(Product product) {
        repository.save(product);
    }
}
```

findById only hits the database on a cache miss while update evicts the stale cached entry the moment the underlying data changes.

---

## 9. Advanced Concepts

Two considerations separate a helpful cache from a source of confusing bugs.

### 9.1 Cache Invalidation

Data that changes without going through an evicting method leaves the cache serving stale values indefinitely.

### 9.2 Choosing What Not To Cache

Highly personalized or rapidly changing data is usually a poor fit for caching since hit rates stay low while staleness risk stays high.

---

## 10. Practical / Real-World Usage

Picture a product catalog service where the same handful of popular products get requested constantly.

- findById is annotated with @Cacheable keyed by product id
- The first request for a popular product pays the full database cost once
- Every subsequent request for that same product returns instantly from the cache
- Any update to a product evicts its cached entry so the next read reflects the change

---

## 11. Error Handling & Troubleshooting

Most caching bugs come down to stale data or a cache key that does not behave the way it was expected to.

| Problem | Likely Cause | Fix |
|---|---|---|
| Stale data keeps being returned after an update | The update path never evicts or refreshes the cache | Add @CacheEvict or @CachePut to every method that changes the data |
| Cache never seems to hit | The cache key does not match between calls | Verify the key expression matches the actual method arguments used |
| Memory usage grows without bound | An unbounded in memory cache has no eviction policy | Configure a maximum size or time based expiration on the cache |

> **Note**
> 
> Every write path to cached data needs its own eviction or update logic or the cache will quietly go stale.

---

## 12. Testing Performance & Security

### Testing

Test both the cache hit and cache miss paths explicitly rather than only testing the underlying method logic.

### Performance

Caching is one of the highest impact techniques available for read heavy endpoints hitting the same data repeatedly.

### Security

Never cache data scoped to one user under a key that could accidentally be shared with a different user.

---

## 13. Best Practices

- Cache data that is read often and changes infrequently
- Always pair a caching method with a matching eviction or update path
- Set a sensible size limit or expiration on every cache
- Avoid caching highly personalized or rapidly changing data
- Monitor cache hit rate to confirm a cache is actually earning its keep

### Key Takeaway

1. Caching skips repeated expensive work by storing and reusing prior results
2. @Cacheable @CacheEvict and @CachePut give fine control over cache behavior
3. Stale data is the single biggest risk and demands deliberate eviction logic
4. The next topic in this module covers Redis as a distributed caching backend

