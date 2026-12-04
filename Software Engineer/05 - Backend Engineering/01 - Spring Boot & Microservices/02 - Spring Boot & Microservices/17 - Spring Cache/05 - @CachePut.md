# @CachePut

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-cacheput

*CachePut always runs the method and then updates the cache with the fresh result making it the natural fit for keeping a cache accurate through update operations.*

![A method always running regardless of cache state with the fresh result used to update the cache](../images/spring-boot-microservices-a-to-z-cacheput/1788105851540-163033949.png)

---

## 1. What is @CachePut?

CachePut is a cache annotation that always executes the underlying method and then writes the result into the cache.

This differs directly from Cacheable which skips the method entirely on a cache hit.

CachePut is the right tool whenever the method itself represents a genuine update such as saving new data to a database.

It uses the exact same key derivation rules for Cacheable so it updates the matching entry rather than creating an unrelated one.

> 💡 **Definition**
> 
> CachePut is the annotation that always runs the underlying method and writes its result into the cache keeping a cached entry synchronized with a genuine update.

---

## 2. Why @CachePut Matters

An update operation must always run regardless of what is currently sitting in the cache.

CachePut lets that update run normally while still keeping the cache synchronized with the fresh result in a single step.

### What @CachePut Provides

- Guaranteed execution of an update method regardless of cache state
- A cache automatically refreshed with the exact result of that update
- Avoidance of an extra round trip that a simple evict and refetch approach would require
- A natural complement to Cacheable for read operations

---

## 3. Analogy: Updating A Team Status Whiteboard

Think of CachePut like a worker who always does the actual work first and then updates a shared status whiteboard with the fresh result rather than ever skipping the work based on what the whiteboard currently shows.

> 💡 **Analogy**
> 
> A librarian checking the returns desk for Cacheable sometimes skips a trip entirely. A worker updating a status whiteboard never skips the actual work since the whiteboard exists purely to reflect what just happened. CachePut plays that exact same always update role.

![A worker always doing the actual work first then updating a team status whiteboard with the fresh result](../images/spring-boot-microservices-a-to-z-cacheput/1788105852131-554692085.png)

---

## 4. Core Concepts

A few core ideas define exactly how CachePut differs from Cacheable.

### 4.1 Always Executes The Method Body

Unlike Cacheable CachePut never skips the method body regardless of what the cache currently holds.

### 4.2 Updates Rather Than Reads

CachePut writes into the cache after running rather than reading from it beforehand.

### 4.3 Same Key Semantics As Cacheable

CachePut derives its key using the same rules for Cacheable ensuring it updates the correct existing entry.

![Core CachePut ideas including always executes the method body updates rather than reads and same key semantics as Cacheable](../images/spring-boot-microservices-a-to-z-cacheput/1788105852697-680058365.png)

---

## 5. How It Works

A typical CachePut call runs the method unconditionally before touching the cache at all.

1. An annotated update method is called
2. The method body runs unconditionally with no cache check beforehand
3. A key is computed from the arguments using the same rules
4. The matching cache entry is overwritten with the freshly computed result

![An annotated update method running unconditionally with a key computed and the matching cache entry overwritten with the fresh result](../images/spring-boot-microservices-a-to-z-cacheput/1788105853279-336175616.png)

---

## 6. Architecture & Components

CachePut sits alongside Cacheable as one of the core cache annotations in this module.

- EnableCaching as the required prerequisite
- The same CacheManager supplying the storage underneath
- Cache key generation ensuring the correct entry is targeted
- CacheEvict covered in the next topic as the removal counterpart to this update annotation

| Annotation | Method Execution |
|---|---|
| Cacheable | Skipped on a cache hit |
| CachePut | Always executed |

---

## 7. Setup & Configuration

CachePut requires nothing beyond EnableCaching and a valid CacheManager.

**java**

```java
@CachePut(value = "products", key = "#product.id")
public Product updateProduct(Product product) { return productRepository.save(product);
}
```

This always saves the product and then updates the products cache entry keyed by the product's id with the freshly saved result.

---

## 8. Basic Implementation

Matching the key exactly between Cacheable and CachePut ensures both target the same entry.

**java**

```java
@Cacheable(value = "products", key = "#id")
public Product findById(Long id) {... } @CachePut(value = "products", key = "#result.id")
public Product updateProduct(Product product) {... }
```

Keeping both annotations pointed at the same cache name and equivalent key expressions is what guarantees the update refreshes the entry a later read will find.

---

## 9. Advanced Concepts

CachePut avoids an inefficiency that a naive evict and refetch approach would introduce.

### 9.1 The Evict And Refetch Alternative

Simply evicting an entry after an update and relying on the next Cacheable call to repopulate it works but forces an unnecessary extra round trip on that next call.

### 9.2 CachePut Avoids The Extra Round Trip

CachePut updates the entry directly with data already computed during the update itself avoiding that extra round trip entirely.

![Evicting and forcing a fresh lookup requiring an extra round trip compared to CachePut updating the entry directly with no extra round trip](../images/spring-boot-microservices-a-to-z-cacheput/1788105853865-469328702.png)

---

## 10. Practical / Real-World Usage

A product update by an admin shows CachePut keeping both the database and the cache synchronized in one step.

- An admin updates a product's details through an admin interface
- CachePut is applied to the update method
- The database is always written with the new details regardless of cache state
- The cache is also refreshed with those exact same new details in the same call

![An admin updating product details with CachePut applied writing the database and refreshing the cache with the same new details](../images/spring-boot-microservices-a-to-z-cacheput/1788105854429-538923819.png)

---

## 11. Error Handling & Troubleshooting

Most CachePut related problems come from key mismatches between it and Cacheable.

| Problem | Likely Cause | Fix |
|---|---|---|
| A read still returns the old value after an update | The CachePut key does not match the Cacheable key used for reads | Align the key expressions exactly as shown in the basic implementation |
| The method appears to be skipped unexpectedly | CachePut was confused with Cacheable which does skip on a hit | Confirm CachePut is used since it always executes unlike Cacheable |
| An unrelated cache entry gets overwritten | The key expression referenced the wrong field | Verify the key expression targets the correct identifying field |
| Cache and database fall out of sync after a failure | An exception during the update left the cache in an inconsistent state | Handle failures explicitly rather than relying on CachePut alone for consistency |

> **Note**
> 
> CachePut and Cacheable must use matching key expressions for the same logical entity. A mismatch quietly leaves stale data behind for future reads.

---

## 12. Testing Performance & Security

### Testing

Verify that a CachePut annotated method always runs and that a subsequent read reflects the freshly updated value.

### Performance

CachePut adds one cache write per call which is a small cost compared to the extra round trip an evict and refetch approach would require.

### Security

Ensure the update method itself performs any authorization checks needed since CachePut does not add access control on its own.

---

## 13. Best Practices

- Use CachePut for genuine update operations rather than reads
- Keep key expressions consistent between CachePut and Cacheable for the same entity
- Prefer CachePut over an evict and refetch approach when the fresh result is already available
- Handle failures during an update explicitly to avoid an inconsistent cache
- Pair CachePut with CacheEvict covered next for operations that remove data

### Key Takeaway

1. CachePut always runs the method and then writes the result into the cache
2. It differs from Cacheable which skips the method entirely on a hit
3. Matching key expressions between the two keeps reads and updates synchronized
4. It avoids the extra round trip a naive evict and refetch approach would require

