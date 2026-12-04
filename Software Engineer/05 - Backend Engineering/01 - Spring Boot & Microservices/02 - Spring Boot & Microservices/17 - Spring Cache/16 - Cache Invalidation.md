# Cache Invalidation

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-cache-invalidation

*Cache invalidation removes a stale entry in direct response to a correctness event rather than a capacity limit distinguishing it clearly from the cache eviction.*

![Underlying data changing somewhere else triggering invalidation so the stale copy is removed before it misleads anyone](../images/spring-boot-microservices-a-to-z-cache-invalidation/1788106779350-383740227.png)

---

## 1. What is Cache Invalidation?

Cache invalidation is the removal of an entry specifically because the underlying data it represents has changed.

This differs from cache eviction which is driven by capacity limits or a time based expiration rather than a specific correctness event.

Invalidation becomes especially challenging in a microservices system where the data change might happen in an entirely different service than the one holding the stale cached copy.

It is widely regarded as one of the hardest problems in caching precisely because it requires reliably knowing exactly when and where data changed.

> 💡 **Definition**
> 
> Cache invalidation is the removal of a cache entry triggered by a specific correctness event indicating the underlying data has changed.

---

## 2. Why Cache Invalidation Matters

A cache entry that outlives the correctness of the data it represents actively misleads anyone reading it.

Invalidation ensures a stale entry disappears the moment the underlying data is known to have changed rather than waiting for a TTL to eventually expire it.

### What Cache Invalidation Provides

- Immediate correctness the moment a genuine data change is known
- A clear distinction from capacity driven eviction
- A pattern for propagating a change across multiple services each holding their own cache
- A more precise alternative to waiting on a TTL when correctness matters immediately

---

## 3. Analogy: A Product Recall

Think of cache invalidation like a product recall issued immediately once a defect is discovered notifying every store carrying that batch rather than waiting for the normal restocking schedule as a routine time based cycle.

> 💡 **Analogy**
> 
> A normal restocking schedule as an analogy for TTL happens on a predictable timer regardless of anything specific going wrong. A recall instead fires immediately the moment a defect is discovered notifying every affected store right away. Cache invalidation plays that exact same immediate correctness driven role.

![A product defect discovered triggering an immediate recall notifying every store compared to a normal restocking schedule](../images/spring-boot-microservices-a-to-z-cache-invalidation/1788106780020-275466110.png)

---

## 4. Core Concepts

A few core ideas distinguish invalidation from the eviction concept.

### 4.1 Correctness Driven Not Capacity Driven

Invalidation happens because data is known to be wrong rather than because a cache ran out of room.

### 4.2 Triggered By A Specific Event

Invalidation is set off by a concrete event such as an update elsewhere in the system rather than a passive timer or capacity check.

### 4.3 The Hardest Part Of Caching

Reliably knowing exactly when and where data changed across a distributed system is widely considered one of the hardest problems in software.

![Core invalidation ideas including correctness driven rather than capacity driven triggered by a specific event and widely regarded as the hardest part of caching](../images/spring-boot-microservices-a-to-z-cache-invalidation/1788106780667-579673373.png)

---

## 5. How It Works

Event driven invalidation propagates a change across every service holding a stale copy.

1. Data is updated in one service
2. That service publishes a change event
3. Other services already holding their own cached copy consume that event
4. Each affected service evicts its own stale cached copy in response

![Data updated in one service publishing a change event consumed by other services each evicting their own cached copy in response](../images/spring-boot-microservices-a-to-z-cache-invalidation/1788106781318-320597828.png)

---

## 6. Architecture & Components

Cache invalidation combines mechanisms with a distributed event propagation pattern.

- CacheEvict as the mechanism removing the stale entry
- A message or event system publishing change notifications across services
- Redis covered earlier as the shared store multiple services might both read from
- TTL as a fallback safety net when an invalidation event is somehow missed

| Concept | Trigger |
|---|---|
| Cache eviction | Capacity or time limit reached |
| Cache invalidation | A specific correctness event |

---

## 7. Setup & Configuration

An event listener triggers a targeted eviction using CacheEvict in response to an external change event.

**java**

```java
@EventListener
@CacheEvict(value = "inventory", key = "#event.productId")
public void onInventoryChanged(InventoryChangedEvent event) {
}
```

This evicts the matching inventory cache entry the moment an inventory changed event is received rather than waiting for that entry's TTL to eventually expire.

---

## 8. Basic Implementation

The service that owns the change publishes an event other services react to.

**java**

```java
public void updateInventory(Long productId, int quantity) { inventoryRepository.update(productId, quantity); eventPublisher.publishEvent(new InventoryChangedEvent(productId));
}
```

Publishing this event alongside the actual update lets every other service above react and invalidate its own stale copy.

---

## 9. Advanced Concepts

Bumping a version key offers an alternative to deleting individual entries one by one.

### 9.1 The Cost Of Deleting Every Entry

Explicitly deleting every matching cache entry individually can be slow and error prone especially across a large or distributed dataset.

### 9.2 Version Key Bumping

Bumping a version key included as part of the cache key effectively invalidates every old entry at once since new lookups simply use a different key going forward.

![Deleting every matching entry individually being slow and error prone compared to bumping a version key so old entries are simply ignored going forward](../images/spring-boot-microservices-a-to-z-cache-invalidation/1788106781917-921682856.png)

---

## 10. Practical / Real-World Usage

An inventory update propagating across services shows event driven invalidation solving a genuine distributed problem.

- The warehouse service updates inventory for a specific product
- A change event is published to every interested service
- The order service which caches its own copy of that same inventory data consumes the event
- The order service evicts its stale cached copy in direct response

![Inventory updated by the warehouse service publishing a change event that the order service consumes to evict its stale cached copy](../images/spring-boot-microservices-a-to-z-cache-invalidation/1788106782500-783269816.png)

---

## 11. Error Handling & Troubleshooting

Most cache invalidation related problems come from a missed event or a mismatched key.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service still shows outdated data after an update elsewhere | The invalidation event was missed or never consumed | Verify the event was published and the listener is subscribed |
| The wrong entry gets invalidated | The key used in the eviction does not match the key used when caching | Align key expressions as for custom cache keys |
| Invalidation events arrive but do nothing | The listener method itself is missing the CacheEvict annotation | Add CacheEvict to the event listener as shown in the setup section |
| Stale data lingers indefinitely if an event is dropped | No fallback safety net exists for a missed event | Pair invalidation with a TTL as a fallback |

> **Note**
> 
> Always pair event driven invalidation with a TTL as a fallback safety net. Events can occasionally be missed and a TTL guarantees an entry cannot stay stale forever.

---

## 12. Testing Performance & Security

### Testing

Verify that a change event triggers eviction in every service expected to react to it.

### Performance

Event driven invalidation adds a small propagation delay across services but is far more immediate than waiting for a TTL to elapse.

### Security

Change events themselves should be authenticated within the messaging system to prevent an untrusted source from triggering unwanted eviction.

---

## 13. Best Practices

- Reserve invalidation for genuine correctness events rather than routine capacity management
- Always pair invalidation with a TTL as a fallback safety net
- Consider version key bumping for bulk invalidation rather than deleting entries one by one
- Ensure change events are reliably published whenever the underlying data changes
- Keep cache keys consistent so an invalidation event targets the correct entry

### Key Takeaway

1. Cache invalidation removes an entry in response to a correctness event
2. It differs clearly from the capacity driven eviction
3. Event driven invalidation propagates a change across every service holding a stale copy
4. A TTL remains an essential fallback in case an event is ever missed

