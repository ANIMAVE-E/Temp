# Cache Eviction

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-cache-eviction

*Cache eviction is the broader concept of removing entries from a cache to keep it bounded encompassing the time based and manual mechanisms plus size based algorithms.*

![A cache with limited capacity where eviction removes entries to make room keeping capacity bounded over time](../images/spring-boot-microservices-a-to-z-cache-eviction/1788106695616-252221425.png)

---

## 1. What is Cache Eviction?

Cache eviction is the umbrella concept covering every way an entry can be removed from a cache to keep it within its intended bounds.

TTL is one form of eviction triggered by time and CacheEvict is another form triggered manually by explicit code.

This topic adds a third trigger namely size based eviction which activates once a cache reaches its configured maximum capacity.

Size based eviction relies on an algorithm to decide exactly which entry to remove when the cache is already full.

> 💡 **Definition**
> 
> Cache eviction is the umbrella concept covering every mechanism that removes an entry from a cache including time based manual and size based triggers.

---

## 2. Why Cache Eviction Matters

A cache with unlimited growth already flagged as a risk in the basic in memory cache topic eventually exhausts available memory.

Eviction keeps a cache bounded by removing entries deliberately rather than letting it grow forever.

### What Cache Eviction Provides

- A bounded predictable memory footprint regardless of traffic volume
- A deliberate choice about which entries matter enough to keep
- A unifying concept tying together TTL and CacheEvict
- The foundation size based algorithms like the ones in Caffeine rely on

---

## 3. Analogy: A Library With Limited Shelf Space

Think of cache eviction like a library with limited shelf space pulling rarely borrowed books whether because a book has not been checked out in years or because almost nobody borrows it at all.

> 💡 **Analogy**
> 
> A library cannot keep every book forever once shelf space runs out. Some books get pulled because they have not been checked out in a long time and others because hardly anyone ever borrows them. Cache eviction plays that exact same role deciding which entries stay and which go.

![A library with limited shelf space pulling rarely borrowed books either not checked out in years or almost never borrowed](../images/spring-boot-microservices-a-to-z-cache-eviction/1788106696202-529261065.png)

---

## 4. Core Concepts

Cache eviction is triggered by one of three distinct mechanisms.

### 4.1 Size Based Trigger

A size based trigger activates once a cache reaches its configured maximum capacity and needs room for a new entry.

### 4.2 Time Based Trigger

A time based trigger is exactly the TTL mechanism removing an entry once its configured duration elapses.

### 4.3 Manual Trigger

A manual trigger is exactly the CacheEvict annotation removing an entry in response to explicit application logic.

![Core eviction ideas including size based trigger time based trigger as TTL and manual trigger as CacheEvict](../images/spring-boot-microservices-a-to-z-cache-eviction/1788106696770-387769537.png)

---

## 5. How It Works

Size based eviction specifically relies on an algorithm to choose which entry to remove.

1. The cache reaches its configured maximum size limit
2. An eviction algorithm picks a victim entry to remove
3. That victim entry is removed
4. The new entry fits into the freed space

![A cache reaching its configured limit with an eviction algorithm picking a victim entry removed to make room for the new entry](../images/spring-boot-microservices-a-to-z-cache-eviction/1788106697353-315221513.png)

---

## 6. Architecture & Components

Cache eviction unifies mechanisms spread across several earlier topics in this module.

- TTL as the time based trigger
- CacheEvict as the manual trigger
- Caffeine's maximum size as the size based trigger
- Cache invalidation covered in the next topic as a related but distinct correctness driven concept

| Algorithm | Chooses To Evict |
|---|---|
| LRU | The least recently used entry |
| LFU | The least frequently used entry |
| Window TinyLFU | A hybrid balancing recency and frequency |

---

## 7. Setup & Configuration

Configuring a maximum size is what activates size based eviction.

**java**

```java
Caffeine.newBuilder().maximumSize(1000).build();
```

Once this cache reaches one thousand entries Caffeine's built in algorithm begins evicting entries automatically to make room for new ones.

---

## 8. Basic Implementation

No application code is needed to trigger size based eviction since it happens automatically once configured.

**java**

```java
@Cacheable("products")
public Product findById(Long id) { return productRepository.findById(id).orElseThrow();
}
```

This method behaves exactly as already described earlier in this module while the underlying cache silently evicts entries once its configured limit is reached.

---

## 9. Advanced Concepts

Different eviction algorithms optimize for different access patterns.

### 9.1 LRU Focuses On Recency

Least recently used eviction removes whichever entry has gone the longest without being accessed regardless of how often it was historically used.

### 9.2 LFU Focuses On Frequency

Least frequently used eviction instead removes whichever entry has been accessed the fewest times overall.

![LRU evicting the least recently used entry focused on recency compared to LFU evicting the least frequently used entry focused on frequency](../images/spring-boot-microservices-a-to-z-cache-eviction/1788106697952-443446667.png)

---

## 10. Practical / Real-World Usage

A Caffeine cache reaching capacity shows the practical payoff of a well designed eviction algorithm.

- A Caffeine cache reaches its configured maximum size
- Its Window TinyLFU algorithm decides which entry to evict
- That algorithm balances both recency and frequency rather than relying on just one signal
- A high hit rate is maintained even under real sustained production load

![A Caffeine cache reaching maximum size with the Window TinyLFU algorithm picking a victim and maintaining a high hit rate under real load](../images/spring-boot-microservices-a-to-z-cache-eviction/1788106698516-490877791.png)

---

## 11. Error Handling & Troubleshooting

Most cache eviction related problems come from confusing which trigger is responsible for a removal.

| Problem | Likely Cause | Fix |
|---|---|---|
| An entry disappears sooner than expected | It was a TTL expiring rather than size based eviction | Check the configured TTL before assuming size based eviction is responsible |
| Hit rate drops noticeably under heavy load | The configured maximum size is too small for the actual working set | Increase the maximum size configuration |
| Frequently used entries get evicted too easily | A pure LRU style algorithm was used where frequency also matters | Use an algorithm like Window TinyLFU that accounts for frequency too |
| An entry expected to be evicted is never removed | No size limit was configured leaving only TTL or manual eviction active | Configure a maximum size to enable size based eviction as covered earlier |

> **Note**
> 
> Size based time based and manual eviction can all be active on the same cache simultaneously. Understanding which one removed a given entry matters when troubleshooting.

---

## 12. Testing Performance & Security

### Testing

Verify that a cache evicts entries once its configured maximum size is exceeded.

### Performance

A well chosen eviction algorithm directly affects hit rate under real load which is why Caffeine's Window TinyLFU performs well in practice.

### Security

Eviction has no direct security implication on its own though it interacts with the sensitive data considerations elsewhere in this module.

---

## 13. Best Practices

- Configure a maximum size to activate size based eviction where appropriate
- Choose an eviction algorithm that matches the actual access pattern
- Understand which trigger is responsible before troubleshooting an unexpected removal
- Combine size based time based and manual eviction deliberately rather than relying on just one
- Monitor hit rate to detect when the configured limit no longer fits the workload

### Key Takeaway

1. Cache eviction is the umbrella concept spanning size time and manual triggers
2. TTL and CacheEvict are two of the three eviction triggers
3. Size based eviction relies on an algorithm like LRU LFU or Window TinyLFU
4. The right algorithm depends on the actual access pattern of the cached data

