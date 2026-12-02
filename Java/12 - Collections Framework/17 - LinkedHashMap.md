# LinkedHashMap

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/linkedhashmap

**LinkedHashMap** takes everything HashMap already provides, the same bucket array, the same average O(1) put() and get(), and adds exactly one thing on top: a predictable iteration order. It sits directly between HashMap and TreeMap in this module, trading a small amount of memory and bookkeeping for an order guarantee that plain HashMap deliberately does not make.

This topic covers how LinkedHashMap maintains order internally with a hidden doubly linked list, the difference between its default insertion order mode and its optional access order mode, and closes with a genuinely useful real example: building a simple LRU cache using access order plus a single overridden method, removeEldestEntry.

---

## 1. What Is LinkedHashMap

**LinkedHashMap** extends HashMap directly, inheriting its bucket array, its hashCode-based routing, and its average O(1) performance for put(), get(), remove(), and containsKey(), all exactly as covered in the previous topic. What it adds is a **hidden doubly linked list** that threads through every entry in the map, independent of which bucket each entry actually lives in.

That linked list is what makes iteration order predictable.  
Every time an entry is inserted, it gets appended to this list. Iterating the map later walks the list in order rather than walking the raw bucket array the way plain HashMap does, which is exactly why HashMap's iteration order looks scrambled and LinkedHashMap's does not.

![The same bucket array as HashMap holding entries mango, apple, kiwi, with a hidden doubly linked list threading through them in a fixed order](images/linkedhashmap/1784286759366-690478839.png)

*LinkedHashMap keeps HashMap's bucket array and adds a linked list on top purely to track order.*

```java
import java.util.Map;
import java.util.LinkedHashMap;

Map<String, Integer> stock = new LinkedHashMap<>();
stock.put("mango", 30);
stock.put("apple", 50);
stock.put("kiwi", 15);

System.out.println(stock);
// {mango=30, apple=50, kiwi=15}, always in this order
```

---

## 2. Insertion Order: The Default Mode

By default, a LinkedHashMap iterates in exactly the order its entries were **first inserted**. Unlike HashMap, this order is stable and predictable: adding more entries never reshuffles the ones already there, and it does not change even when the map internally resizes its bucket array.

Updating the value of a key that already exists, by calling put() again with that same key, does **not** move it in the iteration order. Only a brand new key gets appended to the end of the list, an existing key simply has its value overwritten in place.

![Keys put in order mango, apple, kiwi and iterated back out in the exact same order mango, apple, kiwi](images/linkedhashmap/1784286761249-284799010.png)

*Default LinkedHashMap iteration order always matches insertion order.*

```java
import java.util.Map;
import java.util.LinkedHashMap;

Map<String, Integer> visits = new LinkedHashMap<>();
visits.put("home", 1);
visits.put("about", 1);
visits.put("home", 2);   // updates existing key, does not move it

System.out.println(visits);
// {home=2, about=1}, home stays first, only its value changed
```

| Map | Iteration Order |
|---|---|
| HashMap | Unspecified, depends on hash and bucket layout |
| LinkedHashMap | Insertion order by default, first put wins the position |

---

## 3. Access Order Mode

LinkedHashMap has a second, optional mode, enabled through a three-argument constructor: LinkedHashMap(initialCapacity, loadFactor, accessOrder). Passing **true** for accessOrder switches the map from insertion order to **access order**: every time an entry is read with get(), or written with put(), it is moved to the end of the internal linked list.

In access order mode, the **least recently used entry always ends up at the front** of the iteration order, and the most recently touched entry always ends up at the back. This single behavior is the entire foundation the real example later in this topic is built on.

![Constructor call new LinkedHashMap 16, 0.75f, true labeled accessOrder true, leading to get moves the touched entry to the end](images/linkedhashmap/1784286762717-502729353.png)

*The three argument constructor turns on access order mode.*

![Starting order a, b, c, calling get(b), resulting order a, c, b with b moved to the end](images/linkedhashmap/1784286764180-262099927.png)

*In access order mode, reading an entry moves it to the most recently used end.*

```java
import java.util.Map;
import java.util.LinkedHashMap;

Map<String, Integer> m = new LinkedHashMap<>(16, 0.75f, true);   // accessOrder = true
m.put("a", 1);
m.put("b", 2);
m.put("c", 3);

m.get("b");   // touching b moves it to the end

System.out.println(m);
// {a=1, c=3, b=2}, b is now the most recently used entry
```

> **Access Order Applies to Both get() and put()**
>
> Both reading a key with get() and writing to an existing key with put() count as a touch in access order mode, moving that entry to the most recently used end. Only replaceAll() and a few bulk operations are documented exceptions that do not affect order.

---

## 4. A Real Example: A Simple LRU Cache

A **Least Recently Used, LRU, cache** keeps a fixed number of entries, and whenever it is full and a new entry needs to be added, it evicts whichever entry was accessed longest ago. This is a genuinely common real pattern, used for things like caching database query results or recently viewed items, and LinkedHashMap builds it almost for free.

Access order mode already keeps the least recently used entry at the front of iteration. All that is left is telling the map when to evict it, which is exactly what overriding **removeEldestEntry(Map.Entry eldest)** is for. LinkedHashMap calls this method automatically after every put(), and if it returns true, the eldest entry, the one at the front, is removed automatically.

![A cache at capacity with order a, b, c receiving put(d, ...), removeEldestEntry returning true so a is evicted, leaving order b, c, d](images/linkedhashmap/1784286765591-968704725.png)

*removeEldestEntry lets LinkedHashMap evict its least recently used entry automatically.*

```java
import java.util.Map;
import java.util.LinkedHashMap;

class LruCache<K, V> extends LinkedHashMap<K, V> {
    private final int capacity;

    LruCache(int capacity) {
        super(16, 0.75f, true);   // accessOrder = true
        this.capacity = capacity;
    }

    @Override
    protected boolean removeEldestEntry(Map.Entry<K, V> eldest) {
        return size() > capacity;
    }
}

public class LruCacheDemo {
    public static void main(String[] args) {
        LruCache<Integer, String> cache = new LruCache<>(3);
        cache.put(1, "a");
        cache.put(2, "b");
        cache.put(3, "c");

        cache.get(1);          // touch 1, now most recently used
        cache.put(4, "d");     // cache is full, evicts the least recently used entry

        System.out.println(cache.keySet());   // [3, 1, 4], entry 2 was evicted
    }
}
```

> **Why This Works With So Little Code**
>
> The cache never manually tracks usage order, sorts anything, or scans for the oldest entry. Access order mode already maintains that ordering as a side effect of every get() and put() call, so eviction is just checking size() and asking LinkedHashMap to drop whatever is already sitting at the front.

---

## 5. LinkedHashMap vs HashMap: When to Choose Which

LinkedHashMap costs slightly more memory than HashMap, roughly two extra object references per entry for the linked list pointers, and pays a small constant overhead on every insertion and removal to keep that list consistent. For most applications this cost is negligible, but it is worth choosing deliberately rather than by default.

| Situation | Recommended Map |
|---|---|
| No ordering requirement, raw speed matters most | HashMap |
| Iteration should match insertion order, for example rendering form fields in the order a user filled them | LinkedHashMap, default mode |
| Building a bounded cache that evicts the least recently used entry | LinkedHashMap, access order mode with removeEldestEntry |
| Keys must stay sorted | TreeMap, covered next |

---

## 6. Key Takeaways

- **LinkedHashMap** extends HashMap, keeping its bucket array and average O(1) performance, and adds a hidden doubly linked list purely to track iteration order.
- By default it iterates in **insertion order**, and updating an existing key's value does not move its position.
- Passing true as the third constructor argument switches it to **access order**, where every get() or put() moves the touched entry to the most recently used end.
- Access order plus an overridden **removeEldestEntry()** builds a working LRU cache with almost no extra code.
- LinkedHashMap trades a small memory and performance overhead for a predictable order that plain HashMap never guarantees.
- Choose HashMap by default, LinkedHashMap when order matters, and TreeMap, covered next, when keys need to stay sorted rather than merely ordered by insertion or access.
