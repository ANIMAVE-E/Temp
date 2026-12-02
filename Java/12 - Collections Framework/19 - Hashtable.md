# Hashtable

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/hashtable

**Hashtable** is the oldest Map implementation covered in this module, older than the Map interface itself. It stores key-value pairs the same way HashMap does, but it makes two decisions that set it apart from every other Map covered so far: every method is **synchronized**, and it flatly **rejects null** keys and values.

This topic covers where Hashtable came from and why it predates the rest of the Collections Framework, exactly like Vector does among the List implementations, what its synchronization actually costs, the null rejection gotcha that trips up code migrated from HashMap, and why modern concurrent code reaches for ConcurrentHashMap instead of Hashtable.

---

## 1. A Legacy Class That Predates the Collections Framework

**Hashtable** shipped in JDK 1.0, years before the Collections Framework existed as a unified design. It sits in exactly the same historical position as **Vector**, the legacy List implementation covered earlier in this module: both were originally standalone classes with their own ad hoc APIs, and both were **retrofitted** in JDK 1.2 to implement the newer, unified interfaces, List for Vector and Map for Hashtable, so that older code could keep working inside the new framework.

This retrofitting is why Hashtable can be used anywhere a Map is expected today, put(), get(), remove(), containsKey(), all behave the same way they do on any other Map implementation covered in this module.  
Its internal defaults and edge case behavior, however, still carry the marks of its much older origins.

![Timeline from JDK 1.0 with Hashtable and Vector, to JDK 1.2 when the Collections Framework was introduced, to Hashtable being retrofitted to implement Map](images/hashtable/1784286931137-159566554.png)

*Hashtable predates the Collections Framework entirely, exactly like Vector does among List implementations.*

```java
import java.util.Hashtable;
import java.util.Map;

Map<String, Integer> inventory = new Hashtable<>();
inventory.put("apples", 50);
inventory.put("bananas", 30);

System.out.println(inventory.get("apples"));   // 50
System.out.println(inventory.size());            // 2
```

---

## 2. Every Method Is Synchronized

Hashtable makes every one of its public methods, put(), get(), remove(), containsKey(), size(), all of it, **synchronized**. Internally that means each call acquires a lock on the Hashtable instance before doing any work and releases it afterward, guaranteeing that only one thread can be actively inside any Hashtable method at a time.

This is what made Hashtable historically **thread-safe by default**, multiple threads reading and writing the same Hashtable concurrently could never corrupt its internal state. HashMap, by contrast, offers no such guarantee at all, concurrent modification of a plain HashMap from multiple threads can corrupt it or throw a ConcurrentModificationException.

![Thread A calling put and Thread B calling get, both routed through a single lock on the whole Hashtable, so one thread proceeds while the other waits](images/hashtable/1784286933025-875118613.png)

*Every Hashtable method acquires the same single lock, serializing all access across threads.*

```java
import java.util.Hashtable;
import java.util.Map;

Map<String, Integer> counters = new Hashtable<>();
counters.put("hits", 0);

// Safe to call from multiple threads without any external synchronization,
// Hashtable's own internal locking prevents corruption.
Runnable increment = () -> {
    synchronized (counters) {
        counters.put("hits", counters.get("hits") + 1);
    }
};
```

> **Built-in Synchronization Is Not the Same as Correct Concurrency**
>
> Hashtable's internal locking protects each individual method call from corrupting the table, but it does not make multi-step sequences, like a get() followed by a put() based on the result, atomic as a whole. The example above still wraps that sequence in an explicit synchronized block for that reason.

---

## 3. No Null Keys, No Null Values

This is the sharpest, most commonly hit gotcha when working with Hashtable: unlike HashMap, which was covered earlier in this module as allowing one null key and unlimited null values, Hashtable allows **neither**. Calling put() with a null key, or with a null value, throws a NullPointerException immediately.

![HashMap.put with a null key labeled allowed, contrasted with Hashtable.put with a null key labeled throws NullPointerException](images/hashtable/1784286934738-200074671.png)

*Hashtable rejects null keys and null values outright, a behavior HashMap does not share.*

```java
import java.util.Hashtable;
import java.util.Map;

Map<String, String> sessions = new Hashtable<>();

try {
    sessions.put(null, "anonymous");   // throws immediately
} catch (NullPointerException e) {
    System.out.println("Hashtable rejected the null key");
}

try {
    sessions.put("user1", null);       // also throws
} catch (NullPointerException e) {
    System.out.println("Hashtable rejected the null value");
}
```

| Map | Null Keys | Null Values |
|---|---|---|
| HashMap | One allowed | Any number allowed |
| LinkedHashMap | One allowed | Any number allowed |
| TreeMap | Not allowed | Allowed |
| Hashtable | Not allowed | Not allowed |

> **A Real Migration Gotcha**
>
> Code that was written and tested against a HashMap, where an occasional null value was quietly tolerated, breaks immediately if the underlying Map is later swapped for a Hashtable, or the reverse: a Hashtable-based codebase migrated to HashMap can silently start accepting nulls it used to reject, hiding a bug that used to fail loudly.

---

## 4. Synchronization Overhead: The Cost of Being Thread-Safe

Hashtable's single lock is exactly what makes it thread-safe, and exactly what makes it **slow under real concurrent load**. Every thread that wants to read or write, even two threads accessing completely unrelated keys that happen to sit in different buckets, still has to wait for the exact same single lock. Only one thread can be inside the table at any given moment, no matter how many CPU cores are available.

![Four threads reading and writing concurrently, all routed through Hashtable's single lock for the entire table, causing threads to queue up with low concurrency](images/hashtable/1784286936392-52123769.png)

*A single table-wide lock means Hashtable does not scale with the number of concurrent threads.*

In a single threaded program, or a program that never touches the map from more than one thread, this locking is pure overhead: it still runs on every call, acquiring and releasing a lock nobody is actually contending for. This is the main reason Hashtable is **rarely the right default choice** for new code today, even when thread safety is genuinely needed.

---

## 5. Why ConcurrentHashMap Is Preferred Today

Modern Java code that actually needs a thread-safe Map reaches for **ConcurrentHashMap** instead of Hashtable. Rather than locking the entire table for every operation, ConcurrentHashMap splits its locking across small internal segments of the table, so threads working on different parts of the map can usually proceed **in parallel** instead of queuing behind a single shared lock.

![Four threads reading and writing concurrently routed through ConcurrentHashMap's locking split across small segments, allowing most threads to proceed in parallel](images/hashtable/1784286938065-711460058.png)

*ConcurrentHashMap splits locking across segments instead of locking the whole table, scaling far better under concurrent load.*

| Map | Thread Safety | Locking Strategy | Typical Choice Today |
|---|---|---|---|
| HashMap | None | None | Single-threaded code |
| Hashtable | Full | One lock for the whole table | Legacy code only |
| ConcurrentHashMap | Full | Locking split across segments | Modern concurrent code |

> **No Dedicated Topic Yet**
>
> ConcurrentHashMap belongs to java.util.concurrent and is covered in depth later in the course, alongside the rest of the concurrent collections in the multithreading module. It is worth knowing by name now: whenever a thread-safe Map is genuinely required, it is almost always the right choice over Hashtable.

---

## 6. When Hashtable Still Shows Up

New code has very little reason to choose Hashtable deliberately today. It still turns up in practice mainly in **older codebases** that predate ConcurrentHashMap, in legacy APIs that were designed around it decades ago, such as java.util.Properties, which extends Hashtable directly, and occasionally in interview questions testing whether a candidate knows the historical difference between it and HashMap.

```java
import java.util.Properties;

// Properties extends Hashtable<Object, Object> directly, a leftover from Java's earliest days
Properties config = new Properties();
config.setProperty("timeout", "30");
System.out.println(config.getProperty("timeout"));   // 30
```

---

## 7. Key Takeaways

- **Hashtable** predates the Collections Framework, shipped in JDK 1.0, and was retrofitted to implement Map in JDK 1.2, exactly the same history as Vector among List implementations.
- Every Hashtable method is **synchronized**, so a single lock on the whole table makes it thread-safe by default but serializes access across all threads.
- Hashtable allows **no null keys and no null values**, throwing a NullPointerException immediately, unlike HashMap, which allows one null key and unlimited null values.
- Its table-wide locking is pure overhead in single-threaded code and a real scalability bottleneck under genuine concurrent load, since unrelated keys still contend for the same lock.
- **ConcurrentHashMap** splits its locking across segments instead of locking the entire table, making it the preferred choice for thread-safe maps in modern Java code.
- Hashtable mostly shows up today in legacy code and in classes like java.util.Properties that extend it directly, rarely as a deliberate choice for new code.
