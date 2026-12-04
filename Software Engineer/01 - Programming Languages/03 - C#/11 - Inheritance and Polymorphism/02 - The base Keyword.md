# The base Keyword

*C# › Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/csharp/module-11-inheritance-and-polymorphism/csharp-the-base-keyword

The `base` keyword lets a derived class reach the members of its parent type. You use it in two places. After a constructor header it calls a base constructor and inside a method it calls the base version of a member.

![Code in Supervisor uses base with arguments to call the Worker constructor and base.Describe to call the Worker version of Describe](../images/csharp-the-base-keyword/overview.png)

*base reaches up to the parent class*

This lesson shows how to pass values to a base constructor and in what order constructors run. You will extend a base method by calling it first and adding to its result. You will also see the error you get when a base constructor is never called.

---

## 1. Why base Exists

A derived class must set up its base part and often wants to reuse base behaviour.

### 1.1 A story from Kishanganj

> 💡 **Step by Step**
> 
> - Nusrat manages workers at a tea garden near Kishanganj and Imran writes the payroll app.
> - A Supervisor class derived from Worker but the Worker constructor needed a name and a wage.
> - His Supervisor constructor did not pass them and the code refused to compile.
> - Adding `: base(name, dailyWage)` fixed it and `base.Describe()` let him reuse the worker text.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a building with a ground floor and a first floor added later. The builder of the first floor must first make sure the ground floor is complete. He can also reuse the ground floor staircase and extend it upward.
> 
> **The ground floor is the base part. Finishing it first is the base constructor call. Reusing and extending the staircase is calling a base method and adding to it.**

---

## 2. Calling a Base Constructor

Write `: base(arguments)` after the derived constructor's parameter list.

| Situation | What happens |
|---|---|
| You write `: base(name, wage)` | That base constructor runs with those values |
| You write nothing and the base has an empty constructor | The empty base constructor runs on its own |
| You write nothing and the base has none empty | Compile error CS7036 |
| You write `: this(...)` | Another constructor of the same class runs first |

This code fails because Worker has no constructor without parameters and nothing is passed up.

```csharp
class Supervisor : Worker
{
    public Supervisor(string name)
    {
    }
}
```

---

## 3. Constructor Order

The base part is always built before the derived part.

![Creating a Supervisor passes arguments up so the Worker constructor runs first and then the Supervisor constructor before the object is ready while a missing base call gives error CS7036](../images/csharp-the-base-keyword/order.png)

*The base constructor body runs before the derived body*

1. The arguments of `: base(...)` are worked out first.
2. The Worker constructor body runs and sets the base fields.
3. The derived constructor body runs and can safely use those base fields.
4. For deeper chains the order goes from the top of the hierarchy down.

One detail surprises people. Field initialisers of the derived class run before the base constructor. Constructor bodies still run base first. So never call a method from a base constructor that depends on derived fields set in the derived constructor body. Those fields are still at their default values at that moment.

---

## 4. Calling a Base Member

Inside a derived class `base.Member` means the version written in the parent type.

- It is most useful when the derived class replaces a method but still wants the original behaviour.
- `base.Describe() + " and leads 12"` extends the base text instead of rewriting it.
- You cannot use `base` inside a static method.
- `base` reaches only one level up to the direct parent.

The demo marks Describe as `virtual` in Worker and `override` in Supervisor. The next lesson explains those two keywords in depth.

---

## 5. Full Demo Program

This program builds tea garden staff records. It needs .NET 10 or newer to run with `dotnet run garden.cs`.

```csharp
var w = new Worker("Asif", 400);
var s = new Supervisor("Rubina", 650, 12);
Console.WriteLine(w.Describe());
Console.WriteLine(s.Describe());
Console.WriteLine($"Weekly pay {s.WeeklyPay()}");

class Worker
{
    public string Name { get; }
    public int DailyWage { get; }

    public Worker(string name, int dailyWage)
    {
        Name = name;
        DailyWage = dailyWage;
        Console.WriteLine($"Worker ctor for {name}");
    }

    public virtual string Describe() => $"{Name} earns Rs {DailyWage} a day";

    public int WeeklyPay() => DailyWage * 6;
}

class Supervisor : Worker
{
    public int TeamSize { get; }

    public Supervisor(string name, int dailyWage, int teamSize) : base(name, dailyWage)
    {
        TeamSize = teamSize;
        Console.WriteLine($"Supervisor ctor for {name}");
    }

    public override string Describe() => base.Describe() + $" and leads {TeamSize}";
}
```

The output is below.

```plaintext
Worker ctor for Asif
Worker ctor for Rubina
Supervisor ctor for Rubina
Asif earns Rs 400 a day
Rubina earns Rs 650 a day and leads 12
Weekly pay 3900
```

1. Creating Asif runs only the Worker constructor.
2. Creating Rubina runs the Worker constructor first and then the Supervisor constructor.
3. Asif uses the plain Worker description.
4. Rubina's Describe calls `base.Describe()` and adds her team size.
5. `WeeklyPay` is inherited so the supervisor gets 650 times 6 which is 3900.

Try these changes yourself.

- Remove `: base(name, dailyWage)` and read the error.
- Add an empty Worker constructor and see the error go away.
- Remove `base.` from the Describe override and predict what happens.

---

## 6. Common Mistakes

These cause most base keyword confusion.

- Forgetting to pass required values to the base constructor.
- Calling a method without `base.` inside its own override and causing endless recursion.
- Expecting `base.base` to reach two levels up.
- Repeating base set up work in the derived constructor.

> **Golden Rule**
> 
> Let the base constructor set up base data and the derived constructor set up only what it adds. Use base.Member to extend behaviour and never to copy it.

---

## 7. Interview Questions

Common questions on this topic.

| Question | Short answer |
|---|---|
| What does : base(...) do? | Calls a specific base class constructor |
| Which constructor body runs first? | The one in the base class |
| What if the base has no parameterless constructor? | The derived constructor must call base with arguments |
| What does base.Method() call? | The version of the method in the direct base class |
| Can you use base in a static method? | No. There is no instance |

---

## 8. Quick Revision

Remember these points.

- `: base(...)` passes values to a base constructor.
- Base constructor bodies run before derived ones.
- Missing a needed base call is error CS7036.
- `base.Member` reaches the direct base version.
- Extend base behaviour instead of copying it.

The next lesson **Virtual and Override** shows how derived classes replace base methods and how the runtime picks which version to call.

