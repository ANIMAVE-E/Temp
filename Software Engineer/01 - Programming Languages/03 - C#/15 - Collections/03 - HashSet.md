# HashSet

*C# › Collections*

Source: https://algorithmxlr8.io/languages/csharp/module-15-collections/csharp-hashset

`HashSet<T>` is a collection of unique values with very fast lookups. Adding a value that is already there does nothing. Checking whether a value exists takes constant time on average because the set uses hashing just like a dictionary.

![Adding chikoo hashes the value and checks its bucket and returns false if it is already present or stores it and returns true](../images/csharp-hashset/overview.png)

*How Add keeps a HashSet unique*

This lesson shows how to build sets and remove duplicates and test membership. You will also use the set operations for intersection and union and difference.

---

## 1. The Problem HashSet Solves

Lists allow duplicates and checking a list for a value scans every item.

### 1.1 A story from Palghar

> 💡 **Step by Step**
> 
> - Snehal sells fruit from orchards near Palghar to wholesale buyers in Mumbai.
> - Her app kept the fruits sold each day in lists and the same fruit appeared many times.
> - Finding fruits sold on both Monday and Tuesday used two nested loops and was slow.
> - Her developer Rohan used HashSets and one IntersectWith call gave the answer instantly.

### 1.2 A guest list at the gate

> 💡 **Think of It Like This**
> 
> Think of a wedding guest list held by a guard at the gate. Each name appears once. Writing a name twice does not invite the person twice and checking a name is quick because the list is indexed by letter.
> 
> **The guest list is the HashSet. Each name is a unique value. The quick check at the gate is Contains.**

---

## 2. Working with a HashSet

Create a set empty or from any collection to remove duplicates at once.

```csharp
var fruits = new HashSet<string> { "mango", "guava" };
bool added = fruits.Add("mango");
var unique = new HashSet<int>([12, 7, 12, 30]);
```

### 2.1 Core members

These are the members you will use most.

| Member | What it does | Cost |
|---|---|---|
| Add(value) | Adds and returns true or returns false if present | O(1) average |
| Contains(value) | Checks membership | O(1) average |
| Remove(value) | Removes and returns true if it was there | O(1) average |
| IntersectWith(other) | Keeps only values also in other | O(n) |
| UnionWith(other) | Adds every value of other | O(m) |
| ExceptWith(other) | Removes values found in other | O(m) |
| IsSubsetOf(other) | True if every value is in other | O(n) |

### 2.2 No order and no index

A HashSet has no index and promises no order. If you need to print its values in a stable order sort them first. If you need a sorted set all the time use `SortedSet<T>` which the sorted collections lesson covers.

---

## 3. Set Operations

The set methods change the set they are called on so copy it first when you need to keep the original.

![Monday and Tuesday fruit sets go through set operations where IntersectWith gives guava and mango and UnionWith gives all six fruits and ExceptWith gives banana chikoo and jamun](../images/csharp-hashset/setops.png)

*Intersection and union and difference of two sets*

1. IntersectWith keeps fruits sold on both days.
2. UnionWith gives every fruit sold on either day once.
3. ExceptWith keeps fruits sold on Monday but not on Tuesday.
4. Each method works in place on the set you call it on. That saves memory but it also means the old contents are gone once the call returns. Building a new set from the original with the copy constructor is cheap and keeps both versions.

---

## 4. Full Demo Program

This program compares the fruits sold on two days. It needs .NET 10 or newer.

```csharp
var monday = new HashSet<string> { "chikoo", "mango", "banana", "guava" };
var tuesday = new HashSet<string> { "mango", "guava", "papaya" };

Console.WriteLine(monday.Add("chikoo"));
Console.WriteLine(monday.Add("jamun"));
Console.WriteLine(monday.Count);
Console.WriteLine(monday.Contains("mango"));

var both = new HashSet<string>(monday);
both.IntersectWith(tuesday);
Console.WriteLine(Show(both));

var either = new HashSet<string>(monday);
either.UnionWith(tuesday);
Console.WriteLine(Show(either));

var onlyMonday = new HashSet<string>(monday);
onlyMonday.ExceptWith(tuesday);
Console.WriteLine(Show(onlyMonday));

Console.WriteLine(tuesday.IsSubsetOf(either));

int[] crates = [12, 7, 12, 30, 7, 7];
var distinct = new HashSet<int>(crates);
Console.WriteLine(distinct.Count);

static string Show(IEnumerable<string> items) => string.Join(" ", items.Order());
```

Save it as fruits.cs and run `dotnet run fruits.cs` to see this output.

```plaintext
False
True
5
True
guava mango
banana chikoo guava jamun mango papaya
banana chikoo jamun
True
3
```

1. Adding chikoo again returns False and adding jamun returns True.
2. Monday now holds five fruits and Contains finds mango.
3. Each set operation runs on a copy so Monday itself stays the same.
4. The `Show` helper sorts with `Order` so every run prints the same order.
5. Tuesday is a subset of the union so IsSubsetOf prints True.
6. Six crate sizes with repeats collapse to three distinct values.

Try these changes yourself.

- Use `SymmetricExceptWith` to find fruits sold on only one of the two days.
- Create a set with `StringComparer.OrdinalIgnoreCase` and add Mango and mango.
- Remove the copy and call IntersectWith on Monday directly and print Monday after.

---

## 5. Common Mistakes

These slips come from treating a set like a list.

- Printing a HashSet directly and assuming its order is stable.
- Calling a set operation on the original when a copy was needed.
- Using a List with Contains inside a loop where a HashSet would be far faster.
- Storing objects whose Equals and GetHashCode do not agree so duplicates slip in.

> **Golden Rule**
> 
> Reach for a HashSet whenever the main question is whether a value exists. Sort its values before showing them.

---

## 6. Interview Questions

Sets come up in many coding and design questions.

| Question | Short answer |
|---|---|
| What does Add return for a duplicate? | False and the set is not changed |
| How fast is Contains on a HashSet? | O(1) on average using hashing |
| How do you remove duplicates from an array quickly? | Build a HashSet from it |
| Does a HashSet keep insertion order? | No so never rely on its order |
| How do you find common items of two collections? | Copy one into a HashSet and call IntersectWith |

---

## 7. Quick Revision

Remember these points.

- A HashSet stores unique values only.
- Add and Contains and Remove are O(1) on average.
- IntersectWith and UnionWith and ExceptWith change the set in place.
- There is no index and no guaranteed order.
- Elements need Equals and GetHashCode that agree.

The next lesson **Queue and Stack** covers collections that hand items back in a fixed order.

