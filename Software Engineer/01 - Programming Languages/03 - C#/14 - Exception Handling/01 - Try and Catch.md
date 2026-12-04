# Try and Catch

*C# › Exception Handling*

Source: https://algorithmxlr8.io/languages/csharp/module-14-exception-handling/csharp-try-and-catch

An exception is an object that C# throws when something goes wrong while a program runs. A bad number format or a missing file or a division by zero all throw exceptions. A `try` block marks code that may fail and a `catch` block says what to do when it does.

![Code inside try runs and if nothing throws the program continues while a thrown exception jumps to the matching catch block and then the program carries on](../images/csharp-try-and-catch/overview.png)

*The path through try and catch*

This lesson shows how try and catch work and how C# picks the right catch block. You will see how exceptions travel from one method to its caller. You will also learn which exceptions are worth catching and which are better left alone.

---

## 1. The Problem Exceptions Solve

Without exception handling one bad input stops the whole program.

### 1.1 A story from Nalgonda

> 💡 **Step by Step**
> 
> - Lakshmi runs a sweet lime wholesale yard in Nalgonda and records each farmer delivery by weight.
> - Her clerk typed the weights into a sheet that a small C# tool read every evening.
> - One night a weight was typed as abc and the tool crashed before the totals were saved.
> - Her developer Srinivas wrapped the parsing in try and catch so a bad row is reported and the rest still count.

### 1.2 A safety net for one step

> 💡 **Think of It Like This**
> 
> Think of a trapeze act in a circus. The artist tries a risky jump. If the grip slips the net below catches them and the show goes on.
> 
> **The risky jump is the try block. The slip is the exception being thrown. The net is the catch block and the show going on is your program continuing.**

---

## 2. Writing try and catch

Put the risky code inside `try` and add one or more `catch` blocks after it.

```csharp
try
{
    int kg = int.Parse(text);
    Console.WriteLine(100 / kg);
}
catch (FormatException ex)
{
    Console.WriteLine($"Bad number: {ex.Message}");
}
catch (Exception ex)
{
    Console.WriteLine($"Something else failed: {ex.Message}");
}
```

### 2.1 How a catch block is chosen

C# checks the catch blocks from top to bottom and runs the first one whose type matches the thrown exception or is a base class of it. That is why specific types go first and `Exception` goes last. The compiler reports an error if a general catch hides a more specific one below it.

### 2.2 Common exception types

These are the ones you will meet most often.

| Exception | Typical cause |
|---|---|
| FormatException | int.Parse on text that is not a number |
| DivideByZeroException | Integer division by zero |
| NullReferenceException | Using a member of a variable that holds null |
| IndexOutOfRangeException | Reading past the end of an array |
| KeyNotFoundException | Reading a missing key from a dictionary |
| FileNotFoundException | Opening a file that does not exist |

Every exception object carries a `Message` and a `StackTrace` that shows where it was thrown. Log both when you handle an error you did not expect.

---

## 3. How Exceptions Travel

An exception does not have to be caught in the method that throws it.

![ParseLine throws and has no catch so the exception moves up to LoadStock and then to Main whose catch block runs](../images/csharp-try-and-catch/unwind.png)

*An exception moving up the call stack*

1. The runtime stops the current method at the line that threw.
2. It looks for a matching catch in that method and if there is none it leaves the method.
3. It repeats this for each caller in turn.
4. If no method catches it the program ends and prints the exception with its stack trace.

This lets you catch errors at a level that knows what to do about them such as the loop that processes each row.

---

## 4. Full Demo Program

This program reads four weight entries and handles two kinds of failure. It needs .NET 10 or newer as a single file.

```csharp
string[] entries = ["40", "abc", "0", "25"];
int totalKg = 0;

foreach (var entry in entries)
{
    try
    {
        int kg = int.Parse(entry);
        int perBag = 100 / kg;
        totalKg += kg;
        Console.WriteLine($"{entry}: ok, {perBag} per bag");
    }
    catch (FormatException)
    {
        Console.WriteLine($"{entry}: not a number");
    }
    catch (DivideByZeroException ex)
    {
        Console.WriteLine($"{entry}: {ex.Message}");
    }
}

Console.WriteLine($"total {totalKg} kg");
```

Save it as weights.cs and run `dotnet run weights.cs` to see this output.

```plaintext
40: ok, 2 per bag
abc: not a number
0: Attempted to divide by zero.
25: ok, 4 per bag
total 65 kg
```

1. The entry 40 parses fine and 100 divided by 40 is 2 in integer maths.
2. The entry abc makes `int.Parse` throw a FormatException so the first catch prints a message.
3. The entry 0 parses but the division throws and the second catch prints the built in message.
4. The line that adds to the total is skipped for both bad rows because the jump to catch happens first.
5. The loop keeps going so the total counts only 40 and 25.

Try these changes yourself.

- Add a null entry to the array and see which exception appears.
- Move the `catch (Exception)` block above the others and read the compiler error.
- Replace `int.Parse` with `int.TryParse` and remove the FormatException handler.

---

## 5. Common Mistakes

Bad exception handling hides bugs instead of fixing them.

- Writing an empty catch block that swallows errors so nobody ever learns about them.
- Catching `Exception` everywhere instead of the specific types you can handle.
- Using exceptions for normal flow when a check like TryParse would be enough.
- Catching a NullReferenceException instead of fixing the code that used a null value.

> **Golden Rule**
> 
> Catch only what you can handle at that point and log the rest. Never leave a catch block empty.

---

## 6. Interview Questions

These come up in almost every C# interview.

| Question | Short answer |
|---|---|
| What happens when no catch matches? | It moves to each caller in turn and ends the program if nobody catches it |
| In what order are catch blocks checked? | Top to bottom and the first matching type wins |
| Why put specific catches before Exception? | The general one would catch everything first and the compiler rejects that order |
| What is in an exception object? | A Message and a StackTrace and often an InnerException |
| When should you avoid exceptions? | For expected cases like bad user input where TryParse is cleaner |

---

## 7. Quick Revision

Keep these points in mind.

- A try block wraps code that might fail at run time.
- Catch blocks are checked in order and the first match runs.
- Unhandled exceptions travel up the call stack.
- Put specific exception types before the general one.
- Never swallow an exception silently.

The next lesson **The finally Block** shows how to run cleanup code whether or not an exception happens.

