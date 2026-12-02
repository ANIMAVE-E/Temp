# Utility Classes

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/utility-classes

Not every class in **java.util** is a container that holds data. Alongside the interfaces and implementations covered so far in this module, List and ArrayList, Set and HashSet, Map and HashMap, the package also ships a small family of **utility classes**: classes made entirely of static methods, with no instances of their own, that exist purely to operate on other objects.

This topic surveys that family as a category. The two big ones are **Arrays**, for operating on plain arrays, and **Collections**, for operating on List, Set, and Map. Arrays was already covered in depth back in Module 8's Array Utility Methods topic, so this topic only cross-references it briefly and sets up the next topic, Collections Class, for the deep dive. A third utility class, **Objects**, gets real coverage here: it is small, genuinely useful, and easy to overlook.

---

## 1. What Is a Utility Class

A **utility class** is a class that holds no instance state and exists only to group related **static methods** under one name. Because every method is static, callers never write **new** against it, they call methods directly on the class name: Arrays.sort(...), Collections.max(...), Objects.equals(...).

Well-written utility classes take the pattern one step further and make themselves impossible to instantiate by accident. They are usually declared **final**, so nothing can extend them, and given a **private constructor** with no body, so calling new from outside the class fails to compile. Arrays, Collections, and Objects all follow exactly this pattern in the real JDK source.

![MathUtils class with a private constructor blocking instantiation and two static methods square and cube](images/utility-classes/1784287428697-572153117.png)

*A utility class exposes only static methods and blocks instantiation with a private constructor.*

```java
public final class MathUtils {
    private MathUtils() {
        // never instantiated, this constructor exists only to block "new MathUtils()"
    }

    public static int square(int n) {
        return n * n;
    }

    public static int cube(int n) {
        return n * n * n;
    }
}

// Usage, called directly on the class, no object ever created:
int result = MathUtils.square(5); // 25
```

> **Why Private, Not Just Absent**
>
> Leaving out a constructor entirely gives a class a public no-arg constructor by default, which would let callers write new MathUtils() and get a pointless, stateless object. An explicit private constructor closes that door on purpose.

---

## 2. Arrays: The Array Utility Class

**Arrays**, from java.util, is the utility class for working with plain arrays: int[], String[], double[], and so on. Module 8's Array Utility Methods topic already covered its core methods in depth, toString for readable printing, fill for filling an array with a value, equals for content comparison, copyOf and copyOfRange for resizing, and binarySearch for searching a sorted array. That coverage is not repeated here.

Two more Arrays methods round out the everyday toolkit worth knowing before moving on to Collections. **Arrays.sort()** sorts an array in place using natural ordering, and **Arrays.asList()** bridges an array into a List view backed by that same array.

```java
import java.util.Arrays;
import java.util.List;

int[] numbers = {5, 3, 8, 1};
Arrays.sort(numbers);
System.out.println(Arrays.toString(numbers)); // [1, 3, 5, 8]

List<String> fixedList = Arrays.asList("red", "green", "blue");
System.out.println(fixedList.get(1)); // green
```

> **Arrays.asList Is Fixed Size**
>
> The List returned by Arrays.asList is backed directly by the original array, so its size cannot change. Calling add() or remove() on it throws UnsupportedOperationException. set() works fine, since it only overwrites an existing slot. Wrap it in "new ArrayList<>(Arrays.asList(...))" when a genuinely resizable list is needed.

---

## 3. Collections: The Collection Utility Class

**Collections**, also from java.util, plays the same role for the collection interfaces that Arrays plays for plain arrays: it is a static helper class with methods that operate on **List**, **Set**, and **Map** instances rather than on the collections' own instance methods. Sorting a List, finding its maximum element, or making a collection unmodifiable all go through Collections rather than through the list itself.

![Arrays class operating on plain arrays on the left, Collections class operating on List Set and Map on the right](images/utility-classes/1784287430576-707705568.png)

*Arrays and Collections split the same kind of job across two different targets: raw arrays versus collection types.*

```java
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

List<Integer> scores = new ArrayList<>(Arrays.asList(72, 95, 60, 88));
System.out.println(Collections.max(scores)); // 95

Collections.sort(scores);
System.out.println(scores); // [60, 72, 88, 95]
```

This is only a preview. The next topic, Collections Class, covers sort, reverse, shuffle, max, min, unmodifiableList, synchronizedList, and frequency in full, along with the naming collision this class has with the unrelated Collection interface.

---

## 4. Objects: Null-Safe Helper Methods

**Objects**, added in Java 7, is the smallest of the three utility classes but earns its own coverage here because of a genuinely useful property: every method on it is **null-safe**. Calling a.equals(b) throws a NullPointerException the moment a happens to be null. Calling Objects.equals(a, b) instead never throws, it simply checks for null internally before comparing.

![Manual a dot equals b throwing NullPointerException when a is null versus Objects dot equals a b returning false safely when a is null](images/utility-classes/1784287432129-969689116.png)

*Objects.equals absorbs the null check that a plain equals call would otherwise fail on.*

```java
import java.util.Objects;

String a = "hello";
String b = null;

System.out.println(Objects.equals(a, b));       // false, no NullPointerException
System.out.println(Objects.equals(null, null)); // true, both null counts as equal
System.out.println(Objects.hashCode(b));         // 0, safe on a null reference
```

| Method | Behavior |
|---|---|
| Objects.equals(a, b) | True if both are null, or if a.equals(b), never throws on a null reference |
| Objects.hashCode(obj) | Returns obj.hashCode(), or 0 if obj is null |
| Objects.hash(v1, v2, ...) | Builds a single combined hash code from any number of values |
| Objects.toString(obj) | Returns obj.toString(), or the string "null" if obj is null |
| Objects.isNull(obj) / nonNull(obj) | Simple null-checking predicates, handy as method references in streams |

---

## 5. A Real Example: Deduplicating Records Safely

Consider a UserRecord stored in a **HashSet**, as covered earlier in this module, where one field, a middle name, is legitimately allowed to be null. Overriding equals() and hashCode() by hand for such a class means writing manual null checks for every field, which is exactly the kind of boilerplate Objects.equals and Objects.hash exist to remove.

![Two UserRecord objects with the same username and null middle name added to a HashSet, matching hashCode and equals causing the second add to be rejected](images/utility-classes/1784287433589-855608414.png)

*Objects.hash and Objects.equals let a HashSet correctly recognize duplicates even when a field is null.*

```java
import java.util.HashSet;
import java.util.Objects;
import java.util.Set;

class UserRecord {
    private final String username;
    private final String middleName; // legitimately nullable

    UserRecord(String username, String middleName) {
        this.username = username;
        this.middleName = middleName;
    }

    @Override
    public boolean equals(Object obj) {
        if (this == obj) return true;
        if (!(obj instanceof UserRecord)) return false;
        UserRecord other = (UserRecord) obj;
        return Objects.equals(username, other.username)
            && Objects.equals(middleName, other.middleName);
    }

    @Override
    public int hashCode() {
        return Objects.hash(username, middleName);
    }
}

public class Demo {
    public static void main(String[] args) {
        Set<UserRecord> users = new HashSet<>();
        users.add(new UserRecord("asha01", null));
        users.add(new UserRecord("asha01", null)); // same username, same null middle name
        System.out.println(users.size()); // 1, HashSet recognizes the duplicate
    }
}
```

> **equals and hashCode Travel Together**
>
> As covered when HashSet and HashMap were introduced, overriding equals() without also overriding hashCode() breaks the contract those classes depend on: two equal objects must produce the same hash code, or they end up in different buckets and the collection stops recognizing them as duplicates. Objects.hash makes it easy to keep both in sync.

---

## 6. Objects.requireNonNull: Fail-Fast Validation

**Objects.requireNonNull()** takes the opposite approach from equals and hashCode: instead of tolerating null quietly, it exists to reject null loudly, and as early as possible. Passed a reference, it returns that reference unchanged if it is not null, and throws a NullPointerException immediately if it is. The point is **failing fast**: a constructor that validates its arguments this way fails at the exact line where the bad value was passed in, with a clear message, instead of storing the null and failing confusingly somewhere else much later.

![Order constructor receiving customerId, checking with Objects requireNonNull, throwing immediately if null or assigning the field if not null](images/utility-classes/1784287435055-224283469.png)

*requireNonNull turns a silent null into an immediate, clearly-labeled failure at the constructor boundary.*

```java
import java.util.Objects;

class Order {
    private final String customerId;

    Order(String customerId) {
        this.customerId = Objects.requireNonNull(customerId, "customerId must not be null");
    }
}

public class Main {
    public static void main(String[] args) {
        new Order(null); // throws NullPointerException: customerId must not be null
    }
}
```

| Overload | Behavior |
|---|---|
| requireNonNull(T obj) | Throws NullPointerException with no message if obj is null |
| requireNonNull(T obj, String message) | Throws NullPointerException with the given message if obj is null |
| requireNonNull(T obj, Supplier messageSupplier) | Throws with a lazily built message, useful when building the message string is itself expensive |

> **A Common Constructor Idiom**
>
> Wrapping every required constructor field in Objects.requireNonNull is a widely used defensive habit in real Java codebases. It turns a class of bugs that would otherwise surface as a confusing NullPointerException deep inside some unrelated method into an immediate, obvious failure at the object's creation point.

---

## 7. Choosing the Right Utility Class

With Arrays, Collections, and Objects all in view, picking the right one comes down to what kind of thing is actually being operated on: a plain array, a List, Set, or Map, or an arbitrary object reference that might be null.

![java.util static helpers branching into Arrays for array helpers, Collections for collection helpers, and Objects for null safe helpers](images/utility-classes/1784287436541-342625464.png)

*The three static helper classes in java.util each cover a different kind of target.*

| Utility Class | Operates On | Example Methods | Covered In |
|---|---|---|---|
| Arrays | Arrays, such as int[] and String[] | sort, fill, equals, copyOf, binarySearch | Array Utility Methods, Module 8, plus sort and asList here |
| Collections | Collection types: List, Set, Map | sort, reverse, max, min, unmodifiableList | Collections Class, the next topic |
| Objects | Any object reference, including null | equals, hashCode, hash, requireNonNull | This topic |

---

## 8. Key Takeaways

- A **utility class** holds no instance state, exposes only static methods, and typically blocks instantiation with a private constructor on a final class.
- **Arrays** operates on plain arrays and was already covered in depth in Module 8's Array Utility Methods topic; sort and asList round out that coverage here.
- **Collections** operates on List, Set, and Map, and gets its own full topic next, Collections Class.
- **Objects** provides null-safe versions of equals, hashCode, and toString, plus Objects.hash for combining multiple fields into one hash code.
- **Objects.requireNonNull** validates constructor and method arguments up front, turning a silent null into an immediate, clearly-labeled failure.
- Overriding equals() and hashCode() together, using Objects.equals and Objects.hash, keeps a custom class working correctly inside HashSet and HashMap.
