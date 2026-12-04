# Custom Cache Key

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-custom-cache-key

*A custom cache key lets a developer override Spring's default key derivation with an explicit expression giving precise control over what identifies a cache entry.*

![Default key derivation insufficient for a case addressed by a custom key expression written explicitly for precise control](../images/spring-boot-microservices-a-to-z-custom-cache-key/1788106187137-457023333.png)

---

## 1. What is a Custom Cache Key?

A custom cache key is an explicit key expression that replaces the default derivation.

It is written using Spring Expression Language directly inside the key attribute of Cacheable CachePut or CacheEvict.

A custom key becomes necessary whenever the default argument based derivation does not capture exactly what should identify an entry.

For logic reused across many methods a dedicated KeyGenerator bean offers a more maintainable alternative to repeating the same expression everywhere.

> 💡 **Definition**
> 
> A custom cache key is an explicit key expression or generator that replaces the default argument based derivation giving precise control over what identifies a cache entry.

---

## 2. Why Custom Cache Keys Matter

The default key derivation works well for simple cases but breaks down once a method needs finer control.

A custom key expression lets a developer express exactly what should distinguish one cache entry from another.

### What Custom Cache Keys Provide

- Precise control over which parts of the arguments identify an entry
- The ability to reach into a nested property rather than an entire argument object
- The ability to combine several values into one deliberate composite key
- A reusable KeyGenerator bean for logic shared across many methods

---

## 3. Analogy: A Members Only Claim Tag

Think of a custom cache key like a members only coat check counter that writes a custom claim tag directly to a customer's membership number rather than relying on the automatic ticket number for a general coat.

> 💡 **Analogy**
> 
> The general automatic ticket number works fine for an ordinary coat. A members only counter instead deliberately writes the claim tag to the customer's membership number enabling fast retrieval by that specific detail. A custom cache key plays that exact same deliberate role.

![A members only coat check counter writing a custom claim tag to a membership number for fast retrieval](../images/spring-boot-microservices-a-to-z-custom-cache-key/1788106187828-192874457.png)

---

## 4. Core Concepts

A few core ideas define how a custom cache key is expressed.

### 4.1 Key Attribute With SpEL

The key attribute accepts a Spring Expression Language expression evaluated against the method's arguments.

### 4.2 Nested Property Access

An expression can reach into a nested property such as a user's id rather than using the entire argument object as the key.

### 4.3 Reusable KeyGenerator

A dedicated KeyGenerator bean centralizes custom key logic that would otherwise be repeated across many separate expressions.

![Core custom key ideas including key attribute using SpEL nested property access and a reusable KeyGenerator bean](../images/spring-boot-microservices-a-to-z-custom-cache-key/1788106188429-408607504.png)

---

## 5. How It Works

A custom key expression is evaluated at call time instead of the default derivation.

1. An annotated method is called with its arguments
2. The SpEL key expression is evaluated against those arguments
3. An explicit key value is produced from that evaluation
4. The cache lookup or update uses that exact key rather than the default one

![A method called with arguments evaluated through a SpEL key expression producing an explicit key used for the cache operation](../images/spring-boot-microservices-a-to-z-custom-cache-key/1788106189097-695310820.png)

---

## 6. Architecture & Components

Custom keys extend directly from the default key mechanics.

- The key attribute already introduced on Cacheable CachePut and CacheEvict
- Spring Expression Language powering the key attribute's evaluation
- The root object exposing method name target and arguments inside an expression
- A KeyGenerator bean as an alternative for logic shared across many methods

| Approach | Best Fit |
|---|---|
| Default key | Simple single or multi argument methods |
| Key attribute expression | One off customization for a specific method |
| KeyGenerator bean | Consistent custom logic reused across many methods |

---

## 7. Setup & Configuration

A key expression referencing a nested property overrides the default behavior for a specific method.

**java**

```java
@Cacheable(value = "orders", key = "#customer.id")
public List<Order> findOrdersByCustomer(Customer customer) { return orderRepository.findByCustomer(customer);
}
```

This keys the cache entry on the customer's id specifically rather than the entire customer object which the default derivation would otherwise use.

---

## 8. Basic Implementation

Combining multiple values into a single composite key expresses exactly what should distinguish two entries.

**java**

```java
@Cacheable(value = "orders", key = "#customerId + '-' + #status")
public List<Order> findOrdersByCustomerAndStatus(Long customerId, String status) { return orderRepository.findByCustomerIdAndStatus(customerId, status);
}
```

This produces a distinct cache entry for every unique combination of customerId and status rather than relying on the default composite key.

---

## 9. Advanced Concepts

Repeating the same custom key logic across many methods introduces its own maintenance risk.

### 9.1 The Duplication Risk

The same custom key logic copied into many separate key expressions risks drifting inconsistently over time as the codebase evolves.

### 9.2 A Dedicated KeyGenerator Bean

Implementing the logic once inside a dedicated KeyGenerator bean and referencing it consistently avoids that duplication entirely.

![The same custom key logic repeated across many methods risking duplication compared to a dedicated KeyGenerator bean used consistently everywhere](../images/spring-boot-microservices-a-to-z-custom-cache-key/1788106189852-610357317.png)

---

## 10. Practical / Real-World Usage

An order lookup by customer and status shows a custom key expressing exactly what should distinguish entries.

- An order lookup method accepts both a customer id and a status
- A custom key combines both values into one composite expression
- Each unique combination of customer id and status produces a distinct cache entry
- This precisely matches how the application queries this data

![An order lookup by customer and status with a custom key combining both values producing a distinct cache entry per combination](../images/spring-boot-microservices-a-to-z-custom-cache-key/1788106190577-906500432.png)

---

## 11. Error Handling & Troubleshooting

Most custom key related problems come from expression mistakes or inconsistent logic.

| Problem | Likely Cause | Fix |
|---|---|---|
| The key expression throws an evaluation error | The expression references an argument name that does not exist | Verify argument names match exactly as declared on the method |
| Two logically different calls share the same entry unexpectedly | The custom key expression is too broad and ignores a distinguishing argument | Include every distinguishing value in the key expression |
| Custom key logic drifts inconsistently across methods | The same logic was copied into several separate expressions | Centralize the logic in a KeyGenerator bean as covered in the advanced section |
| A nested property access fails at runtime | The referenced argument was null at the time of the call | Guard against null arguments before relying on a nested property expression |

> **Note**
> 
> A custom key expression must include every value that distinguishes one call from another. Omitting one causes unrelated calls to silently share the same cache entry.

---

## 12. Testing Performance & Security

### Testing

Verify that a custom key expression produces distinct keys for different calls and identical keys for identical calls.

### Performance

Evaluating a SpEL expression adds a small overhead per call though this is typically negligible compared to the operation being cached.

### Security

Avoid including sensitive data directly inside a key expression since the resulting key value may be visible in cache monitoring tools.

---

## 13. Best Practices

- Use a custom key only when the default derivation falls short
- Include every value that distinguishes one call from another
- Prefer a KeyGenerator bean when the same custom logic is needed across many methods
- Avoid sensitive data appearing directly inside a key expression
- Keep key expressions simple and easy to verify by inspection

### Key Takeaway

1. A custom cache key overrides the default derivation with an explicit expression
2. SpEL powers the key attribute allowing nested property access and value combination
3. A KeyGenerator bean centralizes logic reused consistently across many methods
4. Every distinguishing value must be included or unrelated calls silently collide

