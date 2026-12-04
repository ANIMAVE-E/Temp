# Delegates

*C# › Delegates, Lambdas and Events*

Source: https://algorithmxlr8.io/languages/csharp/module-17-delegates-lambdas-and-events/csharp-delegates

A delegate is a type that represents a method with a particular signature. A variable of that type can hold any method whose parameters and return type match. You can then call the method through the variable or pass it to other code as a value.

![A PriceRule delegate type can point to Standard or Bulk or festival Apply and Quote calls whichever one it receives](../images/csharp-delegates/overview.png)

*One delegate type with several matching methods*

This lesson shows how to declare a delegate type and create and call delegate instances. You will pass behaviour into a method and look inside a delegate object to see what it stores.

---

## 1. The Problem Delegates Solve

Sometimes the caller should decide what a method does at one step.

### 1.1 A story from Raigarh

> 💡 **Step by Step**
> 
> - Pallavi sells steel bars from a rolling mill yard in Raigarh to builders across Chhattisgarh.
> - Her quote method had a long switch for standard and bulk and festival pricing.
> - Every new offer meant editing that switch and retesting every other price.
> - Her developer Tarun made the quote method accept a pricing rule as a delegate and new offers became new small methods.

### 1.2 A phone number on a card

> 💡 **Think of It Like This**
> 
> Think of a visiting card with a phone number for the person who handles pricing. You can hand the card to anyone and they can call that person without knowing who it is in advance.
> 
> **The card format is the delegate type. The number written on one card is a delegate instance pointing to a method. Dialling it is invoking the delegate.**

---

## 2. Declaring and Using a Delegate

Declare a delegate type with the `delegate` keyword and a method signature.

```csharp
delegate int PriceRule(int tonnes);

static int Standard(int tonnes) => tonnes * 52000;

PriceRule rule = Standard;
int price = rule(100);
```

### 2.1 Ways to work with a delegate

These are the basic operations.

| Action | Code | Notes |
|---|---|---|
| Create from a static method | PriceRule r = Standard; | Method group conversion |
| Create from an instance method | PriceRule r = festival.Apply; | Remembers the festival object |
| Call it | r(100) or r.Invoke(100) | Both do the same thing |
| Call it safely | r?.Invoke(100) | Skips the call when r is null |
| Pass it | Quote(250, Bulk) | The method becomes an argument |

### 2.2 Signatures must match

The method must have the same parameter types and a compatible return type. A method that takes a string or returns void cannot be stored in a PriceRule. The method name does not matter. This check happens at compile time so a delegate can never call a method with the wrong arguments. That is why delegates are called type safe function pointers.

---

## 3. What a Delegate Object Holds

A delegate is a real object that stores both the method and the object to call it on.

![The seasonal variable points to a delegate object on the heap that stores the festival object as Target and Apply as Method so calling seasonal with 200 runs festival Apply](../images/csharp-delegates/object.png)

*Inside a delegate instance*

1. Every delegate type is a class that derives from `System.MulticastDelegate`.
2. The `Target` property holds the object for an instance method and null for a static method.
3. The `Method` property describes which method will run.
4. Calling the delegate calls that method on that target with your arguments.

---

## 4. Full Demo Program

This program prices steel orders with three different rules. It needs .NET 10 or newer.

```csharp
PriceRule rule = Standard;
Console.WriteLine(rule(100));

rule = Bulk;
Console.WriteLine(rule.Invoke(100));

Console.WriteLine(Quote(250, Standard));
Console.WriteLine(Quote(250, Bulk));

var festival = new Discount(15);
PriceRule seasonal = festival.Apply;
Console.WriteLine(seasonal(200));
Console.WriteLine(seasonal.Method.Name);
Console.WriteLine(seasonal.Target == festival);

PriceRule? none = null;
Console.WriteLine(none?.Invoke(50) ?? -1);

static int Standard(int tonnes) => tonnes * 52000;
static int Bulk(int tonnes) => tonnes * 50000;
static string Quote(int tonnes, PriceRule rule) => $"{tonnes} t costs {rule(tonnes)}";

delegate int PriceRule(int tonnes);

class Discount(int percent)
{
    public int Apply(int tonnes) => tonnes * 52000 * (100 - percent) / 100;
}
```

Save it as steel.cs and run `dotnet run steel.cs` to see this output.

```plaintext
5200000
5000000
250 t costs 13000000
250 t costs 12500000
8840000
Apply
True
-1
```

1. The rule first points to Standard so 100 tonnes cost 5200000.
2. After pointing it to Bulk the same variable gives 5000000.
3. Quote receives the rule as a parameter and does not know which method it got.
4. The festival delegate stores the Discount object so its 15 percent is applied.
5. `Method.Name` prints Apply and `Target` is the festival object itself.
6. Calling a null delegate with `?.Invoke` returns null so the fallback prints minus one.

Try these changes yourself.

- Write a `Wholesale` method and pass it to Quote without changing Quote.
- Print `rule.Target` when rule points to Standard and explain the result.
- Call `none(50)` without the question mark and read the exception.

---

## 5. Common Mistakes

New delegate users trip on these.

- Calling a delegate that might be null without `?.Invoke`.
- Writing `rule = Standard()` with brackets which calls the method instead of storing it.
- Declaring a custom delegate type when Func or Action already fits.
- Forgetting that an instance method delegate keeps its target object alive.

> **Golden Rule**
> 
> Use a delegate when the caller should choose one step of the work. Check for null or use the null conditional call before invoking.

---

## 6. Interview Questions

Delegate basics are asked in most C# interviews.

| Question | Short answer |
|---|---|
| What is a delegate? | A type safe reference to a method with a given signature |
| What does a delegate object store? | The target object and the method to call |
| What is Target for a static method? | null |
| Is a delegate a value type? | No it is a class derived from MulticastDelegate |
| How do you call a delegate that might be null? | Use the null conditional ?.Invoke call |

---

## 7. Quick Revision

Remember these points.

- A delegate type describes a method signature.
- Any matching static or instance method can be stored in it.
- You can call it directly or with Invoke.
- Delegates let callers pass behaviour as a parameter.
- Each delegate remembers its method and target object.

The next lesson **Func and Action** shows the built in delegate types that cover most needs.

