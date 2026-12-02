# Bounded Generics

*Java › Generics*

Source: https://algorithmxlr8.io/languages/java/module-13-generics/bounded-generics

Every generic class and method built across this module so far, Box<T>, SimpleStack<T>, swap, Pair<K, V>, has left T completely open: any reference type at all is accepted. That openness has a real cost, covered directly in this closing topic: a plain T is only ever guaranteed to be a subtype of Object, so the compiler will not allow calling anything more specific than toString(), equals(), or hashCode() on it.

**Bounded type parameters** fix this by narrowing what T is allowed to be, right at the point it is declared, in exchange for unlocking whatever methods that narrower type guarantees. This topic builds that idea up from the compile error it solves, through a single bound, through multiple bounds at once, and closes by drawing a clean line between a bounded type parameter and the bounded wildcard the previous topic already introduced.

---

## 1. Why Plain T Isn't Enough: The Problem Bounded Types Solve

Consider trying to write a generic max method that returns the larger of two values, using a plain, unbounded <T>. The obvious implementation would call a.compareTo(b) to decide which one is bigger, the same compareTo method Comparator and Comparable relied on throughout Module 12. That call simply does not compile. A plain T is only known to the compiler as some subtype of Object, and Object declares no compareTo method at all, so the compiler has no way to know the call is even legal.

This is the exact same category of problem Generic Classes opened with, a capability the code needs that the compiler cannot verify ahead of time, just showing up one level deeper, inside a generic method body instead of at a collection's call site.

```java
public static <T> T max(T a, T b) {
    // return a.compareTo(b) > 0 ? a : b; // does not compile, Object has no compareTo method
    return null; // no real implementation is possible with a plain, unbounded T
}
```

| Capability | Unbounded T | T extends Comparable<T> |
|---|---|---|
| Methods callable on a T value | Only Object's methods: toString, equals, hashCode | Object's methods, plus compareTo |
| Can compare two T values directly | No, compile error | Yes |

---

## 2. Bounded Type Parameters: 

A **bounded type parameter** restricts what T is allowed to be, written directly at the declaration using the extends keyword: <T extends Number> means T must be Number itself, or any subtype of it, Integer, Double, Long, and so on. The compiler checks this bound at every single instantiation, rejecting NumericBox<String> outright, since String is not a Number, long before the program ever runs.

NumericBox below declares exactly this bound. Nothing about its shape looks different from Box<T> back in Generic Classes, one field, a constructor, a getter, the only change is the bound attached to T itself in the class declaration.

![A class NumericBox of T extends Number accepting NumericBox of Integer and NumericBox of Double as legal, while NumericBox of String is blocked at compile time](images/bounded-generics/1784289778404-626467549.png)

*The bound is checked at every instantiation site, accepting any subtype of Number and rejecting everything else before the program runs.*

```java
public class NumericBox<T extends Number> {
    private T value;

    public NumericBox(T value) {
        this.value = value;
    }

    public T getValue() {
        return value;
    }
}

NumericBox<Integer> intBox = new NumericBox<>(42);     // legal, Integer is a Number
NumericBox<Double> doubleBox = new NumericBox<>(3.14); // legal, Double is a Number

// NumericBox<String> stringBox = new NumericBox<>("oops"); // does not compile, String is not a Number
```

> **extends Covers Interfaces Too**
>
> The keyword extends is used for a bound even when the bound is an interface, such as Comparable, not just for an actual class like Number. Java does not use implements in this position at all, extends is reused for both cases whenever it introduces a type parameter's bound.

---

## 3. Calling Bound Methods Inside the Generic Class or Method

This is the entire payoff of adding the bound: once the compiler knows T is guaranteed to be at least a Number, it allows calling any method Number declares, doubleValue(), intValue(), longValue(), directly on a T value inside the class body. None of that would compile against a plain, unbounded T, which the compiler only trusts as far as Object.

asDouble below, added to NumericBox, demonstrates exactly this: value.doubleValue() compiles cleanly, purely because the class declared <T extends Number> rather than a bare <T>.

![T bound to extend Number lets the compiler know T has doubleValue and intValue, so value.doubleValue() compiles inside the class, while a plain unbounded T only has Object's methods and the same call would not compile](images/bounded-generics/1784289780322-827215959.png)

*The bound is a promise the compiler both enforces at instantiation and trusts inside the class body, unlocking the bound type's own methods on T.*

```java
// added to NumericBox<T extends Number> from the previous section
public double asDouble() {
    return value.doubleValue(); // legal, every Number guarantees doubleValue, thanks to the bound
}

// compare: with a plain, unbounded T, this could never compile
// public double asDoubleUnbounded() {
//     return value.doubleValue(); // would not compile, Object has no doubleValue method
// }
```

| Bound | Methods Now Callable on T |
|---|---|
| T extends Number | intValue, doubleValue, longValue, and Number's other methods |
| T extends Comparable<T> | compareTo |
| T extends Number & Comparable<T> | Both groups above, at once |

> **The Bound Is Checked, Not Assumed**
>
> Nothing about this is unsafe. Every call site that supplies a type argument for T is checked against the bound at compile time, so by the time the class body calls value.doubleValue(), the compiler has already guaranteed no other type could have gotten in.

---

## 4. A Real Example: A Generic max() Method Requiring Comparable

Section 1's broken max method is fixable with exactly this technique. Bounding T with <T extends Comparable<T>> tells the compiler that whatever type is supplied for T is guaranteed to implement Comparable<T>, which is precisely what makes a.compareTo(b) legal inside the method body.

Integer and String both already implement Comparable in the JDK, which is why max works unmodified against either one below, resolving T differently on each call the same way the generic methods from earlier in this module did.

![A max method bound as T extends Comparable of T, called once with two Integers 15 and 42 returning 42, and once with two Strings banana and apple returning banana](images/bounded-generics/1784289781880-995160407.png)

*The same bounded max method compares Integers and Strings correctly, since both already implement Comparable.*

```java
public static <T extends Comparable<T>> T max(T a, T b) {
    return a.compareTo(b) > 0 ? a : b;
}

System.out.println(max(15, 42));            // 42
System.out.println(max("banana", "apple"));  // banana
```

> **This Mirrors a Real JDK Method**
>
> java.util.Collections.max requires the elements of the collection it is given to implement Comparable, the exact same requirement expressed here directly as a bound on max's own type parameter.

---

## 5. Multiple Bounds:  & Serializable>

A type parameter is not limited to a single bound. Writing more than one, joined with **&**, requires T to satisfy every listed bound simultaneously: <T extends Comparable<T> & Serializable> means T must implement both Comparable<T> and Serializable at once, and the compiler now allows calling methods guaranteed by either bound inside the method body.

There is one ordering rule worth knowing: if one of the bounds is an actual class rather than an interface, that class bound must be listed first, with any interface bounds following after it. Java allows extending at most one class, so putting it anywhere but first is a compile error.

![A type parameter T required to satisfy both Comparable of T and Serializable at the same time, with both bounds required together rather than either one alone](images/bounded-generics/1784289783358-911836477.png)

*Multiple bounds joined with an ampersand require every listed bound to hold at once, not just one of them.*

```java
import java.io.Serializable;

public static <T extends Comparable<T> & Serializable> T maxSerializable(T a, T b) {
    T result = a.compareTo(b) > 0 ? a : b;
    return result; // safe to serialize too, Serializable is guaranteed by the bound
}

Integer winner = maxSerializable(15, 42); // Integer satisfies both Comparable<Integer> and Serializable
```

> **Class Bound First, Interfaces After**
>
> <T extends Number & Comparable<T>> is legal, Number is a class and is listed first. <T extends Comparable<T> & Number> is not, since Number, the class bound, would then be listed after an interface bound. This ordering is enforced strictly by the compiler.

---

## 6. A Real Example: A Generic Statistics Container

Statistics below combines everything this topic has built: a bounded class type parameter, <T extends Number>, an internal ArrayList<T> exactly like SimpleStack<T> used back in Generic Classes, and a method body that calls doubleValue() on every stored value, made legal purely by the Number bound the class declares.

Nothing here is possible with a plain, unbounded T. Without the bound, average would face the identical compile error section 1 opened with, unable to call any method more specific than Object's on the values it stores.

![A Statistics class bound as T extends Number, backed internally by an ArrayList of T, where average calls doubleValue on each stored value, shown holding Integers 10, 20, and 30 and returning an average of 20.0](images/bounded-generics/1784289784896-426734981.png)

*Statistics combines a bounded class parameter with an internal ArrayList, computing a genuinely numeric average across any Number subtype.*

```java
import java.util.ArrayList;
import java.util.List;

public class Statistics<T extends Number> {
    private final List<T> values = new ArrayList<>();

    public void add(T value) {
        values.add(value);
    }

    public double average() {
        double sum = 0;
        for (T value : values) {
            sum += value.doubleValue(); // legal because of the Number bound
        }
        return values.isEmpty() ? 0 : sum / values.size();
    }
}

Statistics<Integer> stats = new Statistics<>();
stats.add(10);
stats.add(20);
stats.add(30);

System.out.println(stats.average()); // 20.0
```

---

## 7. Bounded Generics vs Bounded Wildcards

Wildcards already introduced <? extends Number>, and it is worth being precise about how that relates to <T extends Number> from this topic, since both share the word extends but solve different problems. A bounded type parameter is **named** and declared once, at the top of a class or method, then reusable everywhere inside it, including as a meaningful return type, exactly what let max return the same T type it compared. A bounded wildcard has no name at all, it restricts a single parameter or variable's type at the one place it is written, and cannot be referred to again anywhere else in the same signature.

That difference is exactly why sum(List<? extends Number> numbers) from Wildcards could not have returned T even if it wanted to, there is no name to return, while max(T a, T b) here genuinely can, since T was declared and is available throughout the method's entire signature.

![T extends Number written in a declaration is named and reusable as the return type or elsewhere, while List of question mark extends Number written at a usage site is anonymous and cannot be reused or returned by name](images/bounded-generics/1784289786521-300467346.png)

*A bounded type parameter is named and reusable across an entire declaration; a bounded wildcard restricts only the one usage site where it is written.*

| Aspect | Bounded Type Parameter | Bounded Wildcard |
|---|---|---|
| Written where | A class or method declaration | A single parameter or variable's type |
| Named and reusable | Yes, as T elsewhere in the same declaration | No, anonymous at that one usage site |
| Useful as a return type | Yes, returns the exact bound-satisfying type | Not usefully, a wildcard makes a poor return type |
| Example | T extends Number | List<? extends Number> |

> **Choosing Between Them**
>
> Reach for a bounded type parameter, T extends Number, when the type needs to be named and reused, as a return type, across multiple parameters, or as a field, the way Statistics did. Reach for a bounded wildcard, List, when a single parameter just needs to accept a range of types without ever needing to name or reuse that type again.

---

## 8. Key Takeaways

- A plain, unbounded type parameter T is only known to be a subtype of Object inside its class or method, so only Object's methods, toString, equals, and hashCode, can be called on it.
- T extends Number is a bounded type parameter: T must be Number or a subtype of it, checked at every instantiation, and extends is used for the bound even when it is an interface, like Comparable, not just an actual class.
- Because the compiler now knows T is at least as capable as its bound, it allows calling the bound's own methods, doubleValue() or compareTo() among them, directly inside the generic class or method body.
- max(T a, T b), bounded as T extends Comparable, fixes the exact compile error section 1 opened with, by giving the compiler evidence that compareTo() genuinely exists on T.
- Multiple bounds are joined with an ampersand, as in T extends Comparable & Serializable, requiring T to satisfy every listed bound at once; any class bound must be listed before any interface bounds.
- A bounded type parameter names and reuses a restricted type across an entire declaration, while a bounded wildcard like List from Wildcards restricts one usage site anonymously; this closes Module 13, Generics, the same T-and-bound machinery now underlies every generic class, method, and collection this module and Module 12 covered.
