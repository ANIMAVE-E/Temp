# Static Members

*C# › Classes and Objects*

Source: https://algorithmxlr8.io/languages/csharp/module-10-classes-and-objects/csharp-static-members

A static member belongs to the type itself and not to any single object. There is exactly one copy of a static field no matter how many objects exist. Static methods are called through the type name and need no object at all.

![The type Boat holds one static Count of 3 that is shared by three Boat objects named Sea Gull and Pearl and Coral](../images/csharp-static-members/overview.png)

*One static field is shared by every object*

This lesson explains static fields and properties and methods. You will see static classes and the static constructor that runs once. You will also learn when static state becomes a problem.

---

## 1. Why Static Members Exist

Some data belongs to the whole group and not to one member of it.

### 1.1 A story from Karwar

> 💡 **Step by Step**
> 
> - Shilpa runs ferry boats from Karwar to the nearby islands and Nikhil builds her booking app.
> - Each boat needed a serial number and the app had to show how many boats were registered.
> - His first version kept a counter in each boat object so every boat said it was boat 1.
> - He made the counter static so all boats share one count and each new boat takes the next number.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a jetty with a single notice board and many boats tied along it. Each boat has its own name painted on the side. The notice board shows the total number of boats and the fare chart for everyone.
> 
> **Each boat is an object with its own fields. The notice board is the type with its static members. Reading the fare chart needs no boat at all just like calling a static method.**

---

## 2. Static and Instance Compared

The keyword `static` changes who owns a member.

| Point | Instance member | Static member |
|---|---|---|
| Belongs to | Each object | The type |
| Copies | One per object | Exactly one |
| Accessed as | `b2.Tag` | `Boat.Count` |
| Can use this | Yes | No |
| Can read instance fields | Yes | Only through an object reference |

A static method can read static fields freely. To touch instance data it needs an object passed in. An instance method can use both.

### 2.1 Static classes

A class marked `static` can contain only static members and cannot be created with `new`. `Math` and `Console` are static classes. They suit helper methods that need no state. You can also write `using static System.Math;` at the top of a file and then call `Max` without the class name.

### 2.2 const and static readonly

A `const` is always static and fixed at compile time. A `static readonly` field is set once at run time and suits values like a harbour name loaded at startup.

---

## 3. The Static Constructor

A static constructor sets up static data and runs at most once.

![The first use of Boat checks whether the static constructor has run and runs it exactly once before the member is used](../images/csharp-static-members/cctor.png)

*The static constructor runs once before first use*

1. It is written as `static Boat()` with no access modifier and no parameters.
2. The runtime calls it automatically before the first object is created or the first static member is used.
3. It never runs again for the life of the program.
4. Without a static constructor the runtime may set up static fields a little earlier for speed.
5. If it throws an exception the type becomes unusable for the rest of the run.

---

## 4. Full Demo Program

This program registers ferry boats and works out fares. It needs .NET 10 or newer to run with `dotnet run boats.cs`.

```csharp
Console.WriteLine($"Boats so far: {Boat.Count}");
var b1 = new Boat("Sea Gull");
var b2 = new Boat("Pearl");
var b3 = new Boat("Coral");
Console.WriteLine($"Boats so far: {Boat.Count}");
Console.WriteLine(b2.Tag);
Console.WriteLine(Fare.ForAdults(3));
Console.WriteLine(Fare.ForAdults(3, 2));
Console.WriteLine(Math.Max(b1.Id, b3.Id));

class Boat
{
    public static int Count { get; private set; }
    private static readonly string Harbour;

    static Boat()
    {
        Harbour = "Karwar";
        Console.WriteLine("Static constructor ran");
    }

    public int Id { get; }
    public string Name { get; }

    public Boat(string name)
    {
        Count++;
        Id = Count;
        Name = name;
    }

    public string Tag => $"{Harbour} boat {Id} {Name}";
}

static class Fare
{
    public const int Adult = 250;

    public static int ForAdults(int adults, int children = 0) => adults * Adult + children * Adult / 2;
}
```

Here is the output.

```plaintext
Static constructor ran
Boats so far: 0
Boats so far: 3
Karwar boat 2 Pearl
750
1000
3
```

1. Reading `Boat.Count` is the first use of Boat so the static constructor prints its line first.
2. Count starts at 0 and each constructor adds one so it reaches 3.
3. Each boat copies the current count into its own Id so Pearl is boat 2.
4. `Fare` is a static class so `Fare.ForAdults` needs no object.
5. Three adults cost 750 and two children at half fare add 250 more.
6. `Math.Max` is another static method and returns 3.

Try these changes yourself.

- Remove `static` from Count and predict every Id.
- Try `new Fare()` and read the error.
- Add a static method `Boat.Reset()` that sets Count back to 0.

---

## 5. Common Mistakes

Static state is convenient and easy to misuse.

- Using static fields for data that should belong to each object.
- Changing static fields from many threads without a lock.
- Hiding dependencies in static helpers which makes testing hard.
- Trying to use `this` or instance fields inside a static method.

> **Golden Rule**
> 
> Make a member static only when it truly belongs to the type. Shared mutable static state is a common source of bugs in web servers.

---

## 6. Interview Questions

These are standard OOP questions.

| Question | Short answer |
|---|---|
| How many copies of a static field exist? | One for the whole type |
| Can a static method use this? | No. There is no instance |
| What is a static class? | A class with only static members that cannot be instantiated |
| When does a static constructor run? | Once before the first use of the type |
| Is const static? | Yes. It is implicitly static |

---

## 7. Quick Revision

Keep these points in mind.

- Static members belong to the type and are shared.
- Access them through the type name.
- Static classes hold only static members.
- The static constructor runs exactly once before first use.
- Avoid shared mutable static state across threads.

The next lesson **Access Modifiers** shows how to control which code can see each member of a type.

