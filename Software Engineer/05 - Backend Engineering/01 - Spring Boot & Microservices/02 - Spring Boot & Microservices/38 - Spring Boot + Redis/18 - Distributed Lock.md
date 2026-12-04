# Distributed Lock

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-distributed-lock

*A distributed lock lets only one instance across a whole cluster hold exclusive access to a critical section at any given time.*

![Three application instances competing for the same lock key where only one succeeds and the rest wait](../images/spring-boot-microservices-a-to-z-distributed-lock/1788506927439-348500469.png)

---

## 1. What is a Distributed Lock?

A distributed lock coordinates exclusive access to a resource across multiple separate application instances.

Redis commonly implements this using a SET command with the NX option so only one client can create the lock key at a time.

A TTL on the lock key ensures it eventually releases even if the holder crashes before releasing it explicitly.

> 💡 **Definition**
> 
> A distributed lock is a coordination primitive that grants exclusive access to one instance at a time across a whole cluster rather than just within a single process. SET with the NX option atomically creates the lock key only if it does not already exist. A TTL attached to that key guarantees the lock eventually expires even if the holder never releases it.

---

## 2. Why Distributed Lock Matters

A normal Java lock only coordinates threads within one process and does nothing across separate instances.

Many operations such as running a scheduled job exactly once need coordination across the entire cluster instead.

### What Distributed Lock Enables

- Exactly one instance running a scheduled task instead of every replica running it
- Safe coordination around a shared resource that multiple instances could otherwise corrupt
- Automatic release through a TTL even if the lock holder crashes unexpectedly
- A simple building block for leader election across a cluster

---

## 3. Analogy: The Single Bathroom Key

A single bathroom key grants access to exactly one person at a time no matter how many people are waiting outside.

> 💡 **Analogy**
> 
> A shared office bathroom has exactly one key hanging by the door. Whoever takes the key gets exclusive access and everyone else waits until that key comes back. A distributed lock behaves the same way across a cluster of instances. Only the instance holding the lock key runs the critical section and every other instance waits or retries until it becomes available again.

![One person taking a single bathroom key for exclusive access while another person waits outside for it to become available](../images/spring-boot-microservices-a-to-z-distributed-lock/1788506928461-855103421.png)

---

## 4. Core Concepts

A safe distributed lock needs both a careful acquire step and an equally careful release step.

### 4.1 Acquiring A Lock

SET with the key value NX and PX options atomically creates a lock key with a unique owner token and an expiry in one step.

### 4.2 Releasing A Lock Safely

A release must delete the key only if it still holds this instance's own owner token which requires a small Lua script to run atomically.

![Acquiring a lock atomically with SET NX PX and releasing it safely through a compare and delete Lua script](../images/spring-boot-microservices-a-to-z-distributed-lock/1788506929194-649940985.png)

---

## 5. How It Works

The whole pattern rests on SET NX being a single atomic operation on the Redis server.

1. An instance attempts SET on the lock key with NX and a TTL attached
2. A successful SET means that instance now holds the lock exclusively
3. A failed SET means another instance already holds the lock so this one waits or retries
4. The lock holder releases the key explicitly or lets the TTL expire it automatically

![A lock request either succeeding and running the critical section or finding the lock already held and waiting](../images/spring-boot-microservices-a-to-z-distributed-lock/1788506929909-53068691.png)

---

## 6. Architecture & Components

A production grade lock needs a few more pieces than a single SET NX call.

- A unique owner token per lock attempt so a release only ever removes a lock this instance truly holds
- A TTL long enough to cover normal work but short enough to recover quickly from a crash
- A Lua script for release so the compare and delete happens as one atomic step
- A library such as Redisson for advanced needs like auto extension and the RedLock algorithm

| Aspect | Simple SET NX Lock | Redisson Managed Lock |
|---|---|---|
| Setup effort | Minimal manual code | Library handles the details |
| Auto extension | Not built in | Watchdog extends TTL automatically |
| Safety | Requires careful manual release logic | Built in safe release handling |
| Best fit | Simple short critical sections | Long running or high stakes locking |

---

## 7. Setup & Configuration

A basic lock needs no special configuration beyond the standard Redis starter dependency.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

StringRedisTemplate is enough to implement acquire and release directly without any extra library.

---

## 8. Basic Implementation

A lock service wraps the SET NX acquire call and a script based safe release together.

**java**

```java
@Service
public class LockService {

    private final StringRedisTemplate redisTemplate;

    public LockService(StringRedisTemplate redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public boolean tryLock(String lockKey, String owner, Duration ttl) {
        Boolean acquired = redisTemplate.opsForValue().setIfAbsent(lockKey, owner, ttl);
        return Boolean.TRUE.equals(acquired);
    }

    public void unlock(String lockKey, String owner) {
        String script = "if redis.call('get', KEYS[1]) == ARGV[1] then return redis.call('del', KEYS[1]) else return 0 end";
        redisTemplate.execute(new DefaultRedisScript<>(script, Long.class), List.of(lockKey), owner);
    }
}
```

tryLock acquires the lock atomically and unlock only deletes it when the stored owner still matches the caller.

---

## 9. Advanced Concepts

Long running critical sections and stricter safety needs push beyond a plain SET NX lock.

### 9.1 Watchdog Auto Extension

A background watchdog thread extends a held lock's TTL periodically so a still running task never loses its lock mid work.

### 9.2 The RedLock Algorithm

RedLock acquires the same lock across several independent Redis nodes and only considers it held when a majority agree which reduces single node failure risk.

![A release checking the stored owner token before deleting the lock key so it never removes a lock it does not truly own](../images/spring-boot-microservices-a-to-z-distributed-lock/1788506930616-763337661.png)

---

## 10. Practical / Real-World Usage

Distributed locks show up anywhere exactly once behavior matters across a horizontally scaled cluster.

- Guarding a scheduled job so only one replica runs it on each trigger
- Protecting an inventory decrement so two concurrent orders cannot both claim the last unit
- Coordinating leader election so only one instance performs a leader only responsibility
- Serializing access to an external resource that cannot handle concurrent requests safely

![A microservice cluster using a distributed lock to guard a scheduled job inventory decrement and leader election](../images/spring-boot-microservices-a-to-z-distributed-lock/1788506931294-731082375.png)

---

## 11. Error Handling & Troubleshooting

Most distributed lock bugs come from an unsafe release or a TTL mismatched to real work duration.

| Problem | Likely Cause | Fix |
|---|---|---|
| A lock never releases and blocks every other instance | The lock key was created without a TTL and the holder crashed | Always attach a TTL so the lock is guaranteed to expire eventually |
| One instance accidentally releases another instance's lock | The release call deleted the key without checking the owner token | Always compare the owner token atomically before deleting in the release script |
| Work finishes but the lock expires early mid task | The TTL was shorter than the actual critical section duration | Increase the TTL or add a watchdog that extends it while work continues |
| Two instances both believe they hold the lock briefly | Clock drift or network delay caused an edge case around expiry | Use a proven library like Redisson for high stakes locking scenarios |

> **Note**
> 
> A lock TTL that is too short risks two instances running the same critical section at once. A TTL that is too long risks a long stall if the actual holder crashes. Choosing a sensible TTL is a real tradeoff worth measuring against actual task duration.

---

## 12. Testing Performance & Security

### Testing

Test lock contention with multiple concurrent instances to confirm only one ever enters the critical section at a time.

### Performance

A single SET NX call is extremely fast but a lock still adds coordination overhead compared to no locking at all.

### Security

Ensure lock keys cannot be guessed or forged by an untrusted caller since a fake release could break the coordination guarantee.

---

## 13. Best Practices

- Always attach a TTL to a lock key so it cannot become permanently stuck
- Always release using a compare and delete script rather than a plain DEL call
- Choose a TTL based on realistic worst case task duration rather than a guess
- Use a proven library such as Redisson for anything beyond simple short lived locking
- Keep the critical section as short as possible to minimize lock contention

### Key Takeaway

1. A distributed lock grants exclusive access to one instance across an entire cluster
2. SET with NX and a TTL provides an atomic and self expiring lock acquisition
3. A safe release always verifies ownership before deleting the lock key
4. Watchdog extension and RedLock cover more demanding locking scenarios beyond the basic pattern

