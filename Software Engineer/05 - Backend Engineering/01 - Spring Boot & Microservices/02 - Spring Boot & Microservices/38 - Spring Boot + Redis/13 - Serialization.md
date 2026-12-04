# Serialization

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-serialization-m38

*Serialization is the process that converts a Java object into bytes before Redis stores it and back into an object when it is read.*

![A Java object serialized into bytes for Redis storage and deserialized back into an object on read](../images/spring-boot-microservices-a-to-z-serialization-m38/1788505426760-500305634.png)

---

## 1. What is Serialization?

Redis only ever stores raw bytes and has no concept of a Java class or object.

Serialization converts an object into bytes on write and reconstructs it from those bytes on read.

Spring Data Redis abstracts this conversion behind a single RedisSerializer interface.

> 💡 **Definition**
> 
> Serialization is the conversion between a Java object and the byte representation Redis truly stores. RedisSerializer defines two methods serialize and deserialize that every concrete implementation must provide. The serializer chosen for keys and values directly determines how data looks inside Redis and how safely it can be read back.

---

## 2. Why Serialization Matters

The wrong serializer choice can make keys unreadable in tooling or silently break compatibility between services.

Picking the right strategy up front avoids painful migrations once real data already exists in Redis.

### What Serialization Choice Affects

- Whether keys and values stay human readable when inspected with redis-cli
- How much storage space each stored value consumes
- Whether two different services can safely read data written by each other
- Whether deserializing untrusted data introduces a security risk

---

## 3. Analogy: The Shipping Container

Goods get packed into a standard container for shipping and unpacked back into their original form on arrival.

> 💡 **Analogy**
> 
> A shipping container lets goods travel safely between two points as long as both ends agree on how the container was packed. Goods get packed in at the origin and the exact same goods come back out at the destination. Serialization plays that same role for Redis. An object is packed into bytes on the way in and unpacked back into the same object on the way out.

![Goods packed into a shipping container transported and then unpacked back into their original form at the destination](../images/spring-boot-microservices-a-to-z-serialization-m38/1788505427943-331218697.png)

---

## 4. Core Concepts

Spring Data Redis centers serialization around one interface with several ready made implementations.

### 4.1 The RedisSerializer Interface

RedisSerializer defines a serialize method that turns an object into bytes and a deserialize method that reverses it.

### 4.2 Built In Implementations

Spring Data Redis ships several ready made serializers covering plain text JSON and raw Java serialization.

![The RedisSerializer interface with several built in implementations covering different serialization strategies](../images/spring-boot-microservices-a-to-z-serialization-m38/1788505428756-973520777.png)

---

## 5. How It Works

Every read and write through RedisTemplate passes through the configured serializer transparently.

1. A write call passes the target object to the configured serializer
2. The serialize method converts that object into a byte array
3. Those bytes are sent to Redis and stored under the given key
4. A later read call fetches the bytes and passes them through deserialize to rebuild the object

![A write serializing an object into bytes for storage and a read deserializing those bytes back into an object](../images/spring-boot-microservices-a-to-z-serialization-m38/1788505429599-704035533.png)

---

## 6. Architecture & Components

Each built in serializer trades off readability compactness and compatibility differently.

- StringRedisSerializer encodes text using a configured charset with no extra structure
- GenericJackson2JsonRedisSerializer encodes any object as JSON including its class information
- JdkSerializationRedisSerializer uses raw Java serialization producing binary output
- GenericToStringSerializer converts an object to and from a String using a converter

| Serializer | Format | Best Fit |
|---|---|---|
| StringRedisSerializer | Plain text | Simple string keys and values |
| GenericJackson2JsonRedisSerializer | JSON | Complex objects and DTOs |
| JdkSerializationRedisSerializer | Binary | Legacy Java Serializable objects |
| GenericToStringSerializer | Text via converter | Enum or simple value types |

---

## 7. Setup & Configuration

A serializer is assigned directly on the RedisTemplate bean rather than through a separate property.

**java**

```java
@Bean
public RedisTemplate<String, Object> redisTemplate(RedisConnectionFactory factory) {
    RedisTemplate<String, Object> template = new RedisTemplate<>();
    template.setConnectionFactory(factory);
    template.setKeySerializer(new StringRedisSerializer());
    template.setValueSerializer(new GenericJackson2JsonRedisSerializer());
    return template;
}
```

Keys stay plain text while values are stored as readable JSON with this configuration.

---

## 8. Basic Implementation

A custom RedisSerializer can be written when neither text nor JSON fits a specific need.

**java**

```java
public class CompactUserIdSerializer implements RedisSerializer<Long> {

    @Override
    public byte[] serialize(Long value) {
        return value == null ? new byte[0] : value.toString().getBytes(StandardCharsets.UTF_8);
    }

    @Override
    public Long deserialize(byte[] bytes) {
        if (bytes == null || bytes.length == 0) {
            return null;
        }
        return Long.valueOf(new String(bytes, StandardCharsets.UTF_8));
    }
}
```

This custom serializer stores a numeric id as compact text instead of pulling in a general purpose JSON serializer for one field.

---

## 9. Advanced Concepts

JSON serialization needs extra care once polymorphic types enter the picture.

### 9.1 Polymorphic Type Handling

GenericJackson2JsonRedisSerializer embeds class type information in the JSON so a base type reference can be restored to its exact original subtype.

### 9.2 Choosing A Serializer Per Field

RedisTemplate allows different serializers for keys values and hash fields letting each slot use the format that fits it best.

![A base type reference serialized with embedded class information so the exact original subtype can be restored later](../images/spring-boot-microservices-a-to-z-serialization-m38/1788505430368-891234477.png)

---

## 10. Practical / Real-World Usage

Real applications frequently combine several serialization strategies within one Redis deployment.

- Plain text keys and simple values handled by StringRedisSerializer
- Cached DTOs and complex response objects handled by a JSON serializer
- Legacy data migrated from an older JDK serialized format during a transition period
- A custom compact serializer for a specific high volume key pattern

![A microservice storing plain text keys cached DTOs and legacy binary data through different serialization strategies in Redis](../images/spring-boot-microservices-a-to-z-serialization-m38/1788505431205-376848243.png)

---

## 11. Error Handling & Troubleshooting

Most serialization bugs surface only after a class shape or serializer choice changes.

| Problem | Likely Cause | Fix |
|---|---|---|
| Deserialization throws after a code deployment | A cached object's class no longer matches its previous field shape | Version cache keys or clear old entries after an incompatible model change |
| Unreadable binary values in redis-cli | JdkSerializationRedisSerializer is being used where readability matters | Switch to StringRedisSerializer or a JSON serializer for that key type |
| Deserializing into the wrong subtype | Type information was not embedded during serialization | Use GenericJackson2JsonRedisSerializer so type metadata travels with the JSON |
| Untrusted binary input triggers unexpected object creation | Raw JDK deserialization was applied to attacker influenced bytes | Avoid JdkSerializationRedisSerializer for any value derived from untrusted input |

> **Note**
> 
> JdkSerializationRedisSerializer relies on native Java deserialization which is a well known source of security vulnerabilities when applied to untrusted data. Prefer JSON or text based serializers for anything reachable by external input.

---

## 12. Testing Performance & Security

### Testing

Test a full serialize then deserialize round trip for every object type stored in Redis to catch shape mismatches early.

### Performance

JSON serialization costs more CPU than plain text but stays far cheaper than a database round trip for cached data.

### Security

Avoid raw Java deserialization for any value that could be influenced by external input and prefer a JSON based serializer instead.

---

## 13. Best Practices

- Use StringRedisSerializer for keys so they stay readable in Redis tooling
- Use GenericJackson2JsonRedisSerializer for complex objects that need type safety
- Avoid JdkSerializationRedisSerializer for anything touching untrusted input
- Write a custom serializer only when the built in options are a genuine mismatch
- Keep serializer configuration consistent for any key range shared across services

### Key Takeaway

1. Serialization converts an object into bytes for Redis and back into an object on read
2. RedisSerializer defines a simple contract with several ready made implementations
3. JSON serialization suits complex objects while StringRedisSerializer suits plain text
4. Raw Java serialization should be avoided for anything reachable by untrusted input

