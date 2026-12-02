# Garbage Collectors

*Java › JVM Internals*

Source: https://algorithmxlr8.io/languages/java/module-22-jvm-internals/garbage-collectors

Garbage Collection, in Module 18, covered the algorithm every collector in this topic actually builds on: reachability from GC roots, and mark and sweep as the two phase process that acts on it. That topic closed with only a brief glance at G1 and ZGC.  
This topic is the real collector by collector comparison that brief glance deferred: Serial, Parallel, G1, and the newer concurrent collectors, ZGC and Shenandoah, compared on the two axes that actually decide which one fits a given application, throughput and pause time.

---

## 1. Stop-the-World: The Cost Every Collector Has to Manage

Garbage Collection's closing note already introduced the idea that most collection passes briefly pause every application thread, a **stop-the-world pause**, so the collector can work from a consistent view of what is reachable.  
Every collector in this topic makes a different tradeoff about how much of its total work happens during that pause versus how much it manages to do while the application keeps running. That single tradeoff is the lens this whole topic compares collectors through.

![Application threads run, then freeze completely for a stop-the-world pause, then resume once the collector finishes that phase of its work](images/garbage-collectors/1784369075268-563916268.png)

*Every collector covered in this topic still has some version of this pause, the difference is how much work happens inside it.*

> **Two Numbers That Actually Matter**
>
> Throughput is the fraction of total CPU time spent running your application instead of collecting garbage. Latency, here, is how long any single stop-the-world pause lasts. A collector that maximizes one of these often does so at some cost to the other.

---

## 2. Serial GC: Simple, Single Threaded, Fully Stop-the-World

Serial GC is the oldest and simplest collector HotSpot ships. A single thread does every part of the work, marking and sweeping, while every application thread stays completely paused for the entire cycle.

![One single GC thread performs the whole collection cycle while every application thread stays paused for its entire duration](images/garbage-collectors/1784369077584-359476124.png)

*Simplicity itself: no coordination overhead between GC threads, because there is only ever one.*

```bash
java -XX:+UseSerialGC OrderService
```

With only one thread doing the work, Serial GC's pauses scale directly with heap size, which makes it a poor fit for any application with a large heap. It remains genuinely useful for small heaps and constrained, single core environments, where the coordination overhead a multi threaded collector would add is not worth paying.

---

## 3. Parallel GC: Maximizing Throughput

Parallel GC keeps the same basic idea as Serial GC, a full stop-the-world pause for collection, but throws multiple GC threads at the work during that pause instead of just one. The pause is still a full stop of the application, it simply finishes faster and wastes less total CPU time overall.

![Several GC threads share the marking and sweeping work during the same kind of stop-the-world pause Serial GC uses alone](images/garbage-collectors/1784369079343-169448126.png)

*Same fundamental approach as Serial GC, just with more hands doing the work during each pause.*

```bash
java -XX:+UseParallelGC -XX:ParallelGCThreads=4 OrderService
```

> **The Historical Default**
>
> Parallel GC was HotSpot's default collector through Java 8. It is still an excellent choice today for any workload where total throughput matters far more than any individual pause length, an offline batch job or an overnight data processing pipeline being the clearest examples.

---

## 4. G1: Balancing Both, Region-Based Collection

Garbage Collection already described G1's core idea, splitting the heap into many small regions and prioritizing whichever ones hold the most garbage. What that topic did not cover is that G1 actually mixes concurrent work with several short, separate stop-the-world pauses, rather than one single long pause.

![G1 alternates a short Initial Mark pause, a longer Concurrent Mark phase running alongside the application, a short Remark pause, and an Evacuation pause that copies out surviving objects](images/garbage-collectors/1784369081127-786971777.png)

*Four distinct phases, only two of which are genuinely full stop-the-world pauses, and both of those are kept deliberately short.*

```bash
java -XX:+UseG1GC -XX:MaxGCPauseMillis=200 OrderService
```

> **G1 Has Been the Default Since Java 9**
>
> Since Java 9, G1 is what you get without specifying any collector flag at all. -XX:MaxGCPauseMillis sets a target, not a guarantee, G1 tries to schedule its work to hit that pause goal but can exceed it under heavy allocation pressure.

---

## 5. ZGC and Shenandoah: Concurrent, Sub-Millisecond Pauses

ZGC and Shenandoah both push the idea G1 started even further: nearly all of their work, including marking live objects and even relocating and compacting them, runs concurrently while application threads keep running, using techniques like colored pointers and load barriers to keep track of moved objects safely.  
The result is stop-the-world pauses measured in single digit milliseconds, largely independent of heap size, even on heaps measured in multiple terabytes.

![Marking and relocation both run concurrently with the application, leaving only tiny stop-the-world pauses for root scanning](images/garbage-collectors/1784369083051-41953314.png)

*Heap size barely affects pause time here, which is precisely the property extremely large heaps need.*

```bash
java -XX:+UseZGC OrderService
java -XX:+UseShenandoahGC OrderService
```

> **Latency Is Not Free**
>
> Keeping pauses this short costs extra CPU cycles, the barriers both collectors use to track concurrently moving objects add real overhead to ordinary application execution. Raw throughput on ZGC or Shenandoah is often lower than Parallel GC on the exact same workload, that tradeoff is the whole point.

---

## 6. The Real Comparison Table

Put side by side, the tradeoff each collector makes becomes easy to see in a single glance.

| Collector | Concurrency Model | Typical Pause | Throughput | Enable Flag |
|---|---|---|---|---|
| Serial | Fully stop-the-world, single threaded | Scales with heap size, can be long | Low, but zero coordination overhead | -XX:+UseSerialGC |
| Parallel | Fully stop-the-world, multi threaded | Shorter than Serial, still scales with heap size | Highest of the group | -XX:+UseParallelGC |
| G1 | Mostly concurrent, short bounded pauses | Aims for a configurable target, commonly under 200ms | Good, balanced | -XX:+UseG1GC |
| ZGC | Almost entirely concurrent | Sub-millisecond, largely independent of heap size | Lower than Parallel, higher CPU overhead | -XX:+UseZGC |
| Shenandoah | Almost entirely concurrent | Sub-millisecond, largely independent of heap size | Lower than Parallel, higher CPU overhead | -XX:+UseShenandoahGC |

---

## 7. Picking a Collector for Your Application

With the tradeoffs laid out, choosing a collector for a real application comes down to one honest question: does this workload actually have anyone waiting on an individual response, or does it only care about total work done.

![An offline batch job favors Parallel GC for raw throughput, a low latency service favors ZGC or Shenandoah, and a general purpose backend does well with G1, the balanced default](images/garbage-collectors/1784369084842-997776775.png)

*Three common workload shapes, three reasonable defaults, none of them wrong for the situation they fit.*

| Application Type | Recommended Collector | Why |
|---|---|---|
| Offline batch job or data pipeline | Parallel GC | Nobody is waiting on any single response, total throughput is the only number that matters |
| General purpose web backend | G1, the default | Balances throughput and pause time reasonably well without any manual tuning |
| Low latency service, trading, gaming, or a very large heap | ZGC or Shenandoah | A strict response time budget makes even occasional long pauses unacceptable, worth the extra CPU cost |

> **Do Not Reach for This on Day One**
>
> Most applications run perfectly well on whatever collector their JVM defaults to. Switching collectors is worth real investigation once you have actual evidence of a throughput or latency problem, not as a first instinct. JVM Tuning Basics, the final topic in this module, covers exactly how to tell whether that investigation is even worth doing.

---

## 8. Key Takeaways

- Every collector in this topic still builds on the reachability and mark and sweep algorithm Garbage Collection covered, they differ only in how much of that work happens during a stop-the-world pause versus concurrently.
- Serial GC is single threaded and fully stop-the-world, fine for small heaps; Parallel GC uses multiple threads for the same style of pause, maximizing raw throughput.
- G1, the default since Java 9, mixes short stop-the-world phases with a longer concurrent marking phase, aiming for a configurable pause target rather than the shortest possible pause.
- ZGC and Shenandoah push almost everything, including relocation, into concurrent work, achieving sub-millisecond pauses largely independent of heap size, at the cost of extra CPU overhead.
- Picking a collector comes down to one real question: does the workload have anyone waiting on an individual response, batch jobs favor Parallel GC, low latency services favor ZGC or Shenandoah, everything else does well on G1's default balance.
- JVM Tuning Basics, the last topic in this module, covers the practical flags and log reading skills needed to tell whether changing any of this is actually worth doing for a given application.
