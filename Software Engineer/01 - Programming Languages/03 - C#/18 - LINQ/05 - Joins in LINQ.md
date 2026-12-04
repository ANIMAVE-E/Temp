# Joins in LINQ

*C# › LINQ*

Source: https://algorithmxlr8.io/languages/csharp/module-18-linq/csharp-joins-in-linq

A join combines two sequences by matching a key in each. LINQ gives you `Join` for an inner join and `GroupJoin` for a list of matches per item. A left join is built from GroupJoin plus `DefaultIfEmpty`.

![Farmers with Id and Village and deliveries with FarmerId and Quintals go into a Join on Id equals FarmerId and produce pairs like Ashta 45](../images/csharp-joins-in-linq/overview.png)

*Joining two lists on a shared key*

This lesson shows all three joins in both method syntax and query syntax. You will see which rows each join keeps and which it drops.

---

## 1. The Problem Joins Solve

Related data often lives in separate lists linked only by an id.

### 1.1 A story from Sehore

> 💡 **Step by Step**
> 
> - Archana manages a wheat procurement centre in Sehore that buys sharbati wheat from nearby villages.
> - Farmer details sat in one list and daily deliveries in another with only a farmer id.
> - Her report code looped over every farmer and then over every delivery to find matches.
> - Her developer Mukesh rewrote it with LINQ joins and the report also started showing farmers who delivered nothing.

### 1.2 Matching tokens

> 💡 **Think of It Like This**
> 
> Think of a cloakroom at a wedding hall. Each bag gets a token number and each guest keeps the same number on a slip. At the end the attendant matches slips to bags by number.
> 
> **The guests are the outer list and the bags are the inner list. The token number is the key. Matching slip to bag is the join.**

---

## 2. Three Kinds of Join

Each join answers a slightly different question.

![Joining four farmers and four deliveries gives three matched pairs with Join and four farmers with lists from GroupJoin and five rows with none for gaps from the left join](../images/csharp-joins-in-linq/kinds.png)

*What each join keeps*

| Join | Method syntax | Query syntax | Keeps |
|---|---|---|---|
| Inner | Join | join on equals | Only matching pairs |
| Group | GroupJoin | join on equals into | Each outer item with its matches |
| Left outer | GroupJoin then SelectMany with DefaultIfEmpty | join into then from DefaultIfEmpty | Every outer item even with no match |

### 2.1 Writing a join

The method form takes the inner list and two key selectors and a result selector. The query form uses `equals` instead of `==` and the outer key must come first.

```csharp
var pairs = farmers.Join(deliveries,
    f => f.Id,
    d => d.FarmerId,
    (f, d) => $"{f.Village} {d.Quintals}");

var same = from f in farmers
           join d in deliveries on f.Id equals d.FarmerId
           select $"{f.Village} {d.Quintals}";
```

### 2.2 Order and cost

Results follow the order of the outer list and matches follow the order of the inner list. LINQ to Objects builds a hash lookup of the inner keys first so a join is roughly O(n plus m) rather than a nested loop. .NET 10 also adds ready made `LeftJoin` and `RightJoin` methods.

---

## 3. Building a Left Outer Join

A left join keeps every outer item and fills a gap when nothing matches. In SQL you would write LEFT JOIN and LINQ needs a few more steps to get the same result.

1. GroupJoin pairs each farmer with a possibly empty list of deliveries.
2. `DefaultIfEmpty` turns an empty list into a list holding one null value.
3. A second `from` flattens the lists so each farmer appears once per delivery or once with a null value.
4. The select handles the null with `?.` and `??`.

---

## 4. Full Demo Program

This program joins farmers and wheat deliveries in every way. It needs .NET 10 or newer.

```csharp
List<Farmer> farmers =
[
    new(1, "Ashta"),
    new(2, "Ichhawar"),
    new(3, "Nasrullaganj"),
    new(4, "Budhni"),
];

List<Delivery> deliveries =
[
    new(2, 30),
    new(1, 45),
    new(2, 20),
    new(5, 10),
];

var joined = farmers.Join(
    deliveries,
    f => f.Id,
    d => d.FarmerId,
    (f, d) => $"{f.Village} {d.Quintals}");
Console.WriteLine(string.Join(", ", joined));

var big = from f in farmers
          join d in deliveries on f.Id equals d.FarmerId
          where d.Quintals >= 30
          select f.Village;
Console.WriteLine(string.Join(", ", big));

var totals = from f in farmers
             join d in deliveries on f.Id equals d.FarmerId into ds
             select $"{f.Village} {ds.Sum(x => x.Quintals)}";
foreach (var line in totals)
    Console.WriteLine(line);

var left = from f in farmers
           join d in deliveries on f.Id equals d.FarmerId into ds
           from x in ds.DefaultIfEmpty()
           select $"{f.Village}:{x?.Quintals.ToString() ?? "none"}";
Console.WriteLine(string.Join(" ", left));

record Farmer(int Id, string Village);
record Delivery(int FarmerId, int Quintals);
```

Save it as wheat.cs and run `dotnet run wheat.cs` to see this output.

```plaintext
Ashta 45, Ichhawar 30, Ichhawar 20
Ashta, Ichhawar
Ashta 45
Ichhawar 50
Nasrullaganj 0
Budhni 0
Ashta:45 Ichhawar:30 Ichhawar:20 Nasrullaganj:none Budhni:none
```

1. The inner join keeps three pairs in farmer order and drops the delivery from unknown farmer 5.
2. The query join with a where clause keeps only deliveries of 30 quintals or more.
3. The group join gives every farmer a total and farmers with no deliveries get 0.
4. The left join lists every farmer and prints none where no delivery matched.

Try these changes yourself.

- Swap farmers and deliveries in the inner join and compare the order.
- Add a farmer with id 5 and see the lost delivery appear.
- Count how many deliveries each farmer made with the group join.

---

## 5. Common Mistakes

These mistakes give wrong totals or missing rows.

- Using an inner join for a report that must list every farmer.
- Writing the inner key before the outer key in a query join.
- Using `==` in a query join where the keyword equals is required.
- Forgetting that DefaultIfEmpty gives null for classes and must be handled.

> **Golden Rule**
> 
> Ask whether every outer item must appear in the result. If yes use a group join or a left join and not an inner join.

---

## 6. Interview Questions

Join questions are standard for data heavy roles.

| Question | Short answer |
|---|---|
| What does Join return? | Only pairs where the keys match |
| How do you write a left join in LINQ? | GroupJoin then DefaultIfEmpty and a second from |
| Why does query join use equals? | To make clear which side is the outer key and which is the inner key |
| What is GroupJoin? | Each outer item paired with a sequence of its matches |
| Is a LINQ join a nested loop? | No it builds a lookup of inner keys first |

---

## 7. Quick Revision

Remember these points.

- Join is an inner join on matching keys.
- GroupJoin gives each outer item its list of matches.
- Left joins use GroupJoin with DefaultIfEmpty.
- Query joins use equals with the outer key first.
- Results follow outer order then inner order.

The next lesson **Deferred Execution** explains exactly when a LINQ query runs.

