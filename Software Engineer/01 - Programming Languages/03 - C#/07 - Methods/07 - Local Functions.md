# Local Functions

*C# › Methods*

Source: https://algorithmxlr8.io/languages/csharp/module-7-methods/csharp-local-functions

A local function is a method declared inside another method. Only the enclosing method can call it so the helper stays private to the one place that needs it. Local functions keep a long method readable without spreading tiny helpers across the whole type.

![Inside the method Report the main steps call the local functions Pay and Sum while other methods of the class cannot see them](../images/csharp-local-functions/overview.png)

*Local functions live inside one method*

This lesson shows how to declare a local function and how it can read the variables around it. You will learn when to mark one `static` and how local functions compare with lambdas.

---

## 1. Why Local Functions Exist

Some helpers only make sense inside one method.

### 1.1 A story from Hindupur

> 💡 **Step by Step**
> 
> - Swathi runs a milk collection centre in Hindupur and Venkatesh writes the daily report tool.
> - The report needed small helpers to work out pay per farmer and the day's total litres.
> - He first made them private methods of the class and other developers began calling them from places that broke the rules.
> - Moving the helpers inside `Report` made them invisible to the rest of the code.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a cook in a home kitchen who keeps a small spice box right next to her stove. Only she uses it while cooking that one dish. The family pantry stays tidy because those spices never go there.
> 
> **The kitchen stove is the enclosing method. The spice box is the local function. The family pantry is the class where every member is visible to all.**

---

## 2. Declaring a Local Function

You write a local function exactly like a method but inside the body of another method.

```csharp
static int Total(int[] prices)
{
    int sum = 0;
    foreach (int p in prices)
    {
        sum += WithTax(p);
    }
    return sum;

    static int WithTax(int price) => price + price / 10;
}

Console.WriteLine(Total([100, 50]));
```

This prints 165 because 100 becomes 110 and 50 becomes 55. A few rules apply.

| Rule | Detail |
|---|---|
| No access modifier | It is always private to the enclosing method |
| Can be declared after use | Many teams put helpers at the end after the return |
| Can capture locals | It can read and change variables of the enclosing method |
| Can be marked static | Then it cannot capture and must take everything as parameters |
| Supports generics and ref and out | It is a full method with no limits on parameters |

Top level statements are special. Any method you write at the top of a file based program is really a local function of the hidden Main method.

---

## 3. Capturing Variables

A local function can use the variables of its enclosing method directly.

![Pay and Sum capture rate and litres from the enclosing method while the static Best function is blocked and gets only its arguments](../images/csharp-local-functions/capture.png)

*Capturing locals compared with a static helper*

1. `Pay` uses `rate` even though rate is not one of its parameters.
2. `Sum` loops over `litres` from the enclosing method.
3. `Best` is static so using `rate` inside it is a compile error.
4. Marking a helper static makes its inputs obvious and avoids accidental captures.

### 3.1 Local functions compared with lambdas

A lambda stored in a variable can do similar work. Local functions are usually the better choice inside a method.

| Point | Local function | Lambda |
|---|---|---|
| Calling before declaring | Allowed | Not allowed |
| Calling itself | Simple | Needs a variable declared first |
| Generic type parameters | Allowed | Not allowed |
| Extra allocation | Usually none | A delegate is created |

---

## 4. Full Demo Program

This program builds a daily milk report with three local functions. It needs .NET 10 or newer to run with `dotnet run dairy.cs`.

```csharp
Console.WriteLine(Dairy.Report([12, 15, 9, 20]));
Console.WriteLine(Dairy.Report([]));

static class Dairy
{
    public static string Report(int[] litres)
    {
        if (litres.Length == 0)
        {
            return "No collection today";
        }

        int rate = 40;
        int paid = 0;
        foreach (int l in litres)
        {
            paid += Pay(l);
        }
        return $"Litres {Sum()} | Paid Rs {paid} | Best {Best(litres)}";

        int Pay(int qty) => qty * rate;

        int Sum()
        {
            int s = 0;
            foreach (int x in litres)
            {
                s += x;
            }
            return s;
        }

        static int Best(int[] values)
        {
            int best = values[0];
            foreach (int v in values)
            {
                if (v > best)
                {
                    best = v;
                }
            }
            return best;
        }
    }
}
```

You will see this output.

```plaintext
Litres 56 | Paid Rs 2240 | Best 20
No collection today
```

1. The guard at the top returns early for an empty array.
2. The loop calls `Pay` for 12 and 15 and 9 and 20 litres at 40 rupees each for a total of 2240.
3. `Sum` adds the same array and gets 56 litres.
4. `Best` is static and finds the largest value 20 from its own parameter.
5. All three helpers sit after the `return` line and are still callable.

Try these changes yourself.

- Mark `Pay` as static and read the error about `rate`.
- Add a local function `Bonus` that pays 5 rupees extra per litre above 15.
- Move `Sum` out of the method and notice how other methods could now call it.

---

## 5. Common Mistakes

Watch for these when you start using local functions.

- Adding `public` or `private` to a local function which does not compile.
- Capturing a variable by accident and changing it from the helper.
- Nesting so many local functions that the outer method becomes hard to follow.
- Using a lambda variable when a local function would be clearer and cheaper.

> **Golden Rule**
> 
> Make a local function static unless it truly needs the enclosing variables. That keeps its inputs visible in its parameter list.

---

## 6. Interview Questions

These questions check that you know where local functions fit.

| Question | Short answer |
|---|---|
| What is a local function? | A method declared inside another method and visible only there |
| Can a local function use the outer method's variables? | Yes unless it is marked static |
| What does a static local function prevent? | Capturing any variable of the enclosing method |
| Why prefer a local function over a lambda? | It can be generic and recursive and usually avoids a delegate |
| Can you call a local function before its declaration? | Yes. It is in scope across the whole enclosing block |

---

## 7. Quick Revision

Keep these points ready.

- A local function lives inside one method and is private to it.
- It can be declared after the code that calls it.
- It can capture enclosing locals unless it is marked `static`.
- Methods in a file based program are local functions of the hidden Main.
- Prefer local functions over lambda variables for named helpers.

The next lesson **Recursion** shows how a method can solve a problem by calling itself on a smaller input.

