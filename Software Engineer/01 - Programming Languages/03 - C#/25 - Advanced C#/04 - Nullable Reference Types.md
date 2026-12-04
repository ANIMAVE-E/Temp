# Nullable Reference Types

*C# › Advanced C#*

Source: https://algorithmxlr8.io/languages/csharp/module-25-advanced-csharp/csharp-nullable-reference-types

Nullable reference types let the compiler warn you before a null reference error can happen. With the feature on a plain `string` promises never to be null while `string?` says it might be. The compiler tracks every variable through your code and warns when you use a maybe null value without checking it.

![A string Name that is never null and a string? Manager that may be null go through compiler flow analysis which gives no warning for safe use and warning CS8602 when a maybe null value is dereferenced](../images/csharp-nullable-reference-types/overview.png)

*The compiler tracks which references may be null*

This lesson shows how to read the annotations and how flow analysis works. You will use the null conditional and null coalescing operators and the required keyword. You will also learn when the `!` operator is acceptable.

---

## 1. The Problem Nullable Types Solve

NullReferenceException is the most common crash in C# programs.

### 1.1 A story from Darjeeling

> 💡 **Step by Step**
> 
> - Priya runs a tea tasting service in Darjeeling that lists estates and their managers.
> - Some estates had no manager on record and the report crashed whenever it reached one.
> - Tenzing turned on nullable warnings and marked Manager as `string?`.
> - The build pointed at every line that used Manager without a check and the crashes stopped.

### 1.2 Compile time only

The feature changes warnings and not the running program. A `string?` is still an ordinary string at run time. New projects turn it on with `<Nullable>enable</Nullable>` in the project file.

> 💡 **Think of It Like This**
> 
> Think of tea crates at a dispatch yard. Some crates are stamped always full and others are stamped may be empty. A loader who sees the second stamp checks inside before lifting. A supervisor walks the yard and shouts whenever someone lifts an unchecked crate.
> 
> **The full stamp is string. The may be empty stamp is string?. Checking inside is a null test. The shouting supervisor is the compiler warning.**

---

## 2. Annotations and Warnings

The question mark is the key annotation.

### 2.1 Common warnings

| Warning | Meaning |
|---|---|
| CS8600 | A null value is assigned to a non nullable variable |
| CS8602 | A maybe null reference is dereferenced |
| CS8618 | A non nullable property is not set by the constructor |
| CS8625 | A null literal is passed where null is not allowed |

### 2.2 Flow analysis

The compiler follows each branch of your code.

![An estate of type TeaEstate? is maybe null and inside an if that checks is not null the compiler treats it as not null while outside it stays maybe null and needs ?. or ??](../images/csharp-nullable-reference-types/flow.png)

*A null check changes what the compiler knows*

---

## 3. Tools for Handling Null

C# has short operators for the common cases.

![estate?.Manager gives null when estate is null and the Manager value when estate exists and ?? supplies the fallback text no manager listed](../images/csharp-nullable-reference-types/operators.png)

*?. and ?? work together*

| Syntax | Meaning |
|---|---|
| `a?.B` | B if a is not null and null otherwise |
| `a ?? b` | a if it is not null and b otherwise |
| `a ??= b` | Assigns b only when a is null |
| `required string Name` | Callers must set it when creating the object |
| `value!` | Tells the compiler to trust you that value is not null |
| `[NotNullWhen(true)]` | Teaches the compiler about a Try method |

---

## 4. A Full Demo Program

This program looks up tea estates and managers safely. Run it with `dotnet run estates.cs` on .NET 10 or newer where nullable warnings are switched on for you.

```csharp
using System.Diagnostics.CodeAnalysis;

var estates = new Dictionary<string, TeaEstate>
{
    ["Happy Valley"] = new TeaEstate { Name = "Happy Valley", Manager = "Sonam" },
    ["Glenburn"] = new TeaEstate { Name = "Glenburn" },
};

string[] keys = ["Happy Valley", "Glenburn", "Makaibari"];
foreach (string key in keys)
{
    TeaEstate? estate = Find(estates, key);
    string manager = estate?.Manager ?? "no manager listed";
    int length = estate?.Name.Length ?? 0;
    Console.WriteLine($"{key}: {manager} and name length {length}");
}

string? note = null;
note ??= "first flush ready";
Console.WriteLine(note.ToUpperInvariant());

if (TryGetManager(estates, "Happy Valley", out string? found))
{
    Console.WriteLine($"Found manager {found.Length} letters long");
}

static TeaEstate? Find(Dictionary<string, TeaEstate> all, string key) =>
    all.TryGetValue(key, out TeaEstate? estate) ? estate : null;

static bool TryGetManager(Dictionary<string, TeaEstate> all, string key, [NotNullWhen(true)] out string? manager)
{
    manager = all.TryGetValue(key, out TeaEstate? estate) ? estate.Manager : null;
    return manager is not null;
}

class TeaEstate
{
    public required string Name { get; init; }
    public string? Manager { get; init; }
}
```

The output is fixed and the build shows no nullable warnings.

```plaintext
Happy Valley: Sonam and name length 12
Glenburn: no manager listed and name length 8
Makaibari: no manager listed and name length 0
FIRST FLUSH READY
Found manager 5 letters long
```

1. Find returns `TeaEstate?` because the key may be missing.
2. Happy Valley has a manager and its name has 12 characters.
3. Glenburn has no manager so ?? supplies the fallback text.
4. Makaibari is missing so `estate?.Name.Length` is null and ?? gives 0.
5. ??= sets the note only because it held no value yet.
6. NotNullWhen tells the compiler that found holds a value whenever the method succeeds.

Try these changes yourself.

- Write `estate.Manager.Length` without checks and read the warning.
- Remove required from Name and see which warning appears.
- Delete the NotNullWhen attribute and notice the new warning on found.

---

## 5. Common Mistakes

These undo the safety the feature gives.

- Sprinkling `!` everywhere to silence warnings.
- Turning warnings off instead of fixing the annotations.
- Assuming string? changes behaviour at run time.
- Leaving required properties unset through reflection or old serializers.
- Marking everything nullable so the compiler can no longer help.

> **Golden Rule**
> 
> Make a reference nullable only when null is a real possibility. Check it before use and keep the null forgiving operator for the rare case you can prove safe.

---

## 6. Interview Questions

Nullable questions are common for modern C# roles.

| Question | Short answer |
|---|---|
| What does string? mean? | A string reference that is allowed to be null |
| Does the feature change run time behaviour? | No. It only adds compile time warnings |
| What does the ! operator do? | Suppresses the warning by claiming the value is not null |
| What does required do? | Forces callers to set the member when creating the object |
| How do you enable the feature? | Set Nullable to enable in the project file |

---

## 7. Quick Revision

Remember these points.

- `string` promises a value and `string?` allows a missing one.
- Flow analysis warns when you use an unchecked nullable reference.
- ?. and ?? and ??= handle null in short expressions.
- required makes callers set a member at creation.
- It is a compile time feature with no run time cost.

The next lesson **Source Generators** shows how the compiler can write code for you while you build.

