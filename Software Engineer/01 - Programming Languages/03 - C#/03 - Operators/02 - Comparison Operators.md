# Comparison Operators

*C# › Operators*

Source: https://algorithmxlr8.io/languages/csharp/module-3-operators/csharp-comparison-operators

Programs make decisions by asking questions. Is the order larger than the stock? Is the user old enough? Has the payment arrived? Comparison operators ask these questions. Each one compares two values and gives back a bool that is either True or False.

![orderedMetres 120 and stockMetres 95 go into the greater than comparison which gives the bool True that is stored in isShort](../images/csharp-comparison-operators/overview.png)

*A comparison produces a bool*

This lesson covers the six comparison operators and how they behave for numbers and chars and strings. You will also learn why comparing doubles with == is risky and what to do instead.

---

## 1. Questions a Program Asks

Almost every if statement and loop rests on a comparison.

### 1.1 A story from Barmer

> 💡 **Step by Step**
> 
> - Bhanwarlal runs a block print textile unit in Barmer that sells printed cloth by the metre.
> - Buyers often order more cloth than he has in stock and he finds out only while packing.
> - His niece Kesar added a check that compares the ordered metres with the metres in the godown.
> - Now the tool prints a warning the moment an order is larger than the stock.

### 1.2 The answer is always a bool

A comparison never returns a number. It returns True or False. You can print that value or store it in a bool variable or use it to decide what runs next.

> 💡 **Think of It Like This**
> 
> Think of the height gate at a ride in a village fair. A child walks up and the attendant checks if the head touches the bar. The answer is only yes or no.
> 
> **The child is the left operand. The bar is the right operand. The check is the comparison operator. The yes or no answer is the bool that decides whether the child gets on the ride.**

---

## 2. The Six Operators

All six take two operands and return a bool.

| Operator | Meaning | Example | Result |
|---|---|---|---|
| == | Equal to | 120 == 95 | False |
| != | Not equal to | 120 != 95 | True |
| > | Greater than | 120 > 95 | True |
| < | Less than | 120 < 95 | False |
| >= | Greater than or equal | 120 >= 120 | True |
| <= | Less than or equal | 95 <= 94 | False |

A single = assigns a value. A double == compares two values. Mixing them up is one of the oldest bugs in programming. C# catches most cases because an if condition must be a bool.

---

## 3. Rules for Different Types

The operators look the same for every type but the rules underneath differ.

![Two numbers compare after the smaller type widens and doubles after maths need a tolerance check while strings use == for characters and string.Compare for order and class objects compare identity](../images/csharp-comparison-operators/rules.png)

*How comparisons work for each kind of value*

### 3.1 Numbers and chars

When the types differ the smaller one widens first. So `5 == 5.0` is True. A char compares by its character code. Capital letters come before small letters so `'Z' < 'a'` is True.

### 3.2 Doubles after arithmetic

Floating point maths leaves tiny errors. 0.1 plus 0.2 is not exactly 0.3. Check that the difference is smaller than a tolerance such as 0.0001 using `Math.Abs`. Also note that NaN is not equal to anything including itself.

### 3.3 Strings

`==` on strings compares the characters. The < and > operators do not work on strings at all. Use `string.Compare(a, b)` which returns a negative number when a comes first and zero when they match and a positive number otherwise.

---

## 4. A Demo at the Cloth Store

This program runs comparisons on cloth stock and a few tricky values. It needs .NET 10 or newer to run as a single file.

```csharp
int orderedMetres = 120;
int stockMetres = 95;
Console.WriteLine(orderedMetres > stockMetres);
Console.WriteLine(orderedMetres <= 120);
Console.WriteLine(orderedMetres != stockMetres);
Console.WriteLine(5 == 5.0);
Console.WriteLine('a' < 'b');
Console.WriteLine('Z' < 'a');

double total = 0.1 + 0.2;
Console.WriteLine(total == 0.3);
Console.WriteLine(Math.Abs(total - 0.3) < 0.0001);
Console.WriteLine(double.NaN == double.NaN);

string colour = "Indigo";
Console.WriteLine(colour == "Indigo");
Console.WriteLine(string.Compare("Apple", "Banana") < 0);

bool isShort = stockMetres < orderedMetres;
Console.WriteLine("Short of cloth: " + isShort);
```

Save it as cloth.cs and run `dotnet run cloth.cs`. The output is below.

```plaintext
True
True
True
True
True
True
False
True
False
True
True
Short of cloth: True
```

1. 120 is greater than 95 and 120 is at most 120 and the two counts differ so the first three lines are True.
2. `5 == 5.0` is True because the int widens to a `double` first.
3. Small a comes before small b. Capital Z has code 90 and small a has code 97 so Z is less.
4. `total == 0.3` is False but the tolerance check is True.
5. NaN never equals NaN so that line is False.
6. The string comparisons are True because the characters match and Apple sorts before Banana.
7. The last line stores a comparison in a bool and prints it.

Try these changes yourself.

- Change stockMetres to 150 and predict every line again.
- Compare `"indigo" == "Indigo"` and explain the result.
- Print `string.Compare("Banana", "Apple")` and check the sign.

---

## 5. Common Mistakes

Watch for these.

- Writing = where you meant == in a condition.
- Comparing money held in doubles with == after adding.
- Trying to use < on two strings and getting a compile error.
- Forgetting that string == is case sensitive.

> **Golden Rule**
> 
> Compare whole numbers with == freely. Compare doubles with a tolerance and compare strings with an explicit rule for letter casing.

---

## 6. Interview Questions

These checks come up often.

| Question | Answer |
|---|---|
| What type does a comparison return? | bool |
| Is 5 == 5.0 true in C#? | Yes. The int widens to double first |
| How should you compare two doubles? | Check that the absolute difference is below a small tolerance |
| Does NaN == NaN return true? | No. NaN is not equal to anything |
| How do you order two strings? | Use string.Compare or CompareTo |

---

## 7. Quick Revision

Keep these handy.

- Six operators compare values and return a bool.
- == compares and a single = assigns.
- Mixed numeric types widen before comparing.
- Doubles need a tolerance check after arithmetic.
- Strings support == and != but need string.Compare for ordering.

The next lesson **Logical Operators** shows how to join several comparisons into one condition.

