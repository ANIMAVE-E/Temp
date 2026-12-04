# Redis Transactions

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-redis-transactions

*A Redis Transaction queues several commands with MULTI and runs them all together with EXEC as one uninterrupted batch.*

![Commands queued after MULTI and then executed together as one batch when EXEC is called](../images/spring-boot-microservices-a-to-z-redis-transactions/1788507033160-991711265.png)

---

## 1. What is a Redis Transaction?

MULTI marks the start of a transaction and every command sent after it is queued rather than executed immediately.

EXEC runs every queued command in order with no other client's command able to run in between them.

Unlike a relational database transaction there is no rollback of already executed commands if one of them fails logically.

> 💡 **Definition**
> 
> A Redis Transaction batches several commands between MULTI and EXEC so they execute as one uninterrupted unit. No other client's command can be interleaved between the queued commands once EXEC runs. WATCH adds optimistic locking by aborting the whole transaction if a watched key changes before EXEC is called.

---

## 2. Why Redis Transactions Matter

Running several related commands one at a time leaves a window where another client's command could interleave between them.

A transaction closes that window by guaranteeing every queued command runs back to back with nothing else in between.

### What Redis Transactions Enable

- Multiple related commands executed as one uninterrupted unit
- No other client command interleaving between the commands in the batch
- Optimistic locking through WATCH so a transaction aborts if data changed underneath it
- A lighter weight alternative to a full Lua script for simple multi command batches

---

## 3. Analogy: The Sealed Envelope of Instructions

Writing several instructions and sealing them in one envelope guarantees they are all carried out together with nothing squeezed in between.

> 💡 **Analogy**
> 
> Someone writes several instructions on separate slips of paper and seals them all inside one envelope before handing it over. The person receiving it opens the envelope and carries out every instruction in order without anyone else's request slipping in between. A Redis Transaction works the same way. MULTI seals the envelope EXEC opens it and every queued command runs together uninterrupted.

![Instructions sealed inside one envelope and then opened and carried out together in order without interruption](../images/spring-boot-microservices-a-to-z-redis-transactions/1788507034168-599815757.png)

---

## 4. Core Concepts

A transaction combines simple command batching with an optional optimistic locking layer.

### 4.1 MULTI EXEC And DISCARD

MULTI starts queuing commands EXEC runs the whole queue and DISCARD cancels it without running anything.

### 4.2 Optimistic Locking With WATCH

WATCH monitors one or more keys and causes EXEC to abort automatically if any watched key changed since WATCH was called.

![Basic transaction commands alongside WATCH based optimistic locking both producing a queued command batch](../images/spring-boot-microservices-a-to-z-redis-transactions/1788507034996-634397003.png)

---

## 5. How It Works

Every command sent between MULTI and EXEC is queued rather than run immediately.

1. A client sends MULTI to begin queuing commands
2. Each following command is queued and acknowledged but not yet executed
3. The client sends EXEC to run every queued command sequentially
4. Redis returns an array holding the result of each command in the same order they were queued

![Commands queued after MULTI and then all executed sequentially with their results returned as an array when EXEC runs](../images/spring-boot-microservices-a-to-z-redis-transactions/1788507035749-861562121.png)

---

## 6. Architecture & Components

Redis Transactions intentionally trade full rollback support for simplicity and speed.

- A per connection command queue that only exists between MULTI and EXEC
- Guaranteed execution order with no other client's command interleaved
- No rollback of an already executed command if a later command in the batch fails
- WATCH providing a lightweight optimistic locking mechanism instead of a heavier lock

| Command | Purpose |
|---|---|
| MULTI | Start queuing commands into a transaction |
| EXEC | Run every queued command as one batch |
| DISCARD | Cancel a queued transaction without running it |
| WATCH | Abort the transaction if a watched key changes before EXEC |

---

## 7. Setup & Configuration

Transaction support needs no configuration beyond the standard Redis starter dependency.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

RedisTemplate exposes transactions through SessionCallback so the whole MULTI EXEC sequence runs on the same connection.

---

## 8. Basic Implementation

A wallet transfer can decrement one balance and increment another as one atomic batch.

**java**

```java
@Service
public class WalletTransferService {

    private final RedisTemplate<String, Object> redisTemplate;

    public WalletTransferService(RedisTemplate<String, Object> redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public void transfer(String fromWallet, String toWallet, long amount) {
        redisTemplate.execute(new SessionCallback<Object>() {
            @Override
            public Object execute(RedisOperations operations) {
                operations.multi();
                operations.opsForValue().decrement(fromWallet, amount);
                operations.opsForValue().increment(toWallet, amount);
                return operations.exec();
            }
        });
    }
}
```

Both the decrement and increment run together with no other client able to read a partially applied transfer.

---

## 9. Advanced Concepts

WATCH turns a simple transaction into a safe check and set pattern for concurrent updates.

### 9.1 The Check And Set Retry Loop

An application watches a key reads its current value computes a new one inside MULTI and retries the whole sequence if EXEC comes back empty.

### 9.2 Transactions Versus Lua Scripts

A Lua script offers conditional logic between commands while a plain transaction only guarantees the batch runs together without branching.

![A watched key snapshot followed by a transaction that either commits successfully or aborts and needs a retry if the key changed](../images/spring-boot-microservices-a-to-z-redis-transactions/1788507036532-607714164.png)

---

## 10. Practical / Real-World Usage

Transactions fit any scenario needing several related writes to land together without interference.

- Transferring a balance between two accounts as one atomic pair of writes
- Updating several related counters together so none of them drift apart
- Batching multiple key writes from one logical operation into a single round trip
- Combining WATCH with a retry loop for a safe read modify write pattern

![A microservice using Redis Transactions for an inventory transfer coordinated counter updates and a batched multi key write](../images/spring-boot-microservices-a-to-z-redis-transactions/1788507037384-594770297.png)

---

## 11. Error Handling & Troubleshooting

Most transaction bugs come from misunderstanding what Redis Transactions do and do not guarantee.

| Problem | Likely Cause | Fix |
|---|---|---|
| EXEC returns null unexpectedly | A watched key changed after WATCH was called before EXEC ran | Retry the whole watch queue exec sequence from the beginning |
| One bad command does not stop the rest of the batch | Redis executes every queued command even if one fails at runtime | Validate command arguments before queuing since there is no automatic rollback |
| A syntax error is discovered only at EXEC time | A malformed command was queued without an immediate syntax check | Confirm command syntax carefully since queuing silently defers that check |
| Concurrent updates to the same key still conflict | WATCH was not used so no optimistic locking protected the read modify write | Add WATCH around the key being read before starting MULTI |

> **Note**
> 
> Redis Transactions do not support rollback the way a relational database does. A command that fails logically inside a MULTI EXEC batch does not undo the commands that already ran alongside it in the same batch.

---

## 12. Testing Performance & Security

### Testing

Test the WATCH retry loop under simulated concurrent writers to confirm the check and set pattern behaves correctly.

### Performance

Batching several commands into one transaction reduces round trips compared to sending each command separately.

### Security

Validate every argument before queuing a command since a transaction offers no automatic protection against a malformed write.

---

## 13. Best Practices

- Use WATCH whenever a transaction reads a value before deciding what to write
- Always implement a retry loop around a WATCH based transaction since EXEC can abort
- Validate command arguments before queuing since there is no rollback on a bad command
- Prefer a Lua script over a transaction when conditional branching logic is needed
- Keep a transaction batch focused on truly related writes rather than unrelated ones

### Key Takeaway

1. MULTI queues commands and EXEC runs them together as one uninterrupted batch
2. Redis Transactions guarantee no interleaving but do not support rollback on failure
3. WATCH adds optimistic locking that aborts EXEC if a watched key changed
4. A check and set retry loop built around WATCH handles safe concurrent updates

