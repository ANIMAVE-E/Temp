# Ordering and Grouping

*C# › LINQ*

Source: https://algorithmxlr8.io/languages/csharp/module-18-linq/csharp-ordering-and-grouping

Ordering sorts a sequence by one or more keys and grouping gathers items that share a key. LINQ gives you `OrderBy` and `ThenBy` for sorting and `GroupBy` for grouping. Together they produce most reports such as totals per category sorted by size.

![Five fruit boxes in any order go through GroupBy fruit into a strawberry group of 3 boxes and 140 kg and a mulberry group of 2 boxes and 40 kg](../images/csharp-ordering-and-grouping/overview.png)

*Grouping boxes by fruit*

This lesson covers sorting with several keys and the stable sort guarantee. You will group items and calculate totals per group and use a lookup for fast access by key.

---

## 1. The Problem Ordering and Grouping Solve

Reports almost always need data sorted and summarised by some category.

### 1.1 A story from Satara

> 💡 **Step by Step**
> 
> - Vaishali runs a fruit collection centre in Satara that buys strawberries and mulberries from hill farms.
> - Each evening she needed boxes sorted by weight and a total per fruit for the traders.
> - Her old code used a Dictionary of lists and a custom sort and it broke whenever a new fruit arrived.
> - Her developer Prashant replaced it with OrderBy and GroupBy and the report became a few readable lines.

### 1.2 Sorting the post

> 💡 **Think of It Like This**
> 
> Think of a post office sorting letters. First they are sorted by PIN code and letters with the same PIN are then sorted by street. Then each bundle for one PIN is tied together for one postman.
> 
> **Sorting by PIN is OrderBy and sorting by street within it is ThenBy. Each tied bundle is a group from GroupBy and the PIN on the label is the group Key.**

---

## 2. Ordering

Sorting methods return a new ordered sequence and leave the source unchanged.

| Method | What it does |
|---|---|
| OrderBy(key) | Sorts ascending by a key |
| OrderByDescending(key) | Sorts descending by a key |
| ThenBy(key) | Breaks ties with a second key |
| ThenByDescending(key) | Breaks ties in descending order |
| Order() | Sorts simple values by themselves |
| Reverse() | Flips the current order |

LINQ sorting is stable. Items with equal keys keep their original order unless a ThenBy decides otherwise. Calling OrderBy twice throws away the first sort so always use ThenBy for the second key.

### 2.1 Grouping

`GroupBy` returns a sequence of groups. Each group has a `Key` and you can loop over its items or call Count and Sum on it. Groups come out in the order their first item appeared in the source.

```csharp
foreach (var g in boxes.GroupBy(x => x.Fruit))
    Console.WriteLine($"{g.Key}: {g.Sum(x => x.Kg)} kg");
```

### 2.2 Lookups

`ToLookup` groups right away and stores the result so you can index it by key. A missing key returns an empty sequence instead of throwing. Use a lookup when you will ask for many different keys from the same grouped data.

---

## 3. How Multi Key Sorting Works

The first key decides most of the order and the next key only settles ties.

![Boxes are sorted by weight descending giving 60 then two of 40 then 25 then 15 and ThenBy Farm puts the tie at 40 in Panchgani then Wai order](../images/csharp-ordering-and-grouping/thenby.png)

*OrderByDescending followed by ThenBy*

1. OrderByDescending puts heavier boxes first.
2. Two boxes weigh 40 so the first key cannot separate them.
3. ThenBy compares their farm names and puts Panchgani before Wai.
4. Every pair of boxes now has a fixed order.

---

## 4. Full Demo Program

This program sorts and groups fruit boxes. It needs .NET 10 or newer.

```csharp
List<Box> boxes =
[
    new("Wai", "strawberry", 40),
    new("Panchgani", "mulberry", 15),
    new("Wai", "mulberry", 25),
    new("Mahabaleshwar", "strawberry", 60),
    new("Panchgani", "strawberry", 40),
];

foreach (var b in boxes.OrderByDescending(x => x.Kg).ThenBy(x => x.Farm))
    Console.WriteLine($"{b.Kg} {b.Farm} {b.Fruit}");

foreach (var g in boxes.GroupBy(x => x.Fruit))
    Console.WriteLine($"{g.Key}: {g.Count()} boxes, {g.Sum(x => x.Kg)} kg");

var byFarm = from b in boxes
             group b by b.Farm into g
             orderby g.Key
             select $"{g.Key} {string.Join("+", g.Select(x => x.Kg))}";
Console.WriteLine(string.Join(" | ", byFarm));

var lookup = boxes.ToLookup(b => b.Fruit);
Console.WriteLine(lookup["mulberry"].Count());
Console.WriteLine(lookup["banana"].Count());

record Box(string Farm, string Fruit, int Kg);
```

Save it as berries.cs and run `dotnet run berries.cs` to see this output.

```plaintext
60 Mahabaleshwar strawberry
40 Panchgani strawberry
40 Wai strawberry
25 Wai mulberry
15 Panchgani mulberry
strawberry: 3 boxes, 140 kg
mulberry: 2 boxes, 40 kg
Mahabaleshwar 60 | Panchgani 15+40 | Wai 40+25
2
0
```

1. The sort lists boxes from heaviest to lightest with farm names settling the tie at 40.
2. GroupBy makes a strawberry group first because a strawberry box came first in the list.
3. Count and Sum on each group give the number of boxes and the total weight.
4. The query syntax version groups by farm and sorts the groups by key.
5. Inside each farm group the weights keep their source order.
6. The lookup returns 2 for mulberry and 0 for banana without an error.

Try these changes yourself.

- Replace ThenBy with a second OrderBy and see the tie order change.
- Group by weight instead of fruit and print each key.
- Sort the fruit groups by total weight before printing them.

---

## 5. Common Mistakes

These errors produce wrong reports.

- Calling OrderBy twice and losing the first sort.
- Expecting GroupBy to sort the groups by key.
- Calling GroupBy again and again on the same data where a lookup would be faster.
- Forgetting that string sorting uses the current culture unless you pass a comparer.

> **Golden Rule**
> 
> Use OrderBy for the main key and ThenBy for every later key. Sort groups yourself when their order matters.

---

## 6. Interview Questions

These ordering and grouping questions are common.

| Question | Short answer |
|---|---|
| How do you sort by two keys? | OrderBy for the first and ThenBy for the second |
| Is LINQ OrderBy stable? | Yes equal keys keep their original order |
| What does GroupBy return? | A sequence of groups each with a Key and its items |
| In what order do groups appear? | In the order their first item appeared in the source |
| How is ToLookup different from GroupBy? | It runs at once and allows indexing by key |

---

## 7. Quick Revision

Remember these points.

- OrderBy and OrderByDescending sort by a key.
- ThenBy breaks ties without undoing the first sort.
- LINQ sorting is stable.
- GroupBy gives groups with a Key in first seen order.
- ToLookup builds an indexable group set at once.

The next lesson **Joins in LINQ** shows how to combine two sequences by matching keys.

