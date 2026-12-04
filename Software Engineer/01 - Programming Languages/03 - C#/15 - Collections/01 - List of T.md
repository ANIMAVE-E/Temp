# List of T

*C# › Collections*

Source: https://algorithmxlr8.io/languages/csharp/module-15-collections/csharp-list-of-t

`List<T>` is the collection you will use more than any other in C#. It holds items of one type in order and grows by itself as you add more. Under the hood it wraps a normal array and copies it to a bigger one when it runs out of room.

![A List of int with Count 3 wraps an internal array holding 40 25 60 and one empty slot and every operation works on that array](../images/csharp-list-of-t/overview.png)

*A List is a growable wrapper around an array*

This lesson covers creating lists and adding and removing and searching items. You will see the difference between Count and Capacity and the cost of each common operation.

---

## 1. The Problem List Solves

Arrays have a fixed length so you cannot simply add one more item.

### 1.1 A story from Osmanabad

> 💡 **Step by Step**
> 
> - Priyanka runs a soybean collection centre in Osmanabad where farmers bring bags all day.
> - Her first tool stored bag weights in an array of 100 slots.
> - On a busy harvest day the 101st bag crashed the tool with an index error.
> - Her developer Santosh switched to a List and the tool now takes as many bags as arrive.

### 1.2 A stretchable register

> 💡 **Think of It Like This**
> 
> Think of a shop register with a fixed number of pages. When the last page fills up the shopkeeper buys a register twice as thick and copies every line into it.
> 
> **The register is the internal array. The number of filled lines is Count and the number of pages is Capacity. Buying a thicker register is the list growing.**

---

## 2. Working with a List

Create a list with `new` or a collection expression and use its methods to change it.

```csharp
var names = new List<string>();
List<int> weights = [40, 25, 60];
names.Add("Priyanka");
int first = weights[0];
```

### 2.1 Common methods

These cover most daily work with lists.

| Method | What it does | Cost |
|---|---|---|
| Add(item) | Appends at the end | Fast and O(1) on average |
| Insert(index, item) | Puts an item at a position and shifts the rest | O(n) |
| Remove(item) | Removes the first matching item | O(n) |
| RemoveAt(index) | Removes the item at a position | O(n) except at the end |
| Contains(item) | Checks if an item exists | O(n) |
| IndexOf(item) | Finds the position of the first match or minus one | O(n) |
| Sort() | Sorts the list in place | O(n log n) |
| list[i] | Reads or writes by index | O(1) |

### 2.2 Count and Capacity

`Count` is how many items the list holds. `Capacity` is how many fit in the internal array before it must grow. If you know roughly how many items are coming pass that number to the constructor and skip the copying.

---

## 3. How a List Grows

Growth is the one moment when adding an item is slow.

![Adding a third item to a full array of two allocates a new array of four and copies the old items before adding and the old array is later collected](../images/csharp-list-of-t/grow.png)

*What happens when a full list grows*

1. Add checks whether Count has reached Capacity.
2. If it has the list allocates a new array with double the capacity.
3. It copies every existing item into the new array and then stores the new one.
4. The old array becomes garbage for the collector to clean up.

Because the size doubles the copying is rare and Add stays fast on average.

---

## 4. Full Demo Program

This program tracks soybean bag weights through every common list operation. It runs with .NET 10 or newer.

```csharp
var bags = new List<int>(capacity: 2);
Console.WriteLine($"count {bags.Count} capacity {bags.Capacity}");

bags.Add(40);
bags.Add(25);
bags.Add(60);
Console.WriteLine($"count {bags.Count} capacity {bags.Capacity}");

bags.Insert(0, 15);
bags.AddRange(new[] { 30, 25 });
Console.WriteLine(string.Join(" ", bags));

bags.Remove(25);
bags.RemoveAt(bags.Count - 1);
Console.WriteLine(string.Join(" ", bags));

Console.WriteLine(bags.Contains(60));
Console.WriteLine(bags.IndexOf(30));

bags.Sort();
Console.WriteLine(string.Join(" ", bags));

bags[0] = 50;
Console.WriteLine($"first {bags[0]} last {bags[^1]}");
```

Save it as bags.cs and run `dotnet run bags.cs` to see this output.

```plaintext
count 0 capacity 2
count 3 capacity 4
15 40 25 60 30 25
15 40 60 30
True
3
15 30 40 60
first 50 last 60
```

1. The list starts empty with room for two items.
2. The third Add makes it grow so Capacity jumps from 2 to 4.
3. Insert puts 15 at the front and AddRange appends 30 and 25 at the end.
4. `Remove(25)` removes only the first 25 and RemoveAt drops the last item.
5. Contains finds 60 and IndexOf returns 3 because positions start at 0.
6. Sort orders the numbers and `bags[^1]` reads the last item from the end.

Try these changes yourself.

- Start with the default constructor and print Capacity after each Add.
- Call `bags.Remove(99)` and print its bool result.
- Write a foreach loop that calls Add inside it and read the exception message.

---

## 5. Common Mistakes

Lists are easy to use and easy to misuse.

- Changing a list inside a foreach over that same list which throws InvalidOperationException.
- Calling Contains inside a loop on a large list and making the code O(n squared).
- Removing items in a forward for loop and skipping the item after each removal.
- Exposing a `List<T>` property that callers can change when a read only view would be safer.

> **Golden Rule**
> 
> Use a List for ordered data that you read by index or loop over. Switch to a HashSet or Dictionary when you mostly look items up.

---

## 6. Interview Questions

These list questions are asked very often.

| Question | Short answer |
|---|---|
| What is inside a List of T? | A normal array that is replaced with a bigger one when full |
| What is the difference between Count and Capacity? | Count is items stored and Capacity is room before growing |
| How fast is Add? | O(1) on average because growth doubles the array |
| Why is Insert at index 0 slow? | Every other item must shift one place to the right |
| Can you modify a list during foreach? | No because the enumerator throws InvalidOperationException |

---

## 7. Quick Revision

Remember these points.

- A List of T is an ordered growable collection.
- It wraps an array that doubles when full.
- Index access and Add at the end are fast.
- Insert and Remove and Contains scan or shift items.
- Set the capacity up front when you know the size.

The next lesson **Dictionary** shows how to look values up by key in constant time.

