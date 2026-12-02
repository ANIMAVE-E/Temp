# Comparator

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/comparator

The previous topic closed on Comparable's real limitation: a class gets exactly one compareTo() method, so exactly one natural ordering, hardcoded permanently into the class itself. **Comparator<T>** is the direct answer to that limitation. It defines an ordering completely separately from the class being sorted, which means the very same class can be sorted a dozen different ways, by different fields, in different directions, without changing a single line of that class's own source.

This topic covers the Comparator interface and its compare() method, implementing it the classic way with a named class, writing comparators as lambdas once Java 8 made that possible, the Comparator.comparing() and thenComparing() factory methods that make comparator code read cleanly, reversed() for flipping an order, and a real example that sorts the exact same list of students three different ways using three different comparators.

---

## 1. What Is the Comparator Interface

**Comparator<T>** is an interface with a single abstract method, **int compare(T a, T b)**, that returns negative, zero, or positive using the same sign convention as compareTo(). The critical difference is where that method lives: compareTo() is written inside the class being sorted, while compare() is written inside a completely separate object that gets handed to a sorting method as an argument.

![Student class with compareTo defined inside it for Comparable, versus a separate GpaComparator object with compare defined outside Student for Comparator](images/comparator/1784287911320-84566763.png)

*Comparable puts the ordering logic inside the class; Comparator keeps it in a separate, swappable object.*

```java
public interface Comparator<T> {
    int compare(T a, T b);
}
```

| Aspect | Comparable | Comparator |
|---|---|---|
| Method | compareTo(other) | compare(a, b) |
| Defined in | The class being sorted | A separate object |
| Orderings per class | Exactly one | As many as needed |
| Used as | Collections.sort(list) | Collections.sort(list, comparator) |

---

## 2. Implementing compare() the Classic Way

The most explicit way to write a Comparator is a named class that implements Comparator<T> and overrides compare(). The Student class below is deliberately kept plain, no Comparable, no compareTo, since every ordering for it will now come from the outside.

![Collections.sort called with students and a new ByNameComparator, which calls compare a b, which delegates to a.getName compareTo b.getName](images/comparator/1784287913142-881919850.png)

*A classic named Comparator implements compare() and gets passed as the second argument to sort.*

```java
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;

class Student {
    private final String name;
    private final double gpa;

    Student(String name, double gpa) {
        this.name = name;
        this.gpa = gpa;
    }

    String getName() { return name; }
    double getGpa() { return gpa; }

    @Override
    public String toString() {
        return name + " (" + gpa + ")";
    }
}

class ByNameComparator implements Comparator<Student> {
    @Override
    public int compare(Student a, Student b) {
        return a.getName().compareTo(b.getName());
    }
}

public class Demo {
    public static void main(String[] args) {
        List<Student> students = new ArrayList<>(List.of(
            new Student("Riya", 8.7),
            new Student("Aman", 9.4),
            new Student("Kabir", 7.9)
        ));

        Collections.sort(students, new ByNameComparator());
        System.out.println(students);
        // [Aman (9.4), Kabir (7.9), Riya (8.7)], alphabetical by name
    }
}
```

> **Student Never Changed**
>
> Notice that Student itself needed no changes at all to support this new ordering, only public getters. That is the entire point of Comparator: the ordering logic lives outside the class, so a class never has to anticipate every way it might one day need to be sorted.

---

## 3. Lambda-Based Comparators

Because Comparator has exactly one abstract method, it qualifies as a **functional interface**, which means an instance of it can be written as a lambda expression instead of a full named class. A lambda comparing two students by GPA replaces the entire ByNameComparator-style class with a single line.

```java
import java.util.Comparator;

Comparator<Student> byGpa = (a, b) -> Double.compare(a.getGpa(), b.getGpa());
Collections.sort(students, byGpa);
System.out.println(students);
// [Kabir (7.9), Riya (8.7), Aman (9.4)], ascending by GPA
```

> **Same Idea as Runnable**
>
> Comparator being a functional interface is the same mechanism that lets a Runnable be written as () -> doSomething() instead of an anonymous class. Any interface with exactly one abstract method can be implemented as a lambda in Java 8 and later.

---

## 4. Comparator.comparing() and Method References

Writing out the full lambda body gets repetitive once a project has more than a couple of comparators. **Comparator.comparing(keyExtractor)** is a static factory method that builds a full Comparator from just a function that extracts the field to compare on, often written as a compact **method reference** like Student::getGpa.

![A Student object fed into the key extractor Student colon colon getGpa, producing a Double value that Comparator.comparing uses for comparison](images/comparator/1784287914592-838285105.png)

*Comparator.comparing turns a key-extracting method reference directly into a full Comparator.*

```java
import java.util.Comparator;

Comparator<Student> byGpa = Comparator.comparing(Student::getGpa);
Collections.sort(students, byGpa);

// comparingDouble avoids boxing each gpa into a Double object
Comparator<Student> byGpaEfficient = Comparator.comparingDouble(Student::getGpa);
```

> **Prefer comparingInt / comparingDouble / comparingLong for Primitives**
>
> Comparator.comparing() works with a primitive-returning method reference too, but it boxes every value into an Integer, Double, or Long object to do so. The comparingInt(), comparingDouble(), and comparingLong() overloads compare the primitive values directly, skipping that boxing entirely.

---

## 5. Chaining with thenComparing()

Sorting by one field alone often leaves ties. **thenComparing(keyExtractor)** chains a secondary ordering onto an existing Comparator, applied only when the primary comparison considers two elements equal, which is exactly how a real leaderboard or roster typically needs to break ties.

![Comparing by GPA leaves Aman and Riya tied at 8.7, thenComparing by name breaks the tie so Aman sorts before Riya alphabetically](images/comparator/1784287916021-205993773.png)

*thenComparing only kicks in when the first comparator reports a tie.*

```java
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

List<Student> students = new ArrayList<>(List.of(
    new Student("Riya", 8.7),
    new Student("Aman", 8.7),
    new Student("Kabir", 9.4)
));

Comparator<Student> byGpaThenName = Comparator.comparingDouble(Student::getGpa)
    .thenComparing(Student::getName);

students.sort(byGpaThenName);
System.out.println(students);
// [Aman (8.7), Riya (8.7), Kabir (9.4)], tied GPA broken alphabetically by name
```

> **list.sort() Works Too**
>
> Since Java 8, every List has its own default sort(Comparator) method, so students.sort(byGpaThenName) and Collections.sort(students, byGpaThenName) do exactly the same thing. Both forms show up often in real code, list.sort() reads slightly more naturally at the call site.

---

## 6. Reversing Order with reversed()

Every Comparator built with comparing(), comparingDouble(), or a lambda has a default method, **reversed()**, that returns a new Comparator producing the exact opposite order. It composes cleanly with thenComparing() too, since each piece of the chain returns a full Comparator.

![An ascending order of Kabir Riya Aman flipped by reversed into descending order Aman Riya Kabir](images/comparator/1784287917408-448653646.png)

*reversed() flips whatever ordering the original comparator would have produced.*

```java
import java.util.Comparator;

List<Student> students = new ArrayList<>(List.of(
    new Student("Riya", 8.7),
    new Student("Aman", 9.4),
    new Student("Kabir", 7.9)
));

Comparator<Student> byGpaDescending = Comparator.comparingDouble(Student::getGpa).reversed();
students.sort(byGpaDescending);
System.out.println(students);
// [Aman (9.4), Riya (8.7), Kabir (7.9)], highest GPA first
```

| Method | Effect |
|---|---|
| Comparator.comparing(keyExtractor) | Builds a Comparator from a key-extracting method reference or lambda |
| thenComparing(keyExtractor) | Breaks ties left by the previous comparator using a secondary key |
| reversed() | Produces a new Comparator with the ordering flipped |
| Comparator.naturalOrder() | Wraps the natural ordering already defined by Comparable as a Comparator |
| Comparator.reverseOrder() | The exact opposite of naturalOrder(), descending natural order |

---

## 7. A Real Example: Sorting the Same List Multiple Ways

This is the payoff the previous topic promised. The same List<Student>, built once, gets sorted three genuinely different ways below, by name, by GPA descending, and by GPA with name as a tiebreaker, using three different Comparators built with everything covered in this topic. The Student class itself is never touched.

![The same List of Student objects, untouched, branching into three different sorted results: sorted by name, sorted by GPA descending, and sorted by GPA then name](images/comparator/1784287918880-215132289.png)

*One list, one class, three orderings, all defined entirely outside Student.*

```java
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

public class Demo {
    public static void main(String[] args) {
        List<Student> students = new ArrayList<>(List.of(
            new Student("Riya", 8.7),
            new Student("Aman", 9.4),
            new Student("Kabir", 8.7)
        ));

        List<Student> byNameAsc = new ArrayList<>(students);
        byNameAsc.sort(Comparator.comparing(Student::getName));
        System.out.println(byNameAsc);
        // [Aman (9.4), Kabir (8.7), Riya (8.7)]

        List<Student> byGpaDesc = new ArrayList<>(students);
        byGpaDesc.sort(Comparator.comparingDouble(Student::getGpa).reversed());
        System.out.println(byGpaDesc);
        // [Aman (9.4), Riya (8.7), Kabir (8.7)]

        List<Student> byGpaThenName = new ArrayList<>(students);
        byGpaThenName.sort(Comparator.comparingDouble(Student::getGpa).thenComparing(Student::getName));
        System.out.println(byGpaThenName);
        // [Kabir (8.7), Riya (8.7), Aman (9.4)]
    }
}
```

> **Sorting Is Stable**
>
> Java's sort is stable, meaning elements the comparator treats as equal keep their original relative order in the result. That is exactly why Riya ends up before Kabir in byGpaDesc, both share a GPA, and Riya appeared first in the original list, reversed() flips the GPA comparison but does not disturb that tie-preserving stability.

---

## 8. Key Takeaways

- **Comparator<T>** defines an ordering in a separate object rather than inside the class being sorted, solving Comparable's one-ordering limitation directly.
- compare(a, b) follows the same negative, zero, positive convention as compareTo(); Comparator's single abstract method makes it usable as a **lambda**.
- **Comparator.comparing()**, and its primitive-friendly siblings comparingInt, comparingDouble, and comparingLong, build a Comparator directly from a key-extracting method reference.
- **thenComparing()** chains a secondary ordering to break ties left by the first comparator; **reversed()** flips whatever order a comparator would otherwise produce.
- list.sort(comparator) and Collections.sort(list, comparator) are equivalent; both rely on a stable sort that preserves the relative order of tied elements.
- The same class can be sorted as many different ways as a program needs, each as its own Comparator, entirely without modifying the class itself.
