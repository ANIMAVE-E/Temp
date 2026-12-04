# The foreach Loop

*C# › Loops*

Source: https://algorithmxlr8.io/languages/csharp/module-6-loops/csharp-the-foreach-loop

Most loops in real code walk through a collection and do something with each item. Writing an index and a length check every time is noisy and easy to get wrong. The foreach loop hands you each item in turn with no index at all. It works on arrays and lists and strings and anything else that can be enumerated.

![The mangoes array gives an enumerator that tracks the place and MoveNext checks for another item and while True name gets Current and the body runs and when False the loop ends](../images/csharp-the-foreach-loop/overview.png)

*What foreach does under the hood*

This lesson covers the syntax of foreach and how it works inside. You will learn its two key limits and when a for loop is the better choice.

---

## 1. Visit Every Item

Index bugs disappear when you stop using indexes.

### 1.1 A story from Dharmapuri

> 💡 **Step by Step**
> 
> - Senthil runs a mango trading yard in Dharmapuri that buys from orchards across the district.
> - His daily report used for loops with indexes and one report skipped the last variety because of a wrong bound.
> - His daughter Kalaivani rewrote the loops with foreach so each variety and crate is visited exactly once.
> - The reports have not missed an item since then.

### 1.2 No index to get wrong

foreach starts at the first item and stops after the last one. There is no starting number to choose and no bound to check. The code also says what it means which is do this for each item.

> 💡 **Think of It Like This**
> 
> Think of a ticket checker walking through a train coach. He goes from one passenger to the next and checks each ticket. He does not need seat numbers to know he has covered everyone.
> 
> **The coach is the collection. Each passenger is an item. The checker moving to the next person is MoveNext. Looking at the current ticket is the loop variable.**

---

## 2. Syntax

The loop names a variable and the collection it comes from.

```csharp
foreach (string name in mangoes)
{
    Console.WriteLine(name);
}
```

| Collection | Item type |
|---|---|
| string[] or List of string | string |
| A string such as "MANGO" | char |
| An array of tuples | A tuple that you can split with var (a, b) |
| Any type with GetEnumerator | Whatever Current returns |

Use `var` for the item when the type is obvious. Use `var (a, b)` to split tuples and records with deconstruction right in the loop header.

---

## 3. How It Works Inside

The compiler turns foreach into calls on an enumerator.

1. It calls GetEnumerator on the collection.
2. It calls MoveNext which returns True while items remain.
3. It reads Current into your loop variable and runs the body.
4. When MoveNext returns False the loop ends and the enumerator is cleaned up.

### 3.1 Two limits

- The loop variable is read only. Assigning to `name` inside the body is compile error CS1656.
- You cannot add or remove items in a List while looping over it. The next MoveNext throws InvalidOperationException.

![If you only read each item use foreach and if you need the position or must replace items use for with an index and if you add or remove items build a new list or use for](../images/csharp-the-foreach-loop/choose.png)

*Choosing between foreach and for*

---

## 4. A Demo at the Mango Yard

This program loops over an array and a list and a string and an array of tuples. It needs .NET 10 or newer to run as a single file.

```csharp
string[] mangoes = ["Neelum", "Totapuri", "Alphonso"];
foreach (string name in mangoes)
{
    Console.WriteLine($"Variety: {name}");
}

var crates = new List<int> { 40, 25, 60 };
int total = 0;
foreach (int c in crates)
{
    total += c;
}
Console.WriteLine($"Crates total: {total}");

foreach (char ch in "MANGO")
{
    Console.Write($"{ch} ");
}
Console.WriteLine();

(string Variety, int Price)[] prices = [("Neelum", 60), ("Totapuri", 45)];
foreach (var (variety, price) in prices)
{
    Console.WriteLine($"{variety} costs {price} per kg");
}

try
{
    foreach (int c in crates)
    {
        crates.Add(c);
    }
}
catch (InvalidOperationException)
{
    Console.WriteLine("Cannot change a list while looping over it");
}
```

Save it as mangoes.cs and run `dotnet run mangoes.cs`. The output is below.

```plaintext
Variety: Neelum
Variety: Totapuri
Variety: Alphonso
Crates total: 125
M A N G O 
Neelum costs 60 per kg
Totapuri costs 45 per kg
Cannot change a list while looping over it
```

1. The first loop prints each variety in array order.
2. The second adds 40 and 25 and 60 to get 125.
3. A string is a sequence of chars so each letter of MANGO prints with a space after it.
4. `var (variety, price)` splits each tuple into two variables.
5. Adding to crates inside its own foreach throws on the next step so the catch block prints the message.

The try and catch block catches the exception so the program keeps running. Exceptions get a full module later in the course.

Try these changes yourself.

- Assign a new value to `name` inside the first loop and read the error.
- Loop over `mangoes` with for and print the position of each variety.
- Build a new list of doubled crate counts in a foreach and print it.

---

## 5. Common Mistakes

Watch for these with foreach.

- Adding to a list from inside its own foreach.
- Trying to assign to the loop variable.
- Using foreach and a separate counter when a for loop would show the index clearly.
- Expecting changes to a struct item to stick since the loop variable is a copy.

> **Golden Rule**
> 
> Use foreach to read every item. Switch to for when you need the position or must change the collection.

---

## 6. Interview Questions

foreach details often come up in interviews.

| Question | Answer |
|---|---|
| What does foreach need from a type? | A GetEnumerator method that returns an enumerator |
| Can you assign to the foreach variable? | No. It is read only |
| What happens if you add to a List during foreach? | InvalidOperationException on the next step |
| What is the item type when looping over a string? | char |
| When is for better than foreach? | When you need the index or must change items in place |

---

## 7. Quick Revision

Remember these points.

- foreach visits every item with no index.
- It works through GetEnumerator and MoveNext and Current.
- The loop variable is read only.
- Never change the size of a collection during its own foreach.
- Deconstruct tuples right in the loop header.

The next lesson **Break and Continue** shows how to stop a loop early or skip a single pass.

