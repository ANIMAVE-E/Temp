# Reflection

*C# › Advanced C#*

Source: https://algorithmxlr8.io/languages/csharp/module-25-advanced-csharp/csharp-reflection

Reflection lets a running program look at types and their members and use them without knowing them at compile time. Every .NET assembly carries metadata that describes its classes and properties and methods. The `System.Reflection` namespace reads that metadata and can create objects and call methods by name.

![Assembly metadata inside the dll gives a Type object for Copperware from which you can inspect PropertyInfo and MethodInfo and ConstructorInfo and FieldInfo](../images/csharp-reflection/overview.png)

*Reflection reads type metadata at run time*

This lesson shows how to get a Type and list its properties and read their values. You will call a method by name and set a private field. You will also learn why frameworks rely on reflection and why your own code should use it sparingly.

---

## 1. The Problem Reflection Solves

Some code must work with types it has never seen.

### 1.1 A story from Bageshwar

> 💡 **Step by Step**
> 
> - Lata runs a copperware workshop in Bageshwar that exports through several online shops.
> - Each shop wanted product data in its own CSV layout and new product types appeared every season.
> - Govind wrote one exporter that used reflection to read every public property of any product.
> - New product types now export without a single line of new export code.

### 1.2 Who uses reflection

JSON serializers and ASP.NET Core model binding and dependency injection and test runners all inspect types at run time. That is how xUnit finds methods marked Fact and how a controller receives a typed object from JSON.

> 💡 **Think of It Like This**
> 
> Think of a customs officer checking an unknown parcel. The officer cannot guess what is inside but the parcel carries a printed list of its contents. The officer reads the list and can open any item by name.
> 
> **The parcel is an object. The printed list is the metadata. Reading it is GetType and GetProperties. Opening an item by name is GetValue or Invoke.**

---

## 2. Getting Type Information

Everything starts with a `Type` object.

### 2.1 Main members

| Code | Returns |
|---|---|
| `typeof(Copperware)` or `item.GetType()` | The Type object |
| `type.GetProperties()` | Public properties as PropertyInfo |
| `type.GetMethod("PriceAfter")` | One method as MethodInfo |
| `prop.GetValue(item)` | The value of a property on one object |
| `Activator.CreateInstance(type)` | A new object of that type |
| `BindingFlags.NonPublic` | Includes private members in a search |

### 2.2 Calling a method by name

Invoke takes the target object and an array of arguments.

![The text PriceAfter goes through GetMethod to a MethodInfo and Invoke with the item and 10 makes the runtime check and call it giving a boxed result of 405](../images/csharp-reflection/invoke.png)

*Invoking a method found by name*

The result comes back as object so value types are boxed. Wrong argument types fail only at run time.

---

## 3. A Full Demo Program

This program inspects a copperware record and calls a method and sets a private field. Run it with `dotnet run copper.cs` on .NET 10 or newer.

```csharp
using System.Reflection;

var item = new Copperware("Tamba lota", 450, 12);
Type type = item.GetType();
Console.WriteLine($"Type: {type.Name} in {type.Namespace ?? "global"}");

foreach (PropertyInfo prop in type.GetProperties().OrderBy(p => p.Name))
{
    Console.WriteLine($"{prop.Name} ({prop.PropertyType.Name}) = {prop.GetValue(item)}");
}

MethodInfo priceAfter = type.GetMethod("PriceAfter")!;
object? result = priceAfter.Invoke(item, [10]);
Console.WriteLine($"PriceAfter(10) via reflection: {result}");

var ledger = (Ledger)Activator.CreateInstance(typeof(Ledger))!;
FieldInfo field = typeof(Ledger).GetField("_entries", BindingFlags.NonPublic | BindingFlags.Instance)!;
field.SetValue(ledger, 7);
Console.WriteLine($"Private field now: {ledger.Entries}");

record Copperware(string Name, int Price, int Stock)
{
    public int PriceAfter(int percent) => Price - Price * percent / 100;
}

class Ledger
{
    private int _entries;

    public int Entries => _entries;
}
```

The output is fixed.

```plaintext
Type: Copperware in global
Name (String) = Tamba lota
Price (Int32) = 450
Stock (Int32) = 12
PriceAfter(10) via reflection: 405
Private field now: 7
```

1. Types declared next to top level statements have no namespace so the demo prints global.
2. GetProperties returns Name and Price and Stock and sorting by name keeps the order stable.
3. PropertyType.Name shows the runtime names String and Int32.
4. PriceAfter with 10 percent is 450 minus 45 which is 405.
5. BindingFlags.NonPublic finds the private field and SetValue changes it to 7.

Try these changes yourself.

- Add a Weight property to the record and run again without other changes.
- Call GetMethod with a misspelt name and see the null result.
- Print `type.GetConstructors().Length` for the record.

---

## 4. The Cost of Reflection

Reflection is flexible but it gives up safety and speed.

![A direct call to item.PriceAfter is checked at compile time and fast while a reflection call by name is checked at run time and slower](../images/csharp-reflection/cost.png)

*Direct calls compared with reflection calls*

- Typos in member names are found only when the code runs.
- Each Invoke does extra checks and boxing so hot loops slow down.
- Reading private fields breaks encapsulation and can break on upgrades.
- Native AOT and trimming may remove members that are used only through reflection.

Cache MethodInfo and PropertyInfo objects when you must reflect often. Source generators can do the same job at compile time and they come later in this module.

---

## 5. Common Mistakes

These make reflection code fragile.

- Forgetting BindingFlags.Instance when also passing NonPublic.
- Not checking for null when a member is not found.
- Calling GetProperty inside a tight loop instead of caching it.
- Depending on the order of GetProperties results.
- Using reflection where an interface or generics would work fine.

> **Golden Rule**
> 
> Prefer interfaces and generics. Use reflection for tooling and frameworks and cache what it finds.

---

## 6. Interview Questions

Reflection questions test how well you know the runtime.

| Question | Short answer |
|---|---|
| What is reflection? | Inspecting and using types and members at run time through metadata |
| typeof versus GetType? | typeof works on a type name at compile time and GetType on an object at run time |
| How do you call a method by name? | GetMethod then Invoke |
| Why is reflection slow? | It performs run time lookups and checks and boxing |
| Name a framework that uses reflection | xUnit or ASP.NET Core model binding or System.Text.Json |

---

## 7. Quick Revision

Remember these points.

- Reflection reads the metadata stored in assemblies.
- Type gives PropertyInfo and MethodInfo and FieldInfo objects.
- GetValue and SetValue and Invoke work by name at run time.
- BindingFlags control which members a search returns.
- It is slower and less safe so cache results and use it sparingly.

The next lesson **Attributes** shows how to attach your own metadata that reflection can read.

