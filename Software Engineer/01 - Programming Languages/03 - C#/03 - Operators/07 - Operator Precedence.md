# Operator Precedence

*C# › Operators*

Source: https://algorithmxlr8.io/languages/csharp/module-3-operators/csharp-operator-precedence

When one expression holds several operators C# needs a rule for which one runs first. That rule is operator precedence. It is why `2 + 3 * 4` is 14 and not 20. Most of the time precedence matches school maths. A few cases surprise even experienced developers and those are the ones interviewers love.

![In 2 + 3 * 4 the multiplication binds tighter so 3 * 4 gives 12 first and then 2 + 12 gives 14 while reading left to right would wrongly give 20](../images/csharp-operator-precedence/overview.png)

*Precedence decides which operator runs first*

This lesson covers the precedence order of the operators from this module and the rules of associativity. You will see the classic traps with strings and null coalescing and learn when brackets make code clearer.

---

## 1. Why Order Matters

The same symbols can give very different answers depending on grouping.

### 1.1 A story from Bhadrak

> 💡 **Step by Step**
> 
> - Manas runs a rice mill in Bhadrak that pays farmers a base rate plus a seasonal bonus.
> - The bonus is null for farmers who did not sign up for the scheme.
> - His payment tool used `baseRate + bonus ?? 50` and some farmers were paid only 50 rupees per quintal.
> - His accountant Itishree added brackets so the fallback applies to the bonus alone.

### 1.2 Precedence and associativity

Precedence decides which operator wins when different operators meet. Associativity decides the order when the same level appears twice. Most binary operators group left to right. Assignment and ?? and the conditional operator group right to left.

> 💡 **Think of It Like This**
> 
> Think of the order of work in a tailoring shop. Cutting always happens before stitching and stitching before ironing. Within one stage the tailor takes pieces from left to right on the table.
> 
> **The stages are precedence levels. The left to right order within a stage is associativity. Brackets are a customer who says do this piece first and the tailor obeys.**

---

## 2. The Precedence Ladder

Operators higher on this ladder run before lower ones.

![Primary then unary then multiply then add then shift and compare bind tighter while equality then bitwise then logical then ?? and ?: then assignment bind looser](../images/csharp-operator-precedence/ladder.png)

*Operator precedence from tightest to loosest*

| Level | Operators | Groups |
|---|---|---|
| Primary | x.y and f(x) and a[i] and x++ | Left to right |
| Unary | ! and ~ and ++x and casts | Right to left |
| Multiplicative | * and / and % | Left to right |
| Additive | + and minus | Left to right |
| Relational and equality | < > is then == != | Left to right |
| Logical | && then \|\| | Left to right |
| Null coalescing | ?? | Right to left |
| Assignment | = and += and ??= | Right to left |

---

## 3. Classic Traps

These four cases cause most precedence bugs.

### 3.1 Strings and numbers

+ groups left to right. `"Total: " + 5 + 3` joins 5 to the text first and then joins 3 so you get Total: 53. `1 + 2 + " items"` adds the numbers first because both are ints and gives 3 items.

### 3.2 And before or

&& binds tighter than ||. So `true || false && false` means true OR the and part. It gives True.

### 3.3 Null coalescing is low

![With bonus null the expression 100 + bonus ?? 50 adds first because + binds tighter than ?? so 100 + null gives null and the fallback gives 50 while brackets around bonus ?? 50 give 150](../images/csharp-operator-precedence/trap.png)

*The null coalescing precedence trap*

### 3.4 Bit tests

== binds tighter than &. Always write `(flags & mask) != 0` with brackets.

---

## 4. A Demo of Evaluation Order

This program prints the result of every trap. It needs .NET 10 or newer to run as a single file.

```csharp
Console.WriteLine(2 + 3 * 4);
Console.WriteLine((2 + 3) * 4);
Console.WriteLine(20 - 6 - 4);
Console.WriteLine(20 / 5 * 2);
Console.WriteLine(10 % 4 * 3);
Console.WriteLine("Total: " + 5 + 3);
Console.WriteLine("Total: " + (5 + 3));
Console.WriteLine(1 + 2 + " items");
Console.WriteLine(true || false && false);

int? bonus = null;
Console.WriteLine(100 + bonus ?? 50);
Console.WriteLine(100 + (bonus ?? 50));

Console.WriteLine(-3 * -3);
int x = 5;
Console.WriteLine(x++ + ++x);
```

Save it as order.cs and run `dotnet run order.cs`. The output is below.

```plaintext
14
20
10
8
6
Total: 53
Total: 8
3 items
True
50
150
9
12
```

1. Multiplication first gives 14 and brackets change it to 20.
2. 20 minus 6 minus 4 runs from the left to give 10. 20 / 5 * 2 is 4 times 2 which is 8.
3. 10 % 4 is 2 and times 3 is 6.
4. The text lines show Total: 53 and Total: 8 and 3 items.
5. && runs before || so the logical line is True.
6. Without brackets the bonus line gives 50. With brackets it gives 150.
7. Unary minus binds tightest so -3 * -3 is 9.
8. `x++` hands back 5 and makes x 6. `++x` makes it 7. 5 plus 7 is 12.

Try these changes yourself.

- Add brackets to `true || false && false` to make it False.
- Print `"Sum " + 2 * 3` and explain why it works.
- Change bonus to 20 and compare both bonus lines.

---

## 5. Common Mistakes

Each of these has caused a real production bug somewhere.

- Mixing + on strings and numbers without brackets.
- Writing a ?? fallback after an arithmetic operator.
- Relying on && binding tighter than || in a long condition that others must read.
- Using x++ and ++x on the same variable in one expression.

> **Golden Rule**
> 
> When an expression mixes operator kinds add brackets. They cost nothing and make the intent obvious.

---

## 6. Interview Questions

Precedence puzzles appear in many online tests.

| Question | Answer |
|---|---|
| What is 2 + 3 * 4? | 14 because * binds tighter than + |
| What does "A" + 1 + 2 give? | A12 because + groups left to right |
| Which binds tighter: && or \|\|? | && binds tighter |
| Is assignment left or right associative? | Right associative so a = b = c works |
| Why add brackets to a ?? b + c? | + binds tighter so the fallback applies to the sum |

---

## 7. Quick Revision

Lock in these rules.

- Primary and unary operators bind tightest.
- * and / and % come before + and minus.
- Comparison comes before equality which comes before the logical operators.
- ?? and the conditional and assignment operators bind loosest.
- Brackets beat every rule.

This completes Module 3. The next lesson **Console.WriteLine** starts Module 4 on input and output.

