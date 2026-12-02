# Sorting Arrays

*Java › Arrays*

Source: https://algorithmxlr8.io/languages/java/module-8-arrays/sorting-arrays

Putting an array into order is one of the most common things you will ever do with one, whether that means ranking scores, alphabetizing names, or lining up records by date. Java does not make you write a sorting algorithm by hand for this, **Arrays.sort** handles it directly.  
What changes is not whether you can sort, but **how you tell Java what order you mean**, especially once the array holds objects instead of plain numbers. That is the real subject of this topic.

---

## 1. Sorting Primitive Arrays With Arrays.sort

Calling Arrays.sort on a primitive array, like int[] or double[], sorts it in place, in ascending numeric order, and returns nothing, because the original array itself was rearranged directly.

![An unsorted array of 5, 2, 8, 1, 9 becomes 1, 2, 5, 8, 9 after Arrays.sort](images/sorting-arrays/1784222762611-41078972.png)

*Arrays.sort mutates the array you pass it, there is no new array to capture.*

```java
import java.util.Arrays;

int[] numbers = {5, 2, 8, 1, 9};
Arrays.sort(numbers);
System.out.println(Arrays.toString(numbers)); // [1, 2, 5, 8, 9]

// An overload can sort just a sub-range
Arrays.sort(numbers, 1, 4); // sorts indices 1, 2, 3 only
```

> **Sorting mutates the array you already have**
>
> Arrays.sort changes the original array directly. If you still need the unsorted order somewhere else, take a copy first with Arrays.copyOf or clone before sorting, both covered in the previous topics.

---

## 2. Sorting Object Arrays: The Comparable Interface

For an array of objects, Java needs to know how to decide which of two elements comes first. String and the numeric wrapper classes already answer that question themselves, they implement **Comparable**, so a String[] sorts alphabetically by default with no extra work.  
A custom class gets the same behavior by implementing Comparable itself and defining compareTo, which returns a negative number, zero, or a positive number depending on whether the current object should sort before, equal to, or after the one it is being compared against.

![An Employee class implements Comparable and defines compareTo, giving it one natural ordering that Arrays.sort uses automatically](images/sorting-arrays/1784222765040-192513076.png)

*Implementing Comparable gives a class exactly one built-in, natural ordering.*

```java
public class Employee implements Comparable<Employee> {
    String name;
    double salary;

    Employee(String name, double salary) {
        this.name = name;
        this.salary = salary;
    }

    @Override
    public int compareTo(Employee other) {
        return Double.compare(this.salary, other.salary);
    }
}

Employee[] staff = {
    new Employee("Riya", 72000),
    new Employee("Aman", 65000)
};

Arrays.sort(staff); // uses compareTo automatically, ascending by salary
```

> **compareTo has a strict contract**
>
> A negative result means "comes before", zero means "considered equal for ordering", a positive result means "comes after". Getting this backwards, or being inconsistent between different pairs of objects, produces a sort that silently misorders elements without ever throwing an error.

---

## 3. Custom Ordering With Comparator

Sometimes the natural ordering is not the one you want, or the class does not have one at all. Passing a **Comparator** as a second argument to Arrays.sort lets you define an ordering completely separately from the class, without touching or even owning its source code.

![A Comparator defined outside the class describes one specific ordering and is passed as a second argument to Arrays.sort](images/sorting-arrays/1784222766611-411588469.png)

*A Comparator lives outside the class entirely, so the same class can be sorted many different ways.*

```java
String[] words = {"banana", "kiwi", "apple", "fig"};

Arrays.sort(words, (a, b) -> a.length() - b.length());
System.out.println(Arrays.toString(words)); // sorted shortest to longest

Employee[] staff = {
    new Employee("Riya", 72000),
    new Employee("Aman", 65000)
};

Arrays.sort(staff, Comparator.comparingDouble(e -> e.salary));
```

| Aspect | Comparable | Comparator |
|---|---|---|
| Method to implement | compareTo(other) | compare(a, b) |
| Where it lives | Inside the class being sorted | Defined separately, outside the class |
| Number of orderings | One natural ordering per class | As many custom orderings as you need |

---

## 4. Ascending vs Descending Order

Arrays.sort always sorts ascending by default, there is no built-in flag to reverse the direction. For object arrays, Comparator.reverseOrder(), or calling .reversed() on any existing comparator, flips the direction cleanly.

![Arrays.sort defaults to ascending order, a reversed comparator or a manual reverse produces descending order instead](images/sorting-arrays/1784222768510-926681603.png)

*Descending order is always something you ask for explicitly, never the default.*

```java
Integer[] numbers = {5, 2, 8, 1, 9};
Arrays.sort(numbers, Comparator.reverseOrder());
System.out.println(Arrays.toString(numbers)); // [9, 8, 5, 2, 1]
```

```java
int[] primitives = {5, 2, 8, 1, 9};
Arrays.sort(primitives); // ascending only, no comparator overload exists for int[]

for (int i = 0; i < primitives.length / 2; i++) {
    int temp = primitives[i];
    primitives[i] = primitives[primitives.length - 1 - i];
    primitives[primitives.length - 1 - i] = temp;
}
System.out.println(Arrays.toString(primitives)); // [9, 8, 5, 2, 1]
```

> **Primitive arrays cannot take a Comparator**
>
> Comparator.reverseOrder() only works on object arrays. To sort a primitive array like int[] in descending order, either box it into an Integer[] first, or sort ascending and reverse it manually with a loop, as shown above.

---

## 5. How Fast Is Sorting?

Arrays.sort on primitive arrays uses a tuned, dual pivot quicksort variant, typically O(n log n) in practice, though its rare worst case degrades to quadratic time. Arrays.sort on object arrays instead uses a stable, mergesort based algorithm that guarantees O(n log n) in every case.  
**Stable** means elements that compare as equal keep their original relative order after sorting, which matters whenever you sort by one key after already sorting by another, the earlier ordering survives within each group of ties.

| Array Type | Algorithm Family | Typical Time Complexity | Stable |
|---|---|---|---|
| Primitive arrays, int, double, and similar | Dual pivot quicksort variant | O(n log n) typical | No, not guaranteed |
| Object arrays, String, Integer, custom classes | A stable, mergesort based algorithm | O(n log n) guaranteed | Yes |

> **Why stability actually matters in practice**
>
> Sort a list of employees by last name, then stably sort that same array again by department. Because the first ordering is preserved among ties, employees within each department still end up alphabetized by last name, with a single extra sort call.

---

## 6. Sorting a 2D Array by a Column

A 2D array is really an outer array of row arrays, and Arrays.sort can sort that outer array too. Passing a Comparator that inspects one specific index inside each row sorts the rows relative to each other by that column, while every row's own contents stay untouched.

![Rows are reordered based on their salary column, using a Comparator that compares index 1 of each row](images/sorting-arrays/1784222770102-702329185.png)

*The rows themselves never change, only their order relative to each other.*

```java
int[][] people = {
    {28, 55000},
    {22, 42000},
    {35, 61000}
}; // each row: age, salary

Arrays.sort(people, (a, b) -> a[1] - b[1]); // sort rows by salary, column index 1

for (int[] row : people) {
    System.out.println(Arrays.toString(row));
}
// [22, 42000]
// [28, 55000]
// [35, 61000]
```

> **A Comparator is required, there is no default**
>
> int[] does not implement Comparable, so Arrays.sort on a plain int[][] with no comparator argument does not know how to compare two rows and will not compile. You must always supply a Comparator when sorting a 2D array by column.

---

## 7. A Real Example: Ranking Employees by Salary

Combining Comparator.comparingDouble with .reversed() produces a highest-paid-first ranking of a staff array, without needing to touch the Employee class or write a custom sorting loop.

![An unsorted array of Employee objects, run through a reversed salary Comparator, comes out sorted with the highest salary first](images/sorting-arrays/1784222771870-253141775.png)

*The same Comparator building blocks from earlier sections combine into one realistic ranking.*

```java
Employee[] staff = {
    new Employee("Riya", 72000),
    new Employee("Aman", 65000),
    new Employee("Priya", 81000)
};

Arrays.sort(staff, Comparator.comparingDouble((Employee e) -> e.salary).reversed());

for (Employee e : staff) {
    System.out.println(e.name + ": " + e.salary);
}
// Priya: 81000.0
// Riya: 72000.0
// Aman: 65000.0
```

---

## 8. Key Takeaways

- Arrays.sort(array) sorts a primitive array in place, in ascending order, using a dual pivot quicksort variant, and returns nothing since the original array was mutated directly.
- Sorting object arrays like String[] or a custom class relies on the Comparable interface's compareTo method, which defines a single natural ordering for that class.
- A Comparator supplies a custom ordering from outside the class, letting the same objects be sorted different ways, or letting you sort a class by a rule other than its natural order.
- Arrays.sort has no built-in descending mode, use Comparator.reverseOrder() or .reversed() for objects, or box primitives and use a comparator, or reverse the array manually after an ascending sort.
- Both primitive and object sorting are typically O(n log n), object sorting additionally guarantees stability, meaning elements that compare as equal keep their original relative order.
- Sorting a 2D array by one column means sorting the outer array of rows with a Comparator that compares a chosen index within each row, the rows themselves are never split apart or altered.
