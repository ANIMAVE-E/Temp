# HashMap

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/hashmap

**HashMap** is the implementation most Java developers reach for first when they need a Map, and for the same reasons HashSet, covered earlier in this module, is the default choice for a Set. It backs the Map reference in the overwhelming majority of real code.

This topic covers how HashMap actually stores its entries internally, using an array of buckets and each key's hashCode(), why it gives no guarantee about iteration order, why it runs at average O(1) for its core operations, its rules around null keys and values, and a real word frequency counter example that puts the whole picture together.

---

## 1. What Is HashMap

**HashMap** implements the Map interface covered in the previous topic, so it inherits put(), get(), remove(), containsKey(), and containsValue() exactly as described there. What HashMap adds is a specific internal storage strategy: an **array of buckets**, where each bucket can hold one or more key-value entries.

When an entry is added, Java calls hashCode() on the key, spreads that value across the array's length, and uses the result as the index of the bucket the entry belongs in.  
Looking a key up with get() repeats the exact same computation: hash the key, jump straight to that one bucket, and only search inside it rather than scanning every entry in the map.

![Key apple with hash 4 and key kiwi with hash 4 both routing into bucket 4, while key mango with hash 1 routes into bucket 1](images/hashmap/1784286673893-891379358.png)

*HashMap routes each key to a bucket using its hashCode, the same strategy HashSet uses internally.*

```java
import java.util.Map;
import java.util.HashMap;

Map<String, Double> prices = new HashMap<>();
prices.put("apple", 0.5);
prices.put("mango", 1.2);
System.out.println(prices.get("apple"));   // 0.5
System.out.println(prices.size());          // 2
```

---

## 2. No Ordering Guarantee

Iterating a HashMap, whether through keySet(), values(), or entrySet(), visits entries in whatever order the underlying bucket array happens to lay them out in. That order depends on each key's hash value, not on the order entries were inserted in, and it is **not guaranteed to stay stable** as the map grows.

This is exactly the same behavior HashSet exhibits, which makes sense given HashSet is itself backed by a HashMap under the hood.  
Code should never rely on HashMap's iteration order for correctness, only on the guarantee that every entry is eventually visited exactly once.

![Keys put in order zebra, apple, mango but iterated back out in the order mango, zebra, apple](images/hashmap/1784286677061-446431386.png)

*HashMap iteration order has no relationship to insertion order.*

```java
import java.util.Map;
import java.util.HashMap;

Map<String, Integer> scores = new HashMap<>();
scores.put("zebra", 10);
scores.put("apple", 20);
scores.put("mango", 30);

System.out.println(scores);
// Output order is unspecified, commonly something like
// {mango=30, apple=20, zebra=10} rather than insertion order.
```

> **Need Order? Keep Reading This Module**
>
> The next two topics in this module, LinkedHashMap and TreeMap, exist specifically to add an ordering guarantee on top of a HashMap-style structure. Reach for one of those whenever iteration order actually matters for a program's correctness.

---

## 3. O(1) Average Performance

Because a key's hash routes directly to one bucket, put(), get(), remove(), and containsKey() all run in **average O(1)** time, regardless of how many entries the map holds. This is the entire reason HashMap is the default choice: a List's lookup by value has to scan element by element, an O(n) operation, while HashMap jumps straight to the relevant bucket.

Multiple keys can still land in the same bucket if their hash codes collide.  
When that happens, the bucket holds a small chain of entries that get compared one by one with equals() until a match is found. Since Java 8, a bucket that grows past 8 entries, with the table large enough, converts internally from a chain into a small balanced tree, capping the worst case at O(log n) instead of O(n).

![Bucket 4 holding two chained entries, apple to 50 followed by kiwi to 20, because both keys hashed to the same bucket](images/hashmap/1784286675659-448457728.png)

*A hash collision chains entries within the same bucket, resolved with equals during lookup.*

| Operation | Average Cost | Why |
|---|---|---|
| put(key, value) | O(1) | Hash routes directly to one bucket |
| get(key) | O(1) | Same direct bucket lookup |
| remove(key) | O(1) | Same direct bucket lookup, then unlink |
| containsKey(key) | O(1) | Same direct bucket lookup |

The bucket array also **resizes automatically** as the map fills up, roughly doubling in size once it crosses a load factor threshold, 0.75 by default, meaning 75 percent full. Every existing entry is then rehashed into the larger table, an occasional O(n) cost that is amortized away across many cheap O(1) operations over the map's lifetime.

![A 16 bucket table with 12 entries hitting load factor 0.75, resizing to 32 buckets, then every entry getting rehashed into the new table](images/hashmap/1784286680005-802778445.png)

*HashMap resizes and rehashes automatically once its load factor threshold is crossed.*

---

## 4. Null Keys and Null Values

HashMap allows exactly **one null key**, stored in a reserved bucket, and any number of **null values**, since values carry no uniqueness restriction at all. This is a deliberate design choice specific to HashMap and LinkedHashMap, and it does not hold for every Map implementation, TreeMap and Hashtable, covered later in this module, both reject null in ways HashMap does not.

![put with null key labeled allowed one null key, put with a null value labeled allowed, and a second null value on a different key labeled also allowed many null values](images/hashmap/1784286678495-66915759.png)

*HashMap permits one null key and unlimited null values.*

```java
import java.util.Map;
import java.util.HashMap;

Map<String, String> sessions = new HashMap<>();
sessions.put(null, "anonymous-session");   // one null key, allowed
sessions.put("user42", null);              // null value, allowed
sessions.put("user43", null);              // another null value, also allowed

System.out.println(sessions.get(null));       // anonymous-session
System.out.println(sessions.containsKey("user42"));   // true, even though its value is null
```

> **get() Returning null Is Still Ambiguous Here**
>
> Just as the Map topic pointed out, get() returning null does not distinguish between an absent key and a key whose stored value genuinely is null. That ambiguity is sharper on HashMap specifically, since null values are explicitly supported rather than being an edge case. containsKey() or getOrDefault() resolve it cleanly.

---

## 5. The hashCode and equals Contract

HashMap's performance and correctness rest on the same contract already covered in detail in the HashSet topic: any key type used in a HashMap must implement **hashCode()** and **equals()** consistently, so that two keys considered equal by equals() always produce the same hashCode(). Since a HashSet is literally a HashMap storing its elements as keys, this is not a coincidence, it is the identical rule applied to the identical underlying structure.

Built in key types like String and Integer already satisfy this contract correctly. A custom class used as a key needs both methods overridden, computed from the same fields, exactly as demonstrated with the Point class in the HashSet topic, or lookups by an otherwise identical key will silently fail to find the entry that is actually there.

| Rule | Requirement |
|---|---|
| If key1.equals(key2) is true | key1.hashCode() must equal key2.hashCode() |
| If key1.hashCode() equals key2.hashCode() | key1.equals(key2) is not required to be true, a bucket collision is allowed |

> **Never Mutate a Key After Inserting It**
>
> Changing a field that hashCode() depends on, after the object is already a key in a HashMap, moves where that entry should live without actually moving it. The entry effectively becomes unreachable by get(). Treat any object used as a Map key as immutable for as long as it stays in the map.

---

## 6. A Real Example: Word Frequency Counter

A common, genuinely useful task is counting how many times each word appears in a block of text. HashMap is the natural structure: each distinct word becomes a key, and its running count is the value, incremented every time the word is seen again.

![The sentence the cat sat on the mat feeding into a HashMap word to count, producing the to 2, cat to 1, sat to 1](images/hashmap/1784286681413-660579736.png)

*A word frequency counter is one of the most common real uses of HashMap.*

```java
import java.util.Map;
import java.util.HashMap;

public class WordFrequency {
    public static void main(String[] args) {
        String text = "the cat sat on the mat the cat ran";
        String[] words = text.split(" ");

        Map<String, Integer> counts = new HashMap<>();
        for (String word : words) {
            counts.put(word, counts.getOrDefault(word, 0) + 1);
        }

        for (Map.Entry<String, Integer> entry : counts.entrySet()) {
            System.out.println(entry.getKey() + ": " + entry.getValue());
        }
        // the: 3, cat: 2, sat: 1, on: 1, mat: 1, ran: 1 (order not guaranteed)
    }
}
```

merge() offers an even more compact way to write the exact same counting logic, combining the read and write into a single call.

```java
import java.util.Map;
import java.util.HashMap;

Map<String, Integer> counts = new HashMap<>();
String[] words = {"the", "cat", "sat", "the", "cat"};
for (String word : words) {
    counts.merge(word, 1, Integer::sum);
}
System.out.println(counts.get("the"));   // 2
System.out.println(counts.get("cat"));   // 2
```

---

## 7. Key Takeaways

- **HashMap** is the default Map implementation, storing entries in an array of buckets indexed by each key's hashCode().
- Iteration order is **unspecified** and can shift as the map grows and its bucket array resizes, never rely on it.
- put(), get(), remove(), and containsKey() run in **average O(1)** time thanks to direct bucket routing, with collisions resolved by chaining or, past a threshold, a small tree.
- HashMap allows exactly **one null key** and any number of **null values**, a rule that does not carry over to TreeMap or Hashtable.
- Custom key types must implement **hashCode()** and **equals()** consistently, the same contract already covered for HashSet, since HashSet is itself backed by a HashMap.
- merge() and getOrDefault() are the idiomatic ways to implement a running counter, such as a word frequency count, without manually checking for a key's presence first.
