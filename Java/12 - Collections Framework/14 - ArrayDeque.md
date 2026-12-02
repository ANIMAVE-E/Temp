# ArrayDeque

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/arraydeque

The previous topic covered Deque entirely as an interface, addFirst, removeLast, push, pop, all defined in terms of what they mean, never in terms of what actually stores the elements. **ArrayDeque** is the answer to that missing piece, the JDK's concrete, resizable array implementation of Deque, playing the same role for Deque that ArrayList plays for List.

This topic covers the circular buffer that backs ArrayDeque, why it consistently outperforms LinkedList for stack and queue shaped code despite both being valid Deque implementations, its lack of a capacity limit paired with its one hard restriction, no null elements, and a real example that uses one ArrayDeque as a stack and a second ArrayDeque as a queue inside the very same class.

---

## 1. What Is ArrayDeque

**ArrayDeque** is a concrete class implementing the Deque interface from the previous topic, backed internally by a plain resizable array rather than linked nodes. It supports every method the previous topic covered, addFirst, addLast, removeFirst, removeLast, push, pop, offer, poll, peek, all of it, the interface contract does not change based on which class implements it.

What does change is performance and behavior at the edges, and that is exactly what the rest of this topic covers. The JDK's own documentation recommends ArrayDeque as the default choice for both stack shaped and queue shaped code today, ahead of the legacy Stack class and ahead of LinkedList used purely as a Deque.

```java
import java.util.ArrayDeque;
import java.util.Deque;

Deque<Integer> numbers = new ArrayDeque<>();
numbers.addFirst(20);
numbers.addLast(30);
numbers.addFirst(10);

System.out.println(numbers);   // [10, 20, 30]
```

---

## 2. The Backing Array: A Circular Buffer

ArrayDeque stores its elements in a single internal array, but unlike a plain array, it does not always start filling from index 0. It tracks a separate **head index** and **tail index** that can sit anywhere in the array and wrap back around to the start once they reach the end, which is what makes it a **circular buffer**. addFirst() simply moves the head index backward, wrapping if needed, addLast() moves the tail index forward the same way, and neither operation ever needs to shift any existing element.

When the array eventually fills up completely, ArrayDeque allocates a new array roughly double the size and copies every existing element into it in the correct order, the same doubling growth strategy this module's ArrayList topic already covered, just applied at both ends here instead of only the end.

![An array with a head index and a tail index pointing at opposite ends of the filled slots, able to wrap around the array](images/arraydeque/1784286366007-45644075.png)

*The head and tail indices can sit anywhere in the array and wrap around, avoiding any need to shift elements.*

![A full internal array triggers allocating a new array at double the size, then copying every existing element across in order](images/arraydeque/1784286367801-972605780.png)

*ArrayDeque grows by doubling its backing array, exactly like ArrayList does.*

```java
ArrayDeque<Integer> defaultCapacity = new ArrayDeque<>();     // starts with a small internal array
ArrayDeque<Integer> sized = new ArrayDeque<>(100);             // starts with room for about 100 elements
```

---

## 3. Why ArrayDeque Beats LinkedList for Stack and Queue Use

LinkedList, also a valid Deque implementation, allocates a brand new node object with two pointers for every single element, scattered wherever the heap happens to have room. ArrayDeque instead stores its elements contiguously inside one array, which gives it far better **cache locality**, the CPU can pull several neighboring elements into cache together instead of chasing pointers across scattered memory.

ArrayDeque also skips the per-element allocation cost of a new Node object on every single add. Both implementations are nominally O(1) amortized for operations at the ends, but in practice ArrayDeque consistently runs faster for pure stack and queue workloads, which is exactly why the JDK documentation recommends it as the default.

![ArrayDeque keeps elements packed into one contiguous array, while LinkedList scatters separate node objects across the heap](images/arraydeque/1784286369354-823639528.png)

*Contiguous storage gives ArrayDeque stronger cache performance than LinkedList's scattered nodes.*

| Aspect | ArrayDeque | LinkedList |
|---|---|---|
| Memory layout | One contiguous array | Separate nodes linked by pointers |
| Cache performance | Strong, elements sit next to each other | Weaker, nodes scattered across the heap |
| Per-element overhead | None beyond the array slot | An extra Node object with two pointers |
| Null elements | Not allowed | Allowed |

> **Prefer ArrayDeque by Default**
>
> For stack shaped or queue shaped code, ArrayDeque is very often faster than both the legacy Stack class and LinkedList used as a Deque. Reach for LinkedList instead only when a genuine need for null elements or frequent insertion in the middle of the list, not just at the ends, is already present.

---

## 4. No Capacity Restrictions, and No Null Elements

Thanks to the doubling resize behavior from the previous section, ArrayDeque has no fixed capacity limit, it simply grows. This puts it firmly in the unbounded category the queue-interface topic described, offer() and add() essentially never fail on an ArrayDeque due to running out of room, unlike a genuinely bounded structure such as ArrayBlockingQueue.

The one hard restriction ArrayDeque does enforce is **null elements**. Every insertion method throws NullPointerException immediately if passed null. This is not an arbitrary rule, ArrayDeque uses a null array slot internally as the sentinel that marks empty space in its circular buffer; if a real null element were allowed, poll() could no longer tell an empty deque apart from one whose next element genuinely is null.

```java
import java.util.ArrayDeque;
import java.util.Deque;

Deque<String> deque = new ArrayDeque<>();
deque.offerFirst("value");

try {
    deque.offerFirst(null);   // throws NullPointerException immediately
} catch (NullPointerException e) {
    System.out.println("ArrayDeque rejects null elements");
}
```

> **LinkedList Allows One Null, ArrayDeque Does Not**
>
> LinkedList, used as a Deque, does not rely on null as an internal sentinel, so it happily stores a null element anywhere. This is a genuine behavioral difference between the two Deque implementations, worth checking for before swapping one in for the other in existing code.

---

## 5. Using ArrayDeque as a Stack

push() and pop() work exactly as the previous topic described, push() is addFirst(), pop() is removeFirst(), both touching only the head. With ArrayDeque as the concrete class, that LIFO behavior now runs against a fast, contiguous circular buffer instead of scattered linked nodes.

![ArrayDeque used as a Stack, push adds at the head and pop removes from the head](images/arraydeque/1784286370807-40347353.png)

*push and pop both operate on the head, producing LIFO order backed by a circular buffer.*

```java
import java.util.ArrayDeque;
import java.util.Deque;

Deque<String> browserBack = new ArrayDeque<>();
browserBack.push("home.html");
browserBack.push("products.html");
browserBack.push("checkout.html");

System.out.println(browserBack.pop());   // checkout.html, most recently visited page first
```

---

## 6. Using ArrayDeque as a Queue

offer() and poll() also work exactly as the previous two topics described, offer() is offerLast(), poll() is pollFirst(), tail for insertion, head for removal. The same ArrayDeque class delivers this FIFO behavior just as directly as it delivered LIFO behavior in the previous section, only the choice of which methods get called changes.

![ArrayDeque used as a Queue, offer adds at the tail and poll removes from the head](images/arraydeque/1784286372317-307232450.png)

*offer and poll operate on opposite ends, producing FIFO order on the same circular buffer.*

```java
import java.util.ArrayDeque;
import java.util.Deque;

Deque<String> supportTickets = new ArrayDeque<>();
supportTickets.offer("Ticket 101");
supportTickets.offer("Ticket 102");
supportTickets.offer("Ticket 103");

System.out.println(supportTickets.poll());   // Ticket 101, oldest ticket handled first
```

---

## 7. A Real Example: One Class, Two Behaviors

A text editor is a natural place to need both disciplines at once. Undo needs LIFO, the most recent edit is always the first one reversed. Autosave needs FIFO, edits should be written to disk in the exact order they happened. One class, ArrayDeque, cleanly covers both, driven by a different pair of methods for each job.

| Style | Insert | Remove |
|---|---|---|
| Stack (LIFO) | push, which is addFirst | pop, which is removeFirst |
| Queue (FIFO) | offer, which is offerLast | poll, which is pollFirst |

```java
import java.util.ArrayDeque;
import java.util.Deque;

public class TextEditor {
    private final Deque<String> undoHistory = new ArrayDeque<>();   // used as a Stack
    private final Deque<String> saveQueue = new ArrayDeque<>();     // used as a Queue

    void type(String action) {
        undoHistory.push(action);
        saveQueue.offer(action);
    }

    void undo() {
        if (!undoHistory.isEmpty()) {
            System.out.println("Undoing: " + undoHistory.pop());
        }
    }

    void autosaveNext() {
        if (!saveQueue.isEmpty()) {
            System.out.println("Saving: " + saveQueue.poll());
        }
    }

    public static void main(String[] args) {
        TextEditor editor = new TextEditor();
        editor.type("Typed hello");
        editor.type("Typed world");
        editor.type("Deleted a word");

        editor.undo();          // Undoing: Deleted a word, most recent action first
        editor.autosaveNext();  // Saving: Typed hello, oldest unsaved action first
    }
}
```

![The same ArrayDeque class used twice inside one program, once as an undo stack driven by push and pop, once as an autosave queue driven by offer and poll](images/arraydeque/1784286373834-115101260.png)

*One class, two completely different access patterns, chosen entirely by which methods get called.*

---

## 8. Key Takeaways

- **ArrayDeque** is the concrete, resizable array implementation of Deque, playing the same role for Deque that ArrayList plays for List.
- It is backed by a **circular buffer**, a resizable array with independently tracked head and tail indices that can wrap around, so operations at either end never require shifting elements.
- Contiguous array storage gives ArrayDeque stronger cache locality than LinkedList's scattered nodes, which is why it consistently outperforms LinkedList for pure stack and queue shaped workloads.
- ArrayDeque has no fixed capacity limit, it grows by doubling, but it does enforce one hard restriction, null elements are rejected with a NullPointerException.
- push() and pop() drive LIFO stack behavior at the head; offer() and poll() drive FIFO queue behavior between the tail and the head, both on the exact same class.
- The JDK recommends ArrayDeque as the default choice over both the legacy Stack class and LinkedList used as a Deque, for essentially all stack and queue shaped code written today.
