# ValueTask

*C# › Async Programming*

Source: https://algorithmxlr8.io/languages/csharp/module-19-async-programming/csharp-valuetask

`ValueTask<T>` is a struct that an async method can return instead of `Task<T>`. When the answer is already known it holds the value directly and nothing is allocated on the heap. When real waiting is needed it wraps a normal task.

![When the item is in the cache the ValueTask holds the int with no heap allocation and on a miss it wraps a real Task object on the heap](../images/csharp-valuetask/overview.png)

*ValueTask skips the allocation on the fast path*

This lesson explains why ValueTask exists and what lives inside it. You will see the strict rules for consuming it and when a plain Task is still the better choice.

---

## 1. The Problem ValueTask Solves

Every `Task<T>` is an object on the heap and the garbage collector must clean it up later.

### 1.1 A story from Supaul

> 💡 **Step by Step**
> 
> - Rekha runs a ration wholesale counter in Supaul that answers stock queries from village shops all day.
> - Most queries ask about rice and dal which her service had already looked up a minute earlier.
> - Profiling showed millions of tiny Task objects created just to return cached numbers.
> - Vinod changed the lookup to return ValueTask and the cached answers stopped allocating at all.

### 1.2 Allocation on a hot path

One small allocation costs very little. Millions per minute keep the garbage collector busy and add pauses. ValueTask removes that cost when a method usually finishes without waiting.

> 💡 **Think of It Like This**
> 
> Think of a ration counter. When rice is on the shelf the clerk hands it over at once. Only when stock must come from the godown does the clerk write a slip and ask you to collect later.
> 
> **Handing over the bag at once is a ValueTask holding the value. Writing a slip is creating a real Task. The godown trip is the actual async work.**

---

## 2. What Lives Inside a ValueTask

A ValueTask is a small struct that can hold one of three things.

![A ValueTask of int is a small struct that holds a ready result value or a running Task of int or a pooled IValueTaskSource](../images/csharp-valuetask/inside.png)

*The three things a ValueTask can wrap*

| Holds | When it happens | Allocates? |
|---|---|---|
| A ready value | The answer was known at once | No |
| A `Task<T>` | Real async work was needed | Yes for the Task |
| An `IValueTaskSource<T>` | Advanced pooled sources like sockets | Usually no |

Library code in .NET such as socket and stream reads uses the third form to reuse one source object across many calls.

---

## 3. Creating and Using ValueTask

Return it from a method that can often answer right away.

### 3.1 Ways to build one

| Code | Meaning |
|---|---|
| `ValueTask.FromResult(42)` | A finished ValueTask holding 42 |
| `new ValueTask<int>(task)` | Wraps an existing Task of int |
| `async ValueTask<int> M()` | The compiler builds it for an async method |
| `vt.AsTask()` | Turns it into a normal Task you can store |

### 3.2 The rules for consuming it

A ValueTask may wrap a pooled object that gets reused. Reading it more than once can return data from someone else's call.

![Await a ValueTask exactly once and never await it twice or from two places or read Result early and call AsTask when you need more](../images/csharp-valuetask/rules.png)

*The safe ways to consume a ValueTask*

- Await it once and only once.
- Do not await it from two places at the same time.
- Do not read Result unless `IsCompletedSuccessfully` says it finished.
- Convert it with AsTask before storing it or passing it to WhenAll.

---

## 4. A Full Demo Program

This program answers stock queries with a cache in front of a slow godown lookup. Run it with `dotnet run stock.cs` on .NET 10 or newer.

```csharp
var store = new StockStore();
string[] requests = ["Rice", "Dal", "Rice", "Rice", "Dal", "Sugar"];

foreach (var item in requests)
{
    int bags = await store.GetBagsAsync(item);
    Console.WriteLine($"{item,-6} {bags} bags");
}
Console.WriteLine($"Slow lookups: {store.SlowLookups}");
Console.WriteLine($"Cache hits: {store.CacheHits}");

ValueTask<int> once = store.GetBagsAsync("Rice");
Console.WriteLine($"Completed at once: {once.IsCompletedSuccessfully}");
Task<int> asTask = once.AsTask();
Console.WriteLine($"As a Task: {await asTask}");

class StockStore
{
    private readonly Dictionary<string, int> _cache = new();
    private readonly Dictionary<string, int> _godown = new() { ["Rice"] = 120, ["Dal"] = 45, ["Sugar"] = 80 };

    public int SlowLookups { get; private set; }
    public int CacheHits { get; private set; }

    public ValueTask<int> GetBagsAsync(string item)
    {
        if (_cache.TryGetValue(item, out int bags))
        {
            CacheHits++;
            return ValueTask.FromResult(bags);
        }
        return new ValueTask<int>(LoadAsync(item));
    }

    private async Task<int> LoadAsync(string item)
    {
        SlowLookups++;
        await Task.Delay(20);
        int bags = _godown[item];
        _cache[item] = bags;
        return bags;
    }
}
```

The output is the same each time.

```plaintext
Rice   120 bags
Dal    45 bags
Rice   120 bags
Rice   120 bags
Dal    45 bags
Sugar  80 bags
Slow lookups: 3
Cache hits: 3
Completed at once: True
As a Task: 120
```

1. The first Rice and Dal and Sugar queries miss the cache and wrap the Task from `LoadAsync`.
2. Later Rice and Dal queries hit the cache and return `ValueTask.FromResult` with no allocation.
3. That gives three slow lookups and three cache hits.
4. A fresh Rice query is complete at once so `IsCompletedSuccessfully` is True.
5. `AsTask` turns it into a Task that awaits to 120.

Try these changes yourself.

- Add two more Sugar queries and predict both counters.
- Print `IsCompletedSuccessfully` for a query on an item not yet cached.
- Change `GetBagsAsync` to return `Task<int>` and notice that the code still works.

---

## 5. When to Choose Which

ValueTask is a tool for measured hot paths and not the normal choice.

| Use Task when | Use ValueTask when |
|---|---|
| The method almost always awaits real I/O | The method usually finishes at once |
| Callers may await the result more than once | Every caller awaits exactly once |
| You combine results with WhenAll often | A profiler shows Task allocations hurt |
| You are writing ordinary app code | You are writing a cache or a low level library |

---

## 6. Common Mistakes

Most ValueTask bugs come from treating it like a Task.

- Awaiting the same ValueTask two times.
- Storing a ValueTask in a field and awaiting it later from another method.
- Reading Result on a ValueTask that has not completed.
- Switching every method to ValueTask without measuring.
- Passing ValueTask straight to WhenAll instead of calling AsTask first.

> **Golden Rule**
> 
> Return Task as the normal choice. Switch to ValueTask only for hot methods that usually complete at once and consume each one exactly once.

---

## 7. Interview Questions

Interviewers ask this to check depth in async C#.

| Question | Short answer |
|---|---|
| Why does ValueTask exist? | To avoid a heap allocation when the result is ready at once |
| Is ValueTask a class or a struct? | A struct that wraps a value or a Task or an IValueTaskSource |
| Can you await a ValueTask twice? | No. It may wrap a pooled source that is reused |
| How do you store a ValueTask for later? | Call AsTask and keep the Task |
| Should every async method return ValueTask? | No. Task is the safer default |

---

## 8. Quick Revision

Remember these points.

- ValueTask is a struct that can hold a ready value without allocating.
- On the slow path it wraps a Task or a pooled source.
- Await a ValueTask once and only once.
- Use AsTask when you need a Task to store or combine.
- Task stays the default and ValueTask is for measured hot paths.

The next lesson **Async Streams** shows how to await a sequence of values one at a time.

