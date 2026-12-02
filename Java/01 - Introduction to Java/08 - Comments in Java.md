# Comments in Java

*Java › Introduction to Java*

Source: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/comments-in-java

Every Java program you have written so far has been short enough to read in one glance. Real production code rarely is, and **comments** are how a developer leaves notes for the next person reading the code, who is very often themselves, six months later.  
Java supports three distinct comment forms, and one of them, the javadoc comment, is powerful enough to generate an entire website of API documentation automatically.

---

## 1. Why Comments Exist

A comment is text in your source file that the compiler completely ignores, it exists purely for humans reading the code. Java offers three forms, each suited to a different purpose: a quick note on one line, a longer explanation spanning several lines, and a structured comment meant to be read by tooling as well as people.

![Three comment forms: single line comments starting with two slashes, multi line block comments, and javadoc comments starting with two stars](images/comments-in-java/1784203176253-625758991.png)

*A javadoc comment is really just a special kind of multi line comment, the difference is the extra star right after the opening slash.*

---

## 2. Single-Line Comments

A **single-line comment** starts with two forward slashes, **//**, and everything from there to the end of that line is ignored by the compiler. It can sit on its own line or trail after real code on the same line.

```java
public class Billing {
    public static void main(String[] args) {
        int quantity = 3;   // number of items in this order
        double price = 45.0;

        // total does not yet include tax, applied in step two
        double total = quantity * price;
        System.out.println(total);
    }
}
```

Single-line comments are the most common form in everyday code: quick clarifications, short reminders, or a brief note about why a value was chosen.

---

## 3. Multi-Line Block Comments

A **multi-line comment**, also called a block comment, starts with **/*** and ends with ***/**, and can span as many lines as needed in between. Everything inside it, across every line, is ignored by the compiler.

```java
/*
 * This billing module calculates the final amount due
 * for an order, including quantity based discounts and tax.
 * Discount tiers are defined in the Discount class.
 */
public class Billing {
    public static void main(String[] args) {
        /* temporarily hardcoded until the pricing API is ready */
        double price = 45.0;
        System.out.println(price);
    }
}
```

> **Block comments cannot be nested**
>
> Writing /* outer /* inner */ still text */ does not do what it looks like. The first */ encountered closes the comment immediately, so "still text */" is left as real code, and the compiler will usually report a confusing error right after it.

---

## 4. How the Compiler Actually Treats Comments

The previous topic on the compilation process explained that javac's first stage, lexical analysis, breaks source text into tokens. Comments never make it into that token stream at all, they are discarded during scanning, before parsing or any type checking even begins.

![The lexer scans source text and drops every comment before producing the token stream the parser works from](images/comments-in-java/1784203178245-218816261.png)

*This is exactly why comments have zero effect on the compiled bytecode, or on how fast your program runs, they simply never reach later compiler stages.*

There is one exception worth knowing: javadoc comments are also discarded by javac itself, but a separate tool named **javadoc** reads your source files independently and specifically looks for them, covered in section six below.

---

## 5. Javadoc Comments and Their Tags

A **javadoc comment** starts with **/****, one extra star compared to a normal block comment, and is placed immediately above the class, method, constructor, or field it documents. It follows a loose but widely respected structure: a short summary sentence, an optional longer description, and a set of block tags.

![A javadoc comment contains a summary sentence, an optional description, then tags like @param, @return, and @throws](images/comments-in-java/1784203179722-835952557.png)

*The summary sentence is specifically whatever comes before the first period, tools like IDEs often show only that sentence in quick tooltips.*

```java
/**
 * Calculates the total cost of an order, including tax.
 *
 * <p>The tax rate is applied uniformly to the full order amount.
 *
 * @param quantity the number of items being purchased
 * @param unitPrice the price of a single item, in rupees
 * @param taxRate the tax rate to apply, expressed as a decimal
 * @return the final total including tax
 * @throws IllegalArgumentException if quantity is negative
 */
public static double calculateTotal(int quantity, double unitPrice, double taxRate) {
    if (quantity < 0) {
        throw new IllegalArgumentException("quantity cannot be negative");
    }
    double subtotal = quantity * unitPrice;
    return subtotal + (subtotal * taxRate);
}
```

| Tag | Meaning |
|---|---|
| @param | Describes one method or constructor parameter, one tag per parameter. |
| @return | Describes what the method returns, omitted for void methods. |
| @throws / @exception | Describes a specific exception the method may throw and under what condition. |
| @since | Records which version of the code first introduced this element. |
| @see | Points readers to a related class or method. |
| @deprecated | Marks the element as discouraged, usually explaining what to use instead. |

> **IDEs read javadoc comments too**
>
> Most modern IDEs display your javadoc comment as a hover tooltip the moment another developer types a call to your method, before they ever run the javadoc tool at all. A good javadoc comment pays off immediately for teammates, not just in generated documentation.

---

## 6. Generating Documentation with the javadoc Tool

The **javadoc** command line tool reads your source files, finds every javadoc comment, and generates a set of cross-linked HTML pages describing your classes, methods, and fields, in the same visual style as the official Java API documentation pages published for the standard library itself.

![Running the javadoc command over source files containing javadoc comments produces a set of cross linked HTML documentation pages](images/comments-in-java/1784203181557-961767089.png)

*This is literally the same tool, and the same comment format, used to generate the public documentation pages for classes like String and ArrayList.*

```bash
javadoc -d docs Billing.java LineItem.java
javadoc -d docs -sourcepath src -subpackages com.algoxlr8
```

The first command documents two specific files into a docs folder. The second scans an entire source tree under a package, which is closer to how documentation gets generated for a real, multi-file project.

---

## 7. Comment Best Practices

The most useful comments explain **why** something was done, not **what** the code does, the what should already be clear from well chosen names and straightforward code. A comment that just restates the line beneath it adds reading time without adding understanding.

![A comment that restates the arithmetic adds nothing, a comment explaining the eighteen percent GST rate explains why that number exists](images/comments-in-java/1784203183147-544758042.png)

*The weak comment tells you nothing you could not already read directly from the code, the useful one explains a fact the code itself cannot express.*

- Explain **why** a non-obvious decision was made, not what a simple line of code already shows.
- Keep comments updated alongside the code, a stale comment that no longer matches the logic actively misleads readers.
- Write javadoc comments for anything **public**, that is the part of your code other developers actually depend on.
- Prefer clear names over comments wherever possible, a variable named daysUntilExpiry rarely needs a comment explaining what it holds.

---

## 8. What Not to Comment

Some comments actively hurt readability rather than helping it. A comment that just repeats the line below in English wastes a reader's time, and large blocks of commented-out code left sitting in a file forever make it unclear whether that code is meant to come back or was simply abandoned.

```java
int i = 0;
i++;   // increment i by one, adds no information at all

// double oldTaxRate = 0.12;
// double total = price * oldTaxRate;
// this logic moved to the Discount class in March, left here as clutter
```

> **Use version control, not commented-out code**
>
> Git already keeps a complete history of every line you have ever deleted. Leaving old, disabled code as a comment for "just in case" only clutters the file, the original version is always one git log away if you actually need it back.

---

## 9. Key Takeaways

- Java has three comment forms: **//** single line, **/* */** multi line, and **/** */** javadoc, all completely ignored by the compiler.
- Comments never reach the compiled bytecode, javac discards them during its first, lexical analysis stage.
- Javadoc comments follow a structure of a summary sentence, an optional description, and block tags like @param, @return, and @throws.
- The **javadoc** tool reads those comments directly and generates the same style of cross linked HTML documentation used for the official Java API.
- Good comments explain why, not what, and a stale or redundant comment is often worse than no comment at all.
- Delete dead code instead of commenting it out, version control already remembers it for you.
