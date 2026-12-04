# Access Modifiers

*C# › Classes and Objects*

Source: https://algorithmxlr8.io/languages/csharp/module-10-classes-and-objects/csharp-access-modifiers

Access modifiers decide which code is allowed to see each type and member. C# has `public` and `private` and `protected` and `internal` plus two combined forms. Choosing them well keeps the inside of a class safe from careless outside code.

![Access widens from private for the same class to protected for derived classes to internal for the whole assembly to public for any code](../images/csharp-access-modifiers/overview.png)

*Each access modifier opens the door a little wider*

This lesson explains every access level and the defaults you get when you write none. You will see which code can reach each member in a small program. You will also learn the habit of starting private and opening up only when needed.

---

## 1. Why Access Modifiers Exist

If every member is public any code can break the rules of a type.

### 1.1 A story from Kasaragod

> 💡 **Step by Step**
> 
> - Reshma runs a cashew processing unit in Kasaragod and Anoop maintains its stock software.
> - The weight field was public and a report script set it to zero by mistake during a test.
> - A week of stock figures vanished before anyone noticed.
> - Anoop made the field private and allowed changes only through a method that checks the value.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of the rooms in a processing unit. The safe is open only to the owner. The drying room is open to family members who run the unit. The packing hall is open to all staff and the sales counter is open to everyone.
> 
> **The safe is a private member. The family room is a protected member. The packing hall is an internal member. The sales counter is a public member.**

---

## 2. The Access Levels

Here is every modifier from narrowest to widest.

| Modifier | Who can access |
|---|---|
| `private` | Only code inside the same class or struct |
| `private protected` | The same class and derived classes in the same assembly |
| `protected` | The same class and any derived class |
| `internal` | Any code in the same assembly or project |
| `protected internal` | The same assembly or any derived class anywhere |
| `public` | Any code that can reference the assembly |
| `file` | Only code in the same source file for types since C# 11 |

### 2.1 Defaults

If you write nothing a class member is `private`. A top level class or struct is `internal`. Writing the modifier anyway makes your intent clear to readers. Many teams turn on an editor rule that asks for the modifier on every member.

### 2.2 What an assembly is

An assembly is the compiled .dll or .exe that one project produces. `internal` members are shared inside that project but hidden from other projects that reference it.

---

## 3. Who Can See What

The same members look different from different places.

![Code inside CashewUnit sees every member while a derived Grader sees protected and wider and other code in the project sees internal and public and another project sees only public](../images/csharp-access-modifiers/who.png)

*Visibility depends on where the code lives*

1. Methods of `CashewUnit` can use `_kg` and `IsValid` because they are written inside that type.
2. `Grader` derives from CashewUnit so it can read the protected `Batches` property.
3. The top level code is in the same project so it can read the internal `Licence` field.
4. Writing `unit._kg` or `unit.Batches` from top level code fails to compile.

Deriving one class from another is the subject of the next module. For now read `class Grader : CashewUnit` as Grader is a kind of CashewUnit. The call `: base(name)` passes the name up to the CashewUnit constructor.

---

## 4. Full Demo Program

This program records cashew batches. It needs .NET 10 or newer to run with `dotnet run cashew.cs`.

```csharp
var unit = new CashewUnit("Coastal Cashews");
unit.AddKg(120);
unit.AddKg(-30);
Console.WriteLine(unit.Report());
Console.WriteLine(unit.Name);
Console.WriteLine(unit.Licence);

var grader = new Grader("Coastal Cashews");
grader.AddKg(80);
grader.AddKg(45);
Console.WriteLine(grader.GradeReport());

class CashewUnit
{
    public string Name { get; }
    private int _kg;
    protected int Batches { get; private set; }
    internal string Licence = "KL14 0091";

    public CashewUnit(string name) => Name = name;

    public void AddKg(int kg)
    {
        if (IsValid(kg))
        {
            _kg += kg;
            Batches++;
        }
    }

    private static bool IsValid(int kg) => kg > 0;

    public string Report() => $"{Name}: {_kg} kg in {Batches} batches";
}

class Grader : CashewUnit
{
    public Grader(string name) : base(name) { }

    public string GradeReport() => $"Grader sees {Batches} batches";
}
```

The output is below.

```plaintext
Coastal Cashews: 120 kg in 1 batches
Coastal Cashews
KL14 0091
Grader sees 2 batches
```

1. The private check `IsValid` rejects minus 30 so only one batch of 120 kg is stored.
2. `Name` is public and prints from top level code.
3. `Licence` is internal and works because the code is in the same project.
4. `Grader` adds two batches and reads its protected Batches count of 2.
5. The setter of Batches is private so even Grader cannot change it directly.

Try these changes yourself.

- Add `Console.WriteLine(unit._kg);` and read the compiler error.
- Change `Batches` to private and see GradeReport fail.
- Mark the derived type as `file class Grader` and check the program still runs.

---

## 5. Common Mistakes

These weaken encapsulation.

- Making every member public by habit.
- Using protected fields when a protected property would keep a check in place.
- Assuming internal hides a member from other classes in the same project.
- Forgetting that a public method returning a private list lets callers change that list.

> **Golden Rule**
> 
> Start every member as `private`. Widen it only when another piece of code truly needs it.

---

## 6. Interview Questions

These are asked often.

| Question | Short answer |
|---|---|
| What is the default access for class members? | private |
| What is the default access for a top level class? | internal |
| What does protected internal mean? | Visible in the same assembly or to derived classes anywhere |
| What does private protected mean? | Visible to derived classes only inside the same assembly |
| What is encapsulation? | Hiding internal data and exposing only safe operations |

---

## 7. Quick Revision

Remember these points.

- private is the narrowest and public is the widest.
- protected adds derived classes and internal adds the whole project.
- Members default to private and top level types to internal.
- The file modifier limits a type to one source file.
- Start private and open up only when needed.

The next lesson **Object Initializers** shows a short way to set properties while creating an object.

