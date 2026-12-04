# Filtering and Projection

*C# › LINQ*

Source: https://algorithmxlr8.io/languages/csharp/module-18-linq/csharp-filtering-and-projection

Filtering keeps the items you want and projection turns each item into a new shape. In LINQ `Where` does the filtering and `Select` does the projection. Together they answer most everyday questions such as which orders are large and what are their ids.

![Four tour records go through Where with price up to 400 which keeps three and then Select turns them into three tour name strings](../images/csharp-filtering-and-projection/overview.png)

*Filter first and then project*

This lesson covers Where and Select in depth along with their relatives. You will flatten nested lists with SelectMany and filter by type and by position.

---

## 1. The Problem Filtering and Projection Solve

Raw data usually has more items and more fields than a screen or report needs.

### 1.1 A story from Sasaram

> 💡 **Step by Step**
> 
> - Ritu runs a tour desk in Sasaram that sells trips to the old tomb and Rohtas fort and nearby waterfalls.
> - Her booking app loaded every tour record with prices and stops and guide details for each screen.
> - The budget page only needed tour names under 400 rupees and the map only needed a list of stops.
> - Her developer Amit used Where and Select and SelectMany to give each screen exactly what it needed.

### 1.2 A sieve and a mould

> 💡 **Think of It Like This**
> 
> Think of a sweet maker who first sifts flour to remove lumps and then presses the dough into moulds to make shapes. Sifting decides what stays and the mould decides the final form.
> 
> **The sieve is Where. The mould is Select. SelectMany is like opening several packets and pouring them into one bowl.**

---

## 2. Filtering Methods

These methods decide which items move on to the next step. None of them change the source collection.

| Method | Keeps |
|---|---|
| Where(test) | Items that pass a test |
| Where((x, i) => ...) | Items chosen by value and position |
| OfType() | Items of a given type only |
| Distinct() and DistinctBy(key) | The first of each unique value or key |
| Skip(n) and Take(n) | Items after the first n or the first n items |
| SkipWhile and TakeWhile | Items after or before a test first fails |

### 2.1 Projection with Select

Select can return a single field or a calculated value or a whole new object. An anonymous type like `new { t.Name, WithGst = t.Price * 118 / 100 }` is handy for shapes used in one place. Select also has an overload that gives the position of each item.

### 2.2 Flattening with SelectMany

When each item holds a collection Select would give a list of lists. `SelectMany` flattens them into one sequence so you can filter or count across all of them. A second overload also passes the outer item along so you can pair each stop with its tour name.

---

## 3. How SelectMany Flattens

SelectMany walks each outer item and yields every inner item in turn.

![Three tours each with their own stops go through SelectMany into one flat list of five stops and Distinct leaves four unique stops](../images/csharp-filtering-and-projection/selectmany.png)

*Flattening nested stops into one list*

1. The first tour gives Sasaram and Rohtas.
2. The second tour gives Rohtas again.
3. The third tour gives Tutla and Manjhar and the empty tour gives nothing.
4. Distinct removes the repeated Rohtas so four stops remain.

---

## 4. Full Demo Program

This program filters and reshapes tour data for different screens. It needs .NET 10 or newer.

```csharp
List<Tour> tours =
[
    new("Tomb visit", 150, ["Sasaram", "Rohtas"]),
    new("Fort trek", 400, ["Rohtas"]),
    new("Waterfall day", 650, ["Tutla", "Manjhar"]),
    new("Night walk", 100, []),
];

var cheap = tours.Where(t => t.Price <= 400).Select(t => t.Name);
Console.WriteLine(string.Join(", ", cheap));

var numbered = tours.Select((t, i) => $"{i + 1}. {t.Name}");
Console.WriteLine(string.Join(" | ", numbered));

var cards = tours.Select(t => new { t.Name, WithGst = t.Price * 118 / 100 });
foreach (var c in cards.Where(c => c.WithGst > 400))
    Console.WriteLine($"{c.Name} {c.WithGst}");

var stops = tours.SelectMany(t => t.Stops).Distinct().Order();
Console.WriteLine(string.Join(", ", stops));

object[] mixed = [12, "Rohtas", 7, "Tutla", 3.5];
Console.WriteLine(mixed.OfType<int>().Sum());

int[] queue = [3, 5, 8, 2, 9, 4];
Console.WriteLine(string.Join(" ", queue.Skip(1).Take(3)));
Console.WriteLine(string.Join(" ", queue.TakeWhile(n => n < 8)));

record Tour(string Name, int Price, string[] Stops);
```

Save it as tours.cs and run `dotnet run tours.cs` to see this output.

```plaintext
Tomb visit, Fort trek, Night walk
1. Tomb visit | 2. Fort trek | 3. Waterfall day | 4. Night walk
Fort trek 472
Waterfall day 767
Manjhar, Rohtas, Sasaram, Tutla
19
5 8 2
3 5
```

1. Where keeps three tours at 400 rupees or less and Select keeps only their names.
2. The index overload of Select numbers each tour from 1.
3. An anonymous type adds 18 percent GST and the second Where keeps prices above 400.
4. SelectMany flattens the stops and Distinct removes Rohtas the second time.
5. `Order` sorts the stop names because Distinct does not promise any order.
6. `OfType<int>` picks 12 and 7 from the mixed array so the sum is 19.
7. Skip and Take pick a window and TakeWhile stops at the first number that is 8 or more.

Try these changes yourself.

- Replace SelectMany with Select and print the type of the result.
- Use `DistinctBy(t => t.Price / 500)` on the tours and print the names.
- Change TakeWhile to SkipWhile and predict the output.

---

## 5. Common Mistakes

These mistakes are common with Where and Select.

- Selecting before filtering so the Where can no longer see the fields it needs.
- Using Select on nested lists and getting a sequence of lists instead of SelectMany.
- Relying on the order of Distinct output without sorting it.
- Returning anonymous types from public methods where a record is needed.

> **Golden Rule**
> 
> Filter with Where as early as possible and project with Select into only the fields you need. Use SelectMany whenever each item holds a collection.

---

## 6. Interview Questions

These questions check practical LINQ skills.

| Question | Short answer |
|---|---|
| What is projection in LINQ? | Turning each item into a new shape with Select |
| What is the difference between Select and SelectMany? | SelectMany flattens nested collections into one sequence |
| How do you keep only items of one type? | OfType of T |
| What is an anonymous type? | A compiler made type with read only properties used locally |
| How do you page through results? | Skip the earlier items and Take the page size |

---

## 7. Quick Revision

Remember these points.

- Where filters and Select projects.
- SelectMany flattens nested collections.
- OfType filters by type and Distinct removes repeats.
- Skip and Take and their While forms filter by position.
- Anonymous types suit local projections.

The next lesson **Ordering and Grouping** shows how to sort results and gather them into groups.

