# In-Memory Cache

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-in-memory-cache

*An in memory cache stores data directly inside the application's own JVM heap making it the fastest possible caching option though it comes with real limitations worth understanding.*

![A cached value stored directly in the application JVM heap giving instant access with no network hop](../images/spring-boot-microservices-a-to-z-in-memory-cache/1788106345657-701496338.png)

---

## 1. What is an In-Memory Cache?

An in memory cache stores data directly within the running application's own JVM heap memory rather than in any external system.

It is the simplest concrete CacheManager implementation and served as the local development example used throughout the earlier topics in this module.

Because the data lives inside the same process there is no network hop involved making access extremely fast.

Caffeine covered in the next topic is the natural evolution of this same in memory idea into a full featured production grade library.

> 💡 **Definition**
> 
> An in memory cache stores data directly inside the running application's own JVM heap memory giving the fastest possible access with no network involved.

---

## 2. Why In-Memory Caching Matters

Nothing beats the speed of data that already lives inside the same process reading it.

An in memory cache delivers that speed with the simplest possible setup making it a natural starting point before more advanced providers are needed.

### What In-Memory Caching Provides

- The fastest possible access since no network hop is involved
- The simplest possible setup requiring no external infrastructure
- A natural fit for local development and single instance applications
- The conceptual foundation Caffeine covered next builds directly on

---

## 3. Analogy: Notes Kept In Short Term Memory

Think of an in memory cache like keeping notes in your own short term memory while working which is instantly recalled but forgotten entirely once you sleep rather than writing those notes down in a shared notebook everyone can access.

> 💡 **Analogy**
> 
> Notes kept purely in short term memory are recalled instantly while you are awake but vanish completely once you sleep and are never visible to a coworker anyway. An in memory cache plays that exact same fast but fragile and unshared role for an application.

![A person keeping notes in short term memory recalled instantly while awake but forgotten after sleep](../images/spring-boot-microservices-a-to-z-in-memory-cache/1788106346240-700489335.png)

---

## 4. Core Concepts

A few core ideas define exactly what an in memory cache offers and what it does not.

### 4.1 Fastest Possible Access

Since the data lives inside the same JVM process reading it involves no network hop at all.

### 4.2 Lost On Restart

Because the data lives only in heap memory it disappears entirely whenever the application restarts.

### 4.3 Not Shared Across Instances

Each running instance has its own separate in memory cache with no visibility into what another instance has stored.

![Core in memory cache ideas including fastest possible access lost on restart and not shared across instances](../images/spring-boot-microservices-a-to-z-in-memory-cache/1788106346805-73549637.png)

---

## 5. How It Works

A cache miss stores directly into the same process's heap memory for immediate reuse.

1. A cacheable method misses on its first call
2. The result is stored directly in the JVM heap memory of the current instance
3. That same instance reads the value back instantly on a later call
4. No network round trip is ever involved for either the write or the read

![A cacheable method missing on first call storing the result in JVM heap memory with the same instance reading it back instantly](../images/spring-boot-microservices-a-to-z-in-memory-cache/1788106347372-125258387.png)

---

## 6. Architecture & Components

An in memory cache is the simplest concrete implementation behind the CacheManager.

- ConcurrentMapCacheManager as the basic built in in memory implementation
- The JVM heap as the actual storage location
- Caffeine covered in the next topic as a more advanced in memory alternative
- Distributed cache covered later in this module as the multi instance alternative

| Property | In-Memory Cache Behavior |
|---|---|
| Speed | Fastest possible with no network hop |
| Survives restart | No |
| Shared across instances | No |

---

## 7. Setup & Configuration

A basic in memory CacheManager is registered directly with the specific cache names it should manage.

**java**

```java
@Bean
public CacheManager cacheManager() { return new ConcurrentMapCacheManager("products");
}
```

This creates a simple in memory cache named products backed entirely by the application's own JVM heap.

---

## 8. Basic Implementation

The same cache annotations work identically regardless of which CacheManager is underneath.

**java**

```java
@Cacheable("products")
public Product findById(Long id) { return productRepository.findById(id).orElseThrow();
}
```

This method behaves exactly as already described throughout this module simply storing its result directly in the application's own heap memory.

---

## 9. Advanced Concepts

The simplest in memory implementations carry a real risk worth understanding before relying on them broadly.

### 9.1 Unbounded Growth Risk

A basic in memory cache with no eviction policy configured can grow without any limit as new entries keep accumulating.

### 9.2 Why This Matters For Production

Unbounded growth eventually risks running out of available heap memory which is exactly the problem Caffeine covered in the next topic solves properly.

![No eviction policy configured causing unbounded cache growth and eventual out of memory risk](../images/spring-boot-microservices-a-to-z-in-memory-cache/1788106347923-277826483.png)

---

## 10. Practical / Real-World Usage

A single instance development service shows exactly where a basic in memory cache fits well.

- A service runs as a single instance during local development
- A simple in memory cache is used since no distributed consistency is needed yet
- Developers get fast iteration without needing any external caching infrastructure
- The same code later swaps to a production grade provider without any application changes

![A single instance development service using a simple in memory cache for fast local iteration](../images/spring-boot-microservices-a-to-z-in-memory-cache/1788106348506-398467660.png)

---

## 11. Error Handling & Troubleshooting

Most in memory cache problems come from expecting behavior it was never designed to provide.

| Problem | Likely Cause | Fix |
|---|---|---|
| Cached data disappears after a deployment | This is expected since an in memory cache does not survive a restart | Use a distributed cache covered later if persistence across restarts is needed |
| Different instances show inconsistent cached data | Each instance keeps its own separate in memory cache | Use a distributed cache covered later for multi instance consistency |
| Memory usage grows steadily over time | No eviction policy limits how much data accumulates | Move to Caffeine covered next which supports proper eviction |
| An out of memory error occurs under sustained load | An unbounded in memory cache consumed too much heap | Bound the cache size using a more capable provider like Caffeine |

> **Note**
> 
> A basic in memory cache is ideal for local development and single instance experimentation. It is rarely the right long term choice for production traffic at scale.

---

## 12. Testing Performance & Security

### Testing

An in memory cache is especially convenient for tests since it requires no external infrastructure to set up.

### Performance

It delivers the best possible raw performance of any provider but that speed comes with the trade offs around persistence and sharing.

### Security

Data never leaves the process boundary which reduces certain risks though it offers no protection against what happens inside that same process.

---

## 13. Best Practices

- Use a basic in memory cache for local development and simple experimentation
- Avoid relying on it for production traffic at meaningful scale
- Move to Caffeine covered next once eviction control matters
- Move to a distributed cache covered later once multiple instances need consistency
- Never assume cached data survives an application restart

### Key Takeaway

1. An in memory cache stores data directly in the application's own JVM heap
2. It offers the fastest possible access with the simplest possible setup
3. It does not survive a restart and is never shared across instances
4. Caffeine covered next is its natural production grade evolution

