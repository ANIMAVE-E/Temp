# Formatting Output

*Java › Input and Output*

Source: https://algorithmxlr8.io/languages/java/module-4-input-and-output/formatting-output

Getting a value onto the screen is easy, getting it to line up cleanly, with the right number of decimal places, is a separate skill. This topic goes deep on **String.format** and **printf**, the two format specifier driven tools Java gives you for exactly that.  
By the end, you will be able to build a genuinely readable, aligned table of output, not just a line of loosely concatenated values.

---

## 1. Two Ways to Format: printf and String.format

Java offers two entry points into the exact same formatting engine. **System.out.printf** formats text and writes it straight to the console in one step. **String.format** builds the formatted text and hands it back to you as a String, without printing anything.

They accept identical format strings and identical specifier rules, the only difference is what happens to the result. Use printf when you just want to print immediately, use String.format when you need to store the formatted text, log it, pass it to another method, or build it up piece by piece.

![printf and String.format share one formatting engine but differ in what they do with the result](images/formatting-output/1784216766056-230707817.png)

*Reach for String.format whenever the formatted text needs to be reused rather than printed immediately.*

```java
public class FormatVsPrintf {
    public static void main(String[] args) {
        double price = 49.5;

        System.out.printf("Price: %.2f%n", price);

        String message = String.format("Price: %.2f", price);
        System.out.println("Saved message: " + message);
    }
}
```

---

## 2. The %d, %s, and %f Specifiers

Every specifier begins with a percent sign followed by a conversion letter that tells Java which type of value to expect. The three you will use constantly are **%d** for integers, **%s** for strings (and, really, almost anything, since it calls toString), and **%f** for floating point numbers.

| Specifier | Expects | Example value | Example output |
|---|---|---|---|
| %d | int or long | 42 | 42 |
| %s | String, or any object | "Alice" | Alice |
| %f | double or float | 3.5 | 3.500000 |
| %c | char | 'A' | A |
| %b | boolean | true | true |

```java
int items = 3;
String name = "notebook";
double price = 5.0;
System.out.printf("%d x %s costs %f%n", items, name, price);
```

> **%f defaults to six decimal digits**
>
> Without an explicit precision, %f always prints six digits after the decimal point, even for a value like 5.0, which becomes 5.000000. Section 5 below covers controlling that precision directly.

---

## 3. Line Breaks with %n

Inside a format string, use **%n** for a line break, not the backslash n escape sequence. %n produces whichever line separator is correct for the operating system the program is running on, backslash n always produces a single line feed character regardless of platform.

```java
System.out.printf("Line one%nLine two%n");
```

> **%n only works inside format strings**
>
> %n is only meaningful to printf and String.format, it has no special meaning inside a plain string passed to println or print. Mixing the two up is a common source of literal, un-substituted percent n text appearing in output.

---

## 4. Controlling Width and Alignment

Placing a number directly after the percent sign sets a **minimum field width** in characters. By default the value is right aligned inside that width, padded with spaces on the left, adding a minus sign right after the percent flips it to left aligned instead.

![A full specifier is built from a percent sign, an optional width, an optional dot precision, and a conversion letter](images/formatting-output/1784216768289-698925795.png)

*Not every part is required, %d alone is a complete, valid specifier on its own.*

![A width of 10 with no flag right aligns text; adding a minus flag left aligns it instead](images/formatting-output/1784216770231-555112604.png)

*Alignment only changes where the padding spaces go, never the actual value or text itself.*

```java
System.out.printf("[%10s]%n", "Java");   // right aligned,  6 leading spaces
System.out.printf("[%-10s]%n", "Java");  // left aligned, 6 trailing spaces
```

---

## 5. Controlling Decimal Precision

For %f, a dot followed by a number sets the **precision**, the exact number of digits printed after the decimal point. Java rounds the value to fit, it does not simply cut digits off.

![The same value 3.14159 rounds differently depending on the requested precision](images/formatting-output/1784216771909-731785241.png)

*Precision always rounds to the nearest representable value at that many decimal digits, using standard rounding rules.*

```java
double pi = 3.14159;
System.out.printf("%.2f%n", pi); // 3.14
System.out.printf("%.4f%n", pi); // 3.1416
```

> **Precision applies to %s too, differently**
>
> On a string, a precision like %.3s means the maximum number of characters to print, truncating anything longer, rather than rounding a decimal value. The dot precision syntax is shared, but its meaning depends on the conversion letter it is attached to.

---

## 6. Combining Width and Precision

Width and precision can be combined on the same specifier: the width comes first, then a dot, then the precision, then the conversion letter. This single combination, width plus precision, is what makes clean, aligned currency or measurement columns possible.

```java
double firstPrice = 5.0;
double secondPrice = 129.99;
double thirdPrice = 3.5;

System.out.printf("%8.2f%n", firstPrice);
System.out.printf("%8.2f%n", secondPrice);
System.out.printf("%8.2f%n", thirdPrice);
// Output:
//     5.00
//   129.99
//     3.50
```

---

## 7. Building a Formatted Table

Combining everything above, a fixed width specifier per column turns repeated printf calls into a genuinely aligned table, the kind you would actually want to read.

![Applying the same fixed width specifiers to every row keeps every column perfectly aligned](images/formatting-output/1784216774203-130536804.png)

*The header row uses the same widths as the data rows, which is what makes the columns line up.*

```java
System.out.printf("%-12s%6s%10s%n", "Product", "Qty", "Price");
System.out.printf("%-12s%6d%10.2f%n", "Notebook", 3, 5.00);
System.out.printf("%-12s%6d%10.2f%n", "Pen", 12, 1.25);
System.out.printf("%-12s%6d%10.2f%n", "Backpack", 1, 45.99);
```

Notice the header row uses %-12s, %6s, and %10s, exactly the same widths as the data rows use for %-12s, %6d, and %10.2f. Matching the widths between header and data is what keeps every column lined up.

---

## 8. Common Formatting Mistakes

Formatting bugs almost never fail to compile, they show up only when the program runs, which makes them easy to miss during a quick glance at the code.

![Three mistakes that repeatedly break formatted output: type mismatches, missing newlines, and misordered arguments](images/formatting-output/1784216775754-598721744.png)

*All three produce output that is wrong but syntactically valid Java, so the compiler cannot catch any of them.*

- **Type mismatch**: passing a double to %d throws an IllegalFormatConversionException at runtime, the specifier and the argument type must actually agree.
- **Forgetting %n**: without it, consecutive printf calls run together onto the same line with no separation.
- **Wrong argument order**: printf substitutes arguments strictly in the order they appear, swapping two arguments swaps their printed values silently.
- **Assuming %f always shows two decimals**: without an explicit precision, %f shows six decimal digits by default, not two.

> **IllegalFormatConversionException is a RuntimeException**
>
> This exception is unchecked, so the compiler will not warn you about a mismatched specifier and argument type, it only surfaces the first time that exact line of code actually runs.

---

## 9. Key Takeaways

- **printf** writes formatted text directly to the console, **String.format** returns it as a String instead, both share the same specifier syntax.
- The core specifiers are %d for integers, %s for strings and objects, and %f for floating point numbers, each defaulting to six decimal digits.
- Use **%n**, not backslash n, for a platform correct newline inside a format string.
- A width number right aligns by default, a minus flag right after the percent sign left aligns instead, both pad with spaces.
- A dot precision rounds %f to that many decimal digits, and combining width with precision, like %8.2f, is the key to building aligned formatted tables.
