# @Caching

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-caching

*Caching is the grouping annotation that lets a single method carry multiple cache rules at once combining Cacheable CachePut and CacheEvict into one declaration.*

![One method needing multiple cache rules grouped by the Caching annotation into one declaration applied together on the same call](../images/spring-boot-microservices-a-to-z-caching/1788106011159-986993719.png)

---

## 1. What is @Caching?

Caching is a grouping annotation that bundles multiple cache rules onto a single method.

It exists because Java does not allow the exact same annotation type to appear more than once directly on a single method without an explicit grouping mechanism.

Caching solves this by wrapping multiple Cacheable CachePut or CacheEvict declarations into one enclosing annotation.

It also allows mixing different annotation types together on the same method when a single call needs to affect more than one cache.

> 💡 **Definition**
> 
> Caching is the grouping annotation that bundles multiple Cacheable CachePut or CacheEvict rules onto a single method as one combined declaration.

---

## 2. Why @Caching Matters

Some methods need to be looked up under more than one key strategy or need to affect more than one cache at once.

Without a grouping mechanism this would either be impossible or would require awkward workarounds.

### What @Caching Provides

- A clean way to apply multiple instances of the same annotation type on one method
- The ability to mix Cacheable CachePut and CacheEvict together in one declaration
- Support for looking up the same data under more than one key strategy
- A single method updating or evicting more than one related cache at once

---

## 3. Analogy: A Single Bundled Work Order

Think of Caching like a single work order that bundles related instructions together such as updating the price tag and updating the inventory board rather than requiring three separate order slips for each individual instruction.

> 💡 **Analogy**
> 
> Submitting three separate order slips for closely related instructions is unnecessary overhead. Bundling them into one work order gets everything done together in a single clear submission. Caching plays that exact same bundling role for cache rules.

![A single work order bundling instructions to update the price tag and update the inventory board together](../images/spring-boot-microservices-a-to-z-caching/1788106011744-938318733.png)

---

## 4. Core Concepts

A few core ideas define exactly how Caching behaves.

### 4.1 Groups Multiple Cache Rules

Caching's defining purpose is grouping several cache rules together onto a single method.

### 4.2 Works Around A Java Annotation Repetition Limit

It exists specifically because the same annotation type otherwise cannot repeat directly on one method without this grouping mechanism.

### 4.3 Can Mix Annotation Types

Caching can combine Cacheable CachePut and CacheEvict together rather than being limited to just one type repeated.

![Core Caching ideas including groups multiple cache rules works around a Java annotation repetition limit and can mix annotation types](../images/spring-boot-microservices-a-to-z-caching/1788106012310-627602896.png)

---

## 5. How It Works

Every nested rule inside a Caching declaration is evaluated for the single method call.

1. The annotated method is called once by the application
2. Each nested rule inside the Caching declaration is evaluated in turn
3. Any nested Cacheable rule is checked first following its own cache hit or miss logic
4. Any nested CacheEvict or CachePut rules are also applied as part of the same call

![An annotated method called once with each nested rule evaluated including a Cacheable check and any evict or put rules applied together](../images/spring-boot-microservices-a-to-z-caching/1788106012879-351279859.png)

---

## 6. Architecture & Components

Caching is purely a grouping mechanism sitting on top of the three annotations.

- Cacheable as one of the possible nested rules
- CachePut as another possible nested rule
- CacheEvict as another possible nested rule
- EnableCaching still required as the overall prerequisite

| Situation | Approach |
|---|---|
| One cache rule needed | Use Cacheable CachePut or CacheEvict directly |
| Multiple rules or repeated types needed on one method | Group them using Caching |

---

## 7. Setup & Configuration

Caching requires nothing beyond EnableCaching and a valid CacheManager just like the annotations it groups.

**java**

```java
@Caching(evict = { @CacheEvict(value = "products", key = "#id"), @CacheEvict(value = "productSummaries", key = "#id")
})
public void deleteProduct(Long id) { productRepository.deleteById(id);
}
```

This groups two separate CacheEvict rules so deleting a product clears the matching entry in two different caches with one method.

---

## 8. Basic Implementation

Caching can also group multiple Cacheable rules to support looking up the same data under two different key strategies.

**java**

```java
@Caching(cacheable = { @Cacheable(value = "productsById", key = "#product.id"), @Cacheable(value = "productsBySku", key = "#product.sku")
})
public Product findProduct(Product product) { return productRepository.findMatching(product);
}
```

This lets the same underlying lookup be cached under two distinct key strategies at once rather than needing two separate methods.

---

## 9. Advanced Concepts

The Java language limitation behind Caching's existence is worth understanding directly.

### 9.1 The Repetition Limitation

Placing the same annotation type more than once directly on a single method fails to compile without an explicit grouping mechanism like this one.

### 9.2 Caching As The Grouping Mechanism

Caching wraps multiple instances of the same or different annotation types letting the declaration compile cleanly as one grouped unit.

![The same annotation type unable to repeat directly causing a compile error compared to Caching wrapping multiple instances so it compiles cleanly](../images/spring-boot-microservices-a-to-z-caching/1788106013461-141934021.png)

---

## 10. Practical / Real-World Usage

A product lookup needing two key strategies shows Caching solving a genuine real world need.

- A product lookup method needs to support both an id based key and a SKU based key
- Caching groups two Cacheable rules together on that single method
- A lookup by id gets cached separately from a lookup by SKU
- Both key strategies work correctly from the exact same underlying method

![A product lookup needing two key strategies with Caching grouping two Cacheable rules so lookup by id and lookup by SKU are cached separately](../images/spring-boot-microservices-a-to-z-caching/1788106014046-343957799.png)

---

## 11. Error Handling & Troubleshooting

Most Caching related problems come from misunderstanding which nested rules apply.

| Problem | Likely Cause | Fix |
|---|---|---|
| Only one of several expected caches gets updated | A nested rule was accidentally omitted from the grouped declaration | Review every nested rule inside the Caching declaration |
| The code fails to compile with a duplicate annotation error | The same annotation type was placed directly on the method without grouping | Wrap the repeated annotations inside Caching as shown earlier |
| Two key strategies interfere with each other unexpectedly | Both nested Cacheable rules pointed at the same cache name | Use distinct cache names for each key strategy as shown earlier |
| A grouped eviction only clears one of two expected caches | One nested CacheEvict rule was missing from the group | Include every needed CacheEvict rule inside the grouped declaration |

> **Note**
> 
> Only reach for Caching when a single method needs multiple cache rules. A method needing just one rule should use Cacheable CachePut or CacheEvict directly for clarity.

---

## 12. Testing Performance & Security

### Testing

Verify every nested rule inside a Caching declaration behaves correctly both individually and together for the same method call.

### Performance

Each nested rule adds its own cache operation so a method with several grouped rules performs proportionally more cache work per call.

### Security

The security considerations for Cacheable CachePut and CacheEvict apply identically to each nested rule inside a Caching declaration.

---

## 13. Best Practices

- Use Caching only when a single method needs multiple cache rules
- Prefer Cacheable CachePut or CacheEvict directly for a single simple rule
- Use distinct cache names when grouping multiple key strategies together
- Review every nested rule carefully since a missing one is easy to overlook
- Keep grouped declarations focused rather than combining unrelated concerns

### Key Takeaway

1. Caching groups multiple cache rules onto a single method as one declaration
2. It exists to work around Java's limit on repeating the same annotation type
3. It can mix Cacheable CachePut and CacheEvict together in one method
4. It completes the full set of core cache annotations covered in this module

