# Idempotency

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-idempotency-m23

*Idempotency is what makes retrying safe to do since failure handling introduced retry driven recovery where the same request applied twice produces the exact same outcome.*

![Failure handling introduced retry driven recovery with idempotency as what makes retrying safe to do so same request applied twice produces the exact same outcome](../images/spring-boot-microservices-a-to-z-idempotency-m23/1788164006430-932550511.png)

---

## 1. What is Idempotency?

An idempotency key uniquely identifies one logical request regardless of how many times it is retried.

The server remembers keys it has already processed.

A repeated key returns the original result without reapplying its side effects.

> 💡 **Definition**
> 
> Idempotency is the property where applying the same request multiple times produces the exact same outcome as applying it once typically enforced through a unique idempotency key.

---

## 2. Why Idempotency Matters

Failure handling's retry mechanisms are only safe if the operation being retried is idempotent.

Without idempotency a retried request such as a payment charge could duplicate its side effects.

### What Idempotency Provides

- Safety for retrying failed or timed out requests
- Protection against duplicate side effects from network retries
- A foundation that makes resilience patterns safe to use
- Predictable behavior even under unreliable network conditions

---

## 3. Analogy: Pressing An Already Lit Elevator Button

Picture pressing an elevator button that is already lit where pressing it again changes nothing about the request and the elevator still arrives exactly once as requested.

> 💡 **Analogy**
> 
> Pressing an elevator button that is already lit means pressing it again changes nothing about the request. The elevator still arrives exactly once as requested regardless of how many extra presses happen. Idempotency guarantees a request behaves the exact same predictable way.

![Pressing an elevator button that is already lit with pressing it again changing nothing about the request and the elevator still arriving exactly once as requested](../images/spring-boot-microservices-a-to-z-idempotency-m23/1788164007040-984811468.png)

---

## 4. Core Concepts

A few core ideas define exactly how idempotency is enforced.

### 4.1 Idempotency Key

An idempotency key uniquely identifies one logical request.

### 4.2 Server Remembers Processed Keys

The server remembers keys it has already processed.

### 4.3 Repeated Key Returns Original Result

A repeated key returns the original result without reapplying its side effects.

![Core idempotency ideas including idempotency key uniquely identifies one logical request server remembers keys it has already processed and a repeated key returns the original result without reapplying](../images/spring-boot-microservices-a-to-z-idempotency-m23/1788164007641-152868057.png)

---

## 5. How It Works

The server's stored key lookup is what prevents a duplicate side effect.

1. The client attaches a unique idempotency key to a request
2. The server checks whether that key was already processed
3. A new key processes normally and stores its result
4. A repeated key returns the stored result without reprocessing

![Client attaching a unique idempotency key to a request with server checking whether that key was already processed new key processing normally and storing its result and repeated key returning the stored result without reprocessing](../images/spring-boot-microservices-a-to-z-idempotency-m23/1788164008273-50095301.png)

---

## 6. Architecture & Components

Idempotency relies on durable key storage shared across retries.

- Idempotency key header as the client supplied identifier
- A durable key store such as a database table or cache
- Stored result as what a repeated key returns directly
- Expiration policy bounding how long a key stays remembered

| Operation Type | Retry Safety |
|---|---|
| Non idempotent operations | Risk duplicate side effects on retry such as a retried charge billing a customer twice |
| Idempotent operations instead | A retried charge safely returns the original result once |

---

## 7. Setup & Configuration

A dedicated table stores every processed idempotency key alongside its result.

**sql**

```sql
CREATE TABLE idempotency_keys ( idempotency_key VARCHAR(64) PRIMARY KEY, response_body TEXT NOT NULL, created_at TIMESTAMP NOT NULL DEFAULT now()
);
```

This exact table persists every processed key's stored result for future duplicate detection.

---

## 8. Basic Implementation

A controller method checks for an existing key before processing a new charge.

**java**

```java
@PostMapping("/charges")
public ChargeResponse charge(@RequestHeader("Idempotency-Key") String key, @RequestBody ChargeRequest request) { return idempotencyService.executeOnce(key, () -> paymentService.charge(request));
}
```

This exact endpoint guarantees a retried request with the exact same key never charges a customer twice.

---

## 9. Advanced Concepts

Understanding exactly which operations are idempotent versus non idempotent shapes what retry safety looks like.

### 9.1 Non Idempotent Operations

Non idempotent operations risk duplicate side effects on retry such as a retried charge billing a customer twice.

### 9.2 Idempotent Operations

Idempotent operations instead have a retried charge safely return the original result once.

![Non idempotent operations risking duplicate side effects on retry such as a retried charge billing a customer twice compared to idempotent operations instead having a retried charge safely return the original result once](../images/spring-boot-microservices-a-to-z-idempotency-m23/1788164008870-381139909.png)

---

## 10. Practical / Real-World Usage

Payment service requiring an idempotency key per charge shows exactly why this protection matters for critical workloads.

- Payment service requires an idempotency key per charge
- A network retry from order service reuses the exact same key
- The customer is charged exactly once despite the retry
- No manual reconciliation was ever needed for a duplicate charge

![Payment service requiring an idempotency key per charge with a network retry from order service reusing the exact same key so customer is charged exactly once despite the retry](../images/spring-boot-microservices-a-to-z-idempotency-m23/1788164009454-873362744.png)

---

## 11. Error Handling & Troubleshooting

Most idempotency related issues trace back to a missing or misused idempotency key.

| Problem | Likely Cause | Fix |
|---|---|---|
| A customer is charged twice for one order | No idempotency key was required or enforced on the charge endpoint | Require and enforce a mandatory idempotency key on every charge request |
| A client accidentally reuses the same key for a different request | Key generation logic on the client side was implemented incorrectly | Generate a fresh unique key per logical request not per retry attempt |
| Idempotency keys accumulate unbounded storage growth | No expiration policy configured for stored keys | Configure a reasonable expiration window for stored keys |
| A retried request returns a stale result | The stored result was cached longer than the operation's actual validity window | Align key expiration with the operation's genuine validity period |

> **Note**
> 
> Idempotency only protects against retries using the exact same key a new logical request still needs its own fresh key.

---

## 12. Testing Performance & Security

### Testing

Verify a request retried with the exact same idempotency key never duplicates its side effects.

### Performance

Idempotency key lookups add a small overhead per request that is essential for genuine retry safety.

### Security

Idempotency keys should be scoped per authenticated caller preventing one client from reusing another's key maliciously.

---

## 13. Best Practices

- Require idempotency keys for every operation with meaningful side effects
- Generate a fresh key per logical request never reused across different operations
- Configure a reasonable expiration policy for stored keys
- Scope idempotency keys per authenticated caller for security
- Test retry scenarios explicitly to confirm true idempotency

### Key Takeaway

1. Idempotency guarantees the same request applied twice produces the same outcome
2. An idempotency key uniquely identifies each logical request
3. The server stores and returns the original result for a repeated key
4. It is essential for making failure handling's retry mechanisms safe

