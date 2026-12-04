# The for Loop

*C# › Loops*

Source: https://algorithmxlr8.io/languages/csharp/module-6-loops/csharp-the-for-loop

Computers are good at doing the same job many times without getting bored. A loop repeats a block of code. The for loop is the right choice when you know how many times to repeat or when you step through positions such as the days of a week or the items of an array.

![int day = 0 runs once then the condition day less than 5 is checked and while it is True the body adds the sale and day++ moves on and when it turns False the loop ends and the total prints](../images/csharp-the-for-loop/overview.png)

*How a for loop runs*

This lesson covers the three parts of a for loop and the order in which they run. You will see counting down and stepping by more than one and nested loops and the classic off by one mistake.

---

## 1. Repeating a Known Number of Times

Copying the same line five times works until the count changes.

### 1.1 A story from Datia

> 💡 **Step by Step**
> 
> - Brajesh runs a sweet shop near the old palace in Datia and notes daily sales in a register.
> - His weekly summary code had one line per day so adding a sixth working day meant editing many lines.
> - His daughter Suman replaced the lines with one for loop that walks through the sales array.
> - Now the code works for any number of days without a single change.

### 1.2 Write the step once

A loop writes the repeated work once and lets the computer run it as many times as needed. The count can come from data such as the length of an array.

> 💡 **Think of It Like This**
> 
> Think of a bus conductor counting passengers at each stop on a fixed route of five stops. He starts at the first stop and checks if the route has ended and counts and moves to the next stop.
> 
> **Starting at stop one is the initializer. Checking if the route has ended is the condition. Counting passengers is the body. Moving to the next stop is the iterator.**

---

## 2. The Three Parts

A for loop header holds three parts separated by semicolons.

```csharp
for (int day = 0; day < sales.Length; day++)
{
    total += sales[day];
}
```

| Part | Example | When it runs |
|---|---|---|
| Initializer | int day = 0 | Once before the first check |
| Condition | day < sales.Length | Before every pass. False ends the loop |
| Iterator | day++ | After every pass of the body |
| Body | total += sales[day] | Each time the condition is True |

The loop variable exists only inside the loop. Trying to use `day` after the closing brace is a compile error.

### 2.1 Other shapes

- Count down with `for (int n = 10; n >= 0; n--)`.
- Step by more than one with `n -= 5` or `i += 2`.
- Use two variables with `for (int i = 0, j = 4; i < j; i++, j--)`.
- `for (;;)` with no parts runs forever until something inside stops it.

---

## 3. Nested Loops

A loop inside another loop runs its full cycle for every pass of the outer loop.

![The outer loop goes through rows 1 to 3 and for each row the inner loop runs as many times as the row number and prints one then two then three stars](../images/csharp-the-for-loop/nested.png)

*An inner loop runs fully for each outer pass*

Nested loops build grids and tables and compare every item with every other item. The work grows fast. Two loops of 1000 passes each run the inner body a million times.

---

## 4. A Demo with Weekly Sales

This program totals a week of sales and shows three other loop shapes. It needs .NET 10 or newer to run as a single file.

```csharp
int[] sales = [1200, 850, 990, 1430, 700];
int total = 0;
for (int day = 0; day < sales.Length; day++)
{
    total += sales[day];
    Console.WriteLine($"Day {day + 1}: {sales[day]} running total {total}");
}
Console.WriteLine($"Week total: {total}");

for (int n = 10; n >= 0; n -= 5)
{
    Console.Write($"{n} ");
}
Console.WriteLine();

for (int row = 1; row <= 3; row++)
{
    for (int col = 1; col <= row; col++)
    {
        Console.Write("*");
    }
    Console.WriteLine();
}

for (int i = 0, j = 4; i < j; i++, j--)
{
    Console.WriteLine($"{i} {j}");
}
```

Save it as sales.cs and run `dotnet run sales.cs`. The output is below.

```plaintext
Day 1: 1200 running total 1200
Day 2: 850 running total 2050
Day 3: 990 running total 3040
Day 4: 1430 running total 4470
Day 5: 700 running total 5170
Week total: 5170
10 5 0 
*
**
***
0 4
1 3
```

1. day goes from 0 to 4 because the array has 5 items and the condition uses <.
2. Each pass adds that day's sale so the running total climbs to 5170.
3. `day + 1` prints human friendly day numbers starting at 1.
4. The countdown subtracts 5 each pass and prints 10 then 5 then 0.
5. The nested loops print 1 star then 2 stars then 3 stars.
6. i rises while j falls and the loop stops once they meet at 2.

Try these changes yourself.

- Change < to <= in the sales loop and read the exception.
- Print only the even days by stepping with `day += 2`.
- Make the star loops print a 4 row triangle.

---

## 5. Common Mistakes

Loop bugs are among the most common in any language.

- Using <= with Length and reading one item past the end of the array.
- Changing the loop variable inside the body so the count goes wrong.
- Forgetting the iterator so the loop never ends.
- Putting slow work inside a nested loop without noticing how often it runs.

> **Golden Rule**
> 
> Start at 0 and use < Length when you walk an array. That pattern never reads past the end.

---

## 6. Interview Questions

Loop questions are common in fresher rounds.

| Question | Answer |
|---|---|
| In what order do the parts of a for loop run? | Initializer once then condition then body then iterator and repeat |
| Can the loop variable be used after the loop? | No. Its scope is the loop |
| How many times does the inner body run for loops of 3 and 4? | 12 times |
| What does for (;;) do? | Loops forever until something inside stops it |
| What is an off by one error? | Running one pass too many or too few often from <= in place of < |

---

## 7. Quick Revision

Remember these points.

- A for loop has an initializer and a condition and an iterator.
- The condition is checked before every pass.
- Walk arrays from 0 while the index is below Length.
- Nested loops multiply the number of passes.
- The loop variable lives only inside the loop.

The next lesson **The while Loop** covers loops that run until a condition changes when the count is not known in advance.

