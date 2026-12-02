# try-catch

*Java › Exception Handling*

Source: https://algorithmxlr8.io/languages/java/module-10-exception-handling/try-catch

Wrapping code in a **try** block and pairing it with one or more **catch** blocks is the single most common way exceptions get handled in Java. try-catch does not prevent an exception from being thrown, it gives your code a place to respond to one once it happens, log a message, retry, fall back to a default, or fail more gracefully than letting the program crash outright.

This topic covers the basic try-catch syntax, exactly how control flow moves between the try block and a matching catch block, what happens when no catch block matches and the exception is left uncaught, how to read the stack trace that results, and a full real example that ties all of it together.

---

## 1. Basic try-catch Syntax

The basic shape is a try keyword followed by a block of code that might fail, immediately followed by one catch keyword, a parenthesized exception type and variable name, and a block of code that runs only if that exception type is thrown somewhere inside the try block. Java requires at least one catch, or a finally block, after every try, a bare try block on its own does not compile.

![try block runs, if no exception occurs execution continues normally, if a matching exception is thrown the catch block runs instead](images/try-catch/1784227019244-627725834.png)

*The simplest possible shape: try the risky code, catch handles the failure if one happens.*

```java
try {
    int result = 10 / 0;
} catch (ArithmeticException e) {
    System.out.println("Cannot divide by zero: " + e.getMessage());
}

System.out.println("Program continues normally");
// Cannot divide by zero: / by zero
// Program continues normally
```

> **A try block always needs a catch or a finally**
>
> Writing try { ... } with nothing after it is a compile error. Java requires at least one catch block, a finally block, or both, immediately following a try. This module covers finally in its own dedicated topic.

---

## 2. How try-catch Actually Executes

When no exception occurs, every statement inside the try block runs top to bottom, every catch block is skipped entirely, and execution continues with whatever comes after the whole try-catch structure. When an exception does occur partway through the try block, execution stops immediately at that line, every remaining statement in the try block is skipped, and control jumps straight to the first catch block whose type matches.

One detail catches people out: once a catch block finishes running, execution does not jump back into the try block to resume where it left off. It continues after the entire try-catch structure, the same place execution would have continued to if no exception had happened at all.

![Statement 2 throws an exception, so statement 3 inside the same try block is skipped entirely and the matching catch block runs instead](images/try-catch/1784227021319-846769553.png)

*Once an exception is thrown, the rest of the try block is skipped, not resumed after the catch runs.*

```java
try {
    System.out.println("Before");
    int[] arr = new int[3];
    System.out.println(arr[5]); // throws here
    System.out.println("After the failing line, never printed");
} catch (ArrayIndexOutOfBoundsException e) {
    System.out.println("Caught: " + e.getMessage());
}
System.out.println("Continues after the whole try-catch");
// Before
// Caught: Index 5 out of bounds for length 3
// Continues after the whole try-catch
```

---

## 3. Catching a Specific Exception Type

The type declared in a catch's parentheses is not decorative, it determines whether that catch block runs at all. A catch (ArithmeticException e) only runs for an ArithmeticException, or one of its subclasses. An unrelated exception like NullPointerException thrown from the same try block will not be caught by it, and will propagate past this try-catch entirely, exactly as if the catch block was not there.

Catching a specific type rather than a broad one like Exception is usually the better default: it makes clear exactly which failure the code is prepared to handle, keeps the handling logic relevant to that failure, and lets truly unexpected exceptions keep propagating instead of being silently absorbed by a handler that was written for something else.

![A NullPointerException checked against a catch declared for ArithmeticException does not match and propagates instead](images/try-catch/1784227022992-887510610.png)

*A catch block's declared type must match the thrown exception's type, or one of its supertypes, to run.*

```java
try {
    String value = null;
    System.out.println(value.length());
} catch (ArithmeticException e) {
    System.out.println("This never runs, the types do not match");
}
// Exception in thread "main" java.lang.NullPointerException
```

---

## 4. What Happens If an Exception Is Not Caught

When an exception is thrown and no catch block anywhere in the current call chain matches its type, it does not just disappear. It **propagates**: the current method stops executing immediately at the point of the throw, and the exception is handed to whichever method called it. If that caller has no matching catch either, it keeps propagating upward, one call frame at a time, all the way up toward main().

If it reaches the very top of the call stack still uncaught, the JVM's default handler takes over. It prints the exception's stack trace to standard error and terminates that thread. For a single threaded program like a typical main() method, that means the whole program stops running right there, no code after the original throwing line ever executes.

![An exception thrown deep in level3 propagates up through level2, level1, and main with no matching catch anywhere, until the JVM's default handler terminates the thread](images/try-catch/1784227024804-251819072.png)

*An uncaught exception climbs the call stack one frame at a time until it either finds a matching catch or reaches the JVM's default handler.*

```java
public class PropagationDemo {
    static void level3() {
        int[] arr = new int[2];
        System.out.println(arr[5]); // throws here, uncaught in this method
    }

    static void level2() {
        level3(); // no try-catch here either
    }

    static void level1() {
        level2(); // no try-catch here either
    }

    public static void main(String[] args) {
        level1();
        System.out.println("This line is never reached");
    }
}
```

> **An uncaught exception terminates the thread, not necessarily the whole application**
>
> In a simple single threaded program this looks like the entire program crashing. In a multi threaded server, an uncaught exception on a worker thread typically only kills that one thread while the rest of the application keeps running, though the request or task that thread was handling is lost.

---

## 5. Reading a Stack Trace

When an uncaught exception is printed, the very first line names the exception's class and its message, "Exception in thread main java.lang.ArrayIndexOutOfBoundsException: Index 5 out of bounds for length 2" for the example above. Every line below it, each starting with "at", is one frame of the call stack at the moment the exception was thrown, read top to bottom as innermost call first, outermost call last.

```text
Exception in thread "main" java.lang.ArrayIndexOutOfBoundsException: Index 5 out of bounds for length 2
    at PropagationDemo.level3(PropagationDemo.java:4)
    at PropagationDemo.level2(PropagationDemo.java:8)
    at PropagationDemo.level1(PropagationDemo.java:12)
    at PropagationDemo.main(PropagationDemo.java:16)
```

![A stack trace read top to bottom, exception type and message first, then the exact line it was thrown from, then each calling method up to main](images/try-catch/1784227026520-878586562.png)

*The top line tells you what went wrong, the frames below tell you exactly how execution got there.*

> **Always start reading a stack trace from the top**
>
> The first "at" line is almost always where the real problem lives, the exact class, method, and line number that threw the exception. The frames further down just show the chain of calls that led there and are mostly useful for understanding how execution reached that point.

---

## 6. A Real Example: Parsing User Input

A classic real world case for try-catch is converting text the program does not control, user input, a command line argument, a value read from a file, into a number. Integer.parseInt() throws a NumberFormatException, itself a RuntimeException, whenever the text it is given is not a valid integer, and wrapping the call in a try-catch is exactly what lets the program recover with a sensible default instead of crashing on the first bad input.

![A user types a non numeric value, Integer.parseInt throws NumberFormatException, the catch block assigns a default value and the program continues](images/try-catch/1784227027992-10988788.png)

*Untrusted input is exactly the kind of case try-catch was designed for.*

```java
import java.util.Scanner;

public class InputParsingDemo {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        System.out.print("Enter your age: ");
        String input = scanner.nextLine();

        int age;
        try {
            age = Integer.parseInt(input);
        } catch (NumberFormatException e) {
            System.out.println(input + " is not a valid number, defaulting to 0.");
            age = 0;
        }

        System.out.println("Age recorded as: " + age);
    }
}
```

> **Never trust input you did not generate yourself**
>
> Anything coming from a user, a file, a network request, or an external API can be malformed in ways your code cannot predict in advance. Wrapping the parsing or processing step in a try-catch turns a potential crash into a handled, recoverable case.

---

## 7. Key Takeaways

- try wraps code that might fail, one or more catch blocks each declare an exception type and the code to run if that exact type, or a subtype of it, is thrown inside the try.
- When an exception is thrown inside a try block, every remaining statement in that block is skipped and control jumps straight to the first matching catch, execution never resumes inside the try afterward.
- A catch block's declared type must match the thrown exception, or be one of its supertypes, an unrelated type will not catch it and the exception keeps propagating.
- An exception with no matching catch anywhere in the call chain propagates upward, method by method, until the JVM's default handler prints a stack trace and terminates the thread.
- A stack trace reads top to bottom, exception type and message first, then the exact throwing location, then each calling method up to the program's entry point.
- Wrapping the conversion of untrusted input, like Integer.parseInt() on user provided text, in a try-catch is one of the most common real world uses of this construct.
