# Redis

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-redis

*Redis is an in memory data store commonly used as a fast shared cache across multiple application instances.*

![Two separate service instances both reading from and writing to a shared Redis store resulting in consistent cached data](../images/spring-boot-microservices-a-to-z-redis/1788694680427-169169054.png)

---

## 1. What is Redis?

Redis is an in memory key value store known for extremely low latency reads and writes.

Unlike the simple in process cache covered in the previous topic Redis lives outside the application as its own service.

Every application instance connects to the same Redis instance and shares exactly the same cached data.

Spring Data Redis and Spring's cache abstraction both integrate with Redis directly.

Redis is also commonly used for session storage rate limiting and lightweight message queues beyond plain caching.

> 💡 **Definition**
> 
> Redis is an in memory data store that provides very fast shared access to cached data across every instance of an application.

---

## 2. Why Redis Matters

A simple in memory cache is private to a single application instance and gets wiped away on every restart.

Redis solves both problems by giving every instance access to the exact same shared long lived cache.

### What Redis Provides

- Cache data shared consistently across every application instance
- Cached data that survives an individual application restart
- Very low latency reads and writes measured in single digit milliseconds
- Built in support for expiration counters and several other useful data structures

---

## 3. Analogy: A Shared Whiteboard Instead Of Private Notebooks

A shared whiteboard visible to an entire team beats everyone keeping the same information in their own private notebook.

> 💡 **Analogy**
> 
> A team where every member keeps their own private notebook of notes ends up with inconsistent and duplicated information. One shared whiteboard visible to the whole team fixes that immediately. Anyone can write an update and everyone else instantly sees the exact same current information. Redis plays the role of that shared whiteboard for a group of application instances. Instead of each instance keeping its own private cache every instance reads and writes the exact same shared store.

![One instance writing to a shared whiteboard while another instance reads it so everyone sees the same data](../images/spring-boot-microservices-a-to-z-redis/1788694681043-280348590.png)

---

## 4. Core Concepts

A handful of pieces make up a typical Redis integration in Spring Boot.

### 4.1 Lettuce Client

Lettuce is the default reactive Redis client Spring Boot uses to connect to a Redis instance.

### 4.2 RedisCacheManager

This CacheManager implementation backs Spring's caching annotations with Redis instead of a plain in memory map.

### 4.3 Time To Live

Every cached entry in Redis can carry its own expiration time after which it disappears automatically.

### 4.4 Serialization

Values stored in Redis need to be serialized into bytes and Spring Data Redis supports several serialization strategies.

---

## 5. How It Works

A cached lookup backed by Redis moves through a familiar but network aware sequence.

1. A request calls a method annotated with @Cacheable using the Redis backed CacheManager
2. Spring computes the cache key and checks Redis over the network for that key
3. On a cache hit Redis returns the stored value which gets deserialized back into an object
4. On a cache miss the method runs and its result is serialized and stored in Redis with a time to live
5. Any other application instance can immediately read that exact same cached value
6. The entry expires automatically once its time to live elapses

---

## 6. Architecture & Components

A Redis backed caching setup involves a few extra moving parts compared to a simple in memory cache.

- The Redis server itself running as its own process or managed service
- The Lettuce client library managing the network connection
- RedisCacheManager translating Spring's cache annotations into Redis operations
- A serializer converting Java objects into the bytes Redis actually stores

| In Memory Cache | Redis Cache |
|---|---|
| Private to one application instance | Shared across every application instance |
| Lost on every application restart | Survives an application restart |
| No network cost | Small network round trip cost per lookup |

---

## 7. Setup & Configuration

Switching Spring's cache abstraction to Redis is mostly a configuration change.

**yaml**

```yaml
spring:
  cache:
    type: redis
  data:
    redis:
      host: localhost
      port: 6379
  cache:
    redis:
      time-to-live: 600000
```

Setting spring.cache.type to redis is enough for @Cacheable annotations to start using Redis instead of a plain in memory map.

---

## 8. Basic Implementation

Existing caching annotations from the previous topic work without any code changes once Redis is configured.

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
}
```

This is the exact same method from the previous topic. The only change needed to back it with Redis lives entirely in configuration.

---

## 9. Advanced Concepts

Two topics matter once Redis moves beyond a single simple cache into serious production use.

### 9.1 Choosing A Serializer

The default JDK serializer is slow and not human readable. A JSON based serializer such as GenericJackson2JsonRedisSerializer is usually a better production choice.

### 9.2 Connection Pooling For Redis

Just like a database Redis benefits from a properly sized connection pool rather than opening a new connection per operation.

---

## 10. Practical / Real-World Usage

Picture a service running five instances behind a load balancer that all need consistent cached product data.

- Each instance previously kept its own private in memory cache leading to inconsistent responses
- The team switches spring.cache.type to redis pointing every instance at the same Redis server
- All five instances now see exactly the same cached product data at all times
- A product update from any instance evicts the shared entry and every instance sees the fresh value on the next read

---

## 11. Error Handling & Troubleshooting

Redis related issues tend to fall into connectivity or serialization related categories.

| Problem | Likely Cause | Fix |
|---|---|---|
| Cached values fail to deserialize | The stored object's class changed since it was cached | Clear the affected keys or version the cache key scheme |
| Connection refused errors to Redis | Redis is unreachable or misconfigured host or port | Verify network access and the configured host and port |
| Cache grows unexpectedly large | No time to live is set on cached entries | Configure a sensible time-to-live for every cache |

> **Note**
> 
> Always set a time-to-live on Redis backed caches so a forgotten eviction path cannot cause unbounded growth.

---

## 12. Testing Performance & Security

### Testing

Use a lightweight Redis test container in integration tests rather than mocking the cache entirely.

### Performance

Redis adds a small network round trip compared to an in memory cache but easily pays for itself through shared consistency.

### Security

Secure Redis with authentication and network restrictions since an exposed Redis instance can leak cached application data.

---

## 13. Best Practices

- Prefer a JSON based serializer over the default JDK serializer
- Always configure a time-to-live on cached entries
- Size the Redis connection pool based on real concurrent demand
- Secure Redis with authentication and restricted network access
- Use Redis whenever cached data needs to be shared consistently across instances

### Key Takeaway

1. Redis provides a fast shared cache visible to every application instance
2. It extends the caching abstraction covered in the previous topic to a distributed setting
3. Serialization choice and time-to-live configuration both matter for production use
4. Redis is also commonly used well beyond caching for sessions and rate limiting

