# Interfaces

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/interfaces

Whenever you write compareTo() on a class so it can be sorted, or run() on a class so a thread can execute it, you are fulfilling a promise defined somewhere else entirely: an **interface**. An interface describes what a class must be able to do, without ever describing how, and any class willing to make that promise can implement it.

This topic covers what an interface actually is, how the implements keyword fulfills its contract, how a single class can implement several interfaces at once unlike single class inheritance, the default and static methods Java 8 added to interfaces, and a complete real example built around a Drivable interface shared by a Car and a Motorcycle.

---

## 1. What Is an Interface

An **interface** is a reference type in Java that defines a set of method signatures a class agrees to implement, without providing any implementation itself. Traditionally, before Java 8, an interface was **100% abstract**: every method inside it was implicitly public and abstract, meaning it had a signature but no body at all.

An interface answers the question of what a class can do, never how it does it. Any class that implements the interface must supply the actual method bodies, and different implementing classes are completely free to fill those bodies in with entirely different logic.

```java
interface Drivable {
    void accelerate();
    void brake();
}
```

![The Drivable interface declares accelerate and brake with no method bodies at all](images/interfaces/1784274739781-905707703.png)

*An interface states what must be done, never how it gets done.*

> **Interface fields are constants, whether you write it or not**
>
> Any field declared inside an interface is implicitly public, static, and final, meaning it behaves as a shared constant rather than per-object state. Interfaces are built to describe behavior, not to hold mutable data, so this restriction exists by design.

---

## 2. Implementing an Interface with the implements Keyword

A class fulfills an interface's contract using the **implements** keyword, followed by supplying a real, concrete body for every abstract method the interface declares. If even one abstract method is left unimplemented, the class itself must be declared abstract, or the code simply fails to compile.

Below, Car implements Drivable by writing an actual body for both accelerate() and brake(). Every method implemented from an interface must also be marked public, since an interface method is implicitly public and a subclass or implementing class can never reduce the visibility it inherits.

```java
class Car implements Drivable {
    @Override
    public void accelerate() {
        System.out.println("Car accelerating smoothly.");
    }

    @Override
    public void brake() {
        System.out.println("Car braking with disc brakes.");
    }
}
```

![Car implements the Drivable interface and supplies real bodies for accelerate and brake](images/interfaces/1784274741549-955401204.png)

*implements is the promise, the method bodies are how that promise gets kept.*

> **The compiler enforces the contract for you**
>
> Leaving out an override for even one abstract method produces a compile error stating the class must either be declared abstract or implement the missing method. This is exactly what makes interfaces reliable: a class simply cannot claim to be Drivable while secretly missing part of what Drivable requires.

---

## 3. A Class Can Implement Multiple Interfaces

A Java class can only **extend** one superclass, but it can **implement** as many interfaces as it needs, separated by commas. This is a deliberate difference: a class naturally has one place in a single inheritance hierarchy, but it can genuinely possess many independent capabilities at once, and interfaces are the tool for modeling exactly that.

A Car might extend a single Vehicle superclass for shared state like a manufacturer and model, while separately implementing Drivable, Insurable, and Sellable, three completely unrelated capabilities layered on top. None of those interfaces know or care about each other.

```java
interface Drivable {
    void accelerate();
}

interface Insurable {
    double calculatePremium();
}

class Car implements Drivable, Insurable {
    @Override
    public void accelerate() {
        System.out.println("Car accelerating");
    }

    @Override
    public double calculatePremium() {
        return 500.0;
    }
}
```

| Aspect | extends (class inheritance) | implements (interfaces) |
|---|---|---|
| How many allowed | Exactly one superclass | Any number of interfaces |
| What it models | A single shared line of ancestry | Independent capabilities mixed into one class |
| State inherited | Fields and concrete methods from the parent | Traditionally none, only method signatures to fulfill |

![Car extends only Vehicle but implements both Drivable and Insurable at the same time](images/interfaces/1784274742989-553146555.png)

*One superclass, but as many implemented interfaces as the design actually needs.*

---

## 4. Default Methods: Interfaces With Real Implementation

Java 8 introduced **default methods**, interface methods marked with the default keyword that carry an actual body. Any implementing class automatically inherits that behavior for free and is never required to override it, though it remains free to supply its own version if it needs different behavior.

Default methods exist mainly so library authors can add new methods to an interface that already has many existing implementations, without breaking every one of them. Before Java 8, adding even a single new abstract method to a widely implemented interface would have broken every class that implemented it.

```java
interface Drivable {
    void accelerate();

    default void honk() {
        System.out.println("Beep beep!");
    }
}

class Car implements Drivable {
    @Override
    public void accelerate() {
        System.out.println("Car accelerating");
    }
    // honk() is inherited automatically, no need to implement it here.
}
```

![Both Car and Motorcycle inherit the default honk method from Drivable automatically, without either one implementing it](images/interfaces/1784274744382-913837620.png)

*A default method is written once on the interface and reused by every implementing class for free.*

> **Two conflicting default methods force an explicit override**
>
> If a class implements two interfaces that each declare a default method with the exact same signature, Java cannot silently pick one over the other. The implementing class must override that method itself and decide the actual behavior, or the code fails to compile.

---

## 5. Static Methods in Interfaces

Java 8 also allowed **static methods** directly on interfaces. A static interface method belongs to the interface itself, not to any implementing object, and it is called through the interface name, exactly like a static method on a regular class.

Static interface methods are commonly used for small utility logic that is closely related to the interface but does not depend on any particular implementing instance's state.

```java
interface Drivable {
    void accelerate();

    static double convertMphToKph(double mph) {
        return mph * 1.60934;
    }
}

double kph = Drivable.convertMphToKph(60); // called on the interface itself, not an object
```

![convertMphToKph is called directly on the Drivable interface name, while accelerate is called on an actual Car object](images/interfaces/1784274745814-826604690.png)

*Static interface methods belong to the interface itself, never to any one implementing object.*

| Method Type | Has a Body? | Called On | Introduced In |
|---|---|---|---|
| Abstract method | No | An implementing object | Java 1.0 |
| Default method | Yes | An implementing object | Java 8 |
| Static method | Yes | The interface name itself | Java 8 |

---

## 6. A Real Example: Drivable Implemented by Car and Motorcycle

Putting every piece together, Drivable declares two abstract methods and one default method, and both Car and Motorcycle implement it with their own accelerate() and brake() logic while inheriting honk() unchanged. Just like the Shape array from the Polymorphism topic, a single Drivable array can hold both kinds of vehicles and be looped over once.

```java
interface Drivable {
    void accelerate();
    void brake();

    default void honk() {
        System.out.println("Beep beep!");
    }
}

class Car implements Drivable {
    @Override
    public void accelerate() {
        System.out.println("Car accelerating smoothly.");
    }

    @Override
    public void brake() {
        System.out.println("Car braking with disc brakes.");
    }
}

class Motorcycle implements Drivable {
    @Override
    public void accelerate() {
        System.out.println("Motorcycle accelerating quickly.");
    }

    @Override
    public void brake() {
        System.out.println("Motorcycle braking with a hand lever.");
    }
}

public class DrivableDemo {
    public static void main(String[] args) {
        Drivable[] vehicles = { new Car(), new Motorcycle() };

        for (Drivable vehicle : vehicles) {
            vehicle.accelerate();
            vehicle.brake();
            vehicle.honk();
        }
    }
}
```

![A Drivable array holds both a Car and a Motorcycle, and each element responds to accelerate, brake, and honk](images/interfaces/1784274747182-32442355.png)

*One loop, written against Drivable alone, correctly handles every implementing class mixed together.*

> **An interface reference works just like a superclass reference**
>
> The Drivable vehicle variable in the loop above behaves exactly like the Shape reference from the Polymorphism topic. Java dispatches accelerate() and brake() to whichever real class, Car or Motorcycle, actually sits behind the reference at runtime.

---

## 7. Key Takeaways

- An **interface** defines a contract of method signatures a class must implement, traditionally with no implementation of its own at all.
- A class fulfills that contract with the **implements** keyword, supplying a concrete public body for every abstract method the interface declares.
- Unlike single class inheritance through extends, a class can **implement multiple interfaces** at once, modeling several independent capabilities together.
- **Default methods**, introduced in Java 8, carry a real body that implementing classes inherit automatically, letting interfaces gain new methods without breaking existing implementers.
- **Static methods** on an interface belong to the interface itself and are called through its name directly, never through an implementing object.
- A Drivable array holding both Car and Motorcycle objects can be looped over once, with each element correctly dispatching to its own implementation, no type checking required.
