# Jagged Arrays

*C# › Arrays*

Source: https://algorithmxlr8.io/languages/csharp/module-8-arrays/csharp-jagged-arrays

A jagged array is an array whose elements are themselves arrays. Each inner array is a separate object so every row can have its own length. The type is written with two pairs of brackets such as `int[][]`.

![An outer array of three slots points to three separate row arrays holding two values and four values and no values](../images/csharp-jagged-arrays/overview.png)

*A jagged array is an array of separate row arrays*

This lesson shows how to create jagged arrays row by row and how to loop over rows of different sizes. You will see why a row can be null and how two jagged arrays can share a row. You will also compare jagged and rectangular arrays.

---

## 1. Why Jagged Arrays Exist

Real data is often uneven and a full grid would waste space.

### 1.1 A story from Jaisalmer

> 💡 **Step by Step**
> 
> - Dimple runs a desert camp near Jaisalmer and Mahendra keeps the camel safari bookings.
> - Friday had two groups while Saturday had four and Sunday had none.
> - A rectangular grid forced every day to have the same number of columns filled with zeros.
> - He switched to a jagged array so each day holds exactly the groups it has.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a train where each coach has its own number of passengers. The engine keeps a list of coaches and each coach keeps its own seat list. One coach may be full while another is empty.
> 
> **The list of coaches is the outer array. Each coach is an inner array with its own length. An empty coach is a row of length zero and a coach not yet attached is a null row.**

---

## 2. Creating Jagged Arrays

You can create the outer array first and add rows later or write everything at once.

```csharp
int[][] a = new int[3][];
a[0] = new int[2];
a[1] = new int[] { 7, 8, 9 };
a[2] = [5];

int[][] b =
[
    [1, 2, 3],
    [4],
    [5, 6],
];
Console.WriteLine(b[2][1]);
```

The last line prints 6 because `b[2]` is the row `[5, 6]` and index 1 in it holds 6.

| Expression | Meaning |
|---|---|
| `new int[3][]` | Three row slots that all start null |
| `a[1]` | The whole second row which is an int array |
| `a[1][2]` | One value inside that row |
| `a.Length` | Number of rows |
| `a[1].Length` | Number of values in row 1 |

---

## 3. How It Works Inside

The outer array holds references and not numbers.

![new int 3    creates an outer array of three null slots and setting row 0 creates a real row while a row never set throws NullReferenceException](../images/csharp-jagged-arrays/steps.png)

*Rows start as null until you create them*

1. `new int[3][]` creates only the outer array with three empty reference slots.
2. Assigning `groups[0] = [4, 6]` creates a row on the heap and stores its reference.
3. Reading `groups[0][0]` follows the reference and then reads the value.
4. Using a row that was never set throws `NullReferenceException`.

Because rows are separate objects two outer arrays can point at the same row. A change through one is then visible through the other.

---

## 4. Jagged or Rectangular

Both store tables but they behave differently.

| Point | Jagged int[][] | Rectangular int[,] |
|---|---|---|
| Row lengths | Each row can differ | All rows are equal |
| Memory | One object per row | One block for the whole grid |
| Access syntax | `a[r][c]` | `a[r, c]` |
| Row count | `a.Length` | `a.GetLength(0)` |
| Pass one row to a method | Easy since a row is an array | Not possible directly |

The JIT often makes jagged arrays a little faster for row based loops. Rectangular arrays use less memory and fit dense grids like images or game boards.

---

## 5. Full Demo Program

This program summarises a weekend of camel safari groups. It needs .NET 10 or newer to run with `dotnet run safari.cs`.

```csharp
int[][] groups = new int[3][];
groups[0] = [4, 6];
groups[1] = [2, 5, 3, 8];
groups[2] = [];

string[] days = ["Fri", "Sat", "Sun"];
for (int d = 0; d < groups.Length; d++)
{
    int riders = 0;
    foreach (int g in groups[d])
    {
        riders += g;
    }
    Console.WriteLine($"{days[d]}: {groups[d].Length} groups and {riders} riders");
}

Console.WriteLine($"Last Sat group: {groups[1][3]}");

int[][] week = [[1, 2], [3]];
week[1] = groups[0];
groups[0][0] = 10;
Console.WriteLine($"week[1][0] is {week[1][0]}");

int[][] empty = new int[2][];
Console.WriteLine(empty[0] is null ? "Row 0 not created yet" : "Row 0 exists");
```

The program prints these lines.

```plaintext
Fri: 2 groups and 10 riders
Sat: 4 groups and 18 riders
Sun: 0 groups and 0 riders
Last Sat group: 8
week[1][0] is 10
Row 0 not created yet
```

1. Each day row has its own length so Friday has 2 groups and Saturday has 4.
2. The inner foreach adds riders per day to get 10 and 18 and 0.
3. `groups[1][3]` reads the last group of Saturday which is 8.
4. `week[1]` now points at the same row as `groups[0]` so changing it to 10 shows through week.
5. A fresh jagged array has null rows until you create them.

Try these changes yourself.

- Add a Monday row with three groups and check the loop needs no change.
- Print `empty[0].Length` and read the exception.
- Write a method that takes `int[] row` and call it with `groups[1]`.

---

## 6. Common Mistakes

These cause most jagged array bugs.

- Forgetting to create a row and hitting a null reference.
- Using `a.Length` as the length of a row instead of `a[r].Length`.
- Writing `a[r, c]` which only works for rectangular arrays.
- Sharing a row by accident and changing data in two places.

> **Golden Rule**
> 
> Create every row right after the outer array or check each row for null before you read it.

---

## 7. Interview Questions

These test whether you know the difference from rectangular arrays.

| Question | Short answer |
|---|---|
| What is a jagged array? | An array whose elements are arrays of any length |
| What is in each row after new int[3][]? | null until you create the row |
| How do you get the length of row 2? | Read a[2].Length |
| Jagged or rectangular for uneven data? | Jagged because rows can differ in size |
| Can two jagged arrays share a row? | Yes. Rows are references to separate arrays |

---

## 8. Quick Revision

Lock in these points.

- A jagged array is written `int[][]` and holds arrays.
- Each row is its own object with its own length.
- Rows start as null after `new int[n][]`.
- Use `a[r][c]` to read and `a[r].Length` for row size.
- Choose jagged for uneven rows and rectangular for dense grids.

The next lesson **The Array Class** covers the built in methods for sorting and searching and copying arrays.

