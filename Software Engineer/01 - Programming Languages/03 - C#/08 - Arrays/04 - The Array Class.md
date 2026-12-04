# The Array Class

*C# › Arrays*

Source: https://algorithmxlr8.io/languages/csharp/module-8-arrays/csharp-the-array-class

Every array in C# inherits from the class `System.Array`. That class gives you ready made static methods to sort and search and copy and fill arrays. Knowing them saves you from writing the same loops again and again.

![Any array inherits from System.Array which offers methods to search and order and copy and fill](../images/csharp-the-array-class/overview.png)

*System.Array groups the common array tools*

This lesson walks through the most used Array methods with clear examples. You will learn which methods change the array in place and which create a new one. You will also see the rule that makes BinarySearch return a negative number.

---

## 1. Why the Array Class Matters

Hand written loops for common tasks are slow to write and easy to get wrong.

### 1.1 A story from Jalna

> 💡 **Step by Step**
> 
> - Prachi trades sweet lime crates at the mandi in Jalna and Sachin writes her stock tool.
> - He wrote his own loops to sort crate counts and search for a value and one search had an off by one bug.
> - A senior friend pointed him to `Array.Sort` and `Array.IndexOf` which are tested and fast.
> - His code shrank by forty lines and the bug went away.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a shared tool room in a workshop. Every bench has wood to work on but the saws and drills and measuring tapes hang in one room for all to borrow.
> 
> **Each array is a workbench with its own material. The Array class is the tool room. Sort and Search and Copy are the tools that work on any bench.**

---

## 2. The Most Used Methods

All of these are static and take the array as the first argument.

| Method | What it does | Changes the array? |
|---|---|---|
| `Array.Sort(a)` | Sorts the values in ascending order | Yes in place |
| `Array.Reverse(a)` | Reverses the order of the values | Yes |
| `Array.IndexOf(a, x)` | First index of x or minus one | No |
| `Array.BinarySearch(a, x)` | Fast search in a sorted array | No |
| `Array.Find(a, test)` | First value that passes the test | No |
| `Array.Exists(a, test)` | True when any value passes | No |
| `Array.Copy(src, i, dst, j, n)` | Copies n values between arrays | Changes dst |
| `Array.Fill(a, v)` | Sets every slot to v | Yes it overwrites all |
| `Array.Resize(ref a, n)` | Makes a new array of size n | Replaces a |

Methods like `Find` take a test written as a lambda such as `c => c > 70`. Read it as given c return whether c is above 70. Lambdas get their own lesson later.

### 2.1 BinarySearch rules

BinarySearch halves the search range each step so it is very fast. It only works on a sorted array. When the value is missing it returns a negative number. That number is the bitwise complement of the index where the value would be inserted so `~result` gives the insert position.

---

## 3. How Resize and Clone Work

Arrays have a fixed size so these methods must build new arrays.

![Array.Resize builds a new array of eight slots and copies the six old values and then updates the crates variable through ref](../images/csharp-the-array-class/resize.png)

*Resize creates a new array and moves the reference*

1. `Array.Resize` allocates a fresh array of the requested size.
2. It copies the old values and leaves the extra slots at their default value.
3. It takes the variable by `ref` so it can point that variable at the new array.
4. Any other variable still pointing at the old array keeps seeing six slots.

`Clone` returns a new array with the same values. It is a shallow copy so for an array of objects both arrays point at the same objects.

---

## 4. Full Demo Program

This program works on a day of sweet lime crate counts. It needs .NET 10 or newer to run with `dotnet run crates.cs`.

```csharp
int[] crates = [45, 12, 78, 30, 12, 60];

Console.WriteLine($"IndexOf 12: {Array.IndexOf(crates, 12)}");
Console.WriteLine($"LastIndexOf 12: {Array.LastIndexOf(crates, 12)}");
Console.WriteLine($"Any above 70: {Array.Exists(crates, c => c > 70)}");
Console.WriteLine($"First above 40: {Array.Find(crates, c => c > 40)}");

int[] sorted = (int[])crates.Clone();
Array.Sort(sorted);
Console.WriteLine($"Sorted: {string.Join(" ", sorted)}");
Console.WriteLine($"Original: {string.Join(" ", crates)}");
Console.WriteLine($"BinarySearch 60: {Array.BinarySearch(sorted, 60)}");
Console.WriteLine($"BinarySearch 50: {Array.BinarySearch(sorted, 50)}");

Array.Reverse(sorted);
Console.WriteLine($"Reversed: {string.Join(" ", sorted)}");

Array.Resize(ref crates, 8);
Console.WriteLine($"Resized: {string.Join(" ", crates)}");

int[] blank = new int[4];
Array.Fill(blank, 7);
Array.Copy(crates, 1, blank, 2, 2);
Console.WriteLine($"Blank: {string.Join(" ", blank)}");
```

You will see this output.

```plaintext
IndexOf 12: 1
LastIndexOf 12: 4
Any above 70: True
First above 40: 45
Sorted: 12 12 30 45 60 78
Original: 45 12 78 30 12 60
BinarySearch 60: 4
BinarySearch 50: -5
Reversed: 78 60 45 30 12 12
Resized: 45 12 78 30 12 60 0 0
Blank: 7 7 12 78
```

1. IndexOf finds the first 12 at index 1 and LastIndexOf finds the second at index 4.
2. Exists says True because 78 is above 70 and Find returns 45 as the first value above 40.
3. The clone is sorted while the original keeps its order.
4. 60 sits at index 4 of the sorted copy while 50 is missing and would go at index 4 so the result is minus 5.
5. Resize keeps the six values and adds two zeros at the end.
6. Fill sets four sevens and Copy puts 12 and 78 into the last two slots.

Try these changes yourself.

- Print `~Array.BinarySearch(sorted, 50)` and check it gives 4.
- Use `Array.FindAll` to get every crate count above 40.
- Call `Array.Clear(blank)` and print the result.

---

## 5. Common Mistakes

These are the usual traps.

- Calling BinarySearch on an unsorted array and getting wrong answers.
- Treating any negative BinarySearch result as just not found and losing the insert position.
- Expecting `Array.Sort` to return a new array when it sorts in place.
- Forgetting that Resize gives a new array so other references still see the old one.
- Assuming Clone makes deep copies of objects inside the array.

> **Golden Rule**
> 
> Clone before you Sort if you still need the original order.

---

## 6. Interview Questions

Expect a few of these in a C# round.

| Question | Short answer |
|---|---|
| What is the base class of all arrays? | System.Array |
| What does BinarySearch need? | A sorted array |
| What does a negative BinarySearch result mean? | Not found and its complement is the insert index |
| Does Array.Resize change the array in place? | No. It builds a fresh array and updates the ref variable |
| Is Clone a deep copy? | No. It copies references for object elements |

---

## 7. Quick Revision

Remember these points.

- All arrays inherit from `System.Array`.
- Sort and Reverse and Fill change the array in place.
- BinarySearch needs sorted data and returns a complement when missing.
- Resize and Clone build new arrays.
- Find and Exists take a lambda test.

The next lesson **Ranges and Indices** shows the `^` and `..` operators for slicing arrays.

