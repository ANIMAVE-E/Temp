# Single Dimensional Arrays

*C# › Arrays*

Source: https://algorithmxlr8.io/languages/csharp/module-8-arrays/csharp-single-dimensional-arrays

An array stores a fixed number of values of one type in a single variable. You reach each value by its position called an index which starts at 0. Arrays are the simplest collection in C# and many other collections use one inside.

![The variable cups on the stack points to one heap block that holds the length 7 and elements from index 0 to 6 and index 7 throws an exception](../images/csharp-single-dimensional-arrays/overview.png)

*An array is one block of slots reached by index*

This lesson covers how to declare and fill a one dimensional array and read it with loops. You will learn the default values of new arrays and why two variables can share one array. You will also see the error you get when an index is out of range.

---

## 1. Why Arrays Exist

Separate variables do not scale when you have many values of the same kind.

### 1.1 A story from Itarsi

> 💡 **Step by Step**
> 
> - Rashmi runs a tea stall on a busy platform at Itarsi junction and Deepak keeps her accounts.
> - He started with seven variables named `mon` and `tue` and so on for daily cups sold.
> - Finding the best day meant seven if checks and adding a week meant seven more variables.
> - He switched to one array of seven numbers and a single loop now finds the total and the best day.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a row of numbered lockers at a railway cloak room. Every locker is the same size and the row has a fixed count. You ask for locker 3 and the attendant walks straight to it.
> 
> **The row of lockers is the array. The locker number is the index starting at 0. The fixed count is the Length. Asking for a locker that does not exist is an index out of range error.**

---

## 2. Declaring and Creating Arrays

The type is written as the element type followed by square brackets.

```csharp
int[] a = new int[4];
int[] b = new int[] { 10, 20, 30 };
int[] c = { 10, 20, 30 };
int[] d = [10, 20, 30];
var e = new[] { 1.5, 2.5 };
```

| Form | What it does |
|---|---|
| `new int[4]` | Creates four slots all set to the default value 0 |
| `new int[] { 10, 20, 30 }` | Creates and fills the array with the given values |
| `{ 10, 20, 30 }` | Short form allowed only in a declaration |
| `[10, 20, 30]` | Collection expression added in C# 12 |
| `new[] { 1.5, 2.5 }` | Lets the compiler infer `double[]` |

### 2.1 Default values

A new array is never full of garbage. Numbers start at 0 and bools at `false`. Reference types such as `string` start as `null`.

### 2.2 Size is fixed

Once created an array cannot grow or shrink. To add an item you must create a bigger array and copy the values. A `List<T>` does this for you and comes later in the course.

---

## 3. Reading and Writing Elements

Square brackets with an index read or write one slot.

- `cups[0]` is the first element and `cups[cups.Length - 1]` is the last.
- `Length` gives the number of slots and never changes.
- Any index below 0 or at Length and above throws `IndexOutOfRangeException`.
- A `for` loop gives you the index while `foreach` gives only the values.

The runtime checks every index for you. That check is what makes C# arrays safe compared with raw C arrays.

---

## 4. Arrays Are Reference Types

The variable does not hold the values. It holds a reference to the block on the heap.

![Two stack variables cups and copy point at the same heap array so writing 0 through copy is visible through cups](../images/csharp-single-dimensional-arrays/shared.png)

*Assigning an array copies the reference only*

Writing `int[] copy = cups` does not copy any numbers. Both names now point at the same block so a change through one is seen through the other. To get a real copy use `cups.Clone()` or the methods of the Array class from a later lesson.

---

## 5. Full Demo Program

This program tracks a week of tea sales. It needs .NET 10 or newer to run with `dotnet run tea.cs`.

```csharp
string[] days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
int[] cups = new int[7];
cups[0] = 120;
cups[1] = 95;
cups[2] = 140;
cups[3] = 110;
cups[4] = 160;
cups[5] = 210;
cups[6] = 185;

int total = 0;
int best = 0;
for (int i = 0; i < cups.Length; i++)
{
    total += cups[i];
    if (cups[i] > cups[best])
    {
        best = i;
    }
}
Console.WriteLine($"Days tracked: {cups.Length}");
Console.WriteLine($"Total cups: {total}");
Console.WriteLine($"Best day: {days[best]} with {cups[best]}");

int[] copy = cups;
copy[0] = 0;
Console.WriteLine($"cups[0] after copy change: {cups[0]}");

double[] prices = new double[3];
string[] names = new string[2];
Console.WriteLine($"Defaults: {prices[1]} and {names[0] ?? "null"}");
```

Running it prints the following.

```plaintext
Days tracked: 7
Total cups: 1020
Best day: Sat with 210
cups[0] after copy change: 0
Defaults: 0 and null
```

1. `days` uses a collection expression while `cups` starts as seven zeros and is filled one slot at a time.
2. The loop adds every value to get 1020 and keeps the index of the largest value.
3. Index 5 holds 210 so the best day is Sat.
4. Changing `copy[0]` also changes `cups[0]` because both share one array.
5. A new double array starts with 0 and a new string array starts with `null`.

Try these changes yourself.

- Print `cups[7]` and read the exception message.
- Replace the for loop with a foreach loop that only finds the total.
- Use `int[] copy = (int[])cups.Clone()` and check that `cups[0]` stays 120.

---

## 6. Common Mistakes

Beginners hit these within the first hour.

- Looping with `i <= arr.Length` which reads one slot too far.
- Expecting assignment to copy the elements.
- Calling a method on a string element that is still `null`.
- Trying to add an element to a full array instead of using a list.

> **Golden Rule**
> 
> Loop with `i < arr.Length` and remember that the last index is always Length minus one.

---

## 7. Interview Questions

Array basics come up in every first round.

| Question | Short answer |
|---|---|
| Are C# arrays value types or reference types? | Reference types stored on the heap |
| What is in a new int array? | Every slot is 0 |
| Can an array change its size? | No. Create a new array or use a list |
| What happens on an invalid index? | IndexOutOfRangeException at run time |
| Does assigning one array to another copy it? | No. Both variables share one array |

---

## 8. Quick Revision

Keep these points close.

- An array holds a fixed number of values of one type.
- Indexes start at 0 and end at Length minus one.
- New arrays are filled with default values.
- Arrays are references so assignment shares the same block.
- Every index is checked at run time.

The next lesson **Multidimensional Arrays** shows how to store a grid of values with rows and columns.

