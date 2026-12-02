# Custom Annotations

*Java › Annotations*

Source: https://algorithmxlr8.io/languages/java/module-19-annotations/custom-annotations

Built-in Annotations covered four annotations java.lang ships already built, and closed on a pointed question: javac was specifically written to understand @Override, @Deprecated, @SuppressWarnings, and @FunctionalInterface, so what happens when a developer defines a brand new annotation the compiler has never heard of?

This topic answers that by building one from scratch, an **@Author** annotation meant to record who wrote a class and when, following it from its bare declaration all the way to an honest answer about what it actually accomplishes the moment it is declared and applied, on its own, before anything else gets involved.

---

## 1. The @interface Syntax

A new annotation type is declared with the **@interface** keyword, in place of class or interface, followed by a name and a body. The version below is a complete, valid annotation already, and it can already be attached to code.

```java
public @interface Author {
}
```

```java
@Author
public class PayrollService {
}
```

Under the hood, this @interface declaration compiles into a genuine interface that implicitly extends java.lang.annotation.Annotation.  
The JDK does not allow a developer to write an extends clause on an annotation type at all, that supertype is added automatically and cannot be replaced with a different one.

![Author declared with the at-interface syntax compiles into an interface implicitly extending java.lang.annotation.Annotation](images/custom-annotations/1784365920440-386594612.png)

*An annotation type is a special kind of interface, not a brand new language construct hiding underneath the compiler.*

---

## 2. Annotation Elements, Methods With No Body

An empty annotation like the one above can only ever mean present or absent, it cannot carry any actual data.  
To attach information, an annotation type declares **elements**, written exactly like a method signature with no body and no parameters, immediately followed by a semicolon.

```java
public @interface Author {
    String name();
}
```

```java
@Author(name = "Ada Lovelace")
public class Analyzer {
}
```

name looks like an abstract method, but it is called an **element**, and it behaves like a required, typed attribute rather than a method anyone ever calls directly.  
Whatever a caller writes inside the parentheses becomes the value that element holds for that specific usage of the annotation.

| Element Rule | What It Means |
|---|---|
| No parameters | An element is written name(); never name(String x); |
| No throws clause | An element cannot declare that it throws a checked exception |
| Restricted return type | Only primitives, String, Class, enum types, other annotation types, or arrays of those |
| Every usage must supply a value | Unless the element declares a default, covered next |

![Author declares a name element that behaves as a required attribute, supplied with a real value at the point of use](images/custom-annotations/1784365922298-532186762.png)

*The element is a slot to fill in, not a method that ever gets invoked directly.*

---

## 3. Default Values for Elements

Every usage of @Author so far has had to supply name explicitly, since the element has no default.  
Adding **default** to an element's declaration makes it optional, callers may omit it entirely and get the default value instead.

```java
public @interface Author {
    String name();
    String date() default "unspecified";
}
```

```java
@Author(name = "Ada Lovelace")
public class Analyzer {
    // date quietly becomes "unspecified", never supplied
}

@Author(name = "Grace Hopper", date = "2024-01-15")
public class PayrollService {
    // both elements supplied explicitly
}
```

Analyzer's date element quietly takes the value unspecified since it was never supplied, no error occurs.  
Leaving out name instead, an element with no default, is a compile error: annotation @Author is missing a value for the element name.

> **Required Elements Fail Loudly, Optional Ones Fail Quietly**
>
> An element with no default value must be supplied at every single usage of the annotation, or the code fails to compile. An element with a default silently takes that default whenever a usage leaves it out, which is exactly why picking sensible defaults for optional elements matters, a forgotten one is never flagged the way a forgotten required element is.

---

## 4. A Real Example, Building the @Author Annotation

Combining what the last two sections covered gives the two element @Author annotation this module keeps building on: name required, date optional.

```java
public @interface Author {
    String name();
    String date() default "unspecified";
}

@Author(name = "Grace Hopper", date = "2024-01-15")
public class PayrollService {
    // payroll calculation logic lives here
}
```

![Author with name Grace Hopper and date 2024-01-15 attached to the PayrollService class](images/custom-annotations/1784365923864-235371213.png)

*This exact annotated class carries through the rest of this module, unchanged, while what surrounds it keeps evolving.*

---

## 5. What This Annotation Actually Does Right Now, Nothing

PayrollService compiles cleanly, @Author sits attached to it exactly as written, and yet running the program produces nothing different at all: no line prints, no check runs, nothing about PayrollService's behavior has changed in any way.

This is the exact opposite of Built-in Annotations' four examples, and the difference is entirely about who is doing the reading.  
@Override, @Deprecated, and @FunctionalInterface all work because javac itself was written with explicit knowledge of what each one means, actively looking for them during every single compilation. Nothing anywhere, not javac, not the JVM, has ever been taught to look for @Author, so declaring and applying it, by itself, is exactly as inert as writing a code comment.

![PayrollService carries the Author annotation with real values, but the program runs with no difference at all since nothing reads it](images/custom-annotations/1784365925434-956045777.png)

*An annotation nobody reads is metadata sitting quietly in the class file and nowhere else.*

> **An Annotation Alone Is Not Automatically Wired to Anything**
>
> Declaring @interface Author and attaching @Author(name = ...) to a class is entirely valid, compiles fine, and by itself accomplishes nothing beyond sitting there. Something else, code written specifically to look for it, has to exist before an annotation like this does anything at all.

---

## 6. Two Ways an Annotation Actually Gets Acted On

Two different things need to be true before @Author stops being inert.  
First, the annotation needs to declare that it should even survive long enough to still be visible after compilation finishes, right now it carries no such declaration at all. Second, something needs to actually go looking for it once it does survive.

Meta Annotations, next, covers the first half: a small set of annotations that apply to an annotation type declaration itself, controlling exactly how long it survives and where it is even allowed to be used, fixing @Author so it becomes retrievable at runtime.  
Reflection with Annotations, right after that, covers the second half: using java.lang.reflect to actually read @Author's values off PayrollService while the program runs, the step that finally makes this annotation do something real.

![Author today has no declared retention, Meta Annotations adds retention and target, then Reflection with Annotations reads it and prints real output](images/custom-annotations/1784365926996-342817858.png)

*The exact same annotation, three topics, each one making it a little more real.*

---

## 7. Key Takeaways

- A new annotation type is declared with **@interface**, which compiles into an interface that implicitly extends java.lang.annotation.Annotation.
- An **element** is written like a method with no body and no parameters, it behaves as a typed, named attribute rather than something ever called directly.
- An element's return type is restricted to primitives, String, Class, enum types, other annotations, or arrays of those, and it cannot declare parameters or a throws clause.
- A **default** value makes an element optional, an element with no default must be supplied at every single usage or the code fails to compile.
- @Author(name = ..., date = ...) attached to PayrollService compiles and runs exactly as if the annotation were not there at all, a custom annotation on its own has zero runtime effect.
- Making @Author actually do something needs two more pieces: meta-annotations controlling how long it survives, covered next, and reflection code that actually reads it, covered right after that.
