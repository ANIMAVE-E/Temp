# Enums

*C# › Structs, Records and Enums*

Source: https://algorithmxlr8.io/languages/csharp/module-13-structs-records-and-enums/csharp-enums

An enum is a type made of named constants. Instead of passing around the number 3 for an order that has shipped you write `OrderStatus.Shipped`. The compiler stores a plain integer underneath so enums cost nothing at run time.

![Enum names such as Placed and Packed and Shipped written in code are stored as the numbers one two and three](../images/csharp-enums/overview.png)

*Enum names map to stored numbers*

This lesson shows how to declare enums and set their values. You will convert between enums and text and numbers. You will also see how a switch expression reads well with enums and which traps to avoid.

---

## 1. The Problem Enums Solve

Magic numbers and loose strings make code hard to read and easy to get wrong.

### 1.1 A story from Muzaffarnagar

> 💡 **Step by Step**
> 
> - Neelam sells jaggery from a family mill in Muzaffarnagar to traders across the state.
> - Her order app stored status as the numbers 1 to 4 and every developer had to remember what each meant.
> - Her nephew Rakesh once wrote 3 where he meant packed and a truck left without sacks.
> - He introduced an OrderStatus enum and the compiler started catching wrong values before release.

### 1.2 Names for numbers

> 💡 **Think of It Like This**
> 
> Think of the platform board at a railway station. Passengers read names like Shatabdi or Rajdhani while the signal system uses train numbers. Both describe the same train.
> 
> **The train name is the enum member you write in code. The train number is the integer stored underneath. The board that shows both is the enum type.**

---

## 2. Declaring an Enum

Use the `enum` keyword and list the names inside braces.

```csharp
enum OrderStatus
{
    Placed = 1,
    Packed = 2,
    Shipped = 3,
    Delivered = 4,
}
```

If you leave out the numbers the first member gets 0 and each next member gets one more than the one before it. Writing the numbers yourself is safer when values are saved in a database because reordering the list will not change stored data.

### 2.1 Underlying type

The default underlying type is `int`. You can pick another integer type such as `byte` to save space.

```csharp
enum Grade : byte { A = 1, B = 2, C = 3 }
```

### 2.2 Useful operations

These are the operations you will use most often.

| Task | Code | Result |
|---|---|---|
| Get the name | status.ToString() | "Packed" |
| Get the number | (int)status | 2 |
| Number to enum | (OrderStatus)3 | Shipped |
| Text to enum | Enum.TryParse(text, out OrderStatus s) | true and s set |
| List all members | Enum.GetValues() | Members in value order |
| Check a value | Enum.IsDefined(value) | true or false |

---

## 3. Converting at the Edges

Inside your code you work with the enum type and you only convert when data enters or leaves.

![Text from a form is parsed and a number from the database is cast into an OrderStatus which is turned back into a name for logs or an int for storage](../images/csharp-enums/convert.png)

*Where enum conversions happen*

1. Text from a user or a JSON body goes through `Enum.TryParse` so bad text does not crash the program.
2. A number read from a database column is cast to the enum type.
3. Logs and screens use `ToString` to show the readable name.
4. Saving back to a column casts the enum to an integer again.

---

## 4. Full Demo Program

This program walks through the common enum operations for jaggery orders. It needs .NET 10 or newer.

```csharp
var status = OrderStatus.Packed;
Console.WriteLine(status);
Console.WriteLine((int)status);

OrderStatus next = status + 1;
Console.WriteLine(next);

foreach (var s in Enum.GetValues<OrderStatus>())
    Console.WriteLine($"{(int)s} {s}");

if (Enum.TryParse("Delivered", out OrderStatus parsed))
    Console.WriteLine($"parsed {parsed}");

var odd = (OrderStatus)9;
Console.WriteLine(odd);
Console.WriteLine(Enum.IsDefined(odd));

Console.WriteLine(Describe(OrderStatus.Shipped));

static string Describe(OrderStatus s) => s switch
{
    OrderStatus.Placed => "waiting at the mill",
    OrderStatus.Packed => "sacks are ready",
    OrderStatus.Shipped => "truck is on the road",
    _ => "with the buyer",
};

enum OrderStatus
{
    Placed = 1,
    Packed = 2,
    Shipped = 3,
    Delivered = 4,
}
```

Save it as orders.cs and run `dotnet run orders.cs` to get this output.

```plaintext
Packed
2
Shipped
1 Placed
2 Packed
3 Shipped
4 Delivered
parsed Delivered
9
False
truck is on the road
```

1. Printing an enum shows its name and casting it to int shows 2.
2. `status + 1` moves to the member with value 3 which is Shipped.
3. `Enum.GetValues` lists the members in order of their values.
4. `Enum.TryParse` turns the text Delivered into the enum value.
5. Casting 9 works even though no member has that value and printing it shows only 9.
6. `Enum.IsDefined` catches that bad value by returning False.
7. The switch expression maps each member to a message and the discard arm covers the rest.

Try these changes yourself.

- Remove the numbers from the enum and predict the new output of the loop.
- Pass the text delivered in lower case to TryParse and then try the overload with `ignoreCase: true`.
- Add a Returned member and see whether the switch expression still compiles.

---

## 5. Common Mistakes

Enums are simple but these slips happen in real projects.

- Trusting a cast from an int without checking it with `Enum.IsDefined`.
- Reordering members without explicit numbers and corrupting saved data.
- Using `Enum.Parse` on user input and crashing on a typo instead of using TryParse.
- Comparing enum names as strings instead of comparing the enum values.

> **Golden Rule**
> 
> Give every member an explicit number when the value is stored or sent over the network. Validate any value that comes from outside.

---

## 6. Interview Questions

These enum questions are common in C# rounds.

| Question | Short answer |
|---|---|
| What is the default underlying type of an enum? | int |
| What value does the first member get by default? | 0 |
| Can an enum variable hold a value that has no name? | Yes through a cast so validate with Enum.IsDefined |
| How do you safely convert text to an enum? | Enum.TryParse which returns false on bad input |
| Is an enum a value type? | Yes it is a value type backed by an integer |

---

## 7. Quick Revision

Keep these points handy.

- An enum gives readable names to integer constants.
- Members start at 0 unless you assign numbers.
- Cast to int for storage and cast back when reading.
- Use TryParse for text and IsDefined for numbers from outside.
- Switch expressions over enums keep branching code clear.

The next lesson **Flags Enums** shows how one enum value can hold several options at once.

