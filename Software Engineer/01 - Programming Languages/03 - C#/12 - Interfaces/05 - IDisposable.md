# IDisposable

*C# › Interfaces*

Source: https://algorithmxlr8.io/languages/csharp/module-12-interfaces/csharp-idisposable

`IDisposable` is the interface for objects that hold something the garbage collector does not manage well. Files and network sockets and database connections are common examples. It has one method `Dispose` that releases the resource right away.

![A using declaration opens a Weighbridge that holds a file or socket or connection and when the scope ends or an exception happens Dispose runs and releases the resource](../images/csharp-idisposable/overview.png)

*using makes sure Dispose always runs*

This lesson explains why Dispose is needed and how to implement it. You will use the `using` statement and the shorter using declaration. You will also see the order in which several objects are disposed.

---

## 1. Why IDisposable Exists

The garbage collector frees memory but it does not know when a file or connection should close. It may run seconds or minutes later while the resource stays locked.

### 1.1 A story from Mandya

> 💡 **Step by Step**
> 
> - Kavya runs the weighbridge at a sugar factory in Mandya and Chandru writes the software that logs every truck.
> - Each log opened a serial port connection to the scale and the code never closed it.
> - After a busy morning no new connection could open and trucks queued at the gate.
> - He made the class implement IDisposable and wrapped each use in `using` so the port always closes.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of borrowing a key to the weighbridge cabin. The cleaner will eventually collect forgotten keys at night. Meanwhile the next operator is locked out and waiting.
> 
> **The key is the resource. Returning it as soon as you finish is calling Dispose. The night cleaner is the garbage collector that comes too late.**

---

## 2. Implementing IDisposable

A disposable class follows a few simple rules.

| Rule | Reason |
|---|---|
| Release the resource inside Dispose | That is the whole purpose of the method |
| Make Dispose safe to call twice | Callers may dispose more than once by mistake |
| Track a disposed flag | Later calls can detect use after dispose |
| Throw ObjectDisposedException on use after dispose | Fails fast instead of silently misbehaving |
| Dispose objects you own | A class holding a disposable field should be disposable too |

Most classes only wrap other disposable objects and need just this simple pattern. Classes that hold raw operating system handles should use `SafeHandle` instead of writing a finalizer. A finalizer runs on a background thread at an unknown time and slows the garbage collector. With SafeHandle the runtime takes care of that edge case for you.

---

## 3. The using Statement

`using` calls Dispose for you even when an exception is thrown.

```csharp
var gate = new Weighbridge("Gate 1");
try
{
    gate.Weigh(12);
}
finally
{
    gate?.Dispose();
}
```

This is roughly what the compiler produces for a using block. The `finally` part runs whether the try part succeeds or fails with an exception.

### 3.1 using declarations

Since C# 8 you can write `using var a = ...;` without braces. The object is disposed at the end of the enclosing scope such as the end of a method. This keeps code flat when a method opens several resources one after another.

![Gate 2A and Gate 2B are opened in order and at the end of the method Gate 2B is disposed first and then Gate 2A](../images/csharp-idisposable/order.png)

*Several using declarations are disposed in reverse order*

1. Objects are disposed in the reverse order of creation.
2. The last one opened may depend on earlier ones so it closes first.
3. For async resources use `await using` with `IAsyncDisposable`.

---

## 4. Full Demo Program

This program opens and closes weighbridge gates. It needs .NET 10 or newer to run with `dotnet run weigh.cs`.

```csharp
using (var gate = new Weighbridge("Gate 1"))
{
    gate.Weigh(12);
    gate.Weigh(15);
}
Console.WriteLine("After using block");

Ledger();
Console.WriteLine("After Ledger");

var scale = new Weighbridge("Gate 3");
scale.Dispose();
scale.Dispose();
try
{
    scale.Weigh(5);
}
catch (ObjectDisposedException)
{
    Console.WriteLine("Gate 3 is closed");
}

static void Ledger()
{
    using var a = new Weighbridge("Gate 2A");
    using var b = new Weighbridge("Gate 2B");
    a.Weigh(9);
    b.Weigh(11);
    Console.WriteLine("End of Ledger body");
}

class Weighbridge : IDisposable
{
    private readonly string name;
    private bool disposed;
    private int total;

    public Weighbridge(string name)
    {
        this.name = name;
        Console.WriteLine($"Open {name}");
    }

    public void Weigh(int tonnes)
    {
        ObjectDisposedException.ThrowIf(disposed, this);
        total += tonnes;
        Console.WriteLine($"{name} weighed {tonnes} t");
    }

    public void Dispose()
    {
        if (disposed)
        {
            return;
        }
        disposed = true;
        Console.WriteLine($"Close {name} total {total} t");
    }
}
```

The output is below.

```plaintext
Open Gate 1
Gate 1 weighed 12 t
Gate 1 weighed 15 t
Close Gate 1 total 27 t
After using block
Open Gate 2A
Open Gate 2B
Gate 2A weighed 9 t
Gate 2B weighed 11 t
End of Ledger body
Close Gate 2B total 11 t
Close Gate 2A total 9 t
After Ledger
Open Gate 3
Close Gate 3 total 0 t
Gate 3 is closed
```

1. The using block closes Gate 1 right after its two weighings with a total of 27 tonnes.
2. In Ledger the two using declarations close at the end of the method in reverse order.
3. Gate 2B closes before Gate 2A even though it opened later.
4. Calling Dispose twice on Gate 3 prints the close line only once.
5. Weighing on a disposed gate throws ObjectDisposedException which the demo catches.

Try these changes yourself.

- Throw an exception inside the using block and check that Gate 1 still closes.
- Remove the disposed check in Dispose and call it twice.
- Add a third using declaration to Ledger and predict the close order.

---

## 5. Common Mistakes

Resource leaks are common and hard to spot.

- Forgetting `using` on files and database connections.
- Disposing an object that another part of the code still uses.
- Writing a finalizer when a SafeHandle or a simple Dispose is enough.
- Returning a disposable object from a using block and using it after disposal.

> **Golden Rule**
> 
> If a type implements IDisposable wrap it in using unless another object clearly owns it.

---

## 6. Interview Questions

A common topic in .NET interviews.

| Question | Short answer |
|---|---|
| What is IDisposable for? | Releasing unmanaged resources at a known time |
| What does the using statement compile to? | A try and finally block that calls Dispose |
| In what order are using declarations disposed? | Reverse order of creation |
| Should Dispose be safe to call twice? | Yes. Later calls should do nothing |
| What is the async version? | IAsyncDisposable with await using |

---

## 7. Quick Revision

Remember these points.

- IDisposable has one method Dispose for releasing resources.
- The garbage collector does not close files or connections on time.
- using calls Dispose even when an exception is thrown.
- using declarations dispose in reverse order at the end of the scope.
- Make Dispose safe to call more than once.

This completes Module 12. The next lesson **Structs** starts Module 13 and introduces value types you can define yourself.

