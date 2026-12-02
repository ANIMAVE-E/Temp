# throws

*Java › Exception Handling*

Source: https://algorithmxlr8.io/languages/java/module-10-exception-handling/throws

A method that internally calls something capable of throwing a checked exception has two choices: handle it right there with a try-catch, or announce to its own callers that this possibility exists and pass the obligation up. **throws** is exactly that announcement, a clause on a method signature listing the checked exceptions it might let escape.

This topic covers the throws clause's syntax, why it only applies to checked exceptions in any enforced way, exactly how it differs from the throw statement covered in the previous topic despite the near identical name, and what the compiler forces a caller to do once a method declares one.

---

## 1. The throws Clause

A throws clause sits on a method's signature, right after the parameter list and before the opening brace of the method body: returnType methodName(parameters) throws ExceptionType. It can list a checked exception the method's own code might let propagate out, either because it throws that exception directly, or because it calls something else that does and chooses not to catch it locally.

![A method signature broken into its return type and name, its throws clause, and its body](images/throws/1784227603932-76890009.png)

*throws is written as part of the signature itself, between the parameter list and the method body.*

```java
import java.io.IOException;

public class ThrowsSyntaxDemo {
    static void loadFile(String path) throws IOException {
        java.io.FileReader reader = new java.io.FileReader(path);
        reader.read();
        reader.close();
    }
}
```

> **throws documents a possibility, it does not make anything happen**
>
> Writing throws IOException on a method does not throw anything by itself, and does not guarantee the method ever will on any particular call. It only grants the method permission to let an IOException escape without catching it locally, and warns callers that they need to plan for that.

---

## 2. throws Only Matters for Checked Exceptions

The compiler only forces a throws declaration, or a catch, for checked exceptions. RuntimeException, Error, and all of their subclasses never require it, code that can throw a NullPointerException compiles perfectly well with no throws clause anywhere in sight. A throws clause can technically still be written for an unchecked exception purely as documentation, but the compiler does not require or check it.

| Exception Type | Must Be Declared With throws (or Caught) to Compile |
|---|---|
| Checked (Exception subclasses other than RuntimeException) | Yes, compiler enforced |
| RuntimeException and its subclasses | No, never required |
| Error and its subclasses | No, never required |

![A method calling something that can throw asks whether it is checked, if so a catch or throws declaration is required, if unchecked it is optional and rarely written](images/throws/1784227606244-790465347.png)

*The checked versus unchecked split is the entire reason throws exists as a compiler enforced rule at all.*

```java
import java.io.IOException;

public class CheckedVsUncheckedThrows {
    // Compiles fine: NullPointerException is unchecked, throws is optional here
    static void mayNpe() {
        String s = null;
        System.out.println(s.length());
    }

    // Required: IOException is checked, this will not compile without throws
    static void mayFail() throws IOException {
        java.io.FileReader reader = new java.io.FileReader("data.txt");
        reader.close();
    }
}
```

---

## 3. throw vs throws: Statement vs Declaration

Despite the near identical spelling, throw and throws are unrelated in what they actually do. throw is a statement that executes at runtime and raises exactly one exception instance, right there, the moment the line runs. throws is metadata attached to a method's signature, checked entirely at compile time, and it never executes at all, it has no runtime behavior of its own.

| Aspect | throw | throws |
|---|---|---|
| What it is | A statement | A declaration on a method signature |
| When it runs | At runtime, the moment it executes | Never runs, checked entirely at compile time |
| What follows it | One exception instance, new SomeException(message) | One or more exception types, separated by commas |
| Where it appears | Inside a method body | On the method signature itself |

![throw is a statement that raises one specific exception object at runtime, throws is a declaration that only announces a possibility at compile time](images/throws/1784227608276-98855943.png)

*Two similarly spelled keywords with almost nothing else in common.*

```java
import java.io.IOException;

public class ThrowVsThrowsDemo {
    static void readConfig(boolean fail) throws IOException {
        if (fail) {
            throw new IOException("Config file is corrupted");
        }
        System.out.println("Config loaded");
    }
}
```

---

## 4. What a Caller Must Do: Catch or Declare

Calling a method that declares throws SomeCheckedException leaves the caller with exactly two compiler enforced options: wrap the call in a try-catch that catches that exception type, or declare throws SomeCheckedException on the calling method's own signature, passing the same obligation one level further up. This chain can repeat across several methods, until some method further up the call chain finally catches it with a real try-catch.

![level3 declares throws IOException, level2 calls it and also declares throws IOException, level1 finally catches it and the obligation ends there](images/throws/1784227611123-588262471.png)

*The obligation to handle a checked exception travels up the call chain, declaration by declaration, until something actually catches it.*

```java
import java.io.IOException;

public class ObligationChainDemo {
    static void level3() throws IOException {
        throw new IOException("Disk read failed");
    }

    static void level2() throws IOException {
        level3(); // declares throws IOException, passes the obligation up
    }

    static void level1() {
        try {
            level2();
        } catch (IOException e) {
            System.out.println("Handled at level1: " + e.getMessage());
        }
    }

    public static void main(String[] args) {
        level1();
    }
}
// Handled at level1: Disk read failed
```

---

## 5. Declaring Multiple Exceptions

A throws clause can list more than one exception type, separated by commas, when a method might let more than one checked exception escape. This is different from the multi-catch syntax covered in the multiple catch blocks topic, which joins types with a pipe inside a single catch's parentheses, throws lists possibilities on a signature, multi-catch matches several types in one handler.

```java
import java.io.IOException;
import java.sql.SQLException;

public class MultipleThrowsDemo {
    static void syncData() throws IOException, SQLException {
        // reads a file, then writes the result to a database
    }
}
```

> **Commas in throws, a pipe in multi-catch, easy to mix up**
>
> throws IOException, SQLException declares two separate possibilities a method might propagate. catch (IOException | SQLException e) instead matches either of two types with one shared handler inside a catch block. Same two exception types, two entirely different syntaxes serving two entirely different purposes.

---

## 6. throws and Overriding: Rules for Subclasses

When a subclass overrides a method that declares throws, it cannot widen what it might throw. It may declare the exact same checked exception, a narrower subtype of it, or drop the throws clause entirely and declare nothing. It may never add a new checked exception, or a broader one, that the original method did not already permit.

This restriction exists to protect callers written against the supertype. Code holding a reference typed as the supertype and calling its method only ever prepares to handle the exceptions that method's signature promised, if an override could silently add a broader or unrelated checked exception, that guarantee would break and existing callers could face a checked exception they never accounted for.

![An override may declare a narrower exception than its parent, or none at all, but never a broader or unrelated checked exception](images/throws/1784227613393-337367517.png)

*Overriding methods can only narrow a throws clause, never widen it.*

```java
import java.io.FileNotFoundException;
import java.io.IOException;

class DataLoader {
    void load() throws IOException {
        // ...
    }
}

class StrictFileLoader extends DataLoader {
    @Override
    void load() throws FileNotFoundException { // narrower, allowed
        // ...
    }
}

class RelaxedLoader extends DataLoader {
    @Override
    void load() { // no throws at all, also allowed
        // ...
    }
}

// class BrokenLoader extends DataLoader {
//     @Override
//     void load() throws java.sql.SQLException { } // compile error, broader and unrelated
// }
```

---

## 7. Real Example: A File-Loading Method's Signature

Putting this together, a small settings loader shows the whole chain in one place: loadSettings declares throws IOException since FileReader can fail, run calls it and, rather than handling the failure itself, also declares throws IOException and lets it propagate further, and main finally catches it with a real try-catch, the point where the obligation actually gets discharged.

![loadSettings declares throws IOException, run also declares it and propagates it further, main finally catches it and the chain ends](images/throws/1784227615406-880967752.png)

*Each method in the chain either catches the exception or explicitly declares that it might pass it along.*

```java
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;

public class SettingsLoader {
    static String loadSettings(String path) throws IOException {
        BufferedReader reader = new BufferedReader(new FileReader(path));
        String firstLine = reader.readLine();
        reader.close();
        return firstLine;
    }

    static void run() throws IOException {
        String settings = loadSettings("app.settings");
        System.out.println("Loaded: " + settings);
    }

    public static void main(String[] args) {
        try {
            run();
        } catch (IOException e) {
            System.out.println("Failed to start, could not load settings: " + e.getMessage());
        }
    }
}
```

---

## 8. Key Takeaways

- throws is a clause on a method signature, after the parameter list, listing the checked exceptions that method might let propagate, it documents a possibility, it does not raise anything by itself.
- throws only matters for checked exceptions, the compiler never requires it for RuntimeException, Error, or their subclasses, though it can still be written on them purely as documentation.
- throw and throws are unrelated despite the similar spelling, throw is a statement that runs at runtime and raises one exception object, throws is compile time metadata on a method's signature.
- A caller of a method that declares throws SomeCheckedException must either catch it in a try-catch or declare throws itself, passing the obligation up the call chain until something eventually catches it.
- A throws clause can list multiple exception types separated by commas, throws IOException, SQLException, different from multi-catch's pipe syntax used inside a single catch block.
- An overriding method can only declare the same checked exceptions as the method it overrides, narrower ones, or none at all, never a new or broader checked exception, this keeps code written against the supertype safe.
