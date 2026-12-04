# Func and Action

*C# › Delegates, Lambdas and Events*

Source: https://algorithmxlr8.io/languages/csharp/module-17-delegates-lambdas-and-events/csharp-func-and-action

`Func` and `Action` are ready made generic delegate types in .NET. With them you rarely need to declare your own delegate type. Func is for methods that return a value and Action is for methods that return nothing.

![If a method returns a value use Func with the inputs and the result and if it returns nothing use Action and Predicate is an older name for a Func that returns bool](../images/csharp-func-and-action/overview.png)

*Choosing Func or Action*

This lesson shows how to read and write Func and Action types with different numbers of parameters. You will pass them into helper methods and meet the older Predicate type.

---

## 1. The Problem Func and Action Solve

Declaring a new delegate type for every callback clutters a codebase.

### 1.1 A story from Raipur

> 💡 **Step by Step**
> 
> - Nidhi runs a tiffin service in Raipur that delivers lunch to offices and hostels.
> - Her code had delegate types named MealFilter and MealChanger and MealPrinter and a dozen more.
> - New developers had to look up each one to learn what it took and returned.
> - Her developer Abhishek replaced them with Func and Action and every signature became readable at a glance.

### 1.2 Standard forms

> 💡 **Think of It Like This**
> 
> Think of government forms. Instead of every office printing its own design there is a standard form where you only fill in the details. Everyone already knows how to read it.
> 
> **Func and Action are the standard forms. The type arguments are the details you fill in. A custom delegate is a form only one office understands.**

---

## 2. Reading the Types

The type arguments list the inputs in order and for Func the last one is the result.

![Func of int and int and int has two int inputs and an int result while Action of string has one string input and returns void](../images/csharp-func-and-action/read.png)

*How to read Func and Action type arguments*

| Type | Matches a method like | Notes |
|---|---|---|
| Func | int Next() | No inputs and an int result |
| Func | bool IsBig(int n) | One input and a bool result |
| Func | int Add(int a, int b) | Last argument is always the result |
| Action | void Ping() | No inputs and no result |
| Action | void Log(string s) | One input and no result |
| Predicate | bool IsBig(int n) | Older type used by List methods |

Both families go up to 16 inputs. If a method needs more than three or four inputs a small record is usually clearer. Both types live in the System namespace so you never need an extra using directive to reach them.

### 2.1 Predicate and Func are not interchangeable

`Predicate<int>` and `Func<int, bool>` describe the same shape but they are different types. A variable of one cannot be assigned to the other without wrapping it. Older APIs like `List.FindAll` take Predicate while LINQ takes Func.

---

## 3. Passing Func and Action to Methods

Helper methods that accept Func or Action can work with any matching method.

```csharp
static int CountWhere(int[] items, Func<int, bool> test)
{
    var n = 0;
    foreach (var item in items)
        if (test(item)) n++;
    return n;
}
```

1. The helper decides when to call the delegate.
2. The caller decides what the delegate does.
3. Any method with the same shape can be passed in by name.
4. The next lesson shows lambdas which let you write the method inline.

---

## 4. Full Demo Program

This program uses each kind of built in delegate for a tiffin service. It needs .NET 10 or newer.

```csharp
Func<int, int, int> add = Add;
Console.WriteLine(add(120, 80));

Func<string> greet = Greeting;
Console.WriteLine(greet());

Action<string> log = Log;
log("order 41 packed");

Action ping = Ping;
ping();

Predicate<int> isBig = IsBigOrder;
Console.WriteLine(isBig(12));

int[] meals = [4, 12, 7, 15, 2];
Console.WriteLine(CountWhere(meals, IsBigOrder));
Console.WriteLine(string.Join(" ", Apply(meals, Twice)));
Each(meals[..2], ShowMeal);

static int Add(int a, int b) => a + b;
static string Greeting() => "tiffin ready";
static void Log(string text) => Console.WriteLine($"log: {text}");
static void Ping() => Console.WriteLine("ping");
static bool IsBigOrder(int count) => count >= 10;
static int Twice(int x) => x * 2;
static void ShowMeal(int x) => Console.WriteLine($"meal count {x}");

static int CountWhere(int[] items, Func<int, bool> test)
{
    var n = 0;
    foreach (var item in items)
        if (test(item))
            n++;
    return n;
}

static int[] Apply(int[] items, Func<int, int> change)
{
    var result = new int[items.Length];
    for (var i = 0; i < items.Length; i++)
        result[i] = change(items[i]);
    return result;
}

static void Each(int[] items, Action<int> work)
{
    foreach (var item in items)
        work(item);
}
```

Save it as tiffin.cs and run `dotnet run tiffin.cs` to see this output.

```plaintext
200
tiffin ready
log: order 41 packed
ping
True
2
8 24 14 30 4
meal count 4
meal count 12
```

1. `Func<int, int, int>` holds Add so calling it with 120 and 80 returns 200.
2. `Func<string>` takes nothing and returns the greeting.
3. `Action<string>` and plain `Action` run code without returning anything.
4. The Predicate says 12 is a big order.
5. CountWhere finds two orders of ten or more and Apply doubles every count.
6. Each runs ShowMeal on the first two counts taken with the range `meals[..2]`.

Try these changes yourself.

- Write `Func<int, string>` that turns a meal count into a label and print it.
- Try to assign `isBig` to a `Func<int, bool>` variable and read the error.
- Pass `Console.WriteLine` as the Action to Each.

---

## 5. Common Mistakes

These mistakes are easy to make with built in delegates.

- Forgetting that the last Func type argument is the result and not an input.
- Trying to store a method that returns a value in an Action and expecting the result.
- Mixing Predicate and Func variables as if they were the same type.
- Using a Func with many inputs where a named record would explain the data.

> **Golden Rule**
> 
> Prefer Func and Action over custom delegate types. Declare your own only when a name adds real meaning or you need ref or out parameters.

---

## 6. Interview Questions

These questions come up when discussing callbacks.

| Question | Short answer |
|---|---|
| What is the difference between Func and Action? | Func returns a value and Action returns void |
| In Func of int and string which is the result? | string because the last type argument is the result |
| What is Predicate of T? | A delegate that takes T and returns bool |
| How many parameters can Func take? | Up to 16 inputs plus the result |
| When would you still declare a custom delegate? | For ref or out parameters or when a name makes intent clearer |

---

## 7. Quick Revision

Remember these points.

- Func returns a value and its last type argument is the result.
- Action returns nothing.
- Predicate is an older bool returning delegate.
- Helper methods take Func or Action to accept behaviour.
- Custom delegate types are rarely needed now.

The next lesson **Lambda Expressions** shows the short inline way to write the methods you pass to Func and Action.

