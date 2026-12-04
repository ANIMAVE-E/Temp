# Idempotency

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-idempotency-m33

*Idempotency is what makes retries safe rather than damaging since an operation run twice with the same input produces the same end result as once.*

![Outbox implementation covered how publishing and retries work while idempotency is what makes those retries safe rather than damaging since an operation run twice with the same input produces the same end result as once](../images/spring-boot-microservices-a-to-z-idempotency-m33/1788417712107-331331347.png)

---

## 1. What is Idempotency?

An idempotency key uniquely identifies one logical operation attempt.

The service checks whether that key was already processed before acting.

A repeated request with the same key returns the original result without redoing work.

> 💡 **Definition**
> 
> Idempotency is a property where an idempotency key uniquely identifies one logical operation attempt the service checks whether that key was already processed before acting and a repeated request with the same key returns the original result without redoing work.

---

## 2. Why Idempotency Matters

Building retry logic without ever making the underlying operation idempotent turns every well intentioned retry into a risk of duplicating real work.

Making the operation idempotent before adding any retry logic instead lets retries run freely without risking duplicate charges or duplicate shipments.

### What Idempotent Operations Provide

- Retries that are always safe rather than a hidden source of risk
- Protection against duplicate charges duplicate shipments and similar errors
- A foundation that makes distributed system resilience possible
- Confidence for engineers building retry logic on top of an operation

---

## 3. Analogy: An Already Lit Elevator Button

Picture pressing an elevator button that is already lit where pressing it again does not call two separate elevators and the elevator still arrives exactly once regardless of how many presses.

> 💡 **Analogy**
> 
> Pressing an elevator button that is already lit has pressing it again not call two separate elevators. The elevator still arrives exactly once regardless of how many presses the button received. Idempotency gives an operation that same safe behavior no matter how many times it gets triggered.

![Pressing an elevator button that is already lit where pressing it again does not call two separate elevators and the elevator still arrives exactly once regardless of how many presses](../images/spring-boot-microservices-a-to-z-idempotency-m33/1788417712691-919738386.png)

---

## 4. Core Concepts

A few core ideas define exactly how idempotency behaves.

### 4.1 Idempotency Keys

An idempotency key uniquely identifies one logical operation attempt.

### 4.2 Checking Before Acting

The service checks whether that key was already processed before acting.

### 4.3 Returning The Original Result

A repeated request with the same key returns the original result without redoing work.

![Core idempotency ideas including an idempotency key uniquely identifies one logical operation attempt the service checks whether that key was already processed before acting and a repeated request with the same key returns the original result without redoing work](../images/spring-boot-microservices-a-to-z-idempotency-m33/1788417713262-884961410.png)

---

## 5. How It Works

A key attached to every request lets the service recognize a repeat and safely return the original result instead of redoing work.

1. A client sends a request carrying a unique idempotency key
2. The service checks a store for that key before processing anything
3. If the key is new the service processes the request and records the result
4. If the key already exists the service returns the stored result without reprocessing

![Client sending a request carrying a unique idempotency key the service checking a store for that key before processing anything if the key is new the service processing the request and recording the result and if the key already exists the service returning the stored result without reprocessing](../images/spring-boot-microservices-a-to-z-idempotency-m33/1788417713859-348319330.png)

---

## 6. Architecture & Components

Idempotency needs a key generation strategy storage for processed keys and a check performed before every operation.

- A client generated key uniquely identifying one logical attempt
- A store recording keys already processed along with their results
- A check performed before any side effecting logic runs
- An expiry policy for old keys that are no longer relevant

| Retry Safety Choice | Tradeoff |
|---|---|
| Building retry logic without ever making the underlying operation idempotent | Turns every well intentioned retry into a risk of duplicating real work |
| Making the operation idempotent before adding any retry logic instead | Lets retries run freely without risking duplicate charges or duplicate shipments |

---

## 7. Setup & Configuration

Storing processed idempotency keys needs only a small table mapping keys to their recorded result.

**sql**

```sql
CREATE TABLE idempotency_keys (
    key VARCHAR PRIMARY KEY,
    result TEXT,
    created_at TIMESTAMP DEFAULT now()
);
```

This exact table gives a service a place to record which keys it has already handled and what result it returned.

---

## 8. Basic Implementation

Checking the store before processing a request is the core mechanic that makes an endpoint safely idempotent.

**java**

```java
public OrderResult checkout(String idempotencyKey, Order order) {
    Optional<OrderResult> existing = idempotencyRepository.find(idempotencyKey);
    if (existing.isPresent()) return existing.get();
    OrderResult result = orderService.process(order);
    idempotencyRepository.save(idempotencyKey, result);
    return result;
}
```

This exact method checks for a prior result before processing anything guaranteeing a repeated request never duplicates the order.

---

## 9. Advanced Concepts

Choosing retries without idempotency versus idempotency built in first changes whether retries are ever risky.

### 9.1 Retries Without Idempotency

Building retry logic without ever making the underlying operation idempotent turns every well intentioned retry into a risk of duplicating real work.

### 9.2 Idempotency Built In First

Making the operation idempotent before adding any retry logic instead lets retries run freely without risking duplicate charges or duplicate shipments.

![Building retry logic without ever making the underlying operation idempotent turning every well intentioned retry into a risk of duplicating real work compared to making the operation idempotent before adding any retry logic instead which lets retries run freely without risking duplicate charges or duplicate shipments](../images/spring-boot-microservices-a-to-z-idempotency-m33/1788417714460-849039720.png)

---

## 10. Practical / Real-World Usage

A retried checkout request shows exactly how idempotency prevents a customer from ending up with two identical orders.

- A mobile app retries a checkout request after a lost network response
- The service recognizes the same idempotency key from the original attempt
- It returns the original order confirmation instead of creating a second order
- The customer sees exactly one order despite the retried request

![Mobile app retrying a checkout request after a lost network response the service recognizing the same idempotency key from the original attempt and it returning the original order confirmation instead of creating a second order](../images/spring-boot-microservices-a-to-z-idempotency-m33/1788417715025-416070690.png)

---

## 11. Error Handling & Troubleshooting

Most idempotency issues trace back to a missing key a store that was never checked or keys that collide unexpectedly.

| Problem | Likely Cause | Fix |
|---|---|---|
| A retried request creates a duplicate record | The operation never checks or stores an idempotency key | Add an idempotency check before processing the request |
| Two unrelated requests collide on the same key | The key generation strategy is not unique enough | Generate keys with enough entropy to avoid collisions |
| The idempotency store grows without bound | Old keys are never expired or cleaned up | Add an expiry policy for keys past their useful window |
| A repeated request returns a stale result | The stored result was never updated after a later legitimate change | Scope idempotency keys tightly to a single logical attempt |

> **Note**
> 
> Idempotency only protects a system when every operation exposed to retries checks its key before doing any real work.

---

## 12. Testing Performance & Security

### Testing

Verify sending the same request twice with the same key produces exactly one result rather than two.

### Performance

A single key lookup before processing adds negligible overhead compared to the risk of a duplicated operation.

### Security

Generate idempotency keys client side with enough randomness that an attacker cannot guess or collide with another user's key.

---

## 13. Best Practices

- Make every retried operation idempotent before adding retry logic
- Generate idempotency keys with enough entropy to avoid collisions
- Expire old keys once they are no longer relevant
- Store the exact result so repeats return consistent responses
- Test repeated requests explicitly for every idempotent endpoint

### Key Takeaway

1. Idempotency lets an operation run twice with the same safe outcome
2. An idempotency key is what makes a repeated request recognizable
3. It is a prerequisite for safe retries not an optional extra
4. The next topic covers duplicate event handling in consumers directly

