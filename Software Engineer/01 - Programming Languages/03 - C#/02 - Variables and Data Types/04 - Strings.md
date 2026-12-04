# Strings

*C# › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/csharp/module-2-variables-and-data-types/csharp-strings

Text is everywhere in software. Names and addresses and messages and file paths are all strings. In C# a string is a reference type that holds a sequence of characters. It is also immutable which means a string object never changes after it is created.

![The variable label points to the string Badami Cave Temples and calling ToUpper builds a new upper case string while the original stays unchanged](../images/csharp-strings/overview.png)

*String methods return new strings*

This lesson covers how to create and join strings and the most useful string methods. You will learn about escape sequences and verbatim strings and how to compare text correctly. You will also see when to use StringBuilder.

---

## 1. Why Strings Need Care

String bugs are small and easy to miss.

### 1.1 A story from Badami

> 💡 **Step by Step**
> 
> - Basavaraj runs a guided tour desk near the cave temples in Badami.
> - His booking tool printed tour labels in capitals for the bus board.
> - His niece Shilpa noticed that the tool called ToUpper but the labels never changed at all.
> - She learned that string methods return a new string and she had to store that result.

### 1.2 Immutable by design

Because a string can never change it is safe to share between many variables and threads. Methods such as ToUpper and Replace and Trim do not touch the original. They return a fresh string and you must keep that return value.

> 💡 **Think of It Like This**
> 
> Think of a printed bus ticket. You cannot change the seat number on it. If you want a new seat the conductor prints a new ticket and the old one is still in your pocket.
> 
> **The printed ticket is a string object. Asking for a change is calling a method like Replace. The new ticket is the returned string. The old ticket in your pocket is the original string that never changed.**

---

## 2. Creating and Joining Strings

Most strings start as literals in double quotes.

| Form | Example | Notes |
|---|---|---|
| Normal literal | "Badami" | Backslash starts an escape such as \n |
| Verbatim literal | @"C:\Temples" | Backslashes are plain characters |
| Raw literal | """text""" | Holds quotes and new lines as they are |
| Joining | city + " " + place | Creates a new string |
| Empty | string.Empty or "" | A string with zero characters |

Later in Module 4 you will meet string interpolation which is the neater way to build text from values.

### 2.1 Escape sequences

A backslash inside a normal literal gives the next character a special meaning.

```csharp
Console.WriteLine("Line one\nLine two");
Console.WriteLine("Name:\tShilpa");
Console.WriteLine(@"C:\Temples\Badami");
Console.WriteLine("She said \"welcome\"");
```

```plaintext
Line one
Line two
Name:	Shilpa
C:\Temples\Badami
She said "welcome"
```

`\n` starts a new line and `\t` adds a tab. `\"` puts a quote inside the text. The @ prefix turns escapes off which suits Windows paths.

---

## 3. Useful String Methods

The string type comes with dozens of methods. These are the ones you will use most.

| Member | What it returns |
|---|---|
| Length | The number of characters |
| ToUpper and ToLower | A copy in upper or lower case |
| Trim | A copy with spaces removed from both ends |
| Contains and StartsWith | True or False |
| IndexOf | The position of the first match or minus one |
| Substring(start, length) | A part of the string |
| Replace | A copy with every match replaced |
| Split | An array of the pieces between a separator |

Positions start at zero. The first character of a string is at index 0.

---

## 4. A Demo with a Tour Label

This program builds a label and runs it through the common methods. It needs .NET 10 or newer to run as a single file.

```csharp
string city = "Badami";
string place = "  Cave Temples  ";
string label = city + " " + place.Trim();
Console.WriteLine(label);
Console.WriteLine(label.Length);
Console.WriteLine(label.ToUpper());
label.ToUpper();
Console.WriteLine(label);
Console.WriteLine(label.Contains("Cave"));
Console.WriteLine(label.IndexOf("Cave"));
Console.WriteLine(label.Substring(7, 4));
Console.WriteLine(label.Replace("Temples", "Paintings"));
Console.WriteLine(label == "Badami Cave Temples");
Console.WriteLine(string.Equals("badami", city, StringComparison.OrdinalIgnoreCase));
string[] parts = "red,ochre,green".Split(',');
Console.WriteLine(parts.Length + " colours and the first is " + parts[0]);
```

Save it as label.cs and run `dotnet run label.cs`. The output is below.

```plaintext
Badami Cave Temples
19
BADAMI CAVE TEMPLES
Badami Cave Temples
True
7
Cave
Badami Cave Paintings
True
True
3 colours and the first is red
```

1. Trim removes the spaces around Cave Temples so the label is Badami Cave Temples with 19 characters.
2. The first ToUpper prints the upper case copy. The second call throws its result away so label is still unchanged.
3. IndexOf finds Cave at position 7 because Badami and the space fill positions 0 to 6.
4. `Substring(7, 4)` takes four characters from position 7 which is Cave.
5. `==` compares the characters of two strings so it prints True.
6. `StringComparison.OrdinalIgnoreCase` ignores case so badami matches Badami.
7. Split on a comma gives three pieces and the first one is red.

Try these changes yourself.

- Store the result with `label = label.ToUpper();` and print label again.
- Print `label.IndexOf("Fort")` and explain the result.
- Split "Badami Cave Temples" on a space and print every piece.

---

## 5. StringBuilder for Many Changes

Joining strings inside a long loop creates a new string on every step.

![Joining with plus in a loop builds a whole new string each step and leaves garbage while StringBuilder appends into one growing buffer and calls ToString once at the end](../images/csharp-strings/builder.png)

*Why StringBuilder is faster in loops*

```csharp
var sb = new System.Text.StringBuilder();
sb.Append("Cave 1");
sb.Append(" and Cave 2");
string tour = sb.ToString();
```

For a few joins plain + is fine and easier to read. Reach for StringBuilder when you join inside a loop that runs hundreds of times.

---

## 6. Common Mistakes

These cause many string bugs.

- Calling a method like Replace and forgetting to store the returned string.
- Comparing user input with == when case should not matter.
- Forgetting that IndexOf returns minus one when nothing matches.
- Building a large report with + inside a loop.

> **Golden Rule**
> 
> Strings never change in place. Always store the result of a string method if you want to keep it.

---

## 7. Interview Questions

Strings are a favourite interview topic.

| Question | Answer |
|---|---|
| Is string a value type or a reference type? | A reference type that is immutable |
| Why does == work on strings? | The string type compares characters and not references |
| What is a verbatim string? | A literal with an @ prefix where backslashes are plain characters |
| When should you use StringBuilder? | When you build a string with many appends such as inside a loop |
| How do you compare ignoring case? | Use string.Equals with StringComparison.OrdinalIgnoreCase |

---

## 8. Quick Revision

Remember these points.

- A string is an immutable reference type.
- String methods return new strings and leave the original alone.
- == compares the characters of two strings.
- Use @ for paths and escapes like \n for special characters.
- Use StringBuilder for many appends in a loop.

The next lesson **Constants and readonly** shows how to lock values so they can never be changed by mistake.

