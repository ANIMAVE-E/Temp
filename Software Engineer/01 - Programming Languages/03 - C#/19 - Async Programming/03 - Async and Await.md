# Async and Await

*C# › Async Programming*

Source: https://algorithmxlr8.io/languages/csharp/module-19-async-programming/csharp-async-and-await

The `async` and `await` keywords let you write code that waits for slow work without blocking a thread. The code reads top to bottom like normal code. Under the hood the compiler splits the method so the thread is free while the slow part is in progress.

![An async method runs until an await on an unfinished task then returns to the caller and resumes after the network or disk or timer completes](../images/csharp-async-and-await/overview.png)

*How an async method pauses and resumes*

This lesson explains what each keyword does and how the compiler turns an async method into a state machine. You will trace the exact order of lines in two programs. You will also learn the return types an async method may use and the mistakes that cause deadlocks.

---

## 1. The Problem Async Solves

Most slow work in real apps is waiting rather than computing.

### 1.1 A story from Sonbhadra

> 💡 **Step by Step**
> 
> - Pooja manages billing for a power cooperative in Sonbhadra that reads smart meters in two housing blocks.
> - Her service called each meter and blocked a thread with Result until the reply came back.
> - On billing day hundreds of requests arrived and the server ran out of free threads.
> - Raghav rewrote the calls with async and await and the same small server handled the whole day.

### 1.2 Waiting is not working

A call over the network might take 100 milliseconds. A blocked thread does nothing in that time yet it still holds memory and cannot serve any other request. With await the thread goes back to the pool and the method continues later on whichever thread is free.

> 💡 **Think of It Like This**
> 
> Think of ordering tea at a busy stall. You place the order and get a token. You do not stand at the stove staring at the kettle. You go back to your friends and the stall calls your number when the tea is ready.
> 
> **Placing the order is calling the async method. The token is the Task. Going back to your friends is await freeing the thread. Hearing your number is the method resuming with the result.**

---

## 2. The Two Keywords

The keywords always work as a pair.

### 2.1 What each keyword does

| Keyword | Role |
|---|---|
| `async` | Marks a method so the compiler may use await inside it |
| `await` | Pauses the method until a task finishes and then unwraps its value |
| `Task` | Return type of an async method that gives back no value |
| `Task<T>` | Return type of an async method that produces a T |
| `async void` | Only for event handlers because callers cannot await it |

### 2.2 Who runs first

An async method runs on the caller thread until its first await on an unfinished task. Only then does control go back to the caller.

```csharp
Task<int> pending = FetchAsync();
Console.WriteLine("Caller runs while waiting");
int value = await pending;
Console.WriteLine($"Got {value}");

static async Task<int> FetchAsync()
{
    Console.WriteLine("Fetch started");
    await Task.Delay(200);
    Console.WriteLine("Fetch resumed");
    return 42;
}
```

```plaintext
Fetch started
Caller runs while waiting
Fetch resumed
Got 42
```

Fetch started prints first because the start of FetchAsync runs at once. The caller line comes next while the 200 ms delay is pending. After the delay the method resumes and the awaited value 42 arrives.

---

## 3. How the Compiler Rewrites It

An async method is not magic at run time. The compiler turns it into a small state machine type.

![The compiler rewrites an async method into a state machine whose MoveNext runs state 0 up to the await and state 1 after it](../images/csharp-async-and-await/machine.png)

*An async method becomes a state machine*

1. Local variables become fields so they survive the pause.
2. Each await becomes a numbered state inside a `MoveNext` method.
3. When an awaited task completes it calls MoveNext again and the next state runs.
4. The return value is placed into the Task that the caller is holding.

If the awaited task is already complete the method simply continues without pausing at all.

---

## 4. Blocking Compared With Awaiting

The difference shows up when many requests arrive together.

![With Result the thread sits idle during the meter request while with await the thread serves other requests](../images/csharp-async-and-await/blocking.png)

*A blocked thread wastes time that an awaiting thread uses*

A web server has a limited pool of threads. Blocking ties each one up for the full wait. Awaiting releases it so a few threads can serve thousands of slow calls.

---

## 5. A Full Demo Program

This program reads two meters one after the other and builds a bill at Rs 7 per unit. Run it with `dotnet run meters.cs` on .NET 10 or newer. Top level statements allow await directly.

```csharp
Console.WriteLine("Start reading meters");
int north = await ReadMeterAsync("North block", 340);
int south = await ReadMeterAsync("South block", 275);
Console.WriteLine($"Total units: {north + south}");
string bill = await BuildBillAsync(north + south);
Console.WriteLine(bill);

static async Task<int> ReadMeterAsync(string block, int units)
{
    Console.WriteLine($"Requesting {block}");
    await Task.Delay(100);
    Console.WriteLine($"{block} replied {units}");
    return units;
}

static async Task<string> BuildBillAsync(int units)
{
    await Task.Delay(50);
    return $"Bill: Rs {units * 7}";
}
```

The output never changes because each await finishes before the next line starts.

```plaintext
Start reading meters
Requesting North block
North block replied 340
Requesting South block
South block replied 275
Total units: 615
Bill: Rs 4305
```

1. `ReadMeterAsync` prints its request line then awaits a 100 ms delay that stands in for a network call.
2. The second meter is not requested until the first await completes.
3. 340 plus 275 gives 615 units.
4. `BuildBillAsync` returns a string inside a `Task<string>` and await unwraps it.
5. 615 units at Rs 7 gives Rs 4305.

Try these changes yourself.

- Add a third block with 190 units and work out the new bill.
- Store the north task in a variable before awaiting it and print a line in between.
- Change `BuildBillAsync` to return without any await and read the compiler warning.

---

## 6. Common Mistakes

Most async bugs come from mixing blocking and awaiting.

- Calling Result or Wait on an async method in UI code which can deadlock.
- Writing `async void` methods outside event handlers so errors cannot be caught.
- Forgetting await so the method races ahead and the task is ignored.
- Marking a method async when it has no await inside.
- Assuming await starts a new thread when it only pauses the method.

> **Golden Rule**
> 
> Go async all the way. Once one method awaits then its callers should await it too instead of blocking.

---

## 7. Interview Questions

These come up in almost every C# backend interview.

| Question | Short answer |
|---|---|
| Does await create a new thread? | No. It frees the current thread until the task completes |
| What does the compiler generate? | A state machine with a MoveNext method and one state per await |
| Why avoid async void? | Callers cannot await it and its exceptions crash the process |
| Why can Result deadlock? | It blocks the only thread the continuation needs to resume on |
| What runs before the first await? | The method body runs synchronously on the caller thread |

---

## 8. Quick Revision

Remember these points.

- async marks a method and await pauses it without blocking.
- An async method returns Task or `Task<T>` in almost all code.
- Code before the first real await runs on the caller thread.
- The compiler builds a state machine that resumes after each await.
- Avoid Result and Wait in async code and keep async void for event handlers.

The next lesson **Running Tasks Together** shows how to start several awaits at once and wait for all of them.

