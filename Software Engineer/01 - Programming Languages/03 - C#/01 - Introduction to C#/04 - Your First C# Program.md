# Your First C# Program

*C# › Introduction to C#*

Source: https://algorithmxlr8.io/languages/csharp/module-1-introduction-to-csharp/csharp-your-first-csharp-program

Every C# journey starts with a program that prints something. A tiny program already teaches a lot about how C# reads your code. You learn about statements and methods and semicolons and how text reaches the terminal.

![A file with eight statements goes through the compiler which checks every line and then the statements run top to bottom and print six lines or the build fails on a mistake](../images/csharp-your-first-csharp-program/overview.png)

*What happens when you run your first program*

In this lesson you will write a small bill printer for a tea stall and read every line of it. You will learn the difference between Write and WriteLine and see what happens when you forget a semicolon.

---

## 1. A Small Real Task

A first program is easiest to remember when it does a real job.

### 1.1 A story from Agartala

> 💡 **Step by Step**
> 
> - Debashis runs a small tea stall near the hill road in Agartala.
> - He writes every bill by hand and sometimes adds the numbers wrong when the stall is busy.
> - His niece Moumita is learning C# in college and offers to print bills from a laptop.
> - Her first program prints the stall name and each item and the total in under ten lines.

### 1.2 Why start this small

A small program has nothing to hide behind. Each line does one visible thing. When the output is wrong you know exactly which line to look at.

> 💡 **Think of It Like This**
> 
> Think of a recipe card pinned in a canteen kitchen. Each line is one instruction. The cook follows the card from top to bottom and does not skip ahead.
> 
> **Your .cs file is the recipe card. Each statement is one instruction on the card. The full stop at the end of each instruction is the semicolon. The cook who follows the card in order is the .NET runtime.**

---

## 2. The Parts of One Statement

A statement is one complete instruction and it ends with a semicolon.

![Console is a class and WriteLine is its method and the argument sits in brackets and a semicolon ends the statement which prints the stall name](../images/csharp-your-first-csharp-program/anatomy.png)

*The parts of one printing statement*

| Part | Meaning |
|---|---|
| Console | A class in the base library that talks to the terminal |
| Dot | Reaches a member that belongs to the class |
| WriteLine | A method that prints a value and then moves to a new line |
| Brackets with a value | The argument that the method should print |
| Semicolon | Marks the end of the statement |

Text inside double quotes is a string literal. C# prints it exactly as written. Numbers and sums without quotes are worked out first and then printed.

### 2.1 C# is case sensitive

`Console` and `console` are different names. Only the first one exists. Typing `writeline` in lower case gives a compile error too.

---

## 3. The Tea Stall Bill

Here is the complete program. It needs .NET 10 or newer to run as a single file.

```csharp
Console.WriteLine("Hill View Tea Corner");
Console.WriteLine("Bill for table 4");
Console.Write("Tea x 2 = ");
Console.WriteLine(2 * 15);
Console.Write("Samosa x 3 = ");
Console.WriteLine(3 * 12);
Console.WriteLine("Total = " + (2 * 15 + 3 * 12));
Console.WriteLine("Thank you!");
```

Save it as bill.cs and run `dotnet run bill.cs`. You will see this output.

```plaintext
Hill View Tea Corner
Bill for table 4
Tea x 2 = 30
Samosa x 3 = 36
Total = 66
Thank you!
```

1. The first two statements print fixed text and each ends its own line.
2. `Console.Write` prints the label and keeps the cursor on that line.
3. `Console.WriteLine(2 * 15)` works out 30 and prints it right after the label.
4. The samosa lines follow the same pattern and print 36.
5. `"Total = " + (2 * 15 + 3 * 12)` adds the numbers inside the brackets first to get 66 and then joins it to the text.
6. The last statement prints the thank you line.

Eight statements produced six lines because two Write calls shared a line with the WriteLine after them.

---

## 4. Write and WriteLine

The only difference is where the cursor ends up.

![Console.Write prints the label and the cursor stays on the line then Console.WriteLine prints 30 and moves the cursor down so the next output starts on a fresh line](../images/csharp-your-first-csharp-program/cursor.png)

*How Write and WriteLine move the cursor*

Use Write when you want to build one line in pieces. Use WriteLine when the line is complete. Calling `Console.WriteLine()` with nothing inside prints an empty line.

---

## 5. When the Compiler Says No

Remove the semicolon from the second line and run the file again. The build stops and nothing is printed.

```plaintext
bill.cs(2,38): error CS1002: ; expected
```

1. The file name and the numbers in brackets give the line and column.
2. CS1002 is the error code that you can look up online.
3. The message tells you exactly what the compiler expected.

C# checks the whole file before running any of it. One error means zero output even for the lines that were correct.

Try these changes yourself.

- Add a line for two biscuit packets at 10 rupees each and update the total.
- Change the first `Console.Write` into `Console.WriteLine` and see how the layout changes.
- Type `console` in lower case and read the error message.

---

## 6. Common Mistakes

Almost every beginner makes these in week one.

- Forgetting the semicolon at the end of a statement.
- Writing `console` or `Writeline` in the wrong letter case by mistake.
- Using single quotes for text. Single quotes hold one character only.
- Writing `"Total = " + 30 + 36` and getting Total = 3036 because the text came first.

> **Golden Rule**
> 
> Read the first compiler error carefully and fix it before you look at the rest. Later errors are often caused by the first one.

---

## 7. Interview Questions

Freshers are often asked these basics.

| Question | Answer |
|---|---|
| What ends a statement in C#? | A semicolon |
| What is the difference between Write and WriteLine? | WriteLine adds a new line after the text and Write does not |
| Is C# case sensitive? | Yes. Console and console are different names |
| What happens if one line has a compile error? | The build fails and no line of the program runs |

---

## 8. Quick Revision

Keep these in your head.

- A statement is one instruction and ends with a semicolon.
- Console.WriteLine prints a value and moves to a new line.
- Console.Write prints and keeps the cursor on the same line.
- C# is case sensitive so spell names exactly.
- A compile error stops the whole program from running.

The next lesson **Top Level Statements** explains how a file without a class or Main method can still be a full program.

