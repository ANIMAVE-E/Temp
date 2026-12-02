# Queue Interface

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/queue-interface

The previous topic introduced Queue at a high level and previewed that its methods come in two families. This topic is the deep dive, the actual **Queue** interface, method by method, and the reason the JDK designed it with two different ways of doing the same three things.

This topic covers offer(), poll(), and peek() versus add(), remove(), and element(), exactly how each behaves when a queue is empty, or for capacity-bounded queues, full, and why a special value family exists at all alongside a perfectly good throwing one.

---

## 1. Six Methods, Three Operations

Queue defines six methods across three operations, insert, remove, and examine. For each operation, one method reports failure by throwing an exception, and the other reports the exact same failure by returning a special value like false or null instead. Neither family is more correct than the other, they exist for different situations.

![Queue methods split into a throwing family, add, remove, element, and a special value family, offer, poll, peek](images/queue-interface/1784285949490-730993503.png)

*Every Queue operation has two versions, one that throws and one that returns a special value.*

| Operation | Throws Exception | Returns Special Value |
|---|---|---|
| Insert | add(e) | offer(e) |
| Remove | remove() | poll() |
| Examine | element() | peek() |

```java
import java.util.LinkedList;
import java.util.Queue;

Queue<Integer> jobs = new LinkedList<>();
jobs.offer(10);
jobs.offer(20);

System.out.println(jobs.peek());   // 10, looks at the head without removing
System.out.println(jobs.poll());   // 10, removes and returns the head
```

---

## 2. Insertion: add() vs offer()

On an unbounded queue, add() and offer() behave identically, both insert successfully and both return true. None of the three implementations this batch of topics covers, LinkedList, PriorityQueue, or ArrayDeque, enforce a capacity limit, so on all three, offer() effectively never fails.

The real difference appears on a **capacity-bounded** queue, such as java.util.concurrent.ArrayBlockingQueue. When that kind of queue is full, add() throws IllegalStateException, while offer() simply returns false and leaves the queue exactly as it was.  
This makes offer() the safer default any time capacity might be a concern, and add() the version to reach for only when a full queue genuinely represents a bug.

![A full queue where add throws IllegalStateException and offer instead returns false with no exception](images/queue-interface/1784285951365-206286844.png)

*On a full, capacity-bounded queue, add throws while offer just reports failure.*

```java
import java.util.concurrent.ArrayBlockingQueue;

ArrayBlockingQueue<String> bounded = new ArrayBlockingQueue<>(2);
bounded.offer("a");
bounded.offer("b");

boolean accepted = bounded.offer("c");   // false, capacity reached, no exception
System.out.println(accepted);            // false

bounded.add("d");                        // throws IllegalStateException, queue is full
```

> **java.util's Own Queue Implementations Are Unbounded**
>
> LinkedList, PriorityQueue, and ArrayDeque all resize automatically and never reject an insert for lack of capacity. The add versus offer distinction on the insert side only bites once a genuinely bounded structure like ArrayBlockingQueue enters the picture.

---

## 3. Removal: remove() vs poll()

Emptiness, unlike capacity, applies to every Queue implementation equally, so this pair matters everywhere, not just on bounded structures. Calling remove() on an empty queue throws NoSuchElementException. Calling poll() on an empty queue instead returns null and leaves the queue empty, no exception at all.

![An empty queue where remove throws NoSuchElementException and poll instead returns null](images/queue-interface/1784285953041-721404459.png)

*On an empty queue, remove throws while poll quietly returns null.*

```java
import java.util.LinkedList;
import java.util.NoSuchElementException;
import java.util.Queue;

Queue<Integer> empty = new LinkedList<>();

System.out.println(empty.poll());   // null, nothing to remove

try {
    empty.remove();                 // throws, queue is empty
} catch (NoSuchElementException e) {
    System.out.println("remove() threw NoSuchElementException");
}
```

---

## 4. Examination: element() vs peek()

element() and peek() mirror the removal pair exactly, but neither one removes anything, both only look at the head. element() throws NoSuchElementException on an empty queue, and peek() returns null instead. The value at the head, when one exists, is identical either way.

![An empty queue where element throws NoSuchElementException and peek instead returns null](images/queue-interface/1784285954973-617106923.png)

*The examine pair behaves exactly like the remove pair, throwing versus returning null, minus the actual removal.*

```java
Queue<Integer> empty = new LinkedList<>();

System.out.println(empty.peek());   // null, nothing to look at

try {
    empty.element();                // throws, queue is empty
} catch (NoSuchElementException e) {
    System.out.println("element() threw NoSuchElementException");
}
```

---

## 5. Why the Dual Method Design Exists

An empty queue, or briefly, a full one, is a completely normal state for code that produces and consumes work continuously, not an error. Wrapping every single poll() in a try-catch block just to detect emptiness would make ordinary control flow read like exception handling, and exceptions are comparatively expensive to throw.

offer(), poll(), and peek() turn that same check into a plain boolean or a null comparison, no exception machinery involved.  
add(), remove(), and element() stay available for the opposite case, situations where an empty or full queue at that point genuinely signals a bug, and failing loudly with an exception is exactly the right behavior.

![A producer checks whether offer succeeded or failed, handling a full queue with a simple boolean instead of a caught exception](images/queue-interface/1784285956711-981657132.png)

*The special value family turns an expected condition into a plain check instead of an exception to catch.*

> **A Practical Rule of Thumb**
>
> Default to offer(), poll(), and peek() unless an empty or full queue at that exact point in the code is already known to be impossible, or would itself indicate a bug worth failing loudly on. Reach for add(), remove(), and element() only in that second case.

---

## 6. A Real Example: A Bounded Print Queue That Fails Gracefully

A printer that can only hold a handful of jobs queued at once, for memory or hardware reasons, is exactly the situation the throwing versus special value split was built for. Using offer() to submit each job lets the program check the result and reject cleanly instead of crashing the whole batch on one IllegalStateException.

```java
import java.util.concurrent.ArrayBlockingQueue;

public class BoundedPrintQueue {
    public static void main(String[] args) {
        ArrayBlockingQueue<String> jobs = new ArrayBlockingQueue<>(3);
        String[] submissions = {"Report.pdf", "Invoice.pdf", "Photo.pdf", "Contract.pdf"};

        for (String job : submissions) {
            if (jobs.offer(job)) {
                System.out.println("Queued: " + job);
            } else {
                System.out.println("Rejected, queue full: " + job);
            }
        }
        // Queued: Report.pdf
        // Queued: Invoice.pdf
        // Queued: Photo.pdf
        // Rejected, queue full: Contract.pdf
    }
}
```

![Each submitted job checks whether offer succeeded, accepting into the queue when there is room and rejecting cleanly when full](images/queue-interface/1784285958522-672819828.png)

*Checking offer's return value keeps a full queue a normal, handled outcome instead of a crash.*

---

## 7. Key Takeaways

- Queue defines three operations, insert, remove, and examine, each with a throwing version and a special value version.
- add() throws IllegalStateException on a full, capacity-bounded queue; offer() returns false instead and leaves the queue unchanged.
- remove() and element() throw NoSuchElementException on an empty queue; poll() and peek() return null instead.
- LinkedList, PriorityQueue, and ArrayDeque are all unbounded, so the insert pair rarely differs in practice on those three, the remove and examine pairs still matter on every queue since emptiness is universal.
- The special value family exists so expected conditions, like an empty queue in a polling loop, can be handled with a plain check instead of a caught exception.
