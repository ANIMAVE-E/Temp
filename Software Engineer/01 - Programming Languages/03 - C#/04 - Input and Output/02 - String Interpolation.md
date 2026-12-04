# String Interpolation

*C# › Input and Output*

Source: https://algorithmxlr8.io/languages/csharp/module-4-input-and-output/csharp-string-interpolation

Building text out of values is one of the most common jobs in any program. Joining pieces with + works but quickly becomes hard to read. String interpolation lets you write the text as it should look and drop values straight into it. You put a dollar sign before the string and wrap each value in curly braces.

![A dollar string with the hole guest is evaluated and the value Harsh is formatted as text to give Guest: Harsh](../images/csharp-string-interpolation/overview.png)

*How an interpolated string is built*

This lesson covers basic interpolation and the alignment and format parts of a hole. You will learn how to escape braces and how raw interpolated strings help when the text itself contains braces such as JSON.

---

## 1. Text That Reads Like the Output

Code that builds messages should look like the message.

### 1.1 A story from Bharatpur

> 💡 **Step by Step**
> 
> - Yogendra runs a small guest house near the bird sanctuary in Bharatpur.
> - His booking slip code joined text with many + signs and quote marks.
> - A missing space made slips read 3nights and guests kept pointing it out.
> - His niece Neelam rewrote each slip line as one interpolated string and the spacing problems vanished.

### 1.2 Join versus interpolate

```csharp
string a = "Guest " + guest + " stays " + nights + " nights";
string b = $"Guest {guest} stays {nights} nights";
```

Both lines build the same text. The second one shows the final shape at a glance and has no stray quote marks.

> 💡 **Think of It Like This**
> 
> Think of a printed admission form with blanks such as Name and Class and Roll number. The clerk fills each blank with the student's details and the form is ready.
> 
> **The printed form is the interpolated string. Each blank is a hole in curly braces. The details written in are the values. Writing neatly inside a fixed box width is alignment and format.**

---

## 2. Anatomy of a Hole

A hole can hold three parts and only the first is required.

![Inside one hole the expression nights times rate is followed by an optional alignment such as comma 8 or comma minus 8 and an optional format such as colon F0 or colon N2](../images/csharp-string-interpolation/hole.png)

*The parts of an interpolation hole*

| Part | Example | Effect |
|---|---|---|
| Expression | {nights * rate} | Any C# expression that gives a value |
| Alignment | {guest,-8} | Pads to 8 characters. Minus means left aligned |
| Format | {rate:N2} | Two decimals with group separators |
| Both | {amount,10:F0} | Right aligned in 10 characters with no decimals |

Format strings get a full lesson later in this module. For now know that F0 means no decimals and N2 means two decimals with commas.

### 2.1 Conditional expressions need brackets

The colon in `a ? b : c` would be read as the start of a format. Wrap the whole conditional in brackets inside the hole.

---

## 3. Braces and Raw Strings

Sometimes the text itself needs curly braces.

- In a normal interpolated string write `{{` and `}}` to get one literal brace.
- `$@"..."` combines interpolation with a verbatim string for paths.
- Raw string literals start and end with three quotes and keep quotes and new lines as they are.
- With `$$"""..."""` single braces stay literal and holes use double braces. This suits JSON text.

---

## 4. A Demo with a Booking Slip

This program prints a slip for one booking. It sets the invariant culture at the top so the number formats look the same on every machine. It needs .NET 10 or newer to run as a single file.

```csharp
using System.Globalization;

CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;

string guest = "Harsh";
int nights = 3;
decimal rate = 1850.4m;
Console.WriteLine($"Guest: {guest}");
Console.WriteLine($"{nights} nights cost {nights * rate}");
Console.WriteLine($"Rounded: {nights * rate:F0}");
Console.WriteLine($"Rate: {rate:N2}");
Console.WriteLine($"Upper: {guest.ToUpper()}");
Console.WriteLine($"Status: {(nights > 2 ? "long stay" : "short stay")}");
Console.WriteLine($"[{guest,-8}][{nights,4}]");
Console.WriteLine($"Use {{braces}} for {guest}");
string json = $$"""{"guest": "{{guest}}"}""";
Console.WriteLine(json);
```

Save it as stay.cs and run `dotnet run stay.cs`. The output is below.

```plaintext
Guest: Harsh
3 nights cost 5551.2
Rounded: 5551
Rate: 1,850.40
Upper: HARSH
Status: long stay
[Harsh   ][   3]
Use {braces} for Harsh
{"guest": "Harsh"}
```

1. The first hole drops in the guest name.
2. `nights * rate` is worked out inside the hole and gives 5551.2.
3. `:F0` shows the same value with no decimals as 5551.
4. `:N2` adds a thousands separator and two decimals to give 1,850.40.
5. A method call works inside a hole so ToUpper prints HARSH.
6. The conditional sits inside brackets and gives long stay.
7. Alignment pads Harsh to 8 characters on the left side and 3 to 4 characters on the right side.
8. Double braces print a single brace pair and the raw string prints valid JSON.

Try these changes yourself.

- Remove the brackets around the conditional and read the error.
- Change the alignment to `{guest,8}` and see the name move.
- Add a second field to the JSON line.

---

## 5. Common Mistakes

These trip up many learners.

- Forgetting the dollar sign so the braces print as plain text.
- Writing a conditional inside a hole without brackets.
- Putting heavy logic inside holes. Compute it in a variable first.
- Forgetting that number formats follow the current culture of the machine.

> **Golden Rule**
> 
> Use interpolation for any text built from values. Keep each hole short and readable.

---

## 6. Interview Questions

These checks are common in C# rounds.

| Question | Answer |
|---|---|
| What does the $ prefix do? | Marks a string as interpolated so holes in braces are filled |
| How do you print a literal brace? | Double it as {{ or }} |
| What does {x,-10} do? | Left aligns x in a field 10 characters wide |
| Why wrap a conditional in brackets inside a hole? | The colon would otherwise start a format string |
| What is $$ with a raw string for? | Single braces stay literal and holes use double braces |

---

## 7. Quick Revision

Remember these points.

- Prefix a string with $ and put values in braces.
- A hole holds an expression plus optional alignment and format.
- Negative alignment pads on the right so text is left aligned.
- Double braces print literal braces.
- Raw interpolated strings suit JSON and other brace heavy text.

The next lesson **Console.ReadLine** turns the other way and reads text typed by the user.

