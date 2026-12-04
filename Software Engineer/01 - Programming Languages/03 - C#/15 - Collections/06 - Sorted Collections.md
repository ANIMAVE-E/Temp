# Sorted Collections

*C# › Collections*

Source: https://algorithmxlr8.io/languages/csharp/module-15-collections/csharp-sorted-collections

Sorted collections keep their items in order all the time. You add items in any order and they come back sorted when you loop over them. .NET gives you three of them in `SortedDictionary` and `SortedList` and `SortedSet`.

![A decision path that picks SortedSet for values only and SortedDictionary for many inserts and SortedList for mostly reads](../images/csharp-sorted-collections/overview.png)

*Choosing a sorted collection*

This lesson compares the three types and explains the tree that powers two of them. You will also sort by a custom rule with a comparer and query a range of values.

---

## 1. The Problem Sorted Collections Solve

Sorting a list again after every change wastes time and is easy to forget.

### 1.1 A story from Patan

> 💡 **Step by Step**
> 
> - Falguni runs a handloom shop in Patan that sells patola sarees and dupattas.
> - Her price board app kept products in a Dictionary and sorted them every time the screen refreshed.
> - A developer once forgot that sort call and the board showed prices in a random order for a whole day.
> - Her nephew Hitesh switched to a SortedDictionary and the board stays sorted with no extra code.

### 1.2 A self arranging bookshelf

> 💡 **Think of It Like This**
> 
> Think of a library shelf where a librarian slides each returned book into its place by title. Anyone who walks along the shelf reads the titles in order and nobody ever has to sort the whole shelf.
> 
> **The shelf is the sorted collection. The librarian is the comparer that decides where each item goes. Walking along the shelf is your foreach loop.**

---

## 2. The Three Sorted Types

All three keep order but they store data differently.

| Type | Stores | Insert | Lookup | Extra |
|---|---|---|---|---|
| SortedDictionary | Key and value pairs in a tree | `O(log n)` | `O(log n)` | Fast inserts in any order |
| SortedList | Keys and values in two sorted arrays | `O(n)` | `O(log n)` | Less memory and index access |
| SortedSet | Unique values in a tree | `O(log n)` | `O(log n)` | Min and Max and range views |

### 2.1 Custom order with a comparer

Each constructor accepts an `IComparer<T>`. Pass one to sort in reverse or by any rule you like.

```csharp
var bigFirst = Comparer<int>.Create((a, b) => b.CompareTo(a));
var sizes = new SortedList<int, string>(bigFirst);
```

### 2.2 Ranges and ends

`SortedSet` offers `Min` and `Max` and `GetViewBetween(low, high)` which returns a live view of values in that range. `SortedList` lets you read keys by position through `Keys[i]` and find a position with `IndexOfKey`.

---

## 3. The Tree Inside

SortedSet and SortedDictionary are built on a balanced binary search tree called a red black tree.

![A search tree with 14 at the root and 9 and 3 on the left and 27 and 21 on the right whose in order walk gives 3 9 14 21 27](../images/csharp-sorted-collections/tree.png)

*A balanced tree keeps values in order*

1. Every value on the left of a node is smaller and every value on the right is larger.
2. Finding or adding a value follows one path from the root so it takes O(log n) steps.
3. The tree rebalances itself after changes so no path grows much deeper than the others.
4. Walking the tree left then node then right returns the values in sorted order.

---

## 4. Full Demo Program

This program uses all three sorted collections for a saree shop. It needs .NET 10 or newer.

```csharp
var prices = new SortedDictionary<string, int>
{
    ["Single Ikat"] = 90000,
    ["Double Ikat"] = 250000,
    ["Dupatta"] = 30000,
};
prices["Border Patola"] = 120000;
foreach (var (name, price) in prices)
    Console.WriteLine($"{name}: {price}");

var orderDays = new SortedSet<int> { 14, 3, 27, 3, 9, 21 };
Console.WriteLine(string.Join(" ", orderDays));
Console.WriteLine($"min {orderDays.Min} max {orderDays.Max}");
Console.WriteLine(string.Join(" ", orderDays.GetViewBetween(5, 21)));

var sizes = new SortedList<int, string>(Comparer<int>.Create((a, b) => b.CompareTo(a)))
{
    [42] = "large",
    [36] = "small",
    [40] = "medium",
};
Console.WriteLine(string.Join(", ", sizes.Values));
Console.WriteLine(sizes.Keys[0]);
Console.WriteLine(sizes.IndexOfKey(36));
```

Save it as patola.cs and run `dotnet run patola.cs` to see this output.

```plaintext
Border Patola: 120000
Double Ikat: 250000
Dupatta: 30000
Single Ikat: 90000
3 9 14 21 27
min 3 max 27
9 14 21
large, medium, small
42
2
```

1. The products print in alphabetical order even though they were added in a different order.
2. The SortedSet drops the second 3 and lists the days in order.
3. `Min` and `Max` read the two ends of the SortedSet.
4. `GetViewBetween(5, 21)` returns only the days from 5 to 21.
5. The reverse comparer makes the SortedList hold 42 first so the values read large and medium and small.
6. `IndexOfKey(36)` returns 2 because 36 is in the third position.

Try these changes yourself.

- Pass `StringComparer.Ordinal` to the SortedDictionary and add a product name written in lower case letters.
- Add 15 to the SortedSet after creating the view and print the view again.
- Replace the SortedList with a SortedDictionary and try to read `Keys[0]`.

---

## 5. Common Mistakes

These choices make sorted collections slow or surprising.

- Using SortedList for data that arrives in random order and paying O(n) for every insert.
- Using a sorted collection when you only sort once at the end where a List and Sort is faster.
- Forgetting that string keys sort by culture unless you pass an ordinal comparer.
- Changing a property used by the comparer after the item was added which breaks the order.

> **Golden Rule**
> 
> Pick SortedDictionary for frequent inserts and SortedList for data loaded once and read often. If you only need order at the end just sort a List.

---

## 6. Interview Questions

These questions check that you know what sits under each type.

| Question | Short answer |
|---|---|
| What data structure backs SortedDictionary? | A red black tree |
| Why is SortedList insert O(n)? | It shifts items in its arrays to keep them sorted |
| Which sorted type allows access by position? | SortedList through Keys and Values |
| How do you sort in reverse? | Pass a comparer that reverses the comparison |
| How do you get values in a range from a SortedSet? | GetViewBetween with the low and high values |

---

## 7. Quick Revision

Remember these points.

- Sorted collections keep items ordered by a comparer.
- SortedDictionary and SortedSet use a balanced tree with O(log n) work.
- SortedList uses arrays with cheap reads and costly inserts.
- A custom comparer changes the order.
- SortedSet adds Min and Max and range views.

The next lesson **Concurrent Collections** covers collections that many threads can use safely at once.

