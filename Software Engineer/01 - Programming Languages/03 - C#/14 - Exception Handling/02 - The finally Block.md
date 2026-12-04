# The finally Block

*C# › Exception Handling*

Source: https://algorithmxlr8.io/languages/csharp/module-14-exception-handling/csharp-the-finally-block

A `finally` block holds code that must run after a `try` block no matter how the try block ends. It runs when the code succeeds and when an exception is caught and even when the exception is not caught at that level. That makes it the natural home for cleanup such as closing files or releasing locks.

![Whether the try block finishes normally or throws with or without a catch or hits a return the finally block always runs](../images/csharp-the-finally-block/overview.png)

*Every path out of try goes through finally*

This lesson shows where finally fits and the exact order in which things run. You will see how it behaves with a return inside try and with an exception that leaves the method. You will also learn the rare cases where finally does not run.

---

## 1. The Problem finally Solves

Cleanup code placed after a try block is skipped whenever an exception happens.

### 1.1 A story from Namakkal

> 💡 **Step by Step**
> 
> - Revathi runs a poultry farm in Namakkal that sends egg trays to lorries every morning.
> - Her loading tool opened a shed door controller and closed it at the end of the method.
> - When a tray label was misprinted the method threw before the close line and the shed stayed open for hours.
> - Her developer Senthil moved the close call into a finally block and the door now shuts on every path.

### 1.2 Locking up whatever happens

> 💡 **Think of It Like This**
> 
> Think of a shopkeeper who pulls down the shutter every night. A good day or a bad day or a day cut short by rain all end with the shutter coming down.
> 
> **The working day is the try block. A bad day is an exception. Pulling down the shutter is the finally block that runs on every kind of day.**

---

## 2. Writing a finally Block

A finally block comes after the try block and after any catch blocks.

```csharp
var door = OpenShed();
try
{
    LoadTrays(door);
}
catch (FormatException ex)
{
    Console.WriteLine(ex.Message);
}
finally
{
    door.Close();
}
```

### 2.1 Allowed shapes

You can combine the three blocks in a few ways.

| Shape | When to use it |
|---|---|
| try and catch | Handle an error and carry on |
| try and finally | Clean up but let the caller handle the error |
| try and catch and finally | Handle some errors and always clean up |

A try block alone is not allowed. It needs at least one catch block or a finally block.

### 2.2 Rules inside finally

You cannot write a `return` statement inside a finally block and you cannot jump out of it with `break` or `goto`. Keep the code short and avoid anything that may throw because a new exception from finally replaces the original one.

---

## 3. Order of Execution

When an exception leaves a method the finally block of that method runs before the caller's catch block.

![Inside Ship the code prints lorry started then throws and the finally block prints logbook saved before the catch block in the caller prints the message](../images/csharp-the-finally-block/order.png)

*Cleanup happens ahead of the outer catch*

1. The runtime first looks up the call stack to find a catch that matches.
2. It then runs every finally block between the throw and that catch from the inside out.
3. Only after that does the matching catch block run.
4. With a return inside try the return value is computed first and finally runs before control goes back.

---

## 4. Full Demo Program

This program runs finally blocks after a success and after a caught error and after an error that leaves the method. It needs .NET 10 or newer.

```csharp
Console.WriteLine(Load("tray 30"));
Console.WriteLine(Load("tray x"));
Console.WriteLine(Count());

try
{
    Ship();
}
catch (InvalidOperationException ex)
{
    Console.WriteLine($"caught: {ex.Message}");
}

static string Load(string label)
{
    Console.WriteLine($"open shed for {label}");
    try
    {
        int eggs = int.Parse(label.Split(' ')[1]);
        return $"loaded {eggs} eggs";
    }
    catch (FormatException)
    {
        return "bad label";
    }
    finally
    {
        Console.WriteLine("close shed");
    }
}

static int Count()
{
    int n = 1;
    try
    {
        return n;
    }
    finally
    {
        n = 99;
    }
}

static void Ship()
{
    try
    {
        Console.WriteLine("lorry started");
        throw new InvalidOperationException("tyre burst");
    }
    finally
    {
        Console.WriteLine("lorry logbook saved");
    }
}
```

Save it as eggs.cs and run `dotnet run eggs.cs` to see this output.

```plaintext
open shed for tray 30
close shed
loaded 30 eggs
open shed for tray x
close shed
bad label
1
lorry started
lorry logbook saved
caught: tyre burst
```

1. For tray 30 the return value is ready but close shed prints before the caller prints the loaded line.
2. For tray x the parse throws and the catch returns bad label and close shed still prints first.
3. `Count` returns 1 because the return value was copied before finally changed `n` to 99.
4. `Ship` has no catch so its finally prints the logbook line before the caller catches the error.

Try these changes yourself.

- Make `Count` return a `List<int>` and add an item inside finally to see a reference change survive.
- Throw a second exception inside the finally of `Ship` and see which message is caught.
- Remove the outer try and catch and watch the finally line still print before the crash report.

---

## 5. Common Mistakes

These slips make cleanup code unreliable.

- Putting cleanup after the try block instead of inside the finally block.
- Throwing from finally and hiding the original exception.
- Expecting finally to change a returned value type after the return value is computed.
- Assuming finally runs when the process is killed or `Environment.FailFast` is called which it does not.

> **Golden Rule**
> 
> Put every must run cleanup step in finally and keep that block small and safe so it cannot fail.

---

## 6. Interview Questions

Interviewers like tricky finally questions.

| Question | Short answer |
|---|---|
| Does finally run if try has a return? | Yes and it runs before control leaves the method |
| Can you return from inside finally? | No and the compiler reports an error |
| Does finally run when no catch matches? | Yes before the exception moves on to the caller |
| When does finally not run? | When the process is killed or FailFast is called or the thread never leaves the try |
| Is try with only finally allowed? | Yes it cleans up and lets the caller handle the error |

---

## 7. Quick Revision

Keep these points ready.

- A finally block runs on every normal exit path out of the try block.
- When an error leaves the method finally runs first and the outer catch runs after it.
- A return value is fixed before finally runs.
- A return statement inside finally does not compile.
- Keep finally short so it never fails.

The next lesson **Throwing Exceptions** shows how your own code can signal errors the right way.

