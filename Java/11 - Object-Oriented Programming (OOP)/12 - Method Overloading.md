# Method Overloading

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/method-overloading

Java lets more than one method in the same class share the exact same name, as long as their parameter lists are different enough for the compiler to tell them apart. This is called **method overloading**, and it is one of the most heavily used features in the entire standard library, System.out.println itself has more than ten overloads.  
This topic covers what makes an overload valid, how the compiler decides which overload a given call actually means, and the specific order Java follows when more than one overload could technically match.

---

## 1. What Is Method Overloading?

**Method overloading** is declaring two or more methods in the same class with the identical name, but a different **parameter list**, meaning a different number of parameters, different parameter types, or both. Each overload is really a completely separate method as far as the compiler is concerned, they just happen to share a name for the convenience of whoever is calling them.

![Three separate add methods all share the name add but differ in their parameter lists](images/method-overloading/1784221381328-417716822.png)

*These are three distinct methods. They share a name purely for the caller's convenience: whichever shape of data you have, there is an add that fits it.*

```java
public class MathTools {

    public static int add(int a, int b) {
        return a + b;
    }

    public static int add(int a, int b, int c) {
        return a + b + c;
    }

    public static double add(double a, double b) {
        return a + b;
    }

    public static void main(String[] args) {
        System.out.println(add(2, 3));       // uses the two-int version
        System.out.println(add(2, 3, 4));     // uses the three-int version
        System.out.println(add(2.5, 3.5));    // uses the double version
    }
}
```

> **The return type alone does not count**
>
> Two methods with the same name and the exact same parameter list, differing only in return type, are not a valid overload. The compiler cannot tell them apart from a call site alone, and this will fail to compile, complaining that the method is already defined.

---

## 2. What Makes an Overload Valid

For the compiler to accept two same-named methods as distinct overloads, their parameter lists must differ in at least one of these ways: a different number of parameters, or the same number of parameters with at least one differing type, or the same number and types but in a genuinely different order.

| Change Between Two Methods Named process | Valid Overload? |
|---|---|
| process(int x) and process(int x, int y) | Yes, different parameter count. |
| process(int x) and process(double x) | Yes, different parameter type. |
| process(int x, String y) and process(String x, int y) | Yes, same types but different order. |
| process(int x) and process(int y) | No, the parameter name does not matter to the compiler at all. |
| int process(int x) and String process(int x) | No, differing only in return type is not enough. |

```java
public class Formatter {

    public static String format(int value) {
        return "int: " + value;
    }

    public static String format(int value, String label) {
        return label + ": " + value;
    }

    public static String format(String value, int repeatCount) {
        return value.repeat(repeatCount);
    }
}
```

---

## 3. Overload Resolution Happens at Compile Time

Deciding which overload a given call actually means is entirely a job the **compiler** does, once, while building your .class file, based only on the number and types of the arguments visible in the source code at that call site. This is called **static binding** or **compile-time polymorphism**: by the time your program is actually running, that decision has already been permanently made and baked into the bytecode.

![The compiler examines the argument types at each call site and permanently selects one specific overload before the program ever runs](images/method-overloading/1784221383399-748254270.png)

*This selection is fixed at compile time. There is no runtime lookup happening each time the method is called, the choice was already made when the code was compiled.*

> **Contrast this with overriding**
>
> Overload resolution (same class, same name, different parameters, decided at compile time) is a different mechanism from method overriding (a subclass replacing a parent's method, resolved at runtime based on the actual object type). Overriding gets its own topic later in this course, but it is worth knowing early that these two similar-sounding words describe genuinely different features.

---

## 4. Resolution Order: Widening, Boxing, and Varargs

When a call could technically match more than one overload, Java does not choose arbitrarily. It searches through a strict, ordered sequence of matching strategies and stops at the very first one that finds any applicable overload, never mixing strategies from different steps in the same search.

![The compiler tries an exact type match first, then widening, then autoboxing, and only then varargs as a last resort](images/method-overloading/1784221385665-705144093.png)

*Each step is tried in full before moving to the next. If step one finds a matching overload, steps two through four are never even considered.*

1. **Exact match**: an overload whose parameter types exactly match the argument types, with zero conversion needed, always wins first.
2. **Widening**: if no exact match exists, Java looks for an overload reachable by widening a primitive, such as int automatically becoming long or double, with no data loss.
3. **Autoboxing**: if widening finds nothing, Java considers wrapping a primitive into its object wrapper, such as int becoming Integer, or the reverse.
4. **Varargs**: only as an absolute last resort, if nothing above matches, Java considers a varargs overload, which can accept any number of trailing arguments of a given type.

```java
public class Overloads {

    public static void show(long x) { System.out.println("long: " + x); }
    public static void show(Integer x) { System.out.println("Integer: " + x); }
    public static void show(int... x) { System.out.println("varargs"); }

    public static void main(String[] args) {
        show(5); // prints "long: 5"
        // int 5 widens to long before it is ever considered for
        // boxing to Integer or matching the varargs overload
    }
}
```

> **When two paths tie, the call is ambiguous**
>
> If a call could match two different overloads through the same resolution step, for example an int argument that widens equally validly to both a long-taking overload and a double-taking overload declared side by side with no closer option, the compiler cannot silently guess. It refuses to compile and reports the call as **ambiguous**.

![An int argument can widen to either long or double equally validly, so the compiler cannot pick one and reports an error](images/method-overloading/1784221389161-301148981.png)

*Ambiguity errors happen precisely because the compiler refuses to guess when two overloads are equally good candidates at the same resolution step.*

---

## 5. A Real Example: println's Many Overloads

**System.out.println** is overloaded more than a dozen times in the standard library, once for each primitive type, once for String, once for Object, and more. This is exactly why you can hand println an int, a double, a boolean, or a String, and it always prints something sensible: you are not calling one flexible method, you are calling a different, specifically matched overload every time.

![println has separate overloads for int, String, and boolean, and the compiler picks the matching one for each call](images/method-overloading/1784221387314-224005723.png)

*Every call to println at compile time resolves to one specific overload, chosen based on the type of whatever you passed in.*

```java
public class PrintlnDemo {
    public static void main(String[] args) {
        System.out.println(42);        // resolves to println(int)
        System.out.println("hello");   // resolves to println(String)
        System.out.println(true);      // resolves to println(boolean)
        System.out.println(3.14);      // resolves to println(double)
    }
}
```

---

## 6. Common Mistakes with Overloading

- **Assuming return type alone can distinguish two overloads**: it cannot, the parameter list must differ.
- **Passing null to an ambiguous overload set**: if two overloads both accept object types (like String and StringBuilder) and neither is a subtype of the other, passing null directly is ambiguous and fails to compile.
- **Expecting overload resolution to happen at runtime based on the actual object**: resolution uses the declared, compile-time type of the argument expression, not whatever the object turns out to be while running.
- **Overloading too aggressively for unrelated behavior**: overloads should represent the same conceptual operation on different data shapes, not unrelated behavior that happens to share a name.

---

## 7. Key Takeaways

- Method overloading is declaring multiple methods with the same name in the same class, distinguished only by their parameter lists.
- Return type alone is never enough to make two methods valid overloads of each other.
- Which overload a call resolves to is decided by the compiler, once, at compile time, based on the argument types visible in the source.
- When more than one overload could match, Java tries exact match first, then widening, then autoboxing, then varargs, stopping at the first step that finds a match.
- If a call is equally valid under two overloads at the same resolution step, the compiler reports an ambiguous method call error rather than guessing.
- System.out.println is a real, everyday example of heavy overloading, with a distinct overload for each primitive type plus String and Object.
