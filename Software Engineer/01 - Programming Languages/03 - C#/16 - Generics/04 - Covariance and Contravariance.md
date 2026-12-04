# Covariance and Contravariance

*C# › Generics*

Source: https://algorithmxlr8.io/languages/csharp/module-16-generics/csharp-covariance-and-contravariance

Variance decides when a generic type built on one type can be used where a generic of a related type is expected. Covariance lets a producer of Fish act as a producer of SeaFood. Contravariance lets a consumer of SeaFood act as a consumer of Fish. C# marks these with the `out` and `in` keywords on interface and delegate type parameters.

![Covariance lets an IEnumerable of Fish be used as an IEnumerable of SeaFood and contravariance lets an Action of SeaFood be used as an Action of Fish](../images/csharp-covariance-and-contravariance/overview.png)

*The two directions of variance*

This lesson explains both directions with one class hierarchy. You will see why List of T allows neither and how arrays break the rules at run time.

---

## 1. The Problem Variance Solves

Without variance perfectly safe assignments between generic types would not compile.

### 1.1 A story from Puri

> 💡 **Step by Step**
> 
> - Sasmita runs a seafood export unit near the Puri beach that ships fish and prawns.
> - Her report method took an `IEnumerable<SeaFood>` and her developer Biswajit wanted to pass the day's list of Fish.
> - He expected an error and nearly copied every fish into a new list of SeaFood.
> - The call compiled at once because IEnumerable is covariant and only reads items out.

### 1.2 Producers and consumers

> 💡 **Think of It Like This**
> 
> Think of a fish market. A stall that only hands out fish can serve a customer who wants any seafood. A buyer who will accept any seafood can be sent to a stall that only sells fish.
> 
> **The stall that hands things out is a covariant producer marked out. The buyer who takes things in is a contravariant consumer marked in. A stall that both buys and sells is invariant like List.**

---

## 2. Covariance and Contravariance in Code

The rule follows the direction data flows through the type parameter.

| Kind | Keyword | Data flows | Examples |
|---|---|---|---|
| Covariance | out T | Only out as return values | IEnumerable and IReadOnlyList and Func result |
| Contravariance | in T | Only in as parameters | Action and IComparer and IEqualityComparer |
| Invariance | none | Both in and out | List and Dictionary and ICollection |

```csharp
interface IProducer<out T> { T Make(); }
interface IConsumer<in T> { void Take(T item); }
```

### 2.1 Rules to remember

Variance works only on interfaces and delegates and never on classes or structs. It works only for reference type arguments so `IEnumerable<int>` cannot become `IEnumerable<object>`. The compiler stops you from using an out parameter as a method input or an in parameter as a return type.

---

## 3. Why List of T Is Invariant

A type that both accepts and returns T cannot safely allow either direction.

![If a List of Fish could be seen as a List of SeaFood someone could add a Prawn into it so List of T is invariant while read only views are covariant](../images/csharp-covariance-and-contravariance/why.png)

*Why a writable list cannot be covariant*

1. Treating a List of Fish as a List of SeaFood would allow Add with any seafood.
2. A Prawn would then sit inside a list that promises only Fish.
3. So List of T allows neither conversion.
4. Read only views like IEnumerable and IReadOnlyList have no Add so they can be covariant.

Arrays are an old exception. A Fish array can be stored in a SeaFood array variable but writing a Prawn into it fails at run time with ArrayTypeMismatchException.

---

## 4. Full Demo Program

This program shows each kind of variance with seafood records. It needs .NET 10 or newer.

```csharp
IEnumerable<Fish> catchList = new List<Fish> { new("Hilsa", 2), new("Pomfret", 1) };
IEnumerable<SeaFood> seafood = catchList;
foreach (var item in seafood)
    Console.WriteLine(item.Describe());

Action<SeaFood> weigh = s => Console.WriteLine($"weighing {s.Name}");
Action<Fish> weighFish = weigh;
weighFish(new Fish("Rohu", 3));

Func<Fish> makeFish = () => new Fish("Mackerel", 1);
Func<SeaFood> makeSeaFood = makeFish;
Console.WriteLine(makeSeaFood().Name);

IComparer<SeaFood> byKg = Comparer<SeaFood>.Create((a, b) => a.Kg.CompareTo(b.Kg));
var fish = new List<Fish> { new("Hilsa", 2), new("Rohu", 3), new("Pomfret", 1) };
fish.Sort(byKg);
Console.WriteLine(string.Join(" ", fish.Select(f => f.Name)));

SeaFood[] boxes = new Fish[1];
try
{
    boxes[0] = new Prawn("Tiger", 1);
}
catch (ArrayTypeMismatchException)
{
    Console.WriteLine("array refused a prawn");
}

record SeaFood(string Name, int Kg)
{
    public string Describe() => $"{Name} {Kg} kg";
}

record Fish(string Name, int Kg) : SeaFood(Name, Kg);

record Prawn(string Name, int Kg) : SeaFood(Name, Kg);
```

Save it as seafood.cs and run `dotnet run seafood.cs` to see this output.

```plaintext
Hilsa 2 kg
Pomfret 1 kg
weighing Rohu
Mackerel
Pomfret Hilsa Rohu
array refused a prawn
```

1. A list of Fish is assigned to an IEnumerable of SeaFood through covariance.
2. An Action that accepts any SeaFood is used where an Action of Fish is needed through contravariance.
3. A Func that makes Fish is used as a Func that makes SeaFood.
4. A comparer written for SeaFood sorts a list of Fish by weight.
5. The covariant array accepts the assignment but refuses a Prawn at run time.

Try these changes yourself.

- Try `List<SeaFood> all = new List<Fish>();` and read the error.
- Change `IEnumerable` to `IReadOnlyList` on the first two lines.
- Write your own `IConsumer<in T>` and try to add a method that returns T.

---

## 5. Common Mistakes

These misunderstandings show up in reviews and interviews.

- Expecting a List of Derived to convert to a List of Base.
- Expecting variance with value types such as int or double values.
- Trusting covariant arrays and hitting ArrayTypeMismatchException later.
- Adding `out` to a type parameter that is also used as a method input.

> **Golden Rule**
> 
> Accept IEnumerable or IReadOnlyList in method parameters so callers can pass lists of derived types. Mark your own interfaces with out or in when data flows only one way.

---

## 6. Interview Questions

Variance is a favourite question for senior roles.

| Question | Short answer |
|---|---|
| What is covariance? | Using a generic of a derived type where a generic of the base type is expected for producers |
| What is contravariance? | Using a generic of a base type where a generic of a derived type is expected for consumers |
| Why is List of T invariant? | It both adds and returns T so either direction would be unsafe |
| Which keywords mark variance? | out for covariance and in for contravariance |
| Why are arrays a problem? | They are covariant but writes are checked only at run time |

---

## 7. Quick Revision

Remember these points.

- out T means covariance for types that only produce T.
- in T means contravariance for types that only consume T.
- Variance applies only to interfaces and delegates with reference types.
- List and Dictionary are invariant.
- Covariant arrays can throw ArrayTypeMismatchException.

This completes Module 16. The next lesson **Delegates** starts the module on passing methods around as values.

