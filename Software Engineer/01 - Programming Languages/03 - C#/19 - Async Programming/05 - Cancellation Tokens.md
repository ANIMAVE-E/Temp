# Cancellation Tokens

*C# › Async Programming*

Source: https://algorithmxlr8.io/languages/csharp/module-19-async-programming/csharp-cancellation-tokens

A cancellation token is how .NET asks running work to stop early. The caller owns a `CancellationTokenSource` and passes its token into async methods. When the caller cancels the source every piece of work that listens to that token stops cleanly.

![The caller owns a CancellationTokenSource and passes its token to loops and Task.Delay and HttpClient which all stop when Cancel is called](../images/csharp-cancellation-tokens/overview.png)

*One source hands out a token that many listeners watch*

This lesson shows how to create a source and pass a token and check it. You will see the exceptions that signal cancellation and timeouts with `CancelAfter`. You will also meet linked tokens and callbacks registered on a token.

---

## 1. The Problem Cancellation Solves

Work that nobody needs any more still costs CPU and memory and network.

### 1.1 A story from Sultanpur

> 💡 **Step by Step**
> 
> - Neha runs a courier hub in Sultanpur that sorts parcels for five routes every evening.
> - The sorting screen had a Stop button but the job kept running in the background after it was pressed.
> - Abhinav passed a cancellation token through the sorting code and checked it before each parcel.
> - Now pressing Stop ends the job after the current parcel and the screen says so clearly.

### 1.2 Why you cannot just kill a task

There is no safe way to abort a task from outside. Killing code halfway could leave a file half written or a lock held. .NET uses cooperative cancellation where the caller asks and the work decides where it is safe to stop.

> 💡 **Think of It Like This**
> 
> Think of a railway guard with a red flag. The guard does not jump into the engine and pull the brake. The guard waves the flag and the driver stops at the next safe point on the track.
> 
> **The guard is the CancellationTokenSource. Waving the flag is Cancel. The driver watching for the flag is code checking the token. The safe stopping point is the line where your code throws the exception.**

---

## 2. The Main Types

Two types and one exception do most of the work.

### 2.1 What each part does

| Member | Purpose |
|---|---|
| `CancellationTokenSource` | Owned by the caller and used to signal cancel |
| `cts.Token` | The token you pass to methods that should listen |
| `cts.Cancel()` | Marks the token as cancelled right now |
| `cts.CancelAfter(ms)` | Cancels automatically after a time limit |
| `token.ThrowIfCancellationRequested()` | Throws OperationCanceledException when cancelled |
| `token.Register(callback)` | Runs a callback at the moment of cancel |

### 2.2 The method signature pattern

By convention the token is the last parameter of an async method.

```csharp
static async Task<int> SortAsync(string[] routes, CancellationToken token)
{
    await Task.Delay(10, token);
    return routes.Length;
}
```

Pass the same token into every library call that accepts one. Task.Delay and HttpClient and EF Core all stop when it fires.

---

## 3. How Your Code Stops

Your own loops must check the token at safe points.

![Each loop iteration calls ThrowIfCancellationRequested which continues sorting when not cancelled and throws OperationCanceledException to the caller when cancelled](../images/csharp-cancellation-tokens/flow.png)

*Checking the token at the top of each loop step*

1. The loop checks the token before starting each parcel.
2. If it is not cancelled the parcel is sorted as usual.
3. Once cancel was requested the check throws `OperationCanceledException`.
4. The exception travels up to the caller which catches it and treats it as a normal stop.

Library methods throw `TaskCanceledException` which derives from OperationCanceledException. Catch the base type to handle both.

---

## 4. Timeouts and Linked Tokens

Real jobs often have more than one reason to stop.

![A user Stop button and a CancelAfter timeout of 30 seconds feed CreateLinkedTokenSource which gives one token that stops the download on either](../images/csharp-cancellation-tokens/linked.png)

*A linked token fires when any of its sources fires*

`CancellationTokenSource.CreateLinkedTokenSource(a, b)` builds a new source that cancels when either input does. Combine the token from a web request with your own timeout this way.

---

## 5. A Full Demo Program

This program sorts parcels for five routes and the operator cancels after the third. It then awaits a delay whose token is already cancelled. Run it with `dotnet run parcels.cs` on .NET 10 or newer.

```csharp
string[] routes = ["Lucknow", "Ayodhya", "Prayagraj", "Varanasi", "Kanpur"];
using var cts = new CancellationTokenSource();
cts.Token.Register(() => Console.WriteLine("Cancel requested"));

try
{
    int sorted = await SortAsync(routes, cts.Token, done =>
    {
        if (done == 3)
        {
            cts.Cancel();
        }
    });
    Console.WriteLine($"Sorted {sorted} parcels");
}
catch (OperationCanceledException)
{
    Console.WriteLine("Sorting stopped early");
}
Console.WriteLine($"Token cancelled: {cts.IsCancellationRequested}");

using var expired = new CancellationTokenSource();
expired.Cancel();
try
{
    await Task.Delay(1000, expired.Token);
}
catch (TaskCanceledException)
{
    Console.WriteLine("Delay cancelled before it started");
}

static async Task<int> SortAsync(string[] routes, CancellationToken token, Action<int> report)
{
    int count = 0;
    foreach (var route in routes)
    {
        token.ThrowIfCancellationRequested();
        await Task.Delay(10, token);
        count++;
        Console.WriteLine($"Sorted parcel for {route}");
        report(count);
    }
    return count;
}
```

The output is fixed because the cancel happens at a known step.

```plaintext
Sorted parcel for Lucknow
Sorted parcel for Ayodhya
Sorted parcel for Prayagraj
Cancel requested
Sorting stopped early
Token cancelled: True
Delay cancelled before it started
```

1. `Register` attaches a callback that prints the moment Cancel is called.
2. Three parcels are sorted and the report callback cancels the source after the third.
3. The callback runs inside Cancel so Cancel requested prints before the stop message.
4. On the next loop step the token check throws and the catch block prints the stop message.
5. `Task.Delay` with a token that is already cancelled ends at once with TaskCanceledException.

Try these changes yourself.

- Change the stop point to 5 and predict the output.
- Replace the first catch with a catch for TaskCanceledException and see what changes.
- Use `cts.CancelAfter(25)` instead of the callback and think about why the output is no longer fixed.

---

## 6. Common Mistakes

Cancellation only works when every layer cooperates.

- Accepting a token but never checking it or passing it on.
- Catching OperationCanceledException and logging it as a failure.
- Forgetting to dispose a CancellationTokenSource that uses CancelAfter.
- Swallowing cancellation inside a library method so the caller never knows.
- Checking the token in the middle of a write that must finish as a unit.

> **Golden Rule**
> 
> Accept a token in every async method and pass it to every call below. Treat OperationCanceledException as a normal stop and never as an error.

---

## 7. Interview Questions

These appear in most senior C# interviews.

| Question | Short answer |
|---|---|
| What is cooperative cancellation? | The caller requests a stop and the work chooses a safe point to stop |
| Source versus token? | The source signals cancel and the token only listens |
| Which exception means cancelled? | OperationCanceledException and its subclass TaskCanceledException |
| How do you add a timeout? | Call CancelAfter on the source or pass a delay to its constructor |
| How do you combine two tokens? | Use CreateLinkedTokenSource |

---

## 8. Quick Revision

Remember these points.

- The caller owns the source and the callee receives the token.
- Cancel marks the token and listeners stop at their next check.
- ThrowIfCancellationRequested throws OperationCanceledException.
- CancelAfter gives a timeout and linked sources combine reasons to stop.
- Pass the token as the last parameter all the way down.

The next lesson **ValueTask** shows a lighter return type for async methods that often finish without waiting.

