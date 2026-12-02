# Comparable

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/comparable

The previous topic, Collections Class, mentioned in passing that Collections.sort(list) only compiles when a list's elements have a **natural ordering**, or when a Comparator is supplied instead. **Comparable** is where that natural ordering comes from: a small interface that a class implements once to define, for all time, what "comes before what" means for its own instances.

This topic covers the Comparable<T> interface, its single compareTo() method and the contract it must follow, how built-in types like Integer and String already implement it, how to implement it on a custom class, and how TreeSet and TreeMap, both covered earlier in this module, lean on it internally too. It closes with the one real limitation Comparable has, a limitation the very next topic, Comparator, exists specifically to solve.

---

## 1. What Is the Comparable Interface

**Comparable<T>** is a generic interface with exactly one method: **int compareTo(T other)**. A class that implements Comparable<T> is declaring that its instances can be placed in order relative to one another, and compareTo() is where that ordering logic lives.

Many familiar JDK types already implement Comparable. **Integer** implements Comparable<Integer> and compares numerically. **String** implements Comparable<String> and compares lexicographically, character by character. **Double**, **Character**, and **LocalDate** all implement it too. This is exactly why Collections.sort() already works out of the box on a List<Integer> or a List<String> with no extra setup at all.

![Comparable T interface with one compareTo method, implemented by String, Integer, and a custom Student class](images/comparable/1784287710233-361911832.png)

*Comparable defines one method; String, Integer, and custom classes alike implement it to define their own ordering.*

---

## 2. The compareTo Contract

compareTo() returns an int, but the exact number rarely matters, only its **sign** does. A negative result means this object comes before the other, zero means the two are considered equal for ordering purposes, and a positive result means this object comes after the other.

![A negative return meaning this comes before other, zero meaning equal, positive meaning this comes after other](images/comparable/1784287711951-228405749.png)

*Only the sign of compareTo’s return value carries meaning, never the exact magnitude.*

```java
System.out.println("abc".compareTo("abd")); // negative, c comes before d
System.out.println("abc".compareTo("abc")); // 0, equal
System.out.println("abd".compareTo("abc")); // positive, d comes after c

System.out.println(Integer.valueOf(5).compareTo(9)); // negative, 5 is less than 9
System.out.println(Integer.valueOf(9).compareTo(5)); // positive, 9 is greater than 5
```

| Return Value | Meaning |
|---|---|
| Negative | this object comes before other in the ordering |
| Zero | this object is considered equal to other for ordering purposes |
| Positive | this object comes after other in the ordering |

> **compareTo and equals Should Agree**
>
> The JDK strongly recommends, though does not strictly enforce, that compareTo() return 0 exactly when equals() would return true. As covered when TreeSet and TreeMap were introduced, those classes use compareTo() alone to decide whether two elements are duplicates, so a mismatch between the two methods can cause an object that equals() considers distinct to silently vanish when added to a TreeSet.

---

## 3. Natural Ordering for Built-in Types

Because Integer and String already implement Comparable, sorting a List of either works immediately through Collections.sort(), relying entirely on each type's own compareTo() implementation. Integer compares numerically. String compares by **Unicode code point**, one character at a time, which has a subtle but genuinely useful consequence: every uppercase letter sorts before every lowercase letter, since 'A' through 'Z' occupy lower code points than 'a' through 'z'.

![Integers 30 5 100 1 sorted numerically to 1 5 30 100, and strings banana Apple cherry sorted lexicographically to Apple banana cherry](images/comparable/1784287713376-163260497.png)

*Integer.compareTo compares numerically; String.compareTo compares character by character using Unicode order.*

```java
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

List<Integer> numbers = new ArrayList<>(List.of(30, 5, 100, 1));
Collections.sort(numbers);
System.out.println(numbers); // [1, 5, 30, 100], numeric order

List<String> words = new ArrayList<>(List.of("banana", "Apple", "cherry"));
Collections.sort(words);
System.out.println(words); // [Apple, banana, cherry], uppercase A sorts before lowercase b
```

---

## 4. Implementing Comparable on a Custom Class

A custom class implements Comparable<T> by declaring "implements Comparable<OwnClassName>" and writing a compareTo() method that compares whichever field defines its natural ordering. A Student class ordered by GPA is a typical, concrete example.

![Three Student objects Riya 8.7 Aman 9.4 Kabir 7.9 sorted by Collections.sort using compareTo into ascending GPA order](images/comparable/1784287714841-830442044.png)

*Once Student implements Comparable by GPA, Collections.sort works on a List of Student with no extra setup.*

```java
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

class Student implements Comparable<Student> {
    private final String name;
    private final double gpa;

    Student(String name, double gpa) {
        this.name = name;
        this.gpa = gpa;
    }

    @Override
    public int compareTo(Student other) {
        return Double.compare(this.gpa, other.gpa);
    }

    @Override
    public String toString() {
        return name + " (" + gpa + ")";
    }
}

public class Demo {
    public static void main(String[] args) {
        List<Student> students = new ArrayList<>(List.of(
            new Student("Riya", 8.7),
            new Student("Aman", 9.4),
            new Student("Kabir", 7.9)
        ));

        Collections.sort(students);
        System.out.println(students);
        // [Kabir (7.9), Riya (8.7), Aman (9.4)], ascending by GPA
    }
}
```

> **Use Double.compare and Integer.compare, Not Subtraction**
>
> Casting a raw subtraction of the two gpa fields straight to int looks tempting but is genuinely broken: truncating a double difference to int loses information and produces 0 for close-but-unequal GPAs, and the same subtraction trick on int fields can silently overflow. Double.compare() and Integer.compare() handle both cases correctly and should be the default choice.

---

## 5. Comparable Powers Sorted Collections Too

Collections.sort() is not the only consumer of compareTo(). **TreeSet** and **TreeMap**, both covered earlier in this module, use compareTo() internally to decide where every element belongs in their red-black tree, which is exactly what keeps a TreeSet or TreeMap continuously sorted. Because Student now implements Comparable, it can go straight into a TreeSet with no further setup.

![TreeSet.add of Student objects calling compareTo internally in its red-black tree, storing entries in ascending GPA order automatically](images/comparable/1784287716294-147143227.png)

*TreeSet relies on compareTo for every insertion, the same method Collections.sort uses.*

```java
import java.util.TreeSet;

TreeSet<Student> ranked = new TreeSet<>();
ranked.add(new Student("Riya", 8.7));
ranked.add(new Student("Aman", 9.4));
ranked.add(new Student("Kabir", 7.9));

System.out.println(ranked.first()); // Kabir (7.9), lowest GPA first
System.out.println(ranked.last());  // Aman (9.4), highest GPA last
```

> **No Comparable, No TreeSet**
>
> As the TreeMap topic noted, a TreeSet or TreeMap holding a type that implements neither Comparable nor has a Comparator supplied to its constructor compiles fine, since the compiler cannot catch this, but throws a ClassCastException the moment the very first add() or put() runs and the tree tries to compare two elements.

---

## 6. The One Ordering Limitation

compareTo() is a single method, hardcoded once into the class body. That means a class can only ever define **one** natural ordering. Student above sorts by GPA, and that is the only ordering compareTo() can ever produce for Student, permanently, unless the source code itself is edited.

Real programs rarely need just one ordering, though. The same list of students might need to be sorted by GPA on one screen, alphabetically by name on another, and by enrollment date on a report somewhere else. Comparable alone cannot provide all three at once, since there is only one compareTo() per class.

![Student class with compareTo sorting by GPA, and a crossed out attempt to also define a second compareTo sorting by name](images/comparable/1784287717729-351216633.png)

*A class gets exactly one compareTo, so exactly one natural ordering, no matter how many sort orders a program actually needs.*

> **This Is Exactly What Comparator Solves**
>
> The next topic, Comparator, introduces a second interface that defines an ordering completely separately from the class being sorted. A single Student class can then be sorted by GPA, by name, or by enrollment date, all at once, all without touching Student's own source code at all.

---

## 7. Key Takeaways

- **Comparable<T>** is a one-method interface, compareTo(T other), that defines a class's single natural ordering.
- compareTo() returns negative, zero, or positive, meaning this object comes before, equals, or comes after the other object; only the **sign** matters.
- Integer, String, and most other core JDK types already implement Comparable; String compares lexicographically by Unicode code point.
- Custom classes implement Comparable by comparing the field that defines their ordering, using Double.compare() or Integer.compare() rather than raw subtraction.
- **TreeSet** and **TreeMap** rely on compareTo() internally, not just Collections.sort(); a type with neither Comparable nor a Comparator throws ClassCastException on the first insert.
- A class has exactly **one** compareTo(), so exactly one natural ordering, a limitation the next topic, Comparator, solves directly.
