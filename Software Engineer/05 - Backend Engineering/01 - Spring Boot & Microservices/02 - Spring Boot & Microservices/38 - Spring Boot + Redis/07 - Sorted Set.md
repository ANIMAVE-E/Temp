# Sorted Set

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-sorted-set

*A Redis Sorted Set stores unique members each attached to a numeric score and keeps them automatically ordered by that score.*

![A client adding members with ZADD into a Sorted Set that stays ordered by score](../images/spring-boot-microservices-a-to-z-sorted-set/1788504927464-308922039.png)

---

## 1. What is a Redis Sorted Set?

A Sorted Set stores unique members where every member carries a floating point score.

Redis keeps members ordered by that score at all times with no separate sort step required.

A member can never appear twice but its score can be updated at any time.

> 💡 **Definition**
> 
> A Redis Sorted Set combines the uniqueness of a Set with an attached numeric score per member. ZADD inserts or updates a member's score and Redis maintains the ordering automatically. ZRANGE and ZRANGEBYSCORE read members either by their rank position or by a score window.

---

## 2. Why Sorted Set Matters

Ranking data by hand in application code means sorting on every read which gets slow as data grows.

A Sorted Set keeps that order maintained on the server so reads stay fast at any scale.

### What Sorted Set Enables

- A live leaderboard that never needs an explicit sort operation
- A priority queue where the score represents urgency or timestamp
- Range queries by score such as fetching items within a time window
- Fast rank lookup to find a member's exact position among all members

---

## 3. Analogy: The Race Leaderboard

A race leaderboard lists every runner once ranked by finish time with the fastest time at the top.

> 💡 **Analogy**
> 
> A race leaderboard lists every runner exactly once ranked by their finish time. A runner who crosses the line updates their own entry rather than creating a second one. A Redis Sorted Set works the same way. ZADD records a runner with a score and the board reorders itself instantly with the fastest time always on top.

![A runner finishing a race with the time recorded on a leaderboard that stays ranked by finish time](../images/spring-boot-microservices-a-to-z-sorted-set/1788504928453-34505464.png)

---

## 4. Core Concepts

Sorted Set operations split into score management and range reading.

### 4.1 Add And Score

ZADD sets a member's score ZSCORE reads it back and ZINCRBY changes it by a delta atomically.

### 4.2 Range By Rank And By Score

ZRANGE reads members by their position while ZRANGEBYSCORE reads members whose score falls within a given window.

![Score commands changing member scores while range commands read members either by rank or by score window](../images/spring-boot-microservices-a-to-z-sorted-set/1788504929172-707898849.png)

---

## 5. How It Works

Every ZADD call either inserts a brand new member or updates the score of an existing one.

1. A client sends ZADD with a member and a score
2. Redis checks whether that member already exists in the sorted set
3. A new member is inserted at the position matching its score
4. An existing member has its score updated and its position adjusted automatically

![ZADD inserting a new member or updating an existing one and Redis repositioning it by score automatically](../images/spring-boot-microservices-a-to-z-sorted-set/1788504929855-547938966.png)

---

## 6. Architecture & Components

Redis combines a skip list with a hash table internally to keep both ordering and lookup fast.

- A listpack encoding used for a small sorted set with short members
- A skip list paired with a hash table used once the set grows larger
- The hash table gives constant time score lookup by member
- The skip list gives efficient ordered range queries by score or by rank

| Command | Purpose |
|---|---|
| ZADD | Insert a member or update its score |
| ZSCORE / ZINCRBY | Read or atomically change a member's score |
| ZRANGE / ZRANGEBYSCORE | Read members by rank position or by score window |
| ZRANK | Return a member's position within the ordering |

---

## 7. Setup & Configuration

Sorted Set support needs no configuration beyond the standard Redis starter dependency.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

RedisTemplate exposes Sorted Set operations through its opsForZSet interface.

---

## 8. Basic Implementation

A game service can maintain a live leaderboard using a single sorted set.

**java**

```java
@Service
public class LeaderboardService {

    private final RedisTemplate<String, String> redisTemplate;

    public LeaderboardService(RedisTemplate<String, String> redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public void recordScore(String playerId, double score) {
        redisTemplate.opsForZSet().add("leaderboard", playerId, score);
    }

    public Set<String> topPlayers(long count) {
        return redisTemplate.opsForZSet().reverseRange("leaderboard", 0, count - 1);
    }
}
```

recordScore sets or updates a player's score and topPlayers reads the highest ranked players directly.

---

## 9. Advanced Concepts

Sorted Set supports atomic score updates and precise score based range queries.

### 9.1 Atomic Score Updates With ZINCRBY

ZINCRBY changes a member's score by a delta atomically which avoids a read then write race under concurrent updates.

### 9.2 Score Window Queries With ZRANGEBYSCORE

ZRANGEBYSCORE fetches every member whose score falls between two bounds which suits a time window or a rate limiter.

![A score event triggering ZINCRBY on one member while a range query uses ZRANGEBYSCORE to fetch members within a score window](../images/spring-boot-microservices-a-to-z-sorted-set/1788504930593-239979269.png)

---

## 10. Practical / Real-World Usage

Sorted Set fits any feature where ranking or ordered scoring is the central requirement.

- A game leaderboard ranked by total score across all players
- A priority queue where the score encodes urgency or a scheduled time
- A trending items feed scored by recent engagement count
- A sliding window rate limiter using timestamps as the score

![A microservice using one sorted set for a leaderboard another for a priority queue and another for trending items all backed by Redis](../images/spring-boot-microservices-a-to-z-sorted-set/1788504931339-557955533.png)

---

## 11. Error Handling & Troubleshooting

Most Sorted Set bugs come from confusing rank order with score order or forgetting a stale score.

| Problem | Likely Cause | Fix |
|---|---|---|
| Leaderboard order looks reversed | ZRANGE reads lowest score first while the feature wanted highest first | Use ZREVRANGE or reverseRange when the highest score should lead |
| A player's score never seems to update | The code called ZADD with a fixed score instead of ZINCRBY with a delta | Use ZINCRBY when the intent is to add to an existing score |
| ZRANGEBYSCORE returns too many or too few members | The score bounds were exclusive or inclusive in the wrong direction | Check the bound syntax carefully against the intended range |
| Sorted set grows without bound over time | Old low value entries were never removed from a large ranking set | Periodically trim entries below a relevance threshold using ZREMRANGEBYSCORE |

> **Note**
> 
> Two members with an identical score are ordered lexicographically as a tiebreaker. A leaderboard that expects a strict ranking should include a small secondary factor in the score to avoid ties.

---

## 12. Testing Performance & Security

### Testing

Test score updates and range queries against a real or containerized Redis instance including tie handling.

### Performance

Score updates and range reads stay logarithmic in cost thanks to the underlying skip list even on a large sorted set.

### Security

Validate any user supplied score before writing it since an unbounded value could distort a leaderboard or ranking feature.

---

## 13. Best Practices

- Use ZINCRBY rather than ZADD when the intent is to add to an existing score
- Trim old low relevance entries periodically to bound memory usage
- Add a small secondary factor to the score when strict tie breaking matters
- Prefer ZRANGEBYSCORE over pulling the full set and filtering in application code
- Choose Sorted Set specifically when ranking is the core requirement rather than plain membership

### Key Takeaway

1. A Sorted Set stores unique members automatically ordered by a numeric score
2. ZADD and ZINCRBY manage scores while ZRANGE and ZRANGEBYSCORE read ordered members
3. A skip list paired with a hash table keeps both lookup and range reads fast
4. Sorted Set is the natural fit for leaderboards priority queues and trending rankings

