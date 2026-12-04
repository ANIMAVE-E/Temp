# Deferred Execution

*C# › LINQ*

Source: https://algorithmxlr8.io/languages/csharp/module-18-linq/csharp-deferred-execution

Most LINQ queries do not run when you write them. They store a recipe and run only when something loops over the result. This is called deferred execution and it explains many surprises such as queries that see later changes or run their work twice.

![Writing var big equals sightings Where stores a query recipe without running it and the filter runs only on foreach or ToList using the data at that moment](../images/csharp-deferred-execution/overview.png)

*A query runs when it is enumerated*

This lesson shows when a query actually runs and which methods force it to run at once. You will see how deferred queries react to changed data and captured variables and how to take a snapshot when you need one.

---

## 1. The Problem Deferred Execution Causes and Solves

Lazy queries save work but can surprise you.

### 1.1 A story from Seoni

> 💡 **Step by Step**
> 
> - Sapna runs a wildlife safari booking office near Seoni and logs tiger sightings from camera traps.
> - Her dashboard built a query for large groups once and showed it on two panels.
> - The panels showed different numbers because a new sighting arrived between the two loops.
> - Her developer Gaurav explained deferred execution and added ToList so both panels read one snapshot.

### 1.2 A recipe and a meal

> 💡 **Think of It Like This**
> 
> Think of a recipe card for lemon rice in a hostel kitchen. Writing the card cooks nothing. Each time the cook follows it a fresh pot is made with whatever is in the store that day.
> 
> **The recipe card is the LINQ query. Cooking is enumerating with foreach. Packing a tiffin from one pot is calling ToList to keep a snapshot.**

---

## 2. Deferred and Immediate Methods

LINQ methods fall into two groups.

| Deferred | Immediate |
|---|---|
| Where and Select | ToList and ToArray and ToDictionary |
| OrderBy and ThenBy | Count and Sum and Average |
| GroupBy and Join | First and Single and Last |
| Skip and Take | Any and All and Contains |
| Distinct and SelectMany | Max and Min and Aggregate |

Deferred methods return a new `IEnumerable<T>` that has not done any work. Immediate methods return a value or a collection and run the whole query at that moment.

### 2.1 Each loop runs the query again

Every foreach over a deferred query repeats all of its work. Calling Count and then looping does the filtering twice. For a database query that means two trips to the server.

### 2.2 Errors appear late

Because nothing runs at definition an exception inside a lambda appears only while looping. The line that built the query looks fine and the failure shows up far away.

---

## 3. Seeing Fresh Data

A deferred query reads the source each time it runs.

![The first loop over sightings 3 8 5 9 gives 8 5 9 and after adding 12 the same query gives 8 5 9 12 while a ToList snapshot keeps 8 5 9](../images/csharp-deferred-execution/rerun.png)

*Live query versus snapshot*

1. The query keeps a reference to the list and not a copy.
2. Adding an item changes what the next loop sees.
3. Captured variables are read when the query runs so a later change to them counts.
4. ToList copies the results at one moment and never changes after that.

---

## 4. Full Demo Program

This program logs each filter check to show exactly when the query runs. It needs .NET 10 or newer.

```csharp
var sightings = new List<int> { 3, 8, 5 };
var log = new List<string>();

var big = sightings.Where(n =>
{
    log.Add($"check {n}");
    return n >= 5;
});

Console.WriteLine($"checks so far {log.Count}");

sightings.Add(9);
Console.WriteLine(string.Join(" ", big));
Console.WriteLine($"checks so far {log.Count}");

Console.WriteLine(big.Count());
Console.WriteLine($"checks so far {log.Count}");

var snapshot = big.ToList();
sightings.Add(12);
Console.WriteLine(string.Join(" ", snapshot));
Console.WriteLine(string.Join(" ", big));

int limit = 6;
var aboveLimit = sightings.Where(n => n > limit);
limit = 10;
Console.WriteLine(string.Join(" ", aboveLimit));

var risky = new[] { "4", "x" }.Select(s => int.Parse(s));
Console.WriteLine("query built");
try
{
    foreach (var value in risky)
        Console.WriteLine(value);
}
catch (FormatException)
{
    Console.WriteLine("failed while looping");
}
```

Save it as tigers.cs and run `dotnet run tigers.cs` to see this output.

```plaintext
checks so far 0
8 5 9
checks so far 4
3
checks so far 8
8 5 9
8 5 9 12
12
query built
4
failed while looping
```

1. Building the query performs zero checks.
2. Adding 9 before the loop means the loop sees it and prints 8 5 9 after four checks.
3. Count runs the whole query again so the checks rise to eight.
4. The ToList snapshot stays 8 5 9 while the live query also picks up 12.
5. The limit query uses 10 and not 6 because the variable is read when the loop runs.
6. The bad number fails only inside the loop after 4 has already printed.

Try these changes yourself.

- Call `big.ToList()` once and loop over that list twice and check the log count.
- Move `limit = 10` below the print line and predict the new output.
- Write a method with `yield return` that prints a line before each item.

---

## 5. Common Mistakes

Deferred execution causes these bugs.

- Looping over the same expensive query several times without caching it.
- Returning a query over a database context that is disposed before the caller loops.
- Changing a captured variable after building a query and forgetting the query will see it.
- Expecting an exception at the line that defines the query.

> **Golden Rule**
> 
> Call ToList or ToArray when you need the results more than once or need a fixed snapshot. Keep queries deferred when they are used once.

---

## 6. Interview Questions

Deferred execution is one of the most asked LINQ topics.

| Question | Short answer |
|---|---|
| What is deferred execution? | A query runs only when its result is enumerated |
| Name methods that run immediately. | ToList and ToArray and Count and First and Sum |
| Why can a query run twice by accident? | Each enumeration repeats the work |
| Does a deferred query see later changes to its source? | Yes because it reads the source when it runs |
| How do you take a snapshot? | Call ToList or ToArray |

---

## 7. Quick Revision

Remember these points.

- Deferred queries store a recipe and run on enumeration.
- Every loop repeats the work.
- They see source changes and captured variable changes.
- ToList and Count and First run at once.
- Exceptions appear while looping and not at definition.

The next lesson **Aggregation Methods** covers Sum and Average and Aggregate which run immediately and return one value.

