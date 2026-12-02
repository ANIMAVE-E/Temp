# LinkedHashSet

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/linkedhashset

**HashSet**, covered in the previous topic, is fast precisely because it gives up any promise about iteration order. Most of the time that trade is a good one, but sometimes order genuinely matters: a deduplicated log needs to preserve the sequence events first happened in, or a unique browsing history needs to read back in the order pages were first visited. **LinkedHashSet** exists for exactly that case.

This topic covers what LinkedHashSet actually adds on top of HashSet, a linked list threading through every entry to remember insertion order, the small performance overhead that costs, and concrete situations where insertion order iteration is worth paying for.

---

## 1. What Is LinkedHashSet

**LinkedHashSet** extends HashSet directly and implements Set, so it inherits everything already covered: no duplicate elements, no index based access, and average O(1) add, contains, and remove. What it changes is the backing structure underneath: instead of a plain HashMap, LinkedHashSet is backed internally by a **LinkedHashMap**.

A LinkedHashMap is itself a HashMap with one addition: a doubly linked list threaded through every entry, connecting them in the order they were inserted.  
Every add still hashes the element to find its bucket exactly as HashSet does, the linked list is purely extra bookkeeping layered on top to remember order, it plays no role in locating an element during a lookup.

![LinkedHashSet is backed by a LinkedHashMap, which combines ordinary HashMap buckets for fast lookup with a doubly linked list connecting entries in insertion order](images/linkedhashset/1784285479042-660033478.png)

*LinkedHashSet keeps HashMap's bucket array and adds a linked list purely to remember order.*

```java
import java.util.Set;
import java.util.LinkedHashSet;

Set<String> tags = new LinkedHashSet<>();
tags.add("java");
tags.add("web");
tags.add("api");
System.out.println(tags);   // [java, web, api], always in this order
```

---

## 2. Iteration Order Matches Insertion Order

Iterating a LinkedHashSet always visits elements in the exact order they were first added, following the linked list rather than the raw bucket layout the way plain HashSet does. This holds true no matter how the internal table resizes as the set grows, since the linked list, not the bucket positions, is what iteration actually walks.

Re-adding an element that is already present does not move it.  
Because add() on an existing value is a no-op, as established in the Set topic, the element keeps its original position in the linked list; only the first time an element is added determines where it lands in iteration order.

![The same insertion order Zoe, Ann, Max produces an unpredictable HashSet iteration order Max, Zoe, Ann, but LinkedHashSet always iterates back out as Zoe, Ann, Max](images/linkedhashset/1784285480920-927896351.png)

*LinkedHashSet is the direct answer to HashSet's lack of ordering guarantee.*

```java
import java.util.Set;
import java.util.LinkedHashSet;

Set<String> names = new LinkedHashSet<>();
names.add("Zoe");
names.add("Ann");
names.add("Max");
names.add("Zoe");   // already present, position unchanged

System.out.println(names);   // [Zoe, Ann, Max], every time, on every run
```

---

## 3. Slight Overhead Compared to HashSet

Maintaining that linked list is not free. Every entry in a LinkedHashSet carries two extra internal references, one pointing to the previous entry and one to the next, on top of what a plain HashMap entry already stores. Inserting an element also does a small amount of extra work to splice it into the linked list, beyond the hashing HashSet already does.

None of this changes the asymptotic cost, add(), contains(), and remove() are still average O(1), the same big O as HashSet.  
What changes is the constant factor: a little more memory per element, and a little more work per insert. In practice this overhead is small and rarely the deciding factor once an application actually needs the ordering guarantee.

| Aspect | HashSet | LinkedHashSet |
|---|---|---|
| Ordering guarantee | None | Insertion order |
| Backing structure | HashMap | LinkedHashMap |
| Memory per element | Lower | Slightly higher, two extra references |
| add / contains / remove | Average O(1) | Average O(1), slightly higher constant |

> **The Overhead Is Rarely The Deciding Factor**
>
> The extra memory and insertion cost LinkedHashSet pays is small and constant per element. When insertion order iteration is actually needed, that small cost is almost always worth paying rather than working around the problem some other way.

---

## 4. When Insertion Order Iteration Actually Matters

Insertion order matters whenever the **first time** something happened is meaningful information that plain uniqueness alone would throw away. A few concrete situations: deduplicating a stream of log events while keeping them in the order they first occurred, building a unique navigation history that reads back in the order pages were visited, or collecting the distinct steps a user took through a workflow in the sequence they actually took them.

A plain HashSet would still correctly deduplicate every one of these, but the resulting order would be meaningless for display or further processing.  
LinkedHashSet keeps the exact same deduplication guarantee while making the result usable.

```java
import java.util.List;
import java.util.LinkedHashSet;
import java.util.Set;

List<String> rawVisits = List.of("home", "cart", "home", "checkout", "cart");
Set<String> uniqueInOrder = new LinkedHashSet<>(rawVisits);

System.out.println(uniqueInOrder);   // [home, cart, checkout]
```

![Raw visits home, cart, home, checkout, cart are absorbed into a LinkedHashSet which produces the deduplicated result home, cart, checkout in first seen order](images/linkedhashset/1784285484408-819013514.png)

*LinkedHashSet deduplicates while preserving the order elements were first seen in.*

---

## 5. The Set Family So Far: HashSet, LinkedHashSet, and Sorted Order Next

Between the two implementations covered so far, the choice is simple: **HashSet** when order genuinely does not matter and raw speed is the priority, **LinkedHashSet** when the order elements were first added in needs to survive into iteration. Both share the exact same average O(1) performance profile and the exact same reliance on correctly implemented equals() and hashCode() for custom objects, covered in depth in the previous topic.

One more ordering option exists beyond simply remembering insertion order: keeping every element **fully sorted** at all times, regardless of the order they were added in. That is exactly what **TreeSet**, covered in the next topic, provides.

![HashSet offers no order, LinkedHashSet offers insertion order, and TreeSet, covered next, offers fully sorted order](images/linkedhashset/1784285482674-423536320.png)

*The three Set implementations form a spectrum from no ordering guarantee to full sorted order.*

---

## 6. A Real Example: Deduplicating a Browsing History

A browser's history feature needs to show each page a user visited only once, but in the order they first visited it, exactly the shape LinkedHashSet was built for. Revisiting a page already in the history should neither create a duplicate entry nor move it out of its original position.

```java
import java.util.LinkedHashSet;
import java.util.Set;

public class BrowsingHistory {
    public static void main(String[] args) {
        Set<String> history = new LinkedHashSet<>();

        history.add("home.html");
        history.add("cart.html");
        history.add("home.html");    // revisit, ignored, position unchanged
        history.add("checkout.html");

        for (String page : history) {
            System.out.println("Visited: " + page);
        }
        // Visited: home.html
        // Visited: cart.html
        // Visited: checkout.html
    }
}
```

![home.html is visited, cart.html is visited, home.html is revisited and ignored as a duplicate, leaving the iteration order home.html then cart.html](images/linkedhashset/1784285486167-509719521.png)

*A LinkedHashSet gives a browsing history correct deduplication without losing first visit order.*

---

## 7. Key Takeaways

- **LinkedHashSet** extends HashSet and is backed by a LinkedHashMap, a HashMap with a doubly linked list threaded through every entry.
- Iteration always follows **insertion order**, regardless of how the internal hash table resizes, and re-adding an existing element does not move it.
- The linked list costs a small, constant amount of extra memory and insertion work per element, add, contains, and remove stay average O(1), the same big O as HashSet.
- Reach for LinkedHashSet whenever the order elements were first added in needs to survive into iteration, such as deduplicating logs or browsing history.
- LinkedHashSet still relies on correctly implemented equals() and hashCode() for custom objects, exactly as HashSet does.
- TreeSet, covered next, goes one step further than insertion order: it keeps every element fully sorted at all times.
