# Ranges and Indices

*C# › Arrays*

Source: https://algorithmxlr8.io/languages/csharp/module-8-arrays/csharp-ranges-and-indices

Indices and ranges give C# a short way to count from the end and to slice a part of an array or a string. The hat operator `^` counts from the end so `kg[^1]` is the last element. The range operator `..` picks a run of elements such as `kg[1..4]`.

![An array of seven values can be read from the start with 0 to 6 or from the end with hat 7 to hat 1 while hat 0 is past the end and throws](../images/csharp-ranges-and-indices/overview.png)

*Every slot has an index from the start and one from the end*

This lesson explains how `^` and `..` work and which end of a range is included. You will see that slicing an array makes a copy while a span slice does not. You will also meet the `Index` and `Range` types behind the syntax.

---

## 1. Why Ranges and Indices Exist

Older code was full of length arithmetic that was easy to get wrong.

### 1.1 A story from Jalpaiguri

> 💡 **Step by Step**
> 
> - Moumita manages a tea garden near Jalpaiguri and Subhash logs the daily pluck in kilograms.
> - His weekly report needed the last day and the last three days and the middle of the week.
> - He wrote `kg[kg.Length - 1]` and a loop for every slice and kept getting one value too many.
> - With `kg[^1]` and `kg[^3..]` the report became two short lines with no arithmetic.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a row of tea bushes along a garden path. A worker can count bushes from the gate or from the far wall. A supervisor can also say pluck from bush 2 up to bush 5 but stop before bush 5.
> 
> **Counting from the gate is a normal index. Counting from the far wall is the hat index. The supervisor's instruction is a range where the start is included and the end is not.**

---

## 2. Indices from the End

`^n` means the element n places from the end.

| Expression | Same as | Value in kg |
|---|---|---|
| `kg[^1]` | `kg[kg.Length - 1]` | 36 |
| `kg[^2]` | `kg[kg.Length - 2]` | 29 |
| `kg[^7]` | `kg[0]` | 32 |
| `kg[^0]` | `kg[kg.Length]` | Throws an exception |

Notice that `^0` is one past the last element just like `Length` is. It is useful as the end of a range but never as a single index.

---

## 3. Ranges

A range `a..b` includes the start and excludes the end.

- `kg[1..4]` takes indexes 1 and 2 and 3.
- `kg[..3]` takes the first three values.
- `kg[^3..]` takes the last three values.
- `kg[1..^1]` drops the first and the last value.
- `kg[..]` takes everything.

The count of a range is end minus start. So `1..4` always gives three items which makes off by one bugs rare.

### 3.1 Index and Range types

The syntax is backed by two structs. `Index lastDay = ^1` stores a position and `Range weekend = 5..7` stores a slice. You can keep them in variables and pass them to methods.

---

## 4. Copy or View

What a slice gives you depends on the type you slice.

![The range 1 to 4 takes indexes 1 2 and 3 and on an array returns a new copied array while on a span returns a view of the same memory](../images/csharp-ranges-and-indices/slice.png)

*Array slices copy while span slices share memory*

1. Slicing an array with a range creates a new array and copies the values.
2. Slicing a string creates a new string.
3. Slicing a `Span<T>` gives a view over the same memory with no copy.
4. Changing a span slice changes the original array.

For large arrays in hot code a span avoids extra copies. For everyday code the array copy is simple and safe.

---

## 5. Full Demo Program

This program slices a week of tea pluck readings. It needs .NET 10 or newer to run with `dotnet run pluck.cs`.

```csharp
int[] kg = [32, 41, 38, 50, 45, 29, 36];

Console.WriteLine($"First: {kg[0]} | Last: {kg[^1]} | Second last: {kg[^2]}");
Console.WriteLine($"Days 2 to 4: {string.Join(" ", kg[1..4])}");
Console.WriteLine($"First three: {string.Join(" ", kg[..3])}");
Console.WriteLine($"Last three: {string.Join(" ", kg[^3..])}");
Console.WriteLine($"Middle: {string.Join(" ", kg[1..^1])}");

int[] slice = kg[..2];
slice[0] = 0;
Console.WriteLine($"kg[0] after slice change: {kg[0]}");

Span<int> view = kg.AsSpan(0, 2);
view[0] = 0;
Console.WriteLine($"kg[0] after span change: {kg[0]}");

Index lastDay = ^1;
Range weekend = 5..7;
Console.WriteLine($"Index {lastDay} gives {kg[lastDay]} and range {weekend} gives {string.Join(" ", kg[weekend])}");

string garden = "Jalpaiguri Tea";
Console.WriteLine(garden[..10]);
Console.WriteLine(garden[^3..]);
```

The output is below.

```plaintext
First: 32 | Last: 36 | Second last: 29
Days 2 to 4: 41 38 50
First three: 32 41 38
Last three: 45 29 36
Middle: 41 38 50 45 29
kg[0] after slice change: 32
kg[0] after span change: 0
Index ^1 gives 36 and range 5..7 gives 29 36
Jalpaiguri
Tea
```

1. `^1` and `^2` read 36 and 29 from the end.
2. The four slices show which ends are included.
3. Changing the array slice leaves `kg[0]` at 32 because the slice is a copy.
4. Changing the span changes `kg[0]` to 0 because the span shares memory.
5. `Index` and `Range` print as ^1 and 5..7 and work like the inline syntax.
6. String slices give Jalpaiguri and Tea.

Try these changes yourself.

- Print `kg[^0]` and read the exception.
- Use `kg[2..2]` and check that it gives an empty array.
- Slice the span with `view[1..]` and change it to see the effect on kg.

---

## 6. Common Mistakes

These catch people new to the syntax.

- Thinking `^0` is the last element when it is one past the end.
- Expecting the end of a range to be included.
- Changing an array slice and expecting the original to change.
- Reading `kg[^1]` on an empty array which throws just like `kg[0]` would.

> **Golden Rule**
> 
> The start of a range is in and the end is out. The last element is `^1` and never `^0`.

---

## 7. Interview Questions

These come up in modern C# rounds.

| Question | Short answer |
|---|---|
| What does arr[^1] return? | The last element of the array |
| Is the end of a range included? | No. The start is included and the end is excluded |
| Does slicing an array copy it? | Yes. It creates a new array |
| How do you slice without copying? | Use a Span and slice that instead |
| Which types support the syntax? | Index and Range from the System namespace |

---

## 8. Quick Revision

Keep these points handy.

- `^n` counts from the end and `^1` is the last element.
- `a..b` includes a and excludes b.
- Either end of a range can be left out.
- Array and string slices are copies while span slices are views.
- `Index` and `Range` can be stored in variables.

This completes Module 8. The next lesson **String Methods** starts Module 9 and covers the everyday methods for searching and changing text.

