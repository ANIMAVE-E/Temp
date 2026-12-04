# @Cacheable

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-cacheable

*Cacheable is the annotation that caches a method's result checking the configured cache first and skipping the method entirely on a hit.*

![A cacheable method called with arguments checked against the cache by an argument based key returning a hit or running on a miss](../images/spring-boot-microservices-a-to-z-cacheable/1788105681782-580197835.png)

---

## 1. What is @Cacheable?

Cacheable is the core caching annotation building directly on both the cache abstraction and EnableCaching earlier in this module.

Applying it to a method tells Spring to check a cache before running that method's actual logic.

The cache key is normally derived from the method's arguments so different arguments naturally produce different cache entries.

On a cache hit the method body never runs at all and the stored value is returned directly.

> 💡 **Definition**
> 
> Cacheable is the annotation that caches a method's result checking the cache first by an argument based key and skipping the method entirely on a hit.

---

## 2. Why @Cacheable Matters

This is the annotation that delivers the performance benefit the why caching topic described conceptually.

Applying it declaratively keeps caching logic completely separate from a method's core business logic.

### What @Cacheable Provides

- Automatic caching of a method's result keyed by its arguments
- A declarative approach requiring no manual cache lookup code
- Conditional control through optional condition and unless attributes
- A direct application of every concept earlier in this module

---

## 3. Analogy: A Librarian Checking The Returns Desk

Think of Cacheable like a librarian who checks the returns desk first before making a trip to the archive since a recently returned book might already be sitting right there.

> 💡 **Analogy**
> 
> Walking straight to the archive every time wastes effort when the book might already be sitting on the returns desk. A librarian who checks the desk first saves that trip whenever possible. Cacheable plays that exact same checking first role for a method call.

![A library patron requesting a book with the librarian checking the returns desk first before fetching from the archive](../images/spring-boot-microservices-a-to-z-cacheable/1788105682433-693480032.png)

---

## 4. Core Concepts

A few core ideas define exactly how Cacheable behaves.

### 4.1 Argument Based Key

The cache key is typically derived automatically from the method's arguments so different inputs produce distinct entries.

### 4.2 Skips Execution On A Hit

The single most important behavior of Cacheable is that the method body never runs on a cache hit.

### 4.3 Optional Condition And Unless Attributes

Condition and unless attributes let caching be applied selectively based on the arguments or the result covered further in the advanced section.

![Core Cacheable ideas including argument based key skips execution on a hit and optional condition and unless attributes](../images/spring-boot-microservices-a-to-z-cacheable/1788105683033-185937529.png)

---

## 5. How It Works

The proxy infrastructure from EnableCaching intercepts every call to a cacheable method.

1. The proxy intercepts a call to the cacheable method
2. A cache key is computed from the method's arguments
3. The cache is looked up using that key
4. A hit returns the stored value skipping the method body while a miss runs the method and stores its result

![A proxy intercepting a cacheable call computing a key looking up the cache and either returning a hit or running the method on a miss](../images/spring-boot-microservices-a-to-z-cacheable/1788105683668-385291336.png)

---

## 6. Architecture & Components

Cacheable is where every concept covered earlier in this module comes together in practice.

- EnableCaching as the required prerequisite
- The CacheManager supplying the actual storage
- Cache key generation covered in the following topics for advanced key control
- CachePut and CacheEvict covered next as related annotations for updating and removing entries

| Attribute | Purpose |
|---|---|
| value or cacheNames | Names the cache to use |
| key | Customizes how the cache key is derived |
| condition | Decides whether to cache at all before running |
| unless | Decides whether to skip storing the result after running |

---

## 7. Setup & Configuration

The annotation requires nothing beyond EnableCaching and a valid CacheManager.

**java**

```java
@Cacheable("products")
public Product findById(Long id) { return productRepository.findById(id).orElseThrow();
}
```

This caches the result of findById keyed by the id argument under a cache named products.

---

## 8. Basic Implementation

Multiple arguments naturally combine into the derived cache key without any extra configuration.

**java**

```java
@Cacheable("orderTotals")
public BigDecimal calculateTotal(Long orderId, String currency) { return expensiveTotalCalculation(orderId, currency);
}
```

Calling this method with the same orderId and currency combination hits the cache while a different currency for the same orderId produces a separate cache entry.

---

## 9. Advanced Concepts

Condition and unless give fine grained control over exactly when caching applies.

### 9.1 Condition Evaluated Before Running

The condition attribute is evaluated before the method runs and a false result skips caching for that call entirely.

### 9.2 Unless Evaluated After Running

The unless attribute is evaluated after the method runs and a true result skips storing the result even though the method already executed.

![The condition attribute evaluated before caching skipping it entirely when false compared to unless evaluated after running skipping only the storage](../images/spring-boot-microservices-a-to-z-cacheable/1788105684299-987597310.png)

---

## 10. Practical / Real-World Usage

A product lookup by id shows Cacheable delivering the performance benefit already introduced in the why caching topic.

- A product lookup by id is called repeatedly by different parts of the application
- Cacheable is applied to the lookup method
- The first call for a given id hits the database as normal
- Every repeat call for that same id returns instantly from the cache

![A product lookup by id with Cacheable applied where the first call hits the database and repeat calls return instantly](../images/spring-boot-microservices-a-to-z-cacheable/1788105684882-440387718.png)

---

## 11. Error Handling & Troubleshooting

Most Cacheable related problems come from missing prerequisites or key mismatches.

| Problem | Likely Cause | Fix |
|---|---|---|
| The annotation appears to have no effect | EnableCaching is missing from the application | Add EnableCaching as covered in the previous topic |
| A cache entry never seems to be reused | The derived key differs slightly between otherwise identical calls | Verify the arguments used to derive the key are consistent |
| Calling the method from within the same class skips caching | The default proxy mode does not intercept self invocation | Call through the bean externally or use AspectJ mode as covered earlier |
| A result that should never be cached still gets stored | No unless attribute filters out that specific result | Add an unless condition as covered in the advanced section |

> **Note**
> 
> Cacheable only intercepts calls arriving from outside the bean under the default proxy mode. Calling an annotated method from within the same class bypasses caching entirely.

---

## 12. Testing Performance & Security

### Testing

Verify a cacheable method's underlying logic runs only once for repeated calls with the same arguments.

### Performance

Cacheable delivers its performance benefit precisely when the wrapped method is expensive as in the why caching topic.

### Security

Avoid caching results that depend on caller specific security context unless the cache key accounts for that context.

---

## 13. Best Practices

- Apply Cacheable only to expensive methods
- Choose a meaningful cache name that groups related entries
- Use condition and unless deliberately rather than caching everything unconditionally
- Call cacheable methods externally rather than through internal self invocation
- Verify cache keys distinguish different inputs

### Key Takeaway

1. Cacheable checks the cache first and skips the method entirely on a hit
2. The cache key is normally derived automatically from method arguments
3. Condition and unless give fine grained control over when caching applies
4. It depends directly on EnableCaching being present first

