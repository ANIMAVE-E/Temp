# Method Overloading

*C# › Methods*

Source: https://algorithmxlr8.io/languages/csharp/module-7-methods/csharp-method-overloading

Method overloading means writing several methods with the same name but different parameter lists. The caller uses one easy name and the compiler picks the right version from the arguments. `Console.WriteLine` has more than fifteen overloads which is why it prints numbers and strings and bools alike.

![A call to Price.Show with 250 goes to the compiler which compares four overloads and picks the int version](../images/csharp-method-overloading/overview.png)

*One name with several parameter lists*

This lesson explains what makes two overloads different and what does not. You will follow the steps the compiler uses to pick an overload. You will also see some surprising picks with byte and char arguments.

---

## 1. Why Overloading Exists

Without overloading you would invent a new name for every small variation.

### 1.1 A story from Hazaribagh

> 💡 **Step by Step**
> 
> - Anjali sells handloom sarees in Hazaribagh and Rakesh builds her price label tool.
> - He first wrote `ShowInt` and `ShowDouble` and `ShowWithItem` as separate names.
> - Staff kept calling the wrong one and labels printed decimals where none were needed.
> - He renamed all of them to `Show` and let the compiler choose from the arguments.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a railway enquiry counter with one window but several clerks behind it. You walk up with a ticket number or a train name or a date. The supervisor looks at what you brought and sends you to the clerk who handles that.
> 
> **The single window is the method name. Each clerk is an overload. What you bring is the argument list. The supervisor matching you to a clerk is overload resolution done by the compiler.**

---

## 2. What Makes Overloads Different

Overloads must differ in their signature which is the name plus the parameter list.

| Difference | Valid overload? | Example |
|---|---|---|
| Number of parameters | Yes | `Show(int)` and `Show(string, int)` |
| Types of parameters | Yes | `Show(int)` beside `Show(double)` |
| Order of types | Yes | `Show(string, int)` or `Show(int, string)` |
| ref or out or in modifier | Yes but not ref against out | `F(int)` and `F(ref int)` |
| Return type only | No | `int Parse(string)` and `double Parse(string)` |
| Parameter names only | No | `F(int a)` and `F(int b)` |

The return type is not part of the signature. The compiler picks a method before it knows what you will do with the result so it cannot use the return type to choose.

---

## 3. How the Compiler Picks

This process is called overload resolution and it happens at compile time.

![The compiler finds all methods named Show and keeps the ones that fit then picks the best conversion or reports an ambiguous or no match error](../images/csharp-method-overloading/resolve.png)

*Overload resolution step by step*

1. Collect every method with the called name that is visible from the call.
2. Keep only those whose parameters can accept the arguments through exact matches or implicit conversions.
3. Pick the one whose conversions are best. An exact match beats a widening conversion.
4. Between two widening conversions the more specific type wins so `int` beats `long` and `long` beats `double`.
5. If two candidates are equally good the call is ambiguous and does not compile.

### 3.1 Code that does not compile

Both parts below are rejected by the compiler.

```csharp
static class Bad
{
    static int Parse(string s) => 0;
    static double Parse(string s) => 0.0;

    static void Pay(int a, double b) { }
    static void Pay(double a, int b) { }

    static void Run() => Pay(1, 2);
}
```

The two `Parse` methods differ only by return type. The call `Pay(1, 2)` fits both `Pay` methods equally well so the compiler reports an ambiguous call.

---

## 4. Full Demo Program

This program prints price labels through five overloads of one method. It needs .NET 10 or newer to run with `dotnet run price.cs`.

```csharp
Console.WriteLine(Price.Show(250));
Console.WriteLine(Price.Show(99.5));
Console.WriteLine(Price.Show("Tussar Silk", 1800));
Console.WriteLine(Price.Show(1800, "Tussar Silk"));
Console.WriteLine(Price.Show(5L));
byte small = 7;
Console.WriteLine(Price.Show(small));
Console.WriteLine(Price.Show('A'));

static class Price
{
    public static string Show(int amount) => $"int: Rs {amount}";

    public static string Show(long amount) => $"long: Rs {amount}";

    public static string Show(double amount) => $"double: Rs {amount}";

    public static string Show(string item, int amount) => $"{item} costs Rs {amount}";

    public static string Show(int amount, string item) => $"Rs {amount} for {item}";
}
```

Here is the output.

```plaintext
int: Rs 250
double: Rs 99.5
Tussar Silk costs Rs 1800
Rs 1800 for Tussar Silk
long: Rs 5
int: Rs 7
int: Rs 65
```

1. 250 is an `int` literal so the exact match `Show(int)` wins.
2. 99.5 is a `double` literal and goes to `Show(double)`.
3. The two calls with an item pick their overload by the order of the string and the number.
4. The `L` suffix makes 5 a `long` so `Show(long)` is an exact match.
5. A byte has no exact match and widens best to `int` so it prints int and 7.
6. A char also widens to `int` and the letter A has the code 65.

Try these changes yourself.

- Delete `Show(int)` and predict which overload 250 and the byte now reach.
- Add `Show(char c)` and check that A now prints as a letter.
- Call `Show(5.0f)` with a float and work out which overload it picks.

---

## 5. Common Mistakes

Overloading is simple until the conversions surprise you.

- Trying to overload by return type alone.
- Writing overloads that differ only in parameter names.
- Creating two overloads that make common calls ambiguous.
- Forgetting that a char argument can silently reach an int overload.
- Mixing optional parameters with overloads so readers cannot tell which one runs.

> **Golden Rule**
> 
> Overloads of one name should all do the same job. If two versions do different things give them different names.

---

## 6. Interview Questions

These come up in almost every C# basics round.

| Question | Short answer |
|---|---|
| What is method overloading? | Several methods with one name and different parameter lists |
| Can overloads differ only by return type? | No. The return type is not part of the signature |
| Is overloading resolved at compile time or run time? | At compile time |
| Which overload does a byte argument pick between int and long? | int because it is the more specific widening |
| What is the error for an ambiguous call? | CS0121 when two overloads fit equally well |

---

## 7. Quick Revision

Keep these in mind.

- Overloads share a name and differ in parameter count or types or order.
- Return type and parameter names do not count.
- The compiler picks the best match at compile time.
- Exact matches beat widening and narrower types beat wider ones.
- Equally good matches give an ambiguous call error.

The next lesson **Local Functions** shows how to declare small helper methods inside another method.

