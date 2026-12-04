# Attributes

*C# › Advanced C#*

Source: https://algorithmxlr8.io/languages/csharp/module-25-advanced-csharp/csharp-attributes

An attribute attaches extra information to code. You write it in square brackets above a class or method or property. The compiler stores it as metadata and tools and frameworks read it later to change how they treat that code.

![Label and Limit written on the Jars property are stored by the compiler as metadata in the assembly and GetCustomAttribute lets code read them and report that the jar count is too high](../images/csharp-attributes/overview.png)

*An attribute is stored as metadata and read later*

This lesson covers built in attributes you already use and how to write your own. You will define label and limit attributes and read them with reflection to validate an order.

---

## 1. The Problem Attributes Solve

Rules about data often end up scattered across many if statements.

### 1.1 A story from Champawat

> 💡 **Step by Step**
> 
> - Kamla runs a honey cooperative near Champawat that sends jars to small shops in the hills.
> - The order form had validation code for each field written by hand in several screens.
> - Bhupesh put the display labels and the limits right on the order properties as attributes.
> - One small validator now reads those attributes for every form and every new field just works.

### 1.2 Declarative code

An attribute says what is true about the code and leaves the how to the code that reads it. `[Required]` says a value must be present and ASP.NET Core does the checking. Keeping the rule next to the property means anyone reading the model sees it at once.

> 💡 **Think of It Like This**
> 
> Think of labels stuck on honey jars at the cooperative. A label says fragile or keep upright or export grade. The jar does not change but every worker who handles it reads the label and acts on it.
> 
> **The jar is your class or property. The sticker is the attribute. The workers who read the sticker are the compiler and frameworks and your own reflection code.**

---

## 2. Attributes You Already Use

You have met many attributes in this course.

![The compiler reads Obsolete and frameworks read Required and HttpGet and test runners read Fact and Theory which all follow the same idea of metadata on code](../images/csharp-attributes/builtin.png)

*Different tools read different attributes*

| Attribute | Read by | Effect |
|---|---|---|
| `[Obsolete("Use NewPrice")]` | Compiler | Warns anyone who calls the member |
| `[Fact]` | xUnit | Marks a test method |
| `[HttpGet]` | ASP.NET Core | Maps an action to GET |
| `[Required]` | Model validation | Rejects missing values |
| `[JsonIgnore]` | System.Text.Json | Skips a property |

---

## 3. Writing Your Own

A custom attribute is a class that derives from `Attribute`.

![A LimitAttribute class derives from Attribute and AttributeUsage limits it to properties while a constructor parameter becomes a positional argument and a public settable property becomes a named one used as Limit of 50](../images/csharp-attributes/define.png)

*Parts of a custom attribute*

1. By convention the class name ends with Attribute and you can leave that suffix out when applying it.
2. AttributeUsage limits where the attribute may be placed.
3. Constructor parameters become positional arguments.
4. Public settable properties become named arguments such as `Reviewed = true`.
5. Arguments must be constants such as numbers and strings and typeof expressions.

AttributeUsage has two more switches. `AllowMultiple = true` lets the same attribute appear more than once on one target. `Inherited = false` stops derived classes from picking it up. Both are worth setting on purpose so the attribute behaves the way readers expect.

---

## 4. A Full Demo Program

This program labels and checks a honey order and reads a class level attribute. Run it with `dotnet run honey.cs` on .NET 10 or newer.

```csharp
using System.Reflection;

var order = new HoneyOrder { Buyer = "Lohaghat Store", Jars = 60, Grade = "A" };

foreach (PropertyInfo prop in typeof(HoneyOrder).GetProperties().OrderBy(p => p.MetadataToken))
{
    string label = prop.GetCustomAttribute<LabelAttribute>()?.Text ?? prop.Name;
    LimitAttribute? limit = prop.GetCustomAttribute<LimitAttribute>();
    object? value = prop.GetValue(order);
    string status = limit is not null && value is int number && number > limit.Max
        ? $"too high (max {limit.Max})"
        : "ok";
    Console.WriteLine($"{label}: {value} {status}");
}

OwnerAttribute owner = typeof(HoneyOrder).GetCustomAttribute<OwnerAttribute>()!;
Console.WriteLine($"Owned by {owner.Team} and reviewed {owner.Reviewed}");

[AttributeUsage(AttributeTargets.Property)]
class LabelAttribute(string text) : Attribute
{
    public string Text { get; } = text;
}

[AttributeUsage(AttributeTargets.Property)]
class LimitAttribute(int max) : Attribute
{
    public int Max { get; } = max;
}

[AttributeUsage(AttributeTargets.Class)]
class OwnerAttribute(string team) : Attribute
{
    public string Team { get; } = team;
    public bool Reviewed { get; set; }
}

[Owner("Dispatch desk", Reviewed = true)]
class HoneyOrder
{
    [Label("Shop name")]
    public string Buyer { get; set; } = "";

    [Label("Jar count"), Limit(50)]
    public int Jars { get; set; }

    public string Grade { get; set; } = "";
}
```

The output is fixed.

```plaintext
Shop name: Lohaghat Store ok
Jar count: 60 too high (max 50)
Grade: A ok
Owned by Dispatch desk and reviewed True
```

1. Sorting by MetadataToken keeps the properties in the order they were declared.
2. Buyer has a Label so it prints as Shop name.
3. Jars has a Limit of 50 and the order asks for 60 so it is too high.
4. Grade has no attributes so its own name is printed and it passes.
5. The Owner attribute on the class carries a positional team name and a named Reviewed flag.

Try these changes yourself.

- Place Limit on the class and read the compiler error from AttributeUsage.
- Add a Limit of 5 to Grade and see why it is never checked.
- Mark Grade with `[Obsolete]` and read the warning when the order sets it.

---

## 5. Common Mistakes

These cause attributes that silently do nothing.

- Expecting an attribute to run code on its own without anything reading it.
- Forgetting AttributeUsage so the attribute can be placed anywhere.
- Passing a variable as an argument when only constants are allowed.
- Reading attributes with reflection inside a hot loop without caching.
- Leaving out Attribute in the class name and confusing other developers.

> **Golden Rule**
> 
> An attribute is only data. Something must read it so pair every custom attribute with the code that acts on it.

---

## 6. Interview Questions

Attributes appear in many C# interviews.

| Question | Short answer |
|---|---|
| What is an attribute? | Metadata attached to code that tools read later |
| How do you create one? | Derive a class from System.Attribute |
| What does AttributeUsage control? | Where the attribute may be applied and whether it repeats |
| Positional versus named arguments? | Constructor parameters versus public settable properties |
| How are attributes read? | Through reflection with GetCustomAttribute |

---

## 7. Quick Revision

Remember these points.

- Attributes add metadata in square brackets.
- The compiler and frameworks and your code read them.
- Custom attributes derive from Attribute and end with that word.
- AttributeUsage restricts where they can go.
- GetCustomAttribute reads them at run time.

The next lesson **Extension Methods** shows how to add methods to types you do not own.

