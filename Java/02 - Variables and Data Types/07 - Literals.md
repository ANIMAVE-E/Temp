# Literals

*Java › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/java/module-2-variables-and-data-types/literals

Every time you write a fixed value directly into your Java code, like **25**, **3.14**, or **"hello"**, you are writing a **literal**. A literal is the source-code representation of a fixed value, exactly as it should be stored, with no computation involved.  
Java has specific, sometimes strict, rules for how each kind of literal must be written, and knowing them well saves you from a surprising number of confusing compiler errors.

---

## 1. What a Literal Is

A **literal** is a value written directly into your source code, as opposed to a value computed at run time or read from a variable. In **int age = 25;**, the **25** is a literal: it is the actual fixed value, typed out exactly as-is, that gets stored into the variable **age**.

![The number 25 written directly in int age = 25 is a literal, a fixed value written directly into the code](images/literals/1784203297827-883906512.png)

*A literal is the raw, fixed value itself, appearing directly in your source code rather than being computed or looked up.*

---

## 2. The Five Categories of Literals

Java has literal syntax for each of its basic value categories: whole numbers, decimal numbers, single characters, text, and true or false values. Each category has its own dedicated syntax rules.

![Five literal categories: integer, floating point, character, String, and boolean literals](images/literals/1784203299888-193071439.png)

*Every value you type directly into Java source code falls into one of these five literal categories.*

- **Integer literals**: whole numbers like 42, written in decimal, hexadecimal, octal, or binary.
- **Floating-point literals**: decimal numbers like 3.14, either float or double.
- **Character literals**: exactly one character in single quotes, like the letter A.
- **String literals**: zero or more characters in double quotes, like a greeting text.
- **Boolean literals**: exactly two possible values, true and false.

---

## 3. Integer Literals and Number Bases

An integer literal defaults to **decimal (base 10)**, the everyday number system, but Java also lets you write whole numbers directly in three other bases, which is useful when a value is naturally expressed that way, like a bitmask or a color code.

![The same value 26 written as decimal 26, hexadecimal 0x1A, octal 032, and binary 0b11010](images/literals/1784203301536-377614820.png)

*All four of these literals represent the exact same numeric value, 26, Java just lets you choose the most natural notation for the context.*

| Base | Prefix | Example | Decimal value |
|---|---|---|---|
| Decimal (base 10) | none | 26 | 26 |
| Hexadecimal (base 16) | 0x or 0X | 0x1A | 26 |
| Octal (base 8) | 0 | 032 | 26 |
| Binary (base 2) | 0b or 0B | 0b11010 | 26 |

```java
int decimalValue = 26;
int hexValue = 0x1A;    // hexadecimal, common for colors and bit flags
int octalValue = 032;   // octal, a leading zero triggers this, easy to write by accident
int binaryValue = 0b11010; // binary, useful for bitwise logic

System.out.println(decimalValue == hexValue); // true, all four represent 26
```

> **A leading zero silently means octal, not decimal**
>
> Writing **032** intending "thirty-two with a leading zero for formatting" actually produces the octal value 26, not 32. This is a genuine, easy-to-miss trap. Never pad a decimal integer literal with a leading zero.

---

## 4. Floating-Point Literals and Suffixes

A number written with a decimal point, like **3.14**, is a floating-point literal, and it defaults to type **double**. To write a literal as a **float** instead, append an **f** or **F** suffix. Similarly, a whole-number literal defaults to type **int**, and needs an **L** or **l** suffix to be treated as a **long**.

![The L suffix marks a long literal, the f suffix marks a float literal, and d marks double though it is the default](images/literals/1784203303366-118272818.png)

*Suffix letters tell the compiler which exact type to treat a literal as, overriding the default of int for whole numbers and double for decimals.*

```java
long population = 8_000_000_000L; // L required, the value exceeds int range
float price = 19.99f;              // f required for a float literal
double distance = 384400.0;        // no suffix needed, double is already the default
double distanceExplicit = 384400.0d; // d is allowed but rarely written
```

> **Use a capital L, not lowercase l**
>
> A lowercase **l** suffix on a long literal is legal but strongly discouraged, since it looks nearly identical to the digit **1** in most fonts, like **100l** versus **1001**. Always write a capital **L** instead.

---

## 5. Underscores in Numeric Literals

Since Java 7, you can insert **underscores** anywhere between digits in a numeric literal purely to improve readability. The underscores are stripped out by the compiler entirely, they have zero effect on the actual value, they exist only for the human reading the code.

![The literal 1000000 is hard to read at a glance, while 1_000_000 groups the same value into readable chunks](images/literals/1784203305013-778848138.png)

*Underscores make large numeric literals easy to read at a glance without changing the value at all.*

```java
int oneMillion = 1_000_000;        // clearly one million at a glance
long creditCardNumber = 1234_5678_9012_3456L;
double preciseValue = 3.14159_26535;
int binaryGrouped = 0b1010_1100;   // grouping works in any base
```

> **Underscore placement rules**
>
> Underscores can only appear **between** digits, never at the very start or end of the number, never immediately next to a decimal point, and never immediately after a base prefix like **0x**. For example, **_100**, **100_**, and **3._14** are all illegal.

---

## 6. Character and String Literals

A **character literal** is exactly one character enclosed in **single quotes**, like the letter A. A **String literal** is zero or more characters enclosed in **double quotes**. Mixing these up, single quotes for a String or double quotes for a char, is a compile error, not just a style mistake.

![A char literal holds exactly one character in single quotes, a String literal holds any number of characters in double quotes](images/literals/1784203306559-56754809.png)

*Single quotes always mean a single char literal. Double quotes always mean a String, even if it happens to contain just one character.*

```java
char grade = 'A';         // single quotes, exactly one character
String name = "Alice";     // double quotes, any number of characters
String oneChar = "A";      // this is still a String, not a char, despite the length
```

Java also supports **escape sequences** inside both char and String literals for characters that cannot be typed directly, like a newline (**\n**), a tab (**\t**), or a literal double quote inside a String (**\"**).

```java
char newlineChar = '\n';
String quoted = "She said \"hello\" to me";
String tabbed = "Name:\tAlice";
```

---

## 7. Boolean Literals

Java has exactly two boolean literals: **true** and **false**, written in lowercase, with no quotes around them. Unlike some languages, Java never treats a number like **0** or **1** as a substitute for a boolean value, the two are entirely separate types with no automatic conversion between them.

```java
boolean isActive = true;
boolean hasExpired = false;

// int flag = 1;
// boolean broken = flag; // compile error, int and boolean are never interchangeable
```

---

## 8. Key Takeaways

- A **literal** is a fixed value written directly in source code, exactly as it should be stored, not computed or looked up.
- Integer literals default to decimal, but can also be written in hexadecimal (0x), octal (a leading 0), or binary (0b).
- Decimal literals default to **double**, use an **f** suffix for a float literal. Whole-number literals default to **int**, use an **L** suffix for a long literal.
- Underscores (Java 7 and later) can be inserted between digits in any numeric literal to improve readability, with zero effect on the value.
- A character literal uses single quotes and holds exactly one character. A String literal uses double quotes and holds any number of characters, including zero.
- The only two boolean literals are **true** and **false**, and Java never treats a number as an implicit substitute for either.
