# The Ternary Operator

*C# › Conditional Statements*

Source: https://algorithmxlr8.io/languages/csharp/module-5-conditional-statements/csharp-the-ternary-operator

Many decisions only pick between two results. Pass or fail. One item or many items. The conditional operator written as `? :` picks one of two values in a single expression. It is called the ternary operator because it takes three operands. Used well it removes four or five lines of if and else blocks.

![The condition marks 40 or more leads to Pass when True and Fail when False and result holds whichever one was picked](../images/csharp-the-ternary-operator/overview.png)

*One condition and two possible results*

This lesson covers the syntax and type rules of the ternary operator and why brackets matter around it. You will see when nesting is fine and when an if statement or a switch expression reads better.

---

## 1. Choosing Between Two Values

Small choices appear all over user facing text.

### 1.1 A story from Damoh

> 💡 **Step by Step**
> 
> - Hemant runs a coaching centre in Damoh that sends test results to parents by SMS.
> - Messages said 1 tests pending and parents laughed at the grammar.
> - His sister Deepti added a ternary inside the message text to choose test or tests.
> - The same trick now picks Pass or Fail and adds a discount note for high scorers.

### 1.2 An expression and not a statement

The ternary operator produces a value. That means it can sit inside an assignment or a method argument or an interpolated string. An if statement cannot go in those places.

> 💡 **Think of It Like This**
> 
> Think of a railway signal at a junction. The train does not stop to read a long notice. The signal is either green or red and the train takes the matching track.
> 
> **The signal is the condition. Green is the value after the question mark. Red is the value after the colon. The track the train ends up on is the single result of the expression.**

---

## 2. Syntax and Rules

The form is `condition ? valueIfTrue : valueIfFalse`.

| Rule | Detail |
|---|---|
| The condition is a bool | Same as an if condition |
| Only one branch runs | The other value is never evaluated |
| Both values need a common type | Or the target type must accept both |
| It groups right to left | `a ? b : c ? d : e` means `a ? b : (c ? d : e)` |
| It has very low precedence | Wrap it in brackets inside bigger expressions |

### 2.1 Types of the two branches

Both branches must convert to one type. Since C# 9 the target type helps too. `int? discount = marks > 70 ? 10 : null;` works because int? accepts both 10 and `null`.

Because only one branch runs you can safely put a method call in a branch. The other method is never called. The demo below proves this with a helper that prints when it runs.

### 2.2 Brackets inside strings

Inside an interpolation hole the colon would start a format so the whole conditional must be in brackets. In string joining with + the low precedence means you also need brackets.

---

## 3. Nesting

A ternary can sit inside another one. One level of nesting reads like a short table.

![For age 67 the first check under 5 is False so the second check 60 or more runs and is True giving Senior while the other branches give Free or Full](../images/csharp-the-ternary-operator/nested.png)

*A nested ternary for three fare types*

Beyond one level the code becomes hard to scan. For three or more outcomes a switch expression is usually clearer.

---

## 4. A Demo with Results and Fares

This program uses the ternary operator in six places. It needs .NET 10 or newer to run as a single file.

```csharp
int marks = 72;
string result = marks >= 40 ? "Pass" : "Fail";
Console.WriteLine(result);

int stock = 0;
Console.WriteLine(stock > 0 ? $"{stock} in stock" : "Out of stock");

int items = 1;
Console.WriteLine($"{items} item{(items == 1 ? "" : "s")}");
items = 3;
Console.WriteLine($"{items} item{(items == 1 ? "" : "s")}");

int age = 67;
string fare = age < 5 ? "Free" : age >= 60 ? "Senior" : "Full";
Console.WriteLine(fare);

int? discount = marks > 70 ? 10 : null;
Console.WriteLine(discount);

Console.WriteLine(Pick(true) ? "first" : Pick(false) ? "second" : "third");

static bool Pick(bool value)
{
    Console.WriteLine($"checking {value}");
    return value;
}
```

Save it as results.cs and run `dotnet run results.cs`. The output is below.

```plaintext
Pass
Out of stock
1 item
3 items
Senior
10
checking True
first
```

1. 72 is at least 40 so result is Pass.
2. stock is 0 so the False branch prints Out of stock.
3. The bracketed ternary adds an s only when items is not 1 so you see 1 item and 3 items.
4. 67 is not under 5 but is 60 or more so fare is Senior.
5. 72 is above 70 so discount holds 10.
6. Pick(true) runs and prints its line. The result is True so first is chosen and Pick(false) never runs.

Try these changes yourself.

- Remove the brackets around the plural ternary and read the error.
- Set marks to 65 and print discount again.
- Rewrite the fare logic as a switch expression with relational arms.

---

## 5. Common Mistakes

The ternary operator is easy to overuse.

- Nesting three or four levels deep so nobody can follow the logic.
- Using it to run actions such as printing instead of choosing values.
- Forgetting brackets inside interpolation or string joining.
- Writing `x != null ? x : fallback` where ?? is shorter.

> **Golden Rule**
> 
> Use the ternary operator to choose between two values. When you need actions or more than three outcomes use if or a switch expression.

---

## 6. Interview Questions

Quick questions on the conditional operator.

| Question | Answer |
|---|---|
| Why is it called ternary? | It takes three operands |
| Are both branches evaluated? | No. Only the chosen branch runs |
| How is `a ? b : c ? d : e` grouped? | From the right because it is right associative |
| Can one branch be null for an int? target? | Yes since C# 9 target typing |
| When should you prefer ?? | When the choice is only a null check with a fallback |

---

## 7. Quick Revision

Remember these points.

- `condition ? a : b` returns a or b.
- Only the chosen branch is evaluated.
- Both branches need a common type or a helpful target type.
- Wrap it in brackets inside strings and bigger expressions.
- Keep nesting to one level at most.

This completes Module 5. The next lesson **The for Loop** starts Module 6 on repeating work with loops.

