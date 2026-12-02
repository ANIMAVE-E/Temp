# Set

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/set

Some collections need to remember order and allow repeats, like the **List** covered earlier in this module. Others need exactly the opposite: a collection that guarantees every element appears at most once, with no interest in tracking position at all. Tracking unique visitor IDs, deduplicating tags on a blog post, or checking whether a username is already taken are all naturally a **Set** problem, not a List problem.

This topic covers what the Set interface actually promises as part of the **Java Collections Framework**: no duplicate elements, no index based access, a preview of its three main implementations, HashSet, LinkedHashSet, and TreeSet, and the built in set algebra operations, union, intersection, and difference, that Set makes available in a way List never does. Each implementation gets its own dedicated topic right after this one.

---

## 1. What Is the Set Interface

**Set** lives in the java.util package and, like List, extends the more general **Collection** interface. Collection defines the operations every collection type shares, add, remove, size, and iteration, while Set narrows that contract down to one specific rule: **no duplicate elements**, ever.

Like every interface in Java, Set cannot be constructed directly.  
A concrete class that implements Set, most commonly **HashSet**, must always sit behind the reference. This topic focuses on what Set itself guarantees; the individual implementations, HashSet, LinkedHashSet, and TreeSet, each get their own dedicated topic right after this one.

![Collection is the parent interface of both List and Set, and Set is implemented by HashSet, LinkedHashSet, and TreeSet](images/set/1784285419813-265042452.png)

*Set sits alongside List as a direct child of the Collection interface.*

```java
import java.util.Set;
import java.util.HashSet;

Set<String> tags = new HashSet<>();
tags.add("java");
tags.add("backend");
System.out.println(tags);
```

---

## 2. No Duplicate Elements Allowed

A Set's single defining rule is that it **allows no duplicates**. Calling add(value) on an element that already exists in the set changes nothing, the set stays exactly as it was, and add() returns false to say so. This is the opposite of List, covered in the previous topic, where adding the same value twice always creates two separate entries and add() always returns true.

Whether two elements count as duplicates is decided by their equals() method, not by reference identity.  
For built in types like String and Integer, equals() already compares by value, so this works correctly out of the box. Custom classes need to override equals() themselves, a requirement covered in depth in the next topic on HashSet.

![Adding Sam a second time to a set that already contains Sam is ignored and add returns false instead of creating a duplicate entry](images/set/1784285421741-824231702.png)

*A duplicate add() call changes nothing and reports false.*

```java
import java.util.Set;
import java.util.HashSet;

Set<String> visited = new HashSet<>();
boolean firstAdd = visited.add("home.html");
boolean secondAdd = visited.add("home.html");

System.out.println(firstAdd);         // true, newly added
System.out.println(secondAdd);        // false, already present
System.out.println(visited.size());   // 1, the duplicate was ignored
```

> **add() Fails Silently Unless You Check It**
>
> A Set never throws an exception or prints a warning when a duplicate is rejected, it simply returns false. Code that assumes every add() call actually grew the set, without checking the returned boolean, can hide subtle bugs where data was silently dropped.

---

## 3. No Index Based Access

Because a Set makes no promise about element order, there is no such thing as get(index) or indexOf(value) on a Set, both of which exist on List specifically because List remembers position. A Set only supports two ways in: iterating over every element with a for loop or an Iterator, and asking whether a specific value is present with contains(value).

This is a deliberate trade off, not a missing feature.  
Giving up index access is exactly what allows the fastest Set implementations, covered starting in the next topic, to guarantee near constant time membership checks regardless of how large the set grows.

```java
import java.util.Set;
import java.util.HashSet;

Set<String> tags = new HashSet<>();
tags.add("java");
tags.add("backend");
tags.add("collections");

// No get(index) exists on Set. The only ways in are iteration and contains().
for (String tag : tags) {
    System.out.println(tag);
}
System.out.println(tags.contains("backend"));   // true
```

---

## 4. The Main Implementations: A Quick Preview

Set is only a contract, so something has to actually store the elements. The Java Collections Framework ships three implementations, each covered in its own topic right after this one: **HashSet**, backed by a HashMap with no ordering guarantee at all; **LinkedHashSet**, which adds a linked list on top to remember insertion order; and **TreeSet**, backed by a TreeMap that keeps every element in sorted order automatically.

| Implementation | Backing Structure | Ordering Guarantee | Null Handling |
|---|---|---|---|
| HashSet | HashMap | None, order can vary between runs | Allows one null element |
| LinkedHashSet | LinkedHashMap | Insertion order | Allows one null element |
| TreeSet | TreeMap, a red-black tree | Sorted order, always | Does not allow null elements |

![HashSet is backed by a HashMap with no ordering, LinkedHashSet is backed by a LinkedHashMap that preserves insertion order, and TreeSet is backed by a TreeMap that keeps sorted order](images/set/1784285423368-657143500.png)

*Each Set implementation trades a different backing structure for a different ordering guarantee.*

---

## 5. Set Algebra: Union, Intersection, and Difference

Because a Set models mathematical set membership so directly, the Collections Framework gives it three operations straight out of set theory that List has no real equivalent for. addAll(other) computes a **union**, merging every element from another collection in. retainAll(other) computes an **intersection**, keeping only the elements also present in another collection and discarding the rest. removeAll(other) computes a **difference**, removing every element that also appears in another collection.

All three mutate the set they are called on in place.  
When the original set still needs to be kept around afterward, copy it into a new Set first, exactly as the example below does, rather than calling these methods directly on data still needed elsewhere.

```java
import java.util.Set;
import java.util.HashSet;

Set<String> teamA = new HashSet<>(Set.of("Sam", "Max", "Ivy"));
Set<String> teamB = new HashSet<>(Set.of("Max", "Ivy", "Zoe"));

Set<String> union = new HashSet<>(teamA);
union.addAll(teamB);              // Sam, Max, Ivy, Zoe

Set<String> intersection = new HashSet<>(teamA);
intersection.retainAll(teamB);    // Max, Ivy

Set<String> difference = new HashSet<>(teamA);
difference.removeAll(teamB);      // Sam
```

| Method | What It Does |
|---|---|
| add(value) | Inserts the value, returns false if it was already present |
| remove(value) | Removes the value if present, returns true if it was removed |
| addAll(other) | Union, adds every element from another collection |
| retainAll(other) | Intersection, keeps only elements also present in another collection |
| removeAll(other) | Difference, removes every element also present in another collection |

![teamA and teamB feed into a union via addAll, an intersection via retainAll, and a difference via removeAll, each producing a different resulting set](images/set/1784285424868-757373897.png)

*Set algebra operations combine two sets in three different, well defined ways.*

---

## 6. Choosing the Right Set Implementation

With three implementations on offer, picking one comes down to a single question: does the order elements come back out in actually matter? If not, **HashSet** is the default choice and is covered next, it is the fastest of the three for everyday add, remove, and contains calls. If elements need to come back out in the exact order they were inserted, **LinkedHashSet** is the answer. If they need to come back out fully sorted at all times, **TreeSet** is the answer.

> **Default To HashSet Unless You Need More**
>
> Reaching for LinkedHashSet or TreeSet without an actual ordering requirement costs performance for a guarantee nothing in the code relies on. Start with HashSet, and only move to one of the ordered variants once a real need for order shows up.

---

## 7. A Real Example: Tracking Unique Visitor IDs

A visitor tracker on a website is a natural Set problem: the same visitor can trigger the tracking code many times across a session, but the business question is almost always how many **distinct** people showed up, not how many page views happened. A Set answers that question for free, simply by refusing to store the same ID twice.

```java
import java.util.Set;
import java.util.HashSet;

public class VisitorTracker {
    public static void main(String[] args) {
        Set<String> uniqueVisitorIds = new HashSet<>();

        uniqueVisitorIds.add("visitor-101");
        uniqueVisitorIds.add("visitor-205");
        uniqueVisitorIds.add("visitor-101");   // same visitor returns, ignored

        System.out.println("Unique visitors: " + uniqueVisitorIds.size());   // 2
        System.out.println(uniqueVisitorIds.contains("visitor-205"));        // true
    }
}
```

![Visitor 101 arrives, visitor 101 returns and is ignored as a duplicate, visitor 205 arrives, leaving a final size of 2 unique visitors](images/set/1784285426352-992176244.png)

*A Set turns raw visit events into a distinct visitor count with no extra bookkeeping.*

---

## 8. Key Takeaways

- **Set** extends Collection and adds exactly one rule on top of it: no duplicate elements, decided by equals(), not reference identity.
- Unlike List, a Set offers no index based access at all, only iteration and contains(value).
- The three main implementations, **HashSet**, **LinkedHashSet**, and **TreeSet**, trade off ordering guarantees against performance, and each gets its own dedicated topic next.
- addAll(), retainAll(), and removeAll() give Set built in union, intersection, and difference operations that List has no real equivalent for.
- add() returns false instead of throwing when a duplicate is rejected, so code that cares whether an element was actually new must check the return value.
- Default to HashSet unless an actual requirement calls for insertion order or sorted order.
