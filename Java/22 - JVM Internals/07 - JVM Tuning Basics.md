# JVM Tuning Basics

*Java › JVM Internals*

Source: https://algorithmxlr8.io/languages/java/module-22-jvm-internals/jvm-tuning-basics

Garbage Collectors closed with a warning worth repeating here: most applications run perfectly well on default settings, and switching collectors is worth doing once you have real evidence of a problem, not as a first instinct.  
This closing topic is that evidence gathering skill made concrete: the handful of flags every backend developer should actually recognize, how to read a GC log line well enough to know if something is wrong, and a straight answer to when tuning is genuinely worth the time it costs.

---

## 1. Heap Sizing: -Xms and -Xmx

**-Xms** sets the heap's initial size when the JVM starts. **-Xmx** sets the maximum size the heap is ever allowed to grow to. Left at their defaults, the JVM starts small and grows the heap on demand as allocation pressure rises, up to that maximum.

![The heap starts at the size set by -Xms and can grow toward the ceiling set by -Xmx, and setting both flags equal skips that runtime growth entirely](images/jvm-tuning-basics/1784369393747-653073458.png)

*Growing the heap at runtime is itself a pause causing operation, which is exactly why production deployments often skip it.*

```bash
java -Xms2g -Xmx2g -XX:+UseG1GC OrderService
```

> **Setting -Xms and -Xmx Equal in Production**
>
> Resizing the heap at runtime is itself a stop-the-world operation. Many production deployments set -Xms and -Xmx to the exact same value specifically to avoid paying that resizing cost while real traffic is being served.

> **Containers Change the Default Story**
>
> Since Java 10, the JVM detects the memory limit of the container it is running inside and sizes its default heap as a fraction of that limit automatically, rather than looking at the host machine's total memory. Explicitly setting -Xmx is still common practice, since relying on that automatic fraction can leave less headroom than an application actually needs.

---

## 2. Choosing and Setting a Collector

Garbage Collectors covered the real tradeoffs behind Serial, Parallel, G1, and ZGC or Shenandoah in depth. In practice, selecting one is a single flag on the command line, and G1 already runs by default without needing one at all.

```bash
java -Xmx4g -XX:+UseG1GC OrderService
java -Xmx4g -XX:+UseZGC OrderService
```

| Flag | Purpose |
|---|---|
| -Xms | Initial heap size at JVM startup |
| -Xmx | Maximum heap size the JVM will grow to |
| -XX:+UseG1GC, -XX:+UseZGC, and similar | Selects a specific garbage collector, covered in full in Garbage Collectors |
| -Xlog:gc | Enables the modern unified GC logging output, covered next |

---

## 3. Modern GC Logging: -Xlog:gc

Older material, and a lot of it still online, points at **-XX:+PrintGCDetails** as the way to see what the collector is doing. Since Java 9, that entire logging path was replaced by a unified JVM logging framework, and the modern equivalent is **-Xlog:gc**.

![The old PrintGCDetails flag has been replaced by the unified logging framework introduced in Java 9, invoked through -Xlog:gc and optionally written straight to a file](images/jvm-tuning-basics/1784369395812-274254536.png)

*Same underlying information, one consistent logging system across the entire JVM instead of a pile of separate print flags.*

```bash
java -Xlog:gc*:file=gc.log:time,uptime,level,tags -jar OrderService.jar
```

> **One Logging System for Everything**
>
> -Xlog is not just for garbage collection. The same unified framework covers class loading, JIT compilation, and safepoints, all through one consistent tag based syntax, gc is simply the tag this topic cares about.

---

## 4. Reading a GC Log Line, Conceptually

A single line from a modern G1 GC log carries more useful information than it looks like at first glance.

```bash
[12.345s][info][gc] GC(42) Pause Young (Normal) (G1 Evacuation Pause) 512M->128M(1024M) 8.219ms
```

![A GC log line carries a timestamp, a cycle id, the cause and type of pause, heap occupancy before and after, and the pause duration itself](images/jvm-tuning-basics/1784369397613-330326522.png)

*Five pieces of information in one line, each one worth reading before assuming anything is wrong.*

| Field | Example | Meaning |
|---|---|---|
| Timestamp | 12.345s | Seconds since the JVM started, when this line was logged |
| GC id | GC(42) | A running cycle counter, this is the forty third collection cycle since startup, counting from zero |
| Cause and type | Pause Young (Normal) (G1 Evacuation Pause) | What triggered this cycle and which kind of pause it was |
| Heap before, heap after | 512M->128M | Live heap occupancy right before this pause versus right after it finished |
| Heap capacity | (1024M) | Total heap capacity available at the time of this collection |
| Pause duration | 8.219ms | How long this specific stop-the-world pause actually lasted |

---

## 5. Warning Signs Worth Tuning For

A handful of patterns across many log lines, not any single line on its own, are what actually justify spending time on tuning.

![Pause durations trending upward, heap occupancy staying high right after a full GC, and full GCs happening more often than expected are all worth real investigation](images/jvm-tuning-basics/1784369399332-298789903.png)

*Any one of these across a real trace is worth investigating, a single unusual line rarely is.*

| Symptom | Possible Meaning | What to Check Next |
|---|---|---|
| Pause durations trending upward over time | Growing heap pressure, or a collector mismatched to the workload | Whether live data size is genuinely growing, or whether a different collector fits better |
| Heap occupancy stays high right after a full GC | A real memory leak, not a temporary spike | Memory Leaks, Module 18, and whether some reference is being held longer than intended |
| Full GCs happening far more often than expected | Heap sized too small for the application's actual working set | Whether -Xmx genuinely reflects available memory, especially inside a container |

---

## 6. When Tuning Is Actually Worth Doing

The honest default answer is that most applications never need manual GC tuning beyond a reasonable -Xmx. Reaching for flags without a specific, measured problem to solve is premature optimization, spending real effort on a change with no evidence it will help.

![A sound tuning process measures first using real GC logs or monitoring data, forms one specific hypothesis, changes exactly one flag, and measures again before changing anything else](images/jvm-tuning-basics/1784369401132-773885950.png)

*Every step of this loop exists to stop a well meaning flag change from becoming a guess dressed up as an optimization.*

- An offline batch job that already finishes comfortably inside its time budget almost never needs tuning, no matter how its GC log looks.
- A production API missing its own latency budget, with GC logs showing genuinely long or frequent pauses, has real evidence worth acting on.
- A single flag change with no measurement before or after teaches you nothing, even if the application subjectively feels faster afterward.

> **Measure, Then Change One Thing**
>
> The pattern that actually works: capture GC logs or monitoring data first, form one specific, falsifiable hypothesis about what is wrong, change exactly one flag to test it, then measure again before touching anything else. Changing three flags at once makes it impossible to know which one, if any, actually helped.

---

## 7. Module Wrap-Up: JVM Internals Meets Memory Management

This closes Module 22, JVM Internals. Class Loading Process and Class Loader covered how a class actually gets found and loaded. JVM Architecture laid out the complete official picture, all four subsystems. Memory Areas went deep on the regions that picture is built from. Garbage Collectors and JIT Compiler covered the two halves of the Execution Engine that make all of it run. This topic closed with the practical flags and reading skills to act on any of it.

![Module 18's Memory Management, covering where every piece of data lives, and Module 22's JVM Internals, covering how the JVM loads, runs, and tunes all of it, together form the complete performance picture](images/jvm-tuning-basics/1784369402910-45507015.png)

*Where your data lives and how the JVM actually runs your code are really one story told from two different angles.*

Module 18, Memory Management, answered where every piece of data actually lives and how the JVM eventually lets go of it. Module 22, JVM Internals, answered how the JVM loads your code, what its own internal architecture looks like, and how it executes and reclaims memory fast enough to matter. Together, these two modules are the full story of how a Java program actually performs once it leaves your editor.

---

## 8. Key Takeaways

- -Xms sets the heap's starting size and -Xmx sets its ceiling; setting them equal in production avoids the cost of the JVM resizing the heap while serving real traffic.
- A specific collector is chosen with a single flag, like -XX:+UseG1GC or -XX:+UseZGC, the real tradeoffs behind each one were covered in Garbage Collectors.
- Modern GC logging uses the unified logging framework through -Xlog:gc, replacing the older -XX:+PrintGCDetails flag from before Java 9.
- A GC log line carries a timestamp, a cycle id, a cause and type, heap occupancy before and after, and a pause duration, each worth reading before assuming a problem exists.
- Tuning is worth doing once real evidence, rising pause times, heap that never drops after a full GC, or unexpectedly frequent full GCs, points at an actual problem, not as a first instinct with no measurement behind it.
- This wraps up Module 22, JVM Internals; together with Module 18's Memory Management, these two modules cover the complete picture of how a Java program actually performs in production.
