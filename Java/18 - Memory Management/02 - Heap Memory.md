# Heap Memory

*Java › Memory Management*

Source: https://algorithmxlr8.io/languages/java/module-18-memory-management/heap-memory

Stack Memory covered a thread's own private stack, holding local variables and stack frames that get torn down automatically the instant each method returns.  
Almost everything else in a running Java program, every object created with new, and every instance variable inside those objects, lives in an entirely different region: the **heap**.

The heap is exactly what Object Lifecycle and Memory Leaks, later in this module, will both keep pointing back to, and it is exactly what Garbage Collection, right after this topic, exists to clean up.

---

## 1. What Lives on the Heap

Every time new creates an object, whether it is a String, an ArrayList, or a custom class like Product, the JVM carves out space for that object on the **heap** and hands back a reference to it.  
That object's **instance variables**, the fields declared directly on the class rather than inside a method, live inside the object itself, on the heap, for as long as the object exists.

![A new Product object is allocated on the heap while a reference to it is stored in the calling stack frame](images/heap-memory/1784364555311-463038611.png)

*The object and its fields live on the heap, only the reference to it sits in the stack frame that created it.*

```java
public class Product {
    private String name;   // instance variable, lives inside this object on the heap
    private double price;  // also on the heap, even though double is a primitive

    public Product(String name, double price) {
        this.name = name;
        this.price = price;
    }
}
```

> **An Instance Variable Is Different From a Local Variable**
>
> Stack Memory's rule that a primitive value sits directly inside the stack frame only applies to local variables. An instance variable like price above, even though double is a primitive type, lives inside the object on the heap, because it belongs to the object, not to any single method call.

---

## 2. The Heap Is Shared Across Every Thread

Stack Memory's fourth section showed that every thread gets its own private stack. The heap is the exact opposite: there is only **one heap per JVM process**, and every thread in that process reads from and writes to the very same heap.  
If two threads both hold a reference to the same object, they are looking at the identical piece of memory, not separate copies of it.

![Three threads each hold a reference into the one shared heap, all pointing at the same object](images/heap-memory/1784364557205-668393806.png)

*This sharing is exactly why Module 17's Synchronization and volatile topics were needed in the first place, unsynchronized access to shared heap state is where race conditions come from.*

> **Sharing Is a Feature and a Hazard at Once**
>
> A shared heap is what lets threads cooperate, passing results to each other without copying data manually. It is also exactly why Module 17 spent so much time on synchronized, volatile, and the concurrent collections family, coordinating access to that shared heap safely is a real and recurring problem.

---

## 3. A Real Example: Objects Piling Up on the Heap

A short loop makes the heap's behavior concrete: each iteration below allocates a brand new Order object, and every single one of those allocations lands on the heap, not the stack.

```java
import java.util.ArrayList;
import java.util.List;

public class OrderProcessor {
    public static void main(String[] args) {
        List<Order> orders = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            orders.add(new Order(i)); // each new Order lands on the heap
        }
        System.out.println("Created " + orders.size() + " orders");
    }
}

class Order {
    private final int id;

    Order(int id) {
        this.id = id;
    }
}
```

While this program runs, all 1000 Order objects sit on the heap, kept alive only because the orders list still references each one.  
The moment main returns and that list itself becomes unreachable, every single Order it held becomes eligible for collection too, exactly the reachability idea Garbage Collection covers next.

---

## 4. Why Size Matters: -Xms and -Xmx

Unlike a thread's stack, which Stack Memory covered as a small, mostly fixed allocation, the heap is sized very differently: the JVM starts it at an **initial size** and lets it grow, up to a configurable **maximum size**, as the program allocates more objects.  
Two flags control those two numbers directly when starting the JVM.

![The heap starts at the size set by Xms, grows as objects are allocated, and stops at the ceiling set by Xmx](images/heap-memory/1784364558763-299918838.png)

*Trying to allocate an object once the heap is already full at its Xmx ceiling is one of the ways a Java program throws OutOfMemoryError.*

```bash
# Start the heap at 256 MB, allow it to grow up to 1 GB as needed
java -Xms256m -Xmx1g OrderProcessor
```

> **A Common Production Tuning Move**
>
> Setting Xms equal to Xmx is a widely used production practice: the heap is allocated at its full size from the very start, so the JVM never spends time resizing it while the application is running, trading a larger up front memory reservation for steadier, more predictable performance.

---

## 5. The Generational Hypothesis: Most Objects Die Young

Across almost every real Java program ever measured, the overwhelming majority of objects become garbage within milliseconds of being created. Loop counters boxed into wrapper objects, temporary Strings built during concatenation, and short lived objects like the Order instances above are typical examples.  
Only a small fraction of objects stick around for a long time, things like a cache, a connection pool, or a singleton service meant to live for the whole life of the application.

This observation has a name, the **generational hypothesis**, and the JVM's heap layout is built directly around exploiting it rather than treating every object as equally likely to survive.

---

## 6. Young Generation: Eden and the Survivor Spaces

The heap sets aside a region called the **Young Generation** specifically for brand new objects. It is further split into an **Eden** space, where nearly every object is allocated first, and two smaller **Survivor** spaces used to hold whatever briefly outlives Eden.

![A new object is allocated in Eden, a minor garbage collection reclaims most of Eden, and a few survivors are copied into a Survivor space](images/heap-memory/1784364560358-382202092.png)

*Because most objects in Eden are already garbage by the time this runs, a minor GC pass is typically fast, cheap, and frequent.*

| Young Generation Region | What It Holds |
|---|---|
| Eden | Almost every new object, allocated here first |
| Survivor space (S0 and S1, used alternately) | Objects that survived at least one minor garbage collection, copied back and forth between the two on each subsequent pass |

---

## 7. Old Generation: Objects That Survive

An object that keeps surviving minor garbage collection pass after pass, bouncing between the Survivor spaces, eventually crosses a threshold the JVM tracks internally, and gets **promoted** into the **Old Generation**.  
The Old Generation is much larger than the Young Generation and is collected far less often, using a heavier pass usually called a major or full garbage collection.

![An object survives several minor garbage collections in the Survivor spaces, crosses the tenuring threshold, and is promoted into the Old Generation](images/heap-memory/1784364561903-242516646.png)

*Promotion exists specifically because copying a long lived object back and forth between Survivor spaces on every single minor GC would waste effort on an object that is not actually going to die soon.*

| GC Pass | Region Collected | Typical Frequency and Cost |
|---|---|---|
| Minor GC | Young Generation only, Eden and the Survivor spaces | Frequent and fast, most objects there die and are reclaimed in a single pass |
| Major or full GC | Old Generation, sometimes the entire heap | Rare but comparatively expensive, only needed once enough objects have been promoted |

> **This Split Is Exactly Why Garbage Collection Can Be Fast**
>
> Garbage Collection, right after this topic, covers how the JVM actually decides an object is collectible, using reachability rather than reference counting. The Young and Old Generation split covered here is the structural reason that decision can usually be made quickly, most work happens in the small, fast Young Generation, and the large Old Generation is disturbed only rarely.

---

## 8. Putting the Whole Heap Together

Zoomed out, the heap is one region per JVM process, bounded overall by **Xmx**, made up of the Young Generation, Eden plus its two Survivor spaces, and the Old Generation that receives whatever the Young Generation could not reclaim quickly enough.  
Contrasted against Stack Memory, the difference in almost every dimension is deliberate, not incidental.

![The whole heap bounded by Xmx, made up of the Young Generation and the Old Generation](images/heap-memory/1784364563490-699206224.png)

*Every object, and every instance variable inside it, lives somewhere in this one shared picture, no matter which thread created it.*

| Stack | Heap |
|---|---|
| One private stack per thread | One shared heap for the whole JVM process |
| Holds local variables, primitives, and stack frames | Holds objects and their instance variables |
| Fixed size per thread, set by -Xss | Grows between -Xms and -Xmx as needed |
| Freed automatically the instant a method returns | Freed only later, by the garbage collector, once an object becomes unreachable |

---

## 9. Key Takeaways

- Every object created with new, and every **instance variable** inside it, lives on the **heap**, not the stack, even when that instance variable is a primitive type.
- There is exactly one heap per JVM process, shared by every thread, unlike the private, per-thread stack covered in Stack Memory.
- **-Xms** sets the heap's starting size and **-Xmx** sets its maximum, allocating past that maximum is one path to OutOfMemoryError.
- The **generational hypothesis**, the observation that most objects die young, is why the heap is split into a Young Generation and an Old Generation instead of being managed as one flat region.
- The **Young Generation**, Eden plus two Survivor spaces, absorbs almost all allocation and is collected frequently and cheaply; objects that keep surviving get promoted into the much larger, rarely collected **Old Generation**.
- This generational split is the structural reason Garbage Collection, next in this module, can decide what to reclaim quickly instead of scanning the entire heap every time.
