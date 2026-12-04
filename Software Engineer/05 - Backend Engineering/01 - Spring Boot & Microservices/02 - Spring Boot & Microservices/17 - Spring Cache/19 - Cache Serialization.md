# Cache Serialization

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-cache-serialization

*Cache serialization converts a Java object into a byte representation before it can leave the JVM and be stored in a distributed cache like Redis.*

![A Java object living in application memory serialized into a byte representation stored safely outside the JVM](../images/spring-boot-microservices-a-to-z-cache-serialization/1788107074991-486288640.png)

---

## 1. What is Cache Serialization?

Cache serialization is the process of converting a Java object into bytes so it can be stored somewhere outside the current JVM process.

This requirement was already flagged in the Redis Cache topic earlier in this module since Redis stores raw bytes rather than live Java objects.

Neither the basic in memory cache nor Caffeine needed this step since their data never leaves the JVM in the first place.

Deserialization is the reverse process reconstructing a usable Java object from those stored bytes whenever an entry is read back.

> 💡 **Definition**
> 
> Cache serialization is the conversion of a Java object into a byte representation so it can be stored outside the JVM and reconstructed later through deserialization.

---

## 2. Why Cache Serialization Matters

A distributed cache like Redis has no concept of a live Java object and can only store raw bytes.

The choice of serialization format directly affects portability readability and how gracefully the system handles a changing class definition over time.

### What Understanding Serialization Provides

- A clear picture of how an object crosses the JVM boundary into Redis
- Awareness of the trade offs between Java native and JSON serialization
- Insight into why a class change can silently break existing cached data
- The final piece of context before the practical Redis Integration topic at the end of this module

---

## 3. Analogy: Shipping Furniture Overseas

Think of cache serialization like disassembling a piece of furniture into a flat pack to fit inside a shipping container and then reassembling it exactly at the destination once it arrives.

> 💡 **Analogy**
> 
> Furniture cannot cross the ocean fully assembled. It has to be flat packed to fit the container and then carefully reassembled at the destination. A Java object crossing into Redis goes through that exact same disassemble and reassemble journey.

![Furniture disassembled into a flat pack fitting into a shipping container and reassembled exactly at the destination](../images/spring-boot-microservices-a-to-z-cache-serialization/1788107075574-961268463.png)

---

## 4. Core Concepts

Two common serialization formats cover most real world use in Spring caching.

### 4.1 Java Native Serialization

Java native serialization requires the cached class to implement Serializable and produces a binary format readable only by Java itself.

### 4.2 JSON Serialization

JSON serialization produces a readable text based format that is portable and readable by systems outside the Java ecosystem entirely.

### 4.3 Deserialization On Read

Deserialization reverses whichever format was used converting stored bytes back into a usable Java object on every read.

![Core serialization ideas including Java native serialization requiring Serializable JSON serialization being more portable and deserialization reversing the process on read](../images/spring-boot-microservices-a-to-z-cache-serialization/1788107076152-739932682.png)

---

## 5. How It Works

The configured serializer runs transparently on every write and read against Redis.

1. A Redis cache write is called with a Java object
2. The configured serializer converts that object into bytes
3. Those bytes are stored in Redis
4. A later read reverses the process turning the stored bytes back into a usable object

![A Redis cache write converted to bytes by a configured serializer stored in Redis with a later read reversing the process](../images/spring-boot-microservices-a-to-z-cache-serialization/1788107076802-949907031.png)

---

## 6. Architecture & Components

Serialization is configured directly on the RedisCacheManager.

- RedisCacheManager accepting a configured serializer
- JdkSerializationRedisSerializer as the default Java native implementation
- GenericJackson2JsonRedisSerializer as the common JSON based alternative
- Redis Integration covered as the final topic in this module tying everything together

| Format | Readability | Portability |
|---|---|---|
| Java native serialization | Binary and not human readable | Java only |
| JSON serialization | Human readable text | Cross language compatible |

---

## 7. Setup & Configuration

A JSON serializer is configured explicitly rather than relying on the default Java native implementation.

**java**

```java
RedisCacheConfiguration.defaultCacheConfig().serializeValuesWith(RedisSerializationContext.SerializationPair.fromSerializer(new GenericJackson2JsonRedisSerializer()));
```

This switches the value serializer to a JSON based implementation producing readable portable storage rather than the default Java native binary format.

---

## 8. Basic Implementation

The exact same cache annotations remain unaffected by the choice of serializer.

**java**

```java
@Cacheable("products")
public Product findById(Long id) { return productRepository.findById(id).orElseThrow();
}
```

This method behaves identically regardless of whether Java native or JSON serialization is configured underneath since serialization happens transparently.

---

## 9. Advanced Concepts

A changing class definition introduces a real risk for whatever data was already cached before that change.

### 9.1 The Schema Evolution Problem

When a cached class definition changes after a new deployment the old serialized bytes already sitting in Redis were written for the previous class shape.

### 9.2 Deserialization Failures

Attempting to deserialize those old bytes into the new class shape can fail outright requiring a careful schema evolution strategy such as clearing affected caches during a deployment.

![A cached class definition changing after deployment with old serialized bytes still stored causing deserialization to fail requiring a schema evolution strategy](../images/spring-boot-microservices-a-to-z-cache-serialization/1788107077420-589461785.png)

---

## 10. Practical / Real-World Usage

A product object cached with JSON serialization shows the portability benefit directly.

- A product object is cached in Redis
- A JSON serializer is used instead of the default Java native implementation
- The resulting stored data is human readable during debugging
- The same cached data remains accessible even from a non Java system reading Redis directly

![A product object cached in Redis using a JSON serializer instead of Java native producing readable cross language compatible storage](../images/spring-boot-microservices-a-to-z-cache-serialization/1788107078002-896423638.png)

---

## 11. Error Handling & Troubleshooting

Most cache serialization related problems come from class changes or format mismatches.

| Problem | Likely Cause | Fix |
|---|---|---|
| Deserialization exceptions appear after a deployment | A cached class definition changed since the data was originally stored | Clear affected caches as part of the deployment as covered in the advanced section |
| A cached class fails to serialize at all | The class does not implement Serializable under Java native serialization | Implement Serializable or switch to JSON serialization as shown earlier |
| Cached data cannot be inspected directly in Redis | Java native serialization produces an unreadable binary format | Switch to JSON serialization for readable storage as shown earlier |
| A non Java system cannot read the cached data | Java native serialization is Java only and not cross language compatible | Use JSON serialization for cross language compatibility |

> **Note**
> 
> Prefer JSON serialization over Java native serialization for most cases. It is more readable more portable and less brittle when a class definition eventually changes.

---

## 12. Testing Performance & Security

### Testing

Verify that an object serialized and stored can be deserialized back correctly especially after any change to its class definition.

### Performance

JSON serialization typically adds a small overhead compared to Java native serialization though this is usually negligible next to the network cost for Redis.

### Security

Java native serialization has known deserialization vulnerabilities in the broader Java ecosystem making JSON serialization the generally safer default choice.

---

## 13. Best Practices

- Prefer JSON serialization over Java native serialization by default
- Plan for schema evolution whenever a cached class definition might change
- Clear affected caches deliberately during a deployment that changes a cached class shape
- Verify serialization and deserialization work correctly as part of routine testing
- Avoid Java native serialization given its known security considerations

### Key Takeaway

1. Cache serialization converts a Java object into bytes to leave the JVM
2. JSON serialization is generally more portable readable and safer than Java native
3. A changing class definition can break deserialization for already cached data
4. This completes the theoretical foundation before the practical Redis Integration topic next

