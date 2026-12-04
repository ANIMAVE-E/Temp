# Virtual and Override

*C# › Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/csharp/module-11-inheritance-and-polymorphism/csharp-virtual-and-override

A `virtual` method in a base class is one that derived classes are allowed to replace. A derived class replaces it by writing an `override` with the same signature. At run time C# calls the version that belongs to the real object and not the one named by the variable type.

![A call to Cost through a Shipment variable is sent by the runtime to Shipment.Cost or Express.Cost depending on the real object](../images/csharp-virtual-and-override/overview.png)

*The real object decides which version runs*

This lesson shows how to mark methods and properties as virtual and how to override them. You will see how the runtime picks the version to call. You will also compare override with the `new` modifier which only hides a method.

---

## 1. Why Virtual Methods Exist

Derived classes often need the same operation to behave a little differently.

### 1.1 A story from Kolar

> 💡 **Step by Step**
> 
> - Usha runs a courier counter in Kolar and Prakash writes the pricing code.
> - Standard parcels cost 20 rupees per kilo and express parcels add a flat 100.
> - His first version checked the type of every parcel with a long chain of if checks.
> - He made `Cost` virtual and let Express override it so each parcel prices itself.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a manager who says calculate your charge to every counter clerk in the morning. Each clerk follows the shop's standard rule unless their counter has its own rule card. The manager does not need to know which clerk has a card.
> 
> **The standard rule is the virtual method. A counter's own rule card is the override. The manager speaking to any clerk is a call through a base class variable.**

---

## 2. Writing virtual and override

Both keywords go in the method or property header.

| Keyword | Where | Meaning |
|---|---|---|
| `virtual` | Base class | Derived classes may replace this member |
| `override` | Derived class | This replaces the inherited virtual member |
| `new` | Derived class | This hides the inherited member without replacing it |
| `base.Cost()` | Inside an override | Runs the replaced base version |

- An override must match the name and parameters and return type of the virtual member.
- It must keep the same access level such as `public`.
- You cannot override a method that is not marked virtual or abstract or override.
- Properties like `Label` can be virtual and overridden too.

---

## 3. How the Runtime Picks a Version

A call to a virtual member is resolved while the program runs.

1. Every class has a hidden method table that lists which code runs for each virtual member.
2. An override puts the derived code into its own class's table in place of the base entry.
3. A call through any variable looks up the table of the real object.
4. So a Shipment variable holding an Express object runs `Express.Cost`.

This is called dynamic dispatch. Non virtual methods are chosen at compile time from the variable type instead.

### 3.1 override compared with new

The `new` modifier creates a separate method with the same name. It does not touch the method table.

![With override a base variable calling Cost runs the Express version while with new in Fragile a base variable still runs the Shipment version](../images/csharp-virtual-and-override/hide.png)

*override replaces while new only hides*

Through a Fragile variable you get the new method. Through a Shipment variable you still get the base method. That split is rarely what you want and is a common source of bugs.

---

## 4. Full Demo Program

This program prices three kinds of parcels. It needs .NET 10 or newer to run with `dotnet run ship.cs`.

```csharp
Shipment[] list = [new Shipment(10), new Express(10), new Fragile(10)];
foreach (Shipment s in list)
{
    Console.WriteLine($"{s.GetType().Name,-8} via base var: {s.Cost()}");
}

var f = new Fragile(10);
Console.WriteLine($"Fragile via Fragile var: {f.Cost()}");
Express e = new Express(4);
Console.WriteLine($"{e.Label} costs {e.Cost()}");

class Shipment(int kg)
{
    public int Kg { get; } = kg;
    public virtual string Label => "Standard";
    public virtual int Cost() => Kg * 20;
}

class Express(int kg) : Shipment(kg)
{
    public override string Label => "Express";
    public override int Cost() => base.Cost() + 100;
}

class Fragile(int kg) : Shipment(kg)
{
    public new int Cost() => Kg * 50;
}
```

The output is below.

```plaintext
Shipment via base var: 200
Express  via base var: 300
Fragile  via base var: 200
Fragile via Fragile var: 500
Express costs 180
```

1. A standard 10 kg parcel costs 10 times 20 which is 200.
2. Express overrides Cost so the same base variable gives 200 plus 100.
3. Fragile only hides Cost so a base variable still gets 200.
4. Through a Fragile variable the hiding method runs and gives 10 times 50.
5. A 4 kg express parcel shows the overridden Label and costs 80 plus 100.

Try these changes yourself.

- Change `new` to `override` in Fragile and predict the third line.
- Remove `virtual` from Shipment.Cost and read the error in Express.
- Override `Label` in Fragile to return Handle With Care.

---

## 5. Common Mistakes

These cause the most confusion.

- Forgetting `virtual` in the base so the derived method cannot override.
- Using `new` by accident and getting different results through different variables.
- Ignoring the compiler warning that a member hides an inherited member.
- Calling a virtual method from a base constructor before derived fields are filled.

> **Golden Rule**
> 
> Use override when a derived class must change behaviour. Treat the hides inherited member warning as a bug until you are sure.

---

## 6. Interview Questions

A favourite area for OOP interviews.

| Question | Short answer |
|---|---|
| What does virtual mean? | Derived classes may override this member |
| What is the difference between override and new? | override replaces the method for all callers while new only hides it |
| Which version runs through a base variable? | The version of the real object for virtual members |
| Are C# methods virtual by default? | No. Unlike Java you must mark them virtual |
| What is dynamic dispatch? | Choosing the method at run time from the real object type |

---

## 7. Quick Revision

Keep these points ready.

- Mark replaceable members `virtual` in the base.
- Replace them with `override` in each derived type.
- The real object type decides which override runs.
- `new` hides a member and does not replace it.
- C# methods are not virtual unless you say so.

The next lesson **Abstract Classes** shows base classes that cannot be created and members that every derived class must override.

