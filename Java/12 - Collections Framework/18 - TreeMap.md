# TreeMap

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/treemap

**TreeMap** takes a different approach from both HashMap and LinkedHashMap covered earlier in this module: instead of hashing keys into buckets, it keeps every key **sorted**, automatically, at all times. Where LinkedHashMap guarantees order based on insertion or access, TreeMap guarantees order based purely on the natural or custom ordering of the keys themselves.

This topic covers TreeMap's internal red-black tree structure, why that structure gives it sorted iteration for free, its O(log n) performance, the extra navigation methods it offers through the NavigableMap interface, firstKey, lastKey, higherKey, and floorKey, and a real example that puts floorKey to work solving an actual lookup problem: mapping a numeric score onto the correct letter grade boundary.

---

## 1. What Is TreeMap

**TreeMap** implements the Map interface, so put(), get(), remove(), containsKey(), and containsValue() all behave exactly as described in the Map topic. What sets it apart is its internal structure: TreeMap stores its entries in a **red-black tree**, a self-balancing binary search tree that keeps itself roughly balanced no matter what order entries are inserted or removed in.

Every key comparison the tree needs, deciding whether a new key belongs to the left or right of an existing node, uses either the key's **natural ordering**, through the Comparable interface, or a custom **Comparator** supplied to TreeMap's constructor. This is the same red-black tree TreeSet uses internally, just as HashSet is backed by a HashMap, TreeSet is backed internally by a TreeMap, storing its unique elements as keys.

![A balanced tree with root 50 banana, left child 20 apple which has left child 10 acorn, right child 80 mango which has right child 90 peach](images/treemap/1784286845094-227044363.png)

*TreeMap stores its entries in a red-black tree, kept balanced automatically as keys are added and removed.*

```java
import java.util.Map;
import java.util.TreeMap;

Map<Integer, String> scores = new TreeMap<>();
scores.put(50, "banana");
scores.put(20, "apple");
scores.put(80, "mango");

System.out.println(scores.get(20));   // apple
System.out.println(scores.size());     // 3
```

---

## 2. Sorted by Key, Always

Iterating a TreeMap, whether through keySet(), values(), or entrySet(), always visits entries in **ascending key order**, regardless of the order they were inserted in. This is a much stronger guarantee than LinkedHashMap's insertion order: TreeMap does real comparison work on every insertion to figure out exactly where a key belongs, rather than simply appending to a list.

For keys of a built in type like Integer or String, this ordering is automatic: natural numeric or alphabetical order applies with no extra setup.  
Custom key types need to implement Comparable, or a Comparator needs to be passed explicitly to the TreeMap constructor, otherwise the very first put() throws a ClassCastException because the tree has no way to decide where the key belongs.

![Keys put in order mango, apple, banana but iterated back out in sorted order apple, banana, mango](images/treemap/1784286846937-859971029.png)

*TreeMap always iterates in ascending key order, no matter what order keys were inserted in.*

```java
import java.util.Map;
import java.util.TreeMap;

Map<String, Integer> populations = new TreeMap<>();
populations.put("mango", 3);
populations.put("apple", 1);
populations.put("banana", 2);

System.out.println(populations);
// {apple=1, banana=2, mango=3}, sorted alphabetically, not by insertion order
```

> **No Null Keys Allowed**
>
> Unlike HashMap and LinkedHashMap, TreeMap does not permit a null key. Comparing null against another key to decide left or right in the tree has no sensible answer, so put(null, value) throws a NullPointerException on a TreeMap with natural ordering.

---

## 3. O(log n) Performance

Because the red-black tree stays balanced, finding, inserting, or removing any key takes **O(log n)** time: each comparison at a node eliminates roughly half of the remaining entries from consideration, the same way a binary search narrows down a sorted array. This is slower than HashMap's average O(1), the price TreeMap pays for maintaining sorted order continuously rather than not tracking order at all.

![Searching for key 80, comparing at the root 50 and going right, then comparing at 80 and finding it, in two steps](images/treemap/1784286849964-218755787.png)

*A balanced tree search eliminates roughly half the remaining keys at each comparison, giving O(log n) lookups.*

| Operation | HashMap | TreeMap |
|---|---|---|
| put(key, value) | O(1) average | O(log n) |
| get(key) | O(1) average | O(log n) |
| remove(key) | O(1) average | O(log n) |
| Iteration order | Unspecified | Sorted by key |

> **Choose Based on What Is Actually Needed**
>
> TreeMap's O(log n) cost is only worth paying when sorted order or the range queries covered next are genuinely needed. If a program only ever needs fast lookups with no ordering requirement, plain HashMap remains the better default.

---

## 4. NavigableMap Methods

TreeMap implements **NavigableMap**, an extension of Map that adds a set of methods for navigating sorted keys directly, without manually walking an iterator. These methods are only available because the keys are kept sorted in the first place, plain HashMap and LinkedHashMap have no equivalent.

![Keys 10, 20, 50, 80, 90 shown with firstKey returning 10, lastKey returning 90, higherKey of 50 returning 80, and floorKey of 60 returning 50](images/treemap/1784286848401-435942237.png)

*NavigableMap methods let TreeMap answer ordering questions directly instead of scanning manually.*

| Method | Returns |
|---|---|
| firstKey() | The smallest key in the map |
| lastKey() | The largest key in the map |
| higherKey(k) | The smallest key strictly greater than k, or null |
| lowerKey(k) | The largest key strictly less than k, or null |
| ceilingKey(k) | The smallest key greater than or equal to k, or null |
| floorKey(k) | The largest key less than or equal to k, or null |

```java
import java.util.TreeMap;

TreeMap<Integer, String> events = new TreeMap<>();
events.put(10, "start");
events.put(20, "checkpoint");
events.put(50, "midpoint");
events.put(80, "checkpoint");
events.put(90, "finish");

System.out.println(events.firstKey());        // 10
System.out.println(events.lastKey());          // 90
System.out.println(events.higherKey(50));      // 80
System.out.println(events.floorKey(60));       // 50, largest key at or below 60
```

---

## 5. A Real Example: Grade Boundary Lookup

A grading system needs to map a raw numeric score onto the correct letter grade, where each grade has a minimum score boundary: 90 and up is A, 80 and up is B, 70 and up is C, and so on. Rather than writing a chain of if-else comparisons, a TreeMap mapping each boundary to its grade, combined with **floorKey()**, solves this directly: floorKey(score) finds the highest boundary at or below the given score, which is exactly the grade that score falls into.

![Score 78 fed into floorKey(78), matching boundary 70, resolving to grade C](images/treemap/1784286851584-679279444.png)

*floorKey finds the applicable boundary for a raw score directly, no manual comparison chain needed.*

```java
import java.util.TreeMap;
import java.util.Map;

public class GradeLookup {
    public static void main(String[] args) {
        TreeMap<Integer, String> boundaries = new TreeMap<>();
        boundaries.put(0, "F");
        boundaries.put(60, "D");
        boundaries.put(70, "C");
        boundaries.put(80, "B");
        boundaries.put(90, "A");

        int[] scores = {95, 78, 60, 42};
        for (int score : scores) {
            Map.Entry<Integer, String> boundary = boundaries.floorEntry(score);
            System.out.println(score + " -> " + boundary.getValue());
        }
        // 95 -> A, 78 -> C, 60 -> D, 42 -> F
    }
}
```

> **floorEntry() vs floorKey()**
>
> floorKey() returns only the matching key, while floorEntry() returns the full Map.Entry, key and value together, which is usually more convenient when the value, here the grade letter, is what the caller actually needs next.

---

## 6. TreeMap vs HashMap vs LinkedHashMap

With three Map implementations now covered, choosing between them comes down to what ordering guarantee, if any, a program actually needs, and whether that guarantee is worth the performance tradeoff involved.

| Implementation | Ordering | Performance | Best For |
|---|---|---|---|
| HashMap | None | O(1) average | General purpose, no ordering needed |
| LinkedHashMap | Insertion or access order | O(1) average | Predictable iteration, LRU caches |
| TreeMap | Sorted by key | O(log n) | Sorted keys, range queries, floor and ceiling lookups |

---

## 7. Key Takeaways

- **TreeMap** stores its entries in a red-black tree, keeping keys sorted automatically at all times rather than merely tracking insertion order.
- Iteration always visits keys in **ascending order**, determined by natural ordering, Comparable, or a Comparator passed to the constructor.
- put(), get(), and remove() run in **O(log n)**, slower than HashMap's average O(1), the cost of maintaining sorted order continuously.
- TreeMap implements **NavigableMap**, adding firstKey(), lastKey(), higherKey(), lowerKey(), ceilingKey(), and floorKey() for direct range and boundary queries.
- TreeMap does not allow a **null key**, since comparing null against other keys has no defined answer.
- floorKey() and floorEntry() solve boundary lookup problems, such as mapping a score onto its grade, directly and cleanly, without a manual chain of if-else comparisons.
