# Verbatim and Raw String Literals

*C# › Strings Deep Dive*

Source: https://algorithmxlr8.io/languages/csharp/module-9-strings-deep-dive/csharp-verbatim-and-raw-string-literals

C# has three ways to write a string literal. Regular strings use backslash escapes and verbatim strings start with `@` and treat backslashes as plain characters. Raw string literals start with three double quotes and need no escapes at all.

![Text with backslashes and quotes can be written as a regular string with escapes or a verbatim string with doubled quotes or a raw string with no escapes](../images/csharp-verbatim-and-raw-string-literals/overview.png)

*Three literal styles for the same text*

This lesson compares the three styles and shows where each one fits. You will write file paths and quoted speech and a JSON body. You will also learn how raw strings trim indentation and how to mix them with interpolation.

---

## 1. Why Other Literal Styles Exist

Escapes make some text very hard to read.

### 1.1 A story from Junagadh

> 💡 **Step by Step**
> 
> - Bhumi exports Kesar mangoes from Junagadh and Hitesh writes the tool that sends orders to a buyer's API.
> - His JSON body was a regular string full of backslash quotes and he kept missing one.
> - Windows file paths for invoices had double backslashes everywhere.
> - He switched to verbatim strings for paths and raw strings for JSON and the bugs stopped.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of sending a message through a translator. With a regular string you must add special signs so the translator knows what you mean. A verbatim string tells the translator to copy most things as they are. A raw string is a sealed envelope that is delivered exactly as written.
> 
> **The special signs are escape sequences. Copy as written is verbatim. The sealed envelope is the raw literal.**

---

## 2. Regular Strings and Escapes

A regular string treats the backslash as the start of an escape sequence.

| Escape | Meaning |
|---|---|
| `\n` | New line |
| `\t` | Tab |
| `\\` | One backslash |
| `\"` | One double quote |
| `\u20B9` | A Unicode character such as the rupee sign |

This works but a path like `"C:\\shop\\bills"` is hard to read and easy to get wrong.

---

## 3. Verbatim Strings

Put `@` before the opening quote to make a verbatim string.

- Backslashes are plain characters so `@"C:\shop\bills"` is a normal path.
- A double quote is written as two double quotes.
- The string can span several lines and keeps the new lines.
- Combine with interpolation as `$@"..."` or `@$"..."`.

Verbatim strings fit Windows paths and regular expressions well.

---

## 4. Raw String Literals

Raw strings arrived in C# 11 and start and end with at least three double quotes.

```csharp
string regular = "He said \"hi\"\nPath C:\\data";
string verbatim = @"He said ""hi""
Path C:\data";
string raw = """
    He said "hi"
    Path C:\data
    """;
Console.WriteLine(regular == verbatim.ReplaceLineEndings("\n"));
```

All three hold the same text. The last line prints True after making line endings the same. In the raw version quotes and backslashes need nothing special.

### 4.1 How indentation is trimmed

A multi line raw string starts on the line after the opening quotes and ends on the line before the closing quotes.

![The closing quotes sit after four spaces so the compiler removes four spaces from every line and Line two keeps its extra two spaces](../images/csharp-verbatim-and-raw-string-literals/indent.png)

*The closing quotes decide how much indentation is removed*

1. The compiler looks at how far the closing quotes are indented.
2. It removes exactly that whitespace from the start of every content line.
3. Extra spaces beyond that stay in the string.
4. A content line with less indentation than the closing quotes is a compile error.

### 4.2 Raw strings with interpolation

Add `$` before the quotes to interpolate. When the text itself has braces like JSON use `$$`. Then single braces are plain text and `{{name}}` inserts a value. If the text contains three quotes in a row open with four quotes instead.

---

## 5. Full Demo Program

This program builds paths and a quote and a JSON order for a mango shipment. It needs .NET 10 or newer to run with `dotnet run mango.cs`.

```csharp
string path1 = "C:\\shop\\bills\\nov.txt";
string path2 = @"C:\shop\bills\nov.txt";
Console.WriteLine(path1 == path2);
Console.WriteLine(path2);

string quote = @"Bhumi said ""ship it"" today";
Console.WriteLine(quote);

string item = "Kesar Mango";
int boxes = 12;
string json = $$"""
    {
      "item": "{{item}}",
      "boxes": {{boxes}}
    }
    """;
Console.WriteLine(json);

string note = """
    Line one has "quotes"
      Line two is indented
    """;
Console.WriteLine(note);

string two = "Box 1\nBox 2";
Console.WriteLine(two);
```

Here is the output.

```plaintext
True
C:\shop\bills\nov.txt
Bhumi said "ship it" today
{
  "item": "Kesar Mango",
  "boxes": 12
}
Line one has "quotes"
  Line two is indented
Box 1
Box 2
```

1. The escaped path and the verbatim path hold the same text so the first line is True.
2. Doubled quotes in the verbatim string print as single quotes.
3. The `$$` raw string keeps the JSON braces and fills in the item and box count.
4. The second raw string keeps two extra spaces on its second line.
5. `\n` in a regular string splits Box 1 and Box 2 onto two lines.

Try these changes yourself.

- Move the closing quotes of `note` two spaces to the left and predict the output.
- Add a price field to the JSON using another `{{ }}` hole.
- Write the rupee sign with `\u20B9` in a regular string and print it.

---

## 6. Common Mistakes

These are common when people first try these literals.

- Writing `\"` inside a verbatim string where a doubled quote is needed.
- Putting text on the same line as the opening quotes of a multi line raw string.
- Indenting a content line less than the closing quotes.
- Using a single `$` raw string for JSON so every brace starts a hole.

> **Golden Rule**
> 
> Use regular strings for short text and verbatim strings for paths. Use raw strings for JSON or SQL or anything with many quotes.

---

## 7. Interview Questions

These test practical string knowledge.

| Question | Short answer |
|---|---|
| What does @ do before a string? | Makes it verbatim so backslashes are plain |
| How do you write a quote in a verbatim string? | Write two double quotes |
| What are raw string literals? | C# 11 strings in triple quotes with no escapes |
| How is indentation removed in a raw string? | It drops the indent that the closing quotes sit at |
| How do you keep JSON braces in an interpolated raw string? | Use $$ and write holes with double braces |

---

## 8. Quick Revision

Keep these points handy.

- Regular strings use backslash escapes.
- Verbatim strings start with @ and double the quotes.
- Raw strings use three or more quotes and need no escapes.
- Closing quotes set the indentation to trim.
- Use $$ for interpolated raw strings that contain braces.

The next lesson **Regular Expressions** shows how to match and extract patterns from text.

