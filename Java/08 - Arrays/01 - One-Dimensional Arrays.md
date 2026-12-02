# One-Dimensional Arrays

*Java › Arrays*

Source: https://algorithmxlr8.io/languages/java/module-8-arrays/one-dimensional-arrays

Every variable you have used so far holds exactly one value: one int, one double, one boolean.  
An **array** changes that. It is a single variable that holds a fixed number of values of the same type, all sitting together in memory and reachable by a numeric position called an **index**.

Arrays are the foundation almost every other data structure in Java builds on. Before reaching for an ArrayList or a HashMap later in this course, you need a solid mental model of what a plain array actually is: how it is declared, how it is created, how it gets filled with values, and what happens when you ask for an index that does not exist.

---

## 1. What Is an Array

An array is an **ordered, fixed-size collection** of values that all share the same declared type. Each value in the array is called an **element**, and each element has a numeric **index** that identifies its position, starting at zero for the very first element.  
Think of an array as a row of labeled boxes sitting side by side in memory. You cannot add a sixth box to a five-box array later, but you can freely read or overwrite the value inside any existing box.

![An array named numbers with five indexed slots holding values 10, 20, 30, 40, and 50](images/one-dimensional-arrays/1784221975678-637522702.png)

*Five elements, indices 0 through 4, each slot holding one value of the same type.*

- **Fixed size**: once created, an array cannot grow or shrink, its length is locked in permanently at creation time.
- **Homogeneous type**: every element holds the same declared type, all int, all String, and so on.
- **Zero-indexed**: the first element sits at index 0, and the last element sits at index length minus one.
- **Contiguous storage**: elements are stored back to back in memory, which is what makes index based access so fast.

---

## 2. Declaring an Array

Declaring an array variable tells the compiler that this variable will refer to an array of a particular type. In Java the square brackets can legally sit right after the type, or right after the variable name, but only one of these styles is considered idiomatic.

```java
int[] numbers;      // preferred: bracket attaches to the type
int numbers2[];      // legal, C-style, discouraged in Java
```

| Declaration Style | Example | Recommended |
|---|---|---|
| Java style, bracket after the type | int[] numbers; | Yes |
| C style, bracket after the variable name | int numbers[]; | No, legal but avoid it |

> **A sneaky multi-declaration bug**
>
> With int[] a, b; both a and b are arrays.  
> With the C-style int a[], b; only a is an array, b is an ordinary int. This inconsistency is one more reason the community has standardized on attaching the brackets to the type.

---

## 3. Instantiating an Array

Declaring a variable does not create an array, it only reserves a name for one. Creating the actual array object happens with the **new** keyword, which allocates memory for the number of elements you specify and fills every slot with a type-appropriate **default value**.  
The size you pass to new is fixed forever. There is no way to resize an array after it has been created, you would need to create a brand new, larger array and copy the old values into it.

![Declare a variable, then instantiate with new to allocate the array and fill it with default values](images/one-dimensional-arrays/1784221977753-48799138.png)

*Declaration reserves a name, instantiation actually allocates the array and fills every slot with a default.*

```java
int[] numbers = new int[5];
System.out.println(numbers[0]); // 0, the default value for int

boolean[] flags = new boolean[3];
System.out.println(flags[0]);   // false, the default for boolean

String[] names = new String[3];
System.out.println(names[0]);   // null, the default for any object type
```

| Element Type | Default Value |
|---|---|
| int, long, short, byte | 0 |
| double, float | 0.0 |
| boolean | false |
| char | the null character, unicode value 0 |
| String or any object reference | null |

> **Default values can hide a NullPointerException**
>
> An array of String or any other object type starts out full of null references, not empty strings. Calling a method on an unassigned element, such as names[0].length(), throws a NullPointerException at run time because that slot is still null.

---

## 4. The Three Ways to Initialize an Array

Java gives you three equivalent ways to get real values into an array. All three end up producing the same kind of array object, they just differ in how much you write and when the values must be known.

![Three parallel forms of array initialization: assign each index, use new with a value list, or use a shorthand literal](images/one-dimensional-arrays/1784221979471-638080245.png)

*All three forms are equivalent at run time, choose whichever reads clearest for the situation.*

```java
// Form 1: declare, then assign each index individually
int[] a = new int[3];
a[0] = 10;
a[1] = 20;
a[2] = 30;

// Form 2: declare and instantiate with an initializer list
int[] b = new int[]{10, 20, 30};

// Form 3: array literal shorthand, legal only at the point of declaration
int[] c = {10, 20, 30};
```

> **The shorthand form has one restriction**
>
> int[] c = {10, 20, 30}; only compiles as part of a variable's declaration. Writing c = {10, 20, 30}; on a later, separate line does not compile, at that point you must fall back to Form 2, c = new int[]{10, 20, 30};.

---

## 5. Accessing and Modifying Elements

Once an array holds values, you read or overwrite a single element by placing its index inside square brackets after the array's name. Indexing works identically whether you are reading a value out or assigning a new one in.

![Accessing index 2 of the scores array returns the value stored at that position](images/one-dimensional-arrays/1784221981046-41269856.png)

*Index access is a direct, constant-time lookup into the array's underlying memory.*

```java
int[] scores = {85, 92, 78, 90, 88};

int firstScore = scores[0];   // reads 85
scores[2] = 100;               // overwrites the third element

for (int i = 0; i < scores.length; i++) {
    System.out.println("Index " + i + ": " + scores[i]);
}
```

This small example, a list of exam scores, is a realistic use case: instead of five separate variables named score1 through score5, one array named scores holds all of them, and a loop can process every value without hardcoding five separate statements.

---

## 6. The length Field and Fixed Size

Every array carries a public field named **length** that reports how many elements it holds. This is a field, not a method, so it is accessed without parentheses, which trips up beginners coming from Strings, where length() is a method that does need parentheses.

![numbers.length reads a field directly, while text.length() calls a method that computes a result](images/one-dimensional-arrays/1784221983597-898256695.png)

*length on an array is a field lookup. length() on a String is a method call. They look similar and behave very differently.*

```java
int[] numbers = {10, 20, 30, 40};
System.out.println(numbers.length); // 4, a field, no parentheses

String text = "hello";
System.out.println(text.length());  // 5, a method, parentheses required
```

> **length never changes**
>
> numbers.length always reflects the array's original size from the moment it was created with new. There is no way to shrink or grow it in place, the field simply reports the fixed capacity you asked for.

---

## 7. Array Index Out Of Bounds

Valid indices for an array run from 0 up to length minus one, inclusive. Asking for any index outside that range, including a negative index, compiles perfectly fine but throws an **ArrayIndexOutOfBoundsException** the moment that line actually executes.  
Java performs this check at run time on every single array access, there is no way to disable it, and there is no way to catch it at compile time.

![Accessing index 5 on an array of length 5 throws an ArrayIndexOutOfBoundsException](images/one-dimensional-arrays/1784221985239-621850424.png)

*Index 5 does not exist on a five-element array, valid indices only go up to 4.*

```java
int[] numbers = {10, 20, 30};

try {
    System.out.println(numbers[3]); // valid indices here are 0, 1, 2
} catch (ArrayIndexOutOfBoundsException e) {
    System.out.println("Caught: " + e.getMessage());
}
```

| Index Expression | Valid on a length-5 array? |
|---|---|
| numbers[0] | Yes, the first element |
| numbers[4] | Yes, the last element |
| numbers[5] | No, throws ArrayIndexOutOfBoundsException |
| numbers[-1] | No, negative indices are never valid |

> **The classic off-by-one loop bug**
>
> Looping with i <= numbers.length instead of i < numbers.length is one of the most common beginner mistakes in Java, it always tries to read one index past the end of the array on the final iteration.

---

## 8. Key Takeaways

- An array is a single variable holding a fixed number of values of the same type, accessed by a zero-based index.
- Declaring an array, such as int[] numbers;, does not create it. Instantiating with new, such as new int[5], actually allocates the array and fills it with default values.
- There are three equivalent ways to write initial values into an array: assign each index individually, use new type[] with an initializer list, or use the shorthand array literal at the point of declaration only.
- Numeric types default to 0 or 0.0, boolean defaults to false, and any object reference type, including String, defaults to null.
- An array's length field, no parentheses, is fixed forever once the array is created, valid indices always run from 0 to length minus one.
- Accessing an index outside that valid range throws an ArrayIndexOutOfBoundsException at run time, this is never caught by the compiler ahead of time.
