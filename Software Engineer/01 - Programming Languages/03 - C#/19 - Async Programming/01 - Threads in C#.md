# Threads in C#

*C# › Async Programming*

Source: https://algorithmxlr8.io/languages/csharp/module-19-async-programming/csharp-threads-in-csharp

A thread is a path of execution inside your program. Every C# program starts with one thread called the main thread. You can create more threads so that several pieces of work run at the same time on different CPU cores.

![The main thread starts three worker threads that each fill one slot and then waits for all of them with Join before printing](../images/csharp-threads-in-csharp/overview.png)

*The main thread starts workers and waits for them with Join*

This lesson shows how to create a thread with the `Thread` class and how to start it and wait for it. You will see thread states and the difference between foreground and background threads. You will also learn why modern code uses tasks instead of raw threads most of the time.

---

## 1. The Problem Threads Solve

One thread can only do one thing at a time.

### 1.1 A story from Sirohi

> 💡 **Step by Step**
> 
> - Bhavna runs a sweet shop in Sirohi that packs festival orders for three wholesale buyers.
> - Her billing tool counted the boxes for each buyer one after the other and took a long time.
> - Her nephew Tarun changed the tool so that each buyer got its own worker thread.
> - The three counts now ran together on the shop laptop and the main screen waited for all of them before printing the bill.

### 1.2 Why one thread is not enough

A modern laptop has four or more CPU cores. A program with a single thread uses only one of them. When the work can be split into independent parts you can give each part its own thread and finish sooner.

> 💡 **Think of It Like This**
> 
> Think of a sweet shop at Diwali. The owner takes orders at the counter while helpers in the back each pack a different tray. Before closing the owner checks that every helper has finished.
> 
> **The owner is the main thread. Each helper is a worker thread. Checking that every helper is done is Join. A helper who goes home when the shop shuts is a background thread.**

---

## 2. Creating and Starting a Thread

The `Thread` class lives in the `System.Threading` namespace which is imported for you.

### 2.1 The three basic calls

| Member | What it does |
|---|---|
| `new Thread(method)` | Creates a thread object that will run the method |
| `Start()` | Asks the operating system to begin running it |
| `Join()` | Blocks the caller until the thread finishes |
| `IsAlive` | Tells whether the thread is still running |
| `Name` | A label that helps when debugging |

### 2.2 A first thread

This short program starts one thread and prints its state before and after.

```csharp
var worker = new Thread(() => Console.WriteLine("Worker is packing"));
Console.WriteLine($"Before start: {worker.ThreadState}");
worker.Start();
worker.Join();
Console.WriteLine($"After join: {worker.ThreadState}");
```

```plaintext
Before start: Unstarted
Worker is packing
After join: Stopped
```

The order is fixed here because Join makes the main thread wait before it prints the last line. Without Join the last line could appear before the worker line.

---

## 3. How a Thread Moves Through Its Life

Every thread passes through a small set of states that you can read from `ThreadState`.

![A new thread is Unstarted then Running after Start and may block in WaitSleepJoin before it becomes Stopped when its method returns](../images/csharp-threads-in-csharp/lifecycle.png)

*The life of a thread from Unstarted to Stopped*

1. A thread object begins in the Unstarted state.
2. After Start the scheduler gives it time on a core and it is Running.
3. Calls like `Thread.Sleep` or Join or waiting on a lock put it in WaitSleepJoin.
4. When its method returns the thread is Stopped and it can never be started again.

Calling Start twice on the same thread throws a `ThreadStateException`. Create a fresh thread object when you need to run the work again.

---

## 4. Foreground and Background Threads

A thread is foreground by default and that changes when your program exits.

![When Main returns the process waits for a foreground worker but exits and stops a background worker](../images/csharp-threads-in-csharp/background.png)

*Foreground threads keep the process alive and background threads do not*

Set `IsBackground` to true for helper work that should stop with the app such as a log flusher. Keep important work like writing a file on a foreground thread or wait for it with Join.

---

## 5. A Full Demo Program

This program counts boxes for three buyers on three threads. It needs .NET 10 or newer for `dotnet run packers.cs` and no extra packages.

```csharp
int[] sweets = [420, 380, 515];
int[] boxes = new int[sweets.Length];
var workers = new List<Thread>();

for (int i = 0; i < sweets.Length; i++)
{
    int index = i;
    var worker = new Thread(() => boxes[index] = sweets[index] / 5)
    {
        Name = $"Packer {index + 1}"
    };
    workers.Add(worker);
}

foreach (var worker in workers)
{
    worker.Start();
}

foreach (var worker in workers)
{
    worker.Join();
}

for (int i = 0; i < workers.Count; i++)
{
    Console.WriteLine($"{workers[i].Name}: {sweets[i]} sweets in {boxes[i]} boxes");
}
Console.WriteLine($"Total boxes: {boxes.Sum()}");
Console.WriteLine($"Any packer still running: {workers.Any(w => w.IsAlive)}");
```

Run it and you will see this output every time.

```plaintext
Packer 1: 420 sweets in 84 boxes
Packer 2: 380 sweets in 76 boxes
Packer 3: 515 sweets in 103 boxes
Total boxes: 263
Any packer still running: False
```

1. Each worker writes only to its own slot in the `boxes` array so no two threads touch the same data.
2. The copy `int index = i` gives each lambda its own value of the loop counter.
3. All threads are started first and joined later so the counting overlaps.
4. After the joins every slot is filled and `IsAlive` is false for every worker.
5. The printing happens on the main thread in a fixed order which keeps the output stable.

Try these changes yourself.

- Remove the Join loop and run it a few times to see zeros appear in the output.
- Print `worker.IsBackground` for one worker before it starts.
- Add a fourth buyer with 600 sweets and check the new total.

---

## 6. Threads Compared With Tasks

Raw threads are the lowest level tool and each one is costly to make.

| Thread | Task |
|---|---|
| Each one gets its own stack of about 1 MB | Runs on a shared pool of reused threads |
| No direct way to return a value | `Task<T>` carries a result |
| Exceptions crash the process | Exceptions are stored and rethrown on await |
| Good for long running dedicated work | Good for most everyday parallel work |

Use a raw thread when you need a dedicated long lived worker or special settings like priority. Tasks fit almost every other job.

---

## 7. Common Mistakes

These bugs show up in almost every first threading program.

- Capturing the loop variable of a `for` loop directly so every thread sees the final value.
- Forgetting Join and reading results before the workers have written them.
- Letting two threads write to the same variable without a lock.
- Calling Start a second time on a finished thread.
- Creating hundreds of threads for tiny jobs when a task would be cheaper.

> **Golden Rule**
> 
> Give each thread its own data or protect shared data with a lock. Always wait for a thread before you read what it produced.

---

## 8. Interview Questions

Expect these in a C# interview about threading.

| Question | Short answer |
|---|---|
| What does Join do? | It blocks the calling thread until the target thread finishes |
| Foreground versus background thread? | The process waits for foreground threads but not for background ones |
| Can a stopped thread be restarted? | No. Start throws ThreadStateException and you must create a new thread |
| Why prefer tasks over threads? | Tasks reuse pool threads and carry results and exceptions |
| What is the main thread? | The first thread that runs your top level statements or Main |

---

## 9. Quick Revision

Keep these points in mind.

- Create a thread with `new Thread(method)` and run it with Start.
- Join waits for a thread and makes output order predictable.
- Thread states move from Unstarted to Running to Stopped.
- Background threads die when the process exits.
- Copy loop counters into a local before capturing them in a lambda.

The next lesson **Tasks** shows the higher level way to run work in parallel and get results back.

