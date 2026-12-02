# throw

*Java › Exception Handling*

Source: https://algorithmxlr8.io/languages/java/module-10-exception-handling/throw

Every exception caught in the previous topics arrived because some method inside the standard library, dividing by zero, indexing an array out of bounds, decided internally to raise one. Your own code can do exactly the same thing with the **throw** statement: manually create an exception object and hand it directly to the JVM to start propagating, on purpose, at the exact point your code decides something has genuinely gone wrong.

This topic covers the throw statement's syntax, the difference between throwing a built-in exception class and a custom one, why throw immediately hands control to the nearest matching catch, or up the call stack if there is none, and a complete real world validation example.

---

## 1. The throw Statement

The throw keyword is followed by an actual exception object, and raises it right there. It is almost always written as throw new SomeException("a clear message"), constructing a fresh instance and throwing it in the same statement. Once throw executes, that exception behaves exactly like one thrown from deep inside the standard library, it can be caught by a surrounding try-catch, or it propagates up the call stack if nothing catches it.

![Code detects an invalid condition, throws a new exception, and the current method stops immediately](images/throw/1784227420828-873640733.png)

*throw is how your own code manually raises an exception, on purpose, the moment it detects a real problem.*

```java
public class ThrowBasicDemo {
    public static void main(String[] args) {
        int age = -5;
        if (age < 0) {
            throw new IllegalArgumentException("Age cannot be negative: " + age);
        }
        System.out.println("Age is valid: " + age);
    }
}
// Exception in thread "main" java.lang.IllegalArgumentException: Age cannot be negative: -5
```

> **throw and throws look similar but do very different jobs**
>
> throw is a statement that actually raises one specific exception object at a specific point in the code. throws is a declaration on a method signature announcing what it might raise. This topic covers throw, the next topic in this module covers throws in full.

---

## 2. throw Immediately Transfers Control

As soon as a throw statement executes, the rest of the current method stops running immediately, mid statement if need be. Control transfers straight to the nearest enclosing try's matching catch block if one exists in the current method, or the method exits abnormally right there and the exception propagates to whichever method called it, exactly the propagation behavior covered in the try-catch topic.

![A line before the throw statement runs normally, throw executes, and the line after it never runs at all](images/throw/1784227422934-78363803.png)

*Nothing after a throw statement in the same method executes, control leaves immediately.*

```java
public class ThrowStopsExecutionDemo {
    static void check(int value) {
        System.out.println("Checking " + value);
        if (value == 0) {
            throw new ArithmeticException("Value cannot be zero");
        }
        System.out.println("This line never runs when value is 0");
    }

    public static void main(String[] args) {
        try {
            check(0);
        } catch (ArithmeticException e) {
            System.out.println("Caught: " + e.getMessage());
        }
    }
}
// Checking 0
// Caught: Value cannot be zero
```

---

## 3. Throwing Built-in Exceptions

Java's standard library ships dozens of ready made exception classes, and in most everyday cases the right one to throw already exists, there is no need to invent a new class. Reusing a well known built-in type also gives callers a familiar type to catch selectively, rather than a one-off class they have never seen before.

| Exception | When to Throw It Yourself |
|---|---|
| IllegalArgumentException | A method argument's value is invalid, wrong range, wrong format, and so on |
| IllegalStateException | A method is called when the object is not in a state that allows it, such as starting something already started |
| UnsupportedOperationException | A method is deliberately not supported by a particular implementation |
| NullPointerException | Explicitly rejecting a null argument early, often via java.util.Objects.requireNonNull |

```java
import java.util.Objects;

public class BuiltInThrowDemo {
    static void setUsername(String username) {
        Objects.requireNonNull(username, "username cannot be null");
        if (username.isBlank()) {
            throw new IllegalArgumentException("username cannot be blank");
        }
        System.out.println("Username set to: " + username);
    }

    public static void main(String[] args) {
        setUsername("himanshu");
        setUsername("");
    }
}
```

> **Prefer a specific built-in type over a bare generic exception**
>
> throw new RuntimeException("bad input") compiles and works, but it gives calling code nothing specific to catch selectively. Reaching for IllegalArgumentException, IllegalStateException, or another purpose built type communicates exactly what went wrong and lets callers write a targeted catch if they want one.

---

## 4. Throwing Custom Exceptions

Sometimes none of the built-in types capture the specific business meaning of a failure, insufficient balance, a seat that is already booked, an order that has already shipped. Defining a small custom exception class, one that extends Exception or RuntimeException, lets throw raise something callers can catch by that exact specific type, and, since it is a normal class, it can carry extra fields relevant to that particular failure.

![IllegalArgumentException from the JDK and a custom InsufficientBalanceException both slot into the hierarchy as ordinary subclasses of RuntimeException](images/throw/1784227424789-398744902.png)

*A custom exception is not special to the language, it is just another class in the same hierarchy as every built-in exception.*

```java
class InsufficientBalanceException extends RuntimeException {
    InsufficientBalanceException(String message) {
        super(message);
    }
}

public class CustomThrowDemo {
    static void withdraw(double balance, double amount) {
        if (amount > balance) {
            throw new InsufficientBalanceException(
                "Cannot withdraw " + amount + ", balance is only " + balance);
        }
        System.out.println("Withdrew " + amount);
    }

    public static void main(String[] args) {
        withdraw(100.0, 250.0);
    }
}
// Exception in thread "main" InsufficientBalanceException: Cannot withdraw 250.0, balance is only 100.0
```

> **Designing a good custom exception class is covered in its own topic**
>
> Choosing between extending Exception and RuntimeException, adding meaningful extra fields, and deciding when a custom exception is actually worth creating are covered in full in the custom exceptions topic later in this module.

---

## 5. throw Requires an Actual Throwable Instance

The operand of a throw statement must be a real object whose runtime type is Throwable or one of its subclasses, built with new. throw "Something broke"; does not compile, a plain String is not a Throwable. throw SomeException.class; does not compile either, a Class object is not an instance of the exception, it merely describes the exception's type. throw only ever accepts an actual constructed exception instance.

![A newly constructed exception instance is a valid throw target, a plain String or Class object is not and fails to compile](images/throw/1784227427107-982212488.png)

*throw needs a real object, one that genuinely extends Throwable, not text or a type reference.*

```java
throw new IllegalStateException("Order already shipped"); // valid, a real Throwable instance

// throw "Order already shipped"; // does not compile, a String is not a Throwable
// throw IllegalStateException.class; // does not compile, a Class object is not a Throwable
```

---

## 6. Rethrowing an Exception

throw is not only used to raise a brand new exception, it is also how a catch block rethrows the exception it just caught, after doing some local handling like logging, without swallowing the underlying failure. Writing throw e; inside a catch block sends that same exception object further up the call stack once this method has finished reacting to it locally.

![A catch block logs the failure and then rethrows the same exception with throw e, letting it continue propagating up the call stack](images/throw/1784227429147-302839615.png)

*Rethrowing lets code react locally, log a message, update a counter, without ending the exception's propagation there.*

```java
public class RethrowDemo {
    static void process(String input) {
        try {
            int value = Integer.parseInt(input);
            System.out.println("Processed: " + value);
        } catch (NumberFormatException e) {
            System.out.println("Logging failure for input: " + input);
            throw e; // rethrow the same exception after logging it
        }
    }

    public static void main(String[] args) {
        process("abc");
    }
}
// Logging failure for input: abc
// Exception in thread "main" java.lang.NumberFormatException: For input string: "abc"
```

> **Rethrowing with throw e keeps the original stack trace intact**
>
> Because throw e; propagates the exact same exception object that was caught, its stack trace still points at the original line that first threw it, not at the rethrow statement. This is one reason rethrowing the same object is preferable to catching one exception and throwing a brand new, unrelated one in its place.

---

## 7. Real Example: Validating Input Before Processing

A very common real use of throw is validating a method's arguments right at the start, before any real work happens, and rejecting anything invalid immediately with a clear message describing exactly what was wrong. The example below checks an order's fields one at a time, throwing IllegalArgumentException the moment the first problem is found.

![validateOrder checks the customer id, then the quantity, throwing IllegalArgumentException immediately at whichever check fails first](images/throw/1784227430924-396837691.png)

*Each validation check throws its own clearly worded exception the instant a problem is found.*

```java
public class OrderValidator {
    static void validateOrder(int quantity, double price, String customerId) {
        if (customerId == null || customerId.isBlank()) {
            throw new IllegalArgumentException("customerId is required");
        }
        if (quantity <= 0) {
            throw new IllegalArgumentException("quantity must be positive, got " + quantity);
        }
        if (price < 0) {
            throw new IllegalArgumentException("price cannot be negative, got " + price);
        }
        System.out.println("Order valid: " + quantity + " units at " + price + " for customer " + customerId);
    }

    public static void main(String[] args) {
        validateOrder(3, 19.99, "cust-101");
        validateOrder(-1, 19.99, "cust-101");
    }
}
// Order valid: 3 units at 19.99 for customer cust-101
// Exception in thread "main" java.lang.IllegalArgumentException: quantity must be positive, got -1
```

---

## 8. Key Takeaways

- throw manually raises an exception, taking an actual constructed instance, usually written as throw new SomeException("message"), and hands it directly to the JVM to start propagating.
- As soon as throw executes, the rest of the current method stops immediately, control transfers to the nearest matching catch, or propagates to the caller if there is none in the current method.
- Reaching for an existing built-in exception, IllegalArgumentException and IllegalStateException are the two most common choices, is usually better than a bare generic RuntimeException or a needless custom class.
- A custom exception class, covered in full later in this module, is worth creating when a failure has specific business meaning that no built-in type captures, otherwise a built-in type is the simpler choice.
- throw only accepts a real object that extends Throwable, built with new, a plain String or a Class object is not a valid throw target and will not compile.
- Writing throw e; inside a catch block rethrows the same exception object after local handling like logging, preserving its original stack trace rather than resetting it.
