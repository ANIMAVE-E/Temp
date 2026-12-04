# Switch Expressions

*C# › Conditional Statements*

Source: https://algorithmxlr8.io/languages/csharp/module-5-conditional-statements/csharp-switch-expressions

The switch statement runs code. Very often that code only picks a value and stores it in a variable. Switch expressions from C# 8 do this directly. They take a value and return a result in one compact expression with no case or break keywords at all.

![For type child arm 1 checks adult and fails then arm 2 checks child or senior and matches so the result is 20 and later arms are never checked](../images/csharp-switch-expressions/overview.png)

*Arms are tried from top to bottom*

This lesson covers the syntax of switch expressions and the discard arm and sharing one arm between several values. You will also see relational arms and tuple switches and what happens when no arm matches.

---

## 1. Choosing a Value

Price tables and labels are classic jobs for a switch expression.

### 1.1 A story from Chitradurga

> 💡 **Step by Step**
> 
> - Thippeswamy runs the ticket counter for guided tours of the old fort in Chitradurga.
> - His pricing code used a switch statement that set a price variable in each section and needed a break each time.
> - Twice a missing assignment left the price at zero for a whole morning.
> - His niece Kavya rewrote it as a switch expression that must produce a value for every arm.

### 1.2 An expression has a value

Because a switch expression produces a value you can return it or assign it or pass it straight into a method. There is no way to forget to set the result.

> 💡 **Think of It Like This**
> 
> Think of a rate card pasted at a railway parcel office. Find your parcel type on the left and read the charge on the right. The last line says all other items at a standard rate.
> 
> **The rate card is the switch expression. Each line is an arm with a pattern on the left and a result on the right. The standard rate line is the discard arm written as a single `_` character.**

---

## 2. Syntax

The value comes first and the arms follow inside braces.

```csharp
int price = type switch
{
    "adult" => 40,
    "child" or "senior" => 20,
    _ => 0,
};
```

| Part | Meaning |
|---|---|
| value switch | The value goes before the keyword |
| pattern => result | One arm. If the pattern matches the result is returned |
| or | Matches any of several values in one arm |
| _ | The discard pattern that matches anything |
| Commas | Separate the arms and a trailing comma is allowed |

Arms are checked from top to bottom and the first match wins. Every result must have a type that fits the whole expression.

![A switch statement uses case labels and break and assigns a variable in each section while a switch expression uses pattern arrow result arms and a discard arm for everything else and is one value](../images/csharp-switch-expressions/compare.png)

*Switch statement versus switch expression*

---

## 3. More Kinds of Arms

Arms are patterns and not only constants.

- Relational arms such as `< 12 => "Morning"` compare the value with a constant.
- Tuple switches such as `(isGroup, hasCamera) switch` match two values at once.
- A `when` clause adds an extra condition to an arm.
- The next lesson covers patterns in detail.

### 3.1 When nothing matches

![When a value matches no arm the compiler may warn with CS8509 at build time and the program throws SwitchExpressionException when it runs](../images/csharp-switch-expressions/missing.png)

*A switch expression must handle every value*

If the compiler can see that some values have no arm it gives warning CS8509. If such a value arrives at run time the program stops with an exception. A final discard arm avoids both.

---

## 4. A Demo at the Fort Counter

This program prices tickets and picks a time slot and a combo label. It needs .NET 10 or newer to run as a single file.

```csharp
Console.WriteLine(TicketPrice("adult"));
Console.WriteLine(TicketPrice("child"));
Console.WriteLine(TicketPrice("senior"));
Console.WriteLine(TicketPrice("student"));
Console.WriteLine(TicketPrice("guide"));
Console.WriteLine(Slot(9));
Console.WriteLine(Slot(14));
Console.WriteLine(Slot(19));
Console.WriteLine(Combo(true, false));

static int TicketPrice(string type) => type switch
{
    "adult" => 40,
    "child" or "senior" => 20,
    "student" => 25,
    _ => 0,
};

static string Slot(int hour) => hour switch
{
    < 12 => "Morning",
    < 17 => "Afternoon",
    _ => "Closed",
};

static string Combo(bool isGroup, bool hasCamera) => (isGroup, hasCamera) switch
{
    (true, true) => "Group with camera",
    (true, false) => "Group only",
    (false, true) => "Camera only",
    (false, false) => "Plain entry",
};
```

Save it as fort.cs and run `dotnet run fort.cs`. The output is below.

```plaintext
40
20
20
25
0
Morning
Afternoon
Closed
Group only
```

1. adult hits the first arm and returns 40.
2. child and senior share one arm through or so both return 20.
3. student returns 25 and guide falls to the discard arm and returns 0.
4. For 9 the first relational arm matches and gives Morning.
5. For 14 the first arm fails and the second gives Afternoon. 19 falls through to Closed.
6. The tuple (true, false) matches the Group only arm.

Try these changes yourself.

- Remove the discard arm from TicketPrice and read the warning.
- Swap the two relational arms in Slot and read the error about an arm that is already handled.
- Add an arm that charges a guide 10 rupees and place it above the discard arm.

---

## 5. Common Mistakes

These show up when teams adopt switch expressions.

- Leaving out the discard arm and getting an exception in production.
- Putting a wide arm such as _ above narrower ones. The compiler rejects an arm that can never be reached.
- Writing long blocks of logic inside arms. Arms should be short results.
- Mixing result types such as an int in one arm and a string in another.

> **Golden Rule**
> 
> Keep arms short and ordered from specific to general and always end with a discard arm unless the compiler proves every case is covered.

---

## 6. Interview Questions

Modern C# interviews often ask about these.

| Question | Answer |
|---|---|
| Which C# version added switch expressions? | C# 8 |
| What does _ mean in a switch expression? | The discard pattern that matches any value |
| How do two values share an arm? | Combine them with or |
| What happens if no arm matches at run time? | A SwitchExpressionException is thrown |
| Statement or expression for picking a value? | A switch expression because it returns the value directly |

---

## 7. Quick Revision

Remember these points.

- A switch expression returns a value.
- Each arm is pattern then arrow then result.
- The first matching arm wins.
- Use or to share an arm and _ for the rest.
- Missing arms give a warning and can throw at run time.

The next lesson **Pattern Matching Basics** explores the patterns you can use in arms and in if statements.

