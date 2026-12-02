# HashSet

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/hashset

**HashSet** is the implementation most Java developers reach for first when they need a Set, and for good reason. It is the default, general purpose way to store a collection of unique elements, and it backs the Set reference in the vast majority of real code, including most of the examples from the previous Set topic.

This topic covers what HashSet actually is under the hood, a HashMap in disguise, why that backing structure gives it near constant time add, contains, and remove operations, why it makes no promise about iteration order, and the single most important rule for using it correctly with custom objects: overriding equals() and hashCode(). A real example, walking through both a broken version and a fixed version of the same class, closes the topic out.

---

## 1. What Is HashSet

**HashSet** implements the Set interface covered in the previous topic, so it inherits every guarantee already established there: no duplicate elements, and no index based access. What HashSet adds on top is a specific, concrete storage strategy: it is **backed internally by a HashMap**.

Every element added to a HashSet actually becomes a key in a hidden HashMap, paired with a single shared dummy value object that Java uses internally just to satisfy the Map's key-value shape.  
This is why HashSet inherits so much of HashMap's behavior wholesale: the same hashing strategy, the same average performance, and the same lack of any ordering guarantee.

![Adding java to a HashSet actually stores java as a key in an internal HashMap paired with a shared PRESENT marker value](images/hashset/1784285451892-310923981.png)

*A HashSet is, underneath the interface, a HashMap using only its keys.*

```java
import java.util.Set;
import java.util.HashSet;

Set<String> tags = new HashSet<>();
tags.add("java");
tags.add("collections");
System.out.println(tags.contains("java"));   // true
System.out.println(tags.size());             // 2
```

> **HashSet Allows One Null Element**
>
> Because the backing HashMap allows a single null key, a HashSet can hold exactly one null element. TreeSet, covered later in this module, cannot hold null at all.

---

## 2. No Ordering Guarantee

Iterating a HashSet visits elements in whatever order the underlying hash table happens to lay them out in, which depends on each element's hash value, not on the order they were inserted in. Two elements added back to back can print in the reverse of their insertion order, or in no obviously related order at all.

This order is also not guaranteed to stay stable over time.  
Adding or removing enough elements can trigger the table to resize and rehash internally, which can reshuffle the iteration order of elements that were never touched directly. Code should never depend on HashSet's iteration order for correctness, only for the fact that every element is eventually visited exactly once.

![Elements inserted in the order Zoe, Ann, Max can iterate back out in a completely different order such as Max, Zoe, Ann](images/hashset/1784285453704-867896845.png)

*HashSet iteration order has no relationship to insertion order.*

```java
import java.util.Set;
import java.util.HashSet;

Set<String> names = new HashSet<>();
names.add("Zoe");
names.add("Ann");
names.add("Max");

System.out.println(names);
// Output order is unspecified and can differ across runs and JVMs,
// commonly something like [Max, Zoe, Ann] rather than insertion order.
```

---

## 3. O(1) Average Performance: How Hashing Makes It Fast

A HashSet's internal HashMap keeps an array of **buckets**. When an element is added, Java calls its hashCode() method, spreads that value across the array's length, and uses the result as the bucket index to store the element in. Checking whether an element is present with contains(value) does the exact same computation: hash the value, jump straight to that one bucket, and only look inside that bucket rather than scanning the entire set.

This is what makes add(), contains(), and remove() run in **average O(1)** time, regardless of how many elements the set holds. Compare that to a List's contains(), which has to scan element by element in the worst case, an O(n) operation.

![Elements A and B share hash code 42 and land in the same bucket 2 chained together, while element C with hash code 17 lands alone in bucket 5](images/hashset/1784285455172-213874299.png)

*Hashing routes each element straight to its bucket instead of scanning the whole set.*

| Operation | Average Cost | Why |
|---|---|---|
| add(value) | O(1) | Hash routes directly to one bucket |
| contains(value) | O(1) | Same direct bucket lookup |
| remove(value) | O(1) | Same direct bucket lookup, then unlink |

> **Collisions Still Happen, and Java Handles Them**
>
> Two different elements can land in the same bucket if their hash codes collide. Since Java 8, a bucket that grows past 8 entries and the table is large enough converts internally from a simple chain into a small balanced tree, capping the worst case at O(log n) instead of O(n) for pathological collision patterns.

---

## 4. hashCode() and equals(): The Contract HashSet Depends On

HashSet's entire performance model, and its correctness, depends on every element correctly implementing two methods inherited from Object: **hashCode()**, used to pick a bucket, and **equals()**, used to check whether two elements in the same bucket actually count as the same value. Java's contract requires that two objects considered equal by equals() must return the same hashCode(), otherwise a HashSet cannot reliably find duplicates at all.

Built in types like String and Integer already implement both methods correctly by value, which is why every earlier example in this module worked without a second thought. Custom classes inherit Object's default versions instead, which compare by **reference identity**, whether two variables point at the literal same object in memory, not whether their fields hold the same values.

| Rule | Requirement |
|---|---|
| If a.equals(b) is true | a.hashCode() must equal b.hashCode() |
| If a.hashCode() equals b.hashCode() | a.equals(b) is not required to be true, a bucket collision is allowed |

---

## 5. The Bug: HashSet Without equals() and hashCode()

Consider a small Point class with an x and a y field, and no overridden equals() or hashCode(). Two Point objects built with the exact same coordinates are, to a human, obviously the same point. To Java's default equals(), inherited straight from Object, they are two completely different objects, because default equals() only returns true when comparing an object to itself.

Adding both to a HashSet demonstrates the bug directly: the set ends up holding **two** entries for what should have been one duplicate, because their default hashCode() values differ too, so they do not even land in the same bucket to be compared.

```java
import java.util.Set;
import java.util.HashSet;

class Point {
    int x, y;
    Point(int x, int y) { this.x = x; this.y = y; }
    // No equals() or hashCode() override, both are inherited from Object.
}

Set<Point> points = new HashSet<>();
points.add(new Point(3, 4));
points.add(new Point(3, 4));   // logically a duplicate

System.out.println(points.size());   // 2, the bug: both were kept
```

![Two Point objects built with the same coordinates 3, 4 get different default hashCode values and land in different buckets, so both are stored as if they were distinct](images/hashset/1784285456686-316572157.png)

*Without an overridden hashCode, logically identical objects are not recognized as duplicates.*

---

## 6. The Fix: Overriding equals() and hashCode() Correctly

Overriding both methods on Point tells Java to compare by **field values** instead of by reference. equals() should return true whenever the fields that define equality match, and hashCode() should be computed from those exact same fields, so that two equal objects are guaranteed to produce the same hash and land in the same bucket.

java.util.Objects provides equals() and hash() helper methods that make writing a correct override quick and safe, avoiding common mistakes like forgetting a field or using it inconsistently between the two methods.

```java
import java.util.Objects;
import java.util.Set;
import java.util.HashSet;

class Point {
    int x, y;
    Point(int x, int y) { this.x = x; this.y = y; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Point)) return false;
        Point other = (Point) o;
        return x == other.x && y == other.y;
    }

    @Override
    public int hashCode() {
        return Objects.hash(x, y);
    }
}

Set<Point> points = new HashSet<>();
points.add(new Point(3, 4));
points.add(new Point(3, 4));   // now correctly recognized as a duplicate

System.out.println(points.size());   // 1, fixed
```

![With overridden hashCode, both Point 3,4 objects hash to 3169, land in the same bucket, are compared with equals which returns true, and the second add is rejected](images/hashset/1784285458172-403623939.png)

*Overriding hashCode and equals consistently makes duplicate detection work correctly.*

> **Let The IDE Or A Record Generate These For You**
>
> Most IDEs can generate a correct equals() and hashCode() pair from a class's fields automatically. In Java 16 and later, declaring a class as a record generates both methods, along with a constructor and toString(), with no manual code required at all.

---

## 7. A Real Example: Deduplicating Event Attendees by Email

An event registration system needs to prevent the same person from registering twice, even if their name is entered slightly differently each time. Email address is the natural identity field, so an Attendee class overrides equals() and hashCode() based on email alone, and a HashSet then rejects a second registration from the same address automatically, exactly the correct behavior for this real use case.

```java
import java.util.Objects;
import java.util.Set;
import java.util.HashSet;

class Attendee {
    String name, email;
    Attendee(String name, String email) { this.name = name; this.email = email; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Attendee)) return false;
        return email.equals(((Attendee) o).email);
    }

    @Override
    public int hashCode() {
        return Objects.hash(email);
    }
}

public class Registration {
    public static void main(String[] args) {
        Set<Attendee> attendees = new HashSet<>();
        attendees.add(new Attendee("Ana Rao", "ana@example.com"));
        attendees.add(new Attendee("A. Rao", "ana@example.com"));   // same email

        System.out.println("Registered attendees: " + attendees.size());   // 1
    }
}
```

![Two registrations both using ana at example dot com collapse into a single Attendee kept in the HashSet because equals and hashCode compare by email](images/hashset/1784285459636-179551257.png)

*Overridden equals and hashCode let a HashSet enforce a real business rule, one registration per email.*

---

## 8. Key Takeaways

- **HashSet** is the default Set implementation, backed internally by a HashMap that stores each element as a key.
- Iteration order is **unspecified** and can change as the set grows and its internal table resizes, never rely on it.
- add(), contains(), and remove() run in **average O(1)** time because hashing routes directly to a bucket instead of scanning every element.
- Custom objects added to a HashSet must correctly override both **equals()** and **hashCode()**, computed from the same fields, or duplicates will silently fail to be recognized.
- Object's default equals() and hashCode() compare by reference identity, not field values, which is exactly the bug demonstrated with the unfixed Point class.
- java.util.Objects.hash() and an IDE generated override, or a Java record, are the safest ways to get a correct equals()/hashCode() pair.
