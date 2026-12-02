# ArrayList

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/arraylist

**ArrayList** is the implementation most Java developers reach for first, and for good reason. It is the default, general purpose way to store an ordered, growable sequence of elements, and it backs the List reference in the vast majority of real code, including the very examples from the previous List topic.

This topic covers what ArrayList actually is under the hood, a resizable array, why that backing structure makes reading by index extremely fast but inserting or deleting in the middle comparatively slow, the difference between an ArrayList's size and its internal capacity, how it grows automatically, its most used methods, and a complete real example built around a music playlist.

---

## 1. What Is ArrayList

**ArrayList** implements the List interface covered in the previous topic, so it inherits every guarantee already established there: insertion order is preserved, duplicate values are allowed, and every element can be reached by a zero based index. What ArrayList adds on top is a specific, concrete storage strategy.

Internally, an ArrayList keeps its elements in a plain **Object array**. Adding an element stores it at the next free array slot, and reading an element is a direct array lookup at a computed offset. This single design decision explains almost everything about how ArrayList performs, both its strengths and its weaknesses, covered in the next two sections.

```java
import java.util.List;
import java.util.ArrayList;

List<String> scores = new ArrayList<>();
scores.add("Sam: 92");
scores.add("Max: 88");
System.out.println(scores);
```

![ArrayList implements List and is backed internally by a plain Object array holding elements at contiguous indices](images/arraylist/1784275734884-819426934.png)

*An ArrayList is, underneath the interface, just a resizable array.*

> **ArrayList Also Implements RandomAccess**
>
> ArrayList implements a marker interface called RandomAccess, which signals to other code, such as certain algorithms in the Collections utility class, that index based access on this list is fast. LinkedList, covered in the next topic, does not implement RandomAccess, because random index access on it is not fast at all.

---

## 2. Fast Random Access: O(1) Reads by Index

Because the underlying storage is a real array, get(index) on an ArrayList is an **O(1)** operation. The JVM computes exactly where element number 47 lives in memory using simple arithmetic on the array's base address, and jumps straight there. It never has to walk past the elements before it, no matter how large the list has grown.

```java
import java.util.List;
import java.util.ArrayList;

List<String> scores = new ArrayList<>();
for (int i = 0; i < 100000; i++) {
    scores.add("Player " + i);
}

// get() costs the same whether reading index 0 or index 99999,
// because it is a direct array index calculation, not a search.
System.out.println(scores.get(0));
System.out.println(scores.get(99999));
```

![scores.get(3) jumps directly to index 3 in the backing array without walking through the earlier elements](images/arraylist/1784275736599-565352830.png)

*Random access by index is where ArrayList genuinely shines.*

---

## 3. Slow Insertion and Deletion in the Middle: O(n) Shifting

The same array backing that makes reads fast makes **middle insertion and deletion slow**. Arrays must stay contiguous, with no gaps between elements, so calling add(index, value) or remove(index) anywhere except the very end forces every element after that position to physically shift over by one slot. That shifting is an **O(n)** operation in the worst case.

Adding or removing at the very end is the exception: there is nothing after the last element to shift, so appending is **amortized O(1)**, the same low cost covered for reads in the previous section.

```java
import java.util.List;
import java.util.ArrayList;

List<String> names = new ArrayList<>();
names.add("Sam");
names.add("Max");
names.add("Ivy");

names.add(1, "Zoe");          // insert at index 1
System.out.println(names);    // [Sam, Zoe, Max, Ivy]
// Max and Ivy both shifted one position to the right to make room.

names.remove(0);              // remove from the front
System.out.println(names);    // [Zoe, Max, Ivy]
// Every remaining element shifted one position to the left.
```

![Inserting Zoe at index 1 pushes Max and Ivy one position to the right to keep the array contiguous](images/arraylist/1784275738007-698287720.png)

*Any insertion or deletion before the last position forces a shift of everything after it.*

| Operation | Typical Cost | Why |
|---|---|---|
| get(index) | O(1) | Direct array offset calculation |
| add(value) at the end | O(1) amortized | No shifting, occasional resize |
| add(index, value) in the middle | O(n) | Every later element shifts right |
| remove(index) from the middle | O(n) | Every later element shifts left |

> **Repeated Front Insertion Is a Classic Performance Trap**
>
> Calling add(0, value) inside a loop to build a list backwards forces a full array shift on every single call, turning what looks like simple code into quadratic overall cost as the list grows. When elements genuinely need to be added at the front repeatedly, LinkedList, covered in the next topic, is worth considering instead.

---

## 4. Capacity vs Size, and How ArrayList Grows

ArrayList tracks two different numbers. **size()** is how many elements are actually stored, the number every developer cares about day to day. **Capacity** is the length of the internal array itself, which is always greater than or equal to size, and is never directly exposed by any public method.

A brand new ArrayList starts with an empty backing array, allocating an internal capacity of 10 lazily on the very first add call. The no-arg constructor is convenient, but an overloaded constructor also accepts an explicit starting capacity, such as new ArrayList(1000), which preallocates room for 1000 elements up front.

![An internal array with capacity for 10 elements currently holds only 4, leaving 6 slots free for future adds](images/arraylist/1784275739414-855290290.png)

*size() and capacity are two different numbers, and only capacity actually costs memory.*

```java
import java.util.List;
import java.util.ArrayList;

List<String> big = new ArrayList<>(1000);   // preallocate capacity for 1000 elements
// Adding up to 1000 elements now never triggers an internal resize.

ArrayList<String> tight = new ArrayList<>();
tight.add("A");
tight.trimToSize();   // shrinks the internal array down to exactly size 1
```

![A full capacity 10 array triggers a resize on the next add, allocating a new capacity 15 array and copying every element over](images/arraylist/1784275740782-693577749.png)

*Growth happens by allocating a bigger array and copying elements across, roughly one and a half times the old capacity.*

> **Preallocate When the Size Is Roughly Known**
>
> Passing an expected size to the constructor avoids the repeated allocate and copy cost of growing the array one resize at a time. This is a genuine, measurable win in hot paths that build large lists, such as parsing a large file line by line into memory.

---

## 5. Common ArrayList Methods

Every method covered in the List topic, add, get, remove, contains, and size, applies directly to ArrayList, since ArrayList is simply the concrete class fulfilling that interface. Two additional methods are specific to ArrayList's array backed nature: ensureCapacity(int), which grows the internal array upfront, and trimToSize(), which shrinks it back down to exactly what is currently used.

| Method | What It Does |
|---|---|
| add(value) | Appends to the end, amortized O(1) |
| get(index) | Reads the element at a position, O(1) |
| remove(index) | Removes and shifts later elements left, O(n) |
| ensureCapacity(int) | Grows the internal array upfront to avoid repeated resizing |
| trimToSize() | Shrinks the internal array down to exactly the current size |

```java
import java.util.ArrayList;

ArrayList<String> visited = new ArrayList<>();
visited.ensureCapacity(500);   // expecting up to 500 visited pages

visited.add("home");
visited.add("cart");

System.out.println(visited.contains("cart"));   // true
System.out.println(visited.size());              // 2
```

---

## 6. A Real Example: Building a Playlist

A music playlist fits ArrayList's strengths well. Songs are appended to the end as the listener adds them, which is cheap, the player jumps straight to any track by its position when the listener hits skip, which is the fast O(1) read from section two, and removals happen occasionally rather than constantly, so the O(n) cost from section three rarely becomes a real bottleneck.

```java
import java.util.List;
import java.util.ArrayList;

public class Playlist {
    public static void main(String[] args) {
        List<String> playlist = new ArrayList<>();

        playlist.add("Sunrise");
        playlist.add("Night Drive");
        playlist.add("Coastline");

        System.out.println("Now playing: " + playlist.get(1));  // fast, direct lookup

        playlist.remove("Coastline");

        for (String track : playlist) {
            System.out.println("Queued: " + track);
        }
    }
}
```

![Three songs are appended to an empty playlist, index 1 is read directly to skip to it, then one song is removed](images/arraylist/1784275742173-102414542.png)

*A playlist plays to ArrayList's strengths: frequent appends and reads, occasional removes.*

---

## 7. Key Takeaways

- **ArrayList** is the default List implementation, backed internally by a plain, resizable Object array.
- get(index) is **O(1)** because it is direct array indexing at a computed offset, with no traversal required at any list size.
- add(index, value) and remove(index) in the middle are **O(n)** because every later element must shift; appending or removing at the very end stays amortized O(1).
- **size()** and **capacity** are different numbers; the internal array grows by roughly one and a half times whenever it runs out of room, copying every element into the new array.
- Passing an expected size to the constructor, such as new ArrayList(1000), avoids repeated resize and copy overhead in hot code paths.
- Because ArrayList implements List, every guarantee from the List topic, order, duplicates, index access, applies directly to it.
