# Set

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-set

*A Redis Set stores an unordered collection of unique string members with fast membership checks.*

![A client adding members into a Redis Set with SADD and the key holding only unique values](../images/spring-boot-microservices-a-to-z-set/1788504859165-109122609.png)

---

## 1. What is a Redis Set?

A Redis Set stores a collection of unique string members under one key.

Adding a member that already exists changes nothing since duplicates are automatically rejected.

Members have no defined order and Redis optimizes the structure purely for fast membership testing.

> 💡 **Definition**
> 
> A Redis Set is an unordered collection of unique string members stored under a single key. SADD adds a member SREM removes one and SISMEMBER checks membership in constant time. Redis also supports set algebra operations such as union intersection and difference directly on the server.

---

## 2. Why Set Matters

Many features need to know whether something belongs to a group rather than caring about order.

A Set answers that question in constant time and never stores the same member twice by accident.

### What Set Enables

- Constant time membership checks without scanning a whole collection
- Automatic deduplication with no extra application logic needed
- Server side set algebra such as union intersection and difference
- A natural structure for tags unique visitors and group membership

---

## 3. Analogy: The Guest List

A guest list only ever contains one entry per person no matter how many times someone tries to sign up.

> 💡 **Analogy**
> 
> A guest list at the door only ever holds one entry per person. Trying to write the same name a second time changes nothing on the page. A Redis Set behaves the same way. SADD adds a name once and checking whether someone is on the list is fast enough to do at the door without slowing anyone down.

![A new guest checked against a guest list where an already listed name is ignored and a new name is added once](../images/spring-boot-microservices-a-to-z-set/1788504860119-291229047.png)

---

## 4. Core Concepts

Set operations split into simple membership commands and set algebra commands.

### 4.1 Add Remove And Check Membership

SADD adds members SREM removes members and SISMEMBER checks whether a specific member exists.

### 4.2 Set Algebra

SUNION SINTER and SDIFF combine multiple sets to compute their union intersection or difference.

![Membership commands changing set contents while set algebra commands combine multiple sets into a computed result](../images/spring-boot-microservices-a-to-z-set/1788504860784-735785237.png)

---

## 5. How It Works

Redis relies on an internal hash table to make membership checks fast regardless of set size.

1. A client sends a command such as SADD SREM or SISMEMBER against a key
2. For an add Redis checks whether the member already exists in the hash table
3. An existing member is left untouched while a new member is inserted
4. A membership check performs a direct hash table lookup and returns instantly

![A command checking whether a member already exists before either inserting it or performing a lookup and returning the result](../images/spring-boot-microservices-a-to-z-set/1788504861471-71302997.png)

---

## 6. Architecture & Components

Redis picks an internal encoding for a Set based on its size and the type of its members.

- A listpack encoding used for a small set with short string or integer members
- A hashtable encoding used once the set grows past a configured size threshold
- Constant time add remove and membership check regardless of set size
- Set algebra commands computed entirely on the server without pulling data to the client

| Command | Purpose |
|---|---|
| SADD / SREM | Add or remove one or more members |
| SISMEMBER | Check whether a specific member exists |
| SUNION / SINTER / SDIFF | Combine multiple sets into a computed result |
| SCARD | Return the current number of members |

---

## 7. Setup & Configuration

Set support needs no configuration beyond the standard Redis starter dependency.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

RedisTemplate exposes Set operations through its opsForSet interface.

---

## 8. Basic Implementation

A service can track unique daily visitors and check tag membership using the same Set type.

**java**

```java
@Service
public class VisitorTrackingService {

    private final RedisTemplate<String, String> redisTemplate;

    public VisitorTrackingService(RedisTemplate<String, String> redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public void recordVisitor(String day, String userId) {
        redisTemplate.opsForSet().add("visitors:" + day, userId);
    }

    public boolean visitedToday(String day, String userId) {
        return Boolean.TRUE.equals(redisTemplate.opsForSet().isMember("visitors:" + day, userId));
    }
}
```

recordVisitor adds a user id once per day and visitedToday checks membership without touching a database.

---

## 9. Advanced Concepts

Set supports random sampling and storing the result of a set algebra operation.

### 9.1 Random Sampling With SPOP

SPOP removes and returns one or more random members which is useful for picking a random winner from a pool.

### 9.2 Storing A Computed Result

SINTERSTORE computes an intersection and saves it directly into a new key instead of returning it to the client.

![Two tag sets combined with SINTERSTORE to compute and store the shared tags between them](../images/spring-boot-microservices-a-to-z-set/1788504862203-337940332.png)

---

## 10. Practical / Real-World Usage

A single application often keeps several unrelated Sets side by side.

- A daily unique visitor set used to count distinct users without duplicates
- A tag set attached to each post enabling fast tag based lookups
- A mutual friends feature computed with SINTER between two user sets
- A permission set checked with SISMEMBER before allowing an action

![A microservice using one set for unique visitors another for post tags and another for mutual friends all backed by Redis](../images/spring-boot-microservices-a-to-z-set/1788504862885-491693523.png)

---

## 11. Error Handling & Troubleshooting

Most Set related bugs come from expecting order or forgetting that algebra operations need matching key types.

| Problem | Likely Cause | Fix |
|---|---|---|
| Members appear in a different order each read | A Set has no defined order by design | Use a Sorted Set instead whenever ordering truly matters |
| SUNION or SINTER returns an error | One of the referenced keys holds a non Set type | Confirm every key involved in a set algebra call is a real Set |
| Unexpectedly large memory usage from a set | A very large set stayed in the general hashtable encoding permanently | Consider splitting an extremely large set or expiring old entries |
| SPOP always removes the same members | Application code cached a copy of an earlier random pick | Call SPOP freshly each time rather than reusing an old result |

> **Note**
> 
> Set algebra commands such as SUNION and SINTER read every source set fully before producing a result. Running them against very large sets on every request can add real CPU cost on the Redis server.

---

## 12. Testing Performance & Security

### Testing

Test add remove and membership behavior against a real or containerized Redis instance including set algebra calls.

### Performance

Membership checks stay constant time at any size but algebra operations across very large sets can become a real cost worth monitoring.

### Security

Bound the size of any set populated from user input to prevent an attacker from growing it without limit.

---

## 13. Best Practices

- Use Set only when membership matters and order does not
- Prefer SINTERSTORE over SINTER when the result will be reused repeatedly
- Bound the size of any set fed by user controlled input
- Reach for Sorted Set instead when ranking or ordering is truly needed
- Expire short lived sets such as a daily visitor set with a TTL

### Key Takeaway

1. A Redis Set stores unique unordered members with constant time membership checks
2. SADD SREM and SISMEMBER cover most day to day set operations
3. Server side set algebra like SUNION and SINTER avoids pulling data to the client
4. Set fits tagging unique tracking and membership checks better than List or String

