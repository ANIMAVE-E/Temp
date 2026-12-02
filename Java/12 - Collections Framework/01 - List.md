# List

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/list

Almost every Java program that deals with more than one of anything reaches for a **List** before anything else. A shopping cart, a queue of pending orders, a set of search results in the order they were found, all of these are naturally a sequence of items that needs to grow, shrink, and stay in the order things were added.

This topic covers what the List interface actually promises as part of the **Java Collections Framework**, its two defining characteristics of preserved order and allowed duplicates, index based access, a preview of its three main implementations, ArrayList, LinkedList, and Vector, and why experienced Java developers almost always declare a list variable using the List interface rather than a concrete class.

---

## 1. What Is the List Interface

**List** lives in the java.util package and extends the more general **Collection** interface. Collection itself defines the bare minimum every collection type shares, operations like add, remove, size, and iteration, while List narrows that contract down to one specific shape: a sequence of elements arranged one after another, each with a fixed position.

Like every interface in Java, List cannot be constructed directly.  
A concrete class that implements List, most commonly **ArrayList**, must always sit behind the reference. This topic focuses on what List itself guarantees; the individual implementations get their own dedicated topics right after this one.

```java
import java.util.List;
import java.util.ArrayList;

List<String> colors = new ArrayList<>();
colors.add("Red");
colors.add("Green");
System.out.println(colors);
```

![Collection sits above List, and List is implemented by ArrayList, LinkedList, and Vector](images/list/1784275585075-609119210.png)

*List narrows Collection down to one specific shape, an ordered sequence of elements.*

> **A List Cannot Be Instantiated Directly**
>
> Writing new List() does not compile, because List is an interface with no constructor at all. A concrete implementing class always has to sit behind the reference, which is exactly the topic covered in section five below.

---

## 2. Ordered and Allows Duplicates

A List is **ordered**, meaning it remembers the exact sequence elements were inserted in, and iterating over it always visits elements in that same order, from the first one added to the last. This is different from a **Set**, covered later in this module, which makes no promise about iteration order at all.

A List also **allows duplicates**. Adding the same value twice simply creates two separate entries at two separate positions, and both are kept. Nothing about List ever silently drops a repeated value the way a Set would.

```java
import java.util.List;
import java.util.ArrayList;

List<String> tasks = new ArrayList<>();
tasks.add("Write report");
tasks.add("Write report");
tasks.add("Review code");

System.out.println(tasks);
// Prints: [Write report, Write report, Review code]
// Insertion order is preserved, and the repeated task is kept as two entries.
```

![A list of four positions where Apple appears twice at index 0 and index 2](images/list/1784275586760-385939532.png)

*Order is preserved and duplicate values are simply stored at their own position.*

---

## 3. Index-Based Access

Because a List remembers position, every element can be reached directly by its **index**, a zero based integer counting from the start of the list. The core index operations are get(index) to read an element, set(index, value) to replace one, and add(index, value) to insert one at a specific position, shifting everything after it along.

indexOf(value) runs the other direction, searching the list and returning the position of the first match, or negative one if the value is not present at all.

```java
import java.util.List;
import java.util.ArrayList;

List<String> names = new ArrayList<>();
names.add("Alice");
names.add("Bob");
names.add("Carol");

System.out.println(names.get(1));              // Bob
names.set(1, "Barbara");
System.out.println(names.indexOf("Barbara"));   // 1
System.out.println(names);                      // [Alice, Barbara, Carol]
```

![names.get(1) reads Bob and names.set(1, Barbara) replaces the value at index 1](images/list/1784275588160-797114874.png)

*Index based access is the defining trait a plain Collection does not offer.*

> **Reading Past the End Throws an Exception**
>
> Calling get on an index that does not exist, such as index five on a three element list, throws an IndexOutOfBoundsException at runtime. Always check size() first, or use a plain for-each loop, when the exact number of elements is not already known.

---

## 4. The Main Implementations: A Quick Preview

List is only a contract, so something has to actually store the elements. The Java Collections Framework ships three implementations, each covered in its own topic right after this one: **ArrayList**, backed by a resizable array; **LinkedList**, backed by doubly linked nodes; and **Vector**, a synchronized, largely legacy sibling of ArrayList.

| Implementation | Backing Structure | Best At |
|---|---|---|
| ArrayList | Resizable array | Fast random access by index |
| LinkedList | Doubly linked nodes | Fast insertion and removal at the ends |
| Vector | Synchronized resizable array | Legacy thread-safe access, rarely chosen today |

![List is implemented by ArrayList as a resizable array, LinkedList as linked nodes, and Vector as a synchronized array](images/list/1784275589509-93299117.png)

*Three implementations, three different backing structures, one shared List contract.*

---

## 5. Why Code to the Interface, Not the Implementation

Experienced Java code almost always looks like List names = new ArrayList<>();, declaring the variable's type as the **interface** and only using the concrete class on the right hand side, at the point of construction. Every method called on names afterward, add, get, remove, size, is a List method, so the rest of the code never depends on ArrayList specifically.

That single decision keeps the door open. If a later profiling session reveals the code inserts constantly at the front of the list and ArrayList's array shifting is the bottleneck, swapping in LinkedList (covered next in this module) requires changing one line, the constructor call, and nothing else.

```java
import java.util.List;
import java.util.ArrayList;
import java.util.LinkedList;

List<String> names = new ArrayList<>();
names.add("Diana");
// names only exposes List methods here, such as add, get, and remove.

List<String> alsoNames = new LinkedList<>();
alsoNames.add("Diana");
// alsoNames is backed by a completely different data structure,
// yet every line above still compiles and behaves the same way.
```

![A List reference backed by ArrayList today could be backed by LinkedList tomorrow without changing calling code](images/list/1784275590897-889514353.png)

*Coding to List keeps calling code stable even when the backing implementation changes.*

> **When You Genuinely Need the Concrete Type**
>
> If code needs an implementation specific method, such as Vector's legacy addElement, the variable has to be declared as that concrete class instead of List. This situation is rare in ordinary application code, which is exactly why coding to the interface is the default habit, not an absolute rule.

---

## 6. Common List Methods

A handful of methods cover the overwhelming majority of everyday List usage. Beyond the index based operations from section three, add appends to the end, remove deletes the first matching element (or the element at a given index), contains checks membership, and size reports how many elements are currently stored.

| Method | What It Does | Returns |
|---|---|---|
| add(element) | Appends an element to the end of the list | boolean |
| get(index) | Reads the element stored at a given index | The element |
| remove(element) | Removes the first matching element | boolean |
| contains(element) | Checks whether the element exists in the list | boolean |
| size() | Reports how many elements the list currently holds | int |

```java
import java.util.List;
import java.util.ArrayList;

List<String> fruits = new ArrayList<>();
fruits.add("Mango");
fruits.add("Apple");
fruits.add("Mango");

System.out.println(fruits.size());             // 3
System.out.println(fruits.contains("Apple"));   // true
fruits.remove("Mango");                          // removes only the first Mango
System.out.println(fruits);                      // [Apple, Mango]
fruits.clear();
System.out.println(fruits.isEmpty());            // true
```

---

## 7. A Real Example: A Shopping Cart

A shopping cart is a natural List: items are added in the order a shopper picks them up, the same item can legitimately appear twice, such as buying two identical notebooks, and an item can be removed if the shopper changes their mind. The example below builds one entirely against the List interface.

```java
import java.util.List;
import java.util.ArrayList;

public class ShoppingCart {
    public static void main(String[] args) {
        List<String> cart = new ArrayList<>();

        cart.add("Notebook");
        cart.add("Pen");
        cart.add("Notebook");   // buying two notebooks, duplicates are fine

        cart.remove("Pen");     // customer changed their mind

        for (String item : cart) {
            System.out.println("In cart: " + item);
        }

        System.out.println("Total items: " + cart.size());
    }
}
```

![A cart list grows with two add calls for Notebook, one add for Pen, then Pen is removed before iterating](images/list/1784275592325-71063983.png)

*A shopping cart is a List in the wild: ordered, index accessible, and tolerant of duplicates.*

---

## 8. Key Takeaways

- **List** is an interface in java.util that extends Collection, describing an ordered sequence of elements accessible by position.
- A List is both **ordered**, preserving insertion order on iteration, and tolerant of **duplicates**, unlike a Set.
- Elements are reached by a zero based **index** using get, set, and add, with indexOf searching for a value's position.
- The three main implementations are **ArrayList** (resizable array), **LinkedList** (doubly linked nodes), and **Vector** (synchronized array), each detailed in its own topic next.
- Idiomatic Java declares a variable's type as **List** and only names the concrete class at construction time, keeping calling code stable if the implementation ever changes.
- A shopping cart, an ordered, duplicate tolerant, index accessible sequence of items, is a natural real world example of a List.
