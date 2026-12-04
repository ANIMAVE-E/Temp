# Hash

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-hash

*A Redis Hash stores a set of field value pairs under one key acting like a small record nested inside Redis.*

![A client using HSET to store field value pairs inside a Redis Hash key](../images/spring-boot-microservices-a-to-z-hash/1788504994026-292962355.png)

---

## 1. What is a Redis Hash?

A Redis Hash maps field names to values all stored under a single outer key.

It behaves like a small record or object where each field can be read written or removed independently.

Both the field names and the values are strings.

> 💡 **Definition**
> 
> A Redis Hash is a collection of field value pairs stored under one key. HSET writes a field HGET reads one back and HGETALL reads every field at once. Unlike storing a whole record as a single serialized String a Hash lets an application update one field without touching the rest of the record.

---

## 2. Why Hash Matters

Storing a full record as one big String forces a full read and full rewrite for even a tiny change.

A Hash lets an application touch exactly the field that changed and nothing else.

### What Hash Enables

- Partial updates to one field without reading or rewriting the whole record
- A natural mapping onto an object shaped record such as a user profile
- Atomic per field numeric updates using HINCRBY
- Lower memory usage than storing many separate String keys for related fields

---

## 3. Analogy: The Filing Cabinet Folder

A filing cabinet folder holds several labeled sheets. Updating one sheet never disturbs the others.

> 💡 **Analogy**
> 
> A filing cabinet folder holds several labeled sheets such as a name sheet an email sheet and an age sheet. Replacing the email sheet never disturbs the name or age sheets sitting right beside it. A Redis Hash works the same way. Each field is its own labeled sheet inside one folder and updating one leaves every other field untouched.

![A filing cabinet folder holding separate labeled sheets for name email and age representing individual hash fields](../images/spring-boot-microservices-a-to-z-hash/1788504995037-277984067.png)

---

## 4. Core Concepts

Hash operations split into whole field access and field level manipulation.

### 4.1 Set And Get Fields

HSET writes one field HMGET reads several named fields and HGETALL reads every field and value at once.

### 4.2 Field Level Operations

HDEL removes a single field HEXISTS checks whether it exists and HINCRBY changes a numeric field atomically.

![Field access commands reading and writing hash fields while field level commands delete check or increment a single field](../images/spring-boot-microservices-a-to-z-hash/1788504995719-466452656.png)

---

## 5. How It Works

HSET always operates on exactly one field inside the larger map.

1. A client sends HSET with a key a field name and a value
2. Redis locates the hash stored under that key or creates a new empty one
3. A field name not yet present is added to the map
4. A field name that already exists has its value overwritten in place

![HSET adding a new field to a hash map or overwriting the value of an existing field](../images/spring-boot-microservices-a-to-z-hash/1788504996452-652665686.png)

---

## 6. Architecture & Components

Redis picks an internal encoding for a Hash based on its field count and value sizes.

- A listpack encoding used for a small hash with few short fields
- A hashtable encoding used once the hash grows past a configured threshold
- Constant time access to any single field regardless of how many fields exist
- A single TTL applying to the whole hash key rather than to individual fields

| Command | Purpose |
|---|---|
| HSET / HGET | Write or read a single field |
| HMGET / HGETALL | Read several named fields or every field at once |
| HDEL / HEXISTS | Remove a field or check whether it exists |
| HINCRBY | Atomically change a numeric field by a delta |

---

## 7. Setup & Configuration

Hash support needs no configuration beyond the standard Redis starter dependency.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

RedisTemplate exposes Hash operations through its opsForHash interface.

---

## 8. Basic Implementation

A service can store a user profile as a hash and update individual fields as they change.

**java**

```java
@Service
public class UserProfileService {

    private final RedisTemplate<String, String> redisTemplate;

    public UserProfileService(RedisTemplate<String, String> redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public void updateEmail(String userId, String email) {
        redisTemplate.opsForHash().put("user:" + userId, "email", email);
    }

    public Map<Object, Object> profile(String userId) {
        return redisTemplate.opsForHash().entries("user:" + userId);
    }
}
```

updateEmail touches only the email field while profile reads back every field stored for that user.

---

## 9. Advanced Concepts

Hash supports atomic numeric fields and guarded field creation.

### 9.1 Atomic Field Updates With HINCRBY

HINCRBY changes a numeric field such as a view count atomically without a separate read and write step.

### 9.2 Guarded Field Creation With HSETNX

HSETNX writes a field only when it does not already exist which suits assigning a value exactly once such as a referral code.

![A page view incrementing one hash field atomically while a new signup sets a referral code field only if it is missing](../images/spring-boot-microservices-a-to-z-hash/1788504997151-533600014.png)

---

## 10. Practical / Real-World Usage

Hash fits any record shaped piece of data with several related fields.

- A user profile holding name email and preference fields under one key
- A product record holding name price and stock as separate fields
- A shopping cart item holding quantity and price together
- A lightweight configuration object with several named settings

![A microservice using one hash for a user profile another for a product record and another for a cart item all backed by Redis](../images/spring-boot-microservices-a-to-z-hash/1788504997939-446511670.png)

---

## 11. Error Handling & Troubleshooting

Most Hash bugs come from treating a hash like a plain String or forgetting to set an expiry on the whole key.

| Problem | Likely Cause | Fix |
|---|---|---|
| HGET returns null for a field that should exist | The field name has a typo or different casing than what was written | Confirm the exact field name used on write matches the read |
| Individual fields never expire on their own | Redis applies TTL at the key level not per field | Store fields that expire independently as separate String keys instead |
| HINCRBY fails with a value is not an integer error | The target field holds a non numeric string value | Use HINCRBY only on fields that always hold numeric values |
| Whole record disappears unexpectedly | The parent hash key itself expired removing every field at once | Set the TTL intentionally at the level the whole record should live |

> **Note**
> 
> A Hash with zero remaining fields is automatically removed by Redis. Deleting the last field with HDEL deletes the key itself even though HDEL was never called on the key directly.

---

## 12. Testing Performance & Security

### Testing

Test field level reads writes and deletes against a real or containerized Redis instance including the last field removal case.

### Performance

Reading a single field with HGET stays fast at any hash size while HGETALL cost grows with the number of fields returned.

### Security

Avoid storing sensitive fields such as a raw password inside a hash without encryption since any field is readable by anyone with key access.

---

## 13. Best Practices

- Use a Hash for record shaped data instead of serializing the whole thing into one String
- Set the TTL at the key level with a clear understanding it applies to every field
- Use HINCRBY for any numeric field that multiple requests might update concurrently
- Prefer HMGET over multiple separate HGET calls when reading several known fields
- Keep field names short and consistent across every hash of the same record type

### Key Takeaway

1. A Redis Hash stores field value pairs under one key like a small record
2. HSET and HGET operate on a single field while HGETALL reads the whole record
3. HINCRBY and HSETNX give atomic and guarded field level updates
4. A Hash's TTL applies to the whole key so field level expiry needs separate String keys

