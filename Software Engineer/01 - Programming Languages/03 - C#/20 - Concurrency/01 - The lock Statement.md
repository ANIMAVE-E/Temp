# The lock Statement

*C# › Concurrency*

Source: https://algorithmxlr8.io/languages/csharp/module-20-concurrency/csharp-the-lock-statement

When several threads change the same data at the same time the result can be wrong in ways that are hard to reproduce. The `lock` statement lets only one thread at a time run a block of code. Every other thread that reaches the same lock waits its turn.

![Threads A and B and C all lock on the same _gate object so only one at a time touches the shared _bags field while the others wait](../images/csharp-the-lock-statement/overview.png)

*lock lets one thread at a time into the protected block*

This lesson shows what a race condition looks like and how lock fixes it. You will see the new `System.Threading.Lock` type and what lock turns into under the hood. You will also learn how deadlocks happen and the rules that avoid them.

---

## 1. The Problem Locks Solve

Even a single line like `count++` is not one step for the CPU.

### 1.1 A story from Tadepalligudem

> 💡 **Step by Step**
> 
> - Lakshmi runs a rice mill in Tadepalligudem where four weighing stations log bags into one stock app.
> - At the end of each day the app showed fewer bags than the gate register.
> - Her developer Prasad found that two stations sometimes updated the total at the same moment and one update was lost.
> - He wrapped the update in a lock and the totals matched the register from the next day.

### 1.2 Why count++ breaks

The increment reads the value and adds one and writes it back. Two threads can read the same old value and both write the same new value. One increment disappears and no error is raised.

![Without a lock threads A and B both read 10 and both write 11 so one bag is lost while with a lock B waits and writes 12](../images/csharp-the-lock-statement/race.png)

*A lost update without a lock and the fix with one*

> 💡 **Think of It Like This**
> 
> Think of a single key to a godown register. Whoever holds the key can open the book and write in it. Everyone else stands at the door until the key is handed back.
> 
> **The key is the lock object. Opening the book is entering the lock block. Standing at the door is a thread waiting. Handing the key back is leaving the block.**

---

## 2. Writing a lock

The syntax is short and the rules around it matter more.

### 2.1 The basic shape

```csharp
private readonly Lock _gate = new();
private int _bags;

public void AddBag()
{
    lock (_gate)
    {
        _bags++;
    }
}
```

Since .NET 9 the `Lock` type is the preferred lock object. Older code locks on a private `object` field and that still works.

### 2.2 Rules for the lock object

| Do | Avoid |
|---|---|
| Use a private readonly field | Locking on `this` which outside code can also lock |
| Use one lock object per piece of shared state | Locking on a string which may be shared across the app |
| Keep the block short | Calling slow I/O while holding the lock |
| Read and write shared data inside the lock | Reading the data outside and writing inside |

---

## 3. What lock Does Inside

The compiler expands a lock statement into calls that enter and exit a monitor.

1. On an `object` field it becomes `Monitor.Enter` then `Monitor.Exit` inside a `finally` block.
2. On a `Lock` field it calls `EnterScope` which is faster and clearer in intent.
3. The finally part means the lock is always released even when the block throws an exception.
4. The same thread may enter a lock it already holds because locks are reentrant.

You cannot use await inside a lock block. The compiler rejects it because the code after await may run on a different thread that does not own the lock.

---

## 4. Deadlocks

Two locks taken in different orders can freeze a program for good.

![Thread A holds the stock lock and wants the cash lock while thread B holds the cash lock and wants the stock lock so each waits forever](../images/csharp-the-lock-statement/deadlock.png)

*A deadlock from taking two locks in opposite order*

Avoid it by always taking locks in the same order everywhere in the code. Better still keep one lock per object and never call outside code while holding it.

---

## 5. A Full Demo Program

Four threads each log 25,000 bags and then two dispatches test a check and update under one lock. Run it with `dotnet run ledger.cs` on .NET 10 or newer.

```csharp
var ledger = new Ledger();
var counters = new List<Thread>();

for (int c = 0; c < 4; c++)
{
    var counter = new Thread(() =>
    {
        for (int i = 0; i < 25_000; i++)
        {
            ledger.AddBag();
        }
    });
    counters.Add(counter);
    counter.Start();
}

foreach (var counter in counters)
{
    counter.Join();
}

Console.WriteLine($"Bags counted: {ledger.Bags}");
Console.WriteLine($"Expected: {4 * 25_000}");
Console.WriteLine($"Dispatch 60000: {ledger.TryDispatch(60_000)}");
Console.WriteLine($"Dispatch 50000: {ledger.TryDispatch(50_000)}");
Console.WriteLine($"Bags left: {ledger.Bags}");

class Ledger
{
    private readonly Lock _gate = new();
    private int _bags;

    public int Bags
    {
        get
        {
            lock (_gate)
            {
                return _bags;
            }
        }
    }

    public void AddBag()
    {
        lock (_gate)
        {
            _bags++;
        }
    }

    public bool TryDispatch(int count)
    {
        lock (_gate)
        {
            if (_bags < count)
            {
                return false;
            }
            _bags -= count;
            return true;
        }
    }
}
```

The output is the same on every run because every access to the field is locked.

```plaintext
Bags counted: 100000
Expected: 100000
Dispatch 60000: True
Dispatch 50000: False
Bags left: 40000
```

1. Four threads call `AddBag` 25,000 times each and the lock makes every increment count.
2. The total is exactly 100000 which matches the expected value.
3. `TryDispatch` checks the stock and subtracts it inside one lock so no other thread can slip in between.
4. The first dispatch of 60000 succeeds and leaves 40000.
5. The second dispatch of 50000 fails because only 40000 remain.

Try these changes yourself.

- Remove the lock in AddBag and run it a few times to see totals below 100000.
- Change the lock field to a plain `object` and confirm the output stays the same.
- Add a method that moves bags between two ledgers and think about lock order.

---

## 6. Common Mistakes

These cause most locking bugs in real code.

- Locking on `this` or on a string or on a type object.
- Checking a value outside the lock and changing it inside.
- Holding a lock while waiting on the network or the disk.
- Taking two locks in different orders in different methods.
- Trying to await inside a lock block.

> **Golden Rule**
> 
> Lock on a private readonly object and keep the locked block small. Every read and write of the shared data must go through the same lock.

---

## 7. Interview Questions

Locking is a favourite interview topic for backend roles.

| Question | Short answer |
|---|---|
| What does lock compile to? | Monitor.Enter and Monitor.Exit in a try finally or Lock.EnterScope |
| Why not lock on this? | Outside code can lock the same object and cause deadlocks |
| Can you await inside lock? | No. The compiler gives an error |
| What is a deadlock? | Two threads each holding a lock the other needs |
| Is lock reentrant? | Yes. The owning thread can enter it again |

---

## 8. Quick Revision

Remember these points.

- A race condition loses updates when threads change shared data together.
- lock lets only one thread at a time into a block.
- Use a private readonly Lock or object field as the lock target.
- The lock is released in a finally so exceptions do not leave it held.
- Take locks in a fixed order to avoid deadlocks.

The next lesson **Interlocked Operations** shows a lighter way to update a single number safely without any lock.

