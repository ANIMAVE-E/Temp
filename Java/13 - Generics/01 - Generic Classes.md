# Generic Classes

*Java › Generics*

Source: https://algorithmxlr8.io/languages/java/module-13-generics/generic-classes

Module 12 built entirely on classes like **ArrayList<String>** and **HashMap<K, V>** without ever explaining the angle-bracket syntax itself. This topic opens Module 13 by explaining exactly what that syntax is: **generics**, a language feature that lets a class be written once and reused safely with any reference type, without giving up compile-time type checking.

The motivation only makes sense once the old, pre-generics alternative is visible. Before Java 5 introduced generics, collections like ArrayList stored everything as plain **Object**, which worked but pushed every type mistake out of the compiler and into a runtime crash. This topic walks through that broken pattern first, then builds a generic class, **Box<T>**, that fixes it, and closes with a real generic **Stack** built directly on the ArrayList this course already knows well.

---

## 1. Why Generics: The Problem With Object-Based Collections

Before generics existed, a collection like ArrayList had no way to declare what type of element it held. Internally, every element was stored and returned as plain **Object**. That meant a single list could hold a String, an Integer, and anything else all at once, with nothing in the class definition to stop it.  
Reading an element back out required an explicit cast, because the compiler only ever saw an Object reference and had no idea what concrete type actually lived inside it.

The cast is where the danger lives. The compiler trusts the cast completely and allows it to compile even when it is wrong. The mistake only surfaces later, when the program actually runs and the JVM discovers the real type does not match, throwing a **ClassCastException**. A bug that could have been caught in five seconds by the compiler instead ships and fails in front of a user.

![A raw list with no type parameter storing a String and an Integer, where casting the String back out works but casting the Integer to String throws ClassCastException at runtime](images/generic-classes/1784289111169-744194926.png)

*Without a type parameter, the compiler cannot stop the wrong type from going in, so the failure shows up as a runtime exception instead.*

```java
import java.util.ArrayList;
import java.util.List;

List names = new ArrayList(); // raw type, no type parameter at all
names.add("Amit");
names.add(42); // compiles fine, the list has no idea what type it should hold

String first = (String) names.get(0); // works, index 0 really is a String
String second = (String) names.get(1); // compiles, but throws ClassCastException at runtime
```

> **Raw Types Still Compile, on Purpose**
>
> Java kept raw types like the ArrayList above legal for backward compatibility with code written before Java 5. The compiler still accepts them today, but it emits an unchecked warning, and modern code should never intentionally write a raw type. Every reference topic in Module 12 wrote ArrayList or ArrayList, never a bare ArrayList, for exactly this reason.

---

## 2. Declaring a Generic Class

A generic class declares one or more **type parameters** in angle brackets right after the class name. The single letter **T** is the conventional placeholder name, standing in for whatever real type gets supplied later. Inside the class body, T can be used almost anywhere a normal type name could be used: as a field type, a constructor parameter, a method parameter, or a method return type.

The class below, **Box<T>**, is intentionally minimal: it just wraps a single value of type T and exposes a getter and setter for it. Nothing about the class body mentions String, Integer, or any concrete type at all, which is exactly the point, the same class definition will work for every one of them.

![A generic class Box of T with a field of type T, a constructor taking T, a getContent method returning T, and a setContent method taking T](images/generic-classes/1784289113007-678757295.png)

*T is a placeholder used consistently as the field type, the constructor parameter type, and both method signatures.*

```java
public class Box<T> {
    private T content;

    public Box(T content) {
        this.content = content;
    }

    public T getContent() {
        return content;
    }

    public void setContent(T content) {
        this.content = content;
    }
}
```

---

## 3. Instantiating a Generic Class With Different Types

Declaring Box<T> once is enough to create boxes of any reference type. At the point of instantiation, the caller supplies the real type inside the angle brackets, and the compiler substitutes it everywhere T appeared in the class body, for that particular object. A **Box<String>** and a **Box<Integer>** are both built from the exact same class file, they just get different types baked in at each usage site.

Notice that reading the value back out needs no cast at all. Calling getContent() on a Box<String> returns a String directly, because the compiler already knows, from the declared type of stringBox, exactly what T resolves to for that object.

![The same Box of T class instantiated twice, once as Box of String and once as Box of Integer, with each instance holding the matching type in its content field](images/generic-classes/1784289114611-163042096.png)

*One class definition, many instantiations, each locking T to a different concrete type at the call site.*

```java
Box<String> stringBox = new Box<>("Hello Generics");
Box<Integer> intBox = new Box<>(2024);

String message = stringBox.getContent(); // no cast needed, this is already a String
Integer year = intBox.getContent();      // no cast needed, this is already an Integer

System.out.println(message);
System.out.println(year);
```

| Aspect | Object Based Collection | Generic Class |
|---|---|---|
| Type known to the compiler | No, everything is Object | Yes, the real type is tracked per instance |
| Cast required when reading a value back | Yes, always | No, the compiler inserts it safely or skips it entirely |
| Wrong type detected | At runtime, as a ClassCastException | At compile time, as a compiler error |
| Number of classes needed for String and Integer | One, but unsafe for both | One, and safe for both |

---

## 4. Compile-Time Type Safety

This is the actual payoff of generics: catching a type mistake while the code is being written, not months later in production. Once a variable is declared as Box<String>, the compiler knows, for the entire lifetime of that variable, that only a String can ever go into it and only a String can ever come back out. Any attempt to pass the wrong type to setContent() is rejected before the program is ever run.

Compare this against the raw, Object-based version from section 1. There, the wrong type sailed straight through the compiler and only failed once the program actually executed the bad cast. With generics, the exact same class of mistake is caught the moment the file is compiled, turning a production incident into a red squiggle in an editor.

![A comparison showing a raw Object based field letting a wrong type compile and throw ClassCastException at runtime, versus a generic T field bound to String catching the same mistake as a compile error immediately](images/generic-classes/1784289116239-702702667.png)

*The same underlying mistake surfaces at two very different times, a runtime crash for the raw version, an immediate compile error for the generic one.*

```java
Box<String> stringBox = new Box<>("Amit");

// stringBox.setContent(42); // compile error: incompatible types
//   required: String, found: int
// the mistake never reaches a running program at all
```

> **Generics Are a Compile-Time Contract**
>
> The type safety generics provide is entirely a compile-time feature, enforced by the compiler while checking the source code. Type Parameters, the next topic in this module, digs into what that actually means at runtime, including a surprising rule called type erasure.

---

## 5. A Real Example: A Generic Stack Built on ArrayList

Box<T> is intentionally simple to show the mechanics clearly, but the same pattern scales to genuinely useful data structures. **SimpleStack<T>** below is a small last-in-first-out stack, and it is built directly on the **ArrayList<T>** this course already relied on throughout Module 12. Internally it just adds to and removes from the end of that list, while its own public API, push and pop, stays generic over T the whole way through.

This is precisely how java.util.Stack and java.util.ArrayDeque are structured in the real JDK, a generic class wrapping another generic collection, exposing a narrower and more purpose-built interface on top of it.

![A generic SimpleStack of T backed by a List of T, where push adds to the end of the list and pop removes from the end, shown pushing first then second and popping second then first](images/generic-classes/1784289117859-57691882.png)

*SimpleStack delegates its storage to an ArrayList internally, while its own push and pop methods stay generic over whatever type T the caller chose.*

```java
import java.util.ArrayList;
import java.util.List;

public class SimpleStack<T> {
    private final List<T> elements = new ArrayList<>();

    public void push(T item) {
        elements.add(item);
    }

    public T pop() {
        if (elements.isEmpty()) {
            throw new IllegalStateException("Stack is empty");
        }
        return elements.remove(elements.size() - 1);
    }

    public boolean isEmpty() {
        return elements.isEmpty();
    }
}
```

```java
SimpleStack<String> stack = new SimpleStack<>();
stack.push("first");
stack.push("second");

System.out.println(stack.pop()); // second
System.out.println(stack.pop()); // first
```

> **Delete an Item's Type Once, Reuse the Class Forever**
>
> SimpleStack never mentions String, Integer, or any concrete type anywhere in its own definition. A SimpleStack or a SimpleStack works exactly as well as the String example above, with zero changes to the SimpleStack class itself, which is the entire value proposition of writing a class generically in the first place.

---

## 6. Generic Classes Across the Collections Framework

Every collection type covered in Module 12, List, ArrayList, HashSet, HashMap, TreeMap, and the rest, is itself a generic class written using exactly this same T-in-angle-brackets pattern, just with the type parameter named to match its role: a single T or E for a single-element collection, K and V together for a key-value collection like Map. None of that syntax was special-cased machinery, it is the identical mechanism Box<T> and SimpleStack<T> just demonstrated from scratch.

Seeing generics from the inside, by writing Box and SimpleStack, makes it clear why ArrayList.get() never needed a cast throughout the entire previous module, and why passing an Integer into an ArrayList was always a compile error rather than a landmine waiting in production.

![A generic type parameter T flowing into List of T from Module 12 and into this topic's Box of T and SimpleStack of T, with List of T further specialized into ArrayList of String and ArrayList of Integer](images/generic-classes/1784289119312-323992006.png)

*The same type parameter mechanism underlies every generic collection from Module 12 and both custom classes built in this topic.*

| Class | Type Parameter Meaning |
|---|---|
| Box | T is whatever single type this topic's box wraps |
| SimpleStack | T is whatever single type this topic's stack holds |
| List | E is the element type stored in the list |
| Map | K is the key type, V is the value type |

> **Naming Is a Convention, Not a Rule**
>
> Nothing in the language forces a type parameter to be named T, E, or K. The compiler accepts any valid identifier. The next topic, Type Parameters, covers the naming conventions the JDK itself follows, along with classes that declare more than one type parameter at once, like Map.

---

## 7. Key Takeaways

- Pre-generics, Object-based collections required explicit casts on every read and could fail at runtime with a ClassCastException when the cast guessed wrong.
- A generic class declares one or more type parameters in angle brackets after the class name, such as class Box, and uses that placeholder anywhere a real type belongs inside the class body.
- The same generic class can be instantiated with any reference type, Box, Box, Box, without writing a separate class for each one.
- The compiler substitutes the real type at every usage site, so passing the wrong type to a generic class's method is caught as a compile error, not discovered later as a runtime crash.
- SimpleStack, this topic's real example, shows the pattern scaling to genuinely useful code: a generic class built directly on the ArrayList from Module 12.
- The next topic, Generic Methods, shows that an individual method can be generic on its own, independent of whether the class containing it is generic at all.
