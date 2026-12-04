# Implementing Multiple Interfaces

*C# › Interfaces*

Source: https://algorithmxlr8.io/languages/csharp/module-12-interfaces/csharp-implementing-multiple-interfaces

A C# class can inherit from only one base class but it can implement as many interfaces as it needs. Each interface adds one ability to the type. Callers can then use the object through whichever ability they care about.

![FarmDrone implements four interfaces IFlyer with Fly and ISprayer with Spray and ILogger and IReport which both have Write](../images/csharp-implementing-multiple-interfaces/overview.png)

*One class can keep several contracts*

This lesson shows how to list several interfaces on one type. You will view the same object through different interface variables. You will also solve a name clash with explicit interface implementation.

---

## 1. Why Multiple Interfaces

Real objects usually have more than one ability. Single inheritance alone cannot describe them well.

### 1.1 A story from Mahbubnagar

> 💡 **Step by Step**
> 
> - Madhavi runs a drone spraying service for farms near Mahbubnagar and Srinivas writes the drone software.
> - The flight module only needed to fly the drone and the spray module only needed to spray.
> - One big Drone base class forced every module to know every detail of the drone.
> - He split the abilities into small interfaces and the drone class implements all of them.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a person who holds a driving licence and a first aid certificate and a cooking certificate. A transport company sees a driver while a school sees a first aider. It is the same person each time.
> 
> **Each certificate is an interface type. The person is the object. Each employer looking through one certificate is a variable of one interface type.**

---

## 2. Listing Several Interfaces

Separate the interface names with commas after the colon.

| Rule | Detail |
|---|---|
| Order in the list | A base class must come first and interfaces follow |
| Every member | The class must implement every member of every interface |
| Shared member | One public method can satisfy two interfaces with the same signature |
| Different meanings | Use explicit implementation to give each interface its own version |
| Interface inheritance | An interface can extend other interfaces with a colon |

Small focused interfaces are easier to implement and easier to fake in tests. This idea is the interface segregation principle. A logging helper should not need to know how a drone flies. A test for the spray module should be able to pass a tiny fake sprayer without building a whole drone.

---

## 3. Many Views of One Object

Each interface variable shows only part of the object. The object itself never changes when you look at it through a different contract.

![An IFlyer variable sees only Fly and an ISprayer variable sees only Spray and an IReport variable sees the explicit Write yet all point to one FarmDrone object](../images/csharp-implementing-multiple-interfaces/views.png)

*Each interface is a different view of the same object*

1. `IFlyer f = drone` copies the reference and allows only Fly.
2. `ISprayer s = drone` points to the same object and allows only Spray.
3. Changes through either view land in the same fields.
4. The `is` operator tells you which abilities an object has.

### 3.1 Explicit interface implementation

ILogger and IReport both declare `Write(string)` but they mean different things here. Writing `void IReport.Write(string text)` creates a version reached only through an IReport reference. It has no access modifier and cannot be called on a FarmDrone variable directly. Explicit implementation is also handy when a member makes sense only in one context and you want to keep the public surface of the class small.

---

## 4. Full Demo Program

This program flies and sprays with one farm drone. It needs .NET 10 or newer to run with `dotnet run drone.cs`.

```csharp
var drone = new FarmDrone("KD7");
drone.Fly(40);
drone.Spray(3);
Console.WriteLine(drone.Status());

IFlyer f = drone;
ISprayer s = drone;
f.Fly(20);
s.Spray(2);
Console.WriteLine(drone.Status());

ILogger log = drone;
log.Write("check");
drone.Write("direct");
((IReport)drone).Write("report");

object o = drone;
Console.WriteLine($"{o is IFlyer} {o is ISprayer} {o is IChargeable}");

interface IFlyer
{
    void Fly(int metres);
}

interface ISprayer
{
    void Spray(int litres);
}

interface IChargeable
{
    int Battery { get; }
}

interface ILogger
{
    void Write(string text);
}

interface IReport
{
    void Write(string text);
}

class FarmDrone(string id) : IFlyer, ISprayer, ILogger, IReport
{
    private int height;
    private int sprayed;

    public void Fly(int metres) => height += metres;

    public void Spray(int litres) => sprayed += litres;

    public string Status() => $"{id} at {height} m sprayed {sprayed} L";

    public void Write(string text) => Console.WriteLine($"log: {text}");

    void IReport.Write(string text) => Console.WriteLine($"report: {text}");
}
```

The output is below.

```plaintext
KD7 at 40 m sprayed 3 L
KD7 at 60 m sprayed 5 L
log: check
log: direct
report: report
True True False
```

1. Direct calls lift the drone to 40 metres and spray 3 litres.
2. Calls through IFlyer and ISprayer change the same object to 60 metres and 5 litres.
3. ILogger and a direct call both reach the public Write which prints log.
4. Casting to IReport reaches the explicit version which prints report.
5. The drone is a flyer and a sprayer but not chargeable so the last value is False.

Try these changes yourself.

- Implement IChargeable with a Battery property and check the last line again.
- Make IReport.Write public and read the compiler error.
- Create `interface IFarmDrone : IFlyer, ISprayer` and use it as one variable type.

---

## 5. Common Mistakes

These are typical with several interfaces.

- Building one huge interface instead of several small ones.
- Expecting an explicit member to show up on the class variable.
- Adding an access modifier to an explicit member.
- Putting interfaces before the base class in the list.

> **Golden Rule**
> 
> Give each interface one clear ability. Let a class combine the abilities it really has.

---

## 6. Interview Questions

These test practical design knowledge.

| Question | Short answer |
|---|---|
| Can a class implement several interfaces? | Yes. As many as it needs |
| What if two interfaces have the same method? | One public method can serve both or use explicit implementation |
| How do you call an explicit member? | Through a variable or cast of that interface type |
| What is the interface segregation principle? | Clients should not depend on members they do not use |
| Can an interface inherit another interface? | Yes. It can extend several |

---

## 7. Quick Revision

Remember these points.

- List interfaces after the base class with commas.
- Implement every member of every listed contract.
- Interface variables give different views of one object.
- Explicit implementation separates clashing members.
- Prefer many small interfaces over one large one.

The next lesson **Default Interface Methods** shows how interfaces can carry method bodies since C# 8.

