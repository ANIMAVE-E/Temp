# Tasks

*C# › Async Programming*

Source: https://algorithmxlr8.io/languages/csharp/module-19-async-programming/csharp-tasks

A task is an object that represents work that will finish in the future. Instead of creating a thread yourself you hand the work to `Task.Run` and the .NET thread pool runs it on a thread it already owns. The task then holds the result or the error for you to read later.

![Task.Run puts a work item in the thread pool queue where reused pool threads run it and store the result in a Task of int](../images/csharp-tasks/overview.png)

*Task.Run hands work to the thread pool*

This lesson covers `Task` and `Task<T>` and how to start them. You will read results with `Result` and wait with `Wait`. You will also see task status values and how exceptions travel out of a task.

---

## 1. The Problem Tasks Solve

Raw threads are heavy and they cannot hand back a value.

### 1.1 A story from Sivakasi

> 💡 **Step by Step**
> 
> - Kavitha runs a small printing press in Sivakasi that makes labels for local firework packers.
> - Her quote tool started a new thread for every calculation and stored answers in shared variables.
> - Her developer Senthil replaced the threads with tasks that each returned their own number.
> - The tool became shorter and an error in one calculation now showed up clearly instead of crashing the app.

### 1.2 What was wrong with threads

Each thread costs about 1 MB of stack and is slow to set up. A thread method returns void so results must go through shared fields. An unhandled exception on a thread brings down the whole process.

> 💡 **Think of It Like This**
> 
> Think of a print shop that hands jobs to a courier counter. You fill in a slip and get a token number back. The shop keeps a few couriers on staff and gives each new job to whoever is free.
> 
> **The slip is your lambda. The courier counter is the thread pool. The token is the Task. Showing the token later to collect your parcel is reading Result.**

---

## 2. Creating Tasks

Most code creates tasks in one of these ways.

### 2.1 Common ways to get a task

| Code | What you get |
|---|---|
| `Task.Run(() => DoWork())` | A `Task` that runs void work on the pool |
| `Task.Run(() => 40 * 25)` | A `Task<int>` that carries a number |
| `Task.FromResult(value)` | A task that is already complete with that value |
| `Task.CompletedTask` | A finished task with no value |
| An async method | A task the compiler builds for you in the next lesson |

### 2.2 A first task

The main thread keeps running while the pool works on the multiplication.

```csharp
Task<int> total = Task.Run(() => 40 * 25);
Console.WriteLine("Main thread keeps going");
Console.WriteLine($"Boxes: {total.Result}");
```

```plaintext
Main thread keeps going
Boxes: 1000
```

Reading `Result` waits until the value is ready so the second line always shows 1000.

---

## 3. Task Status

Every task has a `Status` property that tells you where it is in its life.

![A task waits to run then runs on a pool thread and ends as RanToCompletion or Faulted or Canceled](../images/csharp-tasks/status.png)

*The status values a task moves through*

| Status | Meaning |
|---|---|
| WaitingToRun | Queued and waiting for a free pool thread |
| Running | Currently executing |
| RanToCompletion | Finished without an error |
| Faulted | Finished because an exception was thrown |
| Canceled | Stopped through a cancellation token |

The helpers `IsCompleted` and `IsFaulted` and `IsCanceled` give quick true or false checks.

---

## 4. Reading Results and Errors

Result and Wait both block the calling thread until the task is done.

![Reading Result blocks until the task finishes and then returns the value or throws AggregateException when the task faulted](../images/csharp-tasks/result.png)

*What happens when you read Result*

1. If the task is still running the caller blocks.
2. When it finished well the stored value comes back.
3. When it faulted the stored exception is wrapped in an `AggregateException` and thrown.
4. The original error sits in `InnerException` or the `InnerExceptions` list.

Blocking is fine in a small console demo. In web apps and UI apps blocking a thread wastes it and can freeze the screen. The `await` keyword fixes that in the next lesson.

---

## 5. A Full Demo Program

This program works out label sheets and cartons for a print order and shows one failing job. It needs .NET 10 or newer to run with `dotnet run printing.cs`.

```csharp
Task<int> sheetsTask = Task.Run(() => SheetsNeeded(1200, 8));
Task<int> cartonsTask = Task.Run(() => SheetsNeeded(950, 25));
Task failing = Task.Run(PrintCartonLabels);

Console.WriteLine($"Label sheets: {sheetsTask.Result}");
Console.WriteLine($"Cartons: {cartonsTask.Result}");

try
{
    failing.Wait();
}
catch (AggregateException ex)
{
    Console.WriteLine($"Failed task: {ex.InnerException!.Message}");
}

Console.WriteLine($"Status: {sheetsTask.Status} and {failing.Status}");

Task<string> ready = Task.FromResult("price list");
Console.WriteLine($"Ready at once: {ready.IsCompleted} with {ready.Result}");

static int SheetsNeeded(int items, int perSheet) => (items + perSheet - 1) / perSheet;

static void PrintCartonLabels() => throw new InvalidOperationException("Printer out of ink");
```

The output is the same on every run.

```plaintext
Label sheets: 150
Cartons: 38
Failed task: Printer out of ink
Status: RanToCompletion and Faulted
Ready at once: True with price list
```

1. Two `Task<int>` objects start on the pool and run together.
2. `SheetsNeeded` rounds up so 1200 labels at 8 per sheet need 150 sheets and 950 items at 25 per carton need 38 cartons.
3. The third task throws so `Wait` raises an AggregateException whose inner message is printed.
4. The status line shows one task that completed and one that faulted.
5. `Task.FromResult` makes a finished task right away so `IsCompleted` is True.

Try these changes yourself.

- Read `failing.Exception?.InnerException?.Message` instead of calling Wait.
- Change the carton size to 30 and work out the new count before running.
- Print `sheetsTask.IsFaulted` and `failing.IsFaulted` on one line.

---

## 6. Common Mistakes

Tasks are easy to start and easy to misuse.

- Calling Result or Wait inside UI or ASP.NET code and blocking a precious thread.
- Starting a task and never looking at it so its exception is silently lost.
- Wrapping work that is already asynchronous in Task.Run for no reason.
- Expecting the plain exception from Wait when it actually throws AggregateException.
- Using `new Task(...)` and forgetting to call Start so it never runs.

> **Golden Rule**
> 
> Every task you start should be observed. Read its result or await it so that errors never vanish.

---

## 7. Interview Questions

These questions test whether you understand tasks beyond the syntax.

| Question | Short answer |
|---|---|
| Task versus Thread? | A task is a unit of work run on pooled threads and a thread is an OS level worker |
| What does Task.Run do? | Queues a delegate on the thread pool and returns a task for it |
| Why does Wait throw AggregateException? | A task can hold several errors so they are wrapped together |
| What is Task.FromResult for? | Returning an already finished task when the value is known |
| Is reading Result safe? | It blocks the caller and can deadlock in UI or old ASP.NET code |

---

## 8. Quick Revision

Remember these points.

- A task represents work that finishes later and runs on the thread pool.
- `Task<T>` carries a value that you read with Result.
- Result and Wait block the caller until the task is done.
- A faulted task rethrows its error wrapped in AggregateException.
- Status shows WaitingToRun or Running or RanToCompletion or Faulted or Canceled.

The next lesson **Async and Await** shows how to wait for a task without blocking any thread.

