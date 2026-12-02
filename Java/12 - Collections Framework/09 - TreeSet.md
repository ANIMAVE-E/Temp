# TreeSet

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/treeset

**HashSet**, covered two topics back, gives up ordering entirely for speed. **LinkedHashSet**, covered in the previous topic, remembers the order elements were first inserted in. Neither one can answer a question like who is currently in first place, or what is the smallest value still in this set, without scanning every element. **TreeSet** exists for exactly that gap: a Set that keeps itself fully sorted, automatically, at all times.

This topic covers what TreeSet actually is under the hood, a TreeMap, itself a red-black tree, why that backing structure keeps every element in sorted order continuously rather than sorting once on demand, how TreeSet decides what sorted order even means for a given type using Comparable or a supplied Comparator, its O(log n) performance profile, the extra navigation methods sorted order unlocks, and a real example built around a leaderboard that stays sorted as scores come in.

---

## 1. What Is TreeSet

**TreeSet** implements the Set interface covered earlier in this module, so it inherits the same no duplicates rule as HashSet and LinkedHashSet. What makes it different is its backing structure: TreeSet is backed internally by a **TreeMap**, which stores its keys in a **red-black tree**, a self-balancing binary search tree.

Every element added to a TreeSet becomes a key in that hidden TreeMap, similar to how HashSet elements become keys in a hidden HashMap.  
The tree structure is what makes sorted order possible in the first place: every node has a defined position relative to every other node, smaller values toward one side and larger values toward the other, and the tree rebalances itself as elements are added or removed to stay efficient.

![Adding 40, 20, and 60 to a TreeSet stores them as keys of an internal TreeMap arranged as a red-black tree](images/treeset/1784285508809-128198640.png)

*A TreeSet is, underneath the interface, a TreeMap using only its keys.*

```java
import java.util.Set;
import java.util.TreeSet;

Set<Integer> scores = new TreeSet<>();
scores.add(42);
scores.add(7);
scores.add(19);
System.out.println(scores);   // [7, 19, 42], sorted automatically
```

---

## 2. Elements Are Always Kept in Sorted Order

Iterating a TreeSet always yields elements from smallest to largest. This is not a one time sort applied whenever the set happens to be printed, every single add() operation walks the tree to find the correct sorted position for the new element and rebalances if needed, so the set stays sorted continuously, not just at read time.

This is a meaningfully different guarantee than sorting a List once with Collections.sort().  
A sorted List becomes unsorted again the moment a new element is appended without re-sorting it. A TreeSet cannot become unsorted, because every mutation maintains the sorted order immediately, including removals.

![Adding 40, then 20, then 60 to a TreeSet always leaves iteration order as 20, 40, 60, sorted after every single add](images/treeset/1784285510653-40524410.png)

*Sorted order is maintained continuously, on every mutation, not computed on demand.*

```java
import java.util.TreeSet;

TreeSet<String> names = new TreeSet<>();
names.add("Max");
names.add("Ann");
names.add("Zoe");
System.out.println(names);   // [Ann, Max, Zoe]

names.remove("Max");
names.add("Ivy");
System.out.println(names);   // [Ann, Ivy, Zoe], still sorted
```

---

## 3. Comparable and Comparator: How TreeSet Decides Order

Sorting requires a way to compare two elements, and TreeSet gets that one of two ways. If no comparator is supplied, every element must implement **Comparable**, contributing its own compareTo(other) method that defines its natural order. Built in types like Integer and String already implement Comparable, which is why the earlier examples in this topic sorted correctly with no extra setup at all.

For custom classes, or to sort by something other than the natural order, a **Comparator** can be passed directly into the TreeSet constructor instead. Both Comparable and Comparator get their own dedicated topic later in this module, this is only the minimum needed for TreeSet itself to make sense.

| Approach | Where It Lives | When To Use |
|---|---|---|
| Comparable | A compareTo method on the element class itself | The class has one natural, obvious ordering |
| Comparator | A separate object passed to the TreeSet constructor | Sorting by something other than the natural order, or the class cannot be changed |

```java
import java.util.Comparator;
import java.util.TreeSet;

class Employee implements Comparable<Employee> {
    String name;
    double salary;
    Employee(String name, double salary) { this.name = name; this.salary = salary; }

    @Override
    public int compareTo(Employee other) {
        return Double.compare(this.salary, other.salary);
    }
}

TreeSet<Employee> bySalary = new TreeSet<>();
bySalary.add(new Employee("Ana", 75000));
bySalary.add(new Employee("Ben", 62000));
// Uses compareTo: lowest salary iterates first.

TreeSet<Employee> byName = new TreeSet<>(Comparator.comparing(e -> e.name));
byName.add(new Employee("Ana", 75000));
byName.add(new Employee("Ben", 62000));
// Uses the supplied Comparator instead: alphabetical by name.
```

> **A Missing Comparable Fails At Runtime, Not Compile Time**
>
> Adding an element to a TreeSet whose class implements neither Comparable nor has a Comparator supplied to the constructor compiles fine, then throws a ClassCastException the moment add() actually tries to compare it against another element. This is a genuine, easy to miss pitfall, always confirm one of the two is in place before relying on a TreeSet of custom objects.

---

## 4. O(log n) Operations: How the Balanced Tree Keeps Things Fast

Because TreeSet keeps its elements arranged in a balanced binary search tree, add(), contains(), and remove() all cost **O(log n)**: each operation walks down the tree from the root, taking at most one branch per level, and a red-black tree guarantees its height stays proportional to log n no matter how elements are added or removed over time.

That is slower than HashSet's average O(1), the trade TreeSet makes in exchange for guaranteeing sorted order at every single moment rather than none at all.  
The table below closes out the comparison across all three Set implementations covered in this module.

![A balanced tree of seven values, 40 at the root with 20 and 60 as children, and 10, 30, 50, 70 as grandchildren, keeps its height around log base 2 of 7](images/treeset/1784285512468-887579297.png)

*A balanced tree keeps height proportional to log n, which is exactly what bounds TreeSet operations at O(log n).*

| Implementation | Ordering | Add / Contains / Remove | Null Handling |
|---|---|---|---|
| HashSet | None | Average O(1) | Allows one null element |
| LinkedHashSet | Insertion order | Average O(1), slightly higher constant | Allows one null element |
| TreeSet | Sorted order, always | O(log n) | Does not allow null elements |

> **TreeSet Rejects Null**
>
> Calling add(null) on a TreeSet throws a NullPointerException, because comparing null against an existing element has no defined order. HashSet and LinkedHashSet both tolerate a single null element without issue.

---

## 5. Useful Navigation Methods: first, last, higher, lower, ceiling, floor

Because TreeSet actually implements the richer **NavigableSet** interface, sorted order unlocks a set of methods no other Set implementation can offer efficiently: first() and last() read the smallest and largest elements directly, higher(value) and lower(value) find the nearest element strictly above or below a given value, and ceiling(value) and floor(value) do the same but also match the value itself if it happens to be present.

| Method | What It Returns |
|---|---|
| first() | The smallest element currently in the set |
| last() | The largest element currently in the set |
| higher(value) | The smallest element strictly greater than value |
| lower(value) | The largest element strictly less than value |
| ceiling(value) | The smallest element greater than or equal to value |
| floor(value) | The largest element less than or equal to value |

```java
import java.util.TreeSet;

TreeSet<Integer> scores = new TreeSet<>();
scores.add(10);
scores.add(25);
scores.add(40);
scores.add(55);

System.out.println(scores.first());      // 10
System.out.println(scores.last());       // 55
System.out.println(scores.higher(25));   // 40, smallest strictly greater than 25
System.out.println(scores.floor(30));    // 25, largest less than or equal to 30
```

![Values 10, 25, 40, 55 sit along a line with a query of 30 in between, where floor resolves to 25 and ceiling resolves to 40](images/treeset/1784285514756-591597973.png)

*Navigation methods find the nearest element relative to a value, taking full advantage of sorted order.*

---

## 6. A Real Example: A Leaderboard That Stays Sorted

A game leaderboard is a natural TreeSet problem: players' scores change constantly, and the board needs to read back sorted from highest to lowest at every moment, not just whenever someone happens to ask for it. A Comparable Player class that orders by score, highest first, keeps a TreeSet permanently ranked with no extra sorting code anywhere.

```java
import java.util.TreeSet;

class Player implements Comparable<Player> {
    String name;
    int score;
    Player(String name, int score) { this.name = name; this.score = score; }

    @Override
    public int compareTo(Player other) {
        // Higher score sorts first, so reverse the natural numeric comparison.
        return Integer.compare(other.score, this.score);
    }
}

public class Leaderboard {
    public static void main(String[] args) {
        TreeSet<Player> board = new TreeSet<>();
        board.add(new Player("Ana", 1450));
        board.add(new Player("Ben", 1600));
        board.add(new Player("Cid", 1200));

        board.add(new Player("Dax", 1800));   // board stays sorted immediately

        System.out.println("Top player: " + board.first().name);   // Dax

        for (Player pl : board) {
            System.out.println(pl.name + ": " + pl.score);
        }
        // Dax: 1800
        // Ben: 1600
        // Ana: 1450
        // Cid: 1200
    }
}
```

![Ana, Ben, Cid, and Dax each add with their own score into a leaderboard TreeSet which always iterates back out sorted highest score first as Dax, Ben, Ana, Cid](images/treeset/1784285516585-935659123.png)

*A TreeSet keeps a leaderboard ranked at every moment with no separate sorting step.*

---

## 7. The Set Family: Choosing Between HashSet, LinkedHashSet, and TreeSet

With all three implementations covered, the decision comes down to what the code actually needs from ordering. No requirement at all points to **HashSet**, the fastest of the three. A need to preserve the order elements were first inserted in points to **LinkedHashSet**. A need to keep elements continuously sorted, or to use range queries like first(), last(), or ceiling(), points to **TreeSet**.

![A decision flow starting from needing duplicates removed, then asking whether order matters, branching to HashSet for no order, LinkedHashSet for insertion order, or TreeSet for sorted order](images/treeset/1784285518274-877197456.png)

*The same three questions decide which Set implementation fits a given piece of code.*

> **Do Not Reach For TreeSet Just For Uniqueness**
>
> TreeSet pays O(log n) instead of average O(1), and requires Comparable or a Comparator on top of that. When the only requirement is removing duplicates and order genuinely does not matter, HashSet remains the right default, not TreeSet.

---

## 8. Key Takeaways

- **TreeSet** is backed internally by a TreeMap, which stores elements in a red-black tree, a self-balancing binary search tree.
- Iteration always visits elements in **sorted order**, maintained continuously on every add and remove, not computed on demand.
- Elements need to implement **Comparable**, or a **Comparator** must be supplied to the constructor, otherwise add() throws a ClassCastException at runtime.
- add(), contains(), and remove() cost **O(log n)**, slower than HashSet's average O(1), the trade for guaranteed sorted order at every moment.
- TreeSet implements NavigableSet, adding first(), last(), higher(), lower(), ceiling(), and floor(), none of which HashSet or LinkedHashSet can offer efficiently.
- Across the module, HashSet is the default, LinkedHashSet adds insertion order, and TreeSet adds full sorted order, each at a progressively higher performance cost.
