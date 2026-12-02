# Enhanced for-each

*Java › Loops*

Source: https://algorithmxlr8.io/languages/java/module-6-loops/enhanced-for-each

Looping over every element of an array or collection with a classic for loop needs an index variable, a length check, and an explicit increment, even though the actual goal is often just visiting every element in order. Java offers a shorter, more readable form for exactly that goal.  
The **enhanced for-each** loop, sometimes just called the for-each loop, iterates over every element of an array or a collection directly, without ever mentioning an index at all.

---

## 1. What Is Enhanced for-each

An **enhanced for-each** loop reads as for followed by a variable declaration, a colon, and the array or collection to iterate over. On every pass, that variable holds the next element in order, and the loop automatically stops once every element has been visited, all without an index or an explicit length check anywhere in the code.

![A for-each loop visits each array element in order, assigning it to the loop variable, with no index variable involved at any point](images/enhanced-for-each/1784220393798-313323714.png)

*The loop variable holds one element per pass, never a position or index.*

```java
public class BasicForEach {
    public static void main(String[] args) {
        int[] numbers = {10, 20, 30};

        for (int num : numbers) {
            System.out.println(num);
        }
    }
}
```

---

## 2. Syntax over Arrays and Collections

The exact same for-each syntax works for arrays, for a **List**, for a **Set**, and for any other type implementing **Iterable**. This uniformity is one of for-each's biggest practical strengths, the shape of the loop never changes just because the underlying data structure did.

```java
import java.util.List;

public class ForEachOverList {
    public static void main(String[] args) {
        List<String> fruits = List.of("Apple", "Banana", "Cherry");

        for (String fruit : fruits) {
            System.out.println(fruit);
        }
    }
}
```

> **for-each works on anything Iterable**
>
> Arrays get special compiler support for for-each, while every collection type works because it implements the Iterable interface. Any custom class that implements Iterable can be used in a for-each loop the exact same way, which is why the syntax feels so consistent across such different data structures.

---

## 3. Iterating a Map with entrySet

A **Map** is not itself Iterable, since it holds key-value pairs rather than a simple sequence of elements, so it cannot be used directly in a for-each loop. Calling **entrySet()** returns a Set of Map.Entry objects, each one pairing a key with its value, and that Set is Iterable, which is what for-each actually loops over.

![Iterating entrySet visits each key-value pair of the map in turn, giving access to both the key and the value on every pass](images/enhanced-for-each/1784220400380-484953338.png)

*entrySet is the standard way to visit both keys and values together in a single pass.*

```java
import java.util.LinkedHashMap;
import java.util.Map;

public class IterateMap {
    public static void main(String[] args) {
        Map<String, Integer> scores = new LinkedHashMap<>();
        scores.put("Amit", 90);
        scores.put("Priya", 85);
        scores.put("Rahul", 78);

        for (Map.Entry<String, Integer> entry : scores.entrySet()) {
            System.out.println(entry.getKey() + ": " + entry.getValue());
        }
    }
}
```

---

## 4. Read-Only Iteration Limitation

The for-each loop variable is a **local copy** of whatever value it currently holds, not a direct reference back into the array or collection's storage. Reassigning that variable inside the loop body only changes the copy, and has no effect whatsoever on the original array or collection.  
This is a genuinely common source of confusion, since the code compiles cleanly and appears to be doing something, while the underlying data quietly stays exactly as it was.

![Reassigning the loop variable num only changes the local copy for that one pass, the original array element is never touched](images/enhanced-for-each/1784220396231-606156973.png)

*For-each gives read access to each element, not a way to write a new value back into the array.*

```java
public class ReadOnlyIteration {
    public static void main(String[] args) {
        int[] numbers = {1, 2, 3};

        for (int num : numbers) {
            num = num * 2; // only changes the local copy, not the array
        }

        for (int num : numbers) {
            System.out.println(num); // still prints 1, 2, 3
        }
    }
}
```

> **Objects are the one partial exception**
>
> If the elements are objects rather than primitives, the loop variable is still a copy, but that copy is a reference to the same object. Calling a method that mutates the object's internal state, rather than reassigning the loop variable itself, does affect the original object that the array or collection holds.

---

## 5. Why You Cannot Remove During for-each

Calling **remove** directly on a List or Set while a for-each loop is iterating over it throws a **ConcurrentModificationException** at runtime. The for-each loop relies on an internal iterator that detects any structural change made outside of that iterator itself, and treats it as an error rather than silently continuing.

![Removing an element from the list while a for-each loop is still iterating over it throws a ConcurrentModificationException the moment the loop continues](images/enhanced-for-each/1784220398017-585691615.png)

*The exception is thrown on the next iteration after the removal, not at the exact line that called remove.*

```java
import java.util.ArrayList;
import java.util.List;

public class RemoveDuringForEach {
    public static void main(String[] args) {
        List<String> names = new ArrayList<>(List.of("Amit", "Priya", "Rahul"));

        for (String name : names) {
            if (name.equals("Priya")) {
                names.remove(name); // throws ConcurrentModificationException
            }
        }
    }
}
```

> **Use an Iterator or removeIf instead**
>
> To remove elements safely while iterating, either get an explicit Iterator and call its own remove() method, which is designed for exactly this, or use the collection's removeIf(condition) method, which handles the removal internally without a manual loop at all.

---

## 6. When You Cannot Use for-each: Need Index or Need to Modify

For-each is the right default whenever a loop only needs to read every element in order. It stops being usable the moment the task needs the current position, needs to walk two collections together by matching indices, or needs to actually change what the array holds at each position.

| Situation | Loop to use |
|---|---|
| Just reading every element in order | enhanced for-each |
| Need to know the index or position of each element | classic for |
| Need to modify array elements in place | classic for |
| Need to walk two arrays together by matching index | classic for |
| Need to iterate backward, from the last element to the first | classic for |
| Need to remove elements while iterating | Iterator, or removeIf |

```java
public class DoubleEachElement {
    public static void main(String[] args) {
        int[] numbers = {1, 2, 3, 4, 5};

        for (int i = 0; i < numbers.length; i++) {
            numbers[i] = numbers[i] * 2; // actually modifies the array
        }

        for (int num : numbers) {
            System.out.println(num);
        }
    }
}
```

---

## 7. A Real World Example: Building a Report String

Joining a list of items into a single readable string, such as building a comma separated summary line for a report or a log message, is a common real task that needs nothing more than reading every element in order, making it a natural fit for for-each.

![Starting from an empty report, each item in the list is read and appended in turn, until every item has contributed to the final string](images/enhanced-for-each/1784220402212-369390215.png)

*No index or position is needed anywhere in this task, only the value of each item.*

```java
import java.util.List;

public class BuildReport {
    public static void main(String[] args) {
        List<String> items = List.of("Apple", "Banana", "Cherry");
        StringBuilder report = new StringBuilder();

        for (String item : items) {
            report.append(item).append(", ");
        }

        System.out.println(report.toString());
    }
}
```

---

## 8. Key Takeaways

- An **enhanced for-each** loop visits every element of an array or collection in order, without ever needing an index variable.
- The exact same for-each syntax works for arrays, Lists, Sets, and any other type that implements Iterable, including entries from a Map's entrySet.
- The loop variable is a local copy of each element, so reassigning it never changes the original array or collection.
- Calling remove directly on a List or Set during a for-each loop throws a ConcurrentModificationException, use an Iterator or removeIf instead.
- Reach for a classic for loop instead whenever the task needs the current index, needs to modify elements in place, or needs to walk two structures together.
- for-each is the right default for simple read-only iteration, and it makes that intent obvious to anyone reading the code.
