# Garbage Collection

*C# › Memory Management*

Source: https://algorithmxlr8.io/languages/csharp/module-22-memory-management/csharp-garbage-collection

Garbage collection is how .NET frees heap memory for you. You create objects with `new` and never delete them yourself. The garbage collector finds objects that no code can reach any more and reclaims their memory.

![The GC starts at roots like locals and static fields and marks every object it can reach so reachable objects are kept and compacted while unreachable ones are freed](../images/csharp-garbage-collection/overview.png)

*The GC keeps reachable objects and frees the rest*

This lesson explains how the collector decides what to free and why it uses generations. You will watch an object move from generation 0 to generation 2 and see a weak reference let go of its target. You will also learn how memory leaks still happen in a garbage collected language.

---

## 1. The Problem GC Solves

Manual memory management is a major source of crashes and security bugs.

### 1.1 A story from Vidisha

> 💡 **Step by Step**
> 
> - Megha runs a wheat procurement centre in Vidisha that tracks thousands of farmer receipts a day.
> - An old C++ tool sometimes crashed because a receipt was freed while another screen still used it.
> - Gaurav rebuilt the tool in C# where the runtime frees objects only when nothing uses them.
> - The crashes stopped and later a memory leak from a static list was easy to find with a profiler.

### 1.2 What you no longer worry about

There is no delete call and no double free. Using an object after it is freed is impossible because an object is freed only when no reference to it exists. You still manage files and sockets yourself as the Dispose lesson shows.

> 💡 **Think of It Like This**
> 
> Think of a mandi yard where farmers leave sacks with name tags. A cleaner walks the yard each evening. Any sack still tied to a name on the register stays. Sacks with no name on the register are cleared away and the rest are pushed together to free space.
> 
> **The register is the set of roots. Sacks tied to it are reachable objects. Clearing untied sacks is collection. Pushing sacks together is compaction.**

---

## 2. How a Collection Works

A collection has three main steps.

1. Mark starts from roots such as locals and static fields and CPU registers and follows every reference.
2. Sweep treats every object that was not marked as garbage.
3. Compact slides the live objects together so new allocations are fast.
4. References are updated to the new addresses while your threads are paused.

Allocation in .NET is very cheap because the heap after compaction is one block. The runtime only bumps a pointer to give out new memory.

---

## 3. Generations

Short lived objects are the common case so the GC checks young objects most often.

![A new object starts in generation 0 which is collected often and moves to generation 1 then generation 2 if it survives while most objects die young](../images/csharp-garbage-collection/generations.png)

*Objects move up generations as they survive*

| Generation | Holds | Collected |
|---|---|---|
| Gen 0 | Brand new objects | Very often and very quickly |
| Gen 1 | Objects that survived one collection | Less often |
| Gen 2 | Long lived objects like caches | Rarely because it is costly |
| Large object heap or LOH | Arrays and objects of 85,000 bytes or more | With gen 2 |

A gen 0 collection scans only a small part of the heap. That keeps pauses short for most apps.

---

## 4. A Full Demo Program

This program watches an array move through generations and checks a weak reference. Run it with `dotnet run generations.cs` on .NET 10 or newer.

```csharp
using System.Runtime.CompilerServices;

byte[] ledger = new byte[1_000];
Console.WriteLine($"Max generation: {GC.MaxGeneration}");
Console.WriteLine($"New small array: gen {GC.GetGeneration(ledger)}");
GC.Collect();
Console.WriteLine($"After one collection: gen {GC.GetGeneration(ledger)}");
GC.Collect();
Console.WriteLine($"After two collections: gen {GC.GetGeneration(ledger)}");

byte[] scan = new byte[100_000];
Console.WriteLine($"New large array: gen {GC.GetGeneration(scan)}");

WeakReference<byte[]> weak = MakeTemporary();
GC.Collect();
Console.WriteLine($"Temporary still alive: {weak.TryGetTarget(out _)}");

GC.KeepAlive(ledger);
GC.KeepAlive(scan);

[MethodImpl(MethodImplOptions.NoInlining)]
static WeakReference<byte[]> MakeTemporary() => new(new byte[500]);
```

You will see this output.

```plaintext
Max generation: 2
New small array: gen 0
After one collection: gen 1
After two collections: gen 2
New large array: gen 2
Temporary still alive: False
```

1. The highest generation number in .NET is 2.
2. A fresh 1,000 byte array starts in gen 0.
3. Each forced collection promotes the surviving array one step until it reaches gen 2.
4. A 100,000 byte array goes straight to the LOH which reports gen 2.
5. MakeTemporary returns only a weak reference so after a collection the target is gone.
6. `GC.KeepAlive` keeps the two arrays reachable until that line.

Calling `GC.Collect` is for demos and tests. In real apps let the runtime decide when to collect.

Try these changes yourself.

- Change the large array to 80,000 bytes and predict its generation.
- Store the temporary array in a static field and check the weak reference again.
- Print `GC.CollectionCount(0)` before and after the collections.

---

## 5. Leaks in a Managed World

The GC frees only unreachable objects. Anything still referenced stays forever.

![A static list or static event still references old screen or request objects so the GC sees them as reachable and memory keeps growing](../images/csharp-garbage-collection/leak.png)

*A forgotten reference keeps objects alive*

- Static collections that only grow.
- Event handlers that are never unsubscribed.
- Caches with no size limit or expiry.
- Timers that hold a reference to their owner.

---

## 6. Common Mistakes

Most GC trouble comes from fighting it or ignoring it.

- Calling GC.Collect in production code to fix slowness.
- Assuming the GC also closes files and database connections.
- Creating many big arrays that land in the LOH.
- Keeping objects in static lists long after they are needed.
- Using finalizers for cleanup that belongs in Dispose.

> **Golden Rule**
> 
> Let the GC manage memory and remove references you no longer need. Release files and connections yourself with Dispose.

---

## 7. Interview Questions

GC questions appear in most senior .NET interviews.

| Question | Short answer |
|---|---|
| How does the GC decide what to free? | It frees objects not reachable from any root |
| Why generations? | Young objects usually die first so scanning gen 0 often is cheap |
| What is the large object heap? | Where objects of 85,000 bytes or more are placed |
| Can a .NET app leak memory? | Yes when references stay in statics or events |
| Should you call GC.Collect? | Almost never outside tests and diagnostics |

---

## 8. Quick Revision

Remember these points.

- The GC frees heap objects that no root can reach.
- Collections mark and sweep and then compact the heap.
- Objects move from gen 0 to gen 1 to gen 2 as they survive.
- Very big objects go to the LOH and are collected with gen 2.
- Leaks come from references that are never removed.

The next lesson **Boxing and Unboxing** shows a hidden way value types end up on the heap.

