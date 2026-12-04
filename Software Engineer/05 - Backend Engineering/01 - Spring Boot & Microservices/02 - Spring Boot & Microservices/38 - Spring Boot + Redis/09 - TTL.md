# TTL

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-ttl-m38

*TTL stands for time to live and it controls exactly how long a Redis key stays alive before it is removed automatically.*

![A key set with an expiry counting down to zero before Redis automatically deletes it](../images/spring-boot-microservices-a-to-z-ttl-m38/1788505079143-748213281.png)

---

## 1. What is TTL?

TTL is the remaining number of seconds a key will exist before Redis deletes it on its own.

A key without a TTL lives forever until it is explicitly deleted or overwritten.

TTL can be attached to a key at write time or added later to an existing key.

> 💡 **Definition**
> 
> TTL is the countdown Redis attaches to a key that determines when it should be automatically removed. EXPIRE sets a TTL in seconds and TTL reads back how much time remains. Once the countdown reaches zero Redis deletes the key without any application code needing to intervene.

---

## 2. Why TTL Matters

Temporary data such as a session token or a one time code should never live forever in memory.

TTL removes the need for a separate cleanup job by letting Redis expire the data on its own schedule.

### What TTL Enables

- Automatic memory cleanup with no scheduled job needed
- A natural expiry for session tokens one time codes and short lived locks
- A simple cache invalidation strategy based purely on time
- Predictable memory usage since temporary data cannot accumulate forever

---

## 3. Analogy: The Parking Meter

A parking meter grants permission to park for a fixed window of time and nothing more.

> 💡 **Analogy**
> 
> A parking meter grants permission to park only for a fixed window after a coin is inserted. Once the timer runs out the permission ends automatically with no attendant needed to walk over and revoke it. A Redis key with a TTL behaves the same way. The countdown starts the moment the TTL is set and the key disappears on its own once time runs out.

![A parking meter counting down after a coin is inserted until the parking permission expires automatically](../images/spring-boot-microservices-a-to-z-ttl-m38/1788505080111-19370814.png)

---

## 4. Core Concepts

TTL commands split into setting an expiry and inspecting or removing one.

### 4.1 Setting Expiration

EXPIRE sets a TTL in seconds PEXPIRE sets one in milliseconds and EXPIREAT sets an absolute expiry timestamp.

### 4.2 Checking And Removing Expiration

TTL and PTTL read the remaining time while PERSIST removes the expiry entirely making the key permanent again.

![Commands that set an expiry alongside commands that check the remaining time or remove the expiry entirely](../images/spring-boot-microservices-a-to-z-ttl-m38/1788505080921-644896521.png)

---

## 5. How It Works

Redis removes an expired key through two complementary mechanisms working together.

1. A key is accessed and Redis checks whether its expiry time has already passed
2. An expired key found during access is deleted immediately before returning a result
3. A background cycle periodically samples a batch of keys that carry a TTL
4. Any expired key found during that sweep is deleted even if nothing ever accessed it

![A key checked for expiry on access alongside a background cycle sampling keys and removing any that have already expired](../images/spring-boot-microservices-a-to-z-ttl-m38/1788505081622-859264907.png)

---

## 6. Architecture & Components

Redis combines lazy and active expiration so memory is reclaimed even for keys nobody reads again.

- Lazy expiration that checks a key's TTL the moment it is accessed
- Active expiration that runs on a timer and samples keys carrying a TTL
- A single millisecond precision expiry timestamp stored per key
- Replication of expiry as an explicit delete command sent to replicas

| Command | Purpose |
|---|---|
| EXPIRE / PEXPIRE | Set a TTL in seconds or milliseconds |
| EXPIREAT | Set an absolute expiry timestamp |
| TTL / PTTL | Read remaining time in seconds or milliseconds |
| PERSIST | Remove a key's TTL making it permanent |

---

## 7. Setup & Configuration

TTL support needs no configuration beyond the standard Redis starter dependency.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

RedisTemplate exposes expire and getExpire methods directly on the template for any key regardless of its data type.

---

## 8. Basic Implementation

A service can attach a TTL when writing a value and check the remaining time later.

**java**

```java
@Service
public class OneTimeCodeService {

    private final RedisTemplate<String, String> redisTemplate;

    public OneTimeCodeService(RedisTemplate<String, String> redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public void issueCode(String userId, String code) {
        redisTemplate.opsForValue().set("otp:" + userId, code, Duration.ofMinutes(5));
    }

    public Long remainingSeconds(String userId) {
        return redisTemplate.getExpire("otp:" + userId, TimeUnit.SECONDS);
    }
}
```

issueCode writes a code with a five minute TTL and remainingSeconds reads back exactly how much time is left.

---

## 9. Advanced Concepts

TTL can be renewed on activity and can be removed entirely when a key should become permanent.

### 9.1 Sliding Expiry On Activity

Calling EXPIRE again on every access resets the countdown which keeps an active session alive while an idle one still expires.

### 9.2 Making A Key Permanent With PERSIST

PERSIST strips the TTL from a key that turns out to need permanent storage after all without deleting or rewriting its value.

![A session TTL reset on every request while an idle session with no activity eventually expires on its own](../images/spring-boot-microservices-a-to-z-ttl-m38/1788505082435-145048065.png)

---

## 10. Practical / Real-World Usage

TTL is what makes several common Redis patterns safe to run in production.

- A user session that expires automatically after a period of inactivity
- A one time password that becomes invalid after a short fixed window
- A rate limiter counter that resets naturally once its time window passes
- A temporary distributed lock that releases itself if the holder crashes

![A microservice using TTL on session data an OTP code and a temporary lock all backed by Redis](../images/spring-boot-microservices-a-to-z-ttl-m38/1788505083087-949200993.png)

---

## 11. Error Handling & Troubleshooting

Most TTL bugs come from forgetting to set one or resetting one at the wrong moment.

| Problem | Likely Cause | Fix |
|---|---|---|
| A key lives forever unexpectedly | No TTL was ever attached when the key was written | Always pass an explicit expiry for any data meant to be temporary |
| TTL returns negative two for a key | The key does not exist at all | Confirm the key name is correct before reading its TTL |
| TTL returns negative one for a key | The key exists but carries no expiry | Call EXPIRE if that key should truly be temporary |
| A session expires too soon during active use | The TTL was set once and never renewed on activity | Reset the TTL on every meaningful access to implement sliding expiry |

> **Note**
> 
> Overwriting a key with a plain SET removes its previous TTL unless the SET call itself includes a new expiry. A common bug is updating a cached value and accidentally making it permanent by forgetting to reapply the TTL.

---

## 12. Testing Performance & Security

### Testing

Test both the expiry path and the sliding renewal path against a real or containerized Redis instance.

### Performance

Both lazy and active expiration add negligible overhead and keep memory usage predictable without a separate cleanup job.

### Security

Set a TTL on any sensitive temporary data such as a one time code so it cannot linger in memory past its intended window.

---

## 13. Best Practices

- Always attach a TTL to any key that represents temporary data
- Reapply a TTL after any SET call that might otherwise strip it
- Use sliding expiry for session style keys that should stay alive during activity
- Check TTL return values carefully since negative one and negative two mean different things
- Use PERSIST deliberately rather than letting a TTL silently disappear during an update

### Key Takeaway

1. TTL is the countdown that determines when Redis automatically deletes a key
2. EXPIRE PEXPIRE and EXPIREAT set an expiry while TTL and PTTL read it back
3. Redis combines lazy checks on access with an active background sweep to reclaim expired keys
4. PERSIST removes an expiry entirely turning a temporary key permanent

