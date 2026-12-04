# Generic Methods

*C# › Generics*

Source: https://algorithmxlr8.io/languages/csharp/module-16-generics/csharp-generic-methods

A generic method has its own type parameter even when its class is not generic. You write one method such as `Swap<T>` and call it with ints or strings or any other type. The compiler usually works out the type from the arguments so the call looks like a normal method call.

![One generic Swap method is called with ints so T becomes int and with strings so T becomes string](../images/csharp-generic-methods/overview.png)

*One generic method for many types*

This lesson shows how to declare generic methods and how type inference picks the type. You will write helpers for swapping and picking the first and largest items. You will also see when you must write the type yourself.

---

## 1. The Problem Generic Methods Solve

Small helper methods often do the same work for many types.

### 1.1 A story from Pratapgarh

> 💡 **Step by Step**
> 
> - Swati runs an amla products unit in Pratapgarh that makes murabba and candy and juice.
> - Her inventory code had LargestPrice for ints and LargestName for strings with the same loop inside.
> - A bug fixed in one copy stayed in the other for weeks.
> - Her developer Alok replaced both with one `Largest<T>` method and the duplicate code disappeared.

### 1.2 One recipe for many fruits

> 💡 **Think of It Like This**
> 
> Think of a recipe for murabba that says take the fruit and add sugar syrup and cook slowly. The same steps work for amla or apple or carrot. You only decide the fruit when you start cooking.
> 
> **The recipe is the generic method. The word fruit is the type parameter. Choosing amla when you cook is the type the compiler infers at the call.**

---

## 2. Declaring a Generic Method

Put the type parameter after the method name and before the parameter list.

```csharp
static void Swap<T>(ref T x, ref T y) => (x, y) = (y, x);

static T Last<T>(T[] items) => items[^1];

static (TFirst, TSecond) MakePair<TFirst, TSecond>(TFirst first, TSecond second)
    => (first, second);
```

### 2.1 Calling with and without type arguments

Most calls let the compiler infer the type. You can still write it when you want a different type or when inference fails.

| Call | What T becomes | Why |
|---|---|---|
| Last(jars) | string | Inferred from string array |
| Describe(7L) | long | Inferred from the long literal |
| Describe("hi") | object | Written by hand |
| Create() | Flute | No arguments so it must be written |

### 2.2 Working with an unknown T

Inside the method you know nothing about T. You cannot use `>` on it or call its methods. Helpers like `Comparer<T>.Default` and `EqualityComparer<T>.Default` let you compare values of any type. The next lesson shows constraints that allow more.

---

## 3. How Type Inference Works

The compiler matches each argument against the parameter types to find T.

![MakePair with candy and 60 makes the compiler look at the argument types and set TFirst to string and TSecond to int and when it cannot decide you write the types](../images/csharp-generic-methods/infer.png)

*Type inference at a call site*

1. The compiler reads the type of each argument at the call.
2. It matches those against the parameters to fill each type parameter.
3. If every type parameter gets one clear answer the call compiles.
4. Return types alone are never used so a method with no parameters needs explicit type arguments.

---

## 4. Full Demo Program

This program uses five small generic helpers on amla stock data. It needs .NET 10 or newer.

```csharp
int a = 3;
int b = 8;
Swap(ref a, ref b);
Console.WriteLine($"{a} {b}");

string[] jars = ["amla murabba", "amla candy", "amla juice"];
Console.WriteLine(First(jars));
Console.WriteLine(Last(jars));

int[] empty = [];
Console.WriteLine(First(empty));

Console.WriteLine(Largest(new[] { 120, 450, 300 }));
Console.WriteLine(Largest(new[] { "candy", "murabba", "juice" }));

var pair = MakePair("candy", 60);
Console.WriteLine(pair);

Console.WriteLine(Describe<object>("hi"));
Console.WriteLine(Describe(7L));

static void Swap<T>(ref T x, ref T y) => (x, y) = (y, x);

static T? First<T>(T[] items) => items.Length > 0 ? items[0] : default;

static T Last<T>(T[] items) => items[^1];

static T Largest<T>(T[] items)
{
    var best = items[0];
    foreach (var item in items)
        if (Comparer<T>.Default.Compare(item, best) > 0)
            best = item;
    return best;
}

static (TFirst, TSecond) MakePair<TFirst, TSecond>(TFirst first, TSecond second) => (first, second);

static string Describe<T>(T value) => $"{typeof(T).Name}: {value}";
```

Save it as amla.cs and run `dotnet run amla.cs` to see this output.

```plaintext
8 3
amla murabba
amla juice
0
450
murabba
(candy, 60)
Object: hi
Int64: 7
```

1. `Swap` with `ref` exchanges the two ints so 3 and 8 become 8 and 3.
2. `First` and `Last` infer string from the jars array.
3. On an empty int array First returns `default` which is 0.
4. `Largest` uses the default comparer so it works for numbers and for text.
5. MakePair infers two type parameters and returns a tuple.
6. Describe prints Object when T is written by hand and Int64 when it is inferred from a long value.

Try these changes yourself.

- Call `Swap(ref a, ref jars[0])` and read why inference fails.
- Write a generic `Repeat<T>(T value, int times)` that returns an array.
- Call `Describe(2)` and `Describe<long>(2)` and compare the names.

---

## 5. Common Mistakes

These mistakes are common when people start with generic methods.

- Writing an overload per type when one generic method would be enough.
- Using the greater than operator on T without a constraint which does not compile.
- Expecting inference to use the variable that receives the return value.
- Calling `items[0]` on an empty array instead of checking the length.

> **Golden Rule**
> 
> Make a helper generic when its logic does not depend on the exact type. Let inference pick T and write it only when the compiler asks.

---

## 6. Interview Questions

These checks come up in most C# rounds.

| Question | Short answer |
|---|---|
| Can a non generic class have a generic method? | Yes because the method declares its own type parameter |
| What is type inference? | The compiler working out T from the argument types |
| When must you write the type argument? | When no argument reveals T such as a method with no parameters |
| How do you compare two values of unknown T? | Use Comparer of T Default or add a constraint |
| Can a generic method take ref parameters of T? | Yes as in Swap of T with two ref parameters |

---

## 7. Quick Revision

Remember these points.

- A generic method declares its type parameter after its name.
- The compiler infers T from the arguments in most calls.
- Return types are not used for inference.
- Inside the method T is unknown so use comparers or constraints.
- Generic methods remove duplicate helpers for different types.

The next lesson **Generic Constraints** shows how to tell the compiler more about T so you can do more with it.

