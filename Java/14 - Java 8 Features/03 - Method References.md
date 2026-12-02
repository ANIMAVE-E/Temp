# Method References

*Java › Java 8 Features*

Source: https://algorithmxlr8.io/languages/java/module-14-java-8-features/method-references

Lambda Expressions and Functional Interfaces together cover how to write a small piece of behavior and what kind of interface it can target. A very common special case is a lambda whose entire body does nothing but call one method that already exists, System.out.println, Integer.parseInt, a getter, a constructor, forwarding the lambda's own arguments straight through unchanged.

A **method reference** is shorthand for exactly that case, written with the :: operator instead of writing out the full lambda. It compiles to the same functional interface implementation a lambda would, it simply skips restating parameters the compiler can already see from the method being referenced. This topic covers all four kinds a method reference can take, each mapped directly to the lambda it replaces.

---

## 1. Method References: A Shorthand for Calling an Existing Method

Every method reference has the form Left::methodName, where the left side names either a class or a specific object, and methodName is an existing method, or the special word new for a constructor. There is no parameter list and no arrow, the compiler works out both from methodName's own signature and whatever target functional interface the reference is assigned to.

There are exactly four kinds, distinguished by what appears on the left of ::: a class name referring to one of its static methods, a specific object referring to one of its instance methods, a class name referring to an instance method that any object of that type could call, and a class name referring to a constructor. Each is covered in its own section below, with its exact lambda equivalent.

| Kind | Syntax | Equivalent Lambda |
|---|---|---|
| Static method | ClassName::staticMethod | (args) -> ClassName.staticMethod(args) |
| A particular object's instance method | instance::instanceMethod | (args) -> instance.instanceMethod(args) |
| An arbitrary object's instance method | ClassName::instanceMethod | (obj, args) -> obj.instanceMethod(args) |
| Constructor | ClassName::new | (args) -> new ClassName(args) |

![A lambda that only calls one existing method being replaced by a method reference using the double colon syntax, with the same behavior in a shorter, clearer form](images/method-references/1784290384769-538850833.png)

*A method reference is shorthand for a lambda whose entire body is a single call to an already-existing method or constructor.*

---

## 2. Kind One: A Static Method

The simplest kind refers to a **static method**, written as ClassName::staticMethod. Integer::parseInt refers to the static method Integer.parseInt, which takes a String and returns an int, exactly the shape java.util.function.Function<String, Integer> expects.

```java
Function<String, Integer> parser = Integer::parseInt;         // method reference
Function<String, Integer> parserLambda = s -> Integer.parseInt(s); // equivalent lambda

System.out.println(parser.apply("42")); // 42
System.out.println(parserLambda.apply("42")); // 42, identical result
```

![Integer::parseInt referring to a static method on the Integer class, equivalent to the lambda s arrow Integer.parseInt of s](images/method-references/1784290386615-621109812.png)

*A static method reference forwards every argument straight into the static method, with no receiver involved at all.*

---

## 3. Kind Two: An Instance Method of a Particular Object

The second kind refers to an **instance method already bound to one specific object**, written as instance::instanceMethod. The object itself, greeting below, is fixed at the point the reference is written, exactly the way a local variable a lambda captures is fixed.

System.out::println is the same kind, and among the most common method references in real code: it is bound to the specific object System.out, and calls its println method with whatever argument the target functional interface supplies.

```java
String greeting = "Hello, World!";

Supplier<Integer> lengthOf = greeting::length;                // bound to greeting
Supplier<Integer> lengthOfLambda = () -> greeting.length();   // equivalent lambda

System.out.println(lengthOf.get()); // 13

Consumer<String> printer = System.out::println;               // bound to System.out
Consumer<String> printerLambda = s -> System.out.println(s);

printer.accept("printed via a bound method reference");
```

![greeting::length bound to one specific String object called greeting, equivalent to the lambda that calls greeting.length with no arguments](images/method-references/1784290388257-322459134.png)

*A bound instance reference already knows its receiver; only the method's own arguments still need to be supplied.*

> **System.out::println Is Everywhere**
>
> Because it needs no parameters of its own beyond whatever the target Consumer supplies, System.out::println shows up constantly wherever code needs to print each element of a stream or collection, a pattern the next topic, Stream API, uses directly.

---

## 4. Kind Three: An Instance Method of an Arbitrary Object of a Particular Type

The third kind looks identical to a static reference, ClassName::instanceMethod, but methodName here is an **instance method**, not a static one. There is no fixed receiver object; instead, the target functional interface's **first parameter** supplies the receiver at call time, and any remaining parameters are passed through as the method's own arguments.

String::toUpperCase takes no arguments of its own, so it fits a one-argument shape where that one argument becomes the receiver. String::compareTo takes one argument besides the receiver, so it fits a two-argument shape, exactly what Comparator<String> expects: the first argument is the receiver a String calls compareTo on, the second is compareTo's own argument.

```java
Function<String, String> upper = String::toUpperCase;        // unbound: any String supplies itself
Function<String, String> upperLambda = s -> s.toUpperCase();

System.out.println(upper.apply("hello")); // HELLO

Comparator<String> alphabetical = String::compareTo;             // first arg is the receiver
Comparator<String> alphabeticalLambda = (a, b) -> a.compareTo(b);

List<String> names = new ArrayList<>(List.of("Charlie", "Alice", "Bob"));
names.sort(alphabetical);
System.out.println(names); // [Alice, Bob, Charlie]
```

![String::toUpperCase with no fixed receiver, where the first argument supplied by the target functional interface becomes the receiver, equivalent to the lambda s arrow s.toUpperCase](images/method-references/1784290389805-698442876.png)

*An unbound instance reference borrows its receiver from the target functional interface's first parameter instead of having one fixed in advance.*

> **Telling Kind Two and Kind Three Apart**
>
> Both are written with a name to the left of ::, but a specific object, greeting, System.out, means kind two, a bound receiver, while a class or type name, String, Integer, means kind three, an unbound receiver borrowed from the first parameter. The receiver of the left-hand side is the entire difference between the two kinds.

---

## 5. Kind Four: A Constructor Reference

The fourth kind refers to a **constructor** rather than a method, written as ClassName::new. It fits any functional interface whose abstract method's parameters match one of the class's constructors, and calling it constructs a new instance exactly the way calling new ClassName(...) directly would.

ArrayList::new below matches Supplier<ArrayList<String>>, since Supplier's get method takes no arguments and ArrayList's no-argument constructor takes none either. StringBuilder::new matches Function<String, StringBuilder> the same way, lining up with the one-argument StringBuilder(String) constructor instead.

```java
Supplier<ArrayList<String>> listMaker = ArrayList::new;       // constructor reference
Supplier<ArrayList<String>> listMakerLambda = () -> new ArrayList<>();

List<String> list = listMaker.get();
list.add("first");
System.out.println(list); // [first]

Function<String, StringBuilder> builderMaker = StringBuilder::new; // one-argument constructor
Function<String, StringBuilder> builderMakerLambda = s -> new StringBuilder(s);

StringBuilder sb = builderMaker.apply("seed");
System.out.println(sb); // seed
```

![ArrayList::new referring to a constructor rather than a method, equivalent to the lambda that calls new ArrayList with no arguments](images/method-references/1784290391345-148321721.png)

*A constructor reference matches whichever constructor overload lines up with the target functional interface's own parameter list.*

---

## 6. Choosing Between a Method Reference and a Lambda

A method reference is a pure readability trade, it changes nothing about what code compiles to underneath. It reads best exactly when the lambda it would replace does nothing but forward its arguments into one existing method or constructor, unchanged and in the same order. The moment any extra logic is involved, a condition, a computation, a second statement, a plain lambda stays clearer, since a method reference has no room to express that logic at all.

| Situation | Better Choice |
|---|---|
| The lambda body only forwards its arguments into one existing method | Method reference |
| The lambda needs a condition, a computation, or more than one statement | Lambda |
| The referenced name is genuinely ambiguous between two methods | Lambda, until the ambiguity is resolved another way |

That last row is a real pitfall worth seeing directly. Box below declares both a static method and an instance method sharing the same name, getValue, each shaped so that Box::getValue could plausibly mean either one: the unbound instance method, taking a Box as its implicit receiver, or the static method, taking a Box as an explicit argument. Faced with both, the compiler reports the reference as ambiguous and refuses to guess.

```java
class Box {
    private int value;
    Box(int value) { this.value = value; }

    int getValue() { return value; }                     // instance method, no arguments
    static int getValue(Box box) { return box.value; }    // static method, one Box argument
}

// ToIntFunction<Box> reader = Box::getValue; // does not compile: reference to getValue is ambiguous

ToIntFunction<Box> reader = box -> box.getValue(); // an ordinary lambda resolves it without ambiguity
```

> **Ambiguity Is Rare but Real**
>
> This situation only arises when a class deliberately overloads a method name across both a static and an instance version with compatible shapes, which is uncommon but does happen. A plain lambda always resolves the call the normal way Java resolves any method call, so it is the reliable fallback whenever a method reference would be ambiguous.

---

## 7. Key Takeaways

- A **method reference**, written with ::, is shorthand for a lambda whose entire body is a single call to an existing method or constructor, nothing more.
- **Kind one**, ClassName::staticMethod, refers to a static method, with no receiver involved at all, every argument forwards straight through.
- **Kind two**, instance::instanceMethod, is bound to one specific object fixed where the reference is written, System.out::println being the most common real example.
- **Kind three**, ClassName::instanceMethod, is unbound, the target functional interface's first parameter supplies the receiver at call time, the rest of the parameters pass through as the method's own arguments.
- **Kind four**, ClassName::new, refers to a constructor rather than a method, matching whichever overload lines up with the target functional interface's parameter list.
- A method reference is purely a readability shorthand, it reads best only when the lambda it replaces does nothing but forward its arguments unchanged; genuine ambiguity between overloads is a real, if rare, reason to keep a plain lambda instead. The next topic, Stream API, uses method references constantly as pipeline steps.
