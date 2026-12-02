# Wildcards

*Java › Generics*

Source: https://algorithmxlr8.io/languages/java/module-13-generics/wildcards

Type Parameters already used List<?> once, in a table comparing what erasure allows, without ever explaining what that question mark actually is. Every generic type seen since Generic Classes has used a named placeholder, T, K, or V, standing for one specific, if unknown, type. The **? wildcard** is different: it stands for some completely unrelated, genuinely unknown type, used only at the point a generic type is referenced, never declared the way a class or method declares its own type parameter.

This topic covers the three forms a wildcard can take, unbounded, upper-bounded, and lower-bounded, and the rule of thumb, **PECS**, that governs which one fits a given method parameter. The closing example is the real signature of a method from java.util.Collections itself, built entirely from the two bounded forms this topic introduces.

---

## 1. The ? Wildcard: A Different Kind of Type Argument

Arrays and generic collections behave very differently when it comes to substitutability. An array of String can be assigned to a variable of type Object array, because arrays in Java are **covariant**, the language allows a more specific array type to stand in for a more general one, checking the substitution at runtime instead of compile time. Generic types made a different, stricter choice: List<String> is **not** a List<Object>, generics are **invariant**, and assigning one to the other is a straight compile error.

That strictness is exactly what motivated the wildcard. Without it, a method wanting to accept "a list of anything" would have no legal way to say so, List<Object> will not accept a List<String> argument, and writing a separate overload for every possible element type is not realistic. The question mark exists to fill precisely that gap.

```java
import java.util.ArrayList;
import java.util.List;

String[] stringArray = new String[3];
Object[] objectArray = stringArray; // legal, arrays are covariant
objectArray[0] = 42; // compiles, but throws ArrayStoreException at runtime

List<String> names = new ArrayList<>();
List<Object> objects = names; // does not compile at all, generics are invariant
```

| Feature | Arrays | Generic Types |
|---|---|---|
| String[] assignable to Object[] | Yes | List<String> assignable to List<Object>: No |
| When a type mismatch is caught | At runtime, as ArrayStoreException | At compile time |
| How to accept "any element type" | Not needed, covariance already allows it | Requires a wildcard, List<?> |

---

## 2. Unbounded Wildcards: List

The simplest wildcard form, **List<?>**, reads as "a list of some unknown type." It accepts a List<String>, a List<Integer>, or a list of any other type, all through the same method signature. This is the right tool whenever a method genuinely does not care what the element type is, such as reporting how many elements a list holds, since list.size() needs no knowledge of T at all.

List<?> is not the same thing as a raw, un-parameterized List. It is fully type-checked, the compiler still tracks that some specific, if unnamed, type is involved, it simply refuses to let the caller add anything into the list except null, since it cannot verify any other value matches the list's real, hidden type.

![A printSize method taking a List of unknown type, called once with a List of String and once with a List of Integer, both printing their size through the identical method](images/wildcards/1784289608659-665868091.png)

*An unbounded wildcard accepts a list of any element type, as long as the method never needs to know what that type actually is.*

```java
import java.util.ArrayList;
import java.util.List;

public static void printSize(List<?> list) {
    System.out.println("Size: " + list.size());
}

// called with completely different element types, both are accepted
printSize(new ArrayList<String>());
printSize(new ArrayList<Integer>());
```

> **List Is the Type-Safe Alternative to a Raw List**
>
> A raw List, written without any angle brackets at all, loses type checking entirely and produces unchecked warnings, the exact problem Generic Classes opened with. List keeps full compiler checking in place while still accepting any element type, making it the correct modern replacement anywhere a raw type might once have been reached for.

---

## 3. Upper-Bounded Wildcards: ? extends T

**? extends Number** reads as "some unknown subtype of Number." It is more specific than an unbounded wildcard, promising the compiler that whatever the real type turns out to be, it is at least a Number, or Number itself. That promise is enough to safely read every element out of the list and treat it as a Number, which is exactly what sum below does, without ever knowing the exact subtype.

The promise only runs one direction. Because the compiler does not know the precise subtype, only that it is some subtype of Number, it cannot verify that an Integer, or any other value, is safe to insert. Adding anything into a List<? extends Number> is a compile error, aside from null. A parameter shaped this way is called a **producer**: a source the method reads values out of, never a destination it writes into.

![A List of question mark extends Number allowing every element to be read out safely as a Number, while adding a new element into the list is blocked at compile time](images/wildcards/1784289610422-131553989.png)

*An upper-bounded wildcard is safe to read from as its bound, Number here, but unsafe to add anything into.*

```java
import java.util.List;

public static double sum(List<? extends Number> numbers) {
    double total = 0;
    for (Number n : numbers) {
        total += n.doubleValue();
    }
    // numbers.add(5); // does not compile, the real element type is unknown
    return total;
}

List<Integer> ints = List.of(1, 2, 3);
List<Double> doubles = List.of(1.5, 2.5);

System.out.println(sum(ints));    // 6.0
System.out.println(sum(doubles)); // 4.0
```

> **sum Accepts Both Lists Through One Signature**
>
> Without the wildcard, sum would need to accept exactly List, and neither List nor List would be accepted, since generics are invariant, as section 1 showed. ? extends Number is what makes both calls legal through a single method.

---

## 4. Lower-Bounded Wildcards: ? super T

**? super Integer** reads as "some unknown supertype of Integer," the mirror image of the upper bound. It promises that whatever the real type is, an Integer is guaranteed to fit into it safely, since every supertype of Integer, Number, Object, or Integer itself, can legally hold one. That promise runs the opposite direction from ? extends: adding an Integer in is always safe, but reading an element back out only ever gives Object, since the compiler has no idea how much more specific the real type actually is.

A parameter shaped this way is called a **consumer**: a destination the method writes values into, not a source it reads from. addNumbers below can accept a List<Number> or a List<Object> through the identical signature, since both are legal supertypes of Integer.

![A List of question mark super Integer allowing an Integer to be added in safely, while reading an element back out only ever produces an Object](images/wildcards/1784289611957-945115266.png)

*A lower-bounded wildcard is safe to add its bound, Integer here, into, but reading only ever yields Object back.*

```java
import java.util.ArrayList;
import java.util.List;

public static void addNumbers(List<? super Integer> list) {
    list.add(1);
    list.add(2);
    list.add(3);
    // Integer first = list.get(0); // does not compile, only Object is guaranteed
}

List<Number> numbers = new ArrayList<>();
addNumbers(numbers); // works, Number is a supertype of Integer

List<Object> objects = new ArrayList<>();
addNumbers(objects); // works too, Object is a supertype of Integer
```

> **Only Object Comes Back Out**
>
> Even though the list passed to addNumbers might really be a List, the compiler only guarantees List holds something at least as general as Integer's supertypes. Reading an element back out is only ever typed as Object, which is why this form is reached for when writing matters and reading does not.

---

## 5. The PECS Principle: Producer Extends, Consumer Super

Sections 3 and 4 already demonstrated the pattern; **PECS** is just the name for it, a mnemonic from Joshua Bloch's Effective Java: if a parameter is a **producer**, something the method only reads values out of, use extends. If it is a **consumer**, something the method only writes values into, use super. A parameter the method both reads from and writes to should use a plain, unbounded type parameter instead, not a wildcard at all.

![The PECS mnemonic showing a producer, something read from, paired with extends, and a consumer, something written into, paired with super](images/wildcards/1784289613610-201639043.png)

*PECS reduces the choice between extends and super to a single question: does this parameter supply values, or receive them.*

| Wildcard Form | Reading Elements Out | Adding Elements In |
|---|---|---|
| ? extends T (Producer) | Yes, as T | No, except null |
| ? super T (Consumer) | Only as Object | Yes, accepts T and its subtypes |
| Plain T, no wildcard | Yes, as T | Yes, accepts T |

---

## 6. A Real Example: A Generic copy Method Using PECS

copy below moves every element from one list into another, and it needs both bounded forms at once: src is read from, never written to, making it a producer that should use extends, while dest is written to, never read from, making it a consumer that should use super. Applying PECS to each parameter independently produces exactly the signature below.

This is not a simplified teaching example, it is the actual signature of **java.util.Collections.copy** in the JDK itself, down to the parameter names. Seeing it built from scratch here makes that real method signature, and any other JDK method shaped like it, immediately legible.

![A copy method where src, typed as List of question mark extends T, a producer, is read from element by element, and dest, typed as List of question mark super T, a consumer, is written into with each element](images/wildcards/1784289615072-370824529.png)

*src supplies elements as a producer using extends, dest receives them as a consumer using super, exactly the pattern PECS predicts.*

```java
import java.util.ArrayList;
import java.util.List;

public static <T> void copy(List<? super T> dest, List<? extends T> src) {
    for (T item : src) {
        dest.add(item);
    }
}

List<Integer> ints = List.of(1, 2, 3);
List<Number> numbers = new ArrayList<>();

copy(numbers, ints); // dest is List<Number>, src is List<Integer>
System.out.println(numbers); // [1, 2, 3]
```

> **Why copy Still Needs Its Own T**
>
> copy declares its own method-level T, the way Generic Methods covered, precisely so both wildcards can be tied back to the same underlying type. Without that shared T, there would be no way to guarantee dest can legally hold whatever src produces.

---

## 7. Wildcard vs Concrete Type Parameter: When to Use Which

A wildcard fits a parameter the method touches only once, in only one direction, reading or writing, with no need to relate that type to anything else in the method. printSize from section 2 is exactly this shape: it reads a size and nothing more, so List<?> is enough.

A concrete type parameter is required the moment a method needs to remember a type and reuse it, most obviously when it both reads a value out and writes a value back in at the same position. swap, from Generic Methods, is exactly this shape: it reads array[i], and must be allowed to write that exact same value into array[j]. A wildcard cannot express that guarantee, since the compiler treats every ? as potentially a different unknown type each time it is mentioned, a restriction known as wildcard capture, so swap genuinely needs its own T.

![swap needing to read and write back the identical type, requiring a concrete type parameter T, contrasted with printSize only reading a size with no relationship to anything else, which fits an unbounded wildcard instead](images/wildcards/1784289616608-61652706.png)

*A method that must relate a value read out to a value written back in needs a concrete type parameter; one that touches the type only once in one direction fits a wildcard.*

| Situation | Recommended Form |
|---|---|
| Reading elements only, treating them as some common supertype | ? extends T |
| Writing elements only, from a known source type | ? super T |
| No relationship between the element type and anything else in the method | Unbounded ? |
| Need to remember or relate the type across parameters or the return value | A concrete type parameter T |

---

## 8. Key Takeaways

- ? is a wildcard standing for some unknown type at a usage site, distinct from a type parameter like T, which names and holds onto a specific unknown type for reuse across an entire class or method.
- List<?> is a type-safe unbounded wildcard accepting a list of any element type; unlike a raw List, it still forbids adding anything into the list except null.
- ? extends T makes a parameter a producer, safe to read as T but unsafe to add into; ? super T makes it a consumer, safe to add T into but only readable as Object.
- PECS, Producer Extends Consumer Super, is the rule of thumb behind both forms; the real JDK method Collections.copy(List dest, List src) applies exactly this pattern.
- Reach for a wildcard when a method touches a generic parameter only once in one direction with no relationship to the rest of the signature; reach for a concrete type parameter T, as swap in Generic Methods did, when the method must read a value out and write that same value back in.
- The next topic, Bounded Generics, applies this same extends syntax to a type parameter's own declaration, restricting what a class or method's T is allowed to be, rather than restricting a wildcard used at one call site.
