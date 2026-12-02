# String Formatting

*Java › Strings*

Source: https://algorithmxlr8.io/languages/java/module-9-strings/string-formatting

Every String method covered so far edits or reads text that already exists. **String formatting** is about producing new, precisely shaped text: numbers padded to a fixed width, a template filled in with values, a multi-line block of JSON or SQL written exactly as it should look, several pieces stitched together with a separator. Java gives four different tools for this, and picking the right one for the situation is its own skill.  
This topic revisits **String.format()** with a sharper focus on what makes it a String-class method rather than a console-printing mechanic, then covers **text blocks** (Java 15's triple-quote multi-line strings and their indentation rules), **String.join()**, **String.repeat()**, and closes with a practical guide to choosing between concatenation, StringBuilder, String.format, and text blocks.

---

## 1. String.format(): The String-Returning Sibling of printf

**String.format(pattern, args)** is a static method defined directly on the String class. It uses the exact same specifier syntax as System.out.printf, percent-d for integers, percent-s for text, percent-f for decimals, width and precision numbers, flags like the minus sign for left-justify. The difference that matters here is what each one does with the result: printf writes formatted text straight to the console and hands back nothing useful, while String.format builds the exact same text and hands it back as an ordinary String, ready to be stored, returned from a method, logged, or passed somewhere else. Nothing is printed unless the caller chooses to print it.

![String.format returns a new String while System.out.printf writes directly to the console using the same underlying formatting engine](images/string-formatting/1784226496901-91639966.png)

*Same specifier syntax, different destination for the result.*

Two features of String.format go beyond the basics: **argument index** lets a single argument be reused at multiple positions by writing its position number before a dollar sign, percent-1-dollar-s inserts argument one, percent-2-dollar-s inserts argument two, and so on, in any order, as many times as needed. There is also a **Locale-aware overload**, String.format(Locale, pattern, args), which changes how grouping separators and decimal points are written to match a region's conventions.

```java
String order = String.format("Order %-10s Qty: %3d Price: $%6.2f", "A101", 5, 19.99);
System.out.println(order);

// Reuse the same argument at more than one position with an argument index
String greeting = String.format("%1$s, welcome back %1$s!", "Maria");
System.out.println(greeting); // Maria, welcome back Maria!

// Locale-aware grouping and decimal separators
String price = String.format(java.util.Locale.GERMANY, "%,.2f", 1234567.891);
System.out.println(price); // 1.234.567,89, grouping dots and a decimal comma
```

| Flag | Meaning | Example |
|---|---|---|
| Minus sign before width | Left justify inside the given width instead of the default right justify | percent-minus-10-s pads a short string with trailing spaces |
| Comma | Insert grouping separators for large numbers | percent-comma-dot-2-f on 1234567.89 prints 1,234,567.89 |
| Plus sign | Always show a sign on numbers, even positive ones | percent-plus-d on 42 prints plus42 |
| Zero | Pad with leading zeros instead of spaces | percent-05-d on 42 prints 00042 |

> **String.format() has to be captured or printed, it never prints on its own**
>
> Calling String.format("Total: %d", total); alone does nothing visible, the returned String is simply discarded. It has to be assigned to a variable or wrapped in System.out.println to actually be seen, unlike printf which writes to the console as a side effect of the call itself.

---

## 2. Text Blocks: Multi-Line Strings with Triple Quotes

Writing a multi-line piece of text, a JSON payload, a SQL query, an HTML snippet, as an ordinary String literal meant either concatenating a series of short lines with plus signs and explicit newline escapes, or escaping every embedded double quote by hand. Both were tedious and made the actual shape of the text hard to see in the source code. **Text blocks**, standardized in Java 15, solve this directly: a block of text opened and closed with three double quotes can span as many lines as needed, written exactly as it should read, with no line-by-line escaping required.

A text block opens with three double quotes followed immediately by a line break, nothing else may sit on that opening line. The content lines follow exactly as typed, and the block closes with another three double quotes, either on its own line or directly after the final character of content. Once compiled, a text block produces an ordinary immutable String, identical in every way to one built with traditional escapes, it is purely a more readable way to write the source code.

![A traditional escaped string literal and an equivalent text block compile down to the exact same characters in memory](images/string-formatting/1784226501142-674305639.png)

*Text blocks change how the source reads, not what the resulting String contains.*

```java
String traditional = "{\n" +
        "  \"name\": \"Maria\",\n" +
        "  \"role\": \"Engineer\"\n" +
        "}";

String textBlock = """
        {
          "name": "Maria",
          "role": "Engineer"
        }""";

System.out.println(traditional.equals(textBlock)); // true, both produce the exact same String
```

| Feature | Traditional String Literal | Text Block |
|---|---|---|
| Embedding double quotes | Every quote must be escaped with a backslash | Ordinary quotes usually need no escaping at all |
| Multiple lines | Requires plus concatenation or explicit newline escapes | Written naturally across real lines in the source |
| Leading and trailing white space | Kept exactly as typed, character for character | Incidental white space is stripped automatically by the compiler |
| Minimum Java version | Any version | Java 15 or later |

---

## 3. Text Block Indentation Rules

The compiler does not keep every leading space typed in front of each line of a text block, otherwise a block indented to match the surrounding code would carry that indentation into the actual String content, which is rarely what's wanted. Instead it strips what the specification calls **incidental white space**. The line holding the opening triple quote is never part of the content, only the lines after it count. Trailing white space at the end of every line is always removed automatically, regardless of anything else.

For leading white space, the compiler looks at the minimum indentation found among all non-blank content lines **and** the line holding the closing triple quote, then strips exactly that many leading spaces from every line. This has a practical consequence: where the closing delimiter is placed controls how much indentation survives. Lining the closing quotes up with the content strips all of the incidental indentation cleanly, pulling the closing quotes back further left than the content leaves some of that indentation in the final String.

![Where the closing triple quote sits determines how much leading indentation is treated as incidental and stripped from every content line](images/string-formatting/1784226502872-491812679.png)

*The closing delimiter's column, not just the content's, decides how much indentation is stripped.*

```java
String aligned = """
        Line One
        Line Two
        """;
// closing quote lines up with the content, all shared indentation is stripped

String lessIndented = """
        Line One
        Line Two
    """;
// closing quote sits further left than the content, so less indentation counts
// as common, and some of it survives in the result

System.out.println(aligned.equals(lessIndented)); // false, the two contain different leading white space
```

> **Moving the closing triple quote is a real, easy to miss source of bugs**
>
> Reformatting or re-indenting a text block and accidentally leaving the closing triple quote at a different column than before silently changes the stored String, even though the visible content looks unchanged. Align the closing delimiter with the content whenever the intent is to strip indentation completely.

---

## 4. Escapes Inside Text Blocks and the formatted() Method

Text blocks still support the same escape sequences as ordinary strings, backslash-t for a tab, backslash-n for an explicit newline, backslash-backslash for a literal backslash, Unicode escapes, all of them work exactly as before. Two escapes exist specifically for text blocks: a backslash placed at the very end of a line suppresses the line break that would otherwise be inserted there, letting a long logical line be wrapped across multiple source lines without adding a real newline to the String. A backslash followed by a lowercase s inserts a single space that is protected from the automatic trailing white space stripping described above.

Alongside text blocks, Java 15 also added an instance method, **formatted(Object...)**, directly on String. someString.formatted(args) is exactly equivalent to String.format(someString, args), just called the other way round, on the string itself rather than passing it as an argument. It reads especially naturally when the format string is a text block sitting right there in the code, the specifiers and the values that fill them stay visually close together.

```java
String template = """
        Name: %s
        Role: %s
        Years: %d
        """;

String filled = template.formatted("Maria", "Engineer", 4);
System.out.println(filled);
// Name: Maria
// Role: Engineer
// Years: 4
```

> **formatted() and String.format() do the same work, just called differently**
>
> template.formatted("Maria") and String.format(template, "Maria") produce an identical result. formatted() is simply an instance method version, useful when the format string already exists as a text block or variable and calling a method directly on it reads more naturally than wrapping it in String.format.

---

## 5. String.join(): Joining Pieces into One String

**String.join(delimiter, elements)** is a static method that stitches several pieces of text together with a chosen delimiter placed between each pair, and never before the first piece or after the last one. It comes in two overloads, one accepting a variable number of String arguments directly, the other accepting any Iterable of CharSequence values such as a List, so it works equally well on a handful of literal values or on a collection built up elsewhere in a program.

![String.join places the delimiter strictly between each pair of elements, never before the first or after the last](images/string-formatting/1784226504573-818951011.png)

*Three separate pieces of text become one String with a chosen separator between them.*

```java
String csv = String.join(",", "apple", "banana", "cherry");
System.out.println(csv); // apple,banana,cherry

java.util.List<String> tags = java.util.List.of("java", "strings", "tutorial");
String tagLine = String.join(" ", tags);
System.out.println(tagLine); // java strings tutorial

String path = String.join("/", "usr", "local", "bin");
System.out.println(path); // usr/local/bin
```

---

## 6. String.repeat(): Repeating a String N Times

**String.repeat(count)**, added in Java 11, returns a new String consisting of the original string's characters concatenated to itself the given number of times, with nothing inserted between repetitions. It reads far more clearly than the older workaround of building a loop around a StringBuilder just to repeat one short piece of text, and it is the natural tool for generating a fixed-width divider line or padding a value out to a set length.

![Calling repeat(3) on a short string produces a new string containing that content concatenated to itself three times in a row](images/string-formatting/1784226506407-344272966.png)

*repeat builds a new String directly, with nothing between each copy.*

```java
System.out.println("ab".repeat(3));   // ababab
System.out.println("=".repeat(20));   // twenty equals signs, a quick divider line
System.out.println("no".repeat(0));   // empty string, zero repeats is valid
```

> **A negative count throws, it does not silently return an empty string**
>
> "x".repeat(-1) throws an IllegalArgumentException immediately. Only zero and positive counts are accepted, zero is perfectly valid and simply returns an empty String.

---

## 7. A Real Example: Combining All Four Tools

A short receipt generator shows these tools working together rather than in isolation: String.join collapses a list of purchased items into one line, String.repeat draws a divider, and a text block holding format specifiers is filled in with formatted() in one step.

```java
java.util.List<String> items = java.util.List.of("Laptop", "Mouse", "Keyboard");
String itemLine = String.join(", ", items);

String receipt = """
        RECEIPT
        %s
        Items: %s
        Total: $%.2f
        """.formatted("=".repeat(20), itemLine, 1499.97);

System.out.println(receipt);
// RECEIPT
// ====================
// Items: Laptop, Mouse, Keyboard
// Total: $1499.97
```

---

## 8. Choosing the Right Tool

With concatenation, StringBuilder, String.format, and text blocks all available, the choice comes down to what shape of text is being built and how it is being built. A single one-off join of a few known values is fine as plain concatenation. Text accumulated piece by piece across a loop belongs in a StringBuilder, for the same reason covered earlier in this module, repeated concatenation copies everything built so far on every step. Precise layout, padded columns, fixed decimal places, locale-aware numbers, calls for String.format or formatted(). A multi-line literal that should read on the page the way it will actually look, JSON, SQL, HTML, a help message, is exactly what text blocks exist for.

![A decision flow moving from whether the content is multi-line literal text, to whether it is built inside a loop, to whether precise numeric formatting is needed, landing on text blocks, StringBuilder, String.format, or plain concatenation respectively](images/string-formatting/1784226513408-909682319.png)

*Four tools, four different shapes of problem, none of them a universal default.*

| Tool | Best For | Mutable | Loop Performance |
|---|---|---|---|
| Plus concatenation | A single, one-off join of a few known values | No, a new String on every use | Poor inside a loop, fine used sparingly |
| StringBuilder | Building text incrementally, especially across a loop | Yes, one buffer edited in place | Efficient, roughly proportional to total length |
| String.format or formatted() | Precise layout, padding, decimal places, locale | No, always returns a new String | Fine for occasional calls, avoid in tight loops |
| Text blocks | Multi-line literal content such as JSON, SQL, or HTML | No, an ordinary immutable String | No different from any other literal |

---

## 9. Key Takeaways

- String.format() is a static method on String that returns a new String, it never prints anything itself, unlike System.out.printf which writes straight to the console using the same specifier syntax.
- Argument index, percent-1-dollar-s and so on, lets one argument be reused at several positions, and the Locale overload of String.format adapts grouping and decimal separators to a region's conventions.
- Text blocks, standardized in Java 15, let multi-line text be written with triple quote delimiters and no per-line escaping, compiling down to an ordinary String identical to one built the traditional way.
- Text block indentation stripping is driven by the minimum indentation among the content lines and the line holding the closing triple quote, moving that closing delimiter changes how much leading white space survives.
- String.join() stitches elements together with a delimiter placed strictly between them, and String.repeat() builds a new string by concatenating the original to itself a given number of times, both are the clear, direct tools for their specific jobs.
- Choosing between concatenation, StringBuilder, String.format, and text blocks comes down to the shape of the problem: a one-off join, an incremental build inside a loop, precise numeric layout, or multi-line literal content, respectively.
