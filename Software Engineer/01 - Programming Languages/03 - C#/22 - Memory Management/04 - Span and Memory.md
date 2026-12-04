# Span and Memory

*C# › Memory Management*

Source: https://algorithmxlr8.io/languages/csharp/module-22-memory-management/csharp-span-and-memory

`Span<T>` is a lightweight view over a block of memory. It points at part of an array or a stack buffer or a string and lets you read and write it without copying. `Memory<T>` is a close cousin that can be stored on the heap and used in async code.

![A Span named midweek starts at index 2 with length 3 and points into the sales array on the heap so writing to it changes sales 2 to 600 without a copy](../images/csharp-span-and-memory/overview.png)

*A span is a window into existing memory*

This lesson shows how to slice arrays and strings with spans and how to use a stack buffer. You will learn the rules that keep spans safe and when to reach for Memory instead.

---

## 1. The Problem Span Solves

Many string and array operations quietly copy data.

### 1.1 A story from Virudhunagar

> 💡 **Step by Step**
> 
> - Revathi runs a chilli trading office in Virudhunagar that receives thousands of price lines from mandis every hour.
> - Her parser called Split and Substring on each line and created many small strings.
> - The garbage collector ran constantly and the parser fell behind at peak time.
> - Saravanan rewrote the parser with ReadOnlySpan of char so it read the numbers in place without making new strings.

### 1.2 Copies everywhere

`Substring` creates a new string. `Split` creates an array of new strings. Copying a part of an array with ToArray allocates again. A span gives you the same slice as a view with zero allocation.

> 💡 **Think of It Like This**
> 
> Think of a long ledger book in the trading office. Photocopying the three pages you need costs paper and time. Placing a bookmark at page 2 and reading three pages from there costs nothing.
> 
> **The ledger is the array. A photocopy is ToArray or Substring. The bookmark with a page count is a span. Writing on the bookmarked page changes the real ledger.**

---

## 2. Working with Span

A span is just a reference to the start plus a length.

### 2.1 Ways to get a span

| Code | What it views |
|---|---|
| `Span<int> s = array;` | The whole array |
| `array.AsSpan(2, 3)` or `s.Slice(2, 3)` | Three items starting at index 2 |
| `ReadOnlySpan<char> t = text;` | The characters of a string without copying |
| `stackalloc int[4]` | A small buffer on the stack |
| `t[..comma]` | A range slice like on arrays |

### 2.2 One API for many sources

The same span code works whatever memory sits underneath.

![An array on the heap and a stackalloc buffer and the characters of a string can all be viewed by Span or ReadOnlySpan which gives one API to slice and read and write](../images/csharp-span-and-memory/sources.png)

*Span gives one API over different kinds of memory*

Many .NET methods accept spans directly. `int.Parse` reads a number from a `ReadOnlySpan<char>` so you never need an extra string.

---

## 3. The Rules That Keep Span Safe

Span is a ref struct so the compiler limits where it can live.

1. A span can be a local variable or a parameter but never a field of a normal type.
2. It cannot be boxed or stored in an object variable.
3. It cannot be captured by a lambda.
4. It cannot be kept alive across an await.

These rules make sure a span never outlives the stack buffer it might point to.

---

## 4. Memory for Longer Lives

Some slices need to outlive one synchronous method.

![When a slice must be stored or cross an await use Memory which can sit in a field and take its Span when working and otherwise use Span which lives on the stack only](../images/csharp-span-and-memory/memory.png)

*Choosing between Span and Memory*

```csharp
async Task SaveAsync(Stream file, ReadOnlyMemory<byte> data)
{
    await file.WriteAsync(data);
}
```

Memory is a normal struct so it can live in fields and survive an await. Call its `Span` property inside synchronous code to do the actual work.

---

## 5. A Full Demo Program

This program edits a slice of sales and parses a chilli price line and sums a stack buffer and a Memory slice. Run it with `dotnet run chilli.cs` on .NET 10 or newer.

```csharp
int[] sales = [120, 340, 560, 780, 910, 230];
Span<int> week = sales;
Span<int> midweek = week.Slice(2, 3);
midweek[0] = 600;
Console.WriteLine($"Midweek length: {midweek.Length}");
Console.WriteLine($"sales[2] after edit: {sales[2]}");

string line = "Chilli,450,Kg";
ReadOnlySpan<char> text = line;
int comma = text.IndexOf(',');
ReadOnlySpan<char> item = text[..comma];
ReadOnlySpan<char> rest = text[(comma + 1)..];
int quantity = int.Parse(rest[..rest.IndexOf(',')]);
Console.WriteLine($"Item: {item.ToString()} and quantity {quantity}");

Span<int> scratch = stackalloc int[4];
for (int i = 0; i < scratch.Length; i++)
{
    scratch[i] = (i + 1) * 25;
}
Console.WriteLine($"Stack buffer total: {Sum(scratch)}");

Memory<int> stored = sales.AsMemory(3, 2);
Console.WriteLine($"Memory slice: {string.Join(" ", stored.ToArray())}");
Console.WriteLine($"Sum through Span: {Sum(stored.Span)}");

static int Sum(ReadOnlySpan<int> values)
{
    int total = 0;
    foreach (int value in values)
    {
        total += value;
    }
    return total;
}
```

The output is fixed.

```plaintext
Midweek length: 3
sales[2] after edit: 600
Item: Chilli and quantity 450
Stack buffer total: 250
Memory slice: 780 910
Sum through Span: 1690
```

1. The midweek span views items 2 to 4 so writing 600 changes the original array.
2. The line is sliced at the commas and only the item name is turned into a string for printing.
3. `int.Parse` reads 450 straight from the span.
4. The stack buffer holds 25 and 50 and 75 and 100 which add up to 250.
5. The Memory slice covers 780 and 910 and its Span sums them to 1690.

Try these changes yourself.

- Try to store a span in a class field and read the compiler error.
- Parse the unit Kg from the line with one more slice.
- Change the Memory slice to start at index 0 with length 3 and predict the sum.

---

## 6. Common Mistakes

Span bugs are mostly compile errors which is the good news.

- Calling ToString or ToArray on every slice and losing the benefit.
- Using stackalloc for large buffers and risking a stack overflow.
- Trying to use Span in an async method across an await.
- Forgetting that writing through a span changes the original array.
- Using Span in code that is not hot enough to need it.

> **Golden Rule**
> 
> Use ReadOnlySpan for parsing and slicing in hot paths. Switch to Memory when the slice must be stored or awaited.

---

## 7. Interview Questions

Span is a common topic in performance focused interviews.

| Question | Short answer |
|---|---|
| What is Span of T? | A ref struct view over contiguous memory with no copy |
| Why can Span not be a class field? | It may point to stack memory that would not outlive the method |
| Span versus Memory? | Memory can be stored and awaited while Span is stack only |
| Does slicing a span allocate? | No. It creates a new view over the same memory |
| What is stackalloc? | An expression that makes a small buffer on the stack |

---

## 8. Quick Revision

Remember these points.

- Span views part of an array or stack buffer or string without copying.
- Writing through a span changes the underlying memory.
- Span is a ref struct and cannot live on the heap.
- Memory can be stored and used across await.
- Many .NET APIs such as `int.Parse` accept spans.

The next lesson **The Dispose Pattern** shows how to release files and connections that the garbage collector does not handle.

