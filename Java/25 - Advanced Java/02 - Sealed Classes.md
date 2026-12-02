# Sealed Classes

*Java › Advanced Java*

Source: https://algorithmxlr8.io/languages/java/module-25-advanced-java/sealed-classes

Records, covered in the previous topic, close off one kind of uncontrolled flexibility, a data holder can no longer be silently subclassed or mutated. Java 17 standardized a second, related tool for closing off flexibility deliberately: **sealed classes**, which let a class or interface state exactly which other classes are allowed to extend or implement it, and nothing else.  
This topic covers the problem sealed classes solve, the sealed, permits, and non-sealed keywords, a real Shape hierarchy example, and why sealing a hierarchy is what makes the exhaustive switch pattern matching in the next topic possible.

---

## 1. The Problem: Anyone Can Extend Your Type

An ordinary public interface or non-final class can be implemented or extended by **any class, in any package, written by anyone**, including code the original author never anticipated and has no control over. For many interfaces this openness is exactly the point, Comparable and Runnable are deliberately meant to be implemented broadly.

Sometimes, though, a type models a genuinely **fixed, known set** of possibilities. A Shape in a geometry library might only ever mean a Circle, a Square, or a Triangle, there is no fourth kind of shape the library's author intended to support. An ordinary interface has no way to express that closed intent, any class anywhere is technically free to implement Shape, whether or not that makes sense for the library.

![An ordinary public interface can be implemented by Circle and Square as intended, but also by any other class in any package, since nothing restricts who may implement it](images/sealed-classes/1784373304143-93042540.png)

*The interface itself cannot express that only a fixed, known set of shapes was ever intended.*

> **This is not the same problem final solves**
>
> Marking Shape final would not even be legal for an interface meant to be implemented at all, and marking a concrete class final removes extension entirely rather than restricting it to a chosen set. The gap is a middle ground: allow extension, but only by specific, named classes.

---

## 2. sealed, permits, and non-sealed

A class or interface declared with the **sealed** modifier must also declare a **permits** clause naming exactly which classes are allowed to extend or implement it. Any class not named in that list simply fails to compile if it tries to extend or implement the sealed type.

```java
public sealed interface Shape permits Circle, Square, Triangle {
    double area();
}
```

Every class named in permits must itself declare how open it is going forward, using one of three modifiers: **final**, closing that branch completely with zero further subclasses, **sealed**, restricting further extension to its own, separately named permits list, or **non-sealed**, deliberately reopening that one branch back to unrestricted extension by anyone.

![final allows zero subclasses at all, an ordinary open class allows unlimited unknown subclasses, and sealed sits precisely between the two, allowing exactly the subclasses it names](images/sealed-classes/1784373306194-98722954.png)

*This middle ground, more permissive than final but far more controlled than an open class, is the entire reason sealed classes exist.*

| Modifier on permitted subclass | What it means for further extension |
|---|---|
| final | No further subclasses allowed at all, this branch is closed |
| sealed | Further extension allowed, but only to that class’s own permits list |
| non-sealed | This one branch is deliberately reopened to unlimited, unknown subclasses |

![A class permitted by a sealed type must itself be declared final, sealed, or non-sealed, there is no fourth option and no way to leave it unspecified](images/sealed-classes/1784373309329-25118998.png)

*The compiler enforces that every permitted subclass makes this choice explicitly, nothing is left ambiguous.*

> **Same package or same module, by default**
>
> Permitted subclasses must normally live in the same module as the sealed type, or, for code with no module declaration, the same package. This keeps the entire closed hierarchy visibly grouped together rather than scattered arbitrarily across a codebase.

---

## 3. A Real Example: A Sealed Shape Hierarchy

Bringing this together, a Shape interface permits exactly Circle, Square, and Triangle. Circle and Square are naturally modeled as records, tying directly back to the previous topic, immutable data holders with no further extension needed, so both are implicitly fine to leave as records, which are always implicitly final. Triangle is written as an explicit final class here to show the modifier plainly.

```java
public sealed interface Shape permits Circle, Square, Triangle {
    double area();
}

public record Circle(double radius) implements Shape {
    public double area() {
        return Math.PI * radius * radius;
    }
}

public record Square(double side) implements Shape {
    public double area() {
        return side * side;
    }
}

public final class Triangle implements Shape {
    private final double base;
    private final double height;

    public Triangle(double base, double height) {
        this.base = base;
        this.height = height;
    }

    public double area() {
        return 0.5 * base * height;
    }
}
```

![The sealed Shape interface permits exactly three types, Circle and Square as records and Triangle as an explicit final class, and no other class can ever implement Shape](images/sealed-classes/1784373311130-685529691.png)

*Anyone reading this hierarchy knows, with certainty, every possible kind of Shape that exists in this codebase, just from the permits clause.*

> **Records implementing a sealed interface are common**
>
> A record is always implicitly final, so it automatically satisfies the requirement that every permitted subclass declare final, sealed, or non-sealed. Pairing records for the concrete cases with a sealed interface for the shared contract is one of the most common patterns in modern Java code.

---

## 4. Why This Is More Control Than Just Removing final

A tempting shortcut might be to just leave Shape as a plain, non-final, non-sealed interface and trust developers not to implement it carelessly. That relies entirely on discipline and documentation, nothing in the language actually stops an unrelated class from implementing Shape in a way that breaks assumptions the original three implementations relied on.

Sealing Shape turns that expectation into something the **compiler enforces**. A fourth class attempting implements Shape simply fails to compile with a clear error, unless it is added to the permits clause by someone who can also see, and update, every place that already assumes exactly Circle, Square, and Triangle exist.

> **A real world payoff: safer refactoring**
>
> Sealing a hierarchy means anyone who adds a genuinely new Shape implementation is forced to touch the permits clause, which is exactly where a reviewer, or the compiler itself in the next topic's switch expressions, will notice and flag every place that still needs to handle the new case.

---

## 5. Sealed Classes and Exhaustive Pattern Matching

Because a sealed type's full set of permitted subclasses is known completely at compile time, the compiler can reason about a switch over that type in a way it never could for an ordinary open interface. If every permitted subclass is explicitly handled in a switch, there genuinely are no other possible cases left to worry about.

![Because Shape is sealed, the compiler already knows its only possible subtypes are Circle, Square, and Triangle, so a switch that covers all three needs no default branch at all](images/sealed-classes/1784373313010-497049908.png)

*This exhaustiveness checking, covered in full in the next topic, is only possible because Shape is sealed. An open interface could never give the compiler this guarantee.*

Pattern Matching, the next topic in this module, builds directly on this. A switch expression over a sealed Shape, with a case for each permitted subclass, is checked by the compiler to be **exhaustive**, if a new Shape implementation is ever added to permits, every switch missing a case for it fails to compile immediately, rather than silently falling through to an unhandled default at runtime.

---

## 6. Key Takeaways

- A **sealed** class or interface names, in a required **permits** clause, exactly which classes are allowed to extend or implement it, nothing else can.
- Sealing sits between final, which allows zero subclasses, and an ordinary open type, which allows unlimited unknown subclasses, giving a controlled, closed but not completely fixed hierarchy.
- Every permitted subclass must itself declare **final**, closing that branch, **sealed**, restricting it further with its own permits list, or **non-sealed**, deliberately reopening it.
- Records pair naturally with sealed interfaces, since a record is always implicitly final and therefore automatically satisfies what a permitted subclass must declare.
- Sealing a hierarchy turns an assumption, only these classes exist, into something the compiler actually enforces, rather than something developers just have to remember.
- Because a sealed type's full set of subclasses is known at compile time, it enables the compiler to verify a switch handling every case is truly **exhaustive**, the subject of the next topic.
