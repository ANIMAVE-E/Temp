# IComparable and IEquatable

*C# › Interfaces*

Source: https://algorithmxlr8.io/languages/csharp/module-12-interfaces/csharp-icomparable-and-iequatable

`IComparable<T>` and `IEquatable<T>` are two small interfaces from the .NET library. The first tells the framework how to order your objects. The second tells it when two of your objects count as equal.

![lots.Sort asks pairs of lots to compare and CompareTo returns negative to put a first or zero for the same position or positive to put a after b](../images/csharp-icomparable-and-iequatable/overview.png)

*Sorting asks CompareTo about pairs of objects*

This lesson shows how to implement both interfaces on one type. You will sort a list with no extra code and search it by value. You will also learn how these interfaces fit with Equals and GetHashCode from System.Object.

---

## 1. Why These Interfaces Exist

The framework cannot guess how your own types should be sorted or compared. Numbers and strings know their order but a garlic lot does not.

### 1.1 A story from Mandsaur

> 💡 **Step by Step**
> 
> - Payal trades garlic lots at the Mandsaur market yard and Lokesh writes her auction app.
> - Calling `Sort` on a list of lots threw an exception because the list had no idea how to order them.
> - Searching for a lot with `Contains` always returned false even when the data matched.
> - He implemented IComparable to order by quantity and IEquatable to compare by value and both worked.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of an auctioneer lining up sacks for bidding. He needs one rule to decide which sack goes first and another rule to decide whether two sacks are the same lot. Without the rules his helpers cannot line anything up.
> 
> **The rule for the queue is CompareTo. The rule for sameness is Equals. The helpers are framework methods like Sort and Contains that follow those rules.**

---

## 2. IComparable of T

It has one method `int CompareTo(T? other)`.

| Return value | Meaning |
|---|---|
| Negative | This object comes before other |
| Zero | Both sort to the same position |
| Positive | This object comes after other |

- Compare the main key first and use a second key only when the first is equal.
- Built in types like `int` and `string` already implement it so call their CompareTo.
- `int.CompareTo` returns exactly minus one or zero or one.
- By convention a non null object comes after null so return a positive value when other is `null`.

Once a type implements it `List.Sort` and `Array.Sort` and LINQ `Order` all work with no extra arguments. For a different order you can pass an `IComparer<T>` or a lambda. The interface defines the natural order of the type while a comparer gives extra orders for special screens such as a price report.

---

## 3. IEquatable of T

It has one method `bool Equals(T? other)` that compares two objects of the same type.

![lots.Contains asks EqualityComparer Default which uses the typed Equals when the type implements IEquatable and falls back to Equals of object otherwise](../images/csharp-icomparable-and-iequatable/equal.png)

*Collections prefer the typed Equals when it exists*

1. Collection methods such as Contains and IndexOf use `EqualityComparer<T>.Default`.
2. When T implements IEquatable that comparer calls the typed Equals directly.
3. For structs the typed version avoids boxing which makes it faster.
4. You must still override `Equals(object)` and `GetHashCode` so every path agrees.

Keep the rules consistent. Objects that are equal must have equal hash codes and CompareTo should return zero for them. If these rules disagree a sorted set and a hash set can hold different items for the same data which is very hard to debug.

---

## 4. Full Demo Program

This program sorts and searches garlic lots. It needs .NET 10 or newer to run with `dotnet run garlic.cs`.

```csharp
var lots = new List<GarlicLot>
{
    new("Lot C", 42, 95),
    new("Lot A", 30, 110),
    new("Lot B", 42, 80),
};
lots.Sort();
foreach (var lot in lots)
{
    Console.WriteLine(lot);
}

var x = new GarlicLot("Lot A", 30, 110);
Console.WriteLine(x.Equals(lots[0]));
Console.WriteLine(x.CompareTo(lots[2]));
Console.WriteLine(lots.Contains(new GarlicLot("Lot B", 42, 80)));
Console.WriteLine(lots.IndexOf(new GarlicLot("Lot C", 42, 95)));

class GarlicLot(string name, int quintals, int pricePerKg) : IComparable<GarlicLot>, IEquatable<GarlicLot>
{
    public string Name { get; } = name;
    public int Quintals { get; } = quintals;
    public int PricePerKg { get; } = pricePerKg;

    public int CompareTo(GarlicLot? other)
    {
        if (other is null)
        {
            return 1;
        }
        int byQty = Quintals.CompareTo(other.Quintals);
        return byQty != 0 ? byQty : PricePerKg.CompareTo(other.PricePerKg);
    }

    public bool Equals(GarlicLot? other) =>
        other is not null && Name == other.Name && Quintals == other.Quintals && PricePerKg == other.PricePerKg;

    public override bool Equals(object? obj) => Equals(obj as GarlicLot);

    public override int GetHashCode() => HashCode.Combine(Name, Quintals, PricePerKg);

    public override string ToString() => $"{Name} {Quintals} q at Rs {PricePerKg}";
}
```

The output is below.

```plaintext
Lot A 30 q at Rs 110
Lot B 42 q at Rs 80
Lot C 42 q at Rs 95
True
-1
True
2
```

1. Sort orders by quintals so Lot A with 30 comes first.
2. Lots B and C both have 42 so the price breaks the tie and 80 comes before 95.
3. A new Lot A with the same data equals the first item in the list.
4. Comparing 30 quintals with 42 gives minus one.
5. Contains and IndexOf find lots by value through the typed Equals.

Try these changes yourself.

- Sort by price only and predict the new order.
- Use `lots.Sort((a, b) => b.Quintals.CompareTo(a.Quintals))` for a largest first order.
- Remove IEquatable and the Equals overrides and check what Contains returns.

---

## 5. Common Mistakes

These bugs are easy to write.

- Returning `a - b` from CompareTo which can overflow for large numbers.
- Implementing IEquatable without overriding Equals of object and GetHashCode.
- Comparing different fields in CompareTo and Equals so the two disagree.
- Expecting `<` and `>` operators to work just because CompareTo exists.

> **Golden Rule**
> 
> Use the CompareTo of built in types inside your own CompareTo. Keep Equals and GetHashCode and CompareTo based on the same fields.

---

## 6. Interview Questions

These show up in .NET collections questions.

| Question | Short answer |
|---|---|
| What does CompareTo return? | Negative or zero or positive to show order |
| Who calls CompareTo? | Sort methods and sorted collections |
| Why implement IEquatable of T? | Typed fast equality used by collections and no boxing for structs |
| What else must you override with IEquatable? | Equals of object and GetHashCode |
| How do you sort a different way without changing the class? | Pass an IComparer or a comparison lambda |

---

## 7. Quick Revision

Remember these points.

- IComparable gives a natural sort order through CompareTo.
- CompareTo returns negative or zero or positive.
- IEquatable gives typed equality through Equals of T.
- Collections use these interfaces automatically.
- Keep comparison and equality and hash codes consistent.

The next lesson **IDisposable** shows how objects release files and connections with Dispose and the using statement.

