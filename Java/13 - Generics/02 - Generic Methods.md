# Generic Methods

*Java › Generics*

Source: https://algorithmxlr8.io/languages/java/module-13-generics/generic-methods

Generic Classes showed a type parameter attached to a whole class, Box<T> and SimpleStack<T>, where T stayed the same for every field and method of a single object. Java also allows the reverse: a **single method** can declare its own type parameter, completely independent of whether the class it lives in is generic at all.

This matters because most reusable utility logic, swapping two array elements, printing an array's contents, finding the first element of an array, has nothing to do with any particular class's state. A **generic method** lets that logic be written once and work correctly for a String array, an Integer array, or any other reference type, without wrapping it in a generic class it does not otherwise need.

---

## 1. A Method Can Be Generic Independently of Its Class

The class below, ArrayUtils, is an ordinary, non-generic class, it declares no type parameter of its own. Its method first, however, is generic: the angle-bracket **<T>** written just before the return type belongs to the method itself, not to the class. That single method can be called with an array of any reference type, resolving T differently on each call.

This independence is exactly why utility classes across the JDK, java.util.Arrays and java.util.Collections among them, are themselves ordinary classes full of generic static methods, rather than generic classes. There is no meaningful "type" that Arrays or Collections themselves hold, only the individual method calls made against them need a type parameter.

![A non-generic ArrayUtils class containing one generic method first of T array, called once with a String array resolving T to String and once with an Integer array resolving T to Integer](images/generic-methods/1784289251311-166996972.png)

*ArrayUtils itself declares no type parameter; first is generic entirely on its own.*

```java
public class ArrayUtils {
    // ArrayUtils itself is not a generic class
    public static <T> T first(T[] array) {
        return array[0];
    }
}
```

```java
String[] names = {"Amit", "Priya", "Rahul"};
Integer[] scores = {72, 85, 91};

String firstName = ArrayUtils.first(names);   // T resolved to String for this call
Integer firstScore = ArrayUtils.first(scores); // T resolved to Integer for this call
```

> **Static Utility Methods Are the Common Case**
>
> Generic methods are overwhelmingly written as static methods on plain utility classes, exactly like first above. Instance methods can be generic too, but reaching for a static generic method is the far more common pattern for a piece of logic that does not depend on any object's internal state.

---

## 2. Declaring a Generic Method: Syntax

The type parameter section, <T>, is written immediately after the method's modifiers and immediately before its return type. That placement is what actually declares T for this method, everything after it, the return type and every parameter, can then use T as if it were a real, ordinary type name.

Leaving that leading <T> out is not optional shorthand, it is a compile error. Without it, the compiler has no idea what T is supposed to mean, and would look for an actual class named T instead of treating it as a placeholder.

![The generic method syntax broken into pieces: public static, then T in angle brackets declaring the type parameter, then T as the return type, then the method name identity, then T value as the parameter](images/generic-methods/1784289253121-209566911.png)

*The leading angle-bracket section is what declares T; everything to its right is free to use T as an ordinary type.*

```java
// <T>        declares the method's own type parameter, written before the return type
// T          used here as the return type
// identity   the method's name
// (T value)  T used again, this time as a parameter type
public static <T> T identity(T value) {
    return value;
}
```

| Piece | Role |
|---|---|
| <T> | Declares the type parameter, must appear before the return type |
| T (return type) | Says the method returns whatever type T resolves to for this call |
| T (parameter type) | Says the parameter must be exactly that same resolved type |

---

## 3. Type Inference at Call Sites

Calling a generic method almost never requires writing out what T is. The compiler performs **type inference**: it looks at the arguments actually passed at the call site and works out T from them automatically. Calling ArrayUtils.first(names), where names is a String array, is enough information for the compiler to infer T as String without being told.

An **explicit type witness** exists for the rare cases where inference genuinely cannot figure out T on its own, most often when a generic method takes no arguments that mention T at all. The syntax places the type in angle brackets right before the method call, on the object or class the method is invoked against.

![The compiler reading the argument type Integer passed to first, inferring T as Integer, and resolving the method's return type to Integer as a result](images/generic-methods/1784289254594-461837341.png)

*Type inference reads T straight from the argument's declared type, with no need for the caller to spell T out.*

```java
Integer boxed = ArrayUtils.first(new Integer[]{10, 20, 30}); // T inferred as Integer, nothing extra written

// an explicit type witness, rarely needed but always legal
Integer boxedExplicit = ArrayUtils.<Integer>first(new Integer[]{10, 20, 30});
```

> **When Inference Needs Help**
>
> Inference can struggle when a generic method's arguments give no clue about T at all, such as Collections.emptyList(), which takes no arguments. In a context where the target type is not obvious either, the compiler may need an explicit witness, Collections.emptyList(), to know which empty list type to produce.

---

## 4. A Real Example: A Generic swap Method

swap below exchanges two elements of an array in place. Because it accepts a T[] rather than a concrete array type, the exact same method body works for a String array, an Integer array, or any other reference-type array, with no overloads and no casts anywhere in its implementation.

![The swap method exchanging the first and third elements of a String array turning Amit Priya Rahul into Rahul Priya Amit, and exchanging the first two elements of an Integer array turning 72 85 91 into 85 72 91](images/generic-methods/1784289256062-630337940.png)

*One swap method, unmodified, correctly exchanging elements in both a String array and an Integer array.*

```java
public static <T> void swap(T[] array, int i, int j) {
    T temp = array[i];
    array[i] = array[j];
    array[j] = temp;
}
```

```java
import java.util.Arrays;

String[] names = {"Amit", "Priya", "Rahul"};
swap(names, 0, 2);
System.out.println(Arrays.toString(names)); // [Rahul, Priya, Amit]

Integer[] scores = {72, 85, 91};
swap(scores, 0, 1);
System.out.println(Arrays.toString(scores)); // [85, 72, 91]
```

> **You Can Accept a T Array, but You Cannot Create One**
>
> swap accepts a T[] parameter because the caller already built that array with a real, concrete type, String[] or Integer[]. Writing new T[10] inside a generic method to create a brand new array, however, does not compile. Type Parameters, the next topic, explains why, through a rule called type erasure.

---

## 5. A Real Example: A Generic printArray Method

printArray walks any array and prints its contents, using the same for-each pattern this course has relied on since the Enhanced for-each topic. Its only requirement is that T supports being converted to a String for printing, which every Java object does, inherited from Object.toString().

![The printArray method called with a String array printing draft review publish, and called with an Integer array printing 1 2 3](images/generic-methods/1784289257629-757842312.png)

*The identical printArray method handles both a String array and an Integer array without any change to its code.*

```java
public static <T> void printArray(T[] array) {
    for (T item : array) {
        System.out.print(item + " ");
    }
    System.out.println();
}
```

```java
printArray(new String[]{"draft", "review", "publish"}); // draft review publish
printArray(new Integer[]{1, 2, 3});                       // 1 2 3
```

---

## 6. Generic Methods Inside Generic Classes

A method's type parameter and its class's type parameter are entirely separate declarations, even when a generic method lives inside a generic class. This distinction becomes unavoidable with **static** methods: a static method belongs to the class itself, not to any particular object, and Box's class-level T only gets a real meaning once an actual Box object, like Box<String>, is created. A static method has no such object to draw T from, so it cannot use the class's T at all, it must declare its own.

The static factory method of below, added to the Box<T> class from Generic Classes, demonstrates exactly this. It reuses the letter T for readability, but that T is a fresh method-level declaration, unrelated to, and just happening to share a name with, the class's own T.

![Box of T class where the instance method getContent uses the class level T, while the static method of cannot use the class level T and instead declares its own method level T](images/generic-methods/1784289259140-728422624.png)

*A static method inside a generic class cannot reach the class's type parameter; it must declare, and reuses the name T for, its own.*

```java
public class Box<T> {
    private T content;

    public Box(T content) {
        this.content = content;
    }

    public T getContent() {
        return content;
    }

    // static, so it cannot use the class's T, it declares its own instead
    public static <T> Box<T> of(T value) {
        return new Box<>(value);
    }
}
```

```java
Box<String> stringBox = Box.of("Hello Generics"); // T inferred as String
Box<Integer> intBox = Box.of(2024);                // T inferred as Integer
```

| Aspect | Class Type Parameter | Method Type Parameter |
|---|---|---|
| Declared where | Right after the class name | Right before the method's return type |
| Scope | Every field and instance method in the class | Just that one method |
| Usable in a static method | No | Yes, that is exactly what it is for |
| Example | class Box<T> | public static <T> Box<T> of(T value) |

> **Reusing the Letter T Is Just a Naming Choice**
>
> Naming a method's own type parameter T, the same letter Box already uses at the class level, is legal and common, but it is easy to misread as though the method were somehow sharing the class's T. It is not, it is a completely independent declaration that simply reuses a familiar letter.

---

## 7. Key Takeaways

- A method can declare its own type parameter, written as <T> before the return type, entirely independent of whether its enclosing class is generic.
- The syntax public static <T> T methodName(T param) declares T at that leading angle-bracket position, making it available for the return type and every parameter that follows.
- Callers almost never specify T explicitly, the compiler performs type inference from the arguments supplied at the call site; an explicit type witness like ArrayUtils.<Integer>first(...) exists for the rare cases inference cannot resolve alone.
- swap and printArray showed the identical method body working correctly across both a String array and an Integer array, resolving T differently at each call site.
- A static method inside a generic class like Box<T> cannot use the class's own type parameter, since static context exists without any specific instantiation of the class; it must declare its own, as Box.of(T value) does.
- The next topic, Type Parameters, covers naming conventions beyond T, classes that declare more than one type parameter, and type erasure, the rule that explains why a generic method can accept a T array but can never create one internally with new T.
