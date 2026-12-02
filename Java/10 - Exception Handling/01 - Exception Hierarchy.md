# Exception Hierarchy

*Java › Exception Handling*

Source: https://algorithmxlr8.io/languages/java/module-10-exception-handling/exception-hierarchy

A running Java program can fail in dozens of different ways, a file that does not exist, an array index that goes out of bounds, a network call that times out, a bug that divides by zero. Rather than handling each of these as a raw, untyped failure, Java represents every one of them as an object, an instance of some class that ultimately extends **Throwable**. Throwable sits at the very top of a single, carefully organized class hierarchy, and every exception or error your code will ever see is somewhere inside that tree.

This topic covers that hierarchy end to end: Throwable's two direct children, Error and Exception, why Exception itself splits again into RuntimeException and everything else, and what that unchecked versus checked split actually means.  
By the end, the reason try-catch, throws, and custom exceptions all work the way they do will trace directly back to where a given exception class sits in this tree.

---

## 1. Throwable: The Root of the Hierarchy

**Throwable** is the single root class for anything that can be thrown with a throw statement or caught with a catch block. It defines the machinery every exception inherits: a message string, an optional cause (the exception that triggered this one), and a captured stack trace showing exactly which method calls led to the failure.  
Throwable has exactly two direct subclasses, **Error** and **Exception**, and that two way split is the most important decision point in the entire hierarchy: it separates problems your code is generally expected to recover from, from problems it generally is not.

Every Throwable carries three pieces of information that matter in practice. getMessage() returns the human readable description passed in when it was created. getCause() returns the underlying Throwable that triggered this one, if there was one. printStackTrace(), or an uncaught exception reaching the console on its own, prints the full chain of method calls that were active at the moment it was thrown.

![Throwable at the root of the hierarchy, splitting into Error and Exception](images/exception-hierarchy/1784226878008-735381495.png)

*Throwable has exactly two direct subclasses, and every other exception or error class descends from one of them.*

```java
try {
    int result = 10 / 0;
} catch (Throwable t) {
    System.out.println("Caught: " + t.getMessage());
    System.out.println("Class: " + t.getClass().getName());
}
// Caught: / by zero
// Class: java.lang.ArithmeticException
```

> **Catching Throwable directly is almost always the wrong call**
>
> Throwable includes Error, and most Error subclasses mean the JVM itself is in trouble, such as running out of memory, conditions your code cannot meaningfully recover from. Catch Exception, or a specific exception type, not Throwable, unless writing something like a top level logging handler that genuinely needs to observe everything.

---

## 2. Error: Problems Your Code Should Not Catch

**Error** represents problems that are generally outside your program's own logic, conditions application code is not expected to catch or recover from. **OutOfMemoryError** is thrown when the JVM cannot allocate any more memory, even after running garbage collection. **StackOverflowError** is thrown when a call stack grows too deep, almost always from recursion that never reaches its base case. **AssertionError** is thrown by a failed assert statement.

None of these are conditions a catch block can typically fix. If the JVM is out of memory, allocating more objects inside a catch block to handle it is likely to fail too. The practical guidance is to let Error subclasses propagate, log them if an outer handler genuinely needs to, and treat their occurrence as a sign the program or its environment needs to change, not as something to paper over with a try-catch.

![Error branch with OutOfMemoryError, StackOverflowError, and AssertionError as subclasses](images/exception-hierarchy/1784226880143-619377207.png)

*Error subclasses generally signal JVM level trouble, not something a catch block can fix.*

```java
public class RecursionDemo {
    static int countDown(int n) {
        return countDown(n + 1); // no base case, never returns
    }

    public static void main(String[] args) {
        try {
            countDown(0);
        } catch (StackOverflowError e) {
            System.out.println("Recursion went too deep: " + e.getClass().getSimpleName());
        }
    }
}
// Recursion went too deep: StackOverflowError
```

> **Error is technically catchable, that does not make it a good idea**
>
> The example above catches StackOverflowError only to demonstrate that it is possible and to show where it sits in the hierarchy. Production code should fix the recursion bug rather than wrap it in a catch block that hides the real problem.

---

## 3. Exception: The Branch You Actually Work With

**Exception** is the branch of the hierarchy application code actually works with day to day. Unlike Error, an Exception generally represents a problem the calling code has a real chance of handling meaningfully: a file that was not found can prompt for a different path, an invalid argument can be rejected with a clear message, a failed network call can be retried.  
Exception itself immediately splits into two further families, **RuntimeException** and every other Exception subclass, and this second split is where the compiler starts actively enforcing rules.

The two families are commonly called unchecked (RuntimeException and its subclasses) and checked (everything else under Exception). The difference is not about severity, a checked IOException is not inherently worse than an unchecked NullPointerException, it is about whether the compiler forces calling code to acknowledge the possibility of that exception at compile time.

![Exception splitting into RuntimeException (unchecked) and everything else (checked)](images/exception-hierarchy/1784226882471-41435857.png)

*This second split, inside Exception, is what the rest of this module builds on.*

| Aspect | RuntimeException (Unchecked) | Other Exception Subclasses (Checked) |
|---|---|---|
| Compiler enforcement | Not required to catch or declare | Must be caught or declared with throws |
| Typical cause | Programming mistakes or bad assumptions | External conditions outside the program's control |
| Examples | NullPointerException, ArithmeticException | IOException, SQLException |

---

## 4. RuntimeException: Unchecked Exceptions

**RuntimeException** and its subclasses are unchecked exceptions, the compiler does not require them to be caught or declared. They typically signal a bug or a violated assumption in the code itself rather than an external failure: dereferencing a null reference, accessing an array with an invalid index, dividing an integer by zero, or casting an object to a type it is not actually an instance of.

Because the compiler stays silent about these, catching them is a choice, not an obligation. In practice, the right response to most RuntimeException cases is to fix the code that caused them, a NullPointerException is a bug to fix, not a condition to routinely catch and swallow, though there are legitimate cases like validating untrusted input where checking upfront and throwing a clear RuntimeException yourself is exactly the right tool, covered later in this module.

| Exception | Thrown When |
|---|---|
| NullPointerException | A method or field is accessed on a reference that is null |
| ArrayIndexOutOfBoundsException | An array is accessed with an index outside its valid range |
| ArithmeticException | An operation like integer division by zero is attempted |
| ClassCastException | An object is cast to a type it is not actually an instance of |
| NumberFormatException | A String that is not a valid number is parsed as one |

![RuntimeException with NullPointerException, ArrayIndexOutOfBoundsException, ArithmeticException, and ClassCastException as subclasses](images/exception-hierarchy/1784226884133-14657449.png)

*These four account for the large majority of unchecked exceptions seen in everyday code.*

```java
public class RuntimeExceptionDemo {
    public static void main(String[] args) {
        int[] scores = {90, 85, 78};

        try {
            System.out.println(scores[5]);
        } catch (ArrayIndexOutOfBoundsException e) {
            System.out.println("Invalid index: " + e.getMessage());
        }

        try {
            int total = 10 / 0;
        } catch (ArithmeticException e) {
            System.out.println("Math error: " + e.getMessage());
        }
    }
}
// Invalid index: Index 5 out of bounds for length 3
// Math error: / by zero
```

---

## 5. Checked Exceptions: The Rest of the Exception Branch

Every Exception subclass that does not extend RuntimeException is a **checked exception**. The compiler checks, hence the name, that code calling a method which can throw one either catches it in a try-catch or declares it with throws so the obligation passes up the call chain. **IOException** covers failures reading or writing files and streams, **SQLException** covers database access failures, **ClassNotFoundException** is thrown when code tries to load a class by name that cannot be found.

Checked exceptions typically represent failures that come from outside the program, a file that got deleted, a database connection that dropped, a remote service that is unreachable, conditions the code cannot prevent just by being written more carefully. Forcing callers to acknowledge these at compile time is meant to stop them from being silently ignored.

![Checked exceptions branch with IOException, SQLException, and ClassNotFoundException](images/exception-hierarchy/1784226886361-973156326.png)

*Checked exceptions typically represent failures coming from outside the running program itself.*

```java
import java.io.FileReader;
import java.io.IOException;

public class CheckedExceptionDemo {
    public static void main(String[] args) {
        try {
            FileReader reader = new FileReader("config.txt");
            reader.read();
            reader.close();
        } catch (IOException e) {
            System.out.println("Could not read config file: " + e.getMessage());
        }
    }
}
```

> **A checked exception will not compile if it is ignored**
>
> Removing the try-catch around new FileReader(...) above produces a compile error, unhandled exception type IOException, not a runtime surprise. That compile time guarantee is the entire reason checked exceptions exist, covered in full in the throws and checked versus unchecked topics later in this module.

---

## 6. The Full Hierarchy in One Picture

Put together, the complete hierarchy looks like the diagram below: Throwable at the root, splitting into Error and Exception, with Exception splitting again into RuntimeException and the checked exceptions. Every concrete exception class used in this module, and in the standard library generally, sits somewhere on this tree, and which branch it sits on determines exactly how it must be handled.

![Full class hierarchy from Throwable down to Error, Exception, RuntimeException, checked exceptions, and example leaf classes](images/exception-hierarchy/1784226888141-444085901.png)

*One diagram covering the whole tree this module works with.*

| Branch | Must Be Caught or Declared | Typical Examples |
|---|---|---|
| Error | No, and generally should not be caught | OutOfMemoryError, StackOverflowError |
| RuntimeException (Unchecked) | No, catching is optional | NullPointerException, ArithmeticException |
| Checked Exception | Yes, compiler enforced | IOException, SQLException |

---

## 7. Why the Hierarchy Shapes try-catch

A catch block does not just match one exact class, it matches that class and every one of its subclasses, because of ordinary polymorphism. catch (Exception e) catches a NullPointerException, an IOException, an ArithmeticException, anything at all under Exception in the tree, since each of them is a subtype of Exception. This is exactly why catching a broad supertype like Exception can hide bugs: it silently catches things a narrower catch (ArithmeticException e) never would have.

This same polymorphic matching is also what makes catch order matter once multiple catch blocks are involved, and it is what throws declarations rely on, declaring throws IOException also implicitly covers any subclass of IOException a method might throw. The full hierarchy from this topic is the mental model every remaining topic in this module builds on.

![One thrown NullPointerException matched by three different catch declarations because of the hierarchy](images/exception-hierarchy/1784226890815-921969103.png)

*The same thrown exception can be caught by its exact type or by any of its supertypes.*

```java
public class HierarchyMatchingDemo {
    public static void main(String[] args) {
        String text = null;

        try {
            System.out.println(text.length());
        } catch (Exception e) {
            // Catches the NullPointerException too, since it is a
            // subtype of RuntimeException, which is a subtype of Exception.
            System.out.println("Caught as: " + e.getClass().getSimpleName());
        }
    }
}
// Caught as: NullPointerException
```

> **A broad catch still reports the real, specific class**
>
> Even when caught by a broad type like catch (Exception e), calling e.getClass().getSimpleName() or e.getClass().getName() reveals the actual concrete class that was thrown. The catch parameter's declared type only controls which catch block runs, not what the object underneath actually is.

---

## 8. Key Takeaways

- Every exception and error in Java extends **Throwable**, which splits immediately into two branches, **Error** and **Exception**.
- **Error** subclasses like OutOfMemoryError and StackOverflowError represent JVM level problems that application code is not expected to catch or recover from.
- **Exception** splits again into **RuntimeException**, unchecked, the compiler does not enforce catching it, and every other subclass, checked, the compiler enforces catching or declaring it.
- Common unchecked exceptions include NullPointerException, ArrayIndexOutOfBoundsException, and ArithmeticException, usually signs of a bug rather than an external failure.
- Common checked exceptions include IOException and SQLException, usually signs of a failure coming from outside the program that the compiler forces calling code to acknowledge.
- A catch block matches its declared type and every subclass of it, which is why the shape of this hierarchy directly determines which catch block runs for a given thrown exception.
