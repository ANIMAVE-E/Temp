# Records

*C# › Structs, Records and Enums*

Source: https://algorithmxlr8.io/languages/csharp/module-13-structs-records-and-enums/csharp-records

A record is a class built for holding data. One line of code gives you a constructor and read only properties and value based equality and a readable `ToString`. Records arrived in C# 9 and are now the normal way to write data transfer objects and messages.

![A one line record declaration makes the compiler generate a constructor with init properties and value equality and ToString and a clone method](../images/csharp-records/overview.png)

*What the compiler writes for a record*

This lesson explains what a record generates and how its equality differs from a normal class object. You will also use the `with` expression to make a changed copy without touching the original.

---

## 1. The Problem Records Solve

Plain data classes need a lot of repeated code before they behave well.

### 1.1 A story from Motihari

> 💡 **Step by Step**
> 
> - Pooja runs a small bus booking counter in Motihari with routes to Patna and Muzaffarpur.
> - Her booking class had three properties but needed Equals and GetHashCode and ToString written by hand.
> - Her developer Anand forgot to update Equals after adding a seat field and duplicate bookings slipped through.
> - He replaced the whole class with a one line record and the compiler kept equality correct from then on.

### 1.2 Comparing by content

> 💡 **Think of It Like This**
> 
> Think of two printed railway tickets with the same passenger and train and seat. The ticket checker treats them as the same booking even though they are two pieces of paper.
> 
> **Each paper ticket is a record object. The printed details are its properties. The checker comparing details instead of paper is value equality.**

---

## 2. Declaring a Record

The shortest form is a positional record where the properties are listed in brackets.

```csharp
record Booking(string Name, string City, int Seats);
```

That single line creates a class with a constructor and three `init` properties. You can also write a record with a normal body when you want extra members or validation.

```csharp
record Route
{
    public required string From { get; init; }
    public required string To { get; init; }
    public int Km { get; init; }
    public bool IsLong => Km > 300;
}
```

### 2.1 Record versus class

A record is still a reference type. The difference is in what the compiler writes for you.

| Behaviour | record | class |
|---|---|---|
| == and Equals | Compare every property | Compare the reference |
| ToString | Prints type name and properties | Prints only the type name |
| Properties from the short form | Init only | You write them yourself |
| with expression | Supported | Not supported |
| Inheritance | Only from another record | From any class |

### 2.2 When to reach for a record

Records fit data that moves between layers of an app. API request and response models and event messages and configuration values are good examples. Each one is created once and then read or passed along. A normal class is still the better choice for objects that own behaviour and change state over time like a shopping cart service.

---

## 3. How with Expressions Work

Records are meant to be immutable so you change data by making a new copy.

![The with expression clones the first booking and sets Seats to 3 on the clone while the first booking keeps Seats 2](../images/csharp-records/with.png)

*A with expression makes a changed copy*

1. The compiler calls a hidden clone method that copies every property into a new object.
2. It then sets only the properties listed inside the braces.
3. The original object is never modified so other code holding it sees no change.
4. The copy is shallow which means a list property is shared by both objects.

---

## 4. Full Demo Program

This program compares two records and two plain class objects with the same data. It needs .NET 10 or newer to run as a single file.

```csharp
var first = new Booking("Pooja", "Patna", 2);
var second = new Booking("Pooja", "Patna", 2);
Console.WriteLine(first == second);
Console.WriteLine(ReferenceEquals(first, second));
Console.WriteLine(first);

var changed = first with { Seats = 3 };
Console.WriteLine(changed);
Console.WriteLine(first.Seats);
Console.WriteLine(first.GetHashCode() == second.GetHashCode());

var a = new Ticket { Id = 7 };
var b = new Ticket { Id = 7 };
Console.WriteLine(a == b);

record Booking(string Name, string City, int Seats);

class Ticket
{
    public int Id { get; init; }
}
```

Save it as bookings.cs and run `dotnet run bookings.cs`. The output is below.

```plaintext
True
False
Booking { Name = Pooja, City = Patna, Seats = 2 }
Booking { Name = Pooja, City = Patna, Seats = 3 }
2
True
False
```

1. `first == second` is True because a record compares Name and City and Seats.
2. `ReferenceEquals` is False since they are still two separate objects.
3. Printing a record shows the type name and every property inside braces.
4. `first with { Seats = 3 }` makes a new booking and `first.Seats` stays 2.
5. Equal records give equal hash codes so they work well as dictionary keys.
6. The Ticket class has the same Id in both objects but `==` gives False because classes compare references.

Try these changes yourself.

- Add a `List<string>` property to Booking and check whether two bookings with equal lists compare equal.
- Write `first.Seats = 5` and read the compiler error about init only properties.
- Make a record `VipBooking` that inherits from Booking and print it.

---

## 5. Common Mistakes

Records look simple but a few details trip people up.

- Expecting a `with` copy to deep copy lists and arrays inside the record.
- Putting a mutable list in a record and then being surprised that equality compares list references.
- Using records for entities that change often and have an identity like a database row tracked by an ORM.
- Forgetting that a record is still a reference type and a variable of it can hold null like any class variable.

> **Golden Rule**
> 
> Use records for data that is created once and then only read or copied. Keep their properties immutable so value equality stays meaningful.

---

## 6. Interview Questions

These record questions show up in modern C# interviews.

| Question | Short answer |
|---|---|
| What is a record in C#? | A reference type with compiler generated value equality and ToString and with support |
| How does == behave for records? | It compares the values of every property and the runtime type |
| What does the with expression do? | It clones the record and changes only the listed properties |
| Is a with copy deep or shallow? | Shallow so nested objects are shared |
| Can a record inherit from a class? | No because records can only inherit from other records |

---

## 7. Quick Revision

Keep these points in mind.

- A positional record declares a full data class in one line.
- Records compare by value while classes compare by reference.
- The `with` expression gives a changed shallow copy.
- Record properties from the short form are init only.
- Records suit DTOs and messages and settings.

The next lesson **Record Structs** brings the same features to value types.

