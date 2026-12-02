# Constants (final)

*Java › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/java/module-2-variables-and-data-types/constants-final

Not every value in a program should be allowed to change. A tax rate, the maximum number of login attempts, the number of days in a week: these are values that should stay fixed once set, and accidentally reassigning one of them somewhere deep in a large codebase can cause a very hard-to-find bug.  
Java gives you the **final** keyword to express exactly this intent: a variable that can be assigned a value once, and never again.

---

## 1. What final Means on a Variable

Adding the **final** keyword in front of a variable declaration tells the compiler that this variable's value, once assigned, can never be reassigned again. Attempting to assign it a second time is not a runtime error, it is a **compile-time error**, meaning the program will not even build.

![An ordinary variable can be reassigned freely, a final variable is locked after its first assignment](images/constants-final/1784203225587-369060083.png)

*final converts a variable from something that can change over its lifetime into something fixed the moment it receives a value.*

```java
int score = 0;
score = 10; // fine, ordinary variables can be reassigned
score = 20; // still fine

final int MAX_ATTEMPTS = 3;
// MAX_ATTEMPTS = 5; // compile error: cannot assign a value to final variable MAX_ATTEMPTS
```

> **This is a compiler guarantee, not just a convention**
>
> Unlike some languages where "constant" is only a naming convention that nothing actually enforces, Java's **final** keyword is checked by the compiler. If you or a teammate ever try to reassign a final variable, the build simply fails, catching the mistake before the code ever runs.

---

## 2. Declaring and Assigning a final Variable

A **final** variable can be declared and assigned in the same statement, which is the most common style, or it can be declared first and assigned exactly once later, as long as every possible code path assigns it before it is used.

![A final variable declared without a value can be assigned once, but a second assignment is a compile error](images/constants-final/1784203227554-340638508.png)

*Java allows exactly one assignment to a final variable across its entire lifetime, whether that happens immediately or slightly later.*

```java
final int MAX_USERS;   // declared, not yet assigned

if (isPremiumAccount) {
    MAX_USERS = 1000;
} else {
    MAX_USERS = 100;
}
// exactly one of the two branches runs, so this satisfies the compiler
```

---

## 3. Naming Convention: UPPER_SNAKE_CASE

While **final** variables can technically be named however you like, Java convention strongly dictates that true constants, values fixed for the entire lifetime of the program, be named in **UPPER_SNAKE_CASE**: all capital letters, with underscores separating words, like **MAX_USERS** or **DEFAULT_TIMEOUT_SECONDS**.

![MAX_USERS in UPPER_SNAKE_CASE is instantly recognizable as a constant, while maxUsers looks like an ordinary variable](images/constants-final/1784203229059-725785934.png)

*A consistent naming convention lets any reader instantly tell a constant apart from an ordinary variable, without checking its declaration.*

| Kind of value | Naming convention | Example |
|---|---|---|
| Ordinary variable | camelCase | int userAge |
| Constant (final, fixed value) | UPPER_SNAKE_CASE | final int MAX_AGE |
| Class name | PascalCase | class UserAccount |

> **This convention only applies to true constants**
>
> A **final** local variable inside a method that is only final because it happens to be used in a lambda (see effectively final, below) does not need UPPER_SNAKE_CASE. Reserve the all-caps convention for values that represent a genuine fixed constant, like a configuration limit or a mathematical constant.

---

## 4. Compile-Time Constants vs Runtime-Determined final Values

Not all **final** variables are equal. A **compile-time constant** is a final variable of a primitive or String type, initialized with a literal value the compiler can fully resolve while compiling, like **final int MAX = 100;**. The compiler can substitute this value directly wherever it is used.  
A final variable can also be assigned a value that is only known while the program is **running**, such as the current system time. It is still final, its value still cannot change after that one assignment, but the compiler cannot know that value ahead of time.

![A compile-time constant like final int X = 5 is known while compiling, while a runtime-determined final value like a timestamp is only known when the program runs](images/constants-final/1784203230667-788308281.png)

*Both are equally final and equally locked after assignment, they differ only in when their actual value becomes known.*

```java
final int MAX_RETRIES = 5;                    // compile-time constant
final long startTime = System.currentTimeMillis(); // runtime-determined, but still final
```

---

## 5. Effectively Final Variables

Java has a related but distinct concept called **effectively final**: a local variable that is never explicitly marked **final**, but that also is never reassigned anywhere after its initial value is set. Such a variable behaves as if it were final for the purposes of being used inside a **lambda expression** or an anonymous inner class, even without the keyword.

![A local variable never marked final, but never reassigned either, counts as effectively final and can be used inside a lambda](images/constants-final/1784203232412-796245424.png)

*Effectively final variables get the benefits of final treatment inside lambdas without you needing to type the keyword.*

```java
int threshold = 50; // no final keyword, but never reassigned below

Runnable check = () -> {
    System.out.println("Threshold is " + threshold); // allowed, threshold is effectively final
};
check.run();
```

> **Why lambdas require final or effectively final**
>
> A lambda can outlive the method that created it, so Java requires any local variable it captures from the surrounding method to be fixed for the lambda's entire life. If the variable could still change after the lambda captured it, the lambda could observe an inconsistent value.

---

## 6. final on Classes and Methods

The **final** keyword is not limited to variables. Applied to a **class**, it prevents that class from being subclassed at all, no other class can **extend** it. Applied to a **method**, it prevents that specific method from being **overridden** by any subclass.

![A final class cannot be extended, a final method cannot be overridden by a subclass](images/constants-final/1784203233861-814340570.png)

*final on a class or method locks the inheritance behavior, not a value, this is a related but different use of the same keyword.*

```java
final class Constants { // cannot be extended by any other class
    static final double PI_APPROX = 3.14159;
}

class Vehicle {
    final void startEngine() { // cannot be overridden by a subclass
        System.out.println("Engine started");
    }
}
```

> **java.lang.String is a real-world final class**
>
> The **String** class itself is declared **final** in the Java standard library, precisely so no one can create a subclass that changes its well-known, security-relevant behavior. This is a deliberate, load-bearing design decision, not an oversight.

---

## 7. Why Constants Matter in Real Code

Beyond preventing accidental reassignment, named constants make code dramatically more readable and maintainable. A magic number like **86400** scattered across a codebase means nothing on its own, but **SECONDS_IN_A_DAY** is self-documenting, and changing its value in exactly one place updates every use.

```java
public class Circle {
    static final double PI = 3.14159;

    public static double area(double radius) {
        return PI * radius * radius;
    }

    public static double circumference(double radius) {
        return 2 * PI * radius;
    }
}
```

Declaring **PI** as **static final** at the class level, rather than repeating the literal **3.14159** in every method, means there is exactly one place to look, and exactly one place to fix, if the precision ever needs to change.

---

## 8. Key Takeaways

- The **final** keyword on a variable allows exactly one assignment. Reassigning it afterward is a compile-time error, not a runtime one.
- True constants follow the **UPPER_SNAKE_CASE** naming convention, like **MAX_USERS**, so readers can instantly recognize them.
- A **compile-time constant** is a final primitive or String assigned a literal the compiler can resolve while compiling. A final variable can also hold a value only known at run time, and is still equally locked after assignment.
- A local variable that is never explicitly final but also never reassigned is **effectively final**, and can still be captured inside a lambda expression.
- **final** also applies to classes (preventing subclassing) and methods (preventing overriding), a distinct but related use of the same keyword.
- Named constants make code more readable and maintainable by replacing scattered magic numbers with one clearly named, centrally defined value.
