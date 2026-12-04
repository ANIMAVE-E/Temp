# Break and Continue

*C# › Loops*

Source: https://algorithmxlr8.io/languages/csharp/module-6-loops/csharp-break-and-continue

Loops normally run until their condition says stop. Sometimes you learn halfway through a pass that you are done or that this item should be skipped. The `break` statement leaves the loop at once. The `continue` statement skips the rest of the current pass and moves to the next one.

![For each weight the loop checks for the end marker and leaves with break and then checks for zero or less and skips with continue and otherwise adds the weight to the total](../images/csharp-break-and-continue/overview.png)

*break leaves the loop and continue skips one pass*

This lesson covers both statements in every kind of loop. You will see how they behave in nested loops and the classic while loop trap with `continue`. You will also see the while true pattern.

---

## 1. Stopping Early and Skipping Items

Real data has bad rows and stop markers.

### 1.1 A story from Dholpur

> 💡 **Step by Step**
> 
> - Bhupendra runs a sandstone and grain warehouse in Dholpur that weighs sacks on a digital scale.
> - The scale sometimes records 0 or a negative weight when a sack slips off the plate.
> - The operator types 999 at the end of each batch to mark that the batch is over.
> - His niece Mamta used continue to skip bad weights and break to stop at the end marker.

### 1.2 Two different jobs

break says this loop is finished. continue says this item is finished but the loop is not. Mixing them up either stops too early or processes data you meant to skip.

> 💡 **Think of It Like This**
> 
> Think of a quality checker on a mango sorting line. A bruised mango is pushed aside and the checker moves to the next one. When the bell rings for lunch the checker stops the whole line.
> 
> **Pushing aside a bruised mango is `continue`. The lunch bell that stops the line is `break`. Each mango is one pass of the loop.**

---

## 2. How Each One Works

Both statements jump but to different places.

| Statement | Jumps to | Effect |
|---|---|---|
| break | The first statement after the loop | The loop ends |
| continue in for | The iterator and then the condition | The next pass starts |
| continue in while | The condition | The loop checks again |
| continue in foreach | The next item | That item is processed |

### 2.1 The while loop trap

In a while loop continue jumps straight to the condition. If the code that moves the loop forward sits below the continue it is skipped too and the loop can run forever. Move the update above the continue or use a for loop.

### 2.2 while true

`while (true)` with a break inside is a common pattern when the exit check sits in the middle of the body. Make sure every path eventually reaches the `break`.

---

## 3. Nested Loops

break and continue only affect the innermost loop that contains them.

![The outer loop takes the next row and the inner loop prints column 1 and when col reaches 2 break leaves only the inner loop so the outer loop moves on until all 3 rows are done](../images/csharp-break-and-continue/nested.png)

*break leaves only the innermost loop*

- To stop both loops set a bool flag and check it in the outer loop.
- Or move the loops into a method and use return to leave everything.
- A break inside a switch that sits in a loop leaves only the `switch`.

---

## 4. A Demo with Sack Weights

This program reads a batch of weights and shows break in a nested loop and in a while true loop. It needs .NET 10 or newer to run as a single file.

```csharp
int[] weights = [48, 52, 0, 47, -3, 55, 999, 50];
int total = 0;
int counted = 0;
foreach (int w in weights)
{
    if (w == 999)
    {
        Console.WriteLine("End marker found so stop reading");
        break;
    }
    if (w <= 0)
    {
        Console.WriteLine($"Skipping bad weight {w}");
        continue;
    }
    total += w;
    counted++;
}
Console.WriteLine($"Counted {counted} sacks weighing {total} kg");

for (int row = 1; row <= 3; row++)
{
    for (int col = 1; col <= 3; col++)
    {
        if (col == 2)
        {
            break;
        }
        Console.WriteLine($"row {row} col {col}");
    }
}

int tries = 0;
while (true)
{
    tries++;
    if (tries == 3)
    {
        break;
    }
}
Console.WriteLine($"Stopped after {tries} tries");
```

Save it as sacks.cs and run `dotnet run sacks.cs`. The output is below.

```plaintext
Skipping bad weight 0
Skipping bad weight -3
End marker found so stop reading
Counted 4 sacks weighing 202 kg
row 1 col 1
row 2 col 1
row 3 col 1
Stopped after 3 tries
```

1. 48 and 52 are added. 0 is skipped with `continue`.
2. 47 is added. -3 is skipped and 55 is added.
3. 999 triggers break so 50 after it is never read.
4. Four sacks were counted and 48 plus 52 plus 47 plus 55 is 202.
5. In the nested loops the inner break fires at column 2 so each row prints only column 1. The outer loop still runs all three rows.
6. The while true loop stops when tries reaches 3.

Try these changes yourself.

- Move the end marker check below the bad weight check and test with -999.
- Use a bool flag to stop both nested loops when row is 2.
- Rewrite the sack loop as a while loop and make sure continue does not cause a hang.

---

## 5. Common Mistakes

Jump statements make loops harder to read when overused.

- Expecting break in an inner loop to stop the outer loop.
- Putting the counter update after continue in a while loop.
- Writing while true with a path that never reaches `break`.
- Using many breaks and continues where a clear condition would be enough.

> **Golden Rule**
> 
> Use continue to skip bad items early and break to stop when the job is done. Keep each loop to one or two jumps so it stays readable.

---

## 6. Interview Questions

These are common loop control questions.

| Question | Answer |
|---|---|
| Difference between break and continue? | break ends the loop and continue skips to the next pass |
| Does break in an inner loop stop the outer loop? | No. It leaves only the innermost loop |
| Where does continue jump in a for loop? | To the iterator and then the condition |
| Why can continue hang a while loop? | The update below it is skipped so the condition never changes |
| How do you leave two nested loops at once? | Use a flag or move them into a method and return |

---

## 7. Quick Revision

Remember these points.

- break leaves the innermost loop at once.
- continue ends the current pass and starts the next.
- In a for loop continue still runs the iterator.
- In a while loop keep updates above any `continue`.
- Use flags or return to leave nested loops together.

This completes Module 6. The next lesson **Defining Methods** starts Module 7 and shows how to package code into reusable methods.

