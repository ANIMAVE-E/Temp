# Concurrent Collections

*C# › Collections*

Source: https://algorithmxlr8.io/languages/csharp/module-15-collections/csharp-concurrent-collections

Concurrent collections live in `System.Collections.Concurrent` and can be used by many threads at the same time without your own locks. A normal Dictionary or List can lose data or even break its internal structure when two threads change it together. The concurrent versions handle that safely and quickly.

![Three threads add bolt and nut counts into a ConcurrentDictionary which handles locking so the totals come out correct](../images/csharp-concurrent-collections/overview.png)

*Many threads writing into one concurrent collection*

This lesson shows why normal collections fail under threads and which concurrent type to use. You will use atomic methods like AddOrUpdate and GetOrAdd and see where their guarantees stop.

---

## 1. The Problem Concurrent Collections Solve

Normal collections assume only one thread changes them at a time.

### 1.1 A story from Phagwara

> 💡 **Step by Step**
> 
> - Manpreet owns a fastener factory in Phagwara that packs bolts and nuts and washers.
> - Her counting app used several threads to read barcode scans into one Dictionary of totals.
> - At the end of each shift the totals were a few hundred short and once the app crashed with a strange internal error.
> - Her developer Jaswinder switched to a ConcurrentDictionary with AddOrUpdate and the counts became exact.

### 1.2 One register and many cashiers

> 💡 **Think of It Like This**
> 
> Think of a busy sweet shop with four cashiers writing sales into one paper register. If two write on the same line at once one entry gets lost. A good shop gives the register a system where each cashier writes in turn without much waiting.
> 
> **The cashiers are threads. The paper register is a normal collection. The orderly system is a concurrent collection that coordinates writes for you.**

---

## 2. The Main Types

Pick the concurrent type that matches the shape of your data.

| Type | Use it for | Key members |
|---|---|---|
| ConcurrentDictionary | Shared lookups and counters | TryAdd and AddOrUpdate and GetOrAdd |
| ConcurrentQueue | First in first out work items | Enqueue and TryDequeue |
| ConcurrentStack | Last in first out items | Push and TryPop |
| ConcurrentBag | Unordered items where order does not matter | Add and TryTake |
| BlockingCollection | Producer and consumer pipelines that wait for items | Add and Take |

### 2.1 Atomic helper methods

Checking and then changing in two steps is a race even with a concurrent collection. Use the single call versions instead.

```csharp
counts.AddOrUpdate("bolt", 1, (_, old) => old + 1);
var name = cache.GetOrAdd(7, id => $"part {id}");
if (orders.TryDequeue(out var next)) Console.WriteLine(next);
```

### 2.2 Limits to know

The delegate passed to AddOrUpdate or GetOrAdd can run more than once when threads race. Only one result is stored but your code may be called twice. Keep these delegates quick and free of side effects that matter. If the work is expensive such as a database call wrap the value in a `Lazy<T>` so the real work happens only once.

---

## 3. Why a Plain Dictionary Fails

An update like `dict[key]++` is really a read followed by a write.

![Thread A and Thread B both read bolt as 5 and both write 6 so one update is lost in a plain Dictionary and AddOrUpdate avoids it](../images/csharp-concurrent-collections/race.png)

*A lost update between two threads*

1. Both threads read the same old value before either writes.
2. Both write old plus one so one increment disappears.
3. Two threads resizing a plain Dictionary at once can corrupt it completely.
4. AddOrUpdate retries its update until it applies cleanly so no count is lost.

---

## 4. Full Demo Program

This program counts parts from many threads and fills a queue in parallel. It needs .NET 10 or newer.

```csharp
using System.Collections.Concurrent;

var counts = new ConcurrentDictionary<string, int>();
string[] parts = ["bolt", "nut", "washer"];

Parallel.For(0, 3000, i =>
{
    var part = parts[i % 3];
    counts.AddOrUpdate(part, 1, (_, old) => old + 1);
});

foreach (var key in counts.Keys.Order())
    Console.WriteLine($"{key} {counts[key]}");

var queue = new ConcurrentQueue<int>();
Parallel.For(1, 101, i => queue.Enqueue(i));
Console.WriteLine(queue.Count);
Console.WriteLine(queue.Sum());

var orders = new ConcurrentQueue<string>();
orders.Enqueue("order 1");
orders.Enqueue("order 2");
Console.WriteLine(orders.TryDequeue(out var next) ? next : "empty");

var cache = new ConcurrentDictionary<int, string>();
var made = 0;
string Make(int id)
{
    Interlocked.Increment(ref made);
    return $"part {id}";
}
Console.WriteLine(cache.GetOrAdd(7, Make));
Console.WriteLine(cache.GetOrAdd(7, Make));
Console.WriteLine(made);
```

Save it as factory.cs and run `dotnet run factory.cs` to see this output.

```plaintext
bolt 1000
nut 1000
washer 1000
100
5050
order 1
part 7
part 7
1
```

1. `Parallel.For` runs 3000 updates on many threads and each part ends with exactly 1000.
2. The keys are sorted before printing because a ConcurrentDictionary has no fixed order.
3. A hundred parallel Enqueue calls leave 100 items that add up to 5050 whatever their order.
4. TryDequeue on a queue filled by one thread returns the first item added.
5. The second GetOrAdd finds part 7 already stored so Make runs only once here.

Try these changes yourself.

- Replace the ConcurrentDictionary with a Dictionary and a plain increment and run it a few times.
- Print the queue items without sorting and notice the order changes between runs.
- Call GetOrAdd from `Parallel.For` and print how many times Make ran.

---

## 5. Common Mistakes

These mistakes bring races back even with concurrent types.

- Calling ContainsKey and then the indexer as two steps instead of one atomic method.
- Putting slow or side effect heavy work inside the GetOrAdd factory.
- Expecting ConcurrentBag or a parallel queue fill to keep insertion order.
- Using a concurrent collection where only one thread ever touches the data and paying for nothing.

> **Golden Rule**
> 
> Share data between threads only through concurrent collections and their atomic methods. Never update a normal collection from more than one thread.

---

## 6. Interview Questions

Concurrency questions appear in most backend interviews.

| Question | Short answer |
|---|---|
| Why is Dictionary not thread safe? | Simultaneous writes can lose updates or corrupt its buckets |
| What does AddOrUpdate do? | Adds a key or updates its value as one atomic step |
| Can the GetOrAdd factory run twice? | Yes under a race but only one value is stored |
| Which type keeps no order at all? | ConcurrentBag |
| Which namespace holds these types? | System.Collections.Concurrent |

---

## 7. Quick Revision

Remember these points.

- Normal collections are not safe for writes from many threads.
- Concurrent collections handle their own locking.
- Use atomic methods like AddOrUpdate and TryDequeue.
- Factories passed to these methods may run more than once.
- Sort or aggregate results since order is not guaranteed.

This completes Module 15. The next lesson **Generic Classes** shows how collections like these are built to work with any type.

