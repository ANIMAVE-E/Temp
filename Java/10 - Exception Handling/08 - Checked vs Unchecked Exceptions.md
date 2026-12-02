# Checked vs Unchecked Exceptions

*Java › Exception Handling*

Source: https://algorithmxlr8.io/languages/java/module-10-exception-handling/checked-vs-unchecked-exceptions

Every exception in Java falls into exactly one of two enforcement categories, **checked** or **unchecked**, and which one a given exception belongs to changes what the compiler demands from anyone who calls code that might throw it. This split has been touched on throughout this module, this topic pulls it together into one focused comparison: the built-in catalog of which is which, the reasoning behind the split, the real debate it has generated among Java developers for two decades, and concrete guidance for choosing correctly in your own code.

By the end, the goal is a confident, fast answer to should this be checked or unchecked, not just a definition of the two terms.

---

## 1. The Core Distinction: Compile-Time Enforced or Not

A **checked exception** is any subclass of Exception that does not extend RuntimeException. The compiler requires code calling something that can throw one to either catch it or declare it with throws, code that does neither simply does not compile. An **unchecked exception** is RuntimeException, Error, and all of their subclasses. The compiler never requires catching or declaring them, code compiles identically whether or not it accounts for them at all.

![A checked exception requires the compiler to see a catch or a throws declaration, an unchecked exception never requires either](images/checked-vs-unchecked-exceptions/1784227926955-674922708.png)

*The entire distinction comes down to one thing: does the compiler force a decision, or not.*

| Aspect | Checked | Unchecked |
|---|---|---|
| Extends | Exception, but not RuntimeException | RuntimeException, or Error |
| Compiler requirement | Must be caught or declared with throws | Never required |
| Typical cause | A condition from outside the program's own logic | A bug or a violated precondition in the code itself |

```java
import java.io.IOException;

public class CoreDistinctionDemo {
    // Checked: this will not compile without a try-catch or throws IOException
    static void readFile() throws IOException {
        java.io.FileReader reader = new java.io.FileReader("data.txt");
        reader.close();
    }

    // Unchecked: this compiles fine even though a NullPointerException is possible
    static void mayNpe(String text) {
        System.out.println(text.length());
    }
}
```

> **Error counts as unchecked too, though it is rarely the point**
>
> Error and its subclasses are technically unchecked, the compiler never requires catching or declaring them either. In practice the checked versus unchecked conversation is almost always about Exception's own two branches, RuntimeException versus everything else, since Error is generally not something application code interacts with directly.

---

## 2. Checked Exceptions: The Built-in Catalog

Most checked exceptions in the standard library represent something failing due to circumstances outside the program's own logic, an external system, the file system, the network, another thread. IOException covers file, stream, and network failures, SQLException covers database access failures, ClassNotFoundException is thrown when code tries to load a class by name that cannot be found, InterruptedException is thrown when a waiting or sleeping thread is interrupted, and ParseException is thrown when text being parsed does not match the format a parser expected.

| Exception | Typical Cause |
|---|---|
| IOException | A file, stream, or network operation fails |
| SQLException | A database operation fails |
| ClassNotFoundException | Code tries to load a class by name that cannot be found |
| InterruptedException | A thread is interrupted while waiting or sleeping |
| ParseException | Text being parsed does not match the expected format |

![IOException, SQLException, and InterruptedException all grouped under the theme of conditions coming from outside the program](images/checked-vs-unchecked-exceptions/1784227929211-424858425.png)

*The checked exceptions built into the JDK cluster tightly around external, environment driven failures.*

```java
public class InterruptedExceptionDemo {
    public static void main(String[] args) {
        try {
            Thread.sleep(1000); // Thread.sleep declares throws InterruptedException
        } catch (InterruptedException e) {
            System.out.println("Sleep was interrupted: " + e.getMessage());
        }
    }
}
```

---

## 3. Unchecked Exceptions: The Built-in Catalog

Most unchecked exceptions in the standard library represent a bug in the code itself or a violated assumption, rather than a failure of the outside world. NullPointerException, ArrayIndexOutOfBoundsException, ArithmeticException, and ClassCastException, all covered earlier in this module, fall here, along with IllegalArgumentException and IllegalStateException for rejecting bad input or a bad call at the wrong time, and ConcurrentModificationException, thrown when a collection is structurally modified while it is being iterated.

| Exception | Typical Cause |
|---|---|
| NullPointerException | A method or field is accessed on a null reference |
| ArrayIndexOutOfBoundsException | An array is accessed with an invalid index |
| ArithmeticException | An operation like integer division by zero is attempted |
| IllegalArgumentException | A method receives an argument value it cannot accept |
| ConcurrentModificationException | A collection is structurally modified while being iterated |

![NullPointerException, ArrayIndexOutOfBoundsException, and ConcurrentModificationException all grouped under the theme of bugs in the code itself](images/checked-vs-unchecked-exceptions/1784227930775-748970926.png)

*The unchecked exceptions built into the JDK cluster around programming mistakes and violated assumptions.*

```java
import java.util.ArrayList;
import java.util.List;

public class ConcurrentModificationDemo {
    public static void main(String[] args) {
        List<String> names = new ArrayList<>(List.of("Alice", "Bob", "Charlie"));
        try {
            for (String name : names) {
                if (name.equals("Bob")) {
                    names.remove(name); // modifying the list while iterating it directly
                }
            }
        } catch (java.util.ConcurrentModificationException e) {
            System.out.println("Cannot modify a list while iterating over it directly");
        }
    }
}
```

---

## 4. Why Java Introduced Checked Exceptions

Java's designers wanted the compiler to force explicit handling of conditions a well written program should reasonably anticipate and recover from, a disk running out of space, a network connection dropping, a database becoming unreachable. The theory was that requiring this at compile time would prevent a whole class of production failures where an important error condition was silently ignored, in contrast to older approaches where such failures were represented as return codes that were just as easy to forget to check.

This reasoning is exactly why checked exceptions in the standard library cluster so heavily around I/O, databases, and other operations that reach outside the running program, these were judged to be the conditions most worth forcing every caller to consciously acknowledge, rather than leaving that acknowledgment optional.

---

## 5. The Debate: Criticism of Checked Exceptions

Checked exceptions have drawn substantial, well documented criticism over the years. Forcing every caller to either catch or declare a checked exception often leads to boilerplate: a method three or four layers removed from the actual failure ends up declaring throws IOException purely to satisfy the compiler, with no real ability to do anything meaningful about it locally, a pattern sometimes called exception pollution as it spreads up a long call chain.

An even sharper criticism is what happens when a developer under pressure just wants the code to compile: catching the checked exception and doing nothing with it. This produces code that compiles cleanly while completely hiding a real failure. Checked exceptions also interact poorly with functional interfaces introduced in Java 8, Runnable, Function, and friends do not declare any checked exceptions, so passing a lambda that can throw one requires extra wrapping.

![A checked exception forces a choice, but that choice can be a genuinely handled failure or an empty catch block that silently discards it](images/checked-vs-unchecked-exceptions/1784227932393-45616370.png)

*The same compiler enforcement that is meant to prevent silent failures can, in practice, produce one anyway.*

```java
static void loadCache() {
    try {
        refreshFromDisk();
    } catch (IOException e) {
        // empty, the checked exception is silently discarded here
    }
}
```

> **An empty catch block is often worse than no checked exception at all**
>
> catch (IOException e) { } compiles cleanly and satisfies the compiler, while completely hiding a real failure from anyone who will ever debug this code later. This exact pattern, a checked exception caught and silently discarded just to make the code compile, is the single most cited criticism in the debate over whether checked exceptions actually improve reliability in practice.

---

## 6. How Other Languages and Modern Java Responded

Most mainstream languages designed after Java, including C#, Python, JavaScript, and Kotlin, chose not to have compiler enforced checked exceptions at all. Within the Java ecosystem itself, UncheckedIOException, available since Java 8, exists specifically to let code convert a checked IOException into an unchecked one when a checked declaration would not be useful in that particular context, wrapping the original exception as its cause so no information is lost.

![A checked IOException from a library call is wrapped in an UncheckedIOException, which then propagates like any other unchecked exception](images/checked-vs-unchecked-exceptions/1784227933920-647689828.png)

*UncheckedIOException lets code opt out of the checked declaration without losing the original failure's details.*

```java
import java.io.IOException;
import java.io.UncheckedIOException;

public class UncheckedWrappingDemo {
    static String readFirstLine(String path) {
        try {
            java.io.BufferedReader reader = new java.io.BufferedReader(new java.io.FileReader(path));
            String line = reader.readLine();
            reader.close();
            return line;
        } catch (IOException e) {
            throw new UncheckedIOException("Failed to read " + path, e);
        }
    }
}
```

> **Kotlin runs on the same JVM and made a different choice**
>
> Kotlin compiles to the same bytecode as Java and interoperates with it directly, yet its own language design has no checked exceptions at all, every exception, including ones declared by a Java method it calls, is treated as unchecked. This is presented factually, not as proof either design is definitively correct, reasonable engineers still disagree.

---

## 7. Practical Guidance: Choosing for Your Own Exceptions

For a custom exception, ask whether a well written, reasonable caller can realistically do something meaningful to recover right at the point it catches this exception, and whether forcing every single caller to consciously handle it is worth the resulting boilerplate. If both answers are genuinely yes, checked is defensible. If the failure is essentially always a programming mistake, or the honest answer is unsure, unchecked is the safer, more common default in modern Java code.

| Situation | Recommendation |
|---|---|
| A well written, reasonable caller can realistically recover right at the call site | Checked, force the decision |
| The failure is essentially always a programming mistake or a violated precondition | Unchecked, a checked declaration would just be ignored or add boilerplate |
| Unsure, or the exception will be thrown from inside lambdas and functional interfaces | Default to unchecked, checked exceptions compose poorly with Java's functional interfaces |

![A two question decision path, whether a caller can realistically recover and whether forcing every caller to handle it is worth it, ending in either checked or unchecked](images/checked-vs-unchecked-exceptions/1784227935682-738004693.png)

*Most real cases resolve quickly once these two questions are asked directly.*

---

## 8. Key Takeaways

- Checked exceptions are Exception subclasses other than RuntimeException, the compiler requires catching or declaring them, unchecked exceptions are RuntimeException, Error, and their subclasses, never required.
- Built-in checked exceptions like IOException, SQLException, and InterruptedException mostly represent conditions coming from outside the program, built-in unchecked exceptions like NullPointerException mostly represent bugs in the code itself.
- Checked exceptions were designed to force explicit acknowledgment of failures a well written program should anticipate, preventing them from being silently ignored the way an unchecked return code could be.
- The most cited criticism is that checked exceptions push developers toward either boilerplate declarations that spread up long call chains, or empty catch blocks that silently discard genuine failures just to satisfy the compiler.
- Most languages designed after Java chose not to enforce checked exceptions at compile time at all, and even within Java, UncheckedIOException exists specifically to opt certain failures out of checked handling.
- For your own exceptions, default to unchecked unless a caller can realistically recover right at the point it catches the exception and forcing every caller to handle it is genuinely worth the added boilerplate.
