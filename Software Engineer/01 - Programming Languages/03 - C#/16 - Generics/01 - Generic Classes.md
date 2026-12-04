# Generic Classes

*C# › Generics*

Source: https://algorithmxlr8.io/languages/csharp/module-16-generics/csharp-generic-classes

A generic class is a class with a type parameter such as `T` that is filled in when you use it. You write the class once and get a version for strings and a version for ints and a version for any type you need. `List<T>` and `Dictionary<TKey, TValue>` are generic classes you already use every day.

![One class Shelf of T written once becomes a Shelf of string for flute names and a Shelf of int for prices and a Shelf of Flute for objects](../images/csharp-generic-classes/overview.png)

*One generic class for many types*

This lesson shows how to write your own generic class with one or more type parameters. You will see why generics beat storing everything as object and how the runtime creates code for each type.

---

## 1. The Problem Generics Solve

Without generics you either copy a class for every type or lose type safety with object.

### 1.1 A story from Pilibhit

> 💡 **Step by Step**
> 
> - Nazia runs a bamboo flute workshop in Pilibhit that ships flutes across India.
> - Her stock app had a FluteShelf class and then a PriceShelf class that was a copy with int instead of string.
> - Her developer Irfan tried one shelf that stored object but every read needed a cast and a wrong cast crashed at run time.
> - He wrote a single `Shelf<T>` and the compiler now checks every type with no casts.

### 1.2 A labelled storage box

> 💡 **Think of It Like This**
> 
> Think of a plastic storage box sold with a blank label. One family writes rice on it and another writes pulses. It is the same box design but each box holds only what its label says.
> 
> **The box design is the generic class definition. The blank label is the type parameter T. Writing rice on the label is choosing `Shelf<string>` and the box refusing pulses is the compiler checking types.**

---

## 2. Writing a Generic Class

Put the type parameter in angle brackets after the class name and use it like any type inside.

```csharp
class Shelf<T>
{
    private readonly T[] items;
    private int count;

    public Shelf(int size) => items = new T[size];

    public void Put(T item) => items[count++] = item;

    public T Get(int index) => items[index];
}
```

### 2.1 Several type parameters

A class can take more than one type parameter. Names start with T by convention and describe their role.

```csharp
record Pair<TFirst, TSecond>(TFirst First, TSecond Second);
var tag = new Pair<string, int>("bass flute", 1200);
```

### 2.2 Generic versus object

Storing object looks flexible but costs safety and speed.

| Point | Shelf of T | Shelf of object |
|---|---|---|
| Type check | At compile time | Only at run time through casts |
| Reading an item | No cast needed | Cast on every read |
| Value types like int | Stored directly | Boxed onto the heap |
| Wrong type added | Compiler error | Crash later on a cast |

Use `default` inside a generic class when you need an empty value. It gives null for reference types and zero for numbers.

---

## 3. How .NET Runs Generic Code

Generics in .NET are real at run time and not erased like in Java.

![The JIT compiler makes separate machine code for each value type argument such as int and double while all reference type arguments share one copy](../images/csharp-generic-classes/runtime.png)

*Generic code created by the JIT*

1. The compiler stores one generic definition with T in the IL.
2. For each value type such as int the JIT makes specialised machine code so no boxing happens.
3. All reference types share one copy because every reference has the same size.
4. Each closed type such as `Shelf<int>` has its own static fields.

---

## 4. Full Demo Program

This program uses one Shelf class for flute names and prices. It runs on .NET 10 or newer.

```csharp
var flutes = new Shelf<string>(2);
Console.WriteLine(flutes.Put("bass flute"));
Console.WriteLine(flutes.Put("G flute"));
Console.WriteLine(flutes.Put("E flute"));
Console.WriteLine(flutes.Get(1));
Console.WriteLine(flutes.Get(5) ?? "empty");

var prices = new Shelf<int>(2);
prices.Put(450);
Console.WriteLine(prices.Get(0) + 100);
Console.WriteLine(prices.Get(1));

var tag = new Pair<string, int>("bass flute", 1200);
Console.WriteLine($"{tag.First} costs {tag.Second}");

Console.WriteLine(Shelf<string>.Made);
Console.WriteLine(Shelf<int>.Made);
Console.WriteLine(typeof(Shelf<int>).Name);

class Shelf<T>
{
    public static int Made;
    private readonly T[] items;
    private int count;

    public Shelf(int size)
    {
        items = new T[size];
        Made++;
    }

    public bool Put(T item)
    {
        if (count == items.Length) return false;
        items[count++] = item;
        return true;
    }

    public T? Get(int index) => index < count ? items[index] : default;
}

record Pair<TFirst, TSecond>(TFirst First, TSecond Second);
```

Save it as flutes.cs and run `dotnet run flutes.cs` to see this output.

```plaintext
True
True
False
G flute
empty
550
0
bass flute costs 1200
1
1
Shelf`1
```

1. The string shelf has two slots so the third Put returns False.
2. Get with an index past the stored items returns `default` which is null for string so the fallback text prints.
3. The int shelf returns a real int so adding 100 needs no cast.
4. For int the default value is 0 so the empty second slot prints 0.
5. The generic record holds a string and an int with full type checking.
6. Each closed type keeps its own Made counter so both print 1.
7. The runtime name of the generic type is Shelf with a backtick and the number of type parameters.

Try these changes yourself.

- Call `flutes.Put(500)` and read the compiler error.
- Create a second `Shelf<int>` and print both Made counters again.
- Add a `Peek` method that returns the last stored item.

---

## 5. Common Mistakes

These mistakes come from not trusting the type parameter.

- Falling back to object and casts when a generic class would keep things typed.
- Returning null from a method of an unconstrained T which fails for value types.
- Expecting a static field to be shared across all closed versions of the generic type.
- Naming type parameters with single letters when a longer name like TKey would be clearer.

> **Golden Rule**
> 
> Write a generic class when the same logic works for many types. Let the compiler check the type instead of casting at run time.

---

## 6. Interview Questions

Generics questions are standard in C# interviews.

| Question | Short answer |
|---|---|
| What is a generic class? | A class with type parameters that are filled in when it is used |
| Why are generics faster than object for int? | They avoid boxing and casts |
| Are .NET generics erased at run time? | No because the runtime knows the real type arguments |
| Do closed generic types share static fields? | No because each closed type has its own |
| What does default give for T? | null for reference types and zero values for value types |

---

## 7. Quick Revision

Remember these points.

- A generic class takes type parameters in angle brackets.
- The compiler checks types so no casts are needed.
- Value type arguments get specialised code without boxing.
- Each closed type has its own static fields.
- Use default for an empty value of T.

The next lesson **Generic Methods** brings the same idea to single methods.

