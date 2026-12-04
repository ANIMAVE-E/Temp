# Aggregation Methods

*C# › LINQ*

Source: https://algorithmxlr8.io/languages/csharp/module-18-linq/csharp-aggregation-methods

Aggregation methods reduce a whole sequence to a single value. LINQ gives ready methods like `Sum` and `Average` and `Max` and a general one called `Aggregate` for any other summary. All of them run the query immediately.

![Five cane loads of 120 80 150 90 and 60 go into an aggregation method giving 500 with Sum and 100 with Average and 150 with Max and the Powayan load with MinBy](../images/csharp-aggregation-methods/overview.png)

*Many values reduced to one*

This lesson covers the built in aggregates and how they behave on empty sequences. You will use MinBy and MaxBy to find whole items and write a custom fold with Aggregate.

---

## 1. The Problem Aggregation Solves

Reports end in totals and averages and extremes.

### 1.1 A story from Shahjahanpur

> 💡 **Step by Step**
> 
> - Preeti runs the weighbridge at a sugar mill near Shahjahanpur where cane arrives by tractor.
> - Her daily summary used a loop with a running total and separate variables for the smallest and largest loads.
> - One day the list was empty and the code reported a smallest load of 2147483647 quintals.
> - Her developer Saurabh replaced the loop with LINQ aggregates and handled the empty day on purpose.

### 1.2 The day end summary

> 💡 **Think of It Like This**
> 
> Think of a shopkeeper closing for the night. He does not read out every bill. He reports the total sales and the biggest bill and how many customers came.
> 
> **The pile of bills is the sequence. Total sales is Sum and the biggest bill is Max. The count of customers is Count and a custom summary line is Aggregate.**

---

## 2. Built in Aggregates

Each method takes an optional selector that picks the number to use.

| Method | Returns | On an empty sequence |
|---|---|---|
| Count and LongCount | Number of items | 0 |
| Sum | Total of the selected values | 0 |
| Average | Mean as a double | Throws InvalidOperationException |
| Min and Max | Smallest or largest value | Throws for value types |
| MinBy and MaxBy | The whole item with the smallest or largest key | Returns null for reference types |
| CountBy | Count per key as pairs | Empty sequence |

### 2.1 MinBy and MaxBy

Max returns the largest number but you often want the item that holds it. `MaxBy(l => l.Quintals)` returns the whole load record so you can read its village. These arrived in .NET 6. When two items share the largest key MaxBy returns the first one it met.

### 2.2 Empty sequences

Sum and Count are safe on empty input. Max and Min and Average throw because there is no sensible answer. Use `DefaultIfEmpty()` before Max or check `Any()` first when the data may be empty.

---

## 3. Custom Folds with Aggregate

`Aggregate` carries an accumulator through the sequence and lets you decide how each item changes it.

![Starting from the seed start the accumulator becomes start then Tilhar and then adds Powayan and after three more loads becomes the final route string with all five villages](../images/csharp-aggregation-methods/aggregate.png)

*How Aggregate builds a result step by step*

1. You give a seed value which is the starting accumulator.
2. For each item your lambda takes the accumulator and the item and returns the new accumulator.
3. The value left after the last item is the result.
4. Without a seed the first item becomes the starting value and an empty sequence throws an exception.

---

## 4. Full Demo Program

This program summarises a day of cane loads at the mill. It needs .NET 10 or newer.

```csharp
List<Load> loads =
[
    new("Tilhar", 120),
    new("Powayan", 80),
    new("Jalalabad", 150),
    new("Tilhar", 90),
    new("Powayan", 60),
];

Console.WriteLine(loads.Count);
Console.WriteLine(loads.Sum(l => l.Quintals));
Console.WriteLine(loads.Average(l => l.Quintals));
Console.WriteLine(loads.Min(l => l.Quintals));
Console.WriteLine(loads.Max(l => l.Quintals));
Console.WriteLine(loads.MaxBy(l => l.Quintals)!.Village);
Console.WriteLine(loads.MinBy(l => l.Quintals)!.Village);

var route = loads.Aggregate("start", (acc, l) => $"{acc} > {l.Village}");
Console.WriteLine(route);

var biggest = loads.Select(l => l.Quintals).Aggregate((a, b) => a > b ? a : b);
Console.WriteLine(biggest);

foreach (var (village, count) in loads.CountBy(l => l.Village).OrderBy(p => p.Key))
    Console.WriteLine($"{village} {count}");

int[] none = [];
Console.WriteLine(none.Sum());
try
{
    Console.WriteLine(none.Max());
}
catch (InvalidOperationException)
{
    Console.WriteLine("Max of empty fails");
}
Console.WriteLine(none.DefaultIfEmpty().Max());

record Load(string Village, int Quintals);
```

Save it as cane.cs and run `dotnet run cane.cs` to see this output.

```plaintext
5
500
100
60
150
Jalalabad
Powayan
start > Tilhar > Powayan > Jalalabad > Tilhar > Powayan
150
Jalalabad 1
Powayan 2
Tilhar 2
0
Max of empty fails
0
```

1. Five loads add up to 500 quintals with an average of 100.
2. Min and Max give 60 and 150 while MinBy and MaxBy give the villages behind those loads.
3. Aggregate with a seed builds the route string one village at a time.
4. Aggregate without a seed finds the biggest load by keeping the larger of each pair.
5. CountBy counts loads per village and OrderBy makes the printed order stable.
6. On an empty array Sum gives 0 and Max throws while DefaultIfEmpty makes Max return 0.

Try these changes yourself.

- Call `none.Average()` and read the exception message.
- Use Aggregate to multiply all quintal values and watch for overflow.
- Find the village with the most total cane using GroupBy and MaxBy.

---

## 5. Common Mistakes

These mistakes cause crashes or wrong numbers.

- Calling Max or Average on data that might be empty.
- Using Max and then searching again for the item when MaxBy does it in one pass.
- Summing large int values and overflowing without noticing.
- Forgetting that Average returns a double even for int input.

> **Golden Rule**
> 
> Guard Max and Min and Average against empty data. Reach for MaxBy and MinBy when you need the item and not only the number.

---

## 6. Interview Questions

Aggregation questions often include an empty list twist.

| Question | Short answer |
|---|---|
| What does Sum return for an empty list? | 0 |
| What does Max do on an empty int list? | Throws InvalidOperationException |
| What is the difference between Max and MaxBy? | Max returns the value and MaxBy returns the item |
| What does Aggregate do? | Folds a sequence into one value with an accumulator |
| Are aggregates deferred? | No they run the query immediately |

---

## 7. Quick Revision

Remember these points.

- Aggregates turn a sequence into one value.
- Sum and Count are safe on empty input.
- Max and Min and Average throw on empty value type input.
- MinBy and MaxBy return whole items.
- Aggregate handles any custom fold.

This completes Module 18. The next lesson **Threads in C#** starts the async programming module with the basics of running work in parallel.

