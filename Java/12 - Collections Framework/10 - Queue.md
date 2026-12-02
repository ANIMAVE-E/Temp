# Queue

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/queue

Every List and Set covered so far in this module cares about which elements are present, or in the case of List, exactly where each one sits. A **Queue** asks a different question entirely, not what is in the collection, but what comes out next. That question has one answer for a plain Queue, whatever went in first.

This topic covers what a Queue actually models, a waiting line, the FIFO discipline that decides which element comes out next, where Queue sits in the Collections hierarchy relative to List and Set, and a preview of the three implementations this batch of topics covers in depth, PriorityQueue, Deque, and ArrayDeque.

---

## 1. What Is a Queue

A **Queue** models a waiting line, the same kind of line that forms at a coffee counter or a shared office printer. New arrivals join at the back, called the **tail**, and whoever has been waiting longest leaves from the front, called the **head**. Nobody can cut ahead of an earlier arrival, and nobody already in line can be pulled out of order without walking the whole line first.

This ordering rule is called **FIFO**, first in first out, covered in full in the next section.  
Every implementation covered in this batch of topics builds on this same core idea, even PriorityQueue, which changes what first even means, and Deque, which allows joining and leaving from either end.

![A queue drawn as customers in line, the head is served first and new arrivals join at the tail](images/queue/1784285847447-824912580.png)

*A Queue models a waiting line, arrivals join at the tail and departures happen from the head.*

```java
import java.util.LinkedList;
import java.util.Queue;

Queue<String> line = new LinkedList<>();
line.offer("Ann");
line.offer("Ben");
line.offer("Cid");

System.out.println(line.poll());   // Ann, the earliest arrival leaves first
System.out.println(line);          // [Ben, Cid]
```

---

## 2. FIFO: First In, First Out

FIFO order means the element that has been waiting in the queue the longest is always the next one removed, no exceptions. **Stack**, covered earlier in this module, enforces the opposite rule, LIFO, last in first out, where the most recently added element comes out first. Queue and Stack sit at opposite ends of the same idea, one ordering rule for insertion, one point where removal always happens.

Because Queue only ever inserts at the tail and only ever removes from the head, there is exactly one order elements can leave in, no matter how many elements are waiting.  
This is what makes Queue predictable, given the sequence elements were added in, the removal sequence is already fully determined.

![Offering 10, 20, then 30 to a queue, then polling returns them back out in the same order, 10, 20, 30](images/queue/1784285849319-906391743.png)

*FIFO order means the removal sequence always matches the insertion sequence.*

| Discipline | Insert Point | Remove Point | Example Structure |
|---|---|---|---|
| FIFO | Tail | Head | Queue |
| LIFO | Head (top) | Head (top) | Stack, or a Deque used as a stack |

---

## 3. Where Queue Fits in the Collections Hierarchy

**Queue** is an interface, and like List and Set before it, it extends the root **Collection** interface directly, inheriting add(), remove(), size(), isEmpty(), iterator(), and every other general purpose method Collection defines. It is a sibling of List and Set, not a variant of either one.

One sub-interface of Queue matters immediately, **Deque**, a double ended queue that extends Queue and adds methods for working from both ends at once. Deque gets its own full topic later in this batch, only its position in the hierarchy matters here.

![Collection interface with List, Set, and Queue as siblings extending it, and Deque extending Queue](images/queue/1784285850789-906892994.png)

*Queue extends Collection directly and sits alongside List and Set, with Deque extending Queue.*

> **Queue Is an Interface, Not a Class**
>
> Queue cannot be instantiated directly, new Queue<>() does not compile. A concrete implementing class must be chosen, LinkedList, PriorityQueue, or ArrayDeque, exactly the way a List reference is backed by an ArrayList or a LinkedList.

---

## 4. The Interface Design, at a Glance

Queue's own methods split into two families that behave differently when the queue is empty or full, add(), remove(), and element(), which throw exceptions on failure, and offer(), poll(), and peek(), which return a special value like false or null instead. Both families cover the same three operations, insert, remove, and examine, just with different failure behavior.

![Insert at the tail using offer or add, then take from or look at the head using poll, remove, peek, or element](images/queue/1784285852193-197844171.png)

*Insertion always happens at the tail, removal and examination always happen at the head.*

The next topic in this batch is dedicated entirely to this dual-method design and exactly when each behavior fires, this section only previews it so the rest of this topic's examples make sense.

```java
Queue<Integer> tasks = new LinkedList<>();
tasks.offer(1);          // preferred insertion style
tasks.add(2);            // equivalent here, LinkedList carries no capacity limit

System.out.println(tasks.peek());   // 1, looks without removing
System.out.println(tasks.poll());   // 1, removes and returns it
```

---

## 5. Implementations Covered in This Batch

Queue is only an interface, so using one always means picking a concrete class. **LinkedList**, already covered earlier in this module, implements Queue in addition to List, which is why it backs every example in this topic. This batch of topics covers three more implementations in depth, each solving a different shape of problem.

| Implementation | What It Adds | Covered In |
|---|---|---|
| PriorityQueue | Orders elements by priority instead of arrival order, backed by a binary heap | Next topic in this batch |
| Deque | A double ended queue interface, can act as both a Queue and a Stack | Third topic in this batch |
| ArrayDeque | The recommended resizable array implementation of Deque | Final topic in this batch |

![Queue interface implemented by LinkedList and PriorityQueue, and by Deque, which ArrayDeque then implements](images/queue/1784285853621-520926759.png)

*LinkedList, PriorityQueue, Deque, and ArrayDeque are the implementations this batch of topics builds up.*

---

## 6. A Real Example: A Print Job Queue

A shared office printer is a natural Queue problem. Documents are submitted in some order and the printer works through them in the exact order they arrived, nobody's document should print ahead of one submitted earlier, and nobody wants to manually track positions in line.

```java
import java.util.LinkedList;
import java.util.Queue;

public class PrintQueue {
    public static void main(String[] args) {
        Queue<String> jobs = new LinkedList<>();
        jobs.offer("Report.pdf");
        jobs.offer("Invoice.pdf");
        jobs.offer("Photo.pdf");

        while (!jobs.isEmpty()) {
            System.out.println("Printing: " + jobs.poll());
        }
        // Printing: Report.pdf
        // Printing: Invoice.pdf
        // Printing: Photo.pdf
    }
}
```

![Three documents submitted in order, then the printer pulls from the head so Report.pdf prints first](images/queue/1784285855106-23425662.png)

*Documents print in the exact order they were submitted, straight FIFO behavior.*

---

## 7. Key Takeaways

- **Queue** models a waiting line, FIFO order, insertion happens at the tail, removal happens from the head.
- Queue extends the root **Collection** interface directly and sits alongside List and Set, not beneath either one.
- Queue's methods split into a throwing family, add, remove, element, and a special value family, offer, poll, peek, covered in full in the next topic.
- **LinkedList** implements Queue in addition to List; PriorityQueue, Deque, and ArrayDeque are the three implementations this batch covers next.
- **Deque** extends Queue and adds double ended operations, letting the same interface act as a Stack as well.
