# Running Tasks Together

*C# › Async Programming*

Source: https://algorithmxlr8.io/languages/csharp/module-19-async-programming/csharp-running-tasks-together

Awaiting one task after another is simple but slow when the tasks do not depend on each other. C# lets you start several tasks first and then wait for all of them or for the first one to finish. Total time then becomes the time of the slowest task instead of the sum of all of them.

![Awaiting three requests one after another takes about 600 ms while starting all three and using WhenAll takes about 300 ms](../images/csharp-running-tasks-together/overview.png)

*Sequential awaits compared with WhenAll*

This lesson covers `Task.WhenAll` and `Task.WhenAny`. You will learn why tasks must be started before they are awaited and how errors behave when several tasks fail together.

---

## 1. The Problem of Waiting in a Line

Independent calls should not wait for each other.

### 1.1 A story from Sri Ganganagar

> 💡 **Step by Step**
> 
> - Gurpreet runs a grain trading desk in Sri Ganganagar that checks mandi rates for wheat and mustard and cotton each morning.
> - His app asked for the wheat rate then waited then asked for mustard then waited again.
> - Every refresh took as long as all three calls added together.
> - His colleague Simran started all three requests at once and awaited them together so the screen loaded in the time of the slowest call.

### 1.2 Sequential awaits hide the cost

A line like `int x = await GetRateAsync()` starts the task and waits for it in one step. Writing three such lines in a row makes each call wait for the previous one. The fix is to split starting from awaiting.

> 💡 **Think of It Like This**
> 
> Think of a family ordering at a food court. If one person queues at the dosa stall and only then goes to the juice stall the meal takes ages. If three people queue at three stalls at once everyone sits down when the slowest stall is ready.
> 
> **Each stall is a task. Sending three people at once is starting the tasks first. Sitting down together is WhenAll. The first plate to arrive is what WhenAny gives you.**

---

## 2. Starting Before Awaiting

Calling an async method starts it at once and returns a running task.

```csharp
Task<int> wheatTask = GetRateAsync(2275, 300);
Task<int> mustardTask = GetRateAsync(5650, 100);
int wheat = await wheatTask;
int mustard = await mustardTask;
```

Both requests are in flight before the first await. This already runs them together. WhenAll does the same for any number of tasks and gives the results back as an array.

---

## 3. The Main Combinators

Two static methods on Task cover most needs.

### 3.1 WhenAll and WhenAny

| Method | Finishes when | Gives back |
|---|---|---|
| `Task.WhenAll(tasks)` | Every task has finished | An array of results in input order |
| `Task.WhenAny(tasks)` | The first task finishes | That finished task itself |
| `Task.WaitAll(tasks)` | Every task has finished | Nothing and it blocks the thread |

Prefer the When methods because they can be awaited. The Wait methods block a thread just like Result.

### 3.2 How WhenAny behaves

WhenAny returns a task of a task. You await it once to learn which task won and then await that task to get its value.

![WhenAny returns the Mandi A task that finished first while the Mandi B task keeps running and is not cancelled](../images/csharp-running-tasks-together/whenany.png)

*WhenAny returns the first finished task*

The losing tasks keep running. Cancel them with a token when their work is no longer needed.

---

## 4. When Several Tasks Fail

Errors from a group of tasks need a little care.

![When both feeds throw the WhenAll task is Faulted and await rethrows only the first error while the Exception property holds both](../images/csharp-running-tasks-together/errors.png)

*Await shows the first error and the task keeps all of them*

1. WhenAll always waits for every task even if one has already failed.
2. The combined task ends Faulted and stores every error in an AggregateException.
3. `await` rethrows only the first stored error so normal catch blocks stay simple.
4. Keep a reference to the WhenAll task and read `Exception.InnerExceptions` to see all of them.

---

## 5. A Full Demo Program

This program fetches three crop rates together and races two mandis and then handles two failing feeds. It runs with `dotnet run mandi.cs` on .NET 10 or newer.

```csharp
string[] crops = ["Wheat", "Mustard", "Cotton"];
int[] rates = [2275, 5650, 7020];
int[] delays = [300, 100, 200];

var tasks = new List<Task<int>>();
for (int i = 0; i < crops.Length; i++)
{
    tasks.Add(GetRateAsync(rates[i], delays[i]));
}

int[] results = await Task.WhenAll(tasks);
for (int i = 0; i < crops.Length; i++)
{
    Console.WriteLine($"{crops[i],-8} Rs {results[i]} per quintal");
}

Task<string> fast = ReplyAsync("Mandi A", 100);
Task<string> slow = ReplyAsync("Mandi B", 600);
Task<string> first = await Task.WhenAny(fast, slow);
Console.WriteLine($"First reply: {await first}");

Task broken = Task.WhenAll(FailAsync("Weather feed"), FailAsync("Transport feed"));
try
{
    await broken;
}
catch (Exception ex)
{
    Console.WriteLine($"Caught: {ex.Message}");
    Console.WriteLine($"Errors stored: {broken.Exception!.InnerExceptions.Count}");
}

static async Task<int> GetRateAsync(int rate, int delay)
{
    await Task.Delay(delay);
    return rate;
}

static async Task<string> ReplyAsync(string name, int delay)
{
    await Task.Delay(delay);
    return name;
}

static async Task FailAsync(string feed)
{
    await Task.Delay(50);
    throw new InvalidOperationException($"{feed} is down");
}
```

You will see this output on every run.

```plaintext
Wheat    Rs 2275 per quintal
Mustard  Rs 5650 per quintal
Cotton   Rs 7020 per quintal
First reply: Mandi A
Caught: Weather feed is down
Errors stored: 2
```

1. All three rate tasks start inside the loop before anything is awaited.
2. Mustard finishes first but WhenAll still returns results in the order the tasks were given.
3. Mandi A replies after 100 ms and Mandi B after 600 ms so WhenAny returns the Mandi A task.
4. Both feeds fail and the catch block sees the first error which belongs to the weather feed.
5. The stored AggregateException on `broken` holds both errors.

Try these changes yourself.

- Swap the delays of the two mandis and predict the first reply.
- Print every message from `broken.Exception.InnerExceptions` in a loop.
- Await each rate task inside the loop and think about how long the run now takes.

---

## 6. Common Mistakes

These slip into code reviews all the time.

- Awaiting each call on its own line when the calls are independent.
- Using `Task.WaitAll` in async code and blocking a thread.
- Assuming WhenAll results come back in finishing order.
- Forgetting that the losing tasks of WhenAny keep running.
- Catching the awaited error and believing it was the only failure.

> **Golden Rule**
> 
> Start independent tasks first and await them together. Keep the WhenAll task in a variable when you need to see every error.

---

## 7. Interview Questions

Interviewers like to ask about these combinators.

| Question | Short answer |
|---|---|
| WhenAll versus WaitAll? | WhenAll returns an awaitable task and WaitAll blocks the thread |
| Order of WhenAll results? | Same as the input order no matter which task finished first |
| What does WhenAny return? | The first task to finish wrapped in another task |
| Two tasks throw inside WhenAll. What does await throw? | Only the first error while the task keeps both |
| Does WhenAny cancel the others? | No. You must cancel them yourself with a token |

---

## 8. Quick Revision

Remember these points.

- Calling an async method starts it so start first and await later.
- WhenAll waits for every task and keeps results in input order.
- WhenAny returns the first finished task and leaves the rest running.
- await on a failed WhenAll rethrows the first error only.
- Prefer the awaitable When methods over the blocking Wait methods.

The next lesson **Cancellation Tokens** shows how to stop tasks that are no longer needed.

