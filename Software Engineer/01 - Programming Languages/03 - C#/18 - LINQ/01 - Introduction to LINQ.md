# Introduction to LINQ

*C# › LINQ*

Source: https://algorithmxlr8.io/languages/csharp/module-18-linq/csharp-introduction-to-linq

LINQ stands for Language Integrated Query. It is a set of methods and a query syntax built into C# for filtering and sorting and shaping data. The same style works on lists in memory and on databases and on XML so you learn one way to ask questions of data.

![Lists and arrays and databases through EF Core and XML or JSON data all go through one LINQ style of Where Select and OrderBy to give results you can loop over](../images/csharp-introduction-to-linq/overview.png)

*One query style for many data sources*

This lesson introduces the main LINQ methods and how they chain together. You will see a short query in both method syntax and query syntax and get a feel for when the work actually happens.

---

## 1. The Problem LINQ Solves

Plain loops for filtering and sorting take many lines and hide the real question behind the code.

### 1.1 A story from Rayagada

> 💡 **Step by Step**
> 
> - Lipika runs a farmer producer company in Rayagada that buys turmeric and millet and cashew.
> - Her reports used nested loops and temporary lists to find large turmeric sales and sort them.
> - Each new report copied a loop and changed a few lines and bugs crept in.
> - Her developer Bikash rewrote each report as a short LINQ chain that reads like the question being asked.

### 1.2 Asking a shop assistant

> 💡 **Think of It Like This**
> 
> Think of asking a shop assistant for blue cotton shirts in size 40 sorted by price. You describe what you want and the assistant fetches it. You do not walk every shelf yourself.
> 
> **Your request is the LINQ query. Blue and cotton and size 40 are Where filters. Sorted by price is OrderBy and the shirts handed over are the results.**

---

## 2. Core LINQ Methods

LINQ methods are extension methods on `IEnumerable<T>` in the `System.Linq` namespace.

| Method | What it does | Example |
|---|---|---|
| Where | Keeps items that pass a test | sales.Where(s => s.Kg > 200) |
| Select | Turns each item into something else | sales.Select(s => s.Village) |
| OrderBy | Sorts by a key | sales.OrderBy(s => s.Kg) |
| Count | Counts items or matches | sales.Count(s => s.Crop == "millet") |
| Sum | Adds a number from each item | sales.Sum(s => s.Kg) |
| Any | True if at least one item matches | sales.Any(s => s.Kg < 100) |
| First | Returns the first match or throws | sales.First(s => s.Village == "Gunupur") |

### 2.1 Two ways to write a query

Method syntax chains calls with lambdas. Query syntax looks a little like SQL and the compiler turns it into the same method calls.

```csharp
var names = sales.Where(s => s.Kg >= 200).Select(s => s.Village);

var same = from s in sales
           where s.Kg >= 200
           select s.Village;
```

### 2.2 When the work happens

Methods like Where and Select and OrderBy do not run straight away. They build a query that runs when you loop over it. Methods like Count and Sum and First run immediately and return a single value. A later lesson covers this deferred execution in detail.

---

## 3. How a Chain Flows

Each method takes the sequence from the previous step and passes a new one on.

![Five sales go through a Where on crop that leaves two turmeric sales then a Where on weight then OrderByDescending and finally Select turns them into text lines](../images/csharp-introduction-to-linq/pipeline.png)

*Items flowing through a LINQ chain*

1. The first Where keeps only turmeric sales.
2. The second Where keeps those above 200 kg.
3. OrderByDescending puts the largest sale first.
4. Select turns each record into a line of text ready to print.

---

## 4. Full Demo Program

This program answers a few questions about crop sales. It needs .NET 10 or newer.

```csharp
List<Sale> sales =
[
    new("Gunupur", "turmeric", 320),
    new("Bissam", "millet", 150),
    new("Kashipur", "turmeric", 210),
    new("Muniguda", "cashew", 90),
    new("Gunupur", "millet", 260),
];

var bigTurmeric = sales
    .Where(s => s.Crop == "turmeric")
    .Where(s => s.Kg > 200)
    .OrderByDescending(s => s.Kg)
    .Select(s => $"{s.Village} {s.Kg} kg");

foreach (var line in bigTurmeric)
    Console.WriteLine(line);

Console.WriteLine(sales.Count(s => s.Crop == "millet"));
Console.WriteLine(sales.Sum(s => s.Kg));
Console.WriteLine(sales.Any(s => s.Kg < 100));
Console.WriteLine(sales.First(s => s.Village == "Gunupur").Crop);

var query = from s in sales
            where s.Kg >= 200
            orderby s.Village
            select s.Village;
Console.WriteLine(string.Join(", ", query));

record Sale(string Village, string Crop, int Kg);
```

Save it as crops.cs and run `dotnet run crops.cs` to see this output.

```plaintext
Gunupur 320 kg
Kashipur 210 kg
2
1030
True
turmeric
Gunupur, Gunupur, Kashipur
```

1. The chain finds two turmeric sales over 200 kg and prints the larger one first.
2. Count with a test finds two millet sales.
3. Sum adds every weight to reach 1030.
4. Any finds the 90 kg cashew sale so it prints True.
5. First returns the first Gunupur sale which is turmeric.
6. The query syntax version lists villages with 200 kg or more in name order.

Try these changes yourself.

- Change the first Where to millet and predict the new lines.
- Replace First with `FirstOrDefault` and search for a village that is not there.
- Rewrite the query syntax version in method syntax.

---

## 5. Common Mistakes

Beginners often trip on these.

- Forgetting the `using System.Linq` directive in projects without implicit usings.
- Calling First when the sequence might be empty and getting an InvalidOperationException.
- Expecting Where to change the original list when it only produces a new sequence.
- Looping over the same query many times and running the work again each time.

> **Golden Rule**
> 
> Write LINQ that reads like the question you are asking. Use FirstOrDefault when there may be no match.

---

## 6. Interview Questions

LINQ basics are asked in nearly every .NET interview.

| Question | Short answer |
|---|---|
| What is LINQ? | A query feature in C# for filtering and sorting and shaping data from many sources |
| What type do LINQ methods extend? | IEnumerable of T for memory and IQueryable of T for databases |
| Does Where change the source list? | No it returns a new sequence |
| What is the difference between First and FirstOrDefault? | First throws when nothing matches and FirstOrDefault returns the default |
| Are query syntax and method syntax different at run time? | No the compiler turns query syntax into method calls |

---

## 7. Quick Revision

Remember these points.

- LINQ gives one query style for many data sources.
- Where filters and Select shapes and OrderBy sorts.
- Count and Sum and Any and First return single values.
- Query syntax compiles to the same method calls.
- Most LINQ methods run only when you loop over the result.

The next lesson **Query Syntax and Method Syntax** compares the two ways of writing queries side by side.

