# Redis Cache

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-redis-cache-m38

*Redis Cache is Spring's declarative caching abstraction backed by Redis letting a method result get cached without any manual RedisTemplate calls.*

![A method call intercepted by a cache proxy either returning a cached value or running the real method and storing its result](../images/spring-boot-microservices-a-to-z-redis-cache-m38/1788505522946-843972852.png)

---

## 1. What is Redis Cache?

Redis Cache refers to using Spring's Cache abstraction with Redis as the storage backend through RedisCacheManager.

Annotations such as Cacheable and CacheEvict declare caching behavior directly on a method.

Spring intercepts annotated calls through a proxy and handles the cache read and write automatically.

> 💡 **Definition**
> 
> Redis Cache is Spring's Cache abstraction configured to store cached entries in Redis through RedisCacheManager. Cacheable checks Redis before running a method and stores the result if it was missing. CacheEvict removes an entry when the underlying data changes keeping the cache consistent without manual bookkeeping.

---

## 2. Why Redis Cache Matters

Manually checking a cache calling a method on a miss and storing the result is repetitive boilerplate across many services.

Annotation driven caching replaces that boilerplate with a declarative statement of intent right on the method.

### What Redis Cache Enables

- Caching added to a method with a single annotation instead of manual code
- Consistent cache behavior across an entire codebase through shared configuration
- Automatic key generation from method arguments with no manual key building
- Clear separation between business logic and caching concerns

---

## 3. Analogy: The Auto-Saving Draft

A word processor with auto save quietly stores a draft in the background without the writer ever clicking save.

> 💡 **Analogy**
> 
> A word processor with auto save quietly stores a draft while someone types without them ever clicking a save button. Reopening the document instantly restores the draft instead of forcing a rewrite from scratch. Redis Cache works the same way for a method result. Cacheable quietly stores the outcome and the next call gets it back instantly with no manual save step written anywhere.

![A document auto saving silently while typing and instantly restoring the draft when reopened](../images/spring-boot-microservices-a-to-z-redis-cache-m38/1788505524071-890315997.png)

---

## 4. Core Concepts

Spring's caching abstraction centers on three annotations plus a manager that connects them to Redis.

### 4.1 Cacheable CachePut And CacheEvict

Cacheable checks the cache before running a method CachePut always runs the method and updates the cache and CacheEvict removes an entry.

### 4.2 RedisCacheManager And Cache Names

RedisCacheManager backs every named cache with its own Redis storage and can apply a different TTL per cache name.

![Caching annotations and RedisCacheManager together controlling how cache entries are read written and evicted](../images/spring-boot-microservices-a-to-z-redis-cache-m38/1788505524954-946179961.png)

---

## 5. How It Works

A Spring AOP proxy wraps every bean method annotated with a caching annotation.

1. A client calls a method on a bean that carries a caching annotation
2. The proxy builds a cache key from the method arguments
3. A key found in Redis returns the cached value without running the real method
4. A missing key runs the real method and stores its result under that key before returning it

![A call intercepted by the cache proxy building a key checking Redis and either returning a cached value or executing and storing a fresh one](../images/spring-boot-microservices-a-to-z-redis-cache-m38/1788505525737-147957468.png)

---

## 6. Architecture & Components

RedisCacheManager can be configured with a distinct policy for every named cache it manages.

- A shared default configuration applied to every cache unless overridden
- Per cache name overrides such as a shorter TTL for a fast changing cache
- A key prefix strategy controlling how cache names map onto Redis key namespaces
- Serialization settings inherited from the same serializer concepts used by RedisTemplate

| Annotation | Behavior |
|---|---|
| @Cacheable | Returns a cached value or runs and caches the method |
| @CachePut | Always runs the method and refreshes the cached value |
| @CacheEvict | Removes one entry or clears an entire cache |
| @Caching | Combines several caching annotations on one method |

---

## 7. Setup & Configuration

Caching needs to be enabled once and RedisCacheManager configured with any per cache overrides.

**java**

```java
@EnableCaching
@Configuration
public class CacheConfig {

    @Bean
    public RedisCacheManager cacheManager(RedisConnectionFactory factory) {
        RedisCacheConfiguration defaultConfig = RedisCacheConfiguration.defaultCacheConfig()
                .entryTtl(Duration.ofMinutes(10));

        Map<String, RedisCacheConfiguration> overrides = Map.of(
                "products", defaultConfig.entryTtl(Duration.ofHours(1))
        );

        return RedisCacheManager.builder(factory)
                .cacheDefaults(defaultConfig)
                .withInitialCacheConfigurations(overrides)
                .build();
    }
}
```

Every cache gets a ten minute default TTL except the products cache which is configured to live for a full hour.

---

## 8. Basic Implementation

A service method becomes cached by adding a single annotation naming the cache and the key.

**java**

```java
@Service
public class ProductService {

    @Cacheable(value = "products", key = "#productId")
    public Product findProduct(String productId) {
        return productRepository.findById(productId).orElseThrow();
    }

    @CacheEvict(value = "products", key = "#product.id")
    public void updateProduct(Product product) {
        productRepository.save(product);
    }
}
```

findProduct is cached under the products cache and updateProduct evicts that same entry whenever the product changes.

---

## 9. Advanced Concepts

Caching annotations support customization beyond a plain method level cache.

### 9.1 Custom Key Generation

A SpEL key expression or a custom KeyGenerator bean can build a composite key from several method arguments.

### 9.2 Conditional Caching

The condition and unless attributes let a method skip caching entirely for certain arguments or certain results.

![A custom key generator building a composite key while a condition expression decides whether caching should apply at all](../images/spring-boot-microservices-a-to-z-redis-cache-m38/1788505526535-468985282.png)

---

## 10. Practical / Real-World Usage

Annotation driven caching fits naturally onto read heavy service methods across a typical application.

- A product catalog lookup cached to avoid repeated database queries
- An expensive computation cached so it only runs once per unique input
- An update method evicting the matching cache entry to prevent stale reads
- A reporting endpoint using a short TTL cache to reduce load during traffic spikes

![A microservice using Redis Cache for a product catalog an expensive computation and eviction on update](../images/spring-boot-microservices-a-to-z-redis-cache-m38/1788505527233-69379961.png)

---

## 11. Error Handling & Troubleshooting

Most Redis Cache bugs come from a proxy limitation or a forgotten eviction.

| Problem | Likely Cause | Fix |
|---|---|---|
| Caching annotation seems to do nothing | The annotated method was called from within the same class bypassing the proxy | Call the cached method through an injected bean reference rather than self invocation |
| Stale data returned after an update | The write path never evicted or updated the matching cache entry | Add CacheEvict or CachePut alongside the update method |
| Two different arguments hit the same cache entry | The key expression did not include every argument that affects the result | Include every relevant argument in the key expression or key generator |
| Cache entries never expire | No TTL was configured for that cache name | Set an explicit entryTtl on the cache configuration |

> **Note**
> 
> Spring's AOP based proxy only intercepts calls that arrive from outside the bean. A method calling another cached method on itself bypasses the proxy entirely and the caching annotation has no effect on that internal call.

---

## 12. Testing Performance & Security

### Testing

Test that a cache miss executes the real method and a subsequent call returns the cached value without executing it again.

### Performance

A well tuned cache turns a repeated expensive operation into a fast Redis read cutting real load off the underlying data source.

### Security

Avoid caching a result that embeds one user's private data under a key another user could guess or access.

---

## 13. Best Practices

- Always pair a cache read annotation with a matching evict or put on the write path
- Set a TTL on every cache to bound how long stale data can survive at worst
- Include every argument that affects the result inside the cache key
- Call cached methods through an injected bean rather than through self invocation
- Use a distinct cache name per logical dataset so eviction can stay targeted

### Key Takeaway

1. Redis Cache uses Spring's caching abstraction backed by Redis through RedisCacheManager
2. Cacheable CachePut and CacheEvict cover read update and removal of cache entries declaratively
3. The underlying proxy intercepts external calls only so self invocation bypasses caching
4. Per cache TTL and key configuration keep different datasets cached with different policies

