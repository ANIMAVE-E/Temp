# Iterators

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/iterators

The Enhanced for-each topic covered the for loop that visits every element without an index, and showed that calling remove() on a List directly while a for-each loop runs over it throws a ConcurrentModificationException. This topic explains the machinery underneath both of those facts: the **Iterator** interface that for-each actually compiles down to, exactly why that exception happens, and how to remove elements safely while iterating instead.

It also covers **ListIterator**, a richer version of Iterator available on any List, which adds backward traversal alongside forward, plus the ability to insert and replace elements mid-iteration. As the closing topic of the Collections Framework module, the real example at the end leans on ArrayList directly, the same structure this whole module has been building on throughout.

---

## 1. The Iterator Interface

Every class that implements **Iterable**, which every List, Set, and Queue does, provides an iterator() method that returns an object implementing **Iterator<T>**. That returned object is what actually walks the collection element by element. It exposes three methods: **hasNext()**, which reports whether at least one more element remains, **next()**, which returns the next element and moves the iterator forward, and **remove()**, which deletes the element next() most recently returned.

![Iterator T interface with three methods, hasNext returning a boolean, next returning the element and advancing position, and remove deleting the last returned element](images/iterators/1784288842843-309376937.png)

*Iterator exposes exactly three methods; every collection type walks its elements through this same small interface.*

```java
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

List<String> names = new ArrayList<>(List.of("Amit", "Priya", "Rahul"));
Iterator<String> it = names.iterator();

while (it.hasNext()) {
    String name = it.next();
    System.out.println(name);
}
```

| Method | Purpose |
|---|---|
| hasNext() | Returns true if at least one more element remains to visit |
| next() | Returns the next element and advances the iterator internal position |
| remove() | Removes the element most recently returned by next() from the underlying collection |

> **remove() Is Not Always Supported**
>
> remove() throws UnsupportedOperationException on iterators from fixed-size or immutable views, such as the iterator returned by List.of(...) or Arrays.asList(...). It only works reliably on genuinely mutable collections like a plain ArrayList, HashSet, or HashMap.

---

## 2. For-Each Is Syntactic Sugar Over Iterator

The for-each loop from the earlier topic is not a separate looping mechanism at all, it is **syntactic sugar**: the compiler rewrites it, before generating bytecode, into exactly the manual iterator loop from the previous section. Both forms below produce identical compiled behavior.

![A for-each loop source line desugared by the compiler into calling names.iterator followed by a while loop checking hasNext and calling next](images/iterators/1784288844696-806691315.png)

*The compiler rewrites for-each into an iterator() call followed by a while loop over hasNext and next, before it ever generates bytecode.*

```java
// what gets written
for (String name : names) {
    System.out.println(name);
}

// what the compiler actually generates underneath
Iterator<String> it = names.iterator();
while (it.hasNext()) {
    String name = it.next();
    System.out.println(name);
}
```

> **Why the Syntax Feels So Uniform**
>
> This desugaring is exactly why for-each looks and behaves identically over a List, a Set, or any custom class implementing Iterable, as the earlier topic observed: every one of them supplies an iterator(), so the compiler generates the same shape of loop regardless of which collection type sits underneath. Arrays are the one exception, they get their own special-cased bytecode instead of a real Iterator object, since a raw array is not Iterable.

---

## 3. ConcurrentModificationException: The Fail-Fast Mechanism

With the desugared form visible, the exception the earlier topic ran into is easy to explain directly. Every mutable collection tracks an internal modification counter, incremented on every structural change: an add, a remove, anything that changes the collection's size. When an iterator is created, it captures that counter's current value. Every call to next() then re-checks the live counter against the value it captured, and throws **ConcurrentModificationException** the instant they no longer match.

This is called a **fail-fast** check. It exists on purpose: rather than let an iteration silently continue over a collection that changed shape out from under it, possibly skipping elements or revisiting others, the iterator stops immediately and loudly at the first sign of trouble.

![An iterator capturing modCount 3 on creation, a direct remove call bumping modCount to 4, and the next call comparing 4 against the captured 3 and throwing ConcurrentModificationException on mismatch](images/iterators/1784288846261-715627815.png)

*next() compares the live modification counter against the value captured at creation, throwing the moment they diverge.*

```java
import java.util.HashSet;
import java.util.Set;

Set<Integer> ids = new HashSet<>(Set.of(1, 2, 3, 4));

for (int id : ids) {
    if (id == 2) {
        ids.remove(id); // throws ConcurrentModificationException
    }
}
```

> **The Exception Surfaces on the Next Call**
>
> The modification counter check runs at the start of next(), not the moment remove() is called. That means the exception typically appears on the loop's following iteration attempt rather than on the exact line that changed the collection, a detail worth knowing when reading a stack trace for this exception.

---

## 4. Removing Safely with iterator.remove()

The one structural change the fail-fast check deliberately does not flag is a removal made through the **iterator's own remove() method**. Calling it updates the iterator's internally tracked counter at the same moment it performs the removal, keeping the two values in sync on purpose, so the very next call to next() finds nothing to complain about.

![list.remove called during for-each causing a modCount mismatch and throwing, contrasted with iterator.remove called during a while loop keeping modCount updated together and staying safe](images/iterators/1784288847683-207629359.png)

*iterator.remove() is the one removal path that keeps the fail-fast counter in sync instead of tripping it.*

```java
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

List<Integer> scores = new ArrayList<>(List.of(72, 45, 95, 30, 88));
Iterator<Integer> it = scores.iterator();

while (it.hasNext()) {
    int score = it.next();
    if (score < 50) {
        it.remove(); // safe, removes the element next() just returned
    }
}

System.out.println(scores); // [72, 95, 88]
```

> **removeIf() Uses This Same Mechanism**
>
> The removeIf(condition) method mentioned as an alternative in the Enhanced for-each topic is not magic, it runs exactly this iterator.remove() pattern internally on the caller's behalf, without requiring a manual while loop at all.

---

## 5. ListIterator: Bidirectional Traversal

Plain Iterator only ever moves forward. Any List offers a richer traversal object through **list.listIterator()**: a **ListIterator<T>**, which extends Iterator and adds **hasPrevious()** and **previous()** for walking backward, plus two genuinely new capabilities Iterator does not have at all: **add(element)**, which inserts a new element at the current position, and **set(element)**, which replaces the element most recently returned by next() or previous() in place.

![A ListIterator positioned between previous moving backward and next moving forward, with add inserting at the current position and set replacing the last returned element](images/iterators/1784288849131-646130938.png)

*ListIterator walks in either direction and can insert or replace elements mid-iteration, not just remove them.*

```java
import java.util.ArrayList;
import java.util.List;
import java.util.ListIterator;

List<String> tasks = new ArrayList<>(List.of("draft", "review", "publish"));
ListIterator<String> lit = tasks.listIterator();

while (lit.hasNext()) {
    String task = lit.next();
    if (task.equals("review")) {
        lit.set("peer-review"); // replaces "review" in place
    }
}

while (lit.hasPrevious()) {
    System.out.println(lit.previous()); // walks back to front: publish, peer-review, draft
}
```

| Capability | Iterator | ListIterator |
|---|---|---|
| hasNext() / next() | Yes | Yes |
| remove() | Yes | Yes |
| hasPrevious() / previous() | No | Yes |
| add(element) | No | Yes |
| set(element) | No | Yes |

---

## 6. A Real Example: Filtering and Editing a Task List in One Pass

A task list needs two things done in a single sweep: finished tasks should be cleared out entirely, and one specific overdue task should be relabeled without removing it. Doing both at once, a removal and an in-place edit, in one traversal, is exactly what ListIterator makes possible, combining remove() from section 4 with set() from section 5.

![A task list with draft done, review pending, publish pending, and archive done, walked in one ListIterator pass that removes done tasks and relabels review pending to review overdue, leaving review overdue and publish pending](images/iterators/1784288850591-352096175.png)

*One ListIterator pass both removes finished tasks and relabels an overdue one, using remove() and set() together.*

```java
import java.util.ArrayList;
import java.util.List;
import java.util.ListIterator;

public class TaskCleanup {
    public static void main(String[] args) {
        List<String> tasks = new ArrayList<>(List.of(
            "draft: done", "review: pending", "publish: pending", "archive: done"
        ));

        ListIterator<String> lit = tasks.listIterator();
        while (lit.hasNext()) {
            String task = lit.next();
            if (task.endsWith("done")) {
                lit.remove(); // finished tasks are cleared out
            } else if (task.equals("review: pending")) {
                lit.set("review: overdue"); // flagged in place
            }
        }

        System.out.println(tasks);
        // [review: overdue, publish: pending]
    }
}
```

> **One Pass, Two Kinds of Change**
>
> A plain Iterator could have handled the removals alone. Reaching for ListIterator here is what makes the in-place relabeling possible in the same pass, without a second loop and without the fail-fast counter ever tripping, since both remove() and set() are performed through the iterator itself.

---

## 7. Key Takeaways

- **Iterator<T>**, obtained from iterator(), exposes hasNext(), next(), and remove(), and is the object that actually walks any Iterable collection.
- The for-each loop is **syntactic sugar**: the compiler rewrites it into an iterator() call followed by a hasNext-and-next while loop before generating bytecode.
- **ConcurrentModificationException** is a fail-fast check: a structural change made outside the iterator's own remove() invalidates a captured modification counter, and the mismatch is caught on the next call to next().
- **iterator.remove()** is the one removal path that keeps that counter in sync, making it the safe way to delete elements mid-iteration; removeIf() uses this same mechanism internally.
- **ListIterator** extends Iterator with hasPrevious(), previous(), add(), and set(), enabling backward traversal and in-place edits during a single pass over a List.
- This closes out Module 12, Collections Framework: every interface and implementation covered across the module, from ArrayList and HashSet through TreeMap and PriorityQueue, is ultimately walked using exactly this Iterator machinery.
