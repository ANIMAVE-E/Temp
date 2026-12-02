# String Methods

*Java › Strings*

Source: https://algorithmxlr8.io/languages/java/module-9-strings/string-methods

String comes with a large toolbox of built in methods for measuring, slicing, searching, reshaping, and splitting text. A handful of them, length, charAt, substring, indexOf, contains, toUpperCase, toLowerCase, trim, strip, replace, and split, cover the overwhelming majority of everyday text handling in real programs.  
This topic walks through each one with a real, runnable example, plus the small gotchas around indexing and matching that trip people up the first time.

---

## 1. Measuring and Accessing Characters: length() and charAt()

**length()** returns the number of characters in a String as an int. **charAt(index)** returns the single character at a given position, using zero based indexing, so the first character is at index 0 and the last is at index length() minus 1.

Calling charAt() with an index that is negative or greater than or equal to length() throws a StringIndexOutOfBoundsException at runtime rather than returning some default value, so it is worth double checking the bound whenever the index comes from user input or a calculation rather than a fixed constant.

![The string hello shown with each character labeled by its zero based index from 0 through 4](images/string-methods/1784223330739-732356860.png)

*Indexing always starts at zero, the last valid index is length minus one.*

```java
String word = "hello";
System.out.println(word.length());   // 5
System.out.println(word.charAt(0));  // h
System.out.println(word.charAt(4));  // o
// word.charAt(5);                   // throws StringIndexOutOfBoundsException
```

> **The last valid index is always length() minus one**
>
> A five character string has valid indexes 0 through 4, not 0 through 5. Reaching for charAt(word.length()) is an extremely common off by one mistake.

---

## 2. Extracting Substrings: substring()

**substring(beginIndex)** returns everything from beginIndex through the end of the string. **substring(beginIndex, endIndex)** returns the characters from beginIndex up to, but not including, endIndex. The end index is always exclusive, which is the single most common source of off by one bugs with this method.

![Extracting characters at index 2 and 3 with substring(2, 4), index 4 itself is not included](images/string-methods/1784223333864-681202705.png)

*substring stops right before the end index, it never includes the character living there.*

```java
String word = "hello";
System.out.println(word.substring(2));     // llo, everything from index 2 onward
System.out.println(word.substring(2, 4));  // ll, indexes 2 and 3 only, 4 is excluded
System.out.println(word.substring(0, 0));  // an empty string, a valid, non-error result
```

> **substring(x, x) is a valid empty string, not an error**
>
> Passing the same value for both indexes returns "" rather than throwing, which is a handy building block when a computed length happens to be zero.

---

## 3. Searching Inside a String: indexOf() and contains()

**indexOf(text)** scans left to right and returns the index of the first occurrence of text, or negative one if it never appears at all. It never throws for a missing match, so the caller has to explicitly check for the negative one return value.

**contains(text)** is simpler to read at a call site when the exact position does not matter, it just returns a boolean, and under the hood it is implemented on top of indexOf(), checking whether the result is not negative one.

![indexOf returns a real position when it finds a match, and negative one when it does not, contains just turns that into a boolean](images/string-methods/1784223336114-319019469.png)

*contains is a boolean-flavored convenience wrapper around indexOf.*

```java
String sentence = "hello world";
System.out.println(sentence.indexOf("world")); // 6
System.out.println(sentence.indexOf("java"));   // -1, not found
System.out.println(sentence.contains("world")); // true
System.out.println(sentence.contains("java"));  // false
```

| Method | Returns | Missing Match Behavior |
|---|---|---|
| indexOf(text) | int, the starting index of the first match | Returns -1, never throws |
| indexOf(text, fromIndex) | int, first match at or after fromIndex | Returns -1, never throws |
| contains(text) | boolean | Returns false |

> **Forgetting to check for -1 is a very common bug**
>
> Passing an indexOf() result straight into substring() without checking for -1 first eventually throws a StringIndexOutOfBoundsException the moment the search text is not actually present.

---

## 4. Changing Case: toUpperCase() and toLowerCase()

**toUpperCase()** and **toLowerCase()** return a brand new String with every letter converted, they never modify the original, since String is immutable, a fact covered in full in a later topic in this module.

Both methods have a Locale sensitive side to them. The no argument versions use the JVM's default locale, which is usually fine, but can occasionally produce surprising results, the classic example is the Turkish locale, where the uppercase form of a lowercase i is not the plain letter I most developers expect. Passing Locale.ROOT explicitly avoids any locale dependent surprises when converting things like codes or identifiers rather than natural language text.

```java
String name = "Riya";
System.out.println(name.toUpperCase()); // RIYA
System.out.println(name.toLowerCase()); // riya

// Locale independent conversion for things like status codes, not natural text
String code = "success".toUpperCase(java.util.Locale.ROOT); // SUCCESS
```

> **Use Locale.ROOT for identifiers, codes, and protocol values**
>
> Reserve the plain, locale sensitive toUpperCase() and toLowerCase() for genuinely user facing natural language text. For internal identifiers, status codes, or anything compared programmatically, toUpperCase(Locale.ROOT) avoids locale-specific surprises entirely.

---

## 5. Removing Whitespace: trim() and strip()

**trim()** removes any leading and trailing characters whose code point is less than or equal to U+0020, which covers the ordinary ASCII space along with a handful of control characters, but nothing beyond that.

**strip()**, added in Java 11, is the more correct, Unicode aware replacement, it removes anything Character.isWhitespace() considers whitespace, which includes a broader range of Unicode space characters that trim() simply does not recognize. stripLeading() and stripTrailing() do the same thing but from only one side.

![trim only strips plain ASCII space and below, strip additionally recognizes the full Unicode definition of whitespace](images/string-methods/1784223338065-890393151.png)

*strip is the modern, Unicode-correct choice, trim only understands ASCII space.*

```java
String padded = "   hello   ";
System.out.println("[" + padded.trim() + "]");   // [hello]
System.out.println("[" + padded.strip() + "]");  // [hello]

String leading = "   hello";
System.out.println("[" + leading.stripLeading() + "]");  // [hello]
```

> **Prefer strip() in new code**
>
> strip(), stripLeading(), and stripTrailing() were added specifically to fix trim()'s narrow, ASCII only definition of whitespace. Unless a codebase specifically needs to run on a version older than Java 11, strip() is the more correct default choice.

---

## 6. Replacing Text: replace()

**replace(target, replacement)** returns a new String with every literal occurrence of target swapped for replacement. It matters that this is a **literal** replacement, not a regular expression, unlike replaceAll(), which does treat its first argument as a regex pattern. A period or a plus sign passed to replace() is matched as an ordinary character, not a wildcard.

```java
String path = "2024.01.15";
System.out.println(path.replace(".", "-")); // 2024-01-15, the period is matched literally

String greeting = "hi hi hi";
System.out.println(greeting.replace("hi", "hello")); // hello hello hello

// Character overload
System.out.println("mississippi".replace('s', 'z')); // mizzizzippi
```

> **replace() versus replaceAll(), pick the right one on purpose**
>
> replace() treats its arguments as plain literal text, always. replaceAll() treats its first argument as a regular expression. Calling replaceAll(".", "-") on a version number replaces every single character, not just the periods, because a bare period is a regex wildcard.

---

## 7. Splitting Into Parts: split()

**split(regex)** breaks a String into pieces wherever the given regular expression matches, and returns the pieces as a String array. It is one of the most common ways to turn a single line of raw text, like a comma separated row, into individual fields ready for further processing.

![Splitting a comma separated line produces an array holding each field as its own separate String element](images/string-methods/1784223340148-161886407.png)

*split turns one long String into an array of shorter Strings around each match.*

```java
String csvLine = "Riya,29,Bengaluru";
String[] fields = csvLine.split(",");

System.out.println(fields.length);   // 3
System.out.println(fields[0]);       // Riya
System.out.println(fields[2]);       // Bengaluru

// A regex special character must be escaped, a period needs \\.
String[] parts = "2024.01.15".split("\\.");
System.out.println(parts[1]); // 01
```

> **split() takes a regex, so regex special characters need escaping**
>
> Splitting on a period, a plus sign, or a pipe character without escaping it produces unexpected results, or an empty array, because those characters mean something specific in a regular expression rather than matching themselves literally.

---

## 8. A Real Example: Parsing a Raw Data Line

A common everyday task is turning one messy line of raw text, extra spaces and all, into clean, structured data. This combines several of the methods above in a single realistic pipeline: strip the outer whitespace first, split into fields, then clean up each individual field.

![A raw padded CSV line is stripped, then split into fields, then one field is uppercased, ending as clean structured data](images/string-methods/1784223341975-830524220.png)

*Real parsing code almost always chains several String methods together in sequence.*

```java
String rawLine = "   riya , 29 , bengaluru   ";

String cleaned = rawLine.strip();               // "riya , 29 , bengaluru"
String[] fields = cleaned.split(",");            // ["riya ", " 29 ", " bengaluru"]

String name = fields[0].strip().toUpperCase();   // RIYA
int age = Integer.parseInt(fields[1].strip());   // 29
String city = fields[2].strip();                 // bengaluru

System.out.println(name + " is " + age + " and lives in " + city);
// RIYA is 29 and lives in bengaluru
```

> **Every field usually needs its own strip() after a split**
>
> split() only removes the delimiter itself, whatever whitespace surrounds each field is left untouched, so calling strip() again on every individual field after splitting is standard practice when parsing loosely formatted text.

---

## 9. Key Takeaways

- length() returns the character count, charAt(index) returns one character at a zero based index, and reading past index length() minus one throws a StringIndexOutOfBoundsException.
- substring(begin, end) treats the end index as exclusive, the character at end itself is never included in the result.
- indexOf() returns -1 when nothing matches instead of throwing, contains() is a boolean convenience wrapper built on top of it.
- toUpperCase() and toLowerCase() are locale sensitive by default, pass Locale.ROOT for identifiers and codes to avoid locale dependent surprises.
- trim() only strips plain ASCII space and below, strip() (Java 11 and newer) is the Unicode aware, more correct replacement.
- replace() always matches literal text, split() and replaceAll() both treat their argument as a regular expression, mixing these up is a very common bug.
