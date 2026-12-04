# List

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-list

*A Redis List is an ordered collection of string elements that supports fast insertion and removal from either end.*

![A client pushing values into a Redis List with LPUSH or RPUSH and the key holding the resulting ordered elements](../images/spring-boot-microservices-a-to-z-list/1788504736186-802226032.png)

---

## 1. What is a Redis List?

A Redis List stores an ordered sequence of string values under one key.

Elements can be inserted or removed from the head or the tail in constant time.

The same value can appear more than once and order is always preserved exactly as pushed.

> 💡 **Definition**
> 
> A Redis List is an ordered collection of string elements stored under a single key. Elements are added and removed from either end using push and pop commands. A List can act as a stack a queue or a simple bounded history depending on which ends the application uses.

---

## 2. Why List Matters

Many real features need order such as a timeline a queue or a history of recent actions.

A List gives that ordering natively without the application tracking sequence numbers itself.

### What List Enables

- A lightweight queue for background jobs using push and blocking pop
- A bounded recent activity feed trimmed to a fixed length
- A stack for undo style behavior using push and pop from the same end
- Efficient reads of a contiguous range without scanning the whole collection

---

## 3. Analogy: The Deck of Cards

A deck of cards keeps a strict order. A card can be added or removed from the top or from the bottom.

> 💡 **Analogy**
> 
> A deck of cards on a table keeps every card in a strict order from top to bottom. A new card can be placed on top or slid underneath at the bottom. A Redis List works the same way. LPUSH adds to the top RPUSH adds to the bottom and the order of every card already in the deck stays untouched.

![A deck of cards with new cards added at the top or the bottom while the existing order stays preserved](../images/spring-boot-microservices-a-to-z-list/1788504737311-495055035.png)

---

## 4. Core Concepts

List operations fall into two natural groups.

### 4.1 Push And Pop

LPUSH and RPUSH add elements while LPOP and RPOP remove and return an element from either end.

### 4.2 Range And Index

LRANGE reads a contiguous slice and LINDEX reads a single element by its position.

![Push and pop commands changing the ends of a list while range and index commands read elements without modifying them](../images/spring-boot-microservices-a-to-z-list/1788504738144-407805783.png)

---

## 5. How It Works

Every List command operates relative to the head or the tail of the stored sequence.

1. A client sends a push pop or range command against a key
2. A push command inserts the new element at the specified end
3. A pop command removes and returns the element at the specified end
4. A range command reads elements between two positions without removing them

![A command received by Redis either inserting removing or reading list elements and returning an updated result](../images/spring-boot-microservices-a-to-z-list/1788504741400-816832159.png)

---

## 6. Architecture & Components

Redis stores a List using an encoding chosen for memory efficiency at its current size.

- A listpack encoding used automatically for a small list with short elements
- A quicklist encoding made of linked listpack nodes used once the list grows larger
- Constant time insertion and removal at either end regardless of list length
- Linear time cost for LRANGE proportional to the number of elements read

| Command | Purpose |
|---|---|
| LPUSH / RPUSH | Insert one or more elements at the head or tail |
| LPOP / RPOP | Remove and return an element from the head or tail |
| LRANGE | Read a contiguous slice of elements by position |
| LLEN | Return the current number of elements in the list |

---

## 7. Setup & Configuration

List support needs no configuration beyond the standard Redis starter dependency.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

RedisTemplate exposes List operations through its opsForList interface.

---

## 8. Basic Implementation

A service can maintain a bounded recent activity feed using push and trim together.

**java**

```java
@Service
public class ActivityFeedService {

    private final RedisTemplate<String, String> redisTemplate;

    public ActivityFeedService(RedisTemplate<String, String> redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public void recordEvent(String userId, String event) {
        String key = "activity:" + userId;
        redisTemplate.opsForList().leftPush(key, event);
        redisTemplate.opsForList().trim(key, 0, 49);
    }

    public List<String> recentEvents(String userId) {
        return redisTemplate.opsForList().range("activity:" + userId, 0, -1);
    }
}
```

recordEvent pushes a new entry and trims the list so it never grows past fifty events.

---

## 9. Advanced Concepts

List supports blocking behavior and atomic transfer between two lists.

### 9.1 Blocking Pop With BLPOP

BLPOP waits for an element to appear instead of returning immediately which makes it useful for a simple job queue consumer.

### 9.2 Atomic Move With LMOVE

LMOVE atomically removes an element from one list and inserts it into another which is useful for a reliable processing pattern.

![A producer pushing jobs into a queue list while a consumer blocks on BLPOP until a job becomes available](../images/spring-boot-microservices-a-to-z-list/1788504742398-218872369.png)

---

## 10. Practical / Real-World Usage

A single service can use List for several distinct ordered behaviors.

- A recent activity feed trimmed to a fixed maximum length
- A lightweight background job queue processed with blocking pop
- A chat message history read as a range for the latest messages
- An undo stack where the most recent action sits at the head

![A microservice using one list for an activity feed another for a job queue and another for chat history all backed by Redis](../images/spring-boot-microservices-a-to-z-list/1788504743243-217703208.png)

---

## 11. Error Handling & Troubleshooting

Most List related bugs come from unbounded growth or reading the wrong range.

| Problem | Likely Cause | Fix |
|---|---|---|
| List grows without bound over time | Elements are pushed without ever trimming old entries | Call LTRIM after every push to enforce a maximum length |
| LRANGE returns an empty result unexpectedly | The index arguments were swapped or out of bounds | Remember LRANGE accepts negative indexes counting from the tail |
| A consumer busy loops checking for new jobs | LPOP was polled repeatedly instead of using a blocking call | Switch to BLPOP so the client waits efficiently for new work |
| Duplicate job processing across consumers | Two consumers popped the same job before either finished it | Use LMOVE into a processing list so a popped job is tracked reliably |

> **Note**
> 
> LPOP and RPOP remove the element permanently once called. A crashed consumer that already popped a job before finishing it can lose that job unless the application tracks it separately.

---

## 12. Testing Performance & Security

### Testing

Test push pop and range behavior against a real or containerized Redis instance including the blocking pop path.

### Performance

Push and pop stay fast at any list length but a large LRANGE call still costs time proportional to the elements returned.

### Security

Bound the maximum length of any list fed by user input to stop an attacker from inflating memory usage through unlimited pushes.

---

## 13. Best Practices

- Trim a list to a fixed maximum length whenever it models a bounded feed
- Prefer BLPOP over polling with LPOP for a queue consumer
- Use LMOVE instead of a separate pop then push for reliable job handoff
- Avoid LRANGE calls that read the entire list when only recent entries matter
- Pick List only when order truly matters otherwise a Set or Hash fits better

### Key Takeaway

1. A Redis List is an ordered collection supporting fast push and pop from either end
2. LRANGE and LINDEX read elements without changing the underlying list
3. Blocking pop with BLPOP suits a simple background job queue consumer
4. Trimming a list keeps memory usage predictable for any bounded feed

