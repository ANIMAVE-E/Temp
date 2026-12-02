# Pattern Matching

*Java › Advanced Java*

Source: https://algorithmxlr8.io/languages/java/module-25-advanced-java/pattern-matching

Enhanced Switch Expression, back in Module 5, closed with a brief preview: a switch case that tests a value's runtime type and binds a typed variable in the same step. **Pattern matching** is the full feature behind that preview, and it arrived in two stages, pattern matching for instanceof in Java 16, and pattern matching for switch, standardized in Java 21.  
This topic covers both forms, how Sealed Classes from the previous topic combine with switch pattern matching to let the compiler verify exhaustiveness with no default branch at all, and record patterns, which extend the idea to Records as well.

---

## 1. Pattern Matching for instanceof

Before Java 16, a type check with instanceof only ever produced a boolean. Actually using the value at its narrower type still required a completely separate, redundant **cast** immediately afterward, repeating the exact same type the instanceof check had just already confirmed.

```java
Object obj = "hello";

if (obj instanceof String) {
    String s = (String) obj;
    System.out.println(s.length());
}
```

![A classic instanceof check only produces true or false, so the value still has to be cast to String separately before it can be used as a String](images/pattern-matching/1784373389269-606492682.png)

*The cast on the second line repeats information the instanceof check on the first line already established.*

Java 16 let the instanceof check itself declare a **pattern variable** directly. If the check succeeds, that variable is already bound to the value, cast to the narrower type, with no separate cast statement needed at all.

```java
Object obj = "hello";

if (obj instanceof String s) {
    System.out.println(s.length());
}
```

![With pattern matching, obj instanceof String s both checks the type and binds s in one step, s is immediately usable as a String inside the true branch with no cast written anywhere](images/pattern-matching/1784373391496-914878087.png)

*This eliminates an entire category of copy paste bugs where the cast type accidentally does not match the instanceof type.*

> **The pattern variable's scope follows normal flow**
>
> s is only definitely usable where the compiler can prove obj was actually a String, inside the if branch here. Java's flow scoping also allows it after an early return, for instance if a false result returns immediately, s remains in scope for the rest of the enclosing block.

---

## 2. Pattern Matching for switch

Enhanced Switch Expression previewed exactly this: a case label naming a type and a variable, case Integer i, tests the switch value's runtime type and binds i in one step, extending the same idea from instanceof to an entire switch. This was standardized in **Java 21**.

```java
static String describe(Object obj) {
    return switch (obj) {
        case Integer i -> "An integer worth " + i;
        case String s  -> "A string of length " + s.length();
        case null      -> "It was null";
        default        -> "Something else";
    };
}
```

![A switch expression over an Object tests each case label against the value’s runtime type in order, binding a typed variable for use directly in that branch’s expression](images/pattern-matching/1784373393447-300372987.png)

*This replaces what used to require a chain of separate instanceof checks and casts, one per possible type.*

Pattern matching in switch can also carry a **guard**, written with the **when** keyword, adding an extra boolean condition a case must also satisfy beyond just matching the type. A guarded case only matches if both the type pattern and the when condition hold.

```java
static String categorize(Object obj) {
    return switch (obj) {
        case Integer i when i > 0 -> "positive integer";
        case Integer i            -> "zero or negative integer";
        case String s             -> "a string";
        default                   -> "something else";
    };
}
```

![case Integer i when i greater than 0 only matches positive integers, while a plain case Integer i without a guard catches every other integer, including zero and negative values](images/pattern-matching/1784373395930-957582036.png)

*Guards let a single type pattern split further into meaningfully different branches without nesting an if inside the case.*

> **case null is legal directly in switch now**
>
> Classic switch always threw a NullPointerException immediately if the switch value was null. Pattern matching switch allows an explicit case null branch to handle that case directly, instead of forcing a separate null check before the switch even runs.

---

## 3. Sealed Classes Plus Switch: Compiler-Verified Exhaustiveness

Sealed Classes, the previous topic, gave the compiler complete, closed knowledge of every class permitted to implement a type. Combined with pattern matching switch, this is what lets the compiler verify a switch is genuinely **exhaustive**, covering every possibility, with no default branch required at all.

```java
public sealed interface Shape permits Circle, Square, Triangle {
}

public record Circle(double radius) implements Shape { }
public record Square(double side) implements Shape { }
public record Triangle(double base, double height) implements Shape { }

static double area(Shape shape) {
    return switch (shape) {
        case Circle c   -> Math.PI * c.radius() * c.radius();
        case Square s    -> s.side() * s.side();
        case Triangle t  -> 0.5 * t.base() * t.height();
    };
}
```

![Because Shape is sealed and permits only Circle, Square, and Triangle, a switch covering exactly those three record patterns is already exhaustive to the compiler, no default case is needed anywhere](images/pattern-matching/1784373398403-904309317.png)

*If a fourth Shape implementation were ever added to permits, this exact switch would immediately fail to compile until a matching case for it was added.*

This is the direct payoff of sealing Shape in the previous topic. An open, non-sealed interface could never give the compiler this guarantee, there would always be some theoretical fourth implementation the compiler could not rule out, forcing a default branch, or worse, no compiler check at all and a runtime surprise when an unhandled type showed up.

> **A missing case is a compile error, not a bug waiting to happen**
>
> Add a fourth record, say Rectangle, to Shape's permits clause, and the area switch above stops compiling immediately with an error naming exactly the missing case. This is exhaustiveness checking doing real work, turning a maintenance mistake into an immediate build failure instead of a silent runtime gap.

---

## 4. Record Patterns: Deconstruction in One Step

Java 21 also introduced **record patterns**, extending pattern matching to reach directly into a record's components, rather than only checking its type. A case can write the record's header shape directly, case Circle(double radius), binding radius straight from the matched Circle without a single call to the accessor.

```java
static double area(Shape shape) {
    return switch (shape) {
        case Circle(double radius)             -> Math.PI * radius * radius;
        case Square(double side)                -> side * side;
        case Triangle(double base, double height) -> 0.5 * base * height;
    };
}
```

![A plain type pattern case Circle c still requires calling c.radius() to read the value, while a record pattern case Circle(double radius) binds radius directly as part of the match itself](images/pattern-matching/1784373399985-583815280.png)

*This is the same area method as before, made slightly more direct since the components are bound by the pattern instead of read through accessor calls afterward.*

> **Records make this possible, sealing makes it exhaustive**
>
> Record patterns work here specifically because Circle, Square, and Triangle are records, covered in the previous module topic, with known components a pattern can deconstruct. Exhaustiveness works here specifically because Shape is sealed. Neither piece alone would give the full picture this switch relies on.

---

## 5. Key Takeaways

- Pattern matching for **instanceof**, Java 16, binds a typed variable directly in the instanceof check itself, removing the redundant cast that used to follow every successful check.
- Pattern matching for **switch**, standardized in Java 21, extends this to case labels, each testing a type and binding a variable, optionally narrowed further with a **when** guard.
- Pattern matching switch also supports an explicit **case null** branch, instead of the classic switch behavior of always throwing on a null value before any case runs.
- Combining a **sealed** type with a switch covering every permitted subclass lets the compiler verify the switch is **exhaustive**, with no default branch needed at all.
- **Record patterns** deconstruct a record's components directly inside a case label, binding them without any separate accessor calls in the branch body.
- These three features, records, sealed classes, and pattern matching, work best together, a sealed hierarchy of records is exactly the shape a compiler-verified exhaustive switch is designed for.
