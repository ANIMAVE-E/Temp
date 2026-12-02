# Encapsulation

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/encapsulation

A class does not have to expose every one of its fields directly to the outside world. **Encapsulation** is the practice of bundling an object's data together with the methods that operate on it, then hiding that data behind a controlled, public interface rather than leaving it open for any outside code to read or overwrite at will.

This topic covers what encapsulation actually means, why leaving fields directly accessible is discouraged, the standard pattern of private fields paired with public getters and setters, a real example of validation logic living inside a setter that a plain public field could never enforce, and how this discipline pays off as a codebase grows.

---

## 1. What Is Encapsulation

**Encapsulation** means keeping a class's fields private and exposing only a deliberate, public set of methods for reading and changing them. The object becomes something like a sealed capsule: its internal data is hidden inside, and the only way in or out is through the methods it chooses to expose.

This is different from simply organizing code into classes. A class with entirely public fields still groups data and behavior together, but it offers no protection at all, since any code anywhere can reach directly into that data and change it without the class ever getting a say.

![Outside code reaches the BankAccount object only through its public methods, never touching the private balance field directly](images/encapsulation/1784273987802-514446108.png)

*The class controls every path in and out of its own data.*

---

## 2. Why Direct Field Access Is Discouraged

When a field is declared public, any code anywhere in the program can assign it any value at all, including values that make no sense for the object. A BankAccount with a public balance field offers no way to stop outside code from setting that balance to a negative number, since a plain field assignment runs no logic and enforces no rule whatsoever.

The class that defines balance never even gets a chance to react, the assignment happens entirely outside its control. Any invariant the class was meant to protect, a balance that never goes negative, an age that stays within a sane range, simply cannot be enforced through a public field.

```java
class BankAccount {
    public double balance; // public field, no protection at all
}

public class DirectAccessDemo {
    public static void main(String[] args) {
        BankAccount account = new BankAccount();
        account.balance = -500; // compiles and runs fine, nothing stops this
        System.out.println(account.balance);
    }
}
```

![Outside code assigns a negative value directly to the public balance field, with no validation ever running](images/encapsulation/1784273989579-373094691.png)

*A public field cannot say no to an assignment.*

> **A public field can never enforce a rule**
>
> Field assignment in Java is a raw memory write, it never runs any of the class's own code. Whatever validation a class wants to apply has to live somewhere that assignment is forced to pass through, which a plain public field structurally cannot provide.

---

## 3. Private Fields with Public Getters and Setters

The standard fix is to mark a field **private**, which blocks every access to it from outside the class entirely, and then expose a deliberate public interface instead: a **getter** method to read the value and a **setter** method to change it. Every read and every write now passes through a method the class itself controls.

At its simplest, a getter and setter pair does nothing but forward the value through, but that thin layer is exactly what makes real validation possible later, without changing how any outside code calls the class.

| Aspect | Public Field | Private Field with Getter and Setter |
|---|---|---|
| Direct outside access | Any code can read or write it freely | Blocked entirely, only the class itself reaches it directly |
| Validation on write | Not possible, assignment bypasses the class | Possible, the setter runs before any value is accepted |
| Internal representation | Locked in, changing it can break outside code | Free to change, as long as the getter and setter signatures stay the same |

```java
class BankAccount {
    private double balance;

    public double getBalance() {
        return balance;
    }

    public void setBalance(double balance) {
        this.balance = balance;
    }
}
```

![Outside code can only reach the private balance field through setBalance and getBalance, never directly](images/encapsulation/1784273991143-994652287.png)

*A private field with a getter and setter routes every access through the class's own code.*

---

## 4. A Real Example: Validation Logic Inside a Setter

This is the real payoff of encapsulation. Because a setter is a method with a body, it can run any logic at all before it accepts a new value, including rejecting values that would leave the object in an invalid state, something a public field is structurally incapable of doing.

Below, Person's setAge method checks that an incoming age falls within a sane range before it ever reaches the field, throwing an exception instead of silently accepting nonsense. A public int age field could never do this, an assignment like person.age = -5 would simply succeed with no complaint from anyone.

```java
class Person {
    private int age;

    public int getAge() {
        return age;
    }

    public void setAge(int age) {
        if (age < 0 || age > 150) {
            throw new IllegalArgumentException("Age must be between 0 and 150");
        }
        this.age = age;
    }
}

public class ValidationDemo {
    public static void main(String[] args) {
        Person person = new Person();
        person.setAge(30);
        System.out.println(person.getAge()); // 30

        person.setAge(-5); // throws IllegalArgumentException, rejected before assignment
    }
}
```

![setAge(30) passes validation and updates the field, while setAge(-5) fails validation and throws an exception before the field ever changes](images/encapsulation/1784273992812-727188957.png)

*The field only ever changes when the setter's own rules allow it.*

> **A public field could never run this check**
>
> There is no way to attach validation logic to a plain field assignment. The moment even one rule needs enforcing on a field, whether at creation or later, that field belongs behind a setter, not out in the open as a public field.

---

## 5. Read-Only and Write-Only Properties

Because getters and setters are just ordinary methods, a class is free to expose only one of the pair. Leaving out a setter entirely produces a **read-only** property from the outside world's point of view: readable through the getter, but never changeable once the object exists, often paired with a private final field set only inside the constructor.

An order's id is a natural fit for this. It makes sense to read once assigned, but there is rarely any reason for outside code to ever change it after the order was created.

```java
class Order {
    private final String orderId;

    public Order(String orderId) {
        this.orderId = orderId;
    }

    public String getOrderId() {
        return orderId;
    }
    // No setOrderId method exists: orderId is readable but never
    // changeable from outside the class once the object is created.
}
```

![Order exposes getOrderId but has no setOrderId, making orderId readable from outside but never changeable after construction](images/encapsulation/1784273994517-377110379.png)

*Omitting a setter turns a field into a read-only property from the outside.*

---

## 6. Encapsulation and Maintainability

The lasting benefit of encapsulation shows up when a class's internal representation needs to change later. As long as the public getter and setter signatures stay the same, the actual fields backing them can be reorganized freely, and every piece of outside code calling those methods keeps working without a single change.

A BankAccount could switch from storing one balance field to computing it from a full list of individual transactions, and no code anywhere else in the program would need to know, since it only ever called getBalance and never touched a field directly.

```java
class BankAccountV1 {
    // Version 1: a single balance field
    private double balance;

    public double getBalance() {
        return balance;
    }
}

class BankAccountV2 {
    // Version 2: balance is now derived from a list of transactions,
    // but the public getBalance interface is unchanged
    private java.util.List<Double> transactions = new java.util.ArrayList<>();

    public double getBalance() {
        double total = 0;
        for (double t : transactions) {
            total += t;
        }
        return total;
    }
}
```

| Version | Internal Storage | Public Interface |
|---|---|---|
| V1 | A single private balance field | getBalance() |
| V2 | A private list of individual transactions | getBalance(), unchanged |

![The getBalance public interface stays fixed while the internal storage behind it changes from a single field to a list of transactions](images/encapsulation/1784273996194-44337728.png)

*A stable public interface lets internal details change freely underneath it.*

> **This decoupling is a major reason large codebases stay maintainable**
>
> Without encapsulation, every field of every class would effectively be part of the whole program's contract, and changing any internal detail anywhere risks breaking distant, unrelated code. Hiding fields behind a stable method interface keeps that blast radius small.

---

## 7. Key Takeaways

- **Encapsulation** means keeping a class's fields private and exposing a deliberate public interface of methods for reading and changing them, rather than leaving the data directly open.
- A public field cannot enforce any rule, since assignment to it runs no code at all, letting outside code set it to any value including invalid ones.
- The standard pattern is a **private field** paired with a public **getter** and **setter**, routing every read and write through the class's own methods.
- A setter can run real validation logic before accepting a value, rejecting invalid input outright, something a plain public field is structurally unable to do.
- Omitting a setter produces a **read-only** property from the outside, useful for values like an id that should never change once an object is created.
- Because outside code only ever calls the public getters and setters, a class's internal representation can change freely later without breaking any code that uses it, a major reason encapsulation keeps larger codebases maintainable.
