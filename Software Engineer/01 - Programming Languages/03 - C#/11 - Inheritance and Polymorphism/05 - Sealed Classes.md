# Sealed Classes

*C# › Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/csharp/module-11-inheritance-and-polymorphism/csharp-sealed-classes

The `sealed` keyword stops inheritance. A sealed class can never act as a parent type. A `sealed override` lets a class replace a virtual method while stopping any further class from replacing it again.

![Embroidery seals its override of Price so MirrorWork keeps it while BandhaniSaree is a sealed class and FakeSaree cannot derive from it](../images/csharp-sealed-classes/overview.png)

*sealed stops inheritance at a chosen point*

This lesson shows both uses of `sealed` and the reasons to use them. You will see which types in .NET are sealed already. You will also learn how sealing can help the JIT make calls faster.

---

## 1. Why Sealing Exists

Some classes are complete and should not be changed by inheritance.

### 1.1 A story from Kutch

> 💡 **Step by Step**
> 
> - Mamta sells Kutch embroidery and Bandhani sarees online and Harish maintains the shop code.
> - Bandhani pricing follows a fixed rule agreed with the artisans' group.
> - A new developer derived from the Bandhani class and overrode the price for a sale which broke that rule.
> - Harish sealed the class so its pricing can never be changed through inheritance.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a recipe card for a famous family sweet that is laminated and signed. Other cooks can make the sweet exactly as written. Nobody can write a new version on top of that card.
> 
> **The laminated card is a sealed type. Making the sweet is creating objects. Writing a new version on the card would be inheriting and that is blocked.**

---

## 2. Two Ways to Seal

You can seal a whole class or a single override. Seal a whole class when nothing about it should change. Seal one override when a middle class has finished a rule but other parts of it may still be extended.

| Form | Effect | Example |
|---|---|---|
| `sealed class` | No class may derive from it | `BandhaniSaree` |
| `sealed override` | Derived classes may not override that member again | `Embroidery.Price` |

Both errors below are caught at compile time.

```csharp
class FakeSaree : BandhaniSaree
{
}

class MirrorWork2 : Embroidery
{
    public override int Price() => 0;
}
```

- `FakeSaree` fails because its base class is sealed.
- `MirrorWork2` fails because Price was sealed in Embroidery.
- `sealed` works only with `override` on members and never on a plain virtual member.

### 2.1 Types that are sealed already

Many .NET types are sealed. `string` is sealed so no one can create a fake string that breaks its rules. Static classes are sealed and abstract at the same time. Record structs and all structs can never be inherited either.

---

## 3. Sealing and Performance

Sealing also gives the JIT compiler extra information.

![An open virtual call loads the object and looks up the method table before jumping while a call on a sealed type knows the exact method and can be direct or inlined](../images/csharp-sealed-classes/jit.png)

*Sealed types let the JIT skip the method table lookup*

1. A virtual call normally looks up the method table of the real object.
2. When the variable type is sealed the JIT knows no other override can exist.
3. It can then call the method directly or even inline its body.
4. Type checks like `is BandhaniSaree` also become cheaper.

The gain is small per call but adds up in hot code. The .NET code analyser rule CA1852 suggests sealing internal classes that nothing derives from. Many teams now seal every new class by default and remove the keyword only when a real need for a derived class appears. This keeps designs simple and makes the intent of each class obvious to readers.

---

## 4. Full Demo Program

This program prices three Kutch crafts and prints whether each type is sealed. It needs .NET 10 or newer to run with `dotnet run crafts.cs`.

```csharp
Craft[] items = [new Embroidery(1200), new MirrorWork(1500), new BandhaniSaree(2000)];
foreach (Craft c in items)
{
    Console.WriteLine($"{c.GetType().Name}: {c.Price()} | sealed {c.GetType().IsSealed}");
}
Console.WriteLine(typeof(string).IsSealed);
Console.WriteLine(typeof(Craft).IsSealed);

class Craft(int basePrice)
{
    protected int BasePrice { get; } = basePrice;
    public virtual int Price() => BasePrice;
}

class Embroidery(int basePrice) : Craft(basePrice)
{
    public sealed override int Price() => BasePrice + 300;
}

class MirrorWork(int basePrice) : Embroidery(basePrice)
{
    public int Mirrors => 40;
}

sealed class BandhaniSaree(int basePrice) : Craft(basePrice)
{
    public override int Price() => BasePrice * 2;
}
```

The output below shows the prices and the sealed flag for each craft type.

```plaintext
Embroidery: 1500 | sealed False
MirrorWork: 1800 | sealed False
BandhaniSaree: 4000 | sealed True
True
False
```

1. Embroidery adds 300 to its base of 1200 to give 1500.
2. MirrorWork inherits the sealed Price from Embroidery so 1500 becomes 1800.
3. BandhaniSaree doubles 2000 and is the only sealed type of the three.
4. `IsSealed` reads the flag through reflection and shows string is sealed.
5. Craft itself is open so it reports False.

Try these changes yourself.

- Add the FakeSaree class and read the compiler error.
- Remove `sealed` from Embroidery.Price and override it in MirrorWork.
- Mark Craft as sealed and see which classes stop compiling.

---

## 5. Common Mistakes

Avoid these.

- Sealing a public library class that users reasonably want to extend.
- Writing `sealed` on a member that is not an override.
- Expecting a sealed class to stop callers from creating objects of it.
- Forgetting that sealing a class later breaks every class that derived from it.

> **Golden Rule**
> 
> Seal classes that are not designed for inheritance. Opening a sealed class later is easy while sealing an open one breaks other people's code.

---

## 6. Interview Questions

These come up in OOP rounds.

| Question | Short answer |
|---|---|
| What does a sealed class prevent? | Any other class from inheriting it |
| What is a sealed override? | An override that derived classes cannot override again |
| Is string sealed? | Yes |
| Can you create objects of a sealed class? | Yes. Sealing only blocks inheritance |
| How does sealing help performance? | The JIT can call methods directly without a table lookup |

---

## 7. Quick Revision

Keep these points ready.

- `sealed class` blocks all inheritance from that type.
- `sealed override` blocks further overriding of one member.
- Structs and static classes and string cannot be inherited.
- Sealing lets the JIT skip virtual lookups.
- Seal by default when a class is not designed as a base.

The next lesson **Polymorphism** brings inheritance and overriding together to let one piece of code work with many types.

