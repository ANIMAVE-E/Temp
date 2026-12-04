# @CacheEvict

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-cacheevict

*CacheEvict removes an entry from the cache rather than updating it making it the natural fit for delete operations and forced invalidation.*

![A delete or invalidate operation running removing the matching cache entry so the next read repopulates through Cacheable](../images/spring-boot-microservices-a-to-z-cacheevict/1788105930045-949431579.png)

---

## 1. What is @CacheEvict?

CacheEvict is a cache annotation that removes an entry from the cache rather than storing or updating a value the way CachePut does.

It completes the trio of core cache annotations alongside Cacheable and CachePut earlier in this module.

CacheEvict is the right tool whenever a genuine delete happened or whenever an entry simply needs to be invalidated for the next read to repopulate.

It can target a single specific entry or clear an entire cache depending on the situation.

> 💡 **Definition**
> 
> CacheEvict is the annotation that removes an entry or an entire cache rather than storing or updating a value keeping stale data from lingering.

---

## 2. Why @CacheEvict Matters

A deleted or invalidated piece of data must never continue being served from a stale cache entry.

CacheEvict guarantees that a removed or invalidated entry disappears so the next legitimate read either finds nothing or repopulates fresh through Cacheable.

### What @CacheEvict Provides

- Guaranteed removal of a stale or deleted entry from the cache
- Optional clearing of an entire cache when many entries need invalidating at once
- Control over whether eviction happens before or after the method runs
- The removal counterpart to CachePut which instead updates an entry

---

## 3. Analogy: Removing An Outdated Bulletin Board Notice

Think of CacheEvict like a staff member removing an outdated notice from an office bulletin board leaving an empty spot rather than immediately pinning up new text the way CachePut would.

> 💡 **Analogy**
> 
> CachePut replaces an outdated notice with a freshly written one in a single motion. CacheEvict instead simply removes the outdated notice leaving an empty spot until something new eventually gets posted. Both prevent an outdated notice from misleading anyone who reads the board.

![An office bulletin board with an outdated notice removed by a staff member leaving an empty spot until a new notice is posted](../images/spring-boot-microservices-a-to-z-cacheevict/1788105931555-631750328.png)

---

## 4. Core Concepts

A few core ideas define exactly how CacheEvict behaves.

### 4.1 Removes Rather Than Updates

CacheEvict's defining behavior is removing an entry entirely rather than replacing its content the way CachePut does.

### 4.2 Single Entry Or All Entries

CacheEvict can target one specific entry by key or clear an entire cache using its all entries option.

### 4.3 Timing Control

CacheEvict can be configured to evict either after the method completes successfully or unconditionally before it even runs.

![Core CacheEvict ideas including removes rather than updates single entry or all entries and timing control before or after the method](../images/spring-boot-microservices-a-to-z-cacheevict/1788105932669-307064904.png)

---

## 5. How It Works

A typical CacheEvict call removes the matching entry alongside the method's own logic.

1. An annotated delete or invalidate method is called
2. A key is computed from the arguments using the same rules
3. The matching entry is removed from the cache
4. The method body also runs normally performing whatever underlying operation it represents

![An annotated delete method called with a key computed removing the matching cache entry while the method body also runs normally](../images/spring-boot-microservices-a-to-z-cacheevict/1788105933485-313456505.png)

---

## 6. Architecture & Components

CacheEvict completes the core trio of annotations alongside Cacheable and CachePut.

- EnableCaching as the required prerequisite
- The same CacheManager supplying the storage underneath
- Cache key generation ensuring the correct entry is targeted
- Cacheable which naturally repopulates an evicted entry on the next read

| Annotation | Effect On The Cache |
|---|---|
| Cacheable | Reads and stores on a miss |
| CachePut | Always writes a fresh value |
| CacheEvict | Removes an entry or an entire cache |

---

## 7. Setup & Configuration

CacheEvict requires nothing beyond EnableCaching and a valid CacheManager.

**java**

```java
@CacheEvict(value = "products", key = "#id")
public void deleteProduct(Long id) { productRepository.deleteById(id);
}
```

This removes the matching products cache entry for the given id at the same time the underlying database row is deleted.

---

## 8. Basic Implementation

Clearing an entire cache is useful when many entries need invalidating at once rather than one at a time.

**java**

```java
@CacheEvict(value = "products", allEntries = true)
public void refreshCatalog() { catalogSyncService.resync();
}
```

Setting all entries to true clears the entire products cache in one call rather than requiring a separate eviction for every individual entry.

---

## 9. Advanced Concepts

Choosing when eviction happens matters when the underlying method can fail.

### 9.1 Default Eviction After Success

By default eviction happens only after the method completes successfully so a failed method never triggers an eviction.

### 9.2 Eviction Before Invocation

Setting before invocation to true evicts the entry unconditionally before the method even runs guaranteeing removal regardless of the outcome.

![Default eviction after the method completes never happening on failure compared to before invocation set to true evicting regardless of outcome](../images/spring-boot-microservices-a-to-z-cacheevict/1788105934142-384822426.png)

---

## 10. Practical / Real-World Usage

A product deletion by an admin shows CacheEvict keeping the cache honest after a genuine delete.

- An admin deletes a product through an admin interface
- CacheEvict is applied to the delete method
- The underlying database row is removed
- The matching cache entry is also removed so no stale copy remains

![An admin deleting a product with CacheEvict applied removing both the database row and the matching cache entry](../images/spring-boot-microservices-a-to-z-cacheevict/1788105934747-75701372.png)

---

## 11. Error Handling & Troubleshooting

Most CacheEvict related problems come from timing mismatches or targeting the wrong scope.

| Problem | Likely Cause | Fix |
|---|---|---|
| A deleted item still appears cached | The eviction key does not match the key used when the item was originally cached | Align the key expression as for Cacheable and CachePut |
| Eviction never happens after a failed delete | The default after invocation timing skips eviction on failure | Set before invocation to true as covered in the advanced section |
| Too many unrelated entries get cleared at once | All entries was used when only a single specific entry needed removal | Target a specific key instead of all entries where possible |
| Performance drops after a bulk eviction | Every subsequent read now misses and repopulates at once | Expect and plan for this recovery cost after a bulk invalidation |

> **Note**
> 
> Use before invocation carefully. Evicting before the method runs guarantees removal even on failure but means a failed operation still clears a potentially still valid entry.

---

## 12. Testing Performance & Security

### Testing

Verify that a delete operation removes the matching cache entry and that a subsequent read repopulates correctly.

### Performance

A bulk eviction using all entries can cause a temporary spike in load as many subsequent reads all miss and repopulate at once.

### Security

Ensure the delete method itself performs any authorization checks needed since CacheEvict does not add access control on its own.

---

## 13. Best Practices

- Use CacheEvict for genuine deletes and forced invalidation
- Target a specific key rather than all entries when only one item changed
- Use before invocation only when eviction must happen regardless of outcome
- Keep key expressions consistent across Cacheable CachePut and CacheEvict for the same entity
- Plan for a temporary load spike after a bulk eviction

### Key Takeaway

1. CacheEvict removes an entry or an entire cache rather than updating it
2. It completes the core trio alongside Cacheable and CachePut
3. It can target a single entry or clear everything using all entries
4. Its timing relative to the method can be controlled through before invocation

