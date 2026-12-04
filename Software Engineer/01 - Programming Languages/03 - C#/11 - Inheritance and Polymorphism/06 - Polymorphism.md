# Polymorphism

*C# › Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/csharp/module-11-inheritance-and-polymorphism/csharp-polymorphism

Polymorphism means one call can work with many forms of an object. Code written against a base type calls a method and each derived object answers in its own way. It is the main payoff of inheritance and overriding.

![A loop calls p.Fee on every Payment and the runtime runs the Cash or Upi or Card version so the same call gives different fees](../images/csharp-polymorphism/overview.png)

*One call with many forms*

This lesson separates compile time and run time polymorphism. You will process a list of different payments through one base type. You will also use pattern matching and the `as` operator to work with a specific type safely.

---

## 1. Why Polymorphism Matters

Without it every new type forces changes to old code.

### 1.1 A story from Lakhimpur

> 💡 **Step by Step**
> 
> - Shalini runs a farm equipment shop in Lakhimpur and Aman writes the billing counter app.
> - Customers pay by cash or UPI or card and card payments carry a 2 percent fee.
> - His first version had an if chain on the payment type in every report and every report broke when he added UPI.
> - He moved the fee into each payment class and the reports now just call `p.Fee()`.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a teacher who says please introduce yourself to a class of students. Every student hears the same request. Each one answers with a different name and town.
> 
> **The request is the method call on the base type. Each student is a derived object. Each answer is that object's own override.**

---

## 2. Two Kinds of Polymorphism

C# supports polymorphism at two different moments.

![At compile time the compiler picks the int overload for the call with 10 while at run time the runtime picks the Card override for p.Fee](../images/csharp-polymorphism/kinds.png)

*Compile time and run time polymorphism*

| Kind | Also called | Mechanism | Decided |
|---|---|---|---|
| Compile time | Static polymorphism | Method overloading | By the compiler from argument types |
| Run time | Dynamic polymorphism | virtual and override | By the runtime from the real object |

When people say polymorphism in an interview they usually mean the run time kind. It lets a variable of a base type stand in for any derived type.

---

## 3. Working with Base Type Collections

A list of the base type can hold every derived type.

1. Declare the list as `List<Payment>` and add Cash and Upi and Card objects.
2. Loop with a `Payment` variable and call shared members like `Fee` and `Receipt`.
3. Each call runs the right override without any type checks.
4. Adding a new payment type needs a new class and no change to the loop.

That last point is the open closed principle. Code is open to new types and closed to edits.

### 3.1 Getting back to a specific type

- `p is Upi u` checks the type and gives a typed variable when it matches.
- A switch expression can match on type and add a `when` condition.
- `p as Card` returns the object as a Card or `null` if it is not one.
- A direct cast `(Card)p` throws InvalidCastException when the type is wrong.

Use type checks only for data that truly belongs to one type such as a UPI id. Shared behaviour should stay in overrides.

---

## 4. Full Demo Program

This program collects three kinds of payments. It needs .NET 10 or newer to run with `dotnet run pay.cs`.

```csharp
List<Payment> payments = [new Cash(500), new Upi(1200, "ramesh@bank"), new Card(2000)];
int total = 0;
foreach (Payment p in payments)
{
    Console.WriteLine(p.Receipt());
    total += p.Amount + p.Fee();
}
Console.WriteLine($"Collected with fees: {total}");

foreach (Payment p in payments)
{
    string note = p switch
    {
        Upi u => $"UPI id {u.Id}",
        Card c when c.Amount > 1000 => "Big card payment",
        _ => "No extra note",
    };
    Console.WriteLine(note);
}

Card? maybe = payments[1] as Card;
Console.WriteLine(maybe is null ? "Second payment is not a card" : "Card");
Console.WriteLine(Calc.Of(10));
Console.WriteLine(Calc.Of(10.5));

abstract class Payment(int amount)
{
    public int Amount { get; } = amount;
    public virtual int Fee() => 0;
    public string Receipt() => $"{GetType().Name} Rs {Amount} fee {Fee()}";
}

class Cash(int amount) : Payment(amount) { }

class Upi(int amount, string id) : Payment(amount)
{
    public string Id { get; } = id;
}

class Card(int amount) : Payment(amount)
{
    public override int Fee() => Amount * 2 / 100;
}

static class Calc
{
    public static string Of(int x) => $"int overload {x}";
    public static string Of(double x) => $"double overload {x}";
}
```

The output is below.

```plaintext
Cash Rs 500 fee 0
Upi Rs 1200 fee 0
Card Rs 2000 fee 40
Collected with fees: 3740
No extra note
UPI id ramesh@bank
Big card payment
Second payment is not a card
int overload 10
double overload 10.5
```

1. Receipt is written once in Payment and calls the virtual Fee of each real object.
2. Only Card overrides Fee so it charges 2 percent of 2000 which is 40.
3. The total adds every amount and fee to reach 3740.
4. The switch expression reads the UPI id and flags the large card payment.
5. `as Card` on the UPI payment returns null so no cast error happens.
6. The two Calc.Of calls show compile time polymorphism through overloads.

Try these changes yourself.

- Add a `Cheque` payment with a flat fee of 10 and run the same loops.
- Replace `as Card` with a direct cast and read the exception.
- Override Fee in Upi to return 0 explicitly and confirm nothing changes.

---

## 5. Common Mistakes

These undo the benefits of polymorphism.

- Writing long if chains on type instead of overriding a method.
- Casting without checking and crashing on the wrong type.
- Creating derived classes that break the promises of the base type.
- Forgetting `virtual` so a base call never reaches the derived version.

> **Golden Rule**
> 
> Put behaviour that differs by type into overrides. Callers should work with the base type and never need to ask which type they hold.

---

## 6. Interview Questions

This is one of the four pillars of OOP.

| Question | Short answer |
|---|---|
| What is polymorphism? | One interface used for many forms of objects |
| What are the two kinds in C#? | Compile time through overloading and run time through overriding |
| What does the as operator return on a wrong type? | null instead of throwing |
| What is the Liskov substitution principle? | A derived object must work anywhere the base object is expected |
| How does polymorphism support the open closed principle? | New types can be added without changing calling code |

---

## 7. Quick Revision

Remember these points.

- Polymorphism lets one call behave differently per object.
- Overloading is compile time and overriding is run time.
- Base type lists can hold every derived type.
- Use is and switch patterns and as for safe type checks.
- Keep shared behaviour in overrides instead of type checks.

The next lesson **The object Class** looks at the root type every class inherits and its members such as ToString and Equals.

