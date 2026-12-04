# Default Interface Methods

*C# › Interfaces*

Source: https://algorithmxlr8.io/languages/csharp/module-12-interfaces/csharp-default-interface-methods

Since C# 8 an interface member can carry a default body. A class that implements the interface gets that behaviour for free unless it writes its own version. This lets library authors add new members to an interface without breaking every class that already implements it.

![IShop version 2 adds a Greet member with a default body to version 1 so the old SpiceShop class still compiles unchanged](../images/csharp-default-interface-methods/overview.png)

*A default body lets an interface grow safely*

This lesson shows how to write default interface members and when they run. You will see that a default member needs a reference of the interface type. You will also meet static members inside interfaces.

---

## 1. Why Default Methods Exist

Adding a member to a published interface used to break every implementer.

### 1.1 A story from Malappuram

> 💡 **Step by Step**
> 
> - Sameera runs a marketplace app for shops in Malappuram and Faisal maintains its shared IShop contract.
> - Forty shop classes from different vendors already implemented IShop.
> - The team wanted every shop to greet customers but adding a plain Greet member would break all forty.
> - Faisal added Greet with a default body so old shops work and the fish market writes its own greeting.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a market association that adds a new rule saying every shop must greet visitors. To be fair it also hands every shop a standard welcome board. Shops that want a special greeting can put up their own board instead.
> 
> **The new rule is the new interface member. The standard welcome board is the default body. A shop's own board is the class writing its own version.**

---

## 2. Writing Default Members

Give the interface member a body just like a method in any class body.

| Member kind | Example in IShop | Allowed since |
|---|---|---|
| Default method | `string Greet(string customer) => ...` | C# 8 |
| Default property | `int TaxPercent => 5;` | C# 8 |
| Static property or method | `static string Currency => "INR";` | C# 8 |
| Static abstract member | Used for generic maths over many types | C# 11 |

- An interface still cannot hold instance fields so defaults work only with other members.
- Default bodies can call other interface members like `Name` and `TaxPercent`.
- A class replaces a default by writing a public member with the same signature.

---

## 3. Which Version Runs

A call through the interface checks the class first. The default body is only a fallback.

![A call to Greet through IShop runs the class version when the class writes one like FishMarket and runs the interface default when it does not like SpiceShop](../images/csharp-default-interface-methods/resolve.png)

*The class version wins and the default fills the gap*

1. The runtime looks for an implementation in the real type of the object.
2. FishMarket writes Greet so its own greeting runs.
3. SpiceShop writes nothing so the default body from IShop runs.
4. Inside the default body `TaxPercent` is also dispatched so FishMarket's 12 percent is used.

### 3.1 Only through the interface

A default member is not inherited by the implementing type. With a `SpiceShop` variable you cannot call Greet at all. You must use an `IShop` variable or cast to the interface first. This rule keeps the public surface of existing classes unchanged when a library adds a default member. Code that used those classes before keeps compiling exactly as it did.

---

## 4. Full Demo Program

This program greets customers at two shops. It needs .NET 10 or newer to run with `dotnet run shops.cs`.

```csharp
IShop a = new SpiceShop();
IShop b = new FishMarket();
Console.WriteLine(a.Greet("Anwar"));
Console.WriteLine(b.Greet("Anwar"));
Console.WriteLine(a.PriceWithTax(200));
Console.WriteLine(b.PriceWithTax(200));
Console.WriteLine(IShop.Currency);

var shop = new SpiceShop();
Console.WriteLine(shop.Name);
Console.WriteLine(((IShop)shop).Greet("Nasreen"));

interface IShop
{
    static string Currency => "INR";

    string Name { get; }

    int TaxPercent => 5;

    string Greet(string customer) => $"Welcome {customer} to {Name}";

    int PriceWithTax(int price) => price + price * TaxPercent / 100;
}

class SpiceShop : IShop
{
    public string Name => "Malabar Spices";
}

class FishMarket : IShop
{
    public string Name => "Harbour Fish";

    public int TaxPercent => 12;

    public string Greet(string customer) => $"Fresh catch today {customer}";
}
```

The output is below.

```plaintext
Welcome Anwar to Malabar Spices
Fresh catch today Anwar
210
224
INR
Malabar Spices
Welcome Nasreen to Malabar Spices
```

1. SpiceShop uses the default Greet which reads its Name.
2. FishMarket writes its own Greet so the default is skipped.
3. The default PriceWithTax adds 5 percent for the spice shop to give 210.
4. For the fish market the same default reads TaxPercent of 12 and gives 224.
5. `IShop.Currency` is a static member reached through the interface name.
6. A SpiceShop variable reads Name but needs a cast to reach Greet.

Try these changes yourself.

- Call `shop.Greet("Nasreen")` on the class variable and read the error.
- Remove TaxPercent from FishMarket and predict its price.
- Add a default method `Closing()` and call it on both shops.

---

## 5. Common Mistakes

These cause confusion with default members.

- Expecting a default member to be callable on a class variable.
- Trying to add instance fields to an interface to support a default body.
- Using defaults to turn an interface into an abstract class with lots of logic.
- Forgetting that a class member must be public to replace a default body.

> **Golden Rule**
> 
> Use default members to evolve an interface safely. Keep heavy shared logic in classes. A default body should be short and should work for almost every implementer.

---

## 6. Interview Questions

A modern C# topic that interviewers like.

| Question | Short answer |
|---|---|
| What is a default interface method? | An interface member with a body that implementers get automatically |
| Why were they added in C# 8? | To add members to interfaces without breaking existing classes |
| Can you call a default member on a class variable? | No. Cast to the interface first |
| Can interfaces have fields now? | No instance fields. Static members are allowed |
| How does a class replace a default? | By writing its own public member with the same signature |

---

## 7. Quick Revision

Remember these points.

- Interface members can have default bodies since C# 8.
- A class version always wins over the default body.
- Default members need an IShop style reference to be called.
- Interfaces may hold static members but no instance fields.
- Defaults let a published interface grow without breaking code.

The next lesson **IComparable and IEquatable** covers two built in interfaces for sorting and comparing your own types.

