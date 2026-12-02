# Collections Class

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/collections-class

The previous topic introduced **Collections** as one of the two big static utility classes in java.util, alongside Arrays, and promised a full treatment here. This topic delivers that: sort, reverse, shuffle, max, min, the unmodifiableList and synchronizedList wrappers, emptyList, and frequency, with a real, working example of each.

Before any of that, though, one naming collision deserves to be called out explicitly, because it trips up nearly everyone the first time they meet it: **Collections**, the static utility class this topic is about, and **Collection**, the root interface that List, Set, and Queue all extend, are two completely different things that happen to share almost the same name.

---

## 1. Collections vs Collection: A Confusing Name

**Collection**, singular, no trailing s, is an **interface**. It sits at the top of the collection hierarchy covered across this module: List, Set, and Queue all extend it, and ArrayList, HashSet, and LinkedList all implement it indirectly through one of those. A variable declared as Collection<String> can hold any concrete collection type at all.

**Collections**, plural, with a trailing s, is a **utility class**, exactly the kind of thing the previous topic described: a class made entirely of static methods, never instantiated, that operates on Collection-typed objects. Collections.sort(list) and Collections.max(list) both take some existing List or Collection as an argument and act on it from the outside.

![Collection interface with List Set Queue extending it on the left, Collections utility class with static methods on the right](images/collections-class/1784287571448-72971342.png)

*Collection is the interface family; Collections is the unrelated static helper class that operates on it.*

| Name | What It Is | Example |
|---|---|---|
| Collection | Interface, root of List, Set, Queue | Collection names = new ArrayList<>(); |
| Collections | Utility class, static helper methods | Collections.sort(names); |

> **A Genuinely Common Mix-Up**
>
> Even experienced Java developers occasionally reach for the wrong one out of habit. A quick check that resolves it every time: if a variable's type is being declared, it is Collection. If a static method is being called on the class name directly, it is Collections.

---

## 2. Sorting and Reversing a List

**Collections.sort(list)** sorts a List in place, in ascending order, and **Collections.reverse(list)** reverses whatever order a List is currently in. Both mutate the list they are given directly rather than returning a new one.

![A list of mango apple banana sorted to apple banana mango then reversed to mango banana apple](images/collections-class/1784287573369-726070459.png)

*Collections.sort orders a list ascending; Collections.reverse simply flips whatever order is already there.*

```java
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

List<String> fruits = new ArrayList<>(List.of("mango", "apple", "banana"));

Collections.sort(fruits);
System.out.println(fruits); // [apple, banana, mango]

Collections.reverse(fruits);
System.out.println(fruits); // [mango, banana, apple]
```

> **sort Needs an Ordering**
>
> Collections.sort(list) only compiles when the list's elements have a natural ordering, meaning they implement Comparable, or when a Comparator is passed as a second argument. The next two topics in this module, Comparable and Comparator, cover exactly how that ordering gets defined for custom classes.

---

## 3. Shuffling and Finding Extremes

**Collections.max(collection)** and **Collections.min(collection)** scan through every element once and return the largest or smallest, using the same ordering rules as sort. **Collections.shuffle(list)** randomly reorders a list's elements in place, using its own internal Random instance.

![Scores 72 95 60 88 with Collections.max returning 95, Collections.min returning 60, and Collections.shuffle randomizing the order](images/collections-class/1784287574914-942054314.png)

*max and min scan for an extreme value; shuffle randomizes order entirely, both in a single pass.*

```java
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

List<Integer> scores = new ArrayList<>(List.of(72, 95, 60, 88));

System.out.println(Collections.max(scores)); // 95
System.out.println(Collections.min(scores)); // 60

Collections.shuffle(scores);
System.out.println(scores); // random order each run, e.g. 88, 60, 95, 72
```

> **Reproducible Shuffles for Testing**
>
> Collections.shuffle also has an overload, shuffle(list, random), that accepts a caller-supplied Random instance. Passing one built with a fixed seed makes the shuffle order reproducible, which is exactly what a unit test needs to assert against a known result.

---

## 4. Read-Only Views: Collections.unmodifiableList

**Collections.unmodifiableList(list)** wraps an existing List in a thin read-only view. Reads through the wrapper, get(), size(), iteration, work normally, but any attempt to modify the collection through that wrapper, add(), remove(), set(), throws an **UnsupportedOperationException**. Collections.unmodifiableSet and Collections.unmodifiableMap do the same for Set and Map.

![A mutable ArrayList wrapped by Collections.unmodifiableList, reads working fine but add throwing UnsupportedOperationException](images/collections-class/1784287576454-579454644.png)

*unmodifiableList blocks writes through the wrapper while still allowing every read operation.*

```java
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

List<String> mutable = new ArrayList<>(List.of("red", "green", "blue"));
List<String> readOnly = Collections.unmodifiableList(mutable);

System.out.println(readOnly.get(0)); // red
readOnly.add("yellow"); // throws UnsupportedOperationException
```

> **A View, Not a Copy**
>
> unmodifiableList wraps the original list rather than copying it. If code elsewhere still holds a reference to the mutable list and changes it, that change is immediately visible through the read-only view too. Only writes made directly through the wrapper are blocked, the underlying data is not frozen.

---

## 5. Thread-Safe Wrappers: Collections.synchronizedList

Plain ArrayList, HashMap, and HashSet are not safe to share across threads: two threads calling add() at the same time can corrupt their internal state. **Collections.synchronizedList(list)**, along with synchronizedSet and synchronizedMap, wraps a collection so that every individual method call is automatically synchronized, making single calls like add() or get() safe to call from multiple threads.

![Two threads both calling add on a Collections.synchronizedList wrapper, calls serialized safely with no corruption](images/collections-class/1784287577898-569897050.png)

*synchronizedList serializes individual calls automatically so concurrent single operations stay safe.*

```java
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

List<String> syncedList = Collections.synchronizedList(new ArrayList<>());
syncedList.add("task-1");
syncedList.add("task-2");

// iteration still needs a manual synchronized block, individual calls alone are not enough
synchronized (syncedList) {
    for (String task : syncedList) {
        System.out.println(task);
    }
}
```

> **Synchronizing Iteration Manually**
>
> synchronizedList only synchronizes each individual method call. Iterating with a for-each loop makes multiple internal calls under the hood, so another thread can still modify the list mid-iteration unless the whole loop is wrapped in a synchronized block on the list itself, exactly as shown above.

---

## 6. Empty Collections and Counting Elements

**Collections.emptyList()** returns an immutable, permanently empty List. It exists as a clean way to return an empty result from a method without allocating a fresh ArrayList every call and without forcing callers to null-check the result first. **Collections.frequency(collection, element)** counts how many times a specific element appears.

![A list containing red blue red green red, Collections.frequency of red returning 3](images/collections-class/1784287579365-365528386.png)

*Collections.frequency counts matching elements in a single pass over the collection.*

```java
import java.util.Collections;
import java.util.List;

List<String> nothing = Collections.emptyList();
System.out.println(nothing.size()); // 0
// nothing.add("x"); would throw UnsupportedOperationException, emptyList is immutable

List<String> colors = List.of("red", "blue", "red", "green", "red");
System.out.println(Collections.frequency(colors, "red")); // 3
```

> **Why emptyList Over new ArrayList<>()**
>
> Both work, but Collections.emptyList() returns the same shared immutable instance every time rather than allocating a new object on every call, and its immutability documents to the caller, and the compiler, that this particular empty result is never meant to be mutated.

---

## 7. A Real Example: A Read-Only Leaderboard Snapshot

A game server keeps a live, mutable list of submitted scores internally, but anything it hands to the outside world, a public API response, a UI render, should not let a caller silently mutate the server's own data. Combining several Collections methods together builds exactly that: a sorted, read-only snapshot, plus a top score and a tie count, all computed from the same underlying data.

![Scores submitted 88 95 95 60, snapshot built with sort reverse and unmodifiableList, topScore via Collections.max, tiesForTop via Collections.frequency](images/collections-class/1784287580833-688497482.png)

*One real class leaning on sort, reverse, unmodifiableList, max, and frequency together.*

```java
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

class Leaderboard {
    private final List<Integer> scores = new ArrayList<>();

    void submit(int score) {
        scores.add(score);
    }

    List<Integer> snapshot() {
        List<Integer> sorted = new ArrayList<>(scores);
        Collections.sort(sorted);
        Collections.reverse(sorted); // highest score first
        return Collections.unmodifiableList(sorted);
    }

    int topScore() {
        return Collections.max(scores);
    }

    int tiesForTop() {
        return Collections.frequency(scores, topScore());
    }
}

public class Demo {
    public static void main(String[] args) {
        Leaderboard board = new Leaderboard();
        board.submit(88);
        board.submit(95);
        board.submit(95);
        board.submit(60);

        System.out.println(board.snapshot());  // [95, 95, 88, 60]
        System.out.println(board.topScore());  // 95
        System.out.println(board.tiesForTop()); // 2
    }
}
```

> **Building a Sorted Copy on Purpose**
>
> snapshot() deliberately copies scores into a new ArrayList before sorting it. Sorting the original list directly would reorder the server's own internal data as a side effect of what is supposed to be a read-only query, which is a subtle bug worth avoiding on purpose.

---

## 8. Key Takeaways

- **Collections**, the utility class, and **Collection**, the root interface behind List, Set, and Queue, are unrelated despite the near-identical name.
- **sort()** and **reverse()** reorder a list in place; sort() requires Comparable elements or an explicit Comparator.
- **max()** and **min()** find extremes in one pass; **shuffle()** randomizes order, and accepts a seeded Random for reproducible results.
- **unmodifiableList()** blocks writes through a view while still reflecting live changes to the underlying list; **synchronizedList()** makes individual calls thread-safe but still needs manual synchronization around iteration.
- **emptyList()** hands back a shared immutable empty list; **frequency()** counts how many times an element occurs.
- Real code frequently combines several of these methods together, as the leaderboard example shows, rather than using any one of them in isolation.
