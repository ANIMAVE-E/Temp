# Lambda Expressions

*C# › Delegates, Lambdas and Events*

Source: https://algorithmxlr8.io/languages/csharp/module-17-delegates-lambdas-and-events/csharp-lambda-expressions

A lambda expression is a short way to write a method inline with no name. You write the parameters and an arrow and the body as in `x => x * x`. The compiler turns it into a delegate such as Func or Action so you can store it or pass it straight into another method.

![The parameter x and the lambda arrow and the body x times x together are converted into a Func of int and int](../images/csharp-lambda-expressions/overview.png)

*The parts of a lambda expression*

This lesson covers expression lambdas and statement lambdas and how types are inferred. You will learn how lambdas capture outer variables and the classic loop trap that catches many developers.

---

## 1. The Problem Lambdas Solve

Writing a full named method for a one line callback spreads logic far from where it is used.

### 1.1 A story from Rajnandgaon

> 💡 **Step by Step**
> 
> - Jyoti coaches a hockey academy in Rajnandgaon and tracks player fitness scores in an app.
> - Every filter in the app needed a separate method like IsAboveSixty or IsGoalkeeper.
> - The file grew to hundreds of tiny methods and nobody could find the one they needed.
> - Her developer Hemant replaced them with lambdas written right inside each call and the file shrank by half.

### 1.2 A sticky note instruction

> 💡 **Think of It Like This**
> 
> Think of a coach handing a player a sticky note that says run two laps then stretch. There is no formal training manual chapter for it. The instruction travels with the player and is used right away.
> 
> **The sticky note is the lambda. The words before the arrow are what the note receives. The instruction after the arrow is the body that runs when it is used.**

---

## 2. Writing Lambdas

Lambdas come in two shapes and the compiler usually infers every type.

| Form | Example | Notes |
|---|---|---|
| One parameter | x => x * x | Brackets are optional |
| Several parameters | (a, b) => a + b | Brackets are required |
| No parameters | () => 42 | Empty brackets |
| Statement body | text => { var u = text.Trim(); return u; } | Braces and return |
| Explicit types | (int x) => x / 2 | Lets var infer the delegate type |
| Static lambda | static x => x * 3 | Cannot capture outer variables |

### 2.1 Where the type comes from

A lambda has no type of its own until it meets a target such as `Func<int, int>`. Since C# 10 a lambda with explicit parameter types also has a natural type so `var half = (int x) => x / 2;` compiles as a Func.

### 2.2 Lambdas as arguments

The most common use is passing a lambda straight into a method. `Array.FindAll(scores, s => s >= 60)` reads almost like English. LINQ is built on this style.

---

## 3. Capturing Outer Variables

A lambda can use local variables from the method around it. It captures the variable itself and not a copy of its value.

![The bonus variable is moved into a closure shared by the withBonus lambda and the main code so setting bonus to 25 makes withBonus of 50 return 75](../images/csharp-lambda-expressions/capture.png)

*A lambda shares the variable it captures*

1. The compiler moves a captured local into a hidden closure object.
2. The lambda and the outer method both read and write that same object.
3. So a change made after the lambda was created is still seen when it runs.
4. A `for` loop shares one counter across all iterations while `foreach` creates a fresh variable each time.

---

## 4. Full Demo Program

This program writes every kind of lambda on hockey scores. It needs .NET 10 or newer.

```csharp
Func<int, int> square = x => x * x;
Console.WriteLine(square(7));

Func<int, int, int> add = (a, b) => a + b;
Console.WriteLine(add(40, 2));

Func<string, string> shout = text =>
{
    var upper = text.ToUpperInvariant();
    return upper + "!";
};
Console.WriteLine(shout("hockey"));

var half = (int x) => x / 2;
Console.WriteLine(half(9));

int bonus = 10;
Func<int, int> withBonus = score => score + bonus;
bonus = 25;
Console.WriteLine(withBonus(50));

var counters = new List<Func<int>>();
for (var i = 0; i < 3; i++)
    counters.Add(() => i);
Console.WriteLine(string.Join(" ", counters.Select(c => c())));

counters.Clear();
foreach (var n in new[] { 0, 1, 2 })
    counters.Add(() => n);
Console.WriteLine(string.Join(" ", counters.Select(c => c())));

Func<int, int> triple = static x => x * 3;
Console.WriteLine(triple(5));

int[] scores = [55, 80, 62, 91];
Console.WriteLine(Array.FindAll(scores, s => s >= 60).Length);
```

Save it as hockey.cs and run `dotnet run hockey.cs` to see this output.

```plaintext
49
42
HOCKEY!
4
75
3 3 3
0 1 2
15
3
```

1. The square and add lambdas are expression lambdas stored in Func variables.
2. The shout lambda has a statement body with braces and a return statement.
3. `half` uses a natural type and integer division gives 4.
4. `withBonus` sees bonus as 25 because it captured the variable and not the value 10.
5. All three lambdas from the for loop share one i which ends at 3 so each one prints `3`.
6. The foreach loop gives each lambda its own n so they print `0 1 2`.
7. The static lambda and the FindAll filter work as normal delegates.

Try these changes yourself.

- Copy i into a local inside the for loop and capture the copy instead.
- Make `withBonus` static and read the compiler error.
- Turn the shout lambda into an expression lambda on one line.

---

## 5. Common Mistakes

Most lambda bugs come from captured variables.

- Capturing a for loop counter and getting the final value in every lambda.
- Changing a captured variable later and forgetting the lambda will see the change.
- Capturing a large object in a long lived lambda and keeping it in memory.
- Writing long statement lambdas that would read better as named methods.

> **Golden Rule**
> 
> Keep lambdas short and be clear about which outer variables they capture. Use static lambdas when no capture is needed.

---

## 6. Interview Questions

Lambda and closure questions are very common.

| Question | Short answer |
|---|---|
| What is a lambda expression? | An inline anonymous method that converts to a delegate or expression tree |
| What is a closure? | The hidden object that holds variables a lambda captured |
| Does a lambda capture the value or the variable? | The variable so later changes are visible |
| Why do lambdas in a for loop all see the last value? | They share one loop variable |
| What does a static lambda prevent? | Capturing any outer variable or this |

---

## 7. Quick Revision

Remember these points.

- Lambdas use parameters and an arrow and a body.
- Expression lambdas return the body value and statement lambdas use braces.
- The target delegate type supplies the types.
- Captured variables are shared and not copied.
- foreach gives a fresh variable per iteration and for does not.

The next lesson **Events** shows how delegates and lambdas let objects notify each other.

