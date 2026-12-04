# Pattern Matching Basics

*C# › Conditional Statements*

Source: https://algorithmxlr8.io/languages/csharp/module-5-conditional-statements/csharp-pattern-matching-basics

A pattern describes the shape a value should have. C# can test a value against a pattern and pull out the parts you need in one step. You have already seen constant and relational patterns in switch expressions. This lesson shows the main pattern kinds and how to use them with the `is` operator as well.

![object box holding 99 is tested with box is int count and the type test passes so count is a new int holding 99 used inside the if block while text in box would make the pattern fail](../images/csharp-pattern-matching-basics/overview.png)

*A type pattern tests and declares in one step*

You will learn type patterns plus value comparisons and the three logical pattern words. You will also see property patterns and the when clause.

---

## 1. Values of Many Shapes

Some code receives values whose exact type is only known at run time.

### 1.1 A story from Churu

> 💡 **Step by Step**
> 
> - Mahendra runs a handicraft export firm in Churu that ships camel leather goods and rugs.
> - His order import tool reads cells from buyer sheets where one cell may hold a number or text or nothing at all.
> - The old code used casts and caught exceptions when a cast failed.
> - His developer Bhawna replaced the casts with patterns that test the type and read the value in one line.

### 1.2 Test and extract together

Before patterns you checked the type with is and then cast it in a second step. Now `box is int count` checks the type and creates `count` only when the check passes. No cast can fail because the compiler only lets you use count where the match is certain.

> 💡 **Think of It Like This**
> 
> Think of a security check at a stadium gate. The guard looks at each bag and if it is a laptop bag he takes the laptop out for screening. Other bags go through a different check.
> 
> **The bag is the value. Is it a laptop bag is the type test. Taking the laptop out is declaring the new variable. Different checks for other bags are the other arms of a `switch`.**

---

## 2. The Main Pattern Kinds

Each kind answers a different question about a value.

![Type patterns test and name a value while constant patterns match a value and relational patterns compare and logical patterns combine others and property patterns look inside](../images/csharp-pattern-matching-basics/kinds.png)

*The main kinds of patterns*

| Pattern | Example | Matches when |
|---|---|---|
| Type | item is string s | item is a string and s holds it |
| Constant | item is null | item equals the constant |
| Relational | stock is > 10 | the comparison is True |
| Logical | stock is > 10 and < 20 | both parts match |
| Negation | stock is not 0 | the inner pattern does not match |
| Property | s is { Length: > 5 } | the property matches its own pattern |

### 2.1 is not null

`x is not null` is the clearest null check in modern C#. It cannot be fooled by a custom == operator.

### 2.2 The when clause

In a switch arm you can add `when` with any bool condition. The arm matches only if the pattern matches and the condition is True.

---

## 3. A Demo with Mixed Cells

This program describes values of different types with one switch expression. It needs .NET 10 or newer to run as a single file.

```csharp
Console.WriteLine(Describe(42));
Console.WriteLine(Describe(-7));
Console.WriteLine(Describe("camel saddle"));
Console.WriteLine(Describe("rug"));
Console.WriteLine(Describe(3.5));
Console.WriteLine(Describe(null));

int stock = 15;
Console.WriteLine(stock is > 10 and < 20);
Console.WriteLine(stock is not 0);

object box = 99;
if (box is int count)
{
    Console.WriteLine($"Box holds the int {count}");
}

static string Describe(object? item) => item switch
{
    null => "nothing",
    int n when n < 0 => $"negative number {n}",
    int n => $"number {n}",
    string { Length: > 5 } s => $"long text {s}",
    string s => $"short text {s}",
    _ => $"other {item.GetType().Name}",
};
```

Save it as items.cs and run `dotnet run items.cs`. The output is below.

```plaintext
number 42
negative number -7
long text camel saddle
short text rug
other Double
nothing
True
True
Box holds the int 99
```

1. 42 is an int and not negative so the third arm gives number 42.
2. -7 matches the int arm with `when n < 0` because that arm comes first.
3. camel saddle is a string longer than 5 so the property pattern arm matches.
4. rug is a short string so it reaches the plain string arm.
5. 3.5 is a double which no arm names so the discard arm prints its type name.
6. null matches the first arm.
7. 15 is between 10 and 20 and is not 0 so both is lines print True.
8. `box is int count` passes and count holds 99 inside the if block.

Try these changes yourself.

- Move the plain int arm above the when arm and read the compiler error.
- Add an arm for double values above 3 and test it with 3.5.
- Write `stock is > 10 or 0` and test it with stock set to 0.

---

## 4. Common Mistakes

Patterns are powerful and easy to order badly.

- Putting a general arm above a specific one so the specific arm can never run.
- Using a pattern variable outside the scope where the match is certain.
- Writing long nested property patterns that nobody can read.
- Checking the type with is and then casting again by hand.

> **Golden Rule**
> 
> Let one pattern both test and extract the value. Order arms from specific to general.

---

## 5. Interview Questions

Pattern matching shows up in most modern C# interviews.

| Question | Answer |
|---|---|
| What does obj is int n do? | Checks that obj holds an int and puts it in n if so |
| How do you check for null with patterns? | x is null or x is not null |
| What is a relational pattern? | A pattern like > 10 that compares the value |
| What does when add to a switch arm? | An extra bool condition that must also be True |
| What is a property pattern? | A pattern like { Length: > 5 } that matches a property value |

---

## 6. Quick Revision

Remember these points.

- A type pattern tests the type and declares a variable.
- Constant and relational patterns compare values.
- The words `and` plus `or` plus `not` combine patterns.
- Property patterns look inside an object.
- when adds an extra condition to a switch arm.

The next lesson **The Ternary Operator** shows the shortest way to choose between two values.

