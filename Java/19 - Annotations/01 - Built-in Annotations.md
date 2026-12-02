# Built-in Annotations

*Java › Annotations*

Source: https://algorithmxlr8.io/languages/java/module-19-annotations/built-in-annotations

Every one of the previous eighteen modules covered instructions, code the JVM actually executes. An annotation is different: it is metadata attached to a class, method, field, or parameter, information about the code rather than a step the code performs.  
Java ships four annotations built directly into java.lang that show up constantly in ordinary code, and this topic covers exactly what each one does under the hood, not just what it looks like.

The four are **@Override**, **@Deprecated**, **@SuppressWarnings**, and **@FunctionalInterface**, and the point worth internalizing early is that none of them are just decoration. Each one triggers a real, specific check or effect, mostly enforced by the compiler itself, and getting that check wrong produces a genuine compile error or warning, not a silent no-op.

---

## 1. What an Annotation Actually Is

An **annotation** is a piece of metadata attached to a program element, a class, method, field, parameter, or even a local variable, written with an @ symbol followed by the annotation's name. It carries no logic of its own, by itself an annotation changes nothing about how the annotated code runs.

What actually happens because of an annotation depends entirely on who reads it.  
javac, the compiler, reads some annotations while compiling and reacts to them directly. The reflection API can read others at runtime, if the annotation was built to allow that. IDEs, documentation generators, and build tools read others still. An annotation with nobody reading it does precisely nothing, a theme this module returns to repeatedly.

![An annotation attached to code can be read by the compiler, by the reflection API at runtime, or by outside tools](images/built-in-annotations/1784365808474-5746037.png)

*What an annotation actually does depends entirely on whoever reads it, not on the annotation itself.*

---

## 2. @Override, Enforcing a Real Override at Compile Time

**@Override** goes on a method meant to override a method from its superclass, or implement one from an interface. What it actually does is ask the compiler to verify that claim: it checks that a method with the exact same signature genuinely exists and is accessible on a supertype, and if it does not, compilation fails outright.

```java
class Animal {
    void makeSound() {
        System.out.println("Some generic sound");
    }
}

class Dog extends Animal {
    @Override
    void makeSound() {
        System.out.println("Bark");
    }
}
```

Leave off @Override and a small typo like calling the method makeSund instead of makeSound compiles without complaint, silently creating an unrelated new method rather than overriding anything.  
Add @Override back onto that same typo and the mistake becomes a compile error instead of a bug waiting to be found at runtime.

```java
class Dog extends Animal {
    @Override
    void makeSund() {
        System.out.println("Bark");
    }
    // compile error: method does not override or implement a method from a supertype
}
```

![The compiler checks Dog against Animal for a matching method, a real match compiles cleanly while a typo produces a compile error](images/built-in-annotations/1784365810351-763959486.png)

*Same idea, same class, one letter different, one compiles and one does not.*

> **A Typo Without @Override Fails Silently**
>
> Without @Override, a method meant to override a superclass method but misspelled, given an extra parameter, or given the wrong return type just becomes a brand new, unrelated method. The class compiles fine, and the bug only turns up later when the overridden behavior never seems to run. @Override turns that entire category of mistake into a compile time error instead.

---

## 3. @Deprecated, Marking Code as Discouraged

**@Deprecated** marks a class, method, field, or constructor as discouraged for continued use, typically because a better replacement now exists or the marked code is scheduled for removal.  
Since Java 9 it also accepts two elements, since, recording the version the deprecation started in, and forRemoval, a boolean flagging that the element is actually planned for deletion rather than just discouraged.

```java
class LegacyCalculator {
    @Deprecated(since = "2.0", forRemoval = true)
    int add(int a, int b) {
        return a + b;
    }

    int sum(int a, int b) {
        return a + b;
    }
}

public class Client {
    public static void main(String[] args) {
        LegacyCalculator calc = new LegacyCalculator();
        System.out.println(calc.add(2, 3));
        // compiler warning: add(int,int) in LegacyCalculator has been deprecated and marked for removal
        System.out.println(calc.sum(2, 3));
        // no warning, sum is an ordinary method
    }
}
```

Calling a @Deprecated method still compiles and runs exactly as before, deprecation is not an error.  
What changes is that the compiler now emits a warning at every call site, and setting forRemoval to true escalates that to a considerably louder warning, since removal means the call will eventually stop compiling altogether.

![Calling a Deprecated method produces a compiler warning while calling an ordinary method does not](images/built-in-annotations/1784365811882-12160749.png)

*Deprecation changes nothing about behavior, only about what the compiler reports.*

> **@Deprecated Is Also Readable at Runtime**
>
> Unlike the other three annotations here, @Deprecated is defined with runtime retention, meaning code can check for it reflectively, not just the compiler. Tools that scan a codebase for deprecated API usage, or that generate deprecation reports, rely on exactly that.

---

## 4. @SuppressWarnings, Silencing One Warning in Scope

**@SuppressWarnings** tells the compiler to stop reporting a specific category of warning within the exact scope the annotation is attached to, a method, constructor, field, or local variable, and no further.  
Common values include unchecked, for unchecked generic casts, deprecation, for using deprecated code deliberately, and rawtypes, for using a generic type without its type parameter.

```java
import java.util.List;

class LegacyBridge {
    @SuppressWarnings("unchecked")
    List<String> wrapLegacyList(Object rawList) {
        return (List<String>) rawList;
        // unchecked cast, warning silenced only inside this method
    }
}
```

The suppression only reaches the annotated scope.  
The exact same warning appearing anywhere else in the file, in a method that was not annotated, still gets reported normally, which keeps @SuppressWarnings from quietly hiding unrelated problems elsewhere.

![SuppressWarnings on one method silences the unchecked warning only there, the same warning elsewhere is still reported](images/built-in-annotations/1784365813379-99519235.png)

*Suppression is scoped to exactly where the annotation sits, nowhere wider.*

> **Prefer the Narrowest Scope That Works**
>
> Attaching @SuppressWarnings to an entire class silences that warning everywhere inside it, including in code added later that might have genuinely benefited from seeing it. Attaching it to just the one method or even the one local variable that needs it keeps the suppression from accidentally hiding a real future problem.

---

## 5. @FunctionalInterface, Enforcing Exactly One Abstract Method

Functional Interfaces, back in Java 8 Features, introduced interfaces with exactly one abstract method so they could serve as a lambda expression's target type.  
**@FunctionalInterface** documents that intent, and also enforces it: the compiler checks that the annotated interface has exactly one abstract method, and refuses to compile it otherwise.

```java
@FunctionalInterface
interface Validator<T> {
    boolean isValid(T value);
}

public class ValidatorDemo {
    public static void main(String[] args) {
        Validator<String> notBlank = value -> value != null && !value.trim().isEmpty();
        System.out.println(notBlank.isValid("hello"));
        System.out.println(notBlank.isValid("   "));
    }
}
```

![FunctionalInterface checks Validator has exactly one abstract method, a second method added later breaks compilation](images/built-in-annotations/1784365814952-374483737.png)

*The compiler treats a second abstract method as a broken contract, not just a style issue.*

> **The Annotation Is Optional, the Rule Is Not**
>
> An interface with exactly one abstract method already works as a lambda target whether or not @FunctionalInterface is present. The annotation adds a compile time guarantee that stays true, if a teammate later adds a second abstract method by accident, the annotated interface fails to compile instead of silently stopping being usable with lambdas.

---

## 6. Comparing the Four Built-in Annotations

Side by side, the four differ in exactly what they are checked against and how long they stick around after compilation.

| Annotation | Applies To | Retention | What It Actually Checks or Does |
|---|---|---|---|
| @Override | Methods | Source only, discarded after compiling | Verifies a matching method really exists on a supertype |
| @Deprecated | Classes, methods, fields, constructors, and more | Runtime, still readable by reflection | Warns at every call site, more loudly when forRemoval is true |
| @SuppressWarnings | Most declarations | Source only, discarded after compiling | Silences one named warning category within its scope |
| @FunctionalInterface | Interfaces | Runtime, still readable by reflection | Verifies the interface has exactly one abstract method |

---

## 7. Where These Four Come From, and What Comes Next

All four of these live in java.lang, loaded automatically into every Java program, and all four work because javac itself was written with explicit knowledge of what each one means.  
That is precisely why they feel built-in: the compiler is hard coded to look for them and act accordingly.

Java also lets any developer define an entirely new annotation type, using the @interface keyword, the exact same way a project might define its own class or interface.  
Custom Annotations, next, covers that syntax, along with a question this topic's four examples make easy to overlook: since the compiler was never taught to look for a brand new custom annotation, what does declaring and applying one actually do by itself?

![java.lang ships four built-in annotations, Override, Deprecated, SuppressWarnings, and FunctionalInterface](images/built-in-annotations/1784365816612-155351327.png)

*Four different jobs, one shared trait: the compiler was specifically written to know about every one of them.*

---

## 8. Key Takeaways

- An **annotation** is metadata attached to code, it has no behavior of its own, everything it triggers depends on whoever reads it: the compiler, the reflection API, or an outside tool.
- **@Override** makes the compiler verify a real matching supertype method exists, turning a typo that would otherwise silently create an unrelated method into a compile error.
- **@Deprecated** marks an element as discouraged and produces a compiler warning at each call site, with since and forRemoval elements available since Java 9.
- **@SuppressWarnings** silences one named warning category, scoped only to the exact declaration it is attached to.
- **@FunctionalInterface** enforces that an interface has exactly one abstract method, the same requirement Functional Interfaces relies on for lambda expressions.
- All four work because javac was written to specifically check for them, custom annotations, covered next, start out with no built-in compiler support at all.
