# Relational Operators

*Java › Operators*

Source: https://algorithmxlr8.io/languages/java/module-3-operators/relational-operators

**Relational operators** compare two values and produce a **boolean** result, true or false. Java has six of them: **==**, **!=**, **<**, **>**, **<=**, and **>=**.  
For primitive numbers they behave exactly the way you would expect from school math. For objects, and especially for Strings, **==** behaves completely differently than most beginners assume, and that single misunderstanding produces one of the most common bugs in real Java codebases.

This topic covers all six operators quickly, then spends most of its time on the == versus .equals() distinction, since getting this wrong silently breaks logic instead of throwing an error you would notice.

---

## 1. The Six Relational Operators

Every relational operator takes two operands and always evaluates to a **boolean**, never a number, which is what makes them usable directly inside an if statement or a while loop condition.

![The six relational operators branching from a root node: equal to, not equal to, less than, greater than, less than or equal, greater than or equal](images/relational-operators/1784216373296-113035305.png)

*All six operators produce a boolean result and work directly inside conditions.*

| Operator | Meaning | Example | Result |
|---|---|---|---|
| == | equal to | 5 == 5 | true |
| != | not equal to | 5 != 3 | true |
| < | less than | 3 < 5 | true |
| > | greater than | 3 > 5 | false |
| <= | less than or equal to | 5 <= 5 | true |
| >= | greater than or equal to | 4 >= 5 | false |

```java
public class RelationalBasics {
    public static void main(String[] args) {
        int age = 20;
        System.out.println(age == 18); // false
        System.out.println(age != 18); // true
        System.out.println(age >= 18); // true, eligible to vote
        System.out.println(age < 13);  // false
    }
}
```

---

## 2. Comparing Primitives

For **primitive types** like int, double, char, and boolean, relational operators compare the actual **values** stored in the variables directly. This is simple and always behaves the way you would intuitively expect, because a primitive variable holds its value directly, not a reference to something else.

![Two int variables both holding 5, compared with equal to, comparing the values directly and returning true](images/relational-operators/1784216375034-869949119.png)

*Primitive comparison is a direct, value based comparison with no indirection involved.*

```java
public class PrimitiveComparison {
    public static void main(String[] args) {
        int a = 5;
        int b = 5;
        System.out.println(a == b); // true, same value

        double x = 3.14;
        double y = 3.14;
        System.out.println(x == y); // true, same value
    }
}
```

---

## 3. The == vs .equals() Gotcha for Objects

This is where relational operators stop being intuitive. For any **object**, including a String, the **==** operator does not compare content. It compares whether both variables point to the **exact same object in memory**, its reference.  
Two completely separate String objects that happen to contain the identical text, "hello", are **not** == to each other, because they live at different memory addresses. To compare the actual content of two objects, you must call the **.equals()** method instead.

![Comparing two String objects with equals checks their characters and returns true, but comparing the same two objects with double equals checks memory addresses and returns false](images/relational-operators/1784216376537-965397621.png)

*equals asks are these the same content, double equals asks are these literally the same object.*

```java
public class EqualsVsDoubleEquals {
    public static void main(String[] args) {
        String s1 = new String("hello");
        String s2 = new String("hello");

        System.out.println(s1 == s2);      // false, two different objects
        System.out.println(s1.equals(s2)); // true, same characters

        String s3 = "hello";
        String s4 = "hello";
        System.out.println(s3 == s4); // true, see the string pool below
    }
}
```

> **The rule to actually follow**
>
> For any object type, including String, Integer, and every custom class you write, always use .equals() to compare content, and reserve == for the rare case where you deliberately want to check whether two references point to the exact same object. Getting this backwards is one of the most common real world Java bugs, and it will not throw an error, it will just silently produce a wrong boolean.

---

## 4. Why == Sometimes Seems to Work for Strings: the String Pool

The previous example showed s3 == s4 returning true for two string literals with the same text, which looks like it contradicts everything just explained. The reason is the **string pool**, an internal cache the JVM maintains for string literals.  
When you write a String using double quotes, "hello", Java checks the pool first. If an identical literal already exists there, your variable is given a reference to that **exact same shared object** instead of creating a new one. Using **new String(...)** deliberately bypasses the pool and always creates a fresh object on the heap.

![Two string literals with the same text share one object in the string pool, while new String creates a separate object outside the pool](images/relational-operators/1784216378034-823900101.png)

*The pool is a memory optimization, not a promise. Relying on it for correctness is fragile because it depends on how the String was created.*

```java
public class StringPoolExample {
    public static void main(String[] args) {
        String a = "cat";
        String b = "cat";
        System.out.println(a == b); // true, both point to the same pooled object

        String c = new String("cat");
        System.out.println(a == c); // false, c is a separate heap object
        System.out.println(a.equals(c)); // true, same content either way
    }
}
```

---

## 5. A Related Trap: Integer Caching

The wrapper class **Integer** has a similar, even less well known quirk. Java caches **Integer** objects for values from **-128 to 127** and reuses them, but creates a genuinely new object for every value outside that range.  
This means == on boxed Integer variables can appear to work correctly for small numbers during testing, then silently break in production once a value larger than 127 shows up.

![Two Integer objects holding 100 are equal with double equals because both reuse the cached object, but two Integer objects holding 200 are not equal with double equals because caching stops at 127](images/relational-operators/1784216379512-437350904.png)

*This is exactly the kind of bug that passes every test written with small sample numbers and fails only with realistic data.*

```java
public class IntegerCachingGotcha {
    public static void main(String[] args) {
        Integer x = 100;
        Integer y = 100;
        System.out.println(x == y); // true, both reuse the cached Integer object

        Integer p = 200;
        Integer q = 200;
        System.out.println(p == q); // false, outside the cache range, separate objects
        System.out.println(p.equals(q)); // true, always correct regardless of caching
    }
}
```

---

## 6. A Safe Pattern for Real Code

Because object equality is easy to get wrong, and because .equals() itself can throw a **NullPointerException** if called on a null reference, real Java code often relies on the null-safe helper **Objects.equals(a, b)**, which handles null on either side correctly and falls back to .equals() otherwise.

```java
import java.util.Objects;

public class SafeEqualityCheck {
    public static void main(String[] args) {
        String userInput = null;
        String expected = "admin";

        // userInput.equals(expected) would throw NullPointerException here
        System.out.println(Objects.equals(userInput, expected)); // false, no exception
        System.out.println(Objects.equals("admin", "admin"));    // true
    }
}
```

> **Comparing primitives is still fine to leave as ==**
>
> This entire gotcha only applies to objects. For int, double, char, boolean, and the other primitive types, == correctly compares values directly, and there is no .equals() method to call in the first place, since primitives are not objects.

---

## 7. Key Takeaways

- Java has six relational operators, **==, !=, <, >, <=, >=**, and every one of them evaluates to a boolean.
- For **primitives**, == compares the actual value directly, and this always behaves as expected.
- For **objects**, including String, == compares whether two references point to the exact same object in memory, not their content. Use **.equals()** to compare content.
- String literals often appear to work correctly with == because of the **string pool**, which shares identical literal objects, but new String(...) always creates a separate object outside that pool.
- **Integer** caches boxed values from -128 to 127, which makes == on boxed Integers pass for small numbers and silently fail for larger ones.
- Use **Objects.equals(a, b)** for a null-safe content comparison in real code instead of calling .equals() directly on a value that might be null.
