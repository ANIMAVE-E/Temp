# The using Statement

*C# › Exception Handling*

Source: https://algorithmxlr8.io/languages/csharp/module-14-exception-handling/csharp-the-using-statement

The `using` statement makes sure an object that holds a resource is cleaned up when you are done with it. Files and network connections and database connections all need closing. A using statement calls `Dispose` for you even when an exception is thrown.

![A using declaration is lowered by the compiler into creating the object then a try block with your code and a finally block that calls Dispose](../images/csharp-the-using-statement/overview.png)

*What a using statement becomes*

This lesson covers the block form and the shorter declaration form of using. You will see the order in which several resources are released and how using works together with exceptions.

---

## 1. The Problem using Solves

Writing try and finally around every resource is repetitive and easy to forget.

### 1.1 A story from the Nilgiris

> 💡 **Step by Step**
> 
> - Anitha manages a tea estate in the Nilgiris where pickers weigh leaves at three collection points.
> - The weighing app opened a ledger file for each lot and closed it at the end of the method.
> - When a scale reading failed the method threw and the files stayed locked until the app restarted.
> - Her developer Joseph wrapped each ledger in a using declaration and the files now close on every path.

### 1.2 A library book

> 💡 **Think of It Like This**
> 
> Think of borrowing a book from a library with an automatic return chute at the exit door. However you leave the reading room the book drops back into the chute on your way out.
> 
> **The book is the resource. The reading room is the using scope. The return chute is Dispose being called automatically when the scope ends.**

---

## 2. Two Ways to Write using

Both forms work with any type that implements `IDisposable`.

### 2.1 The block form

The resource lives inside the braces and is disposed at the closing brace.

```csharp
using (var log = new Ledger("morning"))
{
    log.Write("picked 120 kg");
}
```

### 2.2 The declaration form

Since C# 8 you can drop the braces. The resource is disposed at the end of the enclosing scope which is usually the method.

```csharp
using var log = new Ledger("morning");
log.Write("picked 120 kg");
```

| Point | Block form | Declaration form |
|---|---|---|
| Disposed at | The closing brace of the using block | The end of the enclosing scope |
| Nesting | Adds a level of indentation each time | Stays flat |
| Best for | Releasing early in a long method | Most everyday code |

If the variable is null the compiler generated code skips the Dispose call so no NullReferenceException happens. For types that clean up asynchronously use `await using` which calls `DisposeAsync`.

---

## 3. Order of Disposal

Several using declarations in one scope are disposed in reverse order.

![Lot A opens then lot B opens and after weighing lot B is closed first and lot A is closed last](../images/csharp-the-using-statement/order.png)

*The last resource opened is the first one closed*

1. Each using declaration becomes its own try and finally nested inside the previous one.
2. The innermost finally belongs to the last declaration so it runs first.
3. This matters when one resource depends on another such as a reader that wraps a stream.

---

## 4. Full Demo Program

This program opens ledgers with both forms and then throws inside a using scope. It needs .NET 10 or newer.

```csharp
using (var log = new Ledger("morning"))
{
    log.Write("picked 120 kg");
}

Weigh();

try
{
    using var bad = new Ledger("evening");
    bad.Write("picked 90 kg");
    throw new InvalidOperationException("scale broke");
}
catch (InvalidOperationException ex)
{
    Console.WriteLine($"caught {ex.Message}");
}

static void Weigh()
{
    using var first = new Ledger("lot A");
    using var second = new Ledger("lot B");
    Console.WriteLine("weighing both lots");
}

class Ledger : IDisposable
{
    private readonly string name;

    public Ledger(string name)
    {
        this.name = name;
        Console.WriteLine($"open {name}");
    }

    public void Write(string line) => Console.WriteLine($"{name}: {line}");

    public void Dispose() => Console.WriteLine($"close {name}");
}
```

Save it as ledger.cs and run `dotnet run ledger.cs` to see this output.

```plaintext
open morning
morning: picked 120 kg
close morning
open lot A
open lot B
weighing both lots
close lot B
close lot A
open evening
evening: picked 90 kg
close evening
caught scale broke
```

1. The block form opens the morning ledger and closes it at the closing brace.
2. Inside `Weigh` lot A and lot B open in order and close in reverse when the method ends.
3. The evening ledger is a using declaration inside a try block.
4. The throw ends the try block so the ledger closes before the catch block prints its message.

Try these changes yourself.

- Remove the word `using` in front of the evening ledger and see that close evening never prints.
- Put the two lots in nested block form and check the output stays the same.
- Set a ledger variable to null in a using statement and confirm nothing crashes.

---

## 5. Common Mistakes

These slips leave resources open or close them too early.

- Returning a disposable object from inside a using scope so the caller gets a closed object.
- Forgetting using on a database connection and running out of pooled connections under load.
- Using the declaration form in a long method that holds a file lock far longer than needed.
- Calling Dispose by hand and then again through using when the type does not allow two calls.

> **Golden Rule**
> 
> Wrap every IDisposable you create in a using statement unless you hand it to someone else who owns it.

---

## 6. Interview Questions

These questions check that you know what using does under the hood.

| Question | Short answer |
|---|---|
| What does using compile into? | A try block with a finally that calls Dispose |
| Which types can be used in a using statement? | Types that implement IDisposable or IAsyncDisposable with await using |
| What is a using declaration? | The C# 8 form without braces that disposes at the end of the scope |
| In what order are several resources disposed? | Reverse order of creation |
| Does using still dispose when an exception is thrown? | Yes because the call sits in a finally block |

---

## 7. Quick Revision

Keep these points in mind.

- using calls Dispose automatically at the end of a scope.
- The block form ends at the brace and the declaration form ends with the scope.
- It compiles into try and finally so exceptions cannot skip cleanup.
- Several resources are disposed in reverse order.
- Use await using for async disposable types.

This completes Module 14. The next lesson **List of T** starts the collections module with the most used collection in C#.

