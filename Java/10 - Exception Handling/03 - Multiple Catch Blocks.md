# Multiple Catch Blocks

*Java › Exception Handling*

Source: https://algorithmxlr8.io/languages/java/module-10-exception-handling/multiple-catch-blocks

A single catch block only handles one exception type well. Real code often calls into APIs that can fail in more than one distinct way, a file read that can throw an IOException, a parse step on that file's content that can throw a NumberFormatException, and each kind of failure usually deserves its own message or recovery step rather than one generic handler for everything.

This topic covers attaching several catch blocks to a single try, the rule Java enforces about the order those blocks must appear in, what happens when that rule is violated, and multi-catch syntax for handling more than one exception type identically without duplicating code.

---

## 1. Why One catch Block Is Often Not Enough

Consider code that opens a file and parses a number out of its first line. Opening or reading the file can fail with an IOException, if the file does not exist or cannot be read. Parsing its content can separately fail with a NumberFormatException, if the file exists but does not contain a valid number. These are two genuinely different problems with two genuinely different fixes, yet a single catch (Exception e) treats them identically.

```java
import java.io.BufferedReader;
import java.io.FileReader;

public class NaiveHandlingDemo {
    public static void main(String[] args) {
        try {
            BufferedReader reader = new BufferedReader(new FileReader("score.txt"));
            String line = reader.readLine();
            int score = Integer.parseInt(line);
            reader.close();
            System.out.println("Score: " + score);
        } catch (Exception e) {
            System.out.println("Something went wrong: " + e.getMessage());
        }
    }
}
```

> **One broad catch loses information the caller actually needs**
>
> catch (Exception e) here catches both a missing file and a badly formatted number with the exact same generic message, giving the user no real indication of which of the two actually happened, or how to fix it.

---

## 2. Chaining Multiple catch Blocks

A single try can be followed by several catch blocks, each declaring a different exception type. Java checks them in the order they are written, top to bottom, runs the body of the first one whose type matches the thrown exception, and skips the rest entirely. Only one catch block ever runs per exception.

![One try block followed by three separate catch blocks, each declared for a different exception type](images/multiple-catch-blocks/1784227172342-68764482.png)

*Each catch block handles exactly the failure it was written for.*

```java
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;

public class ChainedHandlingDemo {
    public static void main(String[] args) {
        try {
            BufferedReader reader = new BufferedReader(new FileReader("score.txt"));
            String line = reader.readLine();
            int score = Integer.parseInt(line);
            reader.close();
            System.out.println("Score: " + score);
        } catch (IOException e) {
            System.out.println("Could not read score.txt: " + e.getMessage());
        } catch (NumberFormatException e) {
            System.out.println("score.txt did not contain a valid number: " + e.getMessage());
        }
    }
}
```

---

## 3. Catch Order: Most Specific First

Because a catch block also matches every subtype of its declared type, order matters whenever the types involved are related to each other. The more specific type, the one lower in the class hierarchy, has to be listed before a more general supertype, or the general one will intercept it first and the specific catch will never get a chance to run.

![Exception checked against catch 1, then catch 2, then catch 3 in order, stopping at the first one that matches](images/multiple-catch-blocks/1784227174304-581288272.png)

*Catch blocks are evaluated top to bottom, and evaluation stops at the first match.*

```java
try {
    int[] values = {10, 20, 30};
    System.out.println(values[10] / 0);
} catch (ArithmeticException e) {
    System.out.println("Arithmetic problem: " + e.getMessage());
} catch (ArrayIndexOutOfBoundsException e) {
    System.out.println("Index problem: " + e.getMessage());
} catch (RuntimeException e) {
    System.out.println("Some other runtime problem: " + e.getMessage());
}
// Index problem: Index 10 out of bounds for length 3
```

| Catch Order | What Happens |
|---|---|
| Most specific type listed first | Compiles fine, each catch gets a real chance to match before falling through to a broader one |
| A supertype listed before its subtype | Compile error, the subtype's catch block is unreachable code |
| Unrelated types in either order | Compiles fine, order has no effect since neither type is a subtype of the other |

---

## 4. Unreachable catch Block: A Compile Error

If a broader type is listed before one of its own subtypes, the compiler rejects the code outright rather than silently letting the later, narrower catch sit dead. Since ArithmeticException is a subtype of Exception, a catch (Exception e) listed first would always match first, making a later catch (ArithmeticException e) impossible to ever reach.

![catch Exception listed before catch ArithmeticException, making the second, more specific catch block unreachable](images/multiple-catch-blocks/1784227176313-532787448.png)

*The compiler catches this ordering mistake before the program ever runs.*

```java
try {
    int result = 10 / 0;
} catch (Exception e) {
    System.out.println("Generic: " + e.getMessage());
} catch (ArithmeticException e) {
    // Compile error: exception ArithmeticException has already been caught
    System.out.println("Never reachable: " + e.getMessage());
}
```

> **This is one of the most common ordering mistakes when learning multiple catch blocks**
>
> The fix is always to reorder from most specific to most general, put ArithmeticException, or any narrower type, before the broader Exception that would otherwise swallow it first.

---

## 5. Multi-Catch Syntax: Handling Several Types the Same Way

Sometimes two or more unrelated exception types genuinely deserve identical handling, log the failure and give up, for instance, regardless of which one occurred. Writing a separate catch block for each would just duplicate the same body several times. Multi-catch solves this: catch (IOException | SQLException e) declares one catch block that runs for either type, joined with a pipe character between them.

![A single catch block declared for two different exception types joined together, running the same handling code for either one](images/multiple-catch-blocks/1784227177799-279221816.png)

*Multi-catch avoids duplicating identical handling logic across several catch blocks.*

```java
import java.io.IOException;
import java.sql.SQLException;

public class MultiCatchDemo {
    static void loadConfiguration() throws IOException, SQLException {
        // reads a config file, then loads settings from a database
    }

    public static void main(String[] args) {
        try {
            loadConfiguration();
        } catch (IOException | SQLException e) {
            System.out.println("Could not load configuration: " + e.getMessage());
        }
    }
}
```

> **Multi-catch has two restrictions worth remembering**
>
> The types joined with a pipe cannot be subtypes of one another, catch (IOException | FileNotFoundException e) is a compile error since FileNotFoundException is already an IOException, making the union redundant. The caught variable is also implicitly final inside a multi-catch block, it cannot be reassigned.

---

## 6. Combining Chained Catches and Multi-Catch

Chained catch blocks and multi-catch are not mutually exclusive, real code frequently uses both together: a specific catch for a type that needs its own distinct message, a multi-catch group for a set of types that share identical handling, and a general fallback catch at the end for anything else. The same specific first, general last ordering rule applies across the whole chain.

![try block followed by a specific single-type catch, then a multi-catch group, then a general Exception fallback, in that order](images/multiple-catch-blocks/1784227179435-41809770.png)

*Specific catches, multi-catch groups, and a general fallback can all be combined, as long as the ordering rule is respected.*

```java
import java.io.FileNotFoundException;
import java.io.IOException;
import java.sql.SQLException;

public class CombinedCatchDemo {
    static void loadEverything() throws IOException, SQLException {
        // ...
    }

    public static void main(String[] args) {
        try {
            loadEverything();
        } catch (FileNotFoundException e) {
            System.out.println("Config file is missing entirely: " + e.getMessage());
        } catch (IOException | SQLException e) {
            System.out.println("Could not load configuration: " + e.getMessage());
        } catch (Exception e) {
            System.out.println("Unexpected failure: " + e.getMessage());
        }
    }
}
```

---

## 7. Real Example: Reading and Validating a Score

Putting this together, a function that reads a file, parses a number from it, and validates that number can genuinely fail in three distinct, unrelated ways, and each one deserves its own catch: an IOException if the file cannot be read, a NumberFormatException if its content is not a valid number, and an IllegalArgumentException, thrown deliberately by the validation logic itself, if the number is out of range.

![Opening a file, parsing its content, and validating the result, with a distinct catch block ready for each of the three ways this can fail](images/multiple-catch-blocks/1784227181001-388464115.png)

*Three genuinely different failure points, three genuinely different catch blocks.*

```java
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;

public class FileScoreValidator {
    static int readValidScore(String path) throws IOException {
        BufferedReader reader = new BufferedReader(new FileReader(path));
        String line = reader.readLine();
        reader.close();

        int score = Integer.parseInt(line);
        if (score < 0) {
            throw new IllegalArgumentException("Score cannot be negative: " + score);
        }
        return score;
    }

    public static void main(String[] args) {
        try {
            int score = readValidScore("score.txt");
            System.out.println("Valid score: " + score);
        } catch (IOException e) {
            System.out.println("Could not read the file: " + e.getMessage());
        } catch (NumberFormatException e) {
            System.out.println("File did not contain a valid number: " + e.getMessage());
        } catch (IllegalArgumentException e) {
            System.out.println("Score failed validation: " + e.getMessage());
        }
    }
}
```

> **IllegalArgumentException here is thrown deliberately, not by a library**
>
> Unlike the IOException and NumberFormatException above, which come from FileReader and Integer.parseInt(), IllegalArgumentException is thrown explicitly by this code's own validation check. Deliberately throwing exceptions like this is covered in full in the throw topic later in this module.

---

## 8. Key Takeaways

- Multiple catch blocks let a single try attach different handling logic to different exception types instead of forcing one generic response onto every failure.
- Java checks catch blocks top to bottom and runs the body of the first one whose type matches, then stops, only one catch block ever runs per thrown exception.
- Because a catch also matches subtypes, more specific exception types must be listed before more general supertypes, listing a supertype first makes a later, narrower catch unreachable, a compile error.
- Multi-catch, catch (TypeA | TypeB e), handles two or more unrelated exception types identically in a single block, the caught variable is implicitly final and the joined types cannot be subtypes of one another.
- Chained catches, multi-catch groups, and a general fallback catch can all be combined in one try, as long as the whole chain still runs from most specific to most general.
- Real code that can fail in genuinely different ways, reading input, parsing it, validating it, benefits from distinct catch blocks that give each failure its own clear, actionable message.
