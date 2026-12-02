# Map

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/map

A huge number of real programs need to associate one piece of data with another: a username with a profile, a product code with its price, a country with its capital city. Java models this need with the **Map interface**, the third major branch of the Collections Framework alongside List and Set.

This topic introduces what a Map actually is, why it deliberately sits outside the Collection hierarchy that List, Set, and Queue all share, the core operations every Map implementation supports, and a preview of the four implementations covered in the rest of this module: HashMap, LinkedHashMap, TreeMap, and Hashtable.

---

## 1. What Is a Map

A **Map** stores data as **key-value pairs**. Instead of accessing elements by position, the way a List does with an index, a Map accesses a value by supplying its associated key. Every key in a Map is **unique**, but values are free to repeat: two different keys can point at the same value without any conflict.

The mental model is a real-world dictionary or phone book.  
A word is the key, its definition is the value, and looking up a word gives back exactly one definition. A Map works the same way: give it a key, it hands back the one value tied to that key.

![Three key value pairs, usa to Washington DC, india to New Delhi, japan to Tokyo](images/map/1784286589875-843622126.png)

*A Map pairs each unique key with exactly one value.*

```java
import java.util.Map;
import java.util.HashMap;

Map<String, String> capitals = new HashMap<>();
capitals.put("usa", "Washington DC");
capitals.put("india", "New Delhi");
capitals.put("japan", "Tokyo");

System.out.println(capitals.get("india"));   // New Delhi
```

---

## 2. Map Is Not a Collection: A Separate Hierarchy

This is one of the most common points of confusion for developers new to the framework, so it is worth stating plainly: **Map does not extend Collection**. List, Set, and Queue all extend the Collection interface and, through it, Iterable, which is why every one of them can be used directly in a for-each loop and passed to methods that accept a Collection.

Map is a **completely separate interface** at the top of its own small hierarchy. It has no add() method, because there is nothing to add without also supplying a key, and a bare Map cannot be iterated directly with a for-each loop the way a List can. To loop over a Map's contents, code goes through one of its view methods instead: keySet() for the keys, values() for the values, or entrySet() for both together as key-value pairs.

![Collection interface with List, Set, Queue underneath it, drawn as a completely separate branch from the Map interface with HashMap, LinkedHashMap, TreeMap, Hashtable underneath](images/map/1784286587988-198190402.png)

*Map sits outside the Collection interface entirely, it is a parallel hierarchy, not a subtype.*

```java
import java.util.Map;
import java.util.HashMap;

Map<String, Integer> ages = new HashMap<>();
ages.put("Ana", 28);
ages.put("Ben", 35);

// Map itself cannot be looped directly, iterate one of its views instead:
for (String key : ages.keySet()) {
    System.out.println(key + " is " + ages.get(key));
}

for (Map.Entry<String, Integer> entry : ages.entrySet()) {
    System.out.println(entry.getKey() + " -> " + entry.getValue());
}
```

> **Common Interview Trap**
>
> A frequently asked question is whether Map extends Collection. It does not. Remembering this one fact clears up why Map has no add(), no direct iterator, and why its implementations are still described as part of the "Collections Framework" as a broader ecosystem, even though the Map interface itself sits outside the Collection type hierarchy.

---

## 3. Keys Are Unique, Values Can Repeat

Calling put() with a key that already exists in the Map does not create a second entry. It **overwrites** the existing value tied to that key and returns the old value that was replaced. This mirrors the uniqueness guarantee that Set makes for its elements, applied here to keys instead.

Values carry no such restriction.  
The same value can be associated with as many different keys as needed, since uniqueness in a Map is only ever enforced on the key side.

![Calling put with key india and value Delhi, then put again with key india and value New Delhi, the map ends up with a single india entry whose value was overwritten to New Delhi](images/map/1784286591298-761090893.png)

*A repeated put() on an existing key overwrites its value instead of adding a new entry.*

```java
import java.util.Map;
import java.util.HashMap;

Map<String, String> capitals = new HashMap<>();
String old1 = capitals.put("india", "Delhi");        // old1 is null, new entry
String old2 = capitals.put("india", "New Delhi");    // old2 is "Delhi", overwritten

System.out.println(capitals.size());          // 1, still one key
System.out.println(capitals.get("india"));    // New Delhi
```

---

## 4. Core Operations

Every Map implementation supports the same fundamental set of operations, defined once on the Map interface itself. These four cover the vast majority of everyday Map usage: **put()** to insert or replace, **get()** to retrieve, **remove()** to delete, and the two containment checks, **containsKey()** and **containsValue()**.

![Four operations shown side by side, put stores or replaces, get returns value or null, remove deletes entry, containsKey returns true or false](images/map/1784286592846-552027177.png)

*The core Map operations that every implementation, HashMap, LinkedHashMap, TreeMap, and Hashtable, provides.*

| Method | Signature | Behavior |
|---|---|---|
| put | V put(K key, V value) | Inserts a new entry or overwrites the value of an existing key, returns the previous value or null |
| get | V get(Object key) | Returns the value for a key, or null if the key is absent |
| remove | V remove(Object key) | Deletes the entry for a key and returns the value that was removed, or null |
| containsKey | boolean containsKey(Object key) | Checks whether a key exists in the map |
| containsValue | boolean containsValue(Object value) | Checks whether at least one entry holds this value, scans every entry to confirm |
| size | int size() | Returns the number of key-value pairs currently stored |

```java
import java.util.Map;
import java.util.HashMap;

Map<String, Integer> stock = new HashMap<>();
stock.put("apples", 50);
stock.put("bananas", 30);

System.out.println(stock.containsKey("apples"));    // true
System.out.println(stock.containsValue(30));         // true
System.out.println(stock.get("cherries"));           // null, key absent

stock.remove("bananas");
System.out.println(stock.size());                    // 1
```

> **get() Returning null Is Ambiguous**
>
> get() returns null both when a key is genuinely absent and, for a Map that permits null values, when the key exists but its value really is null. containsKey() is the reliable way to tell the two cases apart. getOrDefault(key, fallback) is often the cleanest fix, returning a caller-supplied default instead of null when the key is missing.

---

## 5. A Preview of the Map Implementations

The Map interface itself only declares behavior, it cannot be instantiated directly. Java ships four widely used implementations, each trading off ordering guarantees, performance, and thread safety differently.  
The remaining topics in this module walk through each one in depth, in the order shown here, building from the fastest and most common up to the legacy, synchronized option.

![Map interface branching into HashMap labeled no order fastest, LinkedHashMap labeled insertion order, TreeMap labeled sorted by key, Hashtable labeled legacy synchronized](images/map/1784286594266-506340838.png)

*The four Map implementations covered in this module, each with a different ordering and performance tradeoff.*

| Implementation | Ordering | Null Keys/Values | Typical Use |
|---|---|---|---|
| HashMap | No guarantee | One null key, many null values | Default, general purpose choice |
| LinkedHashMap | Insertion order (or access order) | One null key, many null values | Predictable iteration, simple LRU caches |
| TreeMap | Sorted by key | No null keys | Keys need to stay sorted, range queries |
| Hashtable | No guarantee | No null keys or values | Legacy code, rarely chosen for new code |

> **Choosing an Implementation**
>
> HashMap is the right default for almost every new piece of code. Reach for LinkedHashMap only when iteration order needs to be predictable, TreeMap only when the keys need to stay sorted, and Hashtable essentially never in new code, ConcurrentHashMap is the modern choice whenever a thread-safe Map is actually required.

---

## 6. A Real Example: Counting Page Visits

A small analytics script needs to count how many times each page on a site was visited from a log of page names. A Map is the natural fit: each distinct page name becomes a key, and the running visit count becomes its value, updated on every occurrence.

```java
import java.util.Map;
import java.util.HashMap;
import java.util.List;

public class PageVisitCounter {
    public static void main(String[] args) {
        List<String> log = List.of("/home", "/about", "/home", "/pricing", "/home", "/about");
        Map<String, Integer> visits = new HashMap<>();

        for (String page : log) {
            int current = visits.getOrDefault(page, 0);
            visits.put(page, current + 1);
        }

        for (Map.Entry<String, Integer> entry : visits.entrySet()) {
            System.out.println(entry.getKey() + ": " + entry.getValue() + " visits");
        }
        // /home: 3 visits, /about: 2 visits, /pricing: 1 visits (order not guaranteed)
    }
}
```

This pattern, using getOrDefault() to read a running value and put() to write the incremented one back, is one of the most common uses of a Map in everyday Java code. The next topic, HashMap, looks at exactly this implementation in far more depth: how it stores entries internally, why it is so fast, and the rules it depends on for correctness.

---

## 7. Key Takeaways

- **Map** stores data as unique keys, each mapped to exactly one value, modeled after a real-world dictionary.
- Map is **not a Collection**, it is a completely separate interface with no shared root with List, Set, or Queue, and it has no add() or direct iterator.
- Iterate a Map through one of its views: **keySet()**, **values()**, or **entrySet()**.
- The core operations are **put()**, **get()**, **remove()**, **containsKey()**, and **containsValue()**, defined once on the interface and shared by every implementation.
- Four implementations cover almost every use case: **HashMap** for speed with no ordering, **LinkedHashMap** for predictable order, **TreeMap** for sorted keys, and **Hashtable** as a legacy synchronized option.
- getOrDefault(key, fallback) avoids the ambiguity of get() returning null for both an absent key and a genuinely null value.
