# Type Parameters

*Java › Generics*

Source: https://algorithmxlr8.io/languages/java/module-13-generics/type-parameters

Generic Classes and Generic Methods both leaned on a single letter, T, without ever explaining why that letter, or what happens when a class genuinely needs more than one placeholder at once. This topic covers both gaps: the **naming conventions** the JDK itself follows, and **multiple type parameters**, using a Pair<K, V> class as the running example.

It also covers the single most misunderstood fact about how generics actually work: **type erasure**. Generics are a compile-time feature only, the type information is stripped out of the compiled bytecode entirely. That single fact explains several rules that otherwise look arbitrary, including why new T() and obj instanceof T, patterns that look completely reasonable to write, simply do not compile.

---

## 1. Naming Conventions: T, E, K, V, N, R

Nothing in the Java language forces a type parameter to be named T. Any legal identifier works, and the compiler treats a type parameter called T exactly the same as one called Whatever. The single uppercase letters seen throughout this module and across the JDK are a **convention**, adopted purely so an unfamiliar generic class or method can be understood at a glance.

Each letter tends to carry a specific meaning by convention: T for a general purpose type, E for a collection element, K and V for a map's key and value together, N for a number, R for a method's result type, and S or U when a third or fourth type parameter is genuinely needed alongside T. Module 12's List<E> and Map<K, V> already followed exactly this convention, without it being named until now.

![Three naming conventions: T for a general purpose type as seen in Box of T, E for a collection element as seen in List of E, and K and V together for a map key and value as seen in Map of K comma V](images/type-parameters/1784289422076-552587632.png)

*Each conventional letter signals what role the type parameter plays, purely by community agreement, not by any compiler rule.*

```java
// following convention, not enforced by the compiler
public class Box<T> { /* T: a general purpose type */ }
public interface MyList<E> { /* E: a collection element */ }
public interface MyMap<K, V> { /* K: a map key, V: a map value */ }
```

| Letter | Conventional Meaning | Typical Example |
|---|---|---|
| T | Type, general purpose placeholder | Box<T> |
| E | Element of a collection | List<E> |
| K | Key of a map | Map<K, V> |
| V | Value of a map | Map<K, V> |
| N | Number | a bounded class such as <N extends Number> |
| R | Result, often a method's return type | <T, R> R transform(T input) |

> **A Convention, Not a Rule**
>
> Naming a type parameter String or int is perfectly legal Java and will compile without complaint, it is simply confusing to read, since it looks like the class or method is referring to the real java.lang.String type. Following the single uppercase letter convention costs nothing and keeps generic code readable for everyone after it.

---

## 2. Multiple Type Parameters: class Pair

A class is not limited to one type parameter. Declaring more than one is simply a comma-separated list inside the same angle brackets, each name introducing its own independent placeholder. **Pair<K, V>** below holds exactly two values, a key and a value, each with its own type resolved separately at instantiation.

Inside the class body, K and V behave precisely like the single T from Generic Classes did, each one can be used as a field type, a constructor parameter, or a method's parameter and return type, just now there are two independent placeholders active at once instead of one.

![A generic class Pair of K comma V with a field of type K named key, a field of type V named value, a getKey method returning K, and a getValue method returning V](images/type-parameters/1784289423935-735675470.png)

*K and V are two entirely independent type parameters, each governing a different field and its matching getter.*

```java
public class Pair<K, V> {
    private final K key;
    private final V value;

    public Pair(K key, V value) {
        this.key = key;
        this.value = value;
    }

    public K getKey() {
        return key;
    }

    public V getValue() {
        return value;
    }

    @Override
    public String toString() {
        return key + " maps to " + value;
    }
}
```

---

## 3. Instantiating Pair With Different Type Combinations

Just as Box<String> and Box<Integer> were two instantiations of the same class in Generic Classes, Pair<K, V> can be instantiated with any combination of two types, and the two do not need to match each other at all. A Pair<String, Integer> pairs a String key with an Integer value, while a Pair<String, String> pairs two Strings together instead.

This exact two-type-parameter shape is not unique to a hand-written Pair class either. Module 12's HashMap<K, V> exposes its entries as **Map.Entry<K, V>** objects when iterated, which is the JDK's own built-in equivalent of the Pair class written here, down to the identical K and V naming.

![The same Pair of K comma V definition instantiated once as Pair of String comma Integer, holding a String key and Integer value, and once as Pair of String comma String, holding two String values](images/type-parameters/1784289425425-962775204.png)

*K and V resolve completely independently at each instantiation, so the two type arguments never need to match.*

```java
Pair<String, Integer> studentScore = new Pair<>("Amit", 91);
Pair<String, String> nameEmail = new Pair<>("Priya", "priya@example.com");

System.out.println(studentScore); // Amit maps to 91
System.out.println(nameEmail);    // Priya maps to priya@example.com
```

```java
import java.util.Map;

Map<String, Integer> scores = Map.of("Amit", 91, "Priya", 85);
for (Map.Entry<String, Integer> entry : scores.entrySet()) {
    System.out.println(entry.getKey() + " scored " + entry.getValue());
}
```

---

## 4. What Type Erasure Actually Means

Every example so far has treated Box<String> and Box<Integer> as though they were genuinely different types while the program runs. They are not. The compiler uses the type argument only while checking the source code, then, when generating the compiled .class file, strips the type parameter out entirely and replaces it with Object, a process called **type erasure**. At runtime, there is only ever one Box class, with no memory of whether a particular Box object was ever created as a Box<String> or a Box<Integer>.

Erasure exists mainly for a practical reason: generics were added to Java in version 5, years after the language and its bytecode format already existed, and erasing generic type information kept newly compiled generic code binary-compatible with the older, non-generic .class files already running in production everywhere.

![At compile time Box of String and Box of Integer are checked as distinct types, but after erasure only one Box class exists at runtime that internally uses Object, so both getClass calls return the identical class object](images/type-parameters/1784289426903-433478969.png)

*The compiler enforces the type distinction while checking source code, but erases it before the class file is generated, leaving one class at runtime.*

```java
Box<String> stringBox = new Box<>("hello");
Box<Integer> intBox = new Box<>(42);

System.out.println(stringBox.getClass() == intBox.getClass()); // true, both are just Box.class
```

> **Erasure Blocks Overloading by Type Parameter Alone**
>
> Two methods that differ only in their generic type argument compile to the identical erased signature, so they cannot be overloaded together. void process(List input) and void process(List input) in the same class fail to compile, with the error that they have the same erasure.

---

## 5. What You Cannot Do Because of Erasure

Once T no longer exists at runtime, several patterns that look completely reasonable to write turn out to be impossible. **new T()** cannot compile inside a generic class or method, because creating an object requires the JVM to know which constructor to call, and after erasure there is no T left to look one up for. **obj instanceof T** cannot compile either, for the identical reason, instanceof needs a real, reified type to check against at runtime, and T is not one anymore by the time the program runs.

Creating a new array of the type parameter, **new T[size]**, fails for the same underlying reason, which is exactly the restriction the Generic Methods topic flagged earlier without fully explaining: an array needs to know its real component type at runtime to enforce type safety on every future write to it, and a bare T provides no such thing once it has been erased.

![A generic method with type parameter T where creating new T, checking obj instanceof T, and creating a new T array of size 10 are all blocked at compile time, while accepting a T parameter passed in by the caller is allowed](images/type-parameters/1784289428391-522385849.png)

*Everything erasure blocks needs runtime information about T; accepting a value the caller already built with a real type is always fine.*

```java
public class Container<T> {
    private T value;

    public void create() {
        // value = new T(); // does not compile, no way to call an unknown constructor at runtime
    }

    public boolean isMatch(Object obj) {
        // return obj instanceof T; // does not compile, T does not exist at runtime
        return obj instanceof Object; // only a check against Object is possible here
    }

    public T[] createArray(int size) {
        // return new T[size]; // does not compile, generic array creation is illegal
        return null; // a real workaround needs a different approach, covered next
    }
}
```

> **The Array Restriction Was Foreshadowed**
>
> Generic Methods noted that swap could accept a T array parameter but could never create one internally with new T[]. This is the exact rule behind that restriction: the array's component type must be known at runtime, and erasure guarantees T alone is not.

---

## 6. Workarounds When You Need Runtime Type Information

When a piece of generic code genuinely needs to know the real type at runtime, such as constructing a new instance, the standard workaround is to have the caller pass that type explicitly, as a **Class<T> token**, alongside the normal type parameter. createInstance below accepts exactly such a token and uses reflection to construct a real object from it, sidestepping the new T() restriction entirely.

This works because Class<T> is a genuinely different object for every real type, String.class and Integer.class are two distinct objects the JVM keeps around at runtime, unlike the type parameter T itself, which erasure removes. Passing that object explicitly hands the method the one piece of runtime type information erasure otherwise throws away.

![A caller passing String.class as a Class of T token into a factory method, which receives it as Class of T clazz and calls clazz.getDeclaredConstructor().newInstance() to construct a real String object at runtime](images/type-parameters/1784289429860-694564981.png)

*A Class token supplies, explicitly and at runtime, the exact type information that erasure removes from T itself.*

```java
public static <T> T createInstance(Class<T> clazz) throws ReflectiveOperationException {
    return clazz.getDeclaredConstructor().newInstance();
}
```

```java
String created = createInstance(String.class); // works, backed by real reflection at runtime
```

| Expression | Compiles |
|---|---|
| obj instanceof List<?> | Yes |
| obj instanceof List<String> | No when obj is an Object, because the type argument is erased and cannot be checked at runtime. Java 16 and later accept it only when the compiler can prove the cast is safe, for example when obj is already a Collection<String> |
| new List<?>[10] | Yes, an unbounded wildcard array is allowed |
| new List<String>[10] | No, generic array creation with a concrete type argument is illegal |

> **Reflection Comes With Its Own Costs**
>
> getDeclaredConstructor().newInstance() throws a checked ReflectiveOperationException that callers must handle, and it bypasses some compile-time checks entirely. It is a genuine escape hatch for the rare case erasure blocks, not a pattern to reach for by default in ordinary generic code.

---

## 7. Key Takeaways

- Type parameter letters like T, E, K, V, N, and R are a naming convention, not a compiler rule, but following them keeps generic code readable, exactly as Module 12's List<E> and Map<K, V> already did.
- A class can declare more than one type parameter as a comma-separated list, as Pair<K, V> demonstrates, with each placeholder resolved completely independently at instantiation.
- Generics exist only at compile time. The compiler checks every generic usage against its declared type, then erases the type parameters from the compiled bytecode, a process called type erasure.
- Erasure is why new T(), obj instanceof T, and new T[size] all fail to compile inside generic code, since no information about T survives into the running program.
- Erasure also blocks overloading two methods that differ only by their generic type argument, since both erase to the identical method signature.
- When runtime type information is genuinely needed, passing an explicit Class<T> token, as createInstance(Class<T> clazz) does, is the standard workaround; Wildcards, the next topic, covers the question mark syntax this same erased type system relies on.
