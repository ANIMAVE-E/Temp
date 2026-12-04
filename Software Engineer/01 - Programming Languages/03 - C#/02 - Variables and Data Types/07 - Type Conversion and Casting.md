# Type Conversion and Casting

*C# › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/csharp/module-2-variables-and-data-types/csharp-type-conversion-and-casting

Real programs move values between types all the time. A count becomes a price and text from a form becomes a number and a decimal amount becomes whole rupees. C# allows safe conversions on its own and makes you ask for risky ones with a cast. Knowing which is which keeps your numbers correct.

![Converting byte to int to long to double happens implicitly and is safe while going back down needs an explicit cast that may cut a fraction or wrap a number](../images/csharp-type-conversion-and-casting/overview.png)

*Safe widening and risky narrowing*

This lesson covers implicit conversions and explicit casts and the Convert class and parsing text. You will also see exactly what happens when a number does not fit and what boxing means.

---

## 1. Why Conversions Need Care

A silent conversion bug can cost real money.

### 1.1 A story from Banda

> 💡 **Step by Step**
> 
> - Lallan runs a stone chips supply yard in Banda and bills trucks by weight.
> - His tool cast the price per tonne from double to int before multiplying.
> - A price of 87.9 became 87 and every bill lost ninety paise per tonne.
> - His accountant Sarita spotted the gap at month end and the code was changed to keep decimals until the final total.

### 1.2 Two kinds of conversion

A widening conversion goes to a type that can hold every value of the source. C# does it for you. A narrowing conversion might lose data so C# needs you to write a cast and take responsibility.

> 💡 **Think of It Like This**
> 
> Think of pouring water between vessels. Pouring a glass into a bucket is always safe. Pouring a bucket into a glass may spill and someone must decide to do it.
> 
> **The glass is a small type such as `byte`. The bucket is a big type such as `double`. Pouring into the bucket is an implicit conversion. Pouring into the glass is an explicit cast and the spill is the lost data.**

---

## 2. Implicit and Explicit

The compiler decides which conversions need a cast.

| From | To | How | Risk |
|---|---|---|---|
| int | long or double | Implicit | None |
| double | int | Cast (int) | Fraction is cut off |
| int | byte | Cast (byte) | Large values wrap around |
| long | int | Cast (int) | Large values wrap around |
| int | string | ToString() | None |
| string | int | int.Parse | Throws on bad text |

### 2.1 Cast versus Convert

A cast from double to int simply drops everything after the decimal point. `Convert.ToInt32` rounds instead. It uses banker's rounding so a value exactly halfway goes to the nearest even number. That means 2.5 becomes 2 and 3.5 becomes 4.

---

## 3. Picking the Right Tool

Each situation has one natural tool.

![Small to big numbers just assign and big to small numbers use a cast or Convert while text to number uses Parse or TryParse and anything to text uses ToString](../images/csharp-type-conversion-and-casting/pick.png)

*Which conversion tool to use*

Parsing text from a user gets its own lesson in Module 4. For now remember that `int.Parse` throws when the text is not a number while `int.TryParse` returns False and lets you handle it.

---

## 4. When a Number Does Not Fit

A cast to a smaller integer type keeps only the low bits.

![The int 300 in bits is 1 0010 1100 and a byte keeps only the low 8 bits 0010 1100 which is 44](../images/csharp-type-conversion-and-casting/wrap.png)

*Why casting 300 to byte gives 44*

A byte holds 0 to 255. 300 minus 256 is 44 so `(byte)300` gives 44 without any warning at run time. Wrap the cast in `checked(...)` when you would rather get an OverflowException than a wrong number.

---

## 5. A Demo of Every Conversion

This program runs each kind of conversion once. It needs .NET 10 or newer to run as a single file.

```csharp
int bags = 120;
long bigBags = bags;
double exact = bags;
Console.WriteLine(bigBags + " " + exact);

double price = 87.9;
int rupees = (int)price;
Console.WriteLine(rupees);
Console.WriteLine(Convert.ToInt32(price));
Console.WriteLine(Convert.ToInt32(2.5));
Console.WriteLine(Convert.ToInt32(3.5));

int big = 300;
byte small = (byte)big;
Console.WriteLine(small);

Console.WriteLine(int.Parse("450") + 50);
Console.WriteLine(42.ToString() + 8);

object boxed = bags;
int unboxed = (int)boxed;
Console.WriteLine(unboxed);
```

Save it as convert.cs and run `dotnet run convert.cs`. The output is below.

```plaintext
120 120
87
88
2
4
44
500
428
120
```

1. `bags` widens into long and double with no cast and both print 120.
2. `(int)price` drops .9 and gives 87.
3. `Convert.ToInt32(price)` rounds 87.9 up to 88.
4. Banker's rounding turns 2.5 into 2 and 3.5 into 4.
5. `(byte)big` wraps 300 around to 44.
6. `int.Parse("450")` gives the number 450 so adding 50 prints 500.
7. `42.ToString() + 8` joins text so it prints 428.
8. Putting an int into an object variable is boxing. The cast back to int is unboxing and gives 120.

Try these changes yourself.

- Change the byte line to `checked((byte)big)` and read the exception.
- Call `int.Parse("45a")` and read the FormatException.
- Print `Math.Round(2.5)` and compare it with Convert.

---

## 6. Common Mistakes

These mistakes produce wrong numbers without any error.

- Casting money to int and losing the paise.
- Expecting `Convert.ToInt32(2.5)` to give 3.
- Casting a large long to int and getting a strange negative number.
- Unboxing an object that holds an int into a long which throws InvalidCastException.

> **Golden Rule**
> 
> Let C# widen values on its own. Write a cast only when you have decided that losing data is acceptable or impossible.

---

## 7. Interview Questions

Interviewers like to check these details.

| Question | Answer |
|---|---|
| Difference between implicit and explicit conversion? | Implicit is safe and automatic while explicit needs a cast because data may be lost |
| What does (int)87.9 give? | 87 because the fraction is cut off |
| What does Convert.ToInt32(2.5) give? | 2 because of banker's rounding |
| What is boxing? | Wrapping a value type inside an object on the heap |
| How do you get an error on overflow? | Use a checked block or checked expression |

---

## 8. Quick Revision

Revise these before Module 3.

- Widening conversions are implicit and safe.
- Narrowing needs a cast and can lose data.
- A cast cuts fractions and Convert rounds to even.
- Integer casts wrap around unless you use checked.
- Boxing puts a value type inside an object and unboxing takes it out.

This completes Module 2. The next lesson **Arithmetic Operators** starts Module 3 with how C# does maths on these types.

