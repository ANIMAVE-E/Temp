# Generic Constraints

*C# › Generics*

Source: https://algorithmxlr8.io/languages/csharp/module-16-generics/csharp-generic-constraints

A generic constraint tells the compiler what abilities a type parameter must have. Without one T is a stranger and you can only treat it like object. Adding `where T : IComparable<T>` promises that every T has CompareTo so you can call it inside the method.

![An unknown T can do very little but the constraint where T is IComparable gives it CompareTo and a type without it fails to compile](../images/csharp-generic-constraints/overview.png)

*A constraint gives T new abilities*

This lesson lists the constraints C# supports and when to use each. You will combine constraints and write generic maths with the INumber interface from .NET 7 so one method adds any kind of number.

---

## 1. The Problem Constraints Solve

A generic method that knows nothing about T cannot compare or create or add its values.

### 1.1 A story from Pudukkottai

> 💡 **Step by Step**
> 
> - Selvi runs a terracotta workshop in Pudukkottai that sells pots and lamps and horse figures.
> - Her developer Murugan wrote a generic Largest method but the line that compared two items would not compile.
> - He first cast everything to object and compared strings of the values which gave wrong answers for numbers.
> - Adding an IComparable constraint let him call CompareTo directly and the compiler now blocks types that cannot be compared.

### 1.2 A job advertisement

> 💡 **Think of It Like This**
> 
> Think of a job post for a lorry driver that says applicants must hold a heavy vehicle licence. Anyone can apply but the agency only accepts people with that licence. Once hired the company knows every driver can drive a lorry.
> 
> **The job is the generic method. The licence rule is the where clause. Applicants are the type arguments and the agency turning people away is the compiler error.**

---

## 2. Kinds of Constraints

Write constraints after the parameter list with `where`.

| Constraint | Meaning | Lets you |
|---|---|---|
| where T : class | T is a reference type | Use null with T |
| where T : struct | T is a non nullable value type | Use T? as a nullable value |
| where T : new() | T has a public parameterless constructor | Write new T() |
| where T : Product | T is Product or derives from it | Use members of Product |
| where T : IComparable | T implements the interface | Call CompareTo |
| where T : notnull | T is not a nullable type | Use T safely as a key |
| where T : INumber | T is a number type | Use + and T.Zero |

### 2.1 Combining constraints

Several constraints can apply to one parameter. The `class` or `struct` constraint comes first and `new()` comes last.

```csharp
static T CreateBest<T>(T[] items)
    where T : Product, IComparable<T>, new()
{
    var best = new T();
    foreach (var item in items)
        if (item.CompareTo(best) > 0) best = item;
    return best;
}
```

### 2.2 Generic maths

Since .NET 7 the numeric types implement `INumber<T>` from `System.Numerics`. A method constrained to it can add and compare any number type with one body. `T.Zero` and `T.One` come from static members of that interface type.

---

## 3. How the Compiler Checks

Constraints are checked at every call site before the program runs.

![Calls to Largest with int and string compile because both implement IComparable while a call with ClayPot fails with error CS0315](../images/csharp-generic-constraints/check.png)

*Constraint checking at the call site*

1. The compiler infers or reads T at the call.
2. It checks that T meets every constraint in the where clause.
3. If it does the call compiles and the method can use the promised members.
4. If not the call fails with a clear error instead of a crash at run time.

---

## 4. Full Demo Program

This program uses four constrained generic methods on workshop data. It needs .NET 10 or newer.

```csharp
using System.Numerics;

Console.WriteLine(Largest(new[] { 40, 95, 70 }));
Console.WriteLine(Largest(new[] { "kolam", "rangoli", "mural" }));

Console.WriteLine(Total(new[] { 120, 80, 50 }));
Console.WriteLine(Total(new long[] { 3_000_000_000, 2 }));

var pot = Make<ClayPot>();
Console.WriteLine(pot.Litres);

Console.WriteLine(Describe(new ClayPot { Litres = 5 }));

static T Largest<T>(T[] items) where T : IComparable<T>
{
    var best = items[0];
    foreach (var item in items)
        if (item.CompareTo(best) > 0)
            best = item;
    return best;
}

static T Total<T>(T[] items) where T : INumber<T>
{
    var sum = T.Zero;
    foreach (var item in items)
        sum += item;
    return sum;
}

static T Make<T>() where T : new() => new T();

static string Describe<T>(T item) where T : Product => $"{item.Name} holds {item.Litres} litres";

abstract class Product
{
    public abstract string Name { get; }
    public int Litres { get; set; } = 2;
}

class ClayPot : Product
{
    public override string Name => "clay pot";
}
```

Save it as pottery.cs and run `dotnet run pottery.cs` to see this output.

```plaintext
95
rangoli
250
3000000002
2
clay pot holds 5 litres
```

1. `Largest` calls CompareTo which the IComparable constraint allows for ints and strings.
2. `Total` uses `T.Zero` and the plus operator so it works for int and long with one body.
3. The long total goes past the int range and still adds correctly.
4. `Make` can call `new T()` because of the new constraint so the pot gets the default of 2 litres.
5. `Describe` reads Name and Litres because T must derive from Product.

Try these changes yourself.

- Call `Largest(new[] { new ClayPot() })` and read the error message.
- Give ClayPot a constructor with a parameter and see what happens to Make.
- Call Total with an array of double values.

---

## 5. Common Mistakes

Constraints are easy to overdo or to get wrong.

- Adding constraints the method never uses which only blocks valid callers.
- Writing `new()` before other constraints which does not compile.
- Using a base class constraint when an interface would allow more types.
- Casting T to a concrete type inside the method instead of adding a constraint.

> **Golden Rule**
> 
> Add only the constraints the method body needs. Prefer interface constraints because any type can implement an interface type.

---

## 6. Interview Questions

These questions test how well you know generics.

| Question | Short answer |
|---|---|
| Why use a generic constraint? | To use members or operations of T that object does not have |
| What does the new() constraint allow? | Creating T with new T() |
| Where must new() appear in a list? | Last |
| How do you write maths for any number type? | Constrain T to INumber of T |
| When are constraints checked? | At compile time at each call site |

---

## 7. Quick Revision

Remember these points.

- Constraints use the where keyword after the parameters.
- Interface constraints let you call interface members on T.
- The `new()` constraint allows creating T and must come last.
- INumber of T enables generic maths.
- Violations fail at compile time.

The next lesson **Covariance and Contravariance** explains when a generic of one type can stand in for another.

