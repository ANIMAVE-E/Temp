# Parsing User Input

*C# › Input and Output*

Source: https://algorithmxlr8.io/languages/csharp/module-4-input-and-output/csharp-parsing-user-input

Everything a user types arrives as text. To add up quantities or compare prices you must turn that text into a number. This step is called parsing. Users make typos and leave fields empty and type letters where digits belong. Parsing code must expect all of that and never crash.

![Typed text such as 40 goes into TryParse which returns True with bags as 40 for valid text or False with bags as 0 for invalid text and the program asks again](../images/csharp-parsing-user-input/overview.png)

*Safe parsing with TryParse*

This lesson compares Parse and TryParse and Convert and shows what each does with bad input. You will also learn why decimal numbers need a culture and how to parse bool values.

---

## 1. Users Type Anything

Every input box is a door for bad data.

### 1.1 A story from Budaun

> 💡 **Step by Step**
> 
> - Aftab runs a wholesale sugar depot in Budaun and records bags sold at the counter.
> - The counter tool used `int.Parse` on whatever the clerk typed.
> - One clerk typed 12 bags in words and the tool crashed in the middle of a rush hour.
> - His daughter Rukhsar switched to TryParse so the tool now shows a message and asks again.

### 1.2 Fail safely

A crash loses the whole sale. A polite message costs the clerk two seconds. Good input code chooses the message every time.

> 💡 **Think of It Like This**
> 
> Think of a ticket checker at a railway gate. A strict checker shouts and stops the queue when a ticket looks wrong. A sensible checker quietly hands it back and asks for the right one.
> 
> **The ticket is the typed text. `int.Parse` is the strict checker that throws an exception and stops everything. `int.TryParse` is the sensible checker that answers yes or no and lets the queue keep moving.**

---

## 2. Three Ways to Parse

Each approach reacts differently to bad text.

![For bad text such as abc Parse throws FormatException and TryParse returns False with no crash while Convert.ToInt32 also throws but turns null into 0](../images/csharp-parsing-user-input/compare.png)

*How the three parsing methods react to bad text*

| Method | Good text | Bad text | null |
|---|---|---|---|
| int.Parse(s) | Returns the number | Throws FormatException | Throws ArgumentNullException |
| int.TryParse(s, out n) | Returns True and sets n | Returns False and sets n to 0 | Returns False |
| Convert.ToInt32(s) | Returns the number | Throws FormatException | Returns 0 |

Text that is a number but too large for an int makes Parse throw OverflowException. TryParse simply returns False. Spaces at the start and end are allowed by all three.

### 2.1 The out parameter

TryParse returns a bool for success and hands the number back through an `out` variable. Writing `out int bags` declares the variable right inside the call.

---

## 3. Decimals and Culture

Decimal separators differ around the world. India and the US write 12.5 while Germany writes 12,5.

- `double.Parse` and `decimal.Parse` use the culture of the machine unless told otherwise.
- Pass `CultureInfo.InvariantCulture` when the text always uses a dot such as data from files or APIs.
- Use the user's culture when the text comes from a person in that region.
- `bool.TryParse` accepts True and False in capitals or small letters.

---

## 4. A Demo with Counter Entries

This program runs TryParse on seven sample entries. It needs .NET 10 or newer to run as a single file.

```csharp
using System.Globalization;

Check("25");
Check(" 40 ");
Check("12.5");
Check("abc");
Check("");
Check(null);
Check("99999999999");

Console.WriteLine(int.Parse("-15") + 5);
Console.WriteLine(double.Parse("12.5", CultureInfo.InvariantCulture) * 2);
Console.WriteLine(bool.TryParse("True", out bool paid) && paid);
Console.WriteLine(Convert.ToInt32(null as string));

static void Check(string? text)
{
    bool ok = int.TryParse(text, out int bags);
    Console.WriteLine($"[{text}] {ok} {bags}");
}
```

Save it as bags.cs and run `dotnet run bags.cs`. The output is below.

```plaintext
[25] True 25
[ 40 ] True 40
[12.5] False 0
[abc] False 0
[] False 0
[] False 0
[99999999999] False 0
-10
25
True
0
```

1. 25 parses and so does 40 with spaces around it.
2. 12.5 is not a whole number so TryParse returns False and bags is 0.
3. abc and the empty text and null all return False without any exception.
4. 99999999999 is too big for an int so it also returns False.
5. `int.Parse("-15")` succeeds and adding 5 gives -10.
6. The invariant culture reads 12.5 correctly and doubling it gives 25.
7. bool.TryParse reads True so the check prints True.
8. Convert.ToInt32 turns a null string into 0.

In a real tool you read the text with Console.ReadLine and pass it to TryParse. Module 6 shows how to loop until the user enters a valid value.

Try these changes yourself.

- Call `int.Parse("abc")` and read the exception.
- Add a check that the parsed bags value is between 1 and 500.
- Parse "1,200" with `int.TryParse` and explain the result.

---

## 5. Common Mistakes

These cause real crashes in production.

- Calling Parse on raw user input.
- Ignoring the bool returned by TryParse and using the out value anyway.
- Parsing decimal text without thinking about culture.
- Forgetting range checks so negative or huge quantities slip through.

> **Golden Rule**
> 
> Parse text from people with TryParse and then check that the number makes sense for your business.

---

## 6. Interview Questions

Input validation is a common practical question.

| Question | Answer |
|---|---|
| Difference between Parse and TryParse? | Parse throws on bad text while TryParse returns False |
| What does TryParse set the out value to on failure? | The default value which is 0 for int |
| What does Convert.ToInt32 do with null? | Returns 0 |
| Which exception does Parse throw for a huge number? | OverflowException |
| Why pass a culture to double.Parse? | Decimal separators differ between cultures |

---

## 7. Quick Revision

Remember these points.

- All input arrives as text and must be parsed.
- TryParse returns a bool and never throws for bad text.
- Parse throws FormatException or OverflowException or ArgumentNullException.
- Convert.ToInt32 turns null into 0.
- Use InvariantCulture for machine text with a dot.

The next lesson **Format Strings** shows how to control the way numbers and dates are printed.

