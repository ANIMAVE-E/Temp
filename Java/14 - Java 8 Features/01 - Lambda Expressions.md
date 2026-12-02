# Lambda Expressions

*Java › Java 8 Features*

Source: https://algorithmxlr8.io/languages/java/module-14-java-8-features/lambda-expressions

Every time earlier code in this course needed to hand a small piece of behavior to another piece of code, a Runnable for a thread, a Comparator for sorting, it reached for an **anonymous inner class**: a full class declaration, written inline, with no name of its own. That worked, but it buried the one line of logic that actually mattered under four or five lines of required ceremony every single time.

A **lambda expression**, introduced in Java 8, is a compact way to write exactly that same behavior, an implementation of a single method, without any of the surrounding class syntax.  
This topic builds the idea up from the verbose code lambdas replace, through the syntax itself, through two real before and after rewrites, and closes with the one rule that governs which variables a lambda is allowed to reach outside its own body: **effectively final** capture.

---

## 1. The Problem Lambdas Solve: Verbose Anonymous Inner Classes

Consider passing a small task to a new thread. Runnable declares exactly one method, run, with no arguments and no return value. Supplying an implementation of it, before Java 8, meant writing an anonymous inner class: the new keyword, the interface name, a pair of braces opening a class body, the @Override annotation, the full method signature repeated, and only then the actual line of logic, followed by the closing braces for both the method and the class.

Strip away everything that is pure syntax and exactly one line remains: the call to System.out.println. Everything else, the class keyword, the method signature, the @Override, the nested braces, is **ceremony** the language demanded just to say where that one line should run.

```java
Runnable task = new Runnable() {
    @Override
    public void run() {
        System.out.println("Running task in a new thread");
    }
};

new Thread(task).start();
```

![An anonymous inner class made of a class declaration, method signature, Override annotation, and braces, all wrapped around one line of real logic, next to a lambda expression exposing that same one line directly through params, arrow, body](images/lambda-expressions/1784290108991-858394055.png)

*An anonymous inner class buries one real line of logic inside required ceremony; a lambda expression exposes that same line directly.*

> **Ceremony vs Content**
>
> The actual behavior inside an anonymous inner class is very often a single line. Everything surrounding it, the class keyword, the repeated method signature, the @Override annotation, exists purely to satisfy Java's syntax rules, not to express anything about what the code does.

---

## 2. Lambda Syntax: (params) -> body

A lambda expression has three parts: a **parameter list** in parentheses, an **arrow token**, ->, and a **body**. The parameter list can be empty, a single name, or several names separated by commas, and parameter types are almost always left out entirely, since the compiler infers them from context. A single parameter may even drop its parentheses.

The body has two forms. An **expression body** is a single expression with no braces, no semicolon, and no explicit return, its value is automatically returned. A **block body** wraps one or more statements in braces exactly like a regular method body, and if the lambda is expected to return a value, that block body needs an explicit return statement and a semicolon on every statement, just like ordinary Java code.

```java
() -> System.out.println("no parameters")

x -> x * x

(x, y) -> x + y

(int x, int y) -> x + y

(x, y) -> {
    int sum = x + y;
    return sum;
}
```

![A lambda broken into three labeled parts: a parameter list such as a and b, an arrow token, and a body that is either a single expression or a braced block](images/lambda-expressions/1784290111074-520483119.png)

*Every lambda has the same three parts: a parameter list, the arrow token, and a body.*

| Form | Example | When It Applies |
|---|---|---|
| No parameters | () -> System.out.println("hi") | The target method takes no arguments |
| One parameter | x -> x * x | Parentheses around a single parameter are optional |
| Multiple parameters | (x, y) -> x + y | Parentheses are required once there is more than one |
| Block body | (x, y) -> { ...; return x + y; } | The logic needs more than one statement |

---

## 3. Before and After: Rewriting Runnable

Section 1's Runnable example rewrites directly into a lambda: the parameter list is empty, since run takes no arguments, and the body is the same single println call as an expression body. Nothing about what the code does has changed, only the syntax needed to say it.

```java
// before: anonymous inner class
Runnable task = new Runnable() {
    @Override
    public void run() {
        System.out.println("Running task in a new thread");
    }
};

// after: lambda expression
Runnable task = () -> System.out.println("Running task in a new thread");

new Thread(task).start();
```

![A Runnable variable holding a lambda body that prints running task, wrapped by a new Thread that starts it, with the JVM invoking run at thread start time](images/lambda-expressions/1784290112602-213231612.png)

*The lambda becomes the body of run; the JVM calls it exactly when the thread starts, the same as it would call an anonymous inner class's run method.*

---

## 4. Before and After: Sorting With Comparator

A more realistic example than Runnable is sorting a list of custom objects. Comparator declares one abstract method, compare, that takes two objects and returns a negative, zero, or positive int. Sorting a list of Person objects by age, before Java 8, meant an anonymous Comparator implementation; the lambda version below expresses the exact same comparison in one line.

```java
class Person {
    private String name;
    private int age;

    public Person(String name, int age) {
        this.name = name;
        this.age = age;
    }

    public String getName() { return name; }
    public int getAge() { return age; }
}

List<Person> people = new ArrayList<>();
people.add(new Person("Charlie", 35));
people.add(new Person("Alice", 28));
people.add(new Person("Bob", 42));

// before: anonymous inner class
Collections.sort(people, new Comparator<Person>() {
    @Override
    public int compare(Person p1, Person p2) {
        return Integer.compare(p1.getAge(), p2.getAge());
    }
});

// after: lambda expression
people.sort((p1, p2) -> Integer.compare(p1.getAge(), p2.getAge()));
```

![A list of Person objects passed to sort with a Comparator, where a lambda compares two Person ages and the list ends up sorted ascending by age](images/lambda-expressions/1784290114144-843768289.png)

*The lambda supplies compare's implementation directly; sort calls it the same number of times either way.*

> **sort Is a Method, Not Special Syntax**
>
> people.sort(...) is an ordinary instance method on List, defined to accept a Comparator<Person>. The lambda works here for the same reason it worked for Runnable: it is simply a compact implementation of the one abstract method the parameter type expects, compare instead of run.

---

## 5. Variable Capture: The Effectively Final Rule

A lambda body can reference local variables, fields, and parameters from the code around it, a behavior called **capturing**. Capturing a field or a static variable has no special restriction, since those live on the heap or as part of the class itself and are still reachable whenever the lambda eventually runs.

A **local variable** is different: it lives on the method's stack frame, which can disappear the moment the method returns, long before a stored lambda actually runs. To make this safe, Java only allows a lambda to capture a local variable that is **effectively final**, meaning it is assigned exactly once and never reassigned anywhere after that, even if it was never explicitly declared final.

```java
int threshold = 10;

Runnable printer = () -> System.out.println("Threshold is " + threshold);
printer.run(); // Threshold is 10

// threshold = 20; // if uncommented, threshold is no longer effectively final,
                    // and the line above would fail to compile
```

![A local variable threshold set to 10, captured as a copy inside a lambda, so that after the method returns and its stack frame is gone the lambda can still run later using that captured copy](images/lambda-expressions/1784290115739-171445342.png)

*The lambda captures a copy of the variable's value at the point it is created, which is only safe if that value can never change afterward.*

> **Why Effectively Final?**
>
> The JVM captures a snapshot of the local variable's value when the lambda is created, not a live link to the variable itself. If the variable were allowed to change afterward, the lambda's captured copy and the original variable would silently disagree about its value, so the compiler forbids that situation entirely rather than leave it ambiguous.

This rule has a well-known trap in loops. An old-style for loop reuses and mutates a single index variable on every iteration, so that index is never effectively final and cannot be captured. An enhanced for loop, by contrast, introduces a fresh, effectively final copy of its element variable on every single iteration, which is exactly why lambdas created inside one can safely capture it.

```java
List<Runnable> tasks = new ArrayList<>();

// old-style for loop: i is reused and mutated every iteration, not effectively final
// for (int i = 0; i < 3; i++) {
//     tasks.add(() -> System.out.println(i)); // would not compile
// }

// enhanced for loop: a fresh, effectively final copy of i on every iteration
for (int i : List.of(0, 1, 2)) {
    tasks.add(() -> System.out.println(i)); // compiles
}

for (Runnable t : tasks) {
    t.run(); // prints 0, then 1, then 2
}
```

| What Is Captured | Restriction |
|---|---|
| Local variable | Must be effectively final, assigned once, never reassigned afterward |
| Instance field | None, reachable through the enclosing object for as long as it exists |
| Static field | None, reachable through the class itself for the life of the program |

---

## 6. Multi-Statement Lambda Bodies

An expression body is enough for a single computation, but real logic sometimes needs more than one statement, a local variable, a branch, or several sequential steps. Switching to a block body handles exactly that: braces open a normal statement block, and a value-producing lambda needs an explicit return, just like any other method body would.

```java
Comparator<String> byLengthThenAlphabetical = (a, b) -> {
    int lengthCompare = Integer.compare(a.length(), b.length());
    if (lengthCompare != 0) {
        return lengthCompare;
    }
    return a.compareTo(b);
};

List<String> words = new ArrayList<>(List.of("pear", "fig", "apple", "kiwi"));
words.sort(byLengthThenAlphabetical);
System.out.println(words); // [fig, kiwi, pear, apple]
```

| Body Form | Braces | Explicit return | Semicolons |
|---|---|---|---|
| Expression body | Not used | Not used, value returns automatically | Not used |
| Block body | Required | Required for a value-producing lambda | Required on every statement |

> **Keep Lambda Bodies Short**
>
> A block body that grows past a handful of lines usually reads better as a separate, named method, called from a short lambda or referenced directly. The next topic in this module, Method References, covers a shorthand for exactly that case.

---

## 7. Where Lambdas Fit: Target Typing

A lambda expression has no type of its own the way an int or a String literal does. Its actual type is inferred entirely from context, called its **target type**: whatever interface type is expected at that exact spot, a variable's declared type, a method parameter's type, or a method's declared return type.

The same lambda syntax, params arrow body, compiles against completely different target types depending only on where it is written: Runnable in one spot, Comparator<String> in another, Callable<Integer> in a third. Not every interface qualifies as a target, only ones shaped a specific way, which is exactly what the next topic, Functional Interfaces, defines precisely.

```java
Runnable r = () -> System.out.println("run");    // target type: Runnable
Comparator<String> c = (a, b) -> a.compareTo(b);  // target type: Comparator<String>
Callable<Integer> task = () -> 42;                // target type: Callable<Integer>
```

![The same lambda syntax of parameters, arrow, and body assigned three different ways: to a Runnable, to a Comparator of String, and to a Callable of Integer](images/lambda-expressions/1784290117307-335908371.png)

*Target typing means the same lambda syntax takes on whatever interface type the surrounding context expects.*

> **Lambdas and var Do Not Mix**
>
> var x = () -> System.out.println("hi"); does not compile. var itself needs to infer a type from the expression on the right, but a lambda has no type until a target interface is known, so there is nothing for var to infer from. A lambda always needs an explicit target type written somewhere.

---

## 8. Key Takeaways

- A **lambda expression** is a compact implementation of a single method, written as (params) -> body, replacing the ceremony of an anonymous inner class with just the logic that actually matters.
- The body is either an **expression body**, a single expression with no braces or return, or a **block body**, braces containing statements that need an explicit return for a value-producing lambda.
- A lambda can **capture** local variables, fields, and parameters from its surroundings; local variables must be **effectively final**, assigned exactly once, because they live on a stack frame that may be gone before the lambda actually runs.
- Fields, whether instance or static, carry no such restriction, since they remain reachable through the object or class itself for as long as the lambda might need them.
- A lambda has no type of its own, it takes on whatever **target type** the surrounding context expects, a variable's type, a parameter's type, or a return type, which is why the same lambda syntax compiles against Runnable in one place and Comparator<String> in another.
- Not every interface can serve as a target type; the next topic, Functional Interfaces, defines exactly which ones can and why.
