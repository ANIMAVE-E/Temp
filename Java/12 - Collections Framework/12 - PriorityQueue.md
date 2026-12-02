# PriorityQueue

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/priorityqueue

Every Queue implementation covered so far, plain LinkedList included, keeps the FIFO promise the first two topics in this batch built up, whatever was added first comes out first. **PriorityQueue** breaks that promise entirely. It still implements Queue, offer() and poll() still exist, but poll() no longer returns the oldest element, it returns whichever element the current ordering rule considers most urgent.

This topic covers what PriorityQueue actually orders by, natural ordering or a supplied Comparator, the binary heap that sits underneath it, why offer() and poll() cost O(log n) instead of O(1), a common pitfall around iteration order, and a real example built around a task scheduler that always runs the most urgent task next.

---

## 1. What Is a PriorityQueue

**PriorityQueue** orders its elements by priority rather than by arrival order. By default that means **natural ordering**, ascending, so the smallest element is always the one poll() hands back, regardless of which element was offered first or how many elements arrived after it.

This is the same interface from the previous two topics, PriorityQueue still implements Queue, still exposes offer(), poll(), and peek(), and the empty-queue behavior from the queue-interface topic still applies exactly as written. Only the notion of which element sits at the head changes.

```java
import java.util.PriorityQueue;
import java.util.Queue;

Queue<Integer> pq = new PriorityQueue<>();
pq.offer(40);
pq.offer(10);
pq.offer(30);

System.out.println(pq.poll());   // 10, the smallest value, not 40, the first one added
System.out.println(pq.poll());   // 30
```

---

## 2. The Binary Heap Underneath

PriorityQueue is backed by a **binary heap**, specifically a min-heap arranged as a complete binary tree. Every node's value is less than or equal to both of its children, which guarantees the single smallest element in the whole structure always sits at the root, ready to return instantly.

Because the tree is always complete, filled level by level with no gaps, it can be stored as a plain flat array instead of a web of linked nodes and pointers. The root lives at array index 0, and for any node at index i, its children live at indices 2i+1 and 2i+2, computed with simple arithmetic rather than followed through references.

![A min heap tree with 10 at the root, 20 and 15 as its children, and 30, 25, 40 as grandchildren, every parent smaller than its children](images/priorityqueue/1784286107089-121510108.png)

*A min-heap keeps the smallest value at the root and every parent smaller than its children.*

![The same heap stored as a flat array, index 0 holding 10 the root, followed sequentially by the remaining values](images/priorityqueue/1784286108858-314387515.png)

*The heap is stored as one contiguous array, not as separate linked nodes.*

```java
PriorityQueue<Integer> pq = new PriorityQueue<>();
pq.offer(10);
pq.offer(20);
pq.offer(15);

System.out.println(pq.peek());   // 10, always the array's first slot, O(1)
```

---

## 3. Natural Ordering vs a Custom Comparator

This is the same Comparable and Comparator relationship TreeSet used a few topics back, and it fails the same way, at runtime, not compile time, when neither is present. With no comparator supplied, every element must implement **Comparable**, contributing its own compareTo() to define what smaller even means for that type.

Passing a **Comparator** directly into the constructor overrides that entirely. Comparator.reverseOrder() flips a PriorityQueue of naturally ordered elements into a max-heap, largest first, and a custom comparator lets any field, or any combination of fields, decide priority instead.

![A PriorityQueue with natural ordering polling the smallest value 10 first, versus one built with Comparator.reverseOrder polling the largest value 70 first](images/priorityqueue/1784286110372-329455865.png)

*The same three values poll out in opposite order depending on natural ordering versus a reversing Comparator.*

| Constructor | Ordering |
|---|---|
| new PriorityQueue<>() | Natural ordering (Comparable), ascending, smallest polls first |
| new PriorityQueue<>(Comparator.reverseOrder()) | Reversed natural ordering, largest polls first |
| new PriorityQueue<>(Comparator) | Whatever ordering the supplied Comparator defines |

```java
import java.util.Comparator;
import java.util.PriorityQueue;

PriorityQueue<Integer> minHeap = new PriorityQueue<>();
minHeap.offer(40);
minHeap.offer(10);
minHeap.offer(70);
System.out.println(minHeap.poll());   // 10, smallest first, natural ordering

PriorityQueue<Integer> maxHeap = new PriorityQueue<>(Comparator.reverseOrder());
maxHeap.offer(40);
maxHeap.offer(10);
maxHeap.offer(70);
System.out.println(maxHeap.poll());   // 70, largest first, reversed ordering
```

---

## 4. How offer() and poll() Keep the Heap Valid

offer() appends the new element at the next open slot at the bottom of the tree, then **sifts it up**, repeatedly swapping it with its parent as long as the parent is larger, until the parent is smaller or the new element reaches the root. Because a heap of n elements always has height proportional to log n, this walk costs **O(log n)**.

poll() removes the root, the value it returns, then moves the very last element in the array into that now empty root slot and **sifts it down**, repeatedly swapping with whichever child is smaller until the heap property holds everywhere again. This is also O(log n), the same height bound in the opposite direction.

![A new value is added at the next open leaf slot, then swapped upward with its parent repeatedly until the heap property holds](images/priorityqueue/1784286111903-678129871.png)

*offer places the new element at the bottom, then sifts it up toward its correct position.*

![The root is removed and returned, the last array element takes its place, then it sifts downward, swapping with the smaller child each step](images/priorityqueue/1784286113412-432670544.png)

*poll removes the root, then sifts the replacement value back down into place.*

| Operation | Time Complexity |
|---|---|
| offer(e) | O(log n) |
| poll() | O(log n) |
| peek() | O(1) |
| contains(Object) / remove(Object) | O(n) |

> **Only the Root Is Fast to Find**
>
> A heap only guarantees fast access to the single smallest element sitting at the root. Locating or removing an arbitrary other element requires a linear scan of the whole backing array, which is why contains() and remove(Object) cost O(n), not O(log n).

---

## 5. Iteration Order Is Not Sorted Order

A for-each loop over a PriorityQueue, or printing it directly, walks the backing array in whatever order the heap happens to store its elements in. That order satisfies the heap property, every parent smaller than its children, but it is not full ascending order beyond the root itself. This surprises plenty of developers who expect the printed output to already be sorted.

The only way to actually read every element back out in true priority order is repeated poll() calls, which permanently drains the queue.  
When the sorted order is needed without destroying the original, copy the queue first with new PriorityQueue<>(original) and drain that copy instead, leaving the original untouched.

![A for-each loop or toString shows heap array order, not sorted order, while repeated poll calls always come out smallest to largest](images/priorityqueue/1784286114892-802571899.png)

*Only repeated poll calls guarantee priority order, iteration and toString do not.*

```java
import java.util.PriorityQueue;

PriorityQueue<Integer> pq = new PriorityQueue<>();
pq.offer(30);
pq.offer(10);
pq.offer(20);

for (int value : pq) {
    System.out.print(value + " ");
}
// 10 30 20, array order, sorted only at the root

PriorityQueue<Integer> copy = new PriorityQueue<>(pq);
while (!copy.isEmpty()) {
    System.out.print(copy.poll() + " ");
}
// 10 20 30, always fully sorted, because poll drains in priority order
```

> **PriorityQueue Is Also Not Thread-Safe**
>
> Like every implementation in this batch of topics, plain PriorityQueue assumes single-threaded access. Concurrent producers and consumers need java.util.concurrent.PriorityBlockingQueue instead, a separate class outside this module's scope.

---

## 6. A Real Example: A Task Scheduler by Priority

A task scheduler is the textbook PriorityQueue use case. Tasks arrive in whatever order they happen to get created in, but the scheduler must always run the most urgent one next, exactly what poll() already provides with no manual sorting or bookkeeping required anywhere in the scheduling code.

```java
import java.util.PriorityQueue;

class Task implements Comparable<Task> {
    String name;
    int priority;   // lower number means more urgent
    Task(String name, int priority) { this.name = name; this.priority = priority; }

    @Override
    public int compareTo(Task other) {
        return Integer.compare(this.priority, other.priority);
    }
}

public class TaskScheduler {
    public static void main(String[] args) {
        PriorityQueue<Task> scheduler = new PriorityQueue<>();
        scheduler.offer(new Task("Send weekly report", 3));
        scheduler.offer(new Task("Fix production outage", 1));
        scheduler.offer(new Task("Update documentation", 5));
        scheduler.offer(new Task("Deploy security patch", 2));

        while (!scheduler.isEmpty()) {
            Task next = scheduler.poll();
            System.out.println(next.priority + ": " + next.name);
        }
        // 1: Fix production outage
        // 2: Deploy security patch
        // 3: Send weekly report
        // 5: Update documentation
    }
}
```

![Four tasks with different priority numbers all feed into one PriorityQueue, and poll always returns the lowest priority number, the most urgent task, first](images/priorityqueue/1784286116424-513661757.png)

*A task scheduler never needs its own sorting logic, poll always surfaces the most urgent task.*

---

## 7. Key Takeaways

- **PriorityQueue** orders by priority, not arrival order, poll() always returns the smallest element under natural ordering, or whatever a supplied Comparator considers first.
- It is backed by a **binary heap**, a complete binary tree stored as a flat array, where every parent is smaller than or equal to its children.
- offer() sifts a new element up into place and poll() sifts the replacement root down, both cost **O(log n)**, while peek() is O(1) since the smallest value always sits at the root.
- Elements need **Comparable** or a supplied **Comparator**, the same requirement, and the same runtime failure mode, TreeSet has.
- Iterating a PriorityQueue or printing it directly shows heap array order, not sorted order; only repeated poll() calls guarantee elements come out smallest to largest.
- contains() and remove(Object) cost O(n), the heap only guarantees fast access to the single root element, not to arbitrary elements elsewhere in the structure.
