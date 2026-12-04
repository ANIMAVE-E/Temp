# Inheritance Basics

*C# › Inheritance and Polymorphism*

Source: https://algorithmxlr8.io/languages/csharp/module-11-inheritance-and-polymorphism/csharp-inheritance-basics

Inheritance lets one class build on another. The new class called the derived class gets all the members of the existing base class and can add its own. You write it with a colon such as `class Truck : Vehicle`.

![Truck and Bus each inherit from Vehicle which has Number and Km and Drive and Describe while Truck adds LoadTons and Bus adds Seats](../images/csharp-inheritance-basics/overview.png)

*Derived classes reuse a base class and add their own members*

This lesson explains how to derive a class and what it inherits. You will see the is a relationship and how a base class variable can hold a derived object. The rest of this module builds on these basics.

---

## 1. Why Inheritance Exists

Copying the same members into several classes leads to bugs that must be fixed many times.

### 1.1 A story from Khandwa

> 💡 **Step by Step**
> 
> - Kirti runs a transport company in Khandwa with trucks and buses and Manoj writes the fleet app.
> - He wrote a Truck class and a Bus class that both had a number and a km counter and a Drive method.
> - A bug in Drive was fixed in Truck but forgotten in Bus for two weeks.
> - He moved the shared parts into a Vehicle base class and both types now inherit one Drive method.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a family business passed from a parent to two children. Both children get the shop name and the old customer list and the way the accounts are kept. One child adds a bakery and the other adds a sweet counter.
> 
> **The parent business plays the base class role. Each child plays a derived class role. What they receive is inherited and the bakery or sweet counter is what each derived class adds on top.**

---

## 2. Writing a Derived Class

Put a colon and the base class name after the new class name.

| Point | Rule |
|---|---|
| Syntax | `class Truck : Vehicle` |
| What is inherited | Fields and properties and methods and events |
| What is not inherited | Constructors and the static constructor |
| Private members | Exist in the object but the derived code cannot touch them |
| How many bases | Exactly one because C# has single class inheritance |
| Default base | Every class without a base inherits from object |

A class may implement many interfaces but may have only one class as its base. Interfaces get their own module later.

### 2.1 The is a test

Inheritance fits when the sentence a Truck is a Vehicle makes sense. If the sentence sounds wrong such as an Engine is a Car then use a field instead. That choice is called composition.

---

## 3. How It Works Inside

A derived object is one object that contains the base part and the extra part.

![One Truck object holds a Vehicle part with Number and Km and a Truck part with LoadTons while a Vehicle variable sees only the base part](../images/csharp-inheritance-basics/layout.png)

*A derived object carries its base part inside it*

1. Creating a Truck makes one heap object with room for Vehicle fields and Truck fields.
2. The base part is set up before the derived part.
3. A variable of type Vehicle can point at that Truck because a Truck is a Vehicle.
4. Through the Vehicle variable you can use only Vehicle members even though the object is a Truck.
5. The `is` operator checks the real type of the object at run time.

Assigning a derived object to a base variable is called upcasting and needs no cast. Going the other way needs a cast or a pattern check.

---

## 4. Full Demo Program

This program tracks a small fleet. It needs .NET 10 or newer to run with `dotnet run fleet.cs`.

```csharp
var truck = new Truck { Number = "MP12 T 4401", LoadTons = 9 };
var bus = new Bus { Number = "MP12 B 2210", Seats = 42 };
truck.Drive(120);
bus.Drive(80);
bus.Drive(35);
Console.WriteLine(truck.Describe());
Console.WriteLine(bus.Describe());
Console.WriteLine($"Truck load {truck.LoadTons} tons | Bus seats {bus.Seats}");

Vehicle v = truck;
Console.WriteLine(v.Describe());
Console.WriteLine(v is Truck);
Console.WriteLine(v is Bus);

class Vehicle
{
    public string Number { get; init; } = "";
    public int Km { get; private set; }

    public void Drive(int km) => Km += km;

    public string Describe() => $"{GetType().Name} {Number} has run {Km} km";
}

class Truck : Vehicle
{
    public int LoadTons { get; init; }
}

class Bus : Vehicle
{
    public int Seats { get; init; }
}
```

The output is below.

```plaintext
Truck MP12 T 4401 has run 120 km
Bus MP12 B 2210 has run 115 km
Truck load 9 tons | Bus seats 42
Truck MP12 T 4401 has run 120 km
True
False
```

1. Truck and Bus both use the inherited `Number` property in their initializers.
2. Both call the inherited `Drive` so the bus adds 80 and 35 to reach 115 km.
3. `Describe` uses `GetType().Name` which gives the real type name Truck or Bus.
4. Each derived class still has its own extra property like LoadTons or Seats.
5. `Vehicle v = truck` still describes a Truck because it is the same object.
6. `v is Truck` is True while `v is Bus` is False.

Try these changes yourself.

- Add a `Tractor` class that adds a `HasTrolley` property.
- Try `v.LoadTons` and read the error then fix it with `((Truck)v).LoadTons`.
- Make `Km` settable from Truck and notice the private setter blocks it.

---

## 5. Common Mistakes

Inheritance is powerful and easy to overuse.

- Using inheritance only to reuse code when the is a test fails.
- Building deep chains of five or six levels that are hard to follow.
- Expecting the derived class to access private members of the base.
- Trying to inherit from two classes at once.

> **Golden Rule**
> 
> Inherit only when the derived type truly is a kind of the base type. Otherwise hold the other type in a field.

---

## 6. Interview Questions

These open most inheritance discussions.

| Question | Short answer |
|---|---|
| Does C# support multiple class inheritance? | No. A class has exactly one base class |
| Are constructors inherited? | No. Each class declares its own |
| Can a derived class use private base members? | No. They exist but are hidden |
| What is upcasting? | Treating a derived object as its base type which is always safe |
| What is the root of every class? | System.Object |

---

## 7. Quick Revision

Remember these points.

- Write `class Derived : Base` to inherit.
- The derived class gets base members and adds its own.
- C# allows only one base class per type.
- A base variable can hold a derived object.
- Use inheritance only for true is a relationships.

The next lesson **The base Keyword** shows how a derived class calls base constructors and base members.

