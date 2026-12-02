# finally

*Java › Exception Handling*

Source: https://algorithmxlr8.io/languages/java/module-10-exception-handling/finally

try and catch handle the exception itself, but plenty of code needs to run regardless of whether an exception happened at all, closing a file, releasing a lock, disconnecting from a database. **finally** exists exactly for that: a block attached to a try that is guaranteed to run no matter how the try block finishes, normally, with an exception caught, or with an exception that is not caught at all.

This topic covers what finally actually guarantees, a full real world use case in closing a resource reliably, and a specific interaction with return statements that looks convenient but is a genuine anti-pattern worth avoiding on sight.

---

## 1. What finally Guarantees

A finally block is attached after a try, and optionally after one or more catch blocks. Whatever happens inside the try, whether it completes normally, throws an exception that gets caught, or throws one that does not, the finally block runs afterward every single time. A try can even be paired with just a finally and no catch at all, that is perfectly legal.

![try block runs, catch block runs only if an exception occurs, and finally runs after either path completes](images/finally/1784227293576-17220926.png)

*finally sits after every possible path out of the try, and runs on all of them.*

```java
public class BasicFinallyDemo {
    public static void main(String[] args) {
        try {
            System.out.println("Inside try");
            int result = 10 / 2;
            System.out.println("Result: " + result);
        } finally {
            System.out.println("Inside finally, always runs");
        }
    }
}
// Inside try
// Result: 5
// Inside finally, always runs
```

> **try plus finally with no catch at all is a valid, common shape**
>
> Not every try needs a catch. When the goal is only to guarantee cleanup runs, and any exception should keep propagating to the caller rather than being handled here, try with just a finally and no catch is exactly the right shape.

---

## 2. finally Runs Even When an Exception Is Not Caught

The guarantee holds even when the exception thrown inside the try has no matching catch at all. finally still runs first, before the exception is allowed to continue propagating up to the caller. The exception is not swallowed by this, it still propagates afterward exactly as it would have without a finally, finally just gets a chance to run first.

![An exception thrown in the try block still triggers the finally block before it continues propagating up the call stack](images/finally/1784227295732-922729779.png)

*finally runs before an uncaught exception is allowed to keep propagating, it does not stop the propagation.*

```java
public class UncaughtFinallyDemo {
    public static void main(String[] args) {
        try {
            System.out.println("Inside try");
            int result = 10 / 0;
        } finally {
            System.out.println("Inside finally, runs before the exception propagates");
        }
    }
}
// Inside try
// Inside finally, runs before the exception propagates
// Exception in thread "main" java.lang.ArithmeticException: / by zero
```

---

## 3. finally Runs Even With a return in try or catch

A return statement inside a try or catch block does not skip finally. The return value is computed and set aside, the finally block runs to completion, and only after that does the method actually return the value that was set aside. This is exactly why finally is trusted for cleanup work, there is no early exit path out of a try block, return included, that skips it.

![A return inside the try block computes its value, then finally still runs before the method actually hands that value back to the caller](images/finally/1784227297692-295443850.png)

*The return value is held until finally has finished running.*

```java
public class ReturnAndFinallyDemo {
    static String describe() {
        try {
            System.out.println("Inside try");
            return "from try";
        } finally {
            System.out.println("Inside finally, runs before the method actually returns");
        }
    }

    public static void main(String[] args) {
        System.out.println("Result: " + describe());
    }
}
// Inside try
// Inside finally, runs before the method actually returns
// Result: from try
```

---

## 4. Real Use Case: Closing Resources Reliably

Before Java 7 introduced try-with-resources, finally was the standard way to guarantee a resource like a file handle, a network socket, or a database connection got closed no matter what happened while using it. The resource is opened before the try, used inside the try, and closed inside the finally, so the closing code runs whether the read succeeds, throws a caught exception, or throws one that propagates.

![A resource opened before the try block, used inside it, and closed inside the finally block regardless of how the try block finished](images/finally/1784227299577-840573006.png)

*Opening outside, using inside, closing in finally, the classic pre try-with-resources pattern.*

```java
import java.io.FileReader;
import java.io.IOException;

public class ManualResourceClosingDemo {
    public static void main(String[] args) {
        FileReader reader = null;
        try {
            reader = new FileReader("data.txt");
            System.out.println("First character code: " + reader.read());
        } catch (IOException e) {
            System.out.println("Could not read data.txt: " + e.getMessage());
        } finally {
            if (reader != null) {
                try {
                    reader.close();
                } catch (IOException e) {
                    System.out.println("Failed to close the reader: " + e.getMessage());
                }
            }
        }
    }
}
```

> **The null check in finally is not optional**
>
> If new FileReader(path) itself is what throws, reader is still null when finally runs. Calling reader.close() without checking for null first would throw a fresh NullPointerException right there in the finally block. close() itself can also throw IOException, which is why it needs its own nested try-catch.

---

## 5. The return in finally Anti-Pattern

A return statement placed directly inside a finally block is a genuine trap, not just a style nitpick. It does not add to whatever the try or catch already decided to return, it completely replaces it. If the try block already executed a return, and finally then executes its own return, the try's return value is discarded without a trace, and the finally's value is what the caller actually receives.

![try returns one value, but finally also has a return statement, so the method actually returns the finally value and the try's return value is lost](images/finally/1784227301305-394375321.png)

*A return inside finally always wins, silently, over anything try or catch already decided to return.*

```java
public class ReturnInFinallyAntiPattern {
    static String risky() {
        try {
            return "from try";
        } finally {
            return "from finally"; // silently overrides the try's return value
        }
    }

    public static void main(String[] args) {
        System.out.println(risky()); // from finally, not "from try"
    }
}
```

```java
public class FinallySwallowsExceptionDemo {
    static int risky() {
        try {
            throw new RuntimeException("Something went wrong");
        } finally {
            return -1; // the RuntimeException above is discarded, it never propagates
        }
    }

    public static void main(String[] args) {
        System.out.println(risky()); // -1, the exception never reaches here
    }
}
```

> **Never use return, break, continue, or throw inside a finally block**
>
> As the second example shows, this is worse than just discarding a return value, a return inside finally can silently swallow an in-flight exception that was actively propagating, hiding a real failure completely with no warning of any kind. finally should contain cleanup code only, never a control flow statement that exits the method.

---

## 6. When finally Does Not Run

The always runs guarantee has one well known exception: calling System.exit() from inside a try or catch terminates the JVM immediately, and finally never gets the chance to run. The same is true if the JVM process is killed abruptly from outside, a crash, a forced kill signal, or a power failure, none of these give finally a chance to execute either.

![System.exit called inside the try block terminates the JVM immediately, so the finally block below it never runs](images/finally/1784227303006-276486153.png)

*System.exit is the one common, deliberate way to bypass finally entirely.*

```java
public class SystemExitDemo {
    public static void main(String[] args) {
        try {
            System.out.println("Inside try, about to exit");
            System.exit(0);
        } finally {
            System.out.println("This line never prints");
        }
    }
}
// Inside try, about to exit
```

> **This is a rare edge case, not a reason to distrust finally generally**
>
> Outside of System.exit() and an abrupt JVM shutdown, the guarantee holds for every normal path out of a try block, including uncaught exceptions and early returns. Calling System.exit() from inside application code that also relies on finally for cleanup is worth flagging in review.

---

## 7. try-with-resources: The Modern Replacement

Manually closing a resource in finally works, but it is verbose and easy to get subtly wrong, forgetting the null check, forgetting that close() itself can throw, or forgetting to close a second resource if opening a third one fails partway through. Java 7 introduced try-with-resources specifically to remove this boilerplate for any resource that implements AutoCloseable, closing it automatically, in the right order, without a finally block at all.

| Aspect | Manual close in finally | try-with-resources |
|---|---|---|
| Boilerplate | Requires a null check plus a nested try-catch around close() | Resource is closed automatically, no extra code needed |
| Multiple resources | Each one needs its own null check and close call | Multiple resources can be declared together, each closed automatically in reverse order |
| Available since | The very first versions of Java | Java 7 |

```java
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;

public class TryWithResourcesPreview {
    public static void main(String[] args) {
        try (BufferedReader reader = new BufferedReader(new FileReader("data.txt"))) {
            System.out.println(reader.readLine());
        } catch (IOException e) {
            System.out.println("Could not read data.txt: " + e.getMessage());
        }
        // reader.close() is called automatically here, no finally needed
    }
}
```

---

## 8. Key Takeaways

- A finally block attached to a try is guaranteed to run whether the try completes normally, throws an exception that gets caught, or throws one that does not, try with just a finally and no catch at all is perfectly legal.
- finally still runs even when the exception in the try has no matching catch, it runs first and then the exception continues propagating exactly as it would have without a finally.
- A return inside try or catch does not skip finally, the return value is computed, finally runs to completion, and only then does the method actually return.
- Before try-with-resources, finally was the standard way to guarantee a resource got closed, opened before the try, used inside it, closed inside the finally with a null check and its own nested try-catch.
- A return, break, continue, or throw placed directly inside a finally block silently overrides whatever the try or catch already decided to do, including discarding an exception that was actively propagating, this is a genuine anti-pattern to avoid.
- System.exit() called from inside a try or catch terminates the JVM immediately and skips finally entirely, one of the very few exceptions to the always runs guarantee.
