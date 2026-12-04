# Constants and readonly

*C# › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/csharp/module-2-variables-and-data-types/csharp-constants-and-readonly

Some values should never change once they get a value. A tax rate or a maximum order size or the date a shop opened are good examples. C# gives you two keywords for the job. `const` fixes a value at compile time and `readonly` fixes a field once the object is built.

![A const value of 500 is copied into every caller at build time while a readonly field is set by the constructor at run time and is locked after that](../images/csharp-constants-and-readonly/overview.png)

*When const and readonly values are fixed*

This lesson explains the difference between the two and the rules for each. You will see why a readonly list can still gain items and when static readonly is the right choice.

---

## 1. Why Lock a Value

Values that change by accident cause bugs that are very hard to trace.

### 1.1 A story from Bagalkot

> 💡 **Step by Step**
> 
> - Mallikarjun runs a fuel station on the highway outside Bagalkot.
> - His billing tool had a variable that held the largest sale allowed per vehicle.
> - One day a new report function set that variable to zero by mistake and every sale was rejected.
> - His developer Savita made it a constant so the compiler now refuses any such change.

### 1.2 The compiler as a guard

When a value is marked const or readonly the compiler stops any code that tries to change it later. The mistake is caught while you build and never reaches customers.

> 💡 **Think of It Like This**
> 
> Think of the details on a vehicle registration plate. The state code is printed when the plate is made and never changes. The registration number is assigned once when the vehicle is registered and stays fixed after that.
> 
> **The state code is a const value known before the plate is made. The registration number is a readonly field set once when the object is created. Trying to repaint either one is the compile error that stops you.**

---

## 2. Constants with const

A constant has a value the compiler knows while it builds the code.

```csharp
const int MaxLitresPerSale = 500;
const string Name = "Highway Fuels";
const double GstRate = 0.18;
```

- The value must be a literal or an expression of other constants.
- Only numbers and bool and char and string and enums can be const.
- A const field is static by nature so you read it through the type name.
- Local variables inside a method can be const too.

### 2.1 Values are copied into callers

The compiler pastes the value of a public const into every assembly that uses it. If a library changes the value later the callers keep the old value until they are rebuilt. Keep public const for values that truly never change such as the number of days in a week.

---

## 3. Fields with readonly

A readonly field can be assigned at its declaration or inside a constructor and in no other place.

| Point | const | readonly |
|---|---|---|
| When the value is fixed | Compile time | When the object is built |
| Allowed types | Numbers and bool and char and string and enums | Any type |
| Static or per object | Always static | Per object unless marked static |
| Can use a run time value | No | Yes such as a constructor argument |
| Works on locals | Yes | No. Fields only |

Use `static readonly` for one shared value that is only known at run time. A date object or a list of allowed codes are typical examples.

---

## 4. readonly Does Not Freeze Objects

For a reference type readonly locks the reference and not the object it points to.

![A readonly Log field keeps a fixed reference to a List on the heap so Add still works but assigning a new list gives error CS0191](../images/csharp-constants-and-readonly/reference.png)

*readonly fixes the reference and not the contents*

You can call Add on a readonly list. You cannot point the field at a different list. If you need contents that never change use an immutable collection such as ImmutableList.

---

## 5. A Demo at the Fuel Station

This program uses const and readonly and static readonly together. It needs .NET 10 or newer to run as a single file.

```csharp
var station = new FuelStation(6);
Console.WriteLine(FuelStation.Name);
Console.WriteLine(FuelStation.MaxLitresPerSale);
Console.WriteLine(station.PumpCount);
Console.WriteLine(FuelStation.OpenedOn.Year);
station.Log.Add("Sale 1");
station.Log.Add("Sale 2");
Console.WriteLine(station.Log.Count);
Console.WriteLine(Math.PI > 3.14);

class FuelStation
{
    public const string Name = "Highway Fuels";
    public const int MaxLitresPerSale = 500;
    public static readonly DateOnly OpenedOn = new(2019, 6, 1);
    public readonly int PumpCount;
    public readonly List<string> Log = [];

    public FuelStation(int pumps)
    {
        PumpCount = pumps;
    }
}
```

Save it as station.cs and run `dotnet run station.cs`. The output is below.

```plaintext
Highway Fuels
500
6
2019
2
True
```

1. `Name` and `MaxLitresPerSale` are constants so they are read through the class name.
2. `PumpCount` is readonly and gets 6 from the constructor argument.
3. `OpenedOn` is static readonly because a DateOnly value cannot be const.
4. `Log` is readonly yet two Add calls work so the count is 2.
5. `Math.PI` is a constant from the base library and it is greater than 3.14.

Try these changes yourself.

- Add `station.PumpCount = 8;` after the constructor call and read the error.
- Try to declare `const DateOnly Day = new(2019, 6, 1);` and read the error.
- Add a line that sets `station.Log` to a new list and look for CS0191.

---

## 6. Common Mistakes

These show up in reviews of real code.

- Using public const for a value that might change in a later release.
- Expecting readonly to make a list or array unchangeable.
- Trying to assign a readonly field inside a normal method.
- Using const for a value that is only known at run time such as a date read from a config file.

> **Golden Rule**
> 
> Use const for values fixed forever and readonly for values fixed once the object exists. Remember that readonly locks the reference and never the object behind it.

---

## 7. Interview Questions

This comparison is a classic interview question.

| Question | Answer |
|---|---|
| Difference between const and readonly? | const is fixed at compile time and readonly is fixed when the object is built |
| Is a const field static? | Yes. It belongs to the type |
| Where can a readonly field be assigned? | At its declaration or inside a constructor |
| Can you add items to a readonly List? | Yes. Only the reference is locked |
| Why can a changed public const break callers? | Callers hold a copy of the old value until rebuilt |

---

## 8. Quick Revision

Revise these points.

- const values are known at compile time and belong to the type.
- Only simple types and string and enums can be const.
- readonly fields are set at declaration or in a constructor.
- static readonly suits shared values known only at run time.
- readonly fixes the reference but leaves the object contents open.

The next lesson **Nullable Value Types** shows how an int or a bool can also say that it has no value.

