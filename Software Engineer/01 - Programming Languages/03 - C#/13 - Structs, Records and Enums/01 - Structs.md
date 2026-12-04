# Structs

*C# › Structs, Records and Enums*

Source: https://algorithmxlr8.io/languages/csharp/module-13-structs-records-and-enums/csharp-structs

A struct in C# is a value type. When you assign a struct to another variable or pass it to a method the whole value is copied. A class works the other way because only a reference to one shared object is copied.

![Assigning a struct makes a second independent value while assigning a class makes two variables share one heap object](../images/csharp-structs/overview.png)

*Struct copy versus class copy*

This lesson shows when a struct is the right choice and how it lives in memory. You will see how copying and the `ref` keyword change what a method can modify. You will also learn why small immutable structs are the safe pattern.

---

## 1. The Problem Structs Solve

Some data is tiny and short lived and a full object on the heap is wasteful for it.

### 1.1 A story from Moga

> 💡 **Step by Step**
> 
> - Gurpreet runs a courier office in Moga that books about 30,000 parcels a day.
> - Each parcel in her pricing code had a weight and a distance stored in a small class type.
> - Her developer Harjeet saw millions of tiny objects in the memory profiler and the garbage collector ran far too often.
> - He turned the class into a struct and the pricing loop ran faster with almost no garbage to clean.

### 1.2 Values that belong together

> 💡 **Think of It Like This**
> 
> Think of a photocopy of an exam admit card. You hand the copy to a friend and they scribble on it. Your original card stays clean because the friend got paper of their own.
> 
> **The admit card is a struct value. Handing over a photocopy is assignment or passing to a method. A class would be like sharing the address of one card kept in an office where any change is seen by everyone.**

---

## 2. Declaring and Using a Struct

You declare a struct with the `struct` keyword and give it fields and methods and constructors just like a class does.

```csharp
struct Point
{
    public int X;
    public int Y;

    public Point(int x, int y)
    {
        X = x;
        Y = y;
    }

    public int Sum() => X + Y;
}
```

### 2.1 Struct and class side by side

The two look alike in code but behave very differently.

| Feature | struct | class |
|---|---|---|
| Kind of type | Value type | Reference type |
| Assignment copies | All the fields | Only the reference |
| Can it be null | No unless written as Point? | Yes |
| Inheritance | Cannot inherit from another struct | Single inheritance |
| Default value | Every field set to zero | null |
| Good for | Small values like a point or money amount | Entities with identity and behaviour |

### 2.2 Readonly structs

Mark a struct `readonly` when its fields should never change after creation. The compiler then rejects any code that tries to modify a field.

```csharp
readonly struct Money
{
    public decimal Amount { get; }
    public string Currency { get; }

    public Money(decimal amount, string currency)
    {
        Amount = amount;
        Currency = currency;
    }
}
```

Immutable structs avoid a whole family of bugs where a copy is changed by mistake and the original stays the same.

---

## 3. How Structs Live in Memory

A struct value sits wherever its variable sits.

![Struct variables a and b hold their own field values on the stack while boxA and boxB hold the same address of one ParcelBox on the heap](../images/csharp-structs/memory.png)

*Struct values and class references inside a method*

1. A local struct variable stores its fields directly in the stack frame of the method.
2. A struct field inside a class lives inside that object on the heap.
3. A class variable stores only an address and the object itself lives on the heap.
4. Copying a struct copies every field so a struct with many fields costs more to pass around.

Microsoft suggests keeping structs at about 16 bytes or less. Bigger structs can be passed with `in` or `ref` to avoid copying.

---

## 4. Full Demo Program

This program compares a struct and a class with the same data and then passes the struct to two methods. Run it with .NET 10 or newer.

```csharp
var a = new Parcel(12, 40);
var b = a;
b.Weight = 15;
Console.WriteLine($"a weight {a.Weight}");
Console.WriteLine($"b weight {b.Weight}");

var boxA = new ParcelBox { Weight = 12 };
var boxB = boxA;
boxB.Weight = 15;
Console.WriteLine($"boxA weight {boxA.Weight}");
Console.WriteLine($"boxB weight {boxB.Weight}");

Parcel empty = default;
Console.WriteLine($"default {empty}");

Bump(a);
Console.WriteLine($"after Bump {a.Weight}");
BumpRef(ref a);
Console.WriteLine($"after BumpRef {a.Weight}");

static void Bump(Parcel p) => p.Weight += 1;
static void BumpRef(ref Parcel p) => p.Weight += 1;

struct Parcel
{
    public int Weight;
    public int Distance;

    public Parcel(int weight, int distance)
    {
        Weight = weight;
        Distance = distance;
    }

    public override string ToString() => $"{Weight} kg for {Distance} km";
}

class ParcelBox
{
    public int Weight;
}
```

Save it as parcels.cs and run `dotnet run parcels.cs`. The output is below.

```plaintext
a weight 12
b weight 15
boxA weight 15
boxB weight 15
default 0 kg for 0 km
after Bump 12
after BumpRef 13
```

1. `var b = a` copies both fields so changing `b.Weight` leaves `a` at 12.
2. `var boxB = boxA` copies the address so both names now see the weight 15.
3. `default` gives a struct whose fields are all zero which prints 0 kg for 0 km.
4. `Bump` gets a copy and changes only that copy so `a` stays 12.
5. `BumpRef` receives the variable itself through `ref` and the change sticks.

Try these changes yourself.

- Change `struct Parcel` to `class Parcel` and predict each line before you run it.
- Mark Parcel as `readonly` and read the compiler errors that appear.
- Store three parcels in a `List` and try to change the weight of the first one directly.

---

## 5. Common Mistakes

These mistakes come from forgetting that a struct is copied.

- Changing a struct taken out of a list and expecting the list item to change too.
- Making a large struct with many fields and copying it in every call.
- Writing mutable structs with public fields that are easy to change by accident.
- Casting a struct to `object` or an interface in a hot loop which boxes it onto the heap.

> **Golden Rule**
> 
> Keep structs small and immutable. If the data has identity or needs inheritance use a class instead.

---

## 6. Interview Questions

Interviewers like to test the value versus reference difference.

| Question | Short answer |
|---|---|
| What is the main difference between a struct and a class? | A struct is a value type that is copied and a class is a reference type that is shared |
| Can a struct inherit from another struct? | No but it can implement interfaces |
| Where is a struct stored? | Where its variable lives so on the stack for locals and inside the object for fields |
| What is boxing? | Wrapping a value type in a heap object when it is treated as object or an interface |
| When should you pick a struct? | For small immutable values like a coordinate or a money amount |

---

## 7. Quick Revision

Remember these points.

- A struct is a value type and assignment copies all its fields.
- A method gets a copy of a struct unless you pass it with `ref`.
- A default struct value has all its fields at zero.
- Use `readonly struct` for values that never change.
- Keep structs small and use classes for entities with identity.

The next lesson **Records** shows a short way to build data types that compare by value.

