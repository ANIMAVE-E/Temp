# The params Keyword

*C# › Methods*

Source: https://algorithmxlr8.io/languages/csharp/module-7-methods/csharp-the-params-keyword

The `params` keyword lets a method accept any number of arguments of one type. The caller lists the values with commas and the compiler packs them into an array. You already use it every time you call `Console.WriteLine` with a format string and several values.

![Three loose values in a call to Total are packed by the compiler into a new int array which the method receives as one parameter](../images/csharp-the-params-keyword/overview.png)

*params turns a list of values into one array*

This lesson covers how to declare a params parameter and the rules that come with it. You will see what the compiler does for each style of call. You will also meet the newer params collections such as `ReadOnlySpan`.

---

## 1. Why params Exists

Some methods naturally work on a list whose length is not known in advance.

### 1.1 A story from Haveri

> 💡 **Step by Step**
> 
> - Lakshmi runs a chilli trading desk at the market yard in Haveri and Basavaraj writes her weighing tool.
> - Farmers bring anywhere from one bag to a dozen bags in a single lot.
> - His first method took an array so staff wrote `new int[] { 40, 55 }` for every lot.
> - With `params` they now type `Total(40, 55)` and the method stays the same.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a weighing counter where farmers hand over loose bags one by one. A helper puts every bag into one crate before the clerk weighs it. A farmer who already has a crate can hand over the crate directly.
> 
> **The loose bags are the arguments. The helper filling the crate is the compiler building an array. The crate is the params array the method receives.**

---

## 2. Declaring params

Put `params` before an array type in the last parameter.

```csharp
static void Log(string level, params string[] parts) { }
static void Bad1(params int[] a, string name) { }
static void Bad2(params int[] a, params string[] b) { }
```

`Log` compiles. The other two do not and the table explains why.

| Rule | Reason |
|---|---|
| params must be the last parameter | The compiler must know where the loose values stop |
| Only one params parameter per method | Two open lists could not be split apart |
| The type must be an array or a supported collection | The values are packed into that type |
| Inside the method it is a normal array | You can loop over it and read its length |

### 2.1 Params collections in C# 13

Since C# 13 the params type can also be `ReadOnlySpan<T>` or `Span<T>` or a list or an interface like `IEnumerable<T>`. A span version can avoid creating an array on the heap for each call. This needs .NET 9 or newer.

---

## 3. How the Compiler Handles Calls

The method always receives one array but the caller can reach it in three ways.

![Calls with no values give an empty array while loose values build a new array and an existing array is passed as it is](../images/csharp-the-params-keyword/shapes.png)

*What the compiler passes for each style of call*

1. A call with no values passes an empty array so `bags.Length` is 0 and the array always exists.
2. A call with loose values creates a fresh array on every call.
3. A call with an existing array passes that same array without copying it.

The last point matters. If the method changes an element it changes the caller's array too. It also means a caller can pass `null` as the array and the method must be ready for it.

---

## 4. Full Demo Program

This program totals chilli bags at a market yard. It needs .NET 10 or newer to run with `dotnet run mandi.cs`.

```csharp
Console.WriteLine(Mandi.Total());
Console.WriteLine(Mandi.Total(120));
Console.WriteLine(Mandi.Total(120, 340, 95));
int[] week = [200, 150, 410];
Console.WriteLine(Mandi.Total(week));
Console.WriteLine(Mandi.Label("Chilli", 40, 55, 35));
Console.WriteLine(Mandi.Label("Cotton"));
Console.WriteLine(Mandi.Max(7, 19, 3));

static class Mandi
{
    public static int Total(params int[] bags)
    {
        int sum = 0;
        foreach (int b in bags)
        {
            sum += b;
        }
        return sum;
    }

    public static string Label(string crop, params int[] lots) =>
        $"{crop}: {lots.Length} lots and {Total(lots)} kg";

    public static int Max(params ReadOnlySpan<int> values)
    {
        int best = values[0];
        foreach (int v in values)
        {
            if (v > best)
            {
                best = v;
            }
        }
        return best;
    }
}
```

The output is below.

```plaintext
0
120
555
760
Chilli: 3 lots and 130 kg
Cotton: 0 lots and 0 kg
19
```

1. `Total()` gets an empty array and the loop never runs so it prints 0.
2. One value and then three values give 120 and 555.
3. Passing the existing array `week` gives 760 with no new array built.
4. `Label` takes a normal string first and then a params list so Chilli has 3 lots weighing 130 kg.
5. `Max` uses a params span and returns 19.

Try these changes yourself.

- Call `Mandi.Max()` with no values and read the exception message.
- Add a method `Average(params double[] values)` that returns 0 for an empty list.
- Change `Total` to take `params ReadOnlySpan<int>` and check the output is the same.

---

## 5. Common Mistakes

These show up in code reviews.

- Putting another parameter after the params one.
- Assuming the array can never be null when a caller passes `null` directly.
- Calling a params method inside a hot loop and creating a new array each time.
- Changing elements of the params array and surprising a caller who passed its own array.
- Reading `values[0]` without checking that the list is not empty.

> **Golden Rule**
> 
> Use params for convenience at the call site. Inside the method treat it like any other array and check for empty input.

---

## 6. Interview Questions

Expect these on params.

| Question | Short answer |
|---|---|
| What does params do? | Lets a method take a variable number of arguments packed into one collection |
| Where must a params parameter go? | Last in the list and only one per method |
| What is passed when no arguments are given? | An empty array and not null |
| Does passing an existing array copy it? | No. The same array is passed |
| What changed in C# 13? | params can use spans and lists and other collection types |

---

## 7. Quick Revision

Remember these points.

- `params` packs loose arguments into one collection.
- It must be the last parameter and appear only once.
- No arguments means an empty array of length 0.
- An existing array is passed through without a copy.
- C# 13 allows params spans which can skip heap allocation.

The next lesson **Method Overloading** shows how several methods can share one name and differ by their parameters.

