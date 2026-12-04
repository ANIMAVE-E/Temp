# Console.WriteLine

*C# › Input and Output*

Source: https://algorithmxlr8.io/languages/csharp/module-4-input-and-output/csharp-console-writeline

You have already used `Console.WriteLine` in every lesson so far. It looks simple but it does a fair amount of work. It accepts any type and turns it into text and adds a line break and sends the result to the standard output stream. Knowing how it does this explains some odd output you will meet.

![Any value such as 1250 goes to Console.WriteLine which calls ToString and sends the text plus a new line to the standard output stream that the terminal shows](../images/csharp-console-writeline/overview.png)

*What Console.WriteLine does with a value*

This lesson covers what WriteLine prints for each kind of value and how composite format placeholders work. You will also learn the difference between standard output and standard error.

---

## 1. Output Is the First Interface

Before a program has a web page or an app screen it talks through the console.

### 1.1 A story from Bhandara

> 💡 **Step by Step**
> 
> - Tushar runs a rice trading firm in Bhandara and checks stock with a small console tool.
> - One morning the tool printed System.Int32[] where he expected a list of bag weights.
> - His developer Ashwini explained that WriteLine prints the type name for arrays.
> - She also moved warnings to the error stream so the daily report file stayed clean.

### 1.2 One method many overloads

WriteLine has versions for string and int and double and bool and char and object and more. The compiler picks the best match for the argument. In the end every version produces text.

> 💡 **Think of It Like This**
> 
> Think of the announcement desk at a bus stand. Someone hands in a note or a ticket number or a bus registration. The announcer turns each one into spoken words and reads it out followed by a pause.
> 
> **The things handed in are values of different types. Turning them into words is ToString. The spoken line is the text. The pause after each announcement is the line break that WriteLine adds.**

---

## 2. What Gets Printed

WriteLine calls ToString on whatever you pass and the result depends on the type.

![Numbers and bools and chars and strings print their value while records print their name and properties and arrays and plain classes print only the type name and null prints an empty line](../images/csharp-console-writeline/tostring.png)

*What ToString gives for each kind of value*

| You pass | You see |
|---|---|
| 1250 | 1250 |
| 42.5 | 42.5 |
| true | True with a capital T |
| An int array | System.Int32[] |
| A record Order | Order { Item = Basmati, Bags = 40 } |
| An object of a plain class Ledger | Ledger |
| A null string | An empty line |

To print the items of an array join them first with `string.Join(", ", weights)`. Collections get their own module later.

---

## 3. Composite Formatting

WriteLine can take a format string with numbered placeholders followed by the values.

```csharp
Console.WriteLine("Bags: {0} Price: {1}", 40, 1250);
```

- `{0}` is replaced by the first value after the format string and `{1}` by the second.
- A placeholder can appear more than once.
- A placeholder number with no matching value throws a FormatException at run time.
- The next lesson shows string interpolation which is usually easier to read.

---

## 4. Output and Error Streams

A console program has two output streams.

![Your program writes normal output to Console.Out which can be redirected to out.txt while Console.Error carries warnings and errors that still show in the terminal](../images/csharp-console-writeline/streams.png)

*Standard output and standard error*

When someone redirects output to a file with > only Console.Out goes into the file. Messages written with `Console.Error.WriteLine` still appear on screen. This keeps reports clean and warnings visible.

---

## 5. A Demo at the Rice Firm

This program prints many kinds of values. It needs .NET 10 or newer to run as a single file.

```csharp
Console.WriteLine("Bhandara Rice Traders");
Console.WriteLine(1250);
Console.WriteLine(42.5);
Console.WriteLine(true);
Console.WriteLine('A');
Console.WriteLine();
Console.WriteLine("Bags: {0} Price: {1}", 40, 1250);
Console.WriteLine("{0} sold {0} bags", 3);

int[] weights = [25, 50];
Console.WriteLine(weights);
Console.WriteLine(new Order("Basmati", 40));
Console.WriteLine(new Ledger());

string? missing = null;
Console.WriteLine(missing);
Console.Write("Line one\nLine two\n");
Console.Error.WriteLine("Warning: low stock");

record Order(string Item, int Bags);
class Ledger { }
```

Save it as traders.cs and run `dotnet run traders.cs`. The terminal shows the output below.

```plaintext
Bhandara Rice Traders
1250
42.5
True
A

Bags: 40 Price: 1250
3 sold 3 bags
System.Int32[]
Order { Item = Basmati, Bags = 40 }
Ledger

Line one
Line two
Warning: low stock
```

1. Text and numbers and the bool and the char print as values. The bool prints as True.
2. An empty `WriteLine()` prints a blank line.
3. The two format strings fill their placeholders. {0} appears twice in the second one.
4. The array prints its type name System.Int32[].
5. The record prints its name and properties while the plain class prints only Ledger.
6. The null string gives an empty line too.
7. `\n` inside Write starts new lines by hand.
8. The warning goes to the error stream but still shows in the terminal.

Try these changes yourself.

- Print the weights with `string.Join` in place of the array.
- Run with `dotnet run traders.cs > out.txt` and see which line stays on screen.
- Use {2} in a format string with only two values and read the error.

---

## 6. Common Mistakes

New developers hit these often.

- Printing an array or list and getting a type name.
- Expecting a bool to print in small letters.
- Writing errors to standard output so they end up mixed into report files.
- Building output with many + operators when a format string or interpolation is clearer.

> **Golden Rule**
> 
> WriteLine prints whatever ToString returns. When the output looks strange check what ToString does for that type.

---

## 7. Interview Questions

Basic output questions still show up in screening rounds.

| Question | Answer |
|---|---|
| What does WriteLine print for an int array? | System.Int32[] because arrays use the default ToString |
| Difference between Write and WriteLine? | WriteLine adds a line break after the text |
| What is {0} in a format string? | A placeholder for the first value after the format |
| Where should error messages go? | Console.Error so they stay out of redirected output |
| What prints for a null string? | An empty line |

---

## 8. Quick Revision

Remember these points.

- WriteLine turns any value into text with ToString.
- Records print their properties and arrays print a type name.
- Numbered placeholders fill from the values that follow.
- Console.Error is a separate stream for problems.
- An empty WriteLine prints a blank line.

The next lesson **String Interpolation** shows the modern way to put values inside text.

