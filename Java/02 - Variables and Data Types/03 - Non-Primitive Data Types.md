# Non-Primitive Data Types

*Java › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/java/module-2-variables-and-data-types/non-primitive-data-types

The eight primitive types cover raw numbers, characters, and booleans, but real programs need more than that: text, collections of values, and custom objects that model actual real-world things like a user account or a bank transaction.  
**Non-primitive types**, also called **reference types**, are how Java represents everything more complex than a single primitive value. They behave differently from primitives in ways that matter for every program you write from here on.

---

## 1. What Counts as a Non-Primitive Type

Anything in Java that is not one of the eight primitives is a **non-primitive (reference) type**. The four most common categories are **String** (text), **arrays** (ordered collections of values), **classes** (your own custom object blueprints), and **interfaces** (contracts that classes agree to implement).

![Non-primitive types branching into String, arrays, classes, and interfaces](images/non-primitive-data-types/1784203024576-761080687.png)

*Every non-primitive type in Java falls into one of these four categories, and all of them are handled the same way in memory.*

Unlike primitives, which Java ships with a fixed set of exactly eight, the number of non-primitive types is unlimited. Every class you write, every array you declare, and every interface you implement creates a brand new reference type.

---

## 2. The Core Difference: Values vs References

A primitive variable stores its actual value directly. A reference variable does not store the object itself, it stores the **memory address** (a reference) of an object that lives somewhere else, on a region of memory called the **heap**.

![A primitive variable holds its value directly, a reference variable holds an address pointing to an object on the heap](images/non-primitive-data-types/1784203031211-176297524.png)

*This single distinction, value stored directly versus address stored as a pointer to the real data, explains nearly every behavioral difference between primitives and objects.*

```java
int x = 5;              // x directly holds the value 5
String s = "hello";     // s holds a reference, the actual text lives on the heap
```

---

## 3. Stack vs Heap

Local primitive variables and reference variables themselves both live on the **stack**, in the frame of the method that declared them. But when you create an object with **new**, the object's actual data is allocated on the **heap**, a much larger, shared memory region, and the stack variable only holds a reference pointing into that heap memory.

![A stack variable p holding a reference that points to a Point object living on the heap](images/non-primitive-data-types/1784203026496-587858806.png)

*The variable p on the stack does not contain the object, it contains a pointer to where the real Point object lives on the heap.*

```java
class Point {
    int x, y;
    Point(int x, int y) { this.x = x; this.y = y; }
}

Point p = new Point(3, 4); // p (a reference) lives on the stack
                             // the actual Point object lives on the heap
```

> **Why this distinction matters**
>
> The heap is managed by Java's **garbage collector**, which automatically frees an object's memory once nothing references it anymore. The stack, by contrast, is cleaned up automatically the instant a method returns. You never manually free memory in Java either way, but understanding which region a value lives in explains why objects can outlive the method that created them, as long as something still references them.

---

## 4. Two Variables, One Object

Because reference variables store an address rather than a copy of the data, two different variables can point to the exact same object. Changing the object through one variable is visible through the other, since there is really only one object involved.

![Two stack variables a and b both pointing to the same single Point object on the heap](images/non-primitive-data-types/1784203027978-878005946.png)

*a and b are two separate references, but they point to one shared object. Modifying it through a is visible through b too.*

```java
Point a = new Point(3, 4);
Point b = a;          // b now points to the SAME object as a

b.x = 99;
System.out.println(a.x); // 99, because a and b share one object
```

> **This is the single most common source of confusion for beginners**
>
> Assigning one reference variable to another (**b = a;**) does not copy the object, it copies the address. If you actually need an independent copy of an object's data, you must create a new object and copy the fields explicitly, or use a copy constructor.

---

## 5. Null: The Default Value for References

Primitives always have a real, usable default value like **0** or **false**. Reference types are different: their default value is **null**, a special value meaning "this reference does not point to any object at all".  
Attempting to use a null reference as if it pointed to a real object, for example calling a method on it, throws a **NullPointerException** at runtime, one of the most common exceptions in all of Java.

![A declared but unassigned reference points to null, while an assigned reference points to a real object](images/non-primitive-data-types/1784203029649-121976663.png)

*An uninitialized reference variable points to nothing at all, not to an empty or zeroed object.*

```java
Point p;         // instance field, defaults to null
String name = null; // explicitly set to null

if (name != null) {
    System.out.println(name.length());
} else {
    System.out.println("name has no value yet");
}
```

> **Always guard against null before dereferencing**
>
> A well-written Java method checks whether a reference is **null** before calling a method or accessing a field on it, whenever that reference might legitimately be unset. This one habit prevents the majority of NullPointerException crashes in real applications.

---

## 6. String: The Most-Used Reference Type

**String** is technically a class, not a primitive, even though it is used constantly and even supports a convenient literal syntax like **"hello"**. Java treats string literals specially through a mechanism called the **string pool**: identical literal text is stored only once and shared across every variable that uses it.

![Two string literals sharing one pooled object, versus new String() creating a separate heap object](images/non-primitive-data-types/1784203032765-905796866.png)

*Literal strings with identical text share a single pooled object. Using new String() always forces a distinct, separate object.*

```java
String a = "cat";
String b = "cat";
System.out.println(a == b); // true, both point to the same pooled object

String c = new String("cat");
System.out.println(a == c); // false, c is a separate object on the heap
System.out.println(a.equals(c)); // true, the actual text content matches
```

> **Use .equals(), never ==, to compare String content**
>
> The **==** operator on reference types compares addresses, not content. Two Strings with identical text can still fail a **==** check if one was created with **new**. Always use **.equals()** when comparing what a String actually contains.

---

## 7. Arrays as Reference Types

An **array** is also a reference type: the array variable holds an address pointing to a block of memory on the heap that holds the actual elements in sequence. This is true even for an array of primitives, like **int[]**, the individual **int** values are primitives, but the array object containing them is a reference type.

![An array reference variable pointing to the actual array object holding its elements on the heap](images/non-primitive-data-types/1784203034442-424533206.png)

*The array variable itself is just a reference. The real block of elements lives on the heap, same as any other object.*

```java
int[] nums = {10, 20, 30, 40}; // nums is a reference to a heap-allocated array
int[] alias = nums;             // alias points to the SAME array
alias[0] = 999;
System.out.println(nums[0]);    // 999, since nums and alias share one array
```

---

## 8. Classes and Interfaces as Types

Every class you define becomes a new reference type you can declare variables of. Creating an object with **new** allocates that object on the heap and gives you back a reference to it. **Interfaces** are also reference types, though you cannot instantiate an interface directly, you can only declare a variable of an interface type and assign it an object of some class that implements that interface.

```java
interface Shape {
    double area();
}

class Circle implements Shape {
    double radius;
    Circle(double radius) { this.radius = radius; }
    public double area() { return Math.PI * radius * radius; }
}

Shape s = new Circle(2.0); // s is declared as the interface type, holding a Circle object
System.out.println(s.area());
```

| Aspect | Primitive types | Non-primitive (reference) types |
|---|---|---|
| What is stored | The actual value | An address pointing to the object |
| Memory region | Stack (for locals) | Object data on the heap, reference on the stack |
| Default value | 0, false, or the null character | null |
| Can be null | No | Yes |
| Created with new | No | Usually yes (except String literals and array literals) |

---

## 9. Key Takeaways

- **Non-primitive (reference) types** include String, arrays, classes, and interfaces, and their number is unlimited, unlike the fixed set of eight primitives.
- A reference variable stores an **address** pointing to an object on the **heap**, not the object's data directly.
- Multiple reference variables can point to the exact same object, so changes made through one are visible through the other.
- The default value of any reference type is **null**, meaning it points to no object. Dereferencing a null reference throws a **NullPointerException**.
- Compare reference-type content with **.equals()**, never **==**, since **==** compares addresses, not the underlying data.
- Arrays are reference types too, even arrays of primitives, since the array object itself always lives on the heap.
