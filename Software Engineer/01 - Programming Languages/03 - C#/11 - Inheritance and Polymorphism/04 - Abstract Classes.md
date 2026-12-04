# Abstract Classes

*C# › Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/csharp/module-11-inheritance-and-polymorphism/csharp-abstract-classes

An abstract class is a base class that you cannot create objects from directly. It exists to be inherited. It can hold shared code and also declare abstract members that every concrete derived class must fill in.

![The abstract class Toy cannot be created with new while WoodenHorse and Doll each fill in the abstract Cost method](../images/csharp-abstract-classes/overview.png)

*Abstract classes are completed by derived classes*

This lesson explains the `abstract` keyword on classes and members. You will build a shared billing method that relies on an abstract price. You will also learn when an abstract class is the right choice.

---

## 1. Why Abstract Classes Exist

Some base types are too general to exist on their own.

### 1.1 A story from Koppal

> 💡 **Step by Step**
> 
> - Shobha runs a workshop of painted wooden toys near Koppal and Girish writes her billing code.
> - Every toy needs a bill with GST but each kind of toy has its own way of working out the price.
> - A plain Toy object with no price made no sense yet staff kept creating one by mistake.
> - He made Toy abstract with an abstract Cost method so only real toys can be created.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a blank bill book printed for the workshop. Every page has the shop name and the GST line and the total box already printed. Only the price line is left empty for each toy.
> 
> **The printed bill book is the abstract type. The empty price line is the abstract method. Each filled page is one concrete toy type.**

---

## 2. Abstract Rules

The keyword goes on the class and on any member without a body.

| Rule | Detail |
|---|---|
| Cannot use new on it | `new Toy()` is a compile error |
| Abstract members have no body | `public abstract int Cost();` ends with a semicolon |
| Concrete derived classes must override | Missing an abstract member is a compile error |
| Can still hold normal members | Fields and properties and methods with bodies |
| Can have constructors | Usually protected and called through base |
| Abstract members are implicitly virtual | You override them with the override keyword |

A derived class that does not fill in every abstract member must itself be marked `abstract`.

---

## 3. How It Works Inside

The shared code in the abstract class can call the abstract member safely.

![Toy.Bill calls Cost then adds 12 percent GST and builds the bill text while the Cost call is dispatched to the derived version](../images/csharp-abstract-classes/template.png)

*Shared steps call the missing piece in each derived class*

1. `Bill` is written once in Toy and is the same for every toy.
2. Its first step calls `Cost` which has no body in Toy.
3. Because Cost is virtual the runtime sends the call to the real object.
4. WoodenHorse returns 400 while a doll returns its own number.
5. Bill then adds GST and builds the text the same way for all.

This pattern is called the template method. The base class fixes the steps and the derived classes supply the parts that vary.

---

## 4. Full Demo Program

This program bills three toys. It needs .NET 10 or newer to run with `dotnet run toys.cs`.

```csharp
Toy[] shelf = [new WoodenHorse(), new Doll(3), new Doll(0)];
foreach (Toy t in shelf)
{
    Console.WriteLine(t.Bill());
}
Console.WriteLine($"Toys made: {Toy.Made}");

abstract class Toy
{
    public static int Made { get; private set; }
    public string Name { get; }

    protected Toy(string name)
    {
        Name = name;
        Made++;
    }

    public abstract int Cost();

    public string Bill()
    {
        int cost = Cost();
        int gst = cost * 12 / 100;
        return $"{Name}: Rs {cost} + GST {gst} = Rs {cost + gst}";
    }
}

class WoodenHorse() : Toy("Wooden Horse")
{
    public override int Cost() => 400;
}

class Doll(int accessories) : Toy("Doll")
{
    public override int Cost() => 250 + accessories * 40;
}
```

The output is below.

```plaintext
Wooden Horse: Rs 400 + GST 48 = Rs 448
Doll: Rs 370 + GST 44 = Rs 414
Doll: Rs 250 + GST 30 = Rs 280
Toys made: 3
```

1. The array type is the abstract Toy yet every element is a concrete toy.
2. The horse costs 400 and 12 percent GST adds 48.
3. A doll with three accessories costs 250 plus 120 and integer GST is 44.
4. A plain doll costs 250 with 30 GST.
5. The protected constructor of Toy runs for each toy so Made counts 3.

Try these changes yourself.

- Write `new Toy("Test")` and read the error.
- Add a `Spinner` toy and leave out Cost to see the compile error.
- Add an abstract property `Material` and fill it in each toy.

---

## 5. Abstract Class or Interface

Both describe what derived types must provide.

| Point | Abstract class | Interface |
|---|---|---|
| Fields and constructors | Allowed | Not allowed |
| Shared code | Yes | Only through default methods |
| How many per type | One base class | Many interfaces |
| Best for | Closely related types sharing code | Abilities shared by unrelated types |

Interfaces get a full module after this one. Many real designs use both. An interface names the ability and an abstract class gives a handy starting point that implements it.

---

## 6. Common Mistakes

Watch for these.

- Giving an abstract member a body which does not compile.
- Making a constructor public on an abstract class when protected says more.
- Using an abstract class when there is no shared code and an interface would be enough.
- Forgetting the `abstract` keyword on a derived type that leaves a member unfilled.

> **Golden Rule**
> 
> Put the steps that never change in the abstract class and leave only the varying parts as `abstract` members.

---

## 7. Interview Questions

These come up often.

| Question | Short answer |
|---|---|
| Can you create an object of an abstract class? | No. Only of a derived type that fills every gap |
| Can an abstract class have a constructor? | Yes. Derived classes call it through base |
| Must an abstract class have abstract members? | No. It may have none |
| What must a concrete derived class do? | Override every abstract member |
| What is the template method pattern? | A base method fixes the steps and derived classes fill the gaps |

---

## 8. Quick Revision

Remember these points.

- An abstract class cannot be created with `new`.
- Abstract members have no body and must be overridden.
- Abstract classes can still hold fields and constructors and normal methods.
- Shared steps can call abstract members safely.
- Choose an interface when there is no shared code.

The next lesson **Sealed Classes** shows how to stop a class from being inherited or a method from being overridden again.

