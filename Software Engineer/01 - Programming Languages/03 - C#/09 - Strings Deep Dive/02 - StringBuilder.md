# StringBuilder

*C# › Strings Deep Dive*

Source: https://algorithmxlr8.io/languages/csharp/module-9-strings-deep-dive/csharp-stringbuilder

`StringBuilder` is a class for building text piece by piece without creating a new string at every step. It keeps a growing buffer of characters that you can append to and edit. When you are done you call `ToString` once to get the final string.

![Using plus equals in a loop copies all old text every time and leaves thousands of throwaway strings while StringBuilder appends into one buffer and copies once at the end](../images/csharp-stringbuilder/overview.png)

*Plus equals in a loop compared with StringBuilder*

This lesson explains why joining strings in a loop is slow and how StringBuilder fixes it. You will use Append and Insert and Replace and Remove with method chaining. You will also learn when plain concatenation is still the better choice.

---

## 1. Why StringBuilder Exists

Adding to a string in a loop hides a big cost.

### 1.1 A story from Jhunjhunu

> 💡 **Step by Step**
> 
> - Komal runs heritage walks through the painted havelis of Jhunjhunu and Vikram prints her daily ticket sheets.
> - His code built the sheet with `+=` inside a loop over every guest.
> - On festival days with thousands of guests the sheet took several seconds to build.
> - Switching the loop to a StringBuilder made it finish almost instantly.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of writing a long letter. One way is to rewrite the whole letter on a fresh page every time you add a sentence. The other way is to keep writing on the same notebook and photocopy it once at the end.
> 
> **Rewriting on a fresh page is string plus equals. The notebook is the StringBuilder buffer. The final photocopy is the call to ToString.**

---

## 2. The Cost of Plus Equals

A string cannot change after it is created. So this loop makes a brand new string on every pass.

```csharp
string report = "";
for (int i = 0; i < 10000; i++)
{
    report += i + ",";
}
```

Each pass copies all the text built so far plus the new piece. The total work grows with the square of the number of pieces. Ten thousand passes copy tens of millions of characters and leave behind ten thousand strings for the garbage collector.

---

## 3. Core Methods

StringBuilder lives in the `System.Text` namespace so add `using System.Text;` at the top.

| Member | What it does |
|---|---|
| `Append(x)` | Adds text or a number or a char at the end |
| `AppendLine(x)` | Adds text and then a new line |
| `Insert(i, x)` | Puts text at position i |
| `Replace(a, b)` | Replaces every a with b inside the buffer |
| `Remove(i, n)` | Deletes n characters starting at i |
| `Clear()` | Empties the buffer so you can reuse it |
| `Length` and `sb[i]` | Current size and one character |
| `ToString()` | Builds the final immutable string |

Most methods return the same builder so you can chain calls like `sb.Append("a").Append("b")`.

---

## 4. How It Works Inside

A StringBuilder keeps spare room so most appends just write into free space.

![A new StringBuilder starts with capacity 16 and each Append writes into free space or adds a bigger chunk when full before ToString makes one final string](../images/csharp-stringbuilder/buffer.png)

*Appends fill a buffer that grows in chunks*

1. A new builder starts with room for 16 characters unless you pass a capacity.
2. Append copies only the new piece into the free space.
3. When the buffer is full the builder adds a new larger chunk and keeps the old text where it is.
4. `ToString` walks the chunks and copies the text into one string.

If you know the rough final size pass it to the constructor such as `new StringBuilder(4096)`. That avoids growing the buffer many times.

---

## 5. Full Demo Program

This program prints a ticket sheet and edits a ticket code. It needs .NET 10 or newer to run with `dotnet run tickets.cs`.

```csharp
using System.Text;

string[] guests = ["Tara", "Om", "Ruchi", "Dev"];
var sb = new StringBuilder();
sb.AppendLine("Haveli Walk Tickets");
for (int i = 0; i < guests.Length; i++)
{
    sb.Append(i + 1).Append(". ").Append(guests[i]).AppendLine();
}
sb.Append("Total: ").Append(guests.Length * 150).Append(" Rs");
Console.WriteLine(sb.ToString());

var code = new StringBuilder("JJN-");
code.Append(2026).Insert(0, "TKT-").Replace("-", "/");
Console.WriteLine(code);
Console.WriteLine($"Length {code.Length} | char 4 is {code[4]}");

code.Remove(0, 4);
Console.WriteLine(code);
code.Clear();
Console.WriteLine($"After Clear length is {code.Length}");
```

The output is below.

```plaintext
Haveli Walk Tickets
1. Tara
2. Om
3. Ruchi
4. Dev
Total: 600 Rs
TKT/JJN/2026
Length 12 | char 4 is J
JJN/2026
After Clear length is 0
```

1. `AppendLine` writes the heading and a new line.
2. Each loop pass chains four appends to write a numbered guest line.
3. The total line appends 600 because four guests pay 150 each.
4. The code starts as JJN dash and becomes TKT/JJN/2026 after Append and Insert and Replace.
5. Character 4 is J and Remove drops the first four characters.
6. `Clear` resets the length to 0.

Try these changes yourself.

- Pass a capacity of 256 to the first builder and confirm the output is the same.
- Use `sb.Insert(0, "Jhunjhunu ")` to add a prefix to the heading.
- Time the slow loop with `System.Diagnostics.Stopwatch` and compare it with a builder.

---

## 6. When Not to Use It

StringBuilder is not always the answer.

- Joining two or three values is clearer with `+` or string interpolation.
- Joining an array is simplest with `string.Join`.
- The compiler already turns `a + b + c` in one expression into a single concat call.
- Use a builder when you append inside a loop or across many method calls.

> **Golden Rule**
> 
> Reach for StringBuilder when the number of appends depends on data. For a fixed handful of pieces plain interpolation is fine.

---

## 7. Interview Questions

A classic topic in C# interviews.

| Question | Short answer |
|---|---|
| Why is += on strings slow in a loop? | Each pass creates a new string and copies all old text |
| Is StringBuilder mutable? | Yes. It edits its own buffer |
| What is the default capacity? | 16 characters |
| How do you get the final text? | Call ToString once |
| When is plain concatenation fine? | For a small fixed number of pieces |

---

## 8. Quick Revision

Keep these in mind.

- StringBuilder lives in System.Text and holds a mutable buffer.
- Append and AppendLine add text and return the builder for chaining.
- Insert and Replace and Remove edit the buffer in place.
- Pass a capacity when you know the rough final size.
- Use it for loops and plain interpolation for a few pieces.

The next lesson **String Immutability** explains why strings cannot change and what that means for memory and safety.

