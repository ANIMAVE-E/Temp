# String Methods

*C# › Strings Deep Dive*

Source: https://algorithmxlr8.io/languages/csharp/module-9-strings-deep-dive/csharp-string-methods

The `string` type in C# comes with dozens of methods to search and trim and split and change text. Almost every program that reads user input or files uses them. Knowing the common ones by heart makes text handling quick and safe.

![A messy input with spaces and mixed case is trimmed then split on commas and changed to title case to give three clean names](../images/csharp-string-methods/overview.png)

*Chaining string methods turns messy text into clean data*

This lesson groups the most useful string methods by job. You will clean and split a real order line and format the result. You will also learn why the comparison type matters when you search text.

---

## 1. Why String Methods Matter

Text from people and files is rarely in the shape your code needs.

### 1.1 A story from Jaunpur

> 💡 **Step by Step**
> 
> - Shweta runs a sweet shop in Jaunpur famous for imarti and Alok builds her online order form.
> - Customers typed orders with extra spaces and random capitals and trailing commas.
> - His first parser used loops over characters and broke on every new pattern.
> - He rewrote it with `Trim` and `Split` and `ToLower` in six clear lines.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a tailor working on a length of cloth. She trims the frayed edges and cuts it into pieces and measures each piece. Every tool gives her a new piece and the original roll stays on the shelf.
> 
> **The cloth roll is the original string. Trimming and cutting are methods like Trim and Split. Each new piece is the new string a method returns.**

---

## 2. Methods by Job

Group the methods by what they do and they become easy to remember.

| Job | Methods | Example result |
|---|---|---|
| Size and case | `Length` with `ToUpper` and `ToLower` | "Imarti".Length is 6 |
| Trim | `Trim` with `TrimStart` and `TrimEnd` | Removes spaces or given characters |
| Search | `Contains` with `StartsWith` and `IndexOf` | IndexOf gives minus one when missing |
| Extract | `Substring` and ranges | Substring(10) takes from index 10 |
| Change | `Replace` with `Insert` and `Remove` | Replace spaces with nothing |
| Split and join | `Split` and `string.Join` | Turn text into an array and back |
| Pad | `PadLeft` and `PadRight` | Line up columns in output |
| Check empty | `string.IsNullOrWhiteSpace` | True for null or only spaces |

None of these methods change the original string. Each returns a new string and you must store it. The reason is the topic of the lesson after next.

### 2.1 Split options

`Split` takes a separator and optional flags. `StringSplitOptions.TrimEntries` trims each piece and `RemoveEmptyEntries` drops empty pieces. You can combine both with the `|` operator. Without the flags each piece keeps its spaces and a trailing comma leaves an empty piece at the end.

---

## 3. Comparisons and Culture

Searching text depends on how characters are compared.

![Asking if Imarti contains MAR gives False with the default ordinal comparison and True with OrdinalIgnoreCase](../images/csharp-string-methods/compare.png)

*The comparison type decides the answer*

1. `Contains` and `Replace` compare character codes exactly unless told otherwise.
2. `StartsWith` and `IndexOf` with a string argument use the rules of the current culture.
3. Passing `StringComparison.OrdinalIgnoreCase` ignores case and gives the same result on every machine.
4. Use ordinal comparisons for codes and keys and file names.

Many bugs come from comparing with `ToLower()` on both sides. Passing a comparison type is faster and clearer. Culture rules can surprise you because some languages treat certain letters as equal or ordered in ways English does not. A server in another country could then give a different answer for the same input.

---

## 4. Full Demo Program

This program cleans a sweet order and a phone number. It needs .NET 10 or newer to run with `dotnet run sweets.cs`.

```csharp
string raw = "  imarti, Balushahi ,GULAB JAMUN,  ";
string clean = raw.Trim().TrimEnd(',');
Console.WriteLine($"[{clean}]");

string[] items = clean.Split(',', StringSplitOptions.TrimEntries | StringSplitOptions.RemoveEmptyEntries);
Console.WriteLine($"Items: {items.Length}");

foreach (string item in items)
{
    string name = item.ToLower();
    string title = char.ToUpper(name[0]) + name.Substring(1);
    Console.WriteLine($"{title.PadRight(12)}|{name.Length,3}");
}

string phone = "+91 98390 12345";
Console.WriteLine(phone.Replace(" ", ""));
Console.WriteLine(phone.StartsWith("+91"));
Console.WriteLine(phone.IndexOf("98390"));
Console.WriteLine(phone.Substring(phone.Length - 5));

Console.WriteLine("Imarti".Contains("MAR"));
Console.WriteLine("Imarti".Contains("MAR", StringComparison.OrdinalIgnoreCase));
Console.WriteLine(string.Join(" + ", items));
Console.WriteLine(string.IsNullOrWhiteSpace("   "));
```

Here is the output.

```plaintext
[imarti, Balushahi ,GULAB JAMUN]
Items: 3
Imarti      |  6
Balushahi   |  9
Gulab jamun | 11
+919839012345
True
4
12345
False
True
imarti + Balushahi + GULAB JAMUN
True
```

1. `Trim` removes the outer spaces and `TrimEnd(',')` drops the trailing comma.
2. `Split` with both flags gives three clean items.
3. Each item is lowered and its first letter raised then `PadRight(12)` lines up the bar.
4. The phone number loses its spaces and the area code is found at index 4.
5. `Substring(phone.Length - 5)` keeps the last five digits.
6. `Contains` is case sensitive until you pass `OrdinalIgnoreCase`.

Try these changes yourself.

- Use `phone[^5..]` in place of Substring and check the output.
- Print `clean.Split(',').Length` without the flags and compare.
- Use `PadLeft` to right align the numbers instead.

---

## 5. Common Mistakes

These show up again and again in code reviews.

- Calling `s.Trim()` without storing the result.
- Calling a method on a null string and getting a NullReferenceException.
- Using `ToLower` on both sides to compare instead of a StringComparison.
- Passing a length to `Substring` that runs past the end.
- Forgetting that `IndexOf` returns minus one when the text is missing.

> **Golden Rule**
> 
> Always store the result of a string method. Strings never change in place.

---

## 6. Interview Questions

These are common in screening rounds.

| Question | Short answer |
|---|---|
| Does Trim change the original string? | No. It returns a new string |
| How do you compare strings ignoring case? | Pass StringComparison.OrdinalIgnoreCase |
| What does IndexOf return when nothing is found? | Minus one |
| What is the difference between IsNullOrEmpty and IsNullOrWhiteSpace? | The second also treats only spaces as empty |
| How do you split and drop blank pieces? | Use StringSplitOptions.RemoveEmptyEntries |

---

## 7. Quick Revision

Remember these points.

- String methods return new strings and leave the original alone.
- Trim and Split and Join clean and reshape text.
- IndexOf returns minus one when missing.
- Pass a StringComparison for case insensitive checks.
- Pad methods help line up console output.

The next lesson **StringBuilder** shows how to build long text efficiently when you append many pieces.

