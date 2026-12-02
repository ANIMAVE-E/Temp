# Garbage Collection

*Java › Memory Management*

Source: https://algorithmxlr8.io/languages/java/module-18-memory-management/garbage-collection

How Java Works briefly touched garbage collection while covering a class's lifecycle inside the JVM, noting that a class becomes eligible for collection once nothing references it anymore.  
Heap Memory, just before this topic, covered where every object actually lives, split into a Young Generation and an Old Generation. This topic covers the actual rule the JVM uses to decide something is garbage in the first place, not just an unused class, but every ordinary object, and the classic algorithm most collectors build on to act on that rule.

---

## 1. What Garbage Collection Actually Does

**Garbage collection** is the JVM's automatic background process for reclaiming heap memory occupied by objects a running program can no longer possibly use, freeing the programmer from ever having to call something like free or delete by hand.  
It runs on its own schedule, decided by the JVM, not on a fixed timer and not because the programmer explicitly asked for it at any particular moment.

```java
System.gc(); // requests a garbage collection cycle, but the JVM is free to ignore the request
```

> **System.gc() Is a Suggestion, Not a Command**
>
> Calling System.gc() only asks the JVM to consider running a collection soon, it does not force one to happen immediately, and a well tuned production JVM usually decides for itself far better than an explicit call scattered through application code. Relying on it for correctness, rather than just as an occasional debugging aid, is a common and avoidable mistake.

---

## 2. GC Roots: Where Reachability Starts

Deciding what still counts as in use starts from a specific, well defined set of starting points the JVM calls **GC roots**, references the collector treats as definitely alive without needing any further proof.

![Local variables on thread stacks, static fields, and active Thread objects all serve as GC roots that everything else's reachability is measured from](images/garbage-collection/1784364759490-558807928.png)

*Every one of these is something the running program is obviously still using right now.*

- Local variables and method parameters currently sitting in any thread's stack frame, exactly the kind Stack Memory covered.
- Static fields belonging to any class the JVM currently has loaded.
- Active **Thread** objects themselves, since a running thread is obviously still in use.

---

## 3. Reachability Is the Rule, Not Reference Counting

An object is garbage under exactly one condition: no chain of references, starting at some GC root and following field references, array elements, or any other reference from object to object, ever reaches it.  
This is **reachability**, and it is fundamentally different from a simpler alternative scheme, **reference counting**, where every object simply carries a running count of how many references currently point to it and gets freed the instant that count reaches zero.

![Object A and Object B are reachable through a chain starting at a GC root, while Object X has nothing pointing to it from any root](images/garbage-collection/1784364761317-840888590.png)

*Object X is garbage the moment this picture is true, regardless of how many other unreachable objects might still reference it.*

---

## 4. A Real Example: An Object Becoming Unreachable

A concrete example makes reachability easy to see happen in real code.

```java
public class ReportBuilder {
    public static void main(String[] args) {
        StringBuilder report = new StringBuilder("Draft version");
        System.out.println(report);

        report = new StringBuilder("Final version"); // original object loses its only reference here
        System.out.println(report);

        // At this point the Draft version StringBuilder is unreachable,
        // nothing on any thread's stack or in any static field points to it.
    }
}
```

![The variable report is reassigned from the Draft version StringBuilder to a new Final version one, leaving the Draft object unreachable](images/garbage-collection/1784364763006-97856194.png)

*The Draft version object still exists in heap memory for a moment, it has simply lost its only path back to any GC root.*

> **Unreachable Is Not the Same as Already Collected**
>
> Becoming unreachable only makes an object eligible for collection, it does not get reclaimed the instant that happens. Object Lifecycle, next in this module, covers the full journey from creation through exactly this moment to whenever the collector actually gets around to reclaiming it.

---

## 5. Mark and Sweep: The Core Algorithm

Most collectors act on reachability using a two phase algorithm called **mark and sweep**.  
The mark phase starts at every GC root and follows every reference outward, labeling every object it reaches along the way as live. The sweep phase then walks the entire heap and reclaims the memory belonging to every object that was never marked.

![Mark phase follows references from GC roots and labels reachable objects live, sweep phase then reclaims everything left unmarked](images/garbage-collection/1784364764649-273388212.png)

*Unmarked after the mark phase is exactly the same thing as unreachable, which is exactly the same thing as garbage.*

| Phase | What Happens |
|---|---|
| Mark | Starting at every GC root, follow every outgoing reference and label each object reached along the way as live |
| Sweep | Scan the entire heap and reclaim the memory of every object that the mark phase never labeled live |

> **Sweeping Alone Can Fragment Memory**
>
> Reclaiming scattered unmarked objects leaves the remaining live objects spread across gaps of freed space rather than sitting together. Several real collectors add a compaction step after sweeping, moving surviving objects next to each other, so the freed space ends up as one large usable block instead of many small ones.

---

## 6. Why Not Just Count References

Reference counting sounds simpler, and it can reclaim an object the instant it becomes unreferenced, but it has one well known weakness: **reference cycles**.  
Two objects that reference each other, with nothing else in the program referencing either one, would keep each other's count above zero forever under naive reference counting, even though neither is actually reachable from anywhere real.

```java
class Node {
    Node partner;
}

public class CycleDemo {
    public static void main(String[] args) {
        Node a = new Node();
        Node b = new Node();
        a.partner = b;
        b.partner = a; // a and b now reference each other

        a = null;
        b = null; // neither local variable points to them anymore

        // a and b still reference each other, but nothing reachable from any
        // GC root points to either one, so both are correctly garbage.
    }
}
```

![Node a and Node b reference each other, but once the local variables pointing to them are set to null, reachability tracing still correctly identifies both as garbage](images/garbage-collection/1784364766270-770165515.png)

*A naive reference count on either node would never drop to zero, this exact case is why the JVM traces reachability instead of counting references.*

| Approach | How It Decides Something Is Garbage | Handles Reference Cycles |
|---|---|---|
| Reference counting | Track how many references point to an object, collect it once that count hits zero | No, two objects only referencing each other are never collected even if nothing else reaches them |
| Reachability tracing, used by the JVM | Trace outward from GC roots, anything never reached is garbage | Yes, an isolated cycle with no path back to any root is still correctly identified as garbage |

---

## 7. Minor GC and Major GC, Revisited

Heap Memory covered the Young and Old Generation split, and the minor and major garbage collection passes built around it.  
Mark and sweep, or a close variant of it, is the algorithm doing the actual work in both passes, a fast, frequent minor GC scanning just the small Young Generation, and a slower, rarer major or full GC eventually scanning the much larger Old Generation too.

> **Most Collections Pause the Application Briefly**
>
> A collector generally needs a consistent snapshot of what is reachable while it marks, so most garbage collection passes briefly pause every application thread, a stop-the-world pause, before resuming them once marking finishes. Minor GC pauses are typically small and unnoticeable; a major or full GC pause on a large Old Generation can be noticeable enough to matter for latency sensitive applications.

---

## 8. Modern Collectors: G1 and ZGC at a Glance

Everything so far describes the concept, mark and sweep tracing reachability from GC roots, that essentially every JVM garbage collector is built on.  
Exactly how that concept gets implemented has evolved a lot: modern JVMs default to **G1** (Garbage First), which divides the whole heap into many smaller regions and prioritizes collecting whichever regions hold the most garbage, and also offer **ZGC**, designed to keep pause times extremely low even on very large, multi gigabyte heaps.

![G1 divides the heap into many small regions and collects the most garbage first, ZGC targets very large heaps with extremely low pause times](images/garbage-collection/1784364767849-699098134.png)

*Choosing and tuning a specific collector for a workload is a deep topic on its own, worth knowing these names exist and roughly what each targets is enough here.*

| Collector | Core Idea | Best Suited For |
|---|---|---|
| Serial and Parallel GC, older and simpler | Treats the Young and Old Generation as large contiguous regions, collected in one pass each | Small heaps, or applications where pause time is not a major concern |
| G1, Garbage First, the modern default | Splits the heap into many small regions and collects the ones with the most garbage first | General purpose applications wanting balanced throughput and pause times |
| ZGC | Performs almost all of its marking work concurrently with the running application, keeping pauses extremely short | Very large heaps, or applications where long pauses are unacceptable |

---

## 9. Key Takeaways

- An object is garbage exactly when nothing reachable from any **GC root**, a local variable on some thread's stack, a static field, or an active thread, points to it anymore.
- This is **reachability**, not reference counting; reachability correctly identifies even a cycle of objects that only reference each other as garbage once nothing outside the cycle points into it.
- **Mark and sweep** is the core algorithm behind this: mark every object reachable from GC roots as live, then reclaim everything left unmarked.
- Becoming unreachable only makes an object eligible for collection, it does not mean it is reclaimed instantly, Object Lifecycle, next in this module, covers that full journey.
- Heap Memory's Young and Old Generation split maps directly onto a frequent, fast minor GC and a rare, heavier major or full GC.
- Modern JVMs default to **G1** and also offer **ZGC** for very large heaps, both still built on the same underlying reachability and mark and sweep concepts covered here.
