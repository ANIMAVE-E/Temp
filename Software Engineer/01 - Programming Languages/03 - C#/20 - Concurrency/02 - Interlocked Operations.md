# Interlocked Operations

*C# › Concurrency*

Source: https://algorithmxlr8.io/languages/csharp/module-20-concurrency/csharp-interlocked-operations

The `Interlocked` class performs simple updates on a shared number as one indivisible step. No other thread can see a half finished change. For a single counter it is much cheaper than a lock because the CPU does the work in one instruction.

![Four counter threads call Interlocked.Increment and each call becomes one atomic CPU instruction on the tickets value in memory](../images/csharp-interlocked-operations/overview.png)

*Interlocked turns an update into one atomic step*

This lesson covers Increment and Decrement and Add and Exchange and CompareExchange. You will build a compare and swap loop and learn when a lock is still the right tool.

---

## 1. The Problem Interlocked Solves

A lock works for a counter but it is heavy for such a tiny job.

### 1.1 A story from Tenali

> 💡 **Step by Step**
> 
> - Sravani runs a cinema hall in Tenali with four ticket counters that share one sales screen.
> - The app used a lock around every ticket count and the counters felt slow on release days.
> - Kiran replaced the lock with `Interlocked.Increment` for the ticket count and `Interlocked.Add` for the money.
> - The totals stayed exact and the screen kept up with the rush.

### 1.2 What atomic means

An atomic operation happens completely or not at all from the view of other threads. Modern CPUs offer special instructions that read and change and write a memory location in one step. Interlocked gives C# code direct access to them.

> 💡 **Think of It Like This**
> 
> Think of a token machine at a hospital counter. Each patient presses the button and gets the next number printed. Two patients pressing at once never get the same number because the machine handles one press fully before the next.
> 
> **The machine is the CPU instruction. Pressing the button is calling Interlocked.Increment. The printed number is the new value the method returns.**

---

## 2. The Main Methods

Every method takes the shared variable by `ref` so it can change it in place.

### 2.1 Method table

| Method | What it does | Returns |
|---|---|---|
| `Increment(ref x)` | Adds one | New value |
| `Decrement(ref x)` | Subtracts one | New value |
| `Add(ref x, n)` | Adds n | New value |
| `Exchange(ref x, v)` | Sets x to v | Old value |
| `CompareExchange(ref x, v, expected)` | Sets x to v only if x equals expected | Old value |

### 2.2 Reading the return value

Use the value the method returns rather than reading the variable again. Another thread may change the variable between your update and your next read.

---

## 3. Compare and Swap

CompareExchange is the building block for any update that Interlocked does not offer directly.

![Read the current value and compute the new value then CompareExchange swaps only if the value is unchanged and loops again when another thread changed it first](../images/csharp-interlocked-operations/cas.png)

*A compare and swap retry loop*

1. Read the current value into a local.
2. Work out the new value from that local.
3. Call CompareExchange with the new value and the value you read.
4. If it returns the value you read the swap happened and you are done.
5. If it returns something different another thread won so you start again.

This pattern is called lock free programming. It keeps threads moving even under heavy contention.

---

## 4. A Full Demo Program

Four counters sell tickets at Rs 150 each and then the program shows Exchange and CompareExchange. Run it with `dotnet run tickets.cs` on .NET 10 or newer.

```csharp
int tickets = 0;
long amount = 0;
var counters = new Thread[4];

for (int c = 0; c < counters.Length; c++)
{
    counters[c] = new Thread(() =>
    {
        for (int i = 0; i < 10_000; i++)
        {
            Interlocked.Increment(ref tickets);
            Interlocked.Add(ref amount, 150);
        }
    });
    counters[c].Start();
}

foreach (var counter in counters)
{
    counter.Join();
}

Console.WriteLine($"Tickets: {tickets}");
Console.WriteLine($"Amount: Rs {amount}");
Console.WriteLine($"After one refund: {Interlocked.Decrement(ref tickets)}");

int open = 1;
int old = Interlocked.Exchange(ref open, 0);
Console.WriteLine($"Counter was {old} and is now {open}");

int best = 500;
int seen = Interlocked.CompareExchange(ref best, 700, 500);
Console.WriteLine($"First swap saw {seen} and best is {best}");
seen = Interlocked.CompareExchange(ref best, 900, 500);
Console.WriteLine($"Second swap saw {seen} and best is {best}");
Console.WriteLine($"Max after CAS loop: {UpdateMax(ref best, 820)}");

static int UpdateMax(ref int target, int candidate)
{
    while (true)
    {
        int current = Volatile.Read(ref target);
        if (candidate <= current)
        {
            return current;
        }
        if (Interlocked.CompareExchange(ref target, candidate, current) == current)
        {
            return candidate;
        }
    }
}
```

The output is fixed because every shared update is atomic.

```plaintext
Tickets: 40000
Amount: Rs 6000000
After one refund: 39999
Counter was 1 and is now 0
First swap saw 500 and best is 700
Second swap saw 700 and best is 700
Max after CAS loop: 820
```

1. Four threads each sell 10,000 tickets so the count is 40000 and the money is 40000 times 150.
2. Decrement returns the new value 39999 after one refund.
3. Exchange sets open to 0 and returns the old value 1.
4. The first CompareExchange expects 500 and finds 500 so best becomes 700.
5. The second expects 500 but finds 700 so nothing changes and it returns 700.
6. `UpdateMax` raises best to 820 with a retry loop.

Try these changes yourself.

- Replace Increment with `tickets++` and run it a few times.
- Call `UpdateMax(ref best, 650)` and predict the result.
- Use `Interlocked.Exchange` to reset the amount to zero and print the old total.

---

## 5. Interlocked or lock

Interlocked protects one value at a time and nothing more.

![When the shared state is one number or one reference use Interlocked and when several fields must change together use lock](../images/csharp-interlocked-operations/choose.png)

*Picking between Interlocked and lock*

If the ticket count and the money must always match each other then two separate Interlocked calls are not enough. Another thread could read between them. A lock around both updates keeps them consistent.

---

## 6. Common Mistakes

Interlocked is simple yet easy to misuse.

- Calling Increment and then reading the field again instead of using the return value.
- Using two Interlocked calls when the two values must change together.
- Mixing Interlocked updates with plain writes to the same field.
- Forgetting to retry when CompareExchange returns a different value.
- Reaching for Interlocked on a struct or a string since it only works on numbers and references.

> **Golden Rule**
> 
> Use Interlocked for one shared number or reference. Use the value it returns and fall back to a lock when several values must change as one.

---

## 7. Interview Questions

These test your grasp of lock free code.

| Question | Short answer |
|---|---|
| Why is Interlocked faster than lock? | It uses a single atomic CPU instruction with no waiting queue |
| What does Exchange return? | The old value before the swap |
| What does CompareExchange do? | Sets a new value only if the current value matches the expected one |
| What is a CAS loop? | Read then compute then CompareExchange and retry when another thread won |
| When is Interlocked not enough? | When several fields must change together |

---

## 8. Quick Revision

Remember these points.

- Interlocked updates one shared value atomically.
- Increment and Decrement and Add return the new value.
- Exchange and CompareExchange return the old value.
- A CAS loop retries until its swap succeeds.
- Use a lock when several values must stay in step.

The next lesson **SemaphoreSlim** shows how to let a limited number of tasks into a section at once and how to wait for it with await.

