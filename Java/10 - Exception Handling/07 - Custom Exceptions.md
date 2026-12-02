# Custom Exceptions

*Java › Exception Handling*

Source: https://algorithmxlr8.io/languages/java/module-10-exception-handling/custom-exceptions

Every exception used so far in this module, IOException, ArithmeticException, IllegalArgumentException, was written by someone else and shipped inside the JDK. Nothing stops your own code from defining a brand new exception class the exact same way, extending Exception or RuntimeException, and a well designed one can carry information specific to your application's own failures that no built-in type was ever meant to hold.

This topic covers building a **custom exception** class from the ground up: choosing between extending Exception and RuntimeException, writing constructors that match Throwable's own patterns, adding extra fields for richer context, a complete real example, and honest guidance on when a custom exception earns its keep versus when it is unnecessary ceremony.

---

## 1. Why Build a Custom Exception Class at All

Take a bank account's withdraw() method rejecting a withdrawal that exceeds the balance. It could throw a plain IllegalArgumentException("Insufficient balance"), but a caller catching that only ever gets a text message, one shared with every other kind of invalid argument anywhere in the codebase, with no structured way to read exactly how much was requested or how much was actually available.

A dedicated InsufficientBalanceException gives that specific failure its own catchable type, distinct from any other IllegalArgumentException, and, being a normal class, it can carry its own fields, the requested amount and the available balance, so calling code can read exactly what happened programmatically instead of parsing a sentence.

![A generic exception only offers a text message, a custom exception offers structured fields a caller can read directly](images/custom-exceptions/1784227767331-299206765.png)

*The difference is between a caller parsing a sentence and a caller reading a field.*

```java
static void withdraw(double balance, double amount) {
    if (amount > balance) {
        throw new IllegalArgumentException("Insufficient balance");
    }
}

// A caller catching this only gets a message string, with no
// structured way to read the requested amount or the available balance.
```

> **A custom exception is a real design decision, not a default**
>
> Reaching for a new exception class the moment any failure occurs is a common overcorrection. The rest of this topic works through exactly what a custom exception adds, and the final section gives concrete guidance on when it earns that cost.

---

## 2. The Minimal Custom Exception

At its simplest, a custom exception is just a class that extends Exception or RuntimeException, with a constructor that forwards a message to its parent's constructor via super(message). That alone is a complete, fully working exception class, ready to be thrown and caught by its own specific type anywhere in the codebase.

![InvalidCouponException extends RuntimeException, with its constructor calling super(message)](images/custom-exceptions/1784227769259-125770504.png)

*The smallest possible custom exception is only a few lines long.*

```java
class InvalidCouponException extends RuntimeException {
    InvalidCouponException(String message) {
        super(message);
    }
}

public class MinimalCustomExceptionDemo {
    static void applyCoupon(String code) {
        if (!code.startsWith("SAVE")) {
            throw new InvalidCouponException("Coupon code not recognized: " + code);
        }
        System.out.println("Coupon applied: " + code);
    }

    public static void main(String[] args) {
        applyCoupon("XYZ123");
    }
}
```

---

## 3. Choosing extends Exception vs extends RuntimeException

This choice determines whether the new exception is checked or unchecked, and it follows the same guidance covered in the exception hierarchy topic. Extending Exception makes it checked, every caller must catch it or declare it, appropriate when the failure is an expected, recoverable outcome that callers genuinely need to plan for. Extending RuntimeException makes it unchecked, appropriate when the failure usually signals a bug, a violated precondition, or a case where forcing every single caller to handle it would be excessive.

| Extends | Compiler Behavior | Choose When |
|---|---|---|
| Exception | Checked, callers must catch or declare | The failure is an expected, recoverable outcome callers genuinely need to plan for |
| RuntimeException | Unchecked, catching is optional | The failure usually signals a bug or a violated precondition, or forcing every caller to handle it would be excessive |

![OrderNotFoundException extends Exception and is checked, InvalidCouponException extends RuntimeException and is unchecked](images/custom-exceptions/1784227770865-771333297.png)

*The same custom versus built-in question, and the same checked versus unchecked question, apply together here.*

```java
class OrderNotFoundException extends Exception { // checked
    OrderNotFoundException(String message) {
        super(message);
    }
}

class InvalidCouponException extends RuntimeException { // unchecked
    InvalidCouponException(String message) {
        super(message);
    }
}

class OrderService {
    void findOrder(String orderId) throws OrderNotFoundException {
        // callers of findOrder must catch OrderNotFoundException or declare it themselves
    }

    void applyCoupon(String code) {
        // callers of applyCoupon are never forced to catch InvalidCouponException
    }
}
```

---

## 4. Adding Custom Fields for Richer Context

Beyond an inherited message string, a custom exception is an ordinary class, free to hold any fields relevant to the failure it represents. Set through the constructor and exposed with getters, these fields let catching code read exactly what went wrong programmatically, the requested amount, the available balance, an order id, whatever the failure genuinely needs to communicate.

![InsufficientBalanceException holding its own requestedAmount and availableBalance fields alongside the inherited message field](images/custom-exceptions/1784227772684-273365930.png)

*A custom exception can carry structured data no built-in exception was ever designed to hold.*

```java
class InsufficientBalanceException extends RuntimeException {
    private final double requestedAmount;
    private final double availableBalance;

    InsufficientBalanceException(double requestedAmount, double availableBalance) {
        super("Cannot withdraw " + requestedAmount + ", only " + availableBalance + " available");
        this.requestedAmount = requestedAmount;
        this.availableBalance = availableBalance;
    }

    double getRequestedAmount() {
        return requestedAmount;
    }

    double getAvailableBalance() {
        return availableBalance;
    }
}
```

> **Keep extra fields final, set only through the constructor**
>
> An exception object is meant to be an immutable snapshot of the moment something went wrong. Mutable setters on an exception's extra fields invite code elsewhere to alter that snapshot after the fact, which defeats the entire point of capturing exactly what happened at the point of failure.

---

## 5. Constructors: Matching Throwable's Patterns

Throwable itself defines four standard constructor patterns, and a well designed custom exception typically mirrors at least the message and message with cause versions. The message with cause constructor matters especially for wrapping: catching a lower level exception and rethrowing it as a higher level, more meaningful one without losing the original failure's own stack trace and details.

| Constructor | When to Use It |
|---|---|
| No-argument | No message or cause, rare in practice, one of the others is usually clearer |
| (String message) | A plain description of what went wrong, the most common case |
| (String message, Throwable cause) | Wrapping a lower level exception while adding higher level context |
| (Throwable cause) | Wrapping a lower level exception with no extra message of its own |

```java
import java.io.IOException;

class DataSyncException extends Exception {
    DataSyncException(String message) {
        super(message);
    }

    DataSyncException(String message, Throwable cause) {
        super(message, cause);
    }
}

public class ConstructorPatternDemo {
    static void syncWithRemote() throws IOException {
        throw new IOException("Connection reset");
    }

    static void sync() throws DataSyncException {
        try {
            syncWithRemote();
        } catch (IOException e) {
            throw new DataSyncException("Failed to sync data with remote server", e);
        }
    }
}
```

---

## 6. Real Example: InsufficientBalanceException

Putting it all together, a BankAccount class throws InsufficientBalanceException from withdraw() whenever the requested amount exceeds the available balance, carrying both numbers with it. The caller catches it by its specific type, reads its message for a human readable explanation, and reads its fields directly to compute exactly how far short the account was.

![withdraw is called with an amount larger than the balance, throws InsufficientBalanceException carrying both amounts, and the caller catches it and reads the fields directly](images/custom-exceptions/1784227774805-458590860.png)

*The whole point of the custom fields: the caller never has to parse a sentence to get at the numbers.*

```java
class InsufficientBalanceException extends RuntimeException {
    private final double requestedAmount;
    private final double availableBalance;

    InsufficientBalanceException(double requestedAmount, double availableBalance) {
        super("Cannot withdraw " + requestedAmount + ", only " + availableBalance + " available");
        this.requestedAmount = requestedAmount;
        this.availableBalance = availableBalance;
    }

    double getRequestedAmount() {
        return requestedAmount;
    }

    double getAvailableBalance() {
        return availableBalance;
    }
}

class BankAccount {
    private double balance;

    BankAccount(double balance) {
        this.balance = balance;
    }

    void withdraw(double amount) {
        if (amount > balance) {
            throw new InsufficientBalanceException(amount, balance);
        }
        balance -= amount;
    }
}

public class BankAccountDemo {
    public static void main(String[] args) {
        BankAccount account = new BankAccount(100.0);
        try {
            account.withdraw(250.0);
        } catch (InsufficientBalanceException e) {
            System.out.println(e.getMessage());
            double shortfall = e.getRequestedAmount() - e.getAvailableBalance();
            System.out.println("You are short by: " + shortfall);
        }
    }
}
```

---

## 7. Naming and Package Conventions

Custom exception class names conventionally end in Exception, InsufficientBalanceException, OrderNotFoundException, InvalidCouponException, so anyone reading the code recognizes at a glance that it belongs to the exception hierarchy. In a larger project, custom exceptions are often grouped into a dedicated exceptions package near the code that throws them, keeping them easy to find without cluttering the classes that use them.

```java
package com.example.orders.exceptions;

public class OrderNotFoundException extends Exception {
    public OrderNotFoundException(String orderId) {
        super("No order found with id: " + orderId);
    }
}
```

> **End every custom exception's name with Exception**
>
> The convention is immediate and unambiguous: any class ending in Exception is understood at a glance to be part of the exception hierarchy, and IDEs, code reviewers, and future maintainers all rely on that convention holding.

---

## 8. When a Custom Exception Is Worth It, and When It Is Overkill

A custom exception earns its keep when callers genuinely need to catch this specific failure separately from others, when it represents a real, nameable domain concept, InsufficientBalanceException, SeatAlreadyBookedException, or when it needs to carry structured data a plain message cannot convey well. It becomes unnecessary ceremony when a built-in type already says exactly what happened, or when it is thrown and caught in exactly one small, local spot with no caller ever relying on its specific type.

| Situation | Custom Exception? |
|---|---|
| A real domain concept callers will catch specifically, InsufficientBalanceException, SeatAlreadyBookedException | Worth it |
| The failure carries structured data a plain string message cannot convey well | Worth it |
| A built-in type already says exactly what happened, a null argument, an invalid index | Overkill, reuse the built-in type |
| Thrown and caught in exactly one tiny, local method with no caller ever catching it by that specific type | Usually overkill |

![A decision point asking whether callers need to catch this failure specifically, leading either to a worthwhile custom exception or to reusing a built-in type](images/custom-exceptions/1784227776994-870989076.png)

*The same question, asked honestly, settles most of these decisions.*

---

## 9. Key Takeaways

- A custom exception is an ordinary class that extends Exception or RuntimeException, typically with a constructor that forwards a message to super(message).
- Extending Exception makes the custom exception checked, callers must catch or declare it, extending RuntimeException makes it unchecked, the same guidance from the exception hierarchy topic applies to this choice.
- Beyond the inherited message, a custom exception can hold its own final fields, set through the constructor and exposed with getters, giving callers structured, programmatic access to exactly what went wrong.
- Mirroring Throwable's message and message with cause constructors lets a custom exception wrap a lower level exception as its cause without losing the original failure's details.
- Custom exception class names conventionally end in Exception, and larger projects often group them into a dedicated exceptions package near the code that throws them.
- A custom exception is worth creating when it represents a real domain concept callers will catch specifically or when it carries structured data a message cannot, and is overkill when a built-in type already fits or nothing ever catches it by its specific type.
