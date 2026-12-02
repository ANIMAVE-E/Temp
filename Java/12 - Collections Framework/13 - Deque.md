# Deque

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/deque

Every implementation covered so far in this batch, plain Queue, and PriorityQueue, commits to one end for insertion and one end for removal. **Deque**, pronounced deck, short for double ended queue, refuses to commit to either. It extends Queue and adds a symmetric set of operations at both ends, letting the exact same object behave as a Queue in one part of a program and a Stack in another.

This topic covers the eight core methods Deque adds, how those methods let a single Deque act as a Queue or as a Stack, and why the JDK's own documentation now recommends Deque over the legacy Stack class covered a few topics back in this module's List family. It closes with a real example that genuinely needs both ends at once, a palindrome check.

---

## 1. What Is a Deque

**Deque** extends the Queue interface from the first topic in this batch, which itself extends Collection, so every Deque already is a Queue, inheriting offer(), poll(), and peek() along with everything Collection defines. What Deque adds on top is a full mirrored set of operations, the same insert, remove, and examine trio, now available at the **head** and the **tail** independently.

Deque is only an interface, exactly like Queue, so it still needs a concrete class to instantiate. **ArrayDeque**, the final topic in this batch, is that recommended concrete class, and it backs every example in this topic; the details of how ArrayDeque itself works are saved for that next topic.

![Collection interface extended by Queue interface, extended by Deque interface, implemented by ArrayDeque](images/deque/1784286235117-560350342.png)

*Deque extends Queue, which extends Collection, and ArrayDeque implements Deque.*

```java
import java.util.ArrayDeque;
import java.util.Deque;

Deque<Integer> numbers = new ArrayDeque<>();
numbers.addFirst(20);
numbers.addLast(30);
numbers.addFirst(10);

System.out.println(numbers);   // [10, 20, 30], addFirst and addLast build from opposite ends
```

---

## 2. The Eight Core Methods, Doubled at Both Ends

The queue-interface topic covered a three-operation, two-behavior pattern, insert, remove, examine, each with a throwing version and a special value version. Deque applies that exact same pattern independently at the head and at the tail, which is where its full method list comes from, addFirst, offerFirst, removeFirst, pollFirst, getFirst, peekFirst on one end, and addLast, offerLast, removeLast, pollLast, getLast, peekLast on the other.

![A deque with addFirst and removeFirst operating on the head end, and addLast and removeLast operating on the tail end](images/deque/1784286233249-461380169.png)

*Every operation Deque adds targets one specific end, head or tail, explicitly.*

| Operation | First (Head) | Last (Tail) |
|---|---|---|
| Insert | addFirst(e) / offerFirst(e) | addLast(e) / offerLast(e) |
| Remove | removeFirst() / pollFirst() | removeLast() / pollLast() |
| Examine | getFirst() / peekFirst() | getLast() / peekLast() |

```java
import java.util.ArrayDeque;
import java.util.Deque;

Deque<String> letters = new ArrayDeque<>();
letters.addFirst("b");
letters.addLast("c");
letters.addFirst("a");
System.out.println(letters);        // [a, b, c]

System.out.println(letters.pollFirst());   // a, removes from the head
System.out.println(letters.pollLast());    // c, removes from the tail
```

> **The Throwing Versus Special Value Rule Still Applies**
>
> getFirst() and getLast() throw NoSuchElementException on an empty deque, exactly like Queue's element(). pollFirst() and pollLast() return null instead, exactly like poll(). Nothing about that rule changes, it now simply applies at two ends instead of one.

---

## 3. Deque as a Queue

Because Deque extends Queue, its inherited offer(), poll(), and peek() already work exactly as the first two topics in this batch described, offer() inserts at the tail, poll() removes from the head. Under the hood those three inherited methods are defined as offerLast(), pollFirst(), and peekFirst(), Deque's own two-ended vocabulary expressed through the older, one-ended interface.

![Deque used as a Queue, addLast or offer inserts at the tail, removeFirst or poll removes from the head](images/deque/1784286236776-117434252.png)

*Using only addLast and removeFirst, or their inherited offer and poll equivalents, gives ordinary FIFO behavior.*

```java
import java.util.ArrayDeque;
import java.util.Deque;

Deque<String> ticketLine = new ArrayDeque<>();
ticketLine.offer("Ann");     // same as offerLast
ticketLine.offer("Ben");
ticketLine.offer("Cid");

System.out.println(ticketLine.poll());   // Ann, same FIFO order as plain Queue
```

---

## 4. Deque as a Stack

Deque defines push(e) as exactly addFirst(e) and pop() as exactly removeFirst(), both operating only on the head, never the tail. That single-end discipline is what produces genuine **LIFO** order, the most recently pushed element is always the one sitting at the head, ready to be the next one popped.

![Deque used as a Stack, push which is addFirst inserts at the head, pop which is removeFirst removes from the head](images/deque/1784286238215-722596069.png)

*push and pop both act on the head only, which is exactly what produces LIFO order.*

```java
import java.util.ArrayDeque;
import java.util.Deque;

Deque<String> undoHistory = new ArrayDeque<>();
undoHistory.push("Typed hello");
undoHistory.push("Typed world");
undoHistory.push("Deleted a word");

System.out.println(undoHistory.pop());   // Deleted a word, most recent action undoes first
```

> **Do Not Mix push and offer on the Same Instance**
>
> push() and pop() work only at the head; offer() inserts at the tail. Calling both on the same Deque instance in the same piece of code mixes two mental models and produces order that looks wrong at a glance. Pick one, queue style or stack style, per Deque instance and stay consistent.

---

## 5. Why Deque Replaced the Legacy Stack Class

The Stack topic earlier in this module's List family already covered the details, Stack extends Vector and inherits its synchronized-method overhead along with a Vector-shaped indexing quirk. This topic will not repeat that history, only the conclusion, the JDK's own documentation recommends Deque as the modern LIFO structure instead of Stack.

A Deque backed by ArrayDeque carries none of Vector's baggage, no synchronized methods slowing down every single-threaded call, and no inherited List-shaped surface area that was never meant to model a stack in the first place. push(), pop(), and peek() give the identical three-method feel Stack offered, without the cost.

![The legacy Stack class extends Vector and inherits synchronized overhead, while the Deque interface backed by ArrayDeque carries no synchronization cost](images/deque/1784286239691-757003713.png)

*Deque delivers the same LIFO behavior Stack does, without the inherited Vector overhead.*

---

## 6. A Real Example: Checking a Palindrome From Both Ends

Most Deque examples only need one end at a time, a Queue example only ever touches the tail and head the way plain Queue always did, and a Stack example only ever touches the head. A **palindrome check**, testing whether text reads the same forward and backward, is a rare case that genuinely needs both ends of one Deque working together at once.

```java
import java.util.ArrayDeque;
import java.util.Deque;

public class PalindromeCheck {
    public static void main(String[] args) {
        System.out.println(isPalindrome("racecar"));   // true
        System.out.println(isPalindrome("hello"));      // false
    }

    static boolean isPalindrome(String text) {
        Deque<Character> chars = new ArrayDeque<>();
        for (char c : text.toCharArray()) {
            chars.addLast(c);
        }

        while (chars.size() > 1) {
            if (!chars.pollFirst().equals(chars.pollLast())) {
                return false;
            }
        }
        return true;
    }
}
```

![Characters are compared from both ends inward simultaneously using pollFirst and pollLast, converging toward the middle](images/deque/1784286241245-537683837.png)

*Comparing from both ends at once is a task only a genuinely double ended structure handles this directly.*

---

## 7. Key Takeaways

- **Deque**, short for double ended queue, extends Queue and adds a full mirrored set of insert, remove, and examine operations at both the head and the tail.
- Its inherited offer(), poll(), and peek() are defined as offerLast(), pollFirst(), and peekFirst(), which is exactly what lets a Deque behave as an ordinary FIFO Queue.
- push() is defined as addFirst() and pop() is defined as removeFirst(), both acting only on the head, which is exactly what produces LIFO Stack behavior.
- Mixing head-only methods like push and pop with tail-touching methods like offer on the same Deque instance produces confusing order; pick one model per instance.
- Deque is now the JDK's recommended replacement for the legacy Stack class, carrying none of Stack's inherited Vector synchronization overhead.
- A palindrome check, comparing characters from both ends inward at once, is a genuine use case that needs a truly double ended structure, not just a Queue or a Stack used alone.
