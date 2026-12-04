# The Dispose Pattern

*C# › Memory Management*

Source: https://algorithmxlr8.io/languages/csharp/module-22-memory-management/csharp-the-dispose-pattern

The garbage collector frees memory but it knows nothing about files and sockets and database connections. Types that hold such resources implement `IDisposable` with one method named `Dispose`. The `using` statement calls it for you at the right moment.

![A GinLog opens a file handle and when the using block ends or throws Dispose is called at once and releases the handle while without using the handle waits for the GC](../images/csharp-the-dispose-pattern/overview.png)

*using releases a resource as soon as the block ends*

This lesson shows how to write and use a disposable type. You will see the order in which nested resources are closed and how to guard against use after dispose. You will also meet the full pattern with a finalizer and the async version.

---

## 1. The Problem Dispose Solves

Memory is plentiful but file handles and connections are scarce.

### 1.1 A story from Wardha

> 💡 **Step by Step**
> 
> - Pallavi runs a cotton ginning unit in Wardha where a small app logs each pressed bale to a file.
> - The app opened the log file for every bale and never closed it.
> - By mid afternoon the system refused to open more files and the app crashed.
> - Nilesh wrapped the log in a using block and the file closed after every bale.

### 1.2 The GC is not enough

The GC runs when memory is short and not when handles are short. A file left open may stay locked for minutes. Dispose gives you a predictable moment to release it.

> 💡 **Think of It Like This**
> 
> Think of borrowing a weighing scale from the market committee. You sign it out and must return it the moment you finish so the next trader can use it. Waiting for the committee to come and collect it at night blocks everyone.
> 
> **The scale is the resource. Signing it out is the constructor. Returning it is Dispose. The using block is the rule that makes you return it on the way out.**

---

## 2. using in Practice

C# offers two forms of using.

### 2.1 The two forms

| Form | When Dispose runs |
|---|---|
| `using (var x = ...) { }` | At the closing brace of that block |
| `using var x = ...;` | At the end of the enclosing scope |
| `await using var x = ...;` | Calls DisposeAsync at the end of the scope |

Both forms compile to a try block with Dispose inside its `finally` part. So the resource is released even when an exception escapes.

### 2.2 Disposal order

Resources are disposed in the reverse order they were created.

![Bale log opens first and Scale port opens second so at the end of the using block Scale port closes first and Bale log closes second](../images/csharp-the-dispose-pattern/order.png)

*Nested resources close in reverse order*

---

## 3. Writing a Disposable Type

A sealed class that owns managed resources needs only a simple Dispose.

1. Implement IDisposable and release your resources inside Dispose.
2. Keep a flag so that calling Dispose twice does nothing the second time.
3. Throw ObjectDisposedException when a method is called after Dispose.
4. Dispose any disposable fields that your type owns.

### 3.1 The full pattern

A type that holds a raw native handle directly adds a finalizer as a safety net.

![Dispose from your code calls Dispose of bool with true and the finalizer from the GC calls it with false and managed objects are freed only when true while native handles are freed in both cases](../images/csharp-the-dispose-pattern/full.png)

*The full dispose pattern with a finalizer*

```csharp
protected virtual void Dispose(bool disposing)
{
    if (_disposed) return;
    if (disposing) _stream.Dispose();
    CloseNativeHandle();
    _disposed = true;
}

public void Dispose()
{
    Dispose(true);
    GC.SuppressFinalize(this);
}

~RawPort() => Dispose(false);
```

Most modern code wraps native handles in `SafeHandle` and never writes a finalizer. Use the full pattern only when you hold a raw handle or design a base type for others.

---

## 4. A Full Demo Program

This program opens nested logs and disposes one twice and then uses an async disposable. Run it with `dotnet run ginning.cs` on .NET 10 or newer.

```csharp
using (var log = new GinLog("Bale log"))
{
    log.Write("Bale 1 pressed");
    using var scale = new GinLog("Scale port");
    scale.Write("Weight 170 kg");
}
Console.WriteLine("After the using block");

var report = new GinLog("Report file");
report.Dispose();
report.Dispose();
try
{
    report.Write("late line");
}
catch (ObjectDisposedException ex)
{
    Console.WriteLine($"Error: {ex.ObjectName} is closed");
}

await using (var upload = new CloudUpload())
{
    Console.WriteLine("Uploading bales");
}

sealed class GinLog : IDisposable
{
    private readonly string _name;
    private bool _disposed;

    public GinLog(string name)
    {
        _name = name;
        Console.WriteLine($"Open {_name}");
    }

    public void Write(string text)
    {
        if (_disposed)
        {
            throw new ObjectDisposedException(_name);
        }
        Console.WriteLine($"{_name}: {text}");
    }

    public void Dispose()
    {
        if (_disposed)
        {
            return;
        }
        _disposed = true;
        Console.WriteLine($"Close {_name}");
    }
}

sealed class CloudUpload : IAsyncDisposable
{
    public async ValueTask DisposeAsync()
    {
        await Task.Delay(10);
        Console.WriteLine("Upload connection closed");
    }
}
```

The output is fixed.

```plaintext
Open Bale log
Bale log: Bale 1 pressed
Open Scale port
Scale port: Weight 170 kg
Close Scale port
Close Bale log
After the using block
Open Report file
Close Report file
Error: Report file is closed
Uploading bales
Upload connection closed
```

1. The using declaration for Scale port ends with the inner block so it closes before Bale log.
2. The line after the block prints only once both logs are closed.
3. The second Dispose call on the report does nothing because of the flag.
4. Writing after Dispose throws ObjectDisposedException with the report name.
5. `await using` calls DisposeAsync after the upload line.

Try these changes yourself.

- Throw an exception inside the first block and check that both logs still close.
- Remove the disposed flag and call Dispose twice.
- Turn the outer using block into a using declaration and see when Bale log closes.

---

## 5. Common Mistakes

These leaks are easy to miss in code review.

- Creating a disposable without using and never calling Dispose.
- Throwing from Dispose when it is called a second time.
- Writing a finalizer for a class that holds only managed objects.
- Disposing an object that someone else owns such as an injected HttpClient.
- Forgetting await using for types that only implement IAsyncDisposable.

> **Golden Rule**
> 
> Wrap every disposable you create in using. Make Dispose safe to call more than once and add a finalizer only for raw native handles.

---

## 6. Interview Questions

Dispose questions appear in most C# interviews.

| Question | Short answer |
|---|---|
| Why IDisposable if there is a GC? | The GC frees memory but not files or sockets or connections |
| What does using compile to? | A try block with Dispose called in finally |
| Why call GC.SuppressFinalize? | The object is already cleaned up so the finalizer is not needed |
| What does the disposing flag mean? | True when called from Dispose and false when called from the finalizer |
| In what order are nested usings disposed? | Reverse order of creation |

---

## 7. Quick Revision

Remember these points.

- IDisposable releases resources the GC does not manage.
- using calls Dispose at the end of a block or scope even on errors.
- Nested resources are disposed in reverse order.
- Dispose should be safe to call twice.
- Use await using for IAsyncDisposable types.

This completes Module 22. The next lesson **Unit Testing with xUnit** starts the testing module with your first automated tests.

