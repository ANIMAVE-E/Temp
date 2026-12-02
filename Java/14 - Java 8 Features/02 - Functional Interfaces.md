# Functional Interfaces

*Java › Java 8 Features*

Source: https://algorithmxlr8.io/languages/java/module-14-java-8-features/functional-interfaces

The previous topic showed that a lambda's compiled type is decided entirely by its **target type**, whatever interface the surrounding context expects it to become. This topic answers the question that raises directly: which interfaces are actually allowed to be a target type at all?

The answer is a **functional interface**: an interface with exactly one abstract method. That single rule is the entire mechanism that lets a language without first-class functions, historically, Java only ever had objects and primitives, give a lambda a legal, checkable type. This topic covers what qualifies, the @FunctionalInterface annotation that lets the compiler enforce it, writing a custom one, and the built-in library of them the JDK already ships.

---

## 1. What Makes an Interface Functional: The Single Abstract Method Rule

An interface qualifies as **functional** if it declares exactly one abstract method, often called its **Single Abstract Method**, or SAM. Runnable declares exactly one, run. Comparator declares exactly one, compare. Both already appeared as lambda target types in the previous topic, and both qualify for precisely this reason.

An interface can still declare any number of **default methods**, methods with a body, and any number of **static methods** without losing its functional status, since neither kind is abstract. Only the count of abstract methods matters. Section 5 covers exactly how default and static methods coexist with the single abstract method rule.

```java
public interface Runnable {
    void run(); // the single abstract method
}

public interface Comparator<T> {
    int compare(T o1, T o2); // the single abstract method
    // Comparator also ships several default methods, covered in section 5,
    // none of which count against this rule
}
```

![An interface with exactly one abstract method alongside any number of default and static methods, qualifying as a Functional Interface](images/functional-interfaces/1784290244902-192790326.png)

*Only the abstract method count decides whether an interface is functional; default and static methods do not count toward it.*

---

## 2. The @FunctionalInterface Annotation

@FunctionalInterface is an annotation placed directly above an interface declaration that tells the compiler to actively check the single abstract method rule at that exact declaration. If the interface ends up with zero or more than one abstract method, the code fails to compile right there, at the interface itself, with a clear error naming the problem.

The annotation is not what makes an interface usable as a lambda target, an interface with exactly one abstract method already qualifies without it. What the annotation adds is **early, precise failure**: without it, adding a second abstract method by accident would only surface as a confusing error much later, at whatever distant line first tries to assign a lambda to that interface.

```java
@FunctionalInterface
public interface Calculator {
    int calculate(int a, int b);
}

Calculator adder = (a, b) -> a + b; // compiles fine, exactly one abstract method

@FunctionalInterface
public interface BrokenCalculator {
    int calculate(int a, int b);
    int calculateTwice(int a, int b); // second abstract method
    // does not compile: BrokenCalculator is not a functional interface
}
```

![An interface marked with the FunctionalInterface annotation, where the compiler counts its abstract methods and either compiles cleanly with exactly one, or reports a compile error at the declaration with two or more](images/functional-interfaces/1784290246826-355059965.png)

*The annotation moves the failure to the interface's own declaration instead of a distant, unrelated line that happens to assign it a lambda.*

> **Always Add It on Purpose-Built Interfaces**
>
> Any interface written specifically to be a lambda target should carry @FunctionalInterface. It costs nothing when the interface is already correct, and it turns an easy mistake, accidentally adding a second abstract method during a later edit, into an immediate, obvious compile error instead of a mystery somewhere else in the codebase.

---

## 3. Writing a Custom Functional Interface

Nothing about a functional interface requires it to come from the JDK. Any interface satisfying the single abstract method rule works, including one written for a specific need in application code. Validator below declares one abstract method, isValid, taking a value of type T and returning a boolean.

Once declared, Validator<String> can be implemented by any lambda whose parameter list and return type line up with isValid's signature, exactly the same target-typing mechanism Runnable and Comparator used in the previous topic.

```java
@FunctionalInterface
public interface Validator<T> {
    boolean isValid(T value);
}

Validator<String> notEmpty = value -> value != null && !value.isEmpty();

System.out.println(notEmpty.isValid("hello")); // true
System.out.println(notEmpty.isValid(""));      // false
System.out.println(notEmpty.isValid(null));    // false
```

![A Validator interface with one abstract method isValid, given a lambda body, then called through the Validator reference exactly like any ordinary method](images/functional-interfaces/1784290248319-377518659.png)

*A custom interface becomes a usable lambda target the moment it satisfies the single abstract method rule, no different from a JDK interface.*

> **Generic Functional Interfaces Are Reusable**
>
> Validator<T> is generic, so the same interface serves any type: Validator<String> above, but equally Validator<Integer> or Validator<Person> elsewhere, each with its own lambda supplying isValid, without writing the interface itself more than once.

---

## 4. The java.util.function Toolkit

Writing a custom functional interface is useful, but the JDK already ships a broad library of general-purpose ones in java.util.function, covering the shapes most code actually needs: transforming a value, testing a condition, consuming a value, or producing one. Reaching for one of these first avoids declaring a new interface for a shape the JDK already provides.

```java
Function<String, Integer> length = s -> s.length();
System.out.println(length.apply("hello")); // 5

Predicate<String> isLong = s -> s.length() > 5;
System.out.println(isLong.test("hello"));       // false
System.out.println(isLong.test("hello world")); // true

Consumer<String> printer = s -> System.out.println("Value: " + s);
printer.accept("test"); // Value: test

Supplier<Double> randomValue = () -> Math.random();
System.out.println(randomValue.get()); // a value between 0.0 and 1.0
```

| Interface | Abstract Method | Shape |
|---|---|---|
| Function<T, R> | R apply(T t) | Takes a T, returns an R |
| Predicate<T> | boolean test(T t) | Takes a T, returns a boolean |
| Consumer<T> | void accept(T t) | Takes a T, returns nothing |
| Supplier<T> | T get() | Takes nothing, returns a T |
| BiFunction<T, U, R> | R apply(T t, U u) | Takes a T and a U, returns an R |

![The java.util.function family showing Function taking T and returning R, Predicate taking T and returning boolean, Consumer taking T and returning nothing, and Supplier taking nothing and returning T](images/functional-interfaces/1784290249830-982919306.png)

*Four shapes cover most everyday needs: transform a value, test a value, consume a value, or produce a value from nothing.*

> **Prefer the JDK Interface When One Fits**
>
> Validator<T> from section 3 is nearly identical in shape to Predicate<T>, both take one T and return a boolean. In real code, Predicate<T> would usually be the better choice for exactly that shape, since it needs no new interface declaration at all and every other developer already recognizes it. A custom interface earns its place when it needs a name specific to the domain, like isValid rather than test, or a shape java.util.function does not already cover.

---

## 5. Default and Static Methods Do Not Count Against the Rule

Since Java 8, an interface can declare **default methods**, which carry their own method body and a default implementation used automatically by any implementer that does not override them, and **static methods**, which belong to the interface itself rather than to any implementing instance. Neither kind is abstract, so neither counts toward the single abstract method rule, no matter how many of them an interface declares.

Comparator is the clearest real example already in this course: alongside its one abstract method, compare, it ships default methods like reversed, which builds a new Comparator that flips the ordering, entirely in terms of the abstract compare it is given. Comparator remains a functional interface throughout, since reversed carries its own body and was never abstract to begin with.

```java
public interface Comparator<T> {
    int compare(T o1, T o2); // the single abstract method

    default Comparator<T> reversed() {
        return (a, b) -> compare(b, a); // built entirely on top of compare
    }
    // Comparator also ships thenComparing and other default methods, plus
    // static ones like naturalOrder, none of which are abstract
}

Comparator<String> byLength = (a, b) -> Integer.compare(a.length(), b.length());
Comparator<String> byLengthDescending = byLength.reversed(); // a default method call

List<String> words = new ArrayList<>(List.of("pear", "fig", "apple", "kiwi"));
words.sort(byLengthDescending);
System.out.println(words); // [apple, pear, kiwi, fig]
```

![The Comparator interface with compare as its one abstract method, alongside default methods reversed and thenComparing that each carry a body, where only compare counts toward the single abstract method rule](images/functional-interfaces/1784290251365-912637287.png)

*reversed and thenComparing are built on top of the one abstract method, compare, and never threaten Comparator's status as a functional interface.*

---

## 6. Why This Mechanism Exists

Java has never had a way to pass a bare function around as a value the way some other languages do; every value in Java is either a primitive or an object, with no third category for standalone behavior. Before Java 8, that meant the only way to hand a piece of behavior to another method was to wrap it inside an object implementing some interface, which is exactly why anonymous inner classes existed in the first place.

A functional interface is what lets a lambda slot into that same object-based type system without inventing a new kind of value. Because the interface guarantees exactly one abstract method, the compiler can treat a lambda as shorthand for an instance implementing that one method, giving the lambda a legal, fully checkable type wherever that interface is expected, exactly the target typing the previous topic introduced.

> **No Visible Anonymous Class File**
>
> An old-style anonymous inner class compiles to its own separate .class file. A lambda does not, the compiler instead links it at runtime through a mechanism called invokedynamic, without generating a named class file for every single lambda in a program. The syntax looks similar in what it achieves, but lambdas are handled quite differently under the hood.

---

## 7. Key Takeaways

- A **functional interface** is an interface with exactly one abstract method, its Single Abstract Method, or SAM, which is the only thing that makes it usable as a lambda's target type.
- **@FunctionalInterface** asks the compiler to verify that rule at the interface's own declaration, turning an accidental second abstract method into an immediate, clear error there instead of a confusing one at some distant lambda assignment.
- Any interface satisfying the single abstract method rule works, including a custom one written for a specific need, like Validator<T> with its own isValid method.
- **java.util.function** already ships general-purpose functional interfaces, Function, Predicate, Consumer, Supplier, and more, covering most shapes before a custom interface is needed at all.
- **Default methods** and **static methods** never count toward the single abstract method rule, which is how Comparator keeps its many default methods, like reversed, while still qualifying as functional.
- Functional interfaces exist because Java has no standalone function values, only objects; they are the mechanism that lets a lambda become a legally typed object wherever the language's object-based type system expects one. The next topic, Method References, covers a shorthand for lambdas that just call an existing method.
