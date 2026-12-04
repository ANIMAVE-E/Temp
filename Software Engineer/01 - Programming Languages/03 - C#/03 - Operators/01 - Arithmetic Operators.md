# Arithmetic Operators

*C# › Operators*

Source: https://algorithmxlr8.io/languages/csharp/module-3-operators/csharp-arithmetic-operators

Every program does some maths. C# gives you the usual operators for adding and subtracting and multiplying and dividing plus a remainder operator. The results depend on the types involved. Dividing two ints does not give the same answer as dividing two doubles and that surprises many beginners.

![With 47 pots and 6 per box integer division gives 7 full boxes and the remainder operator gives 5 pots left over](../images/csharp-arithmetic-operators/overview.png)

*Division and remainder answer two different questions*

This lesson covers the five arithmetic operators and the increment and decrement operators. You will learn the rules for integer division and division by zero and what happens when a result is too big for its type.

---

## 1. A Packing Problem

Many daily questions are really division and remainder questions.

### 1.1 A story from Bankura

> 💡 **Step by Step**
> 
> - Subhas runs a terracotta workshop in Bankura that ships clay horses and pots to city shops.
> - Pots go out in boxes of six and he needs to know how many full boxes he can pack.
> - His daughter Mitali wrote a tool that used division and got 7.83 boxes which made no sense for packing.
> - She switched to integer division for full boxes and the remainder operator for the loose pots.

### 1.2 Two answers from one division

When you divide whole things you usually want two facts. How many complete groups are there and how many are left over. C# gives you `/` for the first and `%` for the second.

> 💡 **Think of It Like This**
> 
> Think of sharing 47 laddoos among 6 children at a family function. Each child gets 7 and 5 laddoos stay in the box for the elders.
> 
> **The 47 laddoos are the dividend. The 6 children are the divisor. The 7 each child gets is integer division. The 5 left in the box is the remainder from the % operator.**

---

## 2. The Five Operators

These work on every numeric type.

| Operator | Meaning | 47 and 6 as int | Result |
|---|---|---|---|
| + | Addition | 47 + 6 | 53 |
| - | Subtraction | 47 minus 6 | 41 |
| * | Multiplication | 47 * 6 | 282 |
| / | Division | 47 / 6 | 7 |
| % | Remainder | 47 % 6 | 5 |

The `+` operator also joins strings as you saw earlier. When either side is a string the other side is turned into text first.

---

## 3. How Division Works

The types of the two operands decide the kind of division.

![If both sides are whole number types C# does integer division and drops the fraction and throws DivideByZeroException on zero while floating division keeps the fraction and gives Infinity or NaN on zero](../images/csharp-arithmetic-operators/division.png)

*Integer division and floating division*

- Integer division truncates toward zero. So -7 / 2 is -3 and not -4.
- The remainder takes the sign of the left operand. So -7 % 2 is -1.
- If one operand is a double the other is widened and the result keeps its fraction.
- Write `pots / (double)perBox` to force floating division on two ints.

### 3.1 Overflow

Integer maths wraps around when the result does not fit. Adding 1 to `int.MaxValue` gives `int.MinValue` with no error. Use a `checked` block or a bigger type such as long when values can grow large.

---

## 4. Increment and Decrement

`++` adds one and `--` subtracts one. Where you place them changes the value the expression hands back.

![The postfix form hands back 5 and then makes count 6 while the prefix form makes count 7 first and then hands back 7](../images/csharp-arithmetic-operators/increment.png)

*Postfix and prefix increment*

On a line of its own `count++` and `++count` do the same job. The difference only shows when the expression is used inside something bigger such as a print call.

---

## 5. A Demo with Clay Pots

This program runs every operator on the packing numbers. It needs .NET 10 or newer to run as a single file.

```csharp
int pots = 47;
int perBox = 6;
Console.WriteLine(pots + perBox);
Console.WriteLine(pots - perBox);
Console.WriteLine(pots * perBox);
Console.WriteLine(pots / perBox);
Console.WriteLine(pots % perBox);
Console.WriteLine(pots / (double)perBox);
Console.WriteLine(-7 / 2);
Console.WriteLine(-7 % 2);

int count = 5;
Console.WriteLine(count++);
Console.WriteLine(count);
Console.WriteLine(++count);

Console.WriteLine(double.IsInfinity(10.0 / 0));
int top = int.MaxValue;
Console.WriteLine(top + 1);
```

Save it as pots.cs and run `dotnet run pots.cs`. The output is below.

```plaintext
53
41
282
7
5
7.833333333333333
-3
-1
5
6
7
True
-2147483648
```

1. The first five lines print 53 and 41 and 282 and 7 and 5.
2. Casting perBox to double makes the division floating so it prints 7.833333333333333.
3. -7 / 2 truncates toward zero to -3 and -7 % 2 is -1.
4. `count++` prints 5 and then count is 6. `++count` makes it 7 and prints 7.
5. 10.0 / 0 is positive infinity for a double so IsInfinity prints True.
6. `top + 1` overflows and wraps to -2147483648.

Try these changes yourself.

- Change perBox to 0 and run the integer division line to see DivideByZeroException.
- Wrap `top + 1` in `checked(...)` and read the error.
- Use `pots % 2 == 0` to test whether the pot count is even.

---

## 6. Common Mistakes

These produce wrong answers that look plausible.

- Expecting 7 / 2 to give 3.5 when both are ints.
- Writing `(double)(7 / 2)` which divides first and gives 3.0.
- Assuming the remainder is always positive.
- Multiplying two large ints such as a crore by a thousand and getting a wrapped negative value.

> **Golden Rule**
> 
> Check the operand types before you divide. Two ints always give integer division.

---

## 7. Interview Questions

Arithmetic edge cases are popular in online tests.

| Question | Answer |
|---|---|
| What is 7 / 2 in C# with ints? | 3 because integer division drops the fraction |
| What is -7 % 3? | -1 because the remainder takes the sign of the left operand |
| What happens on int division by zero? | DivideByZeroException is thrown |
| What about double division by zero? | It gives Infinity or NaN and no exception |
| Difference between i++ and ++i? | i++ returns the old value and ++i returns the new value |

---

## 8. Quick Revision

Remember these points.

- Two ints give integer division that drops the fraction.
- % gives the remainder with the sign of the left side.
- Cast one side to double to keep the fraction.
- Integer overflow wraps around unless you use checked.
- Postfix returns the old value and prefix returns the new one.

The next lesson **Comparison Operators** shows how to compare these values and get true or false answers.

