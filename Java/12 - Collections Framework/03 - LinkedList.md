# LinkedList

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/linkedlist

**LinkedList** implements the exact same List interface as ArrayList, ordered, index accessible, duplicates allowed, yet its internal design is almost the opposite of ArrayList's contiguous array. Where ArrayList optimizes for reading by index, LinkedList optimizes for adding and removing right at the two ends of the sequence.

This topic covers how LinkedList actually stores its elements as chained node objects, why that design makes insertion and removal at the ends genuinely O(1) while random access degrades to O(n), the unusual fact that LinkedList implements both List and Deque at once, an honest look at when it is actually worth choosing over ArrayList, and a real example built around a hospital triage queue.

---

## 1. What Is LinkedList

Unlike ArrayList's single contiguous array, a **LinkedList** stores each element inside its own small **Node** object. Every node holds the actual data plus two references, one pointing to the next node in the sequence and one pointing back to the previous node, which is why LinkedList is described as a **doubly linked list**. The list itself just remembers where the chain starts, the head, and where it ends, the tail.

There is no array to resize and no concept of capacity the way ArrayList has one. Every add call simply allocates one new node and links it into the chain at the right spot; the list can keep growing one node at a time without ever needing to copy existing elements into a bigger array.

```java
import java.util.List;
import java.util.LinkedList;

List<String> names = new LinkedList<>();
names.add("Sam");
names.add("Max");
System.out.println(names);
```

![A chain of three nodes, Sam, Max, and Ivy, linked from head to tail with forward next pointers and backward previous pointers](images/linkedlist/1784275872714-128497427.png)

*Each node only knows its own data and its two neighbors, nothing about position or index.*

> **LinkedList Does Not Implement RandomAccess**
>
> Unlike ArrayList, LinkedList does not implement the RandomAccess marker interface covered in the ArrayList topic, because index based access on a chain of nodes is genuinely not fast. Section three below covers exactly why.

---

## 2. Fast Insertion and Deletion at the Ends: O(1)

LinkedList keeps direct references to both its head node and its tail node at all times. Adding a new first element, addFirst, or a new last element, addLast, only requires allocating one node and updating a couple of pointers around whichever end is being touched. Nothing else in the chain moves at all, which makes both operations **O(1)**.

removeFirst and removeLast are the same story in reverse: unlink the end node by adjusting its neighbor's pointer, and let the removed node go. Compare this directly to ArrayList's add(0, value), which the ArrayList topic showed requires shifting every existing element over by one, an O(n) cost LinkedList simply does not pay at the ends.

```java
import java.util.LinkedList;

LinkedList<String> names = new LinkedList<>();
names.add("Sam");
names.add("Max");

names.addFirst("Zoe");   // O(1), no shifting, just relinks the head pointer
names.addLast("Tia");    // O(1), no shifting, just relinks the tail pointer

System.out.println(names);          // [Zoe, Sam, Max, Tia]

names.removeFirst();                // O(1)
names.removeLast();                 // O(1)
System.out.println(names);          // [Sam, Max]
```

![addFirst links a new node before the current head and addLast links a new node after the current tail, both O(1)](images/linkedlist/1784275874400-623977750.png)

*Touching either end only ever costs a couple of pointer updates.*

---

## 3. Slow Random Access: O(n) Traversal

The same design that makes the ends fast makes the middle slow. A LinkedList has no array offset trick to jump straight to an arbitrary index, so get(index) must start at the head, or the tail if that is closer, and follow next or previous pointers one node at a time until it reaches the target position. That walk is an **O(n)** operation, in stark contrast to ArrayList's O(1) get from the previous topic.

```java
import java.util.LinkedList;

LinkedList<String> names = new LinkedList<>();
for (int i = 0; i < 5; i++) {
    names.add("Item " + i);
}

// Slow: get(i) inside a loop walks the chain from an end on every single call.
for (int i = 0; i < names.size(); i++) {
    System.out.println(names.get(i));
}

// Fast: a for-each loop uses an iterator that walks the chain exactly once.
for (String item : names) {
    System.out.println(item);
}
```

![Reaching index 3 requires walking through index 0, 1, and 2 first, one node at a time from the head](images/linkedlist/1784275875838-849031496.png)

*There is no shortcut to the middle of a chain, every node in between has to be visited.*

| Operation | ArrayList | LinkedList |
|---|---|---|
| get(index) | O(1) | O(n) |
| add/remove at the end | O(1) amortized | O(1) |
| add/remove at the front | O(n) | O(1) |
| add/remove in the middle | O(n) | O(n) to find the spot, then O(1) to link |

> **get() in a Loop Turns O(n) Into Quadratic**
>
> Calling get(i) inside a for loop on a LinkedList walks the chain from an end on every single iteration, turning what looks like an O(n) pass into quadratic overall cost. A for-each loop or an explicit Iterator walks the chain exactly once and should always be preferred when scanning a LinkedList from start to end.

---

## 4. Implements Both List and Deque

LinkedList has a trait neither ArrayList nor Vector share: it implements **Deque** (a double ended queue, covered later in this module) in addition to List. That gives it two complete, overlapping toolkits at once, List's index based methods like get and add(index, value), and Deque's end based methods like addFirst, addLast, removeFirst, removeLast, peekFirst, and peekLast.

In practice, code that reaches for LinkedList is very often using it purely as a Deque, a stack or a queue, and simply ignoring the List half of its contract entirely.

```java
import java.util.LinkedList;
import java.util.Deque;

Deque<String> requests = new LinkedList<>();
requests.offerLast("Request 1");
requests.offerLast("Request 2");
requests.offerFirst("Priority request");

System.out.println(requests.pollFirst());   // Priority request
System.out.println(requests);                // [Request 1, Request 2]
```

![LinkedList implements both List, with get and add by index, and Deque, with addFirst, addLast, removeFirst, and removeLast](images/linkedlist/1784275877257-79366246.png)

*LinkedList is unusual in fulfilling two separate interfaces from two different families at once.*

---

## 5. When To Actually Prefer LinkedList Over ArrayList

Given everything above, a fair question is when LinkedList is genuinely the right pick. The narrow case where it earns its place is a workload that only ever touches the two ends of a sequence, such as a queue or a stack, and never needs to read an arbitrary middle element by index. List's own index based methods lose their appeal entirely in that scenario, and Deque's end based methods become the whole story.

Beyond raw Big O, LinkedList carries a real memory and cache cost that ArrayList does not: every element lives inside its own Node object with two extra reference fields, and those nodes are scattered across the heap rather than sitting next to each other the way array elements do. Modern CPUs reward the contiguous, cache friendly layout of an array far more than Big O notation alone suggests, which is a large part of why ArrayList wins many real world benchmarks even for insertion and removal heavy workloads.

![In most real workloads ArrayList performs better in practice, with LinkedList only genuinely winning in pure end to end Deque scenarios](images/linkedlist/1784275878687-699247300.png)

*LinkedList is honestly the exception, not the default, in modern Java code.*

> **In Practice, Default to ArrayList**
>
> Following the code to the interface habit from the List topic, the honest recommendation for most applications is to start with ArrayList and only reach for LinkedList when profiling shows a genuine, measurable benefit from ends-only O(1) insertion and removal. For a pure double ended queue, ArrayDeque, covered later in this module, usually outperforms LinkedList too, since it is array backed and avoids the per-node memory overhead described above.

---

## 6. A Real Example: A Hospital Triage Queue

A triage queue fits LinkedList's genuine strengths precisely. Regular patients are added to the back of the line as they arrive, an urgent patient can be pushed straight to the front ahead of everyone else, and the nurse always treats whoever is currently at the front. Nothing in this workflow ever needs to read an arbitrary middle patient by index.

```java
import java.util.LinkedList;

public class TriageQueue {
    public static void main(String[] args) {
        LinkedList<String> queue = new LinkedList<>();

        queue.addLast("Patient A (regular)");
        queue.addLast("Patient B (regular)");
        queue.addFirst("Patient C (urgent)");   // jumps straight to the front

        while (!queue.isEmpty()) {
            System.out.println("Now treating: " + queue.removeFirst());
        }
    }
}
```

![Two regular patients are added to the back of the queue, one urgent patient is added to the front, then patients are treated from the front](images/linkedlist/1784275880058-247772407.png)

*A triage queue only ever touches the two ends, exactly the workload LinkedList is genuinely built for.*

---

## 7. Key Takeaways

- **LinkedList** implements List but stores elements as separate Node objects chained together with next and previous references, not a backing array.
- addFirst, addLast, removeFirst, and removeLast are **O(1)** because they only relink a couple of pointers, with no shifting involved.
- get(index) is **O(n)** because there is no offset shortcut; the chain must be walked node by node from whichever end is closer.
- LinkedList uniquely implements both **List** and **Deque** at once, exposing both index based methods and end based queue or stack style methods.
- In most real workloads ArrayList outperforms LinkedList even for insertion and removal, thanks to better memory locality; LinkedList earns its place mainly in pure end to end Deque scenarios.
- Always prefer a for-each loop or an Iterator over a get(index) loop when scanning a LinkedList, to avoid an accidental quadratic scan.
