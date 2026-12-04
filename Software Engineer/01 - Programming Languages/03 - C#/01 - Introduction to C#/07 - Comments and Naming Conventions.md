# Comments and Naming Conventions

*C# › Introduction to C#*

Source: https://algorithmxlr8.io/languages/csharp/module-1-introduction-to-csharp/csharp-comments-and-naming-conventions

Code is read many more times than it is written. Clear names and a few good comments decide whether a teammate understands your code in one minute or one hour. C# has firm community rules for both and every .NET codebase you join will expect them.

![The compiler turns code into IL and throws away line and block comments while triple slash doc comments go into an XML doc file that powers editor tooltips](../images/csharp-comments-and-naming-conventions/overview.png)

*What the compiler does with comments*

This lesson covers the three kinds of comments and when each one is worth writing. Then it covers the naming rules for types and methods and fields and local variables with a short program that follows all of them.

---

## 1. Why Readability Matters

Unclear code costs money every time someone touches it.

### 1.1 A story from Amravati

> 💡 **Step by Step**
> 
> - Prajakta runs a private bus booking office near the bus stand in Amravati.
> - Her booking tool was written by a freelancer who used names like x and tmp2 and flag.
> - When Shantanu joined to add online booking he spent two days just guessing what each variable held.
> - He renamed everything to the C# conventions and the next feature took one afternoon.

### 1.2 Names first and comments second

A good name removes the need for most comments. Comments should explain why something is done. The code itself should show what is done.

> 💡 **Think of It Like This**
> 
> Think of a railway station. Platform boards tell you where each train goes. A small notice explains that platform 3 is closed for repairs until Monday.
> 
> **Names are the platform boards that every traveller reads. Comments are the occasional notices that explain something unusual. Naming conventions are the standard board design that makes every station feel familiar.**

---

## 2. The Three Kinds of Comments

The compiler ignores ordinary comments completely. They exist only for people.

### 2.1 Line and block comments

Two slashes start a line comment. A slash and star pair wraps a block comment that can span many lines.

```csharp
// GST is added at checkout so prices here are without tax
int baseFare = 450;

/* Old fare logic kept for the audit
   until March */
```

### 2.2 XML documentation comments

Three slashes start a doc comment above a type or member. The SDK can write them into an XML file and editors show them as tooltips.

```csharp
/// <summary>Books seats on the next bus.</summary>
/// <param name="seatCount">Number of seats to book.</param>
public void Book(int seatCount) { }
```

| Tag | Use |
|---|---|
| summary | One line that says what the member does |
| param | Explains one parameter by name |
| returns | Explains the return value |
| exception | Names an exception the member can throw |

---

## 3. Naming Conventions

The .NET naming rules depend on what kind of thing you are naming.

![Types and methods and properties and constants use PascalCase while locals and parameters use camelCase and private fields use a leading _ with camelCase and interfaces start with I](../images/csharp-comments-and-naming-conventions/naming.png)

*Which casing to use for each kind of name*

| Kind | Style | Example |
|---|---|---|
| Class or record or struct | PascalCase | TicketCounter |
| Method or property | PascalCase | Book and StationName |
| Constant | PascalCase | MaxSeats |
| Local variable or parameter | camelCase | seatCount |
| Private field | Leading _ then camelCase | _bookedSeats |
| Interface | I then PascalCase | IBookingStore |
| Async method | Ends with Async | BookAsync |

### 3.1 Good name habits

- Use full words such as `customerCount` in place of `cc`.
- Start booleans with is or has or can so they read like a question.
- Name methods with a verb such as `Book` or `CalculateFare`.
- Avoid Hungarian prefixes like `strName` because the type is already known.

---

## 4. A Demo That Follows the Rules

This program models a booking counter and uses every convention from the table. It needs .NET 10 or newer to run as a single file.

```csharp
var counter = new TicketCounter("Amravati Bus Stand");
counter.Book(3);
counter.Book(2);
Console.WriteLine(counter.StationName);
Console.WriteLine("Seats booked: " + counter.BookedSeats);
Console.WriteLine("Has free seats: " + counter.HasFreeSeats);

class TicketCounter(string stationName)
{
    private const int MaxSeats = 6;
    private int _bookedSeats;

    public string StationName { get; } = stationName;
    public int BookedSeats => _bookedSeats;
    public bool HasFreeSeats => _bookedSeats < MaxSeats;

    public void Book(int seatCount)
    {
        _bookedSeats += seatCount;
    }
}
```

Save it as counter.cs and run `dotnet run counter.cs`. The output is below.

```plaintext
Amravati Bus Stand
Seats booked: 5
Has free seats: True
```

1. The class `TicketCounter` and the method `Book` use PascalCase.
2. The constant `MaxSeats` also uses PascalCase and holds 6.
3. The private field `_bookedSeats` starts with `_` so you can tell it apart from locals.
4. The parameter `seatCount` and the local `counter` use camelCase.
5. Two bookings of 3 and 2 make 5 seats. Since 5 is less than 6 the property `HasFreeSeats` is True.

Notice that the program has no comments at all and still reads clearly. Good names did the explaining.

Try these changes yourself.

- Book 2 more seats and predict the value of HasFreeSeats.
- Add a doc comment above `Book` and hover over a call to it in your editor.
- Rename `_bookedSeats` to `x` and notice how much harder the class is to read.

---

## 5. Common Mistakes

Reviewers flag these again and again.

- Comments that repeat the code such as a note saying add one above a line that adds one.
- Commented out code left in the file for months. Source control already keeps old versions.
- Comments that went stale after the code changed and now say the opposite.
- Mixing styles such as `get_total` in one file and `GetTotal` in another.

> **Golden Rule**
> 
> Write names that explain what the code does. Save comments for why it does it.

---

## 6. Interview Questions

Code quality questions often open a .NET interview.

| Question | Answer |
|---|---|
| What casing do C# methods use? | PascalCase |
| How do you name a private field? | A leading _ followed by camelCase such as _total |
| What is a triple slash comment for? | XML documentation that editors show as tooltips |
| Do comments affect the compiled program? | No. The compiler drops them |
| What prefix do interfaces use? | A capital I such as IDisposable |

---

## 7. Quick Revision

Remember these rules.

- Use two slashes for a line and slash star for a block.
- Use three slashes for XML docs on public members.
- Types and methods and properties use PascalCase.
- Locals and parameters use camelCase and private fields add a leading `_` character.
- Comments explain why while names explain what.

This completes Module 1. The next lesson **Variables and var** starts Module 2 with how C# stores values.

