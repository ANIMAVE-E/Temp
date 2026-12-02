# Method Parameters

*Java › Methods and Functions*

Source: https://algorithmxlr8.io/languages/java/module-7-methods-and-functions/method-parameters

A method that always does exactly the same thing, on exactly the same fixed data, is not very useful. What makes methods powerful is **parameters**: the ability to feed different data into the same block of code each time you call it.  
This topic covers how parameters are declared, how they line up with the values you actually pass in, why their order matters, and one important way Java differs from many other languages: it has no built-in default parameter values.

---

## 1. Formal Parameters vs Arguments

These two words get used almost interchangeably in casual conversation, but they refer to two different things, and being precise about the difference makes it much easier to talk about method behavior accurately.

A **formal parameter** is the variable declared in the method's own header, as part of its definition. It only exists as a name and a type, it has no value of its own until the method is actually called. An **argument** is the real value supplied at a specific call site, the concrete data plugged into that parameter for one particular run of the method.

![A formal parameter is declared in the method header; an argument is the real value passed at the call site](images/method-parameters/1784221210187-316146058.png)

*The parameter is the placeholder in the definition. The argument is the actual value handed over when the method is called.*

```java
public class Greeter {

    // "name" here is a formal parameter
    public static void greet(String name) {
        System.out.println("Hello, " + name);
    }

    public static void main(String[] args) {
        // "Alice" here is an argument
        greet("Alice");
    }
}
```

> **Both words describe the same slot, at different moments**
>
> Think of the formal parameter as an empty labeled box built into the method, and the argument as the specific item you drop into that box for one particular call. The box (parameter) is fixed by the declaration. What is inside it (the argument) changes every time.

---

## 2. Declaring Multiple Parameters

A method can declare as many parameters as it needs, each with its own type, separated by commas inside the parentheses. There is no hard limit imposed by the language for typical use, though a method needing more than four or five parameters is usually a sign it should be redesigned, often by grouping related values into an object.

```java
public class Library {

    public static void describeBook(String title, String author, int year) {
        System.out.println(title + " by " + author + " (" + year + ")");
    }

    public static void main(String[] args) {
        describeBook("Effective Java", "Joshua Bloch", 2001);
    }
}
```

![Each argument at the call site is matched positionally to a parameter in the declaration](images/method-parameters/1784221212119-749301848.png)

*With multiple parameters, every argument is matched to the parameter in the same position, first to first, second to second, and so on.*

---

## 3. Parameter Order Matters

Java matches arguments to parameters purely by **position**, not by name. The first argument you write at the call site always fills the first parameter slot, the second argument fills the second slot, and so on, regardless of what either one is actually called. Swapping the order of your arguments swaps which value lands in which parameter, and if the types happen to be compatible in both positions, the compiler will not catch the mistake for you.

```java
public class MathTools {

    public static int divide(int numerator, int denominator) {
        return numerator / denominator;
    }

    public static void main(String[] args) {
        System.out.println(divide(10, 2)); // prints 5
        System.out.println(divide(2, 10)); // prints 0, integer division
    }
}
```

![Calling divide with the same two numbers in a different order produces a different, still-valid result](images/method-parameters/1784221213656-439878538.png)

*Both calls compile and run without error. The order you write your arguments in genuinely changes which parameter each one becomes.*

> **This is a real, common bug**
>
> Passing arguments in the wrong order is one of the most common silent bugs in method calls, especially when two parameters share the same type, like two int values or two String values. The compiler cannot save you here, since nothing about the code is actually invalid, only the meaning is wrong. Choosing clear, self-explanatory parameter names helps you catch this while writing the call, not after.

---

## 4. Java Has No Default Parameter Values

Several popular languages let you declare a parameter with a built-in fallback value, so a caller can simply omit that argument and the fallback is used automatically. Java deliberately does not support this feature at all. Every parameter you declare in a method header must be supplied with a matching argument at every single call site, with no exceptions and no shorthand for skipping one.

![Some languages let a parameter default to a value when omitted; Java requires every declared parameter to be supplied on every call](images/method-parameters/1784221215244-717091974.png)

*In Java, if a method declares three parameters, every call to it must supply exactly three matching arguments. There is no way to leave one out.*

| Language | Default Parameter Support |
|---|---|
| Python | Supported directly, e.g. def greet(name = "friend"). |
| C++ | Supported directly in the function declaration. |
| JavaScript | Supported directly, e.g. function greet(name = "friend"). |
| Java | Not supported. Every declared parameter requires a matching argument on every call. |

```java
public class Greeter {

    // This does NOT compile in Java, shown only for contrast:
    // public static void greet(String name = "friend") { ... }

    public static void greet(String name) {
        System.out.println("Hello, " + name);
    }

    public static void main(String[] args) {
        greet("Alice"); // fine
        // greet(); // compile error: greet(String) expects one argument
    }
}
```

---

## 5. Overloading: The Workaround Java Actually Uses

Since Java cannot give a single method an optional parameter, the idiomatic way to offer a caller-friendly, no-argument-needed version of a method is to declare a second method with the same name but a different parameter list. This is called **method overloading**, and it gets a full topic of its own later in this course. For now, it is enough to recognize it as the direct answer to "how do I simulate a default value in Java".

```java
public class Greeter {

    public static void greet() {
        greet("friend");
    }

    public static void greet(String name) {
        System.out.println("Hello, " + name);
    }

    public static void main(String[] args) {
        greet();        // prints Hello, friend
        greet("Alice"); // prints Hello, Alice
    }
}
```

![Two methods share the same name greet, and the compiler picks whichever one matches the arguments used at the call site](images/method-parameters/1784221217152-326859663.png)

*Rather than one flexible method with an optional parameter, Java uses two separate method declarations that share a name, and the compiler chooses between them based on the call.*

> **This is genuinely idiomatic, not a hack**
>
> Reaching for an overload to cover a "no argument supplied" case is completely normal, well-established Java style, used throughout the standard library. It is not a workaround to feel bad about, it is simply how the language expects you to solve this problem.

---

## 6. Key Takeaways

- A formal parameter is the placeholder declared in a method header. An argument is the real value supplied at a specific call site.
- Multiple parameters are matched to arguments purely by position, first to first, second to second, never by name.
- Swapping the order of arguments at a call site can silently change a program's behavior without causing a compile error.
- Java has no built-in default parameter values, unlike Python, C++, or JavaScript. Every declared parameter needs a matching argument on every call.
- The idiomatic Java way to offer an optional-feeling parameter is method overloading: a second method with the same name and a shorter parameter list.
