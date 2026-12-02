# Vector

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/vector

**Vector** is one of the oldest classes in all of java.util, and today it fills essentially the same role as ArrayList, an ordered, growable, index accessible List implementation backed by an array. What sets it apart is not its storage strategy but a single built-in trait every one of its methods carries: thread safety through synchronization.

This topic covers where Vector actually came from and why it predates the Collections Framework itself, how synchronizing every method makes individual calls safe across threads, the real performance cost that safety carries, an honest comparison against ArrayList, and the alternatives modern Java code reaches for instead when thread safety genuinely matters.

---

## 1. What Is Vector

Vector shipped in the very first release of Java, **Java 1.0**, back in 1996, years before the List interface, ArrayList, or the Collections Framework existed at all. Its original job was simply to be a growable array, the same role ArrayList would eventually fill once the framework arrived.

When the **Collections Framework** landed in Java 1.2, Vector was retrofitted to implement the brand new List interface rather than being replaced outright, so from the outside it behaves like just another List today: ordered, duplicates allowed, index accessible, and backed internally by a resizable array almost identically to ArrayList.

```java
import java.util.List;
import java.util.Vector;

List<String> names = new Vector<>();
names.add("Sam");
names.add("Max");
System.out.println(names);
```

![List is implemented by both ArrayList from Java 1.2 and Vector, an older class from Java 1.0 that was retrofitted to fit the interface](images/vector/1784276009265-300827431.png)

*Vector already appeared in the List topic's preview table; this topic covers what actually sets it apart.*

> **Vector Was the First List-Shaped Class**
>
> Before ArrayList existed, Vector was simply the way to store a growable, ordered sequence in Java. Its retrofit into the Collections Framework preserved decades of existing code without breaking it, which is exactly why it is still around today.

---

## 2. Every Method Is Synchronized

Vector's single defining trait is that virtually every one of its public methods, add, get, remove, size, is declared **synchronized**. That keyword means only one thread can be executing any synchronized method on a given Vector instance at a time; any other thread calling a method on that same instance simply waits its turn for the object's built-in lock.

```java
import java.util.Vector;

Vector<Integer> counters = new Vector<>();

Runnable addTask = () -> {
    for (int i = 0; i < 1000; i++) {
        counters.add(i);   // safe to call from multiple threads at once
    }
};

Thread t1 = new Thread(addTask);
Thread t2 = new Thread(addTask);
t1.start();
t2.start();
```

![A call to vector.add acquires the object's intrinsic lock before running and releases it afterward](images/vector/1784276011128-473587264.png)

*Every single Vector method call pays this acquire and release cost, whether or not another thread is actually competing for it.*

---

## 3. The Cost of Synchronization

Acquiring and releasing a lock is not free, even when nothing is actually contending for it. A single-threaded program that never shares its Vector with another thread at all still pays that same locking overhead on every add, get, and remove call, work that buys it absolutely nothing in that situation.

Under genuine contention, multiple threads actively competing for the same Vector's lock, the cost is worse: threads block and wait their turn, and that serialization can become a real bottleneck exactly in the high-throughput scenarios where performance matters most.

![A single thread with no competing thread still pays the lock acquire and release cost on every call, which is pure waste](images/vector/1784276012663-887344341.png)

*Synchronization overhead is paid unconditionally, whether a second thread ever shows up or not.*

> **Synchronized Methods Do Not Make Compound Operations Atomic**
>
> Wrapping every individual method in a lock does not protect a sequence of calls. Code such as checking contains(x) and then calling add(x) can still race between two threads, because another thread can insert x in the gap between the check and the add. A genuinely atomic compound operation requires an explicit synchronized block around the whole sequence, not just individually safe method calls.

---

## 4. Vector vs ArrayList

Since both classes implement List and store elements in a resizable array, the real difference between them comes down entirely to synchronization and its consequences.

| Aspect | Vector | ArrayList |
|---|---|---|
| Thread safety | Every method is synchronized | No built-in synchronization at all |
| Typical performance | Slower, pays locking overhead on every call | Faster, no locking overhead |
| Introduced | Java 1.0, retrofitted into the framework later | Java 1.2, designed for the framework from the start |
| Recommended today | Legacy code only | The default choice for ordinary code |

---

## 5. Better Alternatives Today

For ordinary single-threaded code, plain ArrayList remains the default recommendation carried through every topic in this List family so far. Vector's automatic synchronization is not a reason to reach for it when nothing in the program actually shares that list across threads.

When thread safety genuinely is required, two better paths exist. Collections.synchronizedList wraps an existing ArrayList (or any List) with the same one-thread-at-a-time behavior Vector has always had, but only applied when the caller actually asks for it, and on a collection type of their own choosing. Alternatively, java.util.concurrent offers collections designed for concurrency from the ground up, such as CopyOnWriteArrayList, which is optimized specifically for workloads with many reads and comparatively rare writes.

```java
import java.util.List;
import java.util.ArrayList;
import java.util.Collections;
import java.util.concurrent.CopyOnWriteArrayList;

// Option 1: wrap a plain ArrayList only when thread safety is actually needed.
List<String> synced = Collections.synchronizedList(new ArrayList<>());

// Option 2: built for concurrency, optimized for many reads and rare writes.
List<String> concurrentReads = new CopyOnWriteArrayList<>();
```

![A decision flow: no thread safety needed leads to ArrayList, occasional writes lead to Collections.synchronizedList, read heavy leads to CopyOnWriteArrayList](images/vector/1784276014093-629354028.png)

*Modern Java gives the developer the choice Vector never did: pay for thread safety only when it is genuinely needed.*

---

## 6. A Brief History Note

Vector, along with Hashtable and the Stack class covered in the next topic, dates all the way back to Java 1.0, two full years before the Collections Framework introduced the naming conventions used everywhere else in java.util. That gap is why Vector still carries older method names such as addElement and elementAt alongside their modern List equivalents add and get; removing the old names outright would have broken every program written before 1998.

```java
import java.util.Vector;

Vector<String> legacy = new Vector<>();
legacy.addElement("Sam");        // legacy method name from Java 1.0
legacy.add("Max");               // modern List method, added after the retrofit

System.out.println(legacy.elementAt(0));   // legacy accessor
System.out.println(legacy.get(1));          // modern List accessor, same result
```

![Java 1.0 introduces Vector as a growable array, Java 1.2 retrofits it into the new Collections Framework as a List, and today ArrayList is the default with Vector kept for legacy code](images/vector/1784276015462-129205631.png)

*Vector's odd mix of old and new method names is a direct fossil record of that two year gap.*

---

## 7. A Real Example: A Shared Connection Log

A log that multiple background threads append to at the same time is a genuinely fair use case for Vector's built-in safety: no explicit synchronized block is needed in the calling code, because add() is already safe to call from more than one thread.

```java
import java.util.Vector;

public class ConnectionLog {
    public static void main(String[] args) throws InterruptedException {
        Vector<String> log = new Vector<>();

        Runnable server1 = () -> log.add("server-1 connected");
        Runnable server2 = () -> log.add("server-2 connected");

        Thread t1 = new Thread(server1);
        Thread t2 = new Thread(server2);
        t1.start();
        t2.start();
        t1.join();
        t2.join();

        System.out.println(log);          // both entries present, never corrupted
        System.out.println(log.size());   // 2
    }
}
```

![Two threads both call add on the shared log, the Vector's lock lets only one in at a time, and the log ends up with both entries intact](images/vector/1784276016840-320559242.png)

*This is the narrow scenario Vector was actually built for: simple, safe appends from multiple threads with zero extra code.*

---

## 8. Key Takeaways

- **Vector** predates the Collections Framework, shipping in Java 1.0 as a growable array, and was retrofitted to implement List when Java 1.2 introduced the framework.
- Every public method on Vector is **synchronized**, so only one thread can execute a method on a given instance at a time, making individual calls safe by default.
- That synchronization is not free; it adds locking overhead even in single-threaded code and can become a real bottleneck under genuine contention.
- Synchronized methods still do not make multi-step, compound operations atomic; a check-then-act sequence can still race between threads.
- Modern Java prefers plain **ArrayList** by default, reaching for Collections.synchronizedList when occasional thread safety is needed, or CopyOnWriteArrayList and other java.util.concurrent collections for read heavy concurrent workloads.
- Vector is kept in the language mainly for backward compatibility with legacy code; new code rarely has a good reason to choose it today.
