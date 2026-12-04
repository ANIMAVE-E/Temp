# Tuples and Deconstruction

*C# › Structs, Records and Enums*

Source: https://algorithmxlr8.io/languages/csharp/module-13-structs-records-and-enums/csharp-tuples-and-deconstruction

A tuple groups a few values into one light value without declaring a new type. Deconstruction does the reverse and unpacks a tuple or an object into separate variables in one line. Together they make it easy to return two or three results from a method.

![The Summarize method returns a tuple with Count 3 and Total 400 which is deconstructed into two variables count and total](../images/csharp-tuples-and-deconstruction/overview.png)

*A method returns a tuple that is unpacked into variables*

This lesson covers tuple syntax with named elements and deconstruction with discards. You will also swap two variables with no temp variable and add a Deconstruct method to a class of your own design.

---

## 1. The Problem Tuples Solve

Returning more than one value used to need out parameters or a small helper class written just for that.

### 1.1 A story from Nagaur

> 💡 **Step by Step**
> 
> - Sushila trades camels and cattle at the yearly animal fair in Nagaur.
> - Her sales app needed a method that returned both the number of sales and the money earned.
> - Her son Mahendra first wrote two out parameters and then a SalesSummary class used in exactly one place.
> - He switched to a tuple return and the call site became one readable line.

### 1.2 One parcel with several items

> 💡 **Think of It Like This**
> 
> Think of a tiffin carrier with stacked boxes for roti and dal and sabzi. You carry it as one item and at lunch you open it and put each box in front of you.
> 
> **The tiffin carrier is the tuple. Each box is one element. Opening it and laying the boxes out is deconstruction.**

---

## 2. Writing Tuples

C# tuples are value types of the `System.ValueTuple` family with a short syntax.

```csharp
(string Name, int Kg) camel = ("Raju", 450);
var point = (X: 3, Y: 7);
static (int Count, int Total) Summarize(int[] sales) => (sales.Length, sales.Sum());
```

### 2.1 Named and default element names

Names like `Name` and `Kg` exist only for the compiler and your editor. Every tuple also has the fixed names `Item1` and `Item2` and so on. Two tuples with the same element types are compatible even when their names differ. Because a tuple is a struct it is copied on assignment and lives on the stack for local variables so it adds no work for the garbage collector.

### 2.2 Ways to deconstruct

Deconstruction has a few forms worth knowing.

| Form | Example | What it does |
|---|---|---|
| New variables | `var (count, total) = Summarize(sales);` | Declares and fills two variables |
| Explicit types | `(int c, int t) = Summarize(sales);` | Same with types written out |
| Discard | `var (_, total) = Summarize(sales);` | Ignores values you do not need |
| Swap | `(a, b) = (b, a);` | Swaps two variables without a temp |
| Equality | `(1, "x") == (1, "x")` | Compares element by element |

---

## 3. Deconstructing Your Own Types

Any type can be unpacked if it has a method named `Deconstruct` with out parameters.

![Writing var who and place equals trader makes the compiler call Deconstruct which fills who with Sushila and place with Nagaur](../images/csharp-tuples-and-deconstruction/deconstruct.png)

*How a class is deconstructed*

1. The compiler sees a deconstruction on the left side of the assignment.
2. It looks for a `Deconstruct` method whose number of out parameters matches the variables.
3. It calls that method and each out value lands in one variable.
4. Records and record structs with positional parameters get this method for free.

---

## 4. Full Demo Program

This program returns and unpacks tuples and then deconstructs a class object. It needs .NET 10 or newer to run as one file.

```csharp
var (count, total) = Summarize([120, 80, 200]);
Console.WriteLine($"{count} sales worth {total}");

(string Name, int Kg) camel = ("Raju", 450);
Console.WriteLine(camel.Name);
Console.WriteLine(camel);
Console.WriteLine(camel.Item2);

var a = 5;
var b = 9;
(a, b) = (b, a);
Console.WriteLine($"a {a} b {b}");

var (_, sum) = Summarize([10, 20]);
Console.WriteLine(sum);

var trader = new Trader("Sushila", "Nagaur");
var (who, place) = trader;
Console.WriteLine($"{who} from {place}");

Console.WriteLine((1, "x") == (1, "x"));

static (int Count, int Total) Summarize(int[] sales)
{
    var acc = 0;
    foreach (var sale in sales) acc += sale;
    return (sales.Length, acc);
}

class Trader(string name, string town)
{
    public void Deconstruct(out string n, out string t)
    {
        n = name;
        t = town;
    }
}
```

Save it as market.cs and run `dotnet run market.cs` to see this output.

```plaintext
3 sales worth 400
Raju
(Raju, 450)
450
a 9 b 5
30
Sushila from Nagaur
True
```

1. `Summarize` returns 3 and 400 and the first line unpacks them straight into variables.
2. `camel.Name` reads an element by its name and printing the whole tuple shows values in brackets.
3. `camel.Item2` still works because the element names are only labels.
4. `(a, b) = (b, a)` swaps the two numbers in one line.
5. The discard skips the count so only 30 is printed.
6. The Trader class is unpacked through its Deconstruct method.
7. Tuple equality compares each element and prints True.

Try these changes yourself.

- Return a third element from Summarize with the highest sale and unpack all three.
- Turn Trader into a positional record and delete the Deconstruct method.
- Compare `(1, "x")` with `(1, "y")` and predict the result.

---

## 5. Common Mistakes

Tuples are handy but easy to overuse.

- Passing tuples with five or six elements through many layers when a record would document the data far better.
- Expecting element names to survive reflection or JSON serialisation where they show up as Item1 and Item2.
- Mixing up the old `System.Tuple` reference type with the modern value tuple.
- Writing a Deconstruct method whose out parameter order does not match the order readers expect.

> **Golden Rule**
> 
> Use tuples for short lived results close to where they are made. Once data travels across the app give it a proper record.

---

## 6. Interview Questions

These tuple questions show up in C# screening rounds.

| Question | Short answer |
|---|---|
| Are C# tuples value or reference types? | Modern tuples are ValueTuple structs so they are value types |
| How do you return two values from a method? | Return a tuple such as (int Count, int Total) |
| What is a discard? | The `_` symbol that ignores a value during deconstruction |
| How can a class support deconstruction? | Add a Deconstruct method with out parameters |
| How do you swap two variables in one line? | `(a, b) = (b, a)` |

---

## 7. Quick Revision

Remember these points.

- Tuples group values without a new type and are value types.
- Element names are labels and Item1 and Item2 always work.
- Deconstruction unpacks a tuple or object into variables.
- Use the `_` discard for values you do not need.
- A Deconstruct method lets your own classes be unpacked.

This completes Module 13. The next lesson **Try and Catch** starts exception handling and shows how to recover when something goes wrong.

