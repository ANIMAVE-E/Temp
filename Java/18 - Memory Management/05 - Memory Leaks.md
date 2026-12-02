# Memory Leaks

*Java › Memory Management*

Source: https://algorithmxlr8.io/languages/java/module-18-memory-management/memory-leaks

Object Lifecycle traced a single object from creation to its eventual collection, contingent entirely on it becoming unreachable.  
A **memory leak** is what happens when that never actually occurs, an object the program is truly finished with keeps a live reference chain reaching it anyway, so the collector, correctly following its own rules, never reclaims it.

---

## 1. A Leak in a Garbage Collected Language, How Is That Possible

It is tempting to assume a garbage collected language simply cannot leak memory the way a language without automatic collection can, by forgetting to call free(). Java genuinely cannot leak in that specific sense, every single byte the collector is allowed to reclaim, it eventually does reclaim.  
Java leaks in a different, subtler way instead: the program itself keeps a reference alive to something it should have let go of, and the bug moves from where to free memory, to when to stop referencing it.

> **Not the Same as a Native or Off-Heap Leak**
>
> Java programs can also leak native, off-heap memory, for example through direct ByteBuffers or JNI code holding onto external resources the garbage collector never manages at all. That is a real but different problem, this topic is specifically about ordinary heap objects that stay reachable longer than they should.

---

## 2. The Core Idea: Reachable but No Longer Needed

Garbage Collection's reachability rule is a purely mechanical test: does any chain of references from a GC root reach this object. It has no concept of whether the program's author still actually intends to use that object.  
A memory leak in Java is any object that is reachable, and therefore alive from the collector's point of view, despite being logically finished with, from the program's actual point of view.

![An object nothing needs anymore is either still reachable, a memory leak, or no longer reachable, true garbage that gets reclaimed automatically](images/memory-leaks/1784365135184-761757452.png)

*Both branches start from the exact same situation, only reachability decides which path the object actually takes.*

| Question | True Garbage | Memory Leak |
|---|---|---|
| Reachable from a GC root | No | Yes |
| Does the collector reclaim it | Yes, automatically | No, it correctly refuses to |
| Who has to fix it | Nobody, this is normal | The programmer, by removing the unnecessary reference |

---

## 3. A Real Example: A Static List That Only Grows

A classic, real version of this bug starts with a static field holding a collection used as a cache or a log.  
Because the field is static, it belongs to the class itself, which the JVM keeps loaded, and therefore reachable from a GC root, for essentially the entire life of the application. Every single item ever added to that collection stays reachable, and therefore alive, right along with it.

```java
import java.util.ArrayList;
import java.util.List;

public class RequestLogger {
    private static final List<String> requestLog = new ArrayList<>();

    public static void logRequest(String requestId) {
        requestLog.add(requestId); // added on every single request, never removed
    }
}
```

![The static requestLog field is itself a GC root, keeping every request id ever added reachable forever](images/memory-leaks/1784365137144-407607178.png)

*Nothing about this code is wrong syntactically, it compiles and runs fine, it simply never lets go of anything.*

---

## 4. Recognizing the Symptoms: Growing Heap Usage and OutOfMemoryError

A healthy Java application's heap usage follows a predictable sawtooth pattern: it climbs as the program allocates objects, then drops sharply once a garbage collection pass reclaims whatever became unreachable, settling back to roughly the same floor each time.  
A leaking application shows a subtly different shape, the same climbs and drops still happen, but the floor itself creeps upward a little after every single collection, because some objects that should have been reclaimed never actually were. Given enough time, that floor eventually meets the ceiling, and the JVM throws OutOfMemoryError.

![A healthy heap usage pattern returns to the same floor after each GC, a leaking one has a floor that keeps rising until it hits OutOfMemoryError](images/memory-leaks/1784365138734-646028406.png)

*This rising floor, not any single spike, is the real signature to watch for when suspecting a leak.*

> **Leaked Objects Compound the Problem by Aging Into the Old Generation**
>
> Heap Memory covered how an object surviving enough minor GC cycles gets promoted into the Old Generation. A leaking object, by definition, never dies, so it always survives, always gets promoted, and ends up making every subsequent major or full GC scan through more and more genuinely useless memory.

---

## 5. Common Culprits Beyond Static Collections

A growing static collection is only one common shape this bug takes. An opened resource, an InputStream, a database Connection, or a Socket, left unclosed can leak too, even if the Java object wrapping it eventually gets collected, the underlying native or operating system resource it held was never released the deterministic way try-with-resources guarantees, covered in Object Lifecycle.  
A listener or callback registered with some long lived publisher and never unregistered is another frequent shape, the publisher's internal list keeps referencing it, and everything that listener in turn references, for as long as the publisher itself lives, often the entire application.

![A long lived publisher's internal listener list keeps a registered listener, and everything it references, alive indefinitely once it is forgotten and never unregistered](images/memory-leaks/1784365140296-294347945.png)

*The publisher was never the bug, forgetting to ever call its unregister method was.*

| Leak Pattern | Why It Keeps Objects Alive | Typical Fix |
|---|---|---|
| A static collection used as a cache or log that only grows | The static field is itself a GC root, so anything the collection holds stays reachable for the whole application | Bound its size, expire old entries, or use a proper cache library |
| An opened resource, stream, connection, or socket, never closed | The underlying native or operating system resource stays held even after the Java object itself is eventually collected | try-with-resources and AutoCloseable, covered in Object Lifecycle |
| A listener or callback registered but never unregistered | The long lived publisher's internal list keeps referencing it, and everything it in turn references | Explicitly unregister listeners once they are no longer needed |

> **ThreadLocal Is Another Classic Culprit**
>
> A ThreadLocal variable that is set but never removed on a thread belonging to a long lived thread pool, covered back in Module 17's Thread Pool, keeps whatever it holds alive for as long as that pooled thread exists, which in practice can mean the entire lifetime of the application.

---

## 6. Fixing the Example

Fixing RequestLogger does not require abandoning the idea of keeping recent request activity in memory, only bounding it.  
Capping the collection at a fixed size and evicting the oldest entry once that cap is passed keeps memory usage flat no matter how long the application runs, or how many requests it has handled in total.

```java
import java.util.ArrayDeque;
import java.util.Deque;

public class RequestLogger {
    private static final int MAX_ENTRIES = 1000;
    private static final Deque<String> requestLog = new ArrayDeque<>();

    public static synchronized void logRequest(String requestId) {
        requestLog.addLast(requestId);
        if (requestLog.size() > MAX_ENTRIES) {
            requestLog.removeFirst(); // oldest entry is dropped, bounding the leak
        }
    }
}
```

![The fixed requestLog is capped at 1000 entries, adding a new one at one end drops the oldest one from the other end](images/memory-leaks/1784365141911-739965001.png)

*Heap usage for this field now has a fixed upper bound no matter how many requests the application has ever handled.*

> **Concurrent Access Needs the Same Coordination as Ever**
>
> Multiple threads calling logRequest at the same time need coordination, exactly the problem Module 17's Synchronization and Concurrent Collections topics covered. The synchronized keyword above is one valid fix, a ConcurrentLinkedDeque could replace it without needing the synchronized keyword at all.

---

## 7. Tools and Techniques for Spotting Leaks

Spotting a leak in a running application usually starts with a **heap dump**, a full snapshot of every live object and the reference chain keeping each one alive, and a **profiler** that can show heap usage climbing over time and which object types are accumulating.  
Actually diagnosing and tuning a specific leak with these tools in depth is a large enough subject on its own, this topic's goal is simply recognizing that the symptoms above are worth investigating with one.

```bash
java -XX:+HeapDumpOnOutOfMemoryError -XX:HeapDumpPath=./heap-dumps MyApp
```

![A heap dump captures every live object and its reference chain, a profiler then helps identify which one is unexpectedly still reachable](images/memory-leaks/1784365143518-545152007.png)

*Both tools point at the same reachability chains this whole topic has been describing, just made visible.*

| Tool | What It Shows |
|---|---|
| Heap dump, for example via -XX:+HeapDumpOnOutOfMemoryError | A full snapshot of every live object on the heap and the reference chain keeping each one alive |
| Profiler, for example VisualVM or Java Flight Recorder | Live heap usage over time, and which object types are accumulating |

---

## 8. Key Takeaways

- A **memory leak** in Java is an object that stays reachable, and therefore alive, even though the program has actually finished needing it, the collector correctly leaves it alone because reachability is the only rule it checks.
- A static collection used as an unbounded cache or log is a classic real example, the static field is itself a GC root, so it keeps every item ever added reachable for the entire life of the application.
- The telltale symptom is heap usage whose floor keeps rising after every garbage collection pass, instead of returning to roughly the same level each time, eventually ending in OutOfMemoryError.
- Unclosed resources and listeners or callbacks never unregistered are two more common culprits, both are really the same underlying mistake, a reference that should have been released was not.
- Fixing a leak like this usually means bounding growth, evicting old entries, or explicitly releasing a reference exactly once the program is truly finished with it.
- Heap dumps and profilers are the standard tools for confirming a suspected leak and finding exactly which reference chain is keeping the unwanted object alive.
