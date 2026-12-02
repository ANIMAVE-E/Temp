# Records

*Java › Advanced Java*

Source: https://algorithmxlr8.io/languages/java/module-25-advanced-java/records

Every class written so far in this course that simply holds a few values, a point, a coordinate, a range, a money amount, followed the same tedious routine: a private field per value, a constructor to set them, a getter per field, and hand written equals, hashCode, and toString so the object compares and prints sensibly. Getting all of that right, and keeping it right as fields change, is exactly the kind of repetitive work computers should be doing instead of humans.  
Java 16 standardized **records**, a special kind of class built specifically for this pattern. This topic covers the boilerplate problem records solve, record syntax, what the compiler generates automatically, compact constructors for validation, and why records come implicitly final and immutable.

---

## 1. The Boilerplate Problem

Consider a plain **Point** class holding an x and a y coordinate. To behave like a proper value, one that two different instances with the same coordinates compare as equal, prints something readable, and works correctly as a HashMap key, it needs a constructor, two getters, and carefully written equals, hashCode, and toString methods.

```java
public class Point {
    private final int x;
    private final int y;

    public Point(int x, int y) {
        this.x = x;
        this.y = y;
    }

    public int getX() { return x; }
    public int getY() { return y; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Point)) return false;
        Point p = (Point) o;
        return x == p.x && y == p.y;
    }

    @Override
    public int hashCode() {
        return Objects.hash(x, y);
    }

    @Override
    public String toString() {
        return "Point[x=" + x + ", y=" + y + "]";
    }
}
```

![A Point class needs a constructor, getters, equals and hashCode, and toString, all hand written for what is really just two integers](images/records/1784373210385-965387933.png)

*None of this logic is interesting, it is the exact same shape every time, yet it still has to be written and maintained by hand.*

> **The real cost is maintenance, not typing**
>
> Writing this once is not the main pain point, an IDE can generate most of it. The real cost shows up later: add a third field to Point, and every one of these methods has to be updated by hand, and it is easy to update the constructor and getters while forgetting to update equals or hashCode to match.

---

## 2. Declaring a Record

A **record** collapses that entire class down to a single declaration: the keyword **record**, a name, and a list of components in parentheses, called the **record header**. Each component is essentially a field, declared with its type and name, exactly like a compact constructor parameter list.

```java
public record Point(int x, int y) {
}
```

That single line is a complete, fully functional replacement for the entire Point class shown above. It compiles to a real class, records are not a new kind of language construct at the bytecode level, they are an ordinary class the compiler happens to generate almost all of the content for.

![A hand written class of roughly forty lines and a one line record declaration produce the exact same observable behavior](images/records/1784373212242-787610717.png)

*The record is not a shortcut with reduced functionality, it is the same functionality with the repetitive parts generated instead of typed.*

---

## 3. What the Compiler Generates

From that one header, the compiler generates a **canonical constructor** that assigns every component, a public **accessor method** per component, named after the component itself rather than prefixed with get, so x() and y() rather than getX() and getY(), and correct **equals**, **hashCode**, and **toString** implementations based on every component.

```java
Point p1 = new Point(3, 4);
Point p2 = new Point(3, 4);

System.out.println(p1.x());        // 3
System.out.println(p1.y());        // 4
System.out.println(p1);             // Point[x=3, y=4]
System.out.println(p1.equals(p2));  // true
System.out.println(p1.hashCode() == p2.hashCode()); // true
```

![One record header generates the canonical constructor, an accessor per component, equals and hashCode, and toString, all consistent with each other by construction](images/records/1784373213794-840444078.png)

*Every generated member is derived from the same component list, so they can never drift out of sync with each other the way hand written versions sometimes do.*

| Class member | Hand written class | Record |
|---|---|---|
| Fields | Declared explicitly, one per line | Derived from the header |
| Constructor | Written by hand | Generated automatically |
| Getters | getX, getY, written by hand | x(), y(), generated automatically |
| equals and hashCode | Written by hand, easy to miss a field | Generated, always covers every component |
| toString | Written by hand | Generated, readable default format |

> **Accessors have no get prefix**
>
> A common early mistake is calling p1.getX() on a record. The generated accessor is named x(), matching the component name exactly, not getX(). This is a deliberate departure from the JavaBean getter convention.

---

## 4. Compact Constructors for Validation

Not every value combination should be allowed. A Range record with a min and a max should probably reject a min greater than a max. Records support a **compact constructor**, written without repeating the parameter list, that runs validation or normalization logic before the fields are assigned automatically.

```java
public record Range(int min, int max) {
    public Range {
        if (min > max) {
            throw new IllegalArgumentException("min cannot exceed max");
        }
    }
}
```

Inside a compact constructor, the parameters min and max refer to the incoming constructor arguments, not yet assigned fields. There is no explicit this.min = min line, the compiler still performs that assignment automatically immediately after the compact constructor body finishes. This makes a compact constructor an ideal place to validate or even reassign a parameter before it becomes a field, but not a place to read the fields, since they do not exist yet.

![Constructing a Range with an invalid min and max runs the compact constructor first, which throws before any field is ever assigned](images/records/1784373215408-220765370.png)

*A compact constructor is checked on every single construction path, there is no way to bypass it and reach an invalid Range.*

```java
public record Range(int min, int max) {
    public Range {
        if (min > max) {
            throw new IllegalArgumentException("min cannot exceed max");
        }
    }

    public int length() {
        return max - min;
    }
}

Range r = new Range(10, 5); // throws IllegalArgumentException
```

> **Records can still have methods and static members**
>
> A record is not limited to its generated members. Ordinary instance methods, like length() above, static fields, and static factory methods can all be added inside the record body exactly as in a normal class.

---

## 5. Records Are Implicitly Final and Immutable

A record is **implicitly final**, it cannot be extended by another class, and every component is treated as an **implicitly final field**, there is no way to reassign x or y after a Point is constructed. There is deliberately no way to declare a record non-final or to add a mutable field on top of the component list.

![Every record is implicitly a final class with implicitly final fields, so it can never be extended and its components can never be reassigned after construction](images/records/1784373216971-256310186.png)

*Immutability and the inability to extend a record are not configurable choices, they are guarantees the language makes about every record.*

This is a deliberate trade off, not a limitation to work around. A record is meant for exactly one job, holding a fixed, immutable bundle of values, and giving up that guarantee would give up the entire reason records exist. If a type genuinely needs mutable state or an inheritance hierarchy, a record is the wrong tool, an ordinary class remains the right choice for that.

> **Records can implement interfaces**
>
> While a record cannot extend another class, it can implement one or more interfaces, exactly like a normal class. This is how records commonly participate in a sealed interface hierarchy, a pattern covered in the next topic.

---

## 6. A Real Example: An Immutable Money Value Object

A Money record modeling a currency amount is a natural fit for everything covered so far: a compact constructor rejecting a negative amount, a derived method for formatting, and equals and hashCode that just work correctly out of the box, which matters immediately if Money is ever used as a HashMap key or stored in a HashSet.

```java
public record Money(long cents, String currency) {
    public Money {
        if (cents < 0) {
            throw new IllegalArgumentException("amount cannot be negative");
        }
        if (currency == null || currency.isBlank()) {
            throw new IllegalArgumentException("currency is required");
        }
    }

    public Money add(Money other) {
        if (!currency.equals(other.currency)) {
            throw new IllegalArgumentException("currency mismatch");
        }
        return new Money(cents + other.cents, currency);
    }

    public String formatted() {
        return String.format("%.2f %s", cents / 100.0, currency);
    }
}

Money price = new Money(1999, "USD");
Money tax = new Money(160, "USD");
Money total = price.add(tax);
System.out.println(total.formatted()); // 21.59 USD
System.out.println(new Money(500, "USD").equals(new Money(500, "USD"))); // true
```

![Two separately constructed Money instances with the same cents and currency compare as equal automatically, because equals was generated from those exact components](images/records/1784373218491-903005197.png)

*This correctness comes for free the moment cents and currency are declared as the record header, no equals method was written by hand at all.*

> **add returns a new Money instead of mutating**
>
> Because Money is immutable, add cannot update an existing instance, it constructs and returns a brand new one. This pattern, an operation that produces a new immutable value instead of mutating in place, is exactly how records are meant to be used.

---

## 7. Key Takeaways

- A **record** replaces the repetitive boilerplate of a constructor, getters, equals, hashCode, and toString for a simple data holding class with a single header declaration.
- record Point(int x, int y) generates a canonical constructor, an accessor per component named x() and y(), and correct equals, hashCode, and toString, all derived consistently from the same component list.
- A **compact constructor**, written without repeating the parameter list, runs validation or normalization logic before the components are assigned automatically as fields.
- Every record is **implicitly final** and every component is an **implicitly final field**, a record can never be extended and its state can never change after construction.
- Records can still declare additional methods, static members, and can implement interfaces, they are only restricted from extending another class or introducing mutable fields.
- Records are the right tool for a fixed, immutable bundle of values, like Point, Range, or Money, not for types that genuinely need mutable state or an inheritance hierarchy.
