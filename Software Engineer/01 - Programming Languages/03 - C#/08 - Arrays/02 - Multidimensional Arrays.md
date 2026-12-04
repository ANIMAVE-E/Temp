# Multidimensional Arrays

*C# › Arrays*

Source: https://algorithmxlr8.io/languages/csharp/module-8-arrays/csharp-multidimensional-arrays

A multidimensional array stores values in a grid with two or more dimensions. In C# it is called a rectangular array because every row has the same number of columns. You write the type with commas inside the brackets such as `int[,]` for rows and columns.

![A three by four int array holds three rows of four values and the index 2 comma 3 reads the value 30](../images/csharp-multidimensional-arrays/overview.png)

*A two dimensional array is a grid of rows and columns*

This lesson shows how to create and fill rectangular arrays and how to read their size. You will loop over rows and columns and see how the grid is laid out in memory. Arrays whose rows have different lengths are the next lesson.

---

## 1. Why Grids Need Their Own Type

Many real data sets are tables with rows and columns.

### 1.1 A story from Jagdalpur

> 💡 **Step by Step**
> 
> - Bhavna runs three craft stalls at the weekly haat in Jagdalpur and Tarun tracks her monthly sales.
> - He first kept three separate arrays and every report needed three copies of each loop.
> - Adding a fourth stall meant changing every report by hand.
> - He moved the data into one `int[,]` grid with a row per stall and a column per week.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a cinema hall seating chart. Each row holds an equal count of seats and you find a seat by its row letter and seat number. The ticket counter keeps one chart for the whole hall.
> 
> **The seating chart is the two dimensional array. The row letter is the first index and the seat number is the second index. Every row having equal seats is what makes it rectangular.**

---

## 2. Creating Rectangular Arrays

Each comma inside the brackets adds one dimension.

```csharp
int[,] grid = new int[3, 4];
int[,] small = { { 1, 2 }, { 3, 4 } };
int[,,] cube = new int[2, 3, 4];
grid[2, 3] = 99;
Console.WriteLine(cube.Length);
```

The last line prints 24 because a two by three by four cube has 24 slots.

| Member | Meaning | For new int[3, 4] |
|---|---|---|
| `Rank` | Number of dimensions | 2 |
| `Length` | Total number of slots | 12 |
| `GetLength(0)` | Size of the first dimension | 3 rows |
| `GetLength(1)` | Size of the second dimension | 4 columns |

Access uses one pair of brackets with a comma like `grid[2, 3]`. Every index is checked so `grid[3, 0]` throws an exception.

---

## 3. Looping Over a Grid

Two nested for loops are the usual way to visit every cell.

- The outer loop runs over rows from 0 to `GetLength(0) - 1`.
- The inner loop runs over columns from 0 to `GetLength(1) - 1`.
- To sum one column keep the column index fixed and loop only over rows.
- A `foreach` over the grid visits every cell row by row with no indexes.

Use `GetLength` in loop bounds and never `Length`. Length is the total count of slots and would run past the end of a row.

---

## 4. How It Is Stored

The grid is a picture in your head but memory is a single line.

![Three rows are stored one after another in one heap block of 12 slots and the offset r times 4 plus c gives slot 11 for row 2 and column 3](../images/csharp-multidimensional-arrays/memory.png)

*Rows are stored one after another in one block*

The runtime stores row 0 first and then row 1 and then row 2. To find `[r, c]` it computes `r * columns + c`. Reading cells row by row walks memory in order which is friendly to the CPU cache. Walking column by column jumps around and is slower on large grids.

---

## 5. Full Demo Program

This program reports a month of craft stall sales. It needs .NET 10 or newer to run with `dotnet run stalls.cs`.

```csharp
int[,] sales =
{
    { 12, 15, 9, 20 },
    { 8, 11, 14, 10 },
    { 25, 18, 22, 30 },
};
string[] stalls = ["Dhokra", "Bamboo", "Terracotta"];

Console.WriteLine($"Rank {sales.Rank} | Rows {sales.GetLength(0)} | Cols {sales.GetLength(1)} | Length {sales.Length}");

for (int r = 0; r < sales.GetLength(0); r++)
{
    int rowTotal = 0;
    for (int c = 0; c < sales.GetLength(1); c++)
    {
        rowTotal += sales[r, c];
    }
    Console.WriteLine($"{stalls[r]}: {rowTotal}");
}

int week4 = 0;
for (int r = 0; r < sales.GetLength(0); r++)
{
    week4 += sales[r, 3];
}
Console.WriteLine($"Week 4 total: {week4}");

int count = 0;
foreach (int s in sales)
{
    if (s >= 20)
    {
        count++;
    }
}
Console.WriteLine($"Cells with 20 or more: {count}");

sales[1, 2] = 0;
Console.WriteLine($"Bamboo week 3 now {sales[1, 2]}");
```

The output is below.

```plaintext
Rank 2 | Rows 3 | Cols 4 | Length 12
Dhokra: 56
Bamboo: 43
Terracotta: 95
Week 4 total: 60
Cells with 20 or more: 4
Bamboo week 3 now 0
```

1. The first line shows rank 2 with 3 rows and 4 columns for 12 slots.
2. Nested loops add each row to give 56 and 43 and 95.
3. Fixing the column at index 3 adds 20 and 10 and 30 to get 60.
4. The foreach visits all 12 cells and finds four values of 20 or more.
5. Writing `sales[1, 2] = 0` changes one cell in place.

Try these changes yourself.

- Add a fourth stall row and check that no loop needs to change.
- Print the best week for each stall using the column index.
- Create a `string[,]` seating chart and mark booked seats with X.

---

## 6. Common Mistakes

These are the usual slips with grids.

- Using `Length` as a row count when it is the total number of slots.
- Writing `grid[r][c]` which is the jagged array syntax and fails here.
- Swapping row and column indexes in a nested loop.
- Expecting rows of different sizes which a rectangular array cannot hold.

> **Golden Rule**
> 
> Name your loop variables r and c or row and col. Bounds come from GetLength with the matching dimension number.

---

## 7. Interview Questions

Interviewers often contrast these with jagged arrays.

| Question | Short answer |
|---|---|
| How do you declare a 2D array in C#? | Use int[,] with a comma between the dimensions |
| What does Length return for int[3, 4]? | 12 which counts every cell |
| How do you get the number of columns? | Call GetLength(1) |
| How is a rectangular array laid out in memory? | Row after row in one contiguous block |
| Can rows have different lengths? | No. Use a jagged array for that |

---

## 8. Quick Revision

Keep these points in mind.

- Rectangular arrays use commas inside brackets like `int[,]`.
- All rows share one column count.
- `Rank` counts dimensions and `Length` counts all slots.
- `GetLength(d)` gives the size of one dimension.
- Data sits row after row in a single block of memory.

The next lesson **Jagged Arrays** shows arrays of arrays where each row can have its own length.

