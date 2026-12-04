# Async Streams

*C# › Async Programming*

Source: https://algorithmxlr8.io/languages/csharp/module-19-async-programming/csharp-async-streams

An async stream is a sequence whose items arrive over time. The producer awaits something before each item and the consumer awaits each item as it comes. C# models this with `IAsyncEnumerable<T>` and the `await foreach` loop.

![An async iterator fetches one batch at a time from a remote sensor and yields it to an await foreach loop that uses each batch as soon as it lands](../images/csharp-async-streams/overview.png)

*An async stream hands over items one at a time*

This lesson shows how to write an async iterator with `yield return` and await and how to consume it. You will trace the exact order in which producer and consumer lines run. You will also cancel a stream halfway.

---

## 1. The Problem Async Streams Solve

Some data cannot be fetched all at once without waiting a long time.

### 1.1 A story from Surendranagar

> 💡 **Step by Step**
> 
> - Hetal manages a salt works near Surendranagar with sensors on dozens of drying pans.
> - Her dashboard called a method that returned `Task<List<Batch>>` and showed nothing until every pan replied.
> - On slow network days the screen stayed blank for a full minute.
> - Jignesh changed the method to an async stream and the dashboard now fills row by row as each pan answers.

### 1.2 Two older options that fall short

A plain `IEnumerable<T>` cannot await inside. A `Task<List<T>>` can await but the caller gets nothing until the last item is ready. An async stream gives you both waiting and one by one delivery.

> 💡 **Think of It Like This**
> 
> Think of a thali restaurant. The server does not wait for every dish to be cooked before bringing anything. Each dish comes to your plate as soon as the kitchen finishes it and you start eating right away.
> 
> **The kitchen is the async iterator. Each dish is one yielded item. Eating each dish as it arrives is await foreach. Waving to stop more servings is cancellation.**

---

## 2. Writing and Reading an Async Stream

Both sides use familiar keywords with await added.

### 2.1 The pieces

| Piece | Role |
|---|---|
| `async IAsyncEnumerable<T>` | Return type of an async iterator method |
| `yield return item` | Hands one item to the consumer and pauses |
| `await` inside the iterator | Waits for data before the next item |
| `await foreach` | Consumes items one at a time without blocking |
| `WithCancellation(token)` | Passes a token into the iterator |

### 2.2 A minimal iterator

```csharp
static async IAsyncEnumerable<int> CountAsync()
{
    for (int i = 1; i <= 3; i++)
    {
        await Task.Delay(10);
        yield return i;
    }
}
```

Nothing runs when `CountAsync()` is called. Work starts only when `await foreach` asks for the first item.

---

## 3. Lazy Delivery Compared With a List

The real gain is that the consumer starts work before the producer is done.

![A Task of List fetches all five batches before the caller sees anything while IAsyncEnumerable lets the caller use batch 1 before batch 2 is fetched](../images/csharp-async-streams/compare.png)

*A list waits for everything while a stream delivers each item*

1. await foreach calls `MoveNextAsync` on the enumerator.
2. The iterator runs until its next yield and the item becomes Current.
3. The loop body runs with that item.
4. The loop asks again and the iterator resumes after its last yield.

Memory stays small too because only one item is in flight at a time.

---

## 4. Cancelling a Stream

The iterator needs a token parameter marked with an attribute so `WithCancellation` can reach it.

![WithCancellation passes the token to the EnumeratorCancellation parameter so when the caller cancels the Task.Delay inside the iterator throws OperationCanceledException back to the caller](../images/csharp-async-streams/cancel.png)

*How a token travels into an async iterator*

Mark the parameter with `[EnumeratorCancellation]` from `System.Runtime.CompilerServices`. Without it the token passed to WithCancellation never arrives inside the method.

---

## 5. A Full Demo Program

This program streams salt pan batches and then cancels a second stream after two batches. Run it with `dotnet run saltpans.cs` on .NET 10 or newer.

```csharp
using System.Runtime.CompilerServices;

await foreach (var batch in FetchBatchesAsync(3))
{
    Console.WriteLine($"  Got {batch.Name} with {batch.Tonnes} tonnes");
}

using var cts = new CancellationTokenSource();
int seen = 0;
try
{
    await foreach (var batch in FetchBatchesAsync(5).WithCancellation(cts.Token))
    {
        seen++;
        if (seen == 2)
        {
            cts.Cancel();
        }
    }
}
catch (OperationCanceledException)
{
    Console.WriteLine($"Stopped after {seen} batches");
}

static async IAsyncEnumerable<Batch> FetchBatchesAsync(int count, [EnumeratorCancellation] CancellationToken token = default)
{
    for (int i = 1; i <= count; i++)
    {
        await Task.Delay(10, token);
        Console.WriteLine($"Fetched batch {i}");
        yield return new Batch($"Pan {i}", i * 12);
    }
}

record Batch(string Name, int Tonnes);
```

The lines alternate in a fixed order because only one side runs at a time.

```plaintext
Fetched batch 1
  Got Pan 1 with 12 tonnes
Fetched batch 2
  Got Pan 2 with 24 tonnes
Fetched batch 3
  Got Pan 3 with 36 tonnes
Fetched batch 1
Fetched batch 2
Stopped after 2 batches
```

1. Each Fetched line comes from the iterator just before it yields.
2. Each Got line comes from the loop body right after that yield.
3. Tonnes are the batch number times 12 so the values are 12 and 24 and 36.
4. In the second stream the loop cancels after its second item.
5. The next `Task.Delay` inside the iterator sees the cancelled token and throws so batch 3 is never fetched.

Try these changes yourself.

- Use `break` after two items instead of cancelling and compare the output.
- Remove the EnumeratorCancellation attribute and read the compiler warning.
- Collect the first stream into a list with an await foreach loop and print its count.

---

## 6. Common Mistakes

Async streams look simple but a few details trip people up.

- Writing a plain foreach over an IAsyncEnumerable which does not compile.
- Forgetting the EnumeratorCancellation attribute on the token parameter.
- Returning `Task<IAsyncEnumerable<T>>` instead of IAsyncEnumerable directly.
- Expecting the iterator to start running when the method is called.
- Buffering every item into a list first and losing the streaming benefit.

> **Golden Rule**
> 
> Return IAsyncEnumerable when items arrive over time. Mark the token parameter with EnumeratorCancellation so callers can stop the stream.

---

## 7. Interview Questions

These questions check that you know when streaming helps.

| Question | Short answer |
|---|---|
| What is IAsyncEnumerable? | A sequence whose items are awaited one at a time |
| How do you consume one? | With await foreach |
| When does the iterator start running? | When the consumer asks for the first item |
| Why use it over Task of List? | The caller can use early items before the last one is ready |
| How is a token passed in? | WithCancellation plus an EnumeratorCancellation parameter |

---

## 8. Quick Revision

Remember these points.

- An async iterator mixes await with `yield return` in one method.
- await foreach pulls one item at a time without blocking.
- The iterator is lazy and starts on the first MoveNextAsync.
- Producer and consumer lines interleave in a fixed order.
- Use WithCancellation and EnumeratorCancellation to stop a stream.

This completes Module 19. The next lesson **The lock Statement** begins the concurrency module and shows how to protect shared data from several threads.

