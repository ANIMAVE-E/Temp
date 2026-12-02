# Default Methods

*Java › Java 8 Features*

Source: https://algorithmxlr8.io/languages/java/module-14-java-8-features/default-methods

The four topics before this one built a working relationship with Java's functional style: writing behavior inline with Lambda Expressions, the single method interface shape that behavior targets in Functional Interfaces, a shorthand for lambdas that call something that already exists with Method References, and the pipeline model that consumes all of it in Stream API and Optional.  
  
Functional Interfaces mentioned in passing that **default methods** and **static methods** do not count against the single abstract method rule. This topic goes back to explain default methods properly: what problem they were actually built to solve, what happens when two of them collide, and how static methods differ.

default methods are not really about functional interfaces at all. They are a general mechanism for evolving any interface without breaking the classes that already implement it, and the four topics that follow, **Predicate**, **Function**, **Consumer**, and **Supplier**, each lean on that exact mechanism for their own combinator methods like and, or, andThen, and compose.

---

## 1. The Problem: Adding a Method to an Interface Breaks Everyone

An interface is a contract: every class that implements it promises to supply a working body for each of its abstract methods. Before Java 8, that promise cut both ways. If the interface itself ever gained a brand new abstract method, every existing class implementing it, no exceptions, was suddenly out of contract and would not compile again until it supplied an implementation.

That was fine for a small interface written for one project. It was a real problem for an interface like **Collection** or **List**, implemented by ArrayList, LinkedList, HashSet, and thousands of classes across the entire Java ecosystem, in the JDK itself and in every library and application built on top of it.

```java
interface Shape {
    double area();
}

class Circle implements Shape {
    private double radius;
    Circle(double radius) { this.radius = radius; }
    public double area() { return Math.PI * radius * radius; }
}

// Before Java 8: adding a new abstract method here breaks Circle,
// and every other class that already implements Shape, until each
// one supplies an implementation of perimeter too.
interface ShapeWithPerimeter {
    double area();
    double perimeter(); // every existing implementer must now add this
}
```

![The Collection interface gaining a new abstract method, with ArrayList, LinkedList, and every third party List implementation all hitting a compile error since none of them supply the new method yet](images/default-methods/1784291292974-724023759.png)

*Before Java 8, adding any abstract method to a widely implemented interface was effectively impossible without breaking the ecosystem.*

---

## 2. The Historical Motivation: forEach and stream Needed a Home

Java 8 wanted every Collection to gain new methods: **forEach** to iterate with a Consumer, **stream** to open a Stream API pipeline, **removeIf** to delete elements matching a Predicate. Doing that the old way, as brand new abstract methods, would have broken ArrayList, LinkedList, every third party collection class, and every application class that had ever implemented Collection, none of which could simply be forced to recompile with new code overnight.

**default methods** solved exactly this. A method declared default on an interface carries its own body, right there in the interface. Every class that already implements that interface inherits a fully working version of the new method automatically, without a single line of new code in any of them, while a class that wants different behavior is still free to override it.

```java
public interface Iterable<T> {
    Iterator<T> iterator(); // the one abstract method, unchanged since before Java 8

    default void forEach(Consumer<? super T> action) {
        for (T t : this) {
            action.accept(t);
        }
    }
}

// ArrayList, LinkedList, and any class written years before Java 8
// that implements Iterable now has a working forEach method, with
// zero new code required in any of them.
```

![The Collection interface gaining a default forEach method, with ArrayList, LinkedList, and a custom List all inheriting a working forEach for free, while HashSet is still free to override it with its own version](images/default-methods/1784291294819-716515756.png)

*A default method gives every existing implementer a working implementation automatically, and only the ones that want something different need to override it.*

> **Why This Was Urgent**
>
> Binary compatibility mattered enormously here: millions of already compiled .class files implementing Collection existed across the Java ecosystem in 2014. default methods let the JDK add forEach, stream, and removeIf to Collection and List in Java 8 without a single one of those existing classes needing to be touched, recompiled, or even aware that anything had changed.

---

## 3. Declaring and Using a Default Method

The syntax is a single keyword: **default** in front of a method that otherwise looks completely ordinary, complete with a method body in braces. An interface can mix any number of abstract methods, which still have no body and must be implemented by every non abstract class, with any number of default methods, which already have one.

```java
interface Greeter {
    String name(); // abstract, every implementer must supply this

    default void greet() {
        System.out.println("Hello, " + name() + "!");
    }
}

class Person implements Greeter {
    private String personName;
    Person(String personName) { this.personName = personName; }
    public String name() { return personName; }
}

Person p = new Person("Maya");
p.greet(); // Hello, Maya! -- greet came straight from the interface, unmodified
```

---

## 4. The Diamond Problem: Two Interfaces, Conflicting Default Methods

Trouble starts when a class implements two interfaces that each declare a **default method with the same signature**. The class inherits two different, equally valid implementations of the same method, and Java has no rule for silently picking a winner. Rather than guess, the compiler simply refuses to compile the class at all.

This is the classic **diamond problem**, named for the shape a class diagram makes when two interfaces feed into one implementing class. It has nothing to do with multiple inheritance of state, an interface still cannot hold instance fields, it is purely about two conflicting method bodies.

```java
interface Movable {
    default void move() {
        System.out.println("Movable: sliding across the ground");
    }
}

interface Flyable {
    default void move() {
        System.out.println("Flyable: soaring through the air");
    }
}

class Robot implements Movable, Flyable {
    // Compile error: Robot inherits unrelated defaults for move()
    // from both Movable and Flyable, and Java refuses to guess
    // which one should win.
}
```

![Interface Movable and interface Flyable both declaring a default move method, both feeding into class Robot, which implements both interfaces and hits a compile error from the ambiguous default method](images/default-methods/1784291296427-804059239.png)

*A class implementing two interfaces with conflicting default methods for the same signature is a compile error, not a runtime guess.*

> **A Compile Error, Not a Runtime Surprise**
>
> Java catches an ambiguous default method at compile time, forcing an explicit override before Robot will even build. That is a deliberate design choice: rather than silently picking one interface's version, or worse, picking based on declaration order, the compiler makes the conflict impossible to ignore.

---

## 5. Resolving the Diamond: InterfaceName.super.method()

The fix is always the same shape: override the conflicting method in the implementing class. Inside that override, **InterfaceName.super.methodName()** calls one specific interface's default implementation by name, something no other syntax in Java can do, since a plain super.methodName() only ever reaches a superclass, never an interface.

The override can call one interface's version, call both in sequence, or ignore both entirely and write completely new logic. All three are valid; which one is correct depends entirely on what the class is actually supposed to do.

```java
interface Movable {
    default void move() {
        System.out.println("Movable: sliding across the ground");
    }
}

interface Flyable {
    default void move() {
        System.out.println("Flyable: soaring through the air");
    }
}

class Robot implements Movable, Flyable {
    @Override
    public void move() {
        Movable.super.move();  // explicitly pick Movable's version
        Flyable.super.move();  // then explicitly pick Flyable's version
        System.out.println("Robot: transitioning between both modes");
    }
}

new Robot().move();
// Movable: sliding across the ground
// Flyable: soaring through the air
// Robot: transitioning between both modes
```

![Class Robot overriding the conflicting move method, calling Movable.super.move and Flyable.super.move explicitly in sequence, then adding its own combined custom logic](images/default-methods/1784291297889-679132323.png)

*InterfaceName.super.method picks one specific interface's default implementation by name; the override is free to call one, both, or neither.*

---

## 6. Static Methods on Interfaces: Contrast With Default

An interface can also declare **static methods**, which belong to the interface itself rather than to any implementing instance. A static method is called directly on the interface name, exactly like a static method on a class, and it is never inherited by implementers at all, so it can never trigger a diamond problem no matter how many interfaces a class implements.

```java
interface Comparator<T> {
    int compare(T o1, T o2);

    default Comparator<T> reversed() {
        return (a, b) -> compare(b, a); // default: inherited by instances
    }

    static <T extends Comparable<T>> Comparator<T> naturalOrder() {
        return (a, b) -> a.compareTo(b); // static: called on the interface itself
    }
}

Comparator<Integer> asc = Comparator.naturalOrder(); // called on the interface
Comparator<Integer> desc = asc.reversed();            // called on an instance
```

| Aspect | Default Method | Static Method |
|---|---|---|
| Called via | An instance of the implementing class | The interface name itself |
| Inherited by implementers | Yes, automatically | No, not inherited at all |
| Can trigger the diamond problem | Yes, if two interfaces conflict | No, since it is never inherited |
| Typical use | Adding new behavior to an existing interface, like forEach | Utility or factory methods, like Comparator.naturalOrder |

![A static method like Comparator.naturalOrder called directly on the interface itself, next to a default method like reversed called on an instance](images/default-methods/1784291299342-644088122.png)

*Static interface methods are utility methods on the interface itself; default methods are inherited behavior on every instance.*

> **static Methods Are Not Polymorphic**
>
> Comparator.naturalOrder() cannot be called on an instance, and it is never overridden by an implementing class, since it was never inherited in the first place. Keep it mentally separate from default methods, which are genuinely part of every implementer's inherited behavior and can be overridden freely.

---

## 7. Why This Matters Beyond java.util.function

default methods are not a feature invented for functional interfaces. They are a general mechanism for evolving any interface, functional or not, without breaking its existing implementers, and Collection, List, and Comparator all used that mechanism to grow new abilities in Java 8 without a single existing class needing to change.

The four topics that follow all lean on this exact same mechanism. **Predicate**'s and, or, and negate; **Function**'s andThen and compose; **Consumer**'s andThen, every one of them is a default method sitting alongside that interface's single abstract method, built entirely on top of it, exactly the way Comparator's reversed was built on top of compare in section 6.

![The default method mechanism feeding into Predicate's and, or, and negate, Function's andThen and compose, Consumer's andThen, and Supplier which has no combinators since it takes no input](images/default-methods/1784291300842-890586724.png)

*Every combinator method covered in the next four topics is a default method, built on the exact mechanism this topic just explained.*

---

## 8. Key Takeaways

- **default methods** let an interface add a fully working method that every existing implementer inherits automatically, without forcing a single one of them to change.
- The Java 8 team introduced them specifically to add methods like forEach, stream, and removeIf to Collection and List without breaking the entire ecosystem of code already implementing those interfaces.
- A class that implements two interfaces with conflicting default methods for the same signature hits the **diamond problem**, a compile error forcing an explicit override rather than a silent runtime guess.
- Inside that override, **InterfaceName.super.methodName()** calls one specific interface's default implementation by name, and the override can combine both, pick one, or write entirely new logic.
- **static methods** on interfaces are utility methods called on the interface itself, never inherited by implementers and never involved in the diamond problem, in contrast to default methods.
- Predicate, Function, Consumer, and Supplier, covered next, all rely on default methods for their combinator behavior: and, or, negate, andThen, and compose are every one of them a default method built on top of that interface's single abstract method.
