# Redis Fundamentals

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-redis-fundamentals

*Redis is an in memory data store that answers reads and writes in sub millisecond time by keeping everything resident in RAM.*

![An application server talking to a Redis client backed by an in memory store delivering a sub millisecond response](../images/spring-boot-microservices-a-to-z-redis-fundamentals/1788504087537-868834897.png)

---

## 1. What is Redis?

Redis is an open source in memory data structure store commonly used as a cache session store and lightweight message broker.

Because data lives in RAM rather than on disk Redis answers most operations in well under a millisecond.

It supports several native data structures beyond simple key value pairs including lists sets and sorted sets.

> 💡 **Definition**
> 
> Redis is an in memory data structure store that can act as a cache a database or a message broker. Its name stands for Remote Dictionary Server. Every value lives in memory by default giving it extremely low latency compared to a traditional disk backed database.

---

## 2. Why Redis Matters

A relational or document database that lives on disk cannot match the raw latency of a store that keeps everything in memory.

For hot frequently accessed data that latency difference becomes the deciding factor in whether a service feels instant or sluggish.

### What Redis Provides

- Sub millisecond latency for reads and writes on in memory data
- Native support for structures like lists sets and sorted sets beyond plain strings
- A shared fast store multiple service instances can all read and write
- Built in expiration making it a natural fit for caching and session data

---

## 3. Analogy: The Desk Notepad

A desk notepad lets someone write and read a note instantly. It is far faster than walking to a filing cabinet.

> 💡 **Analogy**
> 
> Nobody walks to a filing cabinet in another room to jot down a quick reminder. A notepad sitting right on the desk lets someone write and read a note instantly. Redis plays that same role for an application. Instead of reaching all the way to a disk backed database it keeps frequently needed data right at hand in memory.

![A desk notepad letting someone write and read a note instantly far faster than a filing cabinet](../images/spring-boot-microservices-a-to-z-redis-fundamentals/1788504088509-916367330.png)

---

## 4. Core Concepts

Redis commonly plays one of a few distinct roles inside a microservices architecture.

### 4.1 Cache

Redis sits in front of a slower primary database absorbing repeated reads for hot data and reducing load on that database.

### 4.2 Session Store And Message Broker

Redis also commonly holds shared session state across multiple service instances and supports lightweight publish subscribe messaging.

![Redis playing the role of a cache in front of a database a session store and a lightweight message broker each producing a distinct benefit](../images/spring-boot-microservices-a-to-z-redis-fundamentals/1788504089223-848721019.png)

---

## 5. How It Works

Redis processes commands through a single threaded event loop that keeps operations simple and fast.

1. A client sends a command such as GET or SET to Redis
2. The single threaded event loop processes that command
3. The relevant data is looked up or modified directly in memory
4. The response is returned to the client immediately

![A client sending a command processed by a single threaded event loop looking up data in memory and returning a response immediately](../images/spring-boot-microservices-a-to-z-redis-fundamentals/1788504089973-590755063.png)

---

## 6. Architecture & Components

Redis combines an in memory core with optional persistence to disk for durability.

- A single threaded command processing loop avoiding lock contention
- In memory data structures backing every supported command
- Optional RDB snapshotting and AOF logging for durability across restarts
- Replication and clustering support for high availability at scale

| Concern | Redis Approach |
|---|---|
| Speed | All data held in memory by default |
| Durability | Optional RDB snapshots or AOF append only logging |
| Concurrency | Single threaded command processing avoiding locks |

---

## 7. Setup & Configuration

A Spring Boot application connects to Redis through a dedicated starter dependency.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

**yaml**

```yaml
spring:
  data:
    redis:
      host: localhost
      port: 6379
```

---

## 8. Basic Implementation

Once the starter is on the classpath a RedisTemplate bean is auto configured and ready to use.

**java**

```java
@Service
public class ProductCacheService {

    private final StringRedisTemplate redisTemplate;

    public ProductCacheService(StringRedisTemplate redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public void cacheProductName(String productId, String name) {
        redisTemplate.opsForValue().set("product:" + productId, name);
    }
}
```

A colon separated key naming convention like this keeps related keys organized and easy to scan.

---

## 9. Advanced Concepts

Redis offers two distinct persistence strategies with different durability and performance tradeoffs.

### 9.1 RDB Snapshots

RDB writes a point in time snapshot of the dataset producing a smaller file and a faster restart at the cost of losing writes since the last snapshot.

### 9.2 AOF Append Only Log

AOF logs every write operation giving stronger durability guarantees at the cost of a larger file and a slower restart replaying that log.

![A persistence strategy split between RDB point in time snapshots offering a faster restart and AOF append only log offering more durability with a slower restart](../images/spring-boot-microservices-a-to-z-redis-fundamentals/1788504090640-131576590.png)

---

## 10. Practical / Real-World Usage

A product page load shows Redis absorbing repeated reads and sparing the primary database.

- A product page load first checks whether the product is cached in Redis
- A cache hit serves the response directly from Redis in milliseconds
- A cache miss falls back to querying the primary database
- The database result is then cached in Redis for the next request

![A product page load checking Redis first serving from cache on a hit or falling back to the database on a miss and populating the cache for next time](../images/spring-boot-microservices-a-to-z-redis-fundamentals/1788504091305-4112568.png)

---

## 11. Error Handling & Troubleshooting

Most Redis issues in a Spring Boot application come down to connectivity misconfiguration or memory pressure.

| Problem | Likely Cause | Fix |
|---|---|---|
| Application cannot connect to Redis | Host or port configuration does not match the running Redis instance | Verify spring.data.redis host and port against the actual deployment |
| Memory usage grows without bound | Keys are set without any expiration and never get evicted | Set a TTL on cache entries or configure a memory eviction policy |
| Data disappears after a restart | Persistence is disabled and Redis was only holding data in memory | Enable RDB or AOF persistence if durability across restarts matters |
| Slow commands degrade overall Redis performance | A single expensive command such as an unbounded KEYS scan blocks the event loop | Avoid blocking commands in production and use SCAN instead of KEYS |

> **Note**
> 
> Redis processes commands on a single thread by default. One slow command can briefly stall every other client connected to that Redis instance.

---

## 12. Testing Performance & Security

### Testing

Use an embedded or containerized Redis instance in integration tests to exercise real caching behavior without a shared external instance.

### Performance

Redis's biggest performance risk is memory exhaustion so monitor memory usage and set sensible eviction policies.

### Security

Enable authentication and network restrictions on any Redis instance reachable outside a fully trusted internal network.

---

## 13. Best Practices

- Use a clear colon separated key naming convention across the application
- Set an explicit TTL on cache entries rather than letting keys accumulate forever
- Avoid blocking commands like unbounded KEYS in production code
- Enable persistence only if durability across restarts truly matters for the use case
- Monitor memory usage and connection count as core Redis health signals

### Key Takeaway

1. Redis is an in memory data structure store delivering sub millisecond latency
2. It commonly serves as a cache a session store and a lightweight message broker
3. RDB and AOF offer different persistence tradeoffs between speed and durability
4. Caching hot data in Redis meaningfully reduces load on a slower primary database

