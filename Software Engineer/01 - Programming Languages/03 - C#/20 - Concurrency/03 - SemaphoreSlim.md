# SemaphoreSlim

*C# › Concurrency*

Source: https://algorithmxlr8.io/languages/csharp/module-20-concurrency/csharp-semaphoreslim

A semaphore is a counter of free slots. A task takes a slot before entering a section and gives it back when it leaves. `SemaphoreSlim` is the lightweight .NET version and it supports `await` so waiting tasks do not block threads.

![Six upload tasks wait on a SemaphoreSlim with 2 free slots so at most two talk to the ward office server and each Release frees a slot](../images/csharp-semaphoreslim/overview.png)

*SemaphoreSlim lets a fixed number of tasks in at once*

This lesson shows how to create a semaphore and wait on it and release it safely. You will cap the number of uploads running together and use a semaphore of one as an async friendly lock.

---

## 1. The Problem SemaphoreSlim Solves

A lock lets one thread in. Sometimes you want a few in at once and no more.

### 1.1 A story from Thane

> 💡 **Step by Step**
> 
> - Rutuja runs a document service in Thane that uploads property papers to a ward office portal.
> - Her app fired all uploads together and the portal started refusing requests after the second one.
> - Her developer Swapnil wrapped each upload with a SemaphoreSlim of two slots.
> - Only two uploads now ran at once and every file went through without a single refusal.

### 1.2 Why not just lock

A lock would let only one upload run and waste the second slot the portal allows. A lock also cannot hold an await inside it. SemaphoreSlim fixes both because you choose the count and it has `WaitAsync`.

> 💡 **Think of It Like This**
> 
> Think of a small clinic with two doctor cabins. Patients sit in the waiting area. When a cabin door opens the next patient goes in. There are never more than two patients with doctors at once.
> 
> **The cabins are slots. The receptionist counting free cabins is SemaphoreSlim. Walking in is WaitAsync. Walking out and freeing the cabin is Release.**

---

## 2. The API

Only a handful of members matter in daily use.

### 2.1 Members

| Member | Meaning |
|---|---|
| `new SemaphoreSlim(2, 2)` | Two free slots now and never more than two |
| `await WaitAsync()` | Takes a slot or waits without blocking a thread |
| `Wait()` | Takes a slot and blocks the thread while waiting |
| `Release()` | Gives one slot back |
| `CurrentCount` | How many slots are free right now |

### 2.2 How the count moves

Every WaitAsync lowers the count and every Release raises it.

![CurrentCount goes from 2 to 1 to 0 as two tasks enter and the third waits until task 1 releases and the count returns to 1](../images/csharp-semaphoreslim/count.png)

*CurrentCount falls as tasks enter and rises on Release*

---

## 3. Always Release in finally

Forgetting Release is the classic semaphore bug.

![After WaitAsync the try block does the upload and finally calls Release on success or exception while code without finally loses the slot](../images/csharp-semaphoreslim/release.png)

*Release in finally so no slot is ever lost*

1. Call WaitAsync just before the try block.
2. Put the protected work inside the `try` block.
3. Call Release from the `finally` block which runs even when the upload fails.
4. A slot that is never released is gone for good and later tasks wait forever.

---

## 4. A Semaphore of One

A SemaphoreSlim with one slot acts like a lock that works across await.

```csharp
private readonly SemaphoreSlim _mutex = new(1, 1);

public async Task SaveAsync(string text)
{
    await _mutex.WaitAsync();
    try
    {
        await File.AppendAllTextAsync("log.txt", text);
    }
    finally
    {
        _mutex.Release();
    }
}
```

Use this pattern when the protected code must await. Unlike lock it is not reentrant so a method must not wait on a semaphore it already holds.

---

## 5. A Full Demo Program

Six ward files are uploaded with at most two at a time. Run it with `dotnet run uploads.cs` on .NET 10 or newer.

```csharp
var gate = new SemaphoreSlim(2, 2);
var stats = new Lock();
int active = 0;
int peak = 0;
string[] files = ["ward1.pdf", "ward2.pdf", "ward3.pdf", "ward4.pdf", "ward5.pdf", "ward6.pdf"];

Console.WriteLine($"Free slots at start: {gate.CurrentCount}");
string[] done = await Task.WhenAll(files.Select(file => UploadAsync(file)));
foreach (var line in done)
{
    Console.WriteLine(line);
}
Console.WriteLine($"Peak uploads at once: {peak}");
Console.WriteLine($"Free slots at end: {gate.CurrentCount}");

async Task<string> UploadAsync(string file)
{
    await gate.WaitAsync();
    try
    {
        lock (stats)
        {
            active++;
            peak = Math.Max(peak, active);
        }
        await Task.Delay(50);
        lock (stats)
        {
            active--;
        }
        return $"Uploaded {file}";
    }
    finally
    {
        gate.Release();
    }
}
```

The output is stable on every run.

```plaintext
Free slots at start: 2
Uploaded ward1.pdf
Uploaded ward2.pdf
Uploaded ward3.pdf
Uploaded ward4.pdf
Uploaded ward5.pdf
Uploaded ward6.pdf
Peak uploads at once: 2
Free slots at end: 2
```

1. The semaphore starts with two free slots.
2. All six tasks start at once but only two get past WaitAsync.
3. The `stats` lock tracks how many uploads are active and the highest value seen.
4. WhenAll returns the result lines in input order so ward1 to ward6 print in sequence.
5. The peak is exactly 2 and both slots are free again at the end.

Try these changes yourself.

- Change the semaphore to three slots and predict the new peak.
- Move Release out of finally and throw for ward3 to see what goes wrong.
- Print CurrentCount inside UploadAsync right after WaitAsync.

---

## 6. Common Mistakes

These bugs make semaphores hang or leak.

- Calling Release outside a finally block.
- Calling Release more times than WaitAsync and going past the maximum count.
- Using Wait in async code and blocking a thread.
- Waiting on the same one slot semaphore twice in one call chain.
- Creating a new semaphore per request so it never limits anything.

> **Golden Rule**
> 
> Share one semaphore across all callers and pair every WaitAsync with a Release inside a `finally` block.

---

## 7. Interview Questions

These come up when interviewers ask about throttling.

| Question | Short answer |
|---|---|
| SemaphoreSlim versus lock? | A semaphore allows N callers and supports await while lock allows one and cannot await |
| What does CurrentCount show? | The number of free slots right now |
| Why Release in finally? | So an exception never leaks a slot |
| How do you get an async lock? | Use SemaphoreSlim with a count of one and WaitAsync |
| Is SemaphoreSlim reentrant? | No. Waiting again on a held slot can deadlock |

---

## 8. Quick Revision

Remember these points.

- SemaphoreSlim counts free slots and limits how many callers enter.
- WaitAsync waits without blocking and Release frees a slot.
- Always call Release from a `finally` block.
- A count of one gives an async friendly lock.
- One shared instance must guard the resource for every caller.

The next lesson **Parallel.For and PLINQ** shows how to spread CPU heavy loops across all cores.

