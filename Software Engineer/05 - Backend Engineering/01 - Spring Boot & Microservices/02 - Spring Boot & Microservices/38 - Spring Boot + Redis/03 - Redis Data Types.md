# Redis Data Types

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-redis-data-types

*Redis stores more than plain strings under a key and choosing the right data type for each problem is what unlocks its full power.*

![One Redis key able to hold a String List Set Sorted Set or Hash choosing the right structure for the right problem](../images/spring-boot-microservices-a-to-z-redis-data-types/1788504278471-698672612.png)

---

## 1. What are Redis Data Types?

Redis supports several native data types under a key beyond a simple string including lists sets sorted sets and hashes.

Each type comes with its own set of commands optimized for the operations that structure naturally supports.

Choosing the wrong type for a problem either wastes memory or forces awkward application level workarounds.

> 💡 **Definition**
> 
> Redis data types are the distinct structures a key can hold beyond a plain string including List Set Sorted Set and Hash. Each type has its own command set optimized for its natural operations such as ordering uniqueness or ranking. Picking the type that matches the actual problem shape is central to using Redis effectively.

---

## 2. Why Redis Data Types Matter

Using only plain strings for every problem forces an application to serialize and deserialize structured data manually on every access.

Native data types let Redis handle structure directly avoiding that overhead and enabling operations the structure supports natively.

### What Choosing The Right Type Enables

- Native operations like adding a unique member or incrementing a ranked score
- Lower memory overhead than manually serializing structured data into a string
- Commands tailored to exactly the operations a given structure supports
- Clearer more maintainable application code that mirrors the actual data shape

---

## 3. Analogy: The Toolshed

A toolshed holds a hammer for nails a wrench for bolts and a screwdriver for screws. Each tool suits its own job.

> 💡 **Analogy**
> 
> Nobody drives a bolt with a hammer just because the hammer is already in hand. A toolshed holds distinct tools each suited to its own specific job. Redis data types work the same way. A List a Set and a Hash each fit a distinct shape of problem and picking the right one makes the work far easier.

![A toolshed with a hammer for nails a wrench for bolts and a screwdriver for screws each tool suited to its own job](../images/spring-boot-microservices-a-to-z-redis-data-types/1788504279422-929010630.png)

---

## 4. Core Concepts

Each Redis type maps naturally onto one common category of problem.

### 4.1 String List And Set

A String holds a simple value a List holds an ordered sequence and a Set holds unique unordered membership.

### 4.2 Sorted Set And Hash

A Sorted Set ranks members by a numeric score while a Hash stores a structured record of named fields under one key.

![Choosing a type based on the problem shape where simple values need String ordered sequences need List unique membership needs Set ranked data needs Sorted Set and structured records need Hash](../images/spring-boot-microservices-a-to-z-redis-data-types/1788504280188-270312918.png)

---

## 5. How It Works

Every key in Redis carries an internal type and commands are checked against that type before running.

1. A command is issued against a specific key
2. Redis checks that key's internal stored type
3. A command matching the key's type executes normally
4. A command that does not match the key's type returns a WRONGTYPE error instead

![A command issued against a key checking its internal type and either executing normally or returning a WRONGTYPE error if the command does not match](../images/spring-boot-microservices-a-to-z-redis-data-types/1788504280870-421907755.png)

---

## 6. Architecture & Components

Redis internally uses memory efficient encodings for small collections that grow as the collection scales up.

- A compact encoding used automatically for small lists sets and hashes
- Automatic promotion to a more general encoding once a collection grows past a threshold
- Type specific commands such as LPUSH for lists and SADD for sets
- A single consistent expiration mechanism applying uniformly across every type

| Type | Natural Use Case |
|---|---|
| String | A simple cached value or counter |
| List | An ordered sequence such as recent activity |
| Set | Unique unordered membership such as tags |
| Sorted Set | Ranked data such as a leaderboard |
| Hash | A structured record with named fields |

---

## 7. Setup & Configuration

No special configuration distinguishes one data type from another beyond the standard Redis starter dependency.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

RedisTemplate exposes a dedicated operations interface for each type such as opsForList and opsForSet.

---

## 8. Basic Implementation

A service can use several different Redis types side by side for different pieces of the same feature.

**java**

```java
@Service
public class ProductActivityService {

    private final RedisTemplate<String, String> redisTemplate;

    public ProductActivityService(RedisTemplate<String, String> redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public void recordView(String productId) {
        redisTemplate.opsForList().leftPush("recent-views", productId);
    }

    public void addTag(String productId, String tag) {
        redisTemplate.opsForSet().add("tags:" + productId, tag);
    }
}
```

recordView uses a List for ordered recent activity while addTag uses a Set for unique unordered tags.

---

## 9. Advanced Concepts

Redis quietly optimizes memory usage for small collections without any application level intervention.

### 9.1 Memory Efficient Small Collection Encoding

A small list set or hash uses a compact internal encoding that saves significant memory compared to a general purpose structure.

### 9.2 Automatic Promotion At Scale

Once a collection grows past a configured threshold Redis automatically promotes it to a more general encoding with no manual intervention needed.

![Memory efficient encodings used for small collections automatically promoted as size grows producing balanced memory usage at any scale](../images/spring-boot-microservices-a-to-z-redis-data-types/1788504281524-667635621.png)

---

## 10. Practical / Real-World Usage

An e-commerce platform shows several Redis types working together to model one product cleanly.

- A product name is cached as a simple String
- Recently viewed products are tracked as a List for order
- Product tags are stored as a Set for uniqueness
- A bestseller ranking uses a Sorted Set while the full product record uses a Hash

![An e-commerce platform storing a product name as a String recent views as a List tags as a Set bestseller ranking as a Sorted Set and a full record as a Hash](../images/spring-boot-microservices-a-to-z-redis-data-types/1788504282337-452408994.png)

---

## 11. Error Handling & Troubleshooting

Data type bugs almost always trace back to a mismatch between a key's actual type and the command applied to it.

| Problem | Likely Cause | Fix |
|---|---|---|
| A command fails with a WRONGTYPE error | The key already holds a different type than the command expects | Use a distinct key name per type or verify the key's existing type first |
| Unexpected memory growth for a small collection | The collection grew past the compact encoding threshold unexpectedly | Review typical collection sizes and tune encoding thresholds if needed |
| Duplicate entries appear in what should be unique data | A List was used where a Set was the correct choice | Switch to a Set when uniqueness is the real requirement |
| Ranking logic becomes overly complex in application code | A List or Set was used where a Sorted Set would express ranking natively | Use a Sorted Set for any data that needs ordering by a score |

> **Note**
> 
> A single Redis key can only ever hold one type at a time. Reusing the same key name for two different logical purposes with two different types will cause command failures.

---

## 12. Testing Performance & Security

### Testing

Test each type's operations against a real or containerized Redis instance to confirm the chosen structure behaves as expected.

### Performance

Choosing the type that matches the actual problem shape usually delivers better performance than forcing a mismatched type to work through extra application logic.

### Security

Validate the size of user controlled collections before writing to Redis to avoid an attacker inflating memory usage through an unbounded list or set.

---

## 13. Best Practices

- Choose the Redis type that naturally matches the problem shape rather than defaulting to String
- Use distinct key names per logical purpose to avoid type conflicts
- Reach for Sorted Set whenever data needs ranking by a numeric score
- Bound the size of any user influenced collection to avoid unexpected memory growth
- Document which type each key holds especially in a codebase with many different Redis usages

### Key Takeaway

1. Redis supports String List Set Sorted Set and Hash types each suited to a distinct shape of problem
2. A key's stored type determines which commands can operate on it successfully
3. Small collections use a memory efficient encoding that automatically scales as they grow
4. Choosing the right type keeps application code simpler and closer to the actual data shape

