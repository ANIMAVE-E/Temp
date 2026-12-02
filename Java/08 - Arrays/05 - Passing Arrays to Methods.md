# Passing Arrays to Methods

*Java › Arrays*

Source: https://algorithmxlr8.io/languages/java/module-8-arrays/passing-arrays-to-methods

Passing an int to a method and passing an array to a method look identical at the call site, just a name inside parentheses. They behave completely differently once execution actually crosses into that method.  
Understanding why comes down to one idea: **arrays are reference types**. Once that clicks, mutation through a method parameter, returning arrays, and the difference between passing an element versus passing the whole array all become predictable instead of mysterious.

---

## 1. Arrays Are Reference Types

A variable of a primitive type, like int or double, holds its actual value directly. An array variable is different: it holds a **reference**, essentially an address, that points to where the real array object lives on the heap.  
This distinction is not just trivia, it is the entire reason arrays behave differently than primitives the moment they cross a method boundary.

![A variable named numbers holding a reference that points to the actual array object on the heap](images/passing-arrays-to-methods/1784222486943-262717492.png)

*The variable itself is small and just points elsewhere, the real data lives in the array object it references.*

| Variable Type | What It Holds |
|---|---|
| Primitive, like int or double | The actual value itself |
| Array, a reference type | A reference pointing to the array object on the heap |

---

## 2. Passing an Array to a Method

An array parameter in a method signature looks like any other parameter, the element type followed by square brackets, then a parameter name. Calling the method with an existing array variable passes that array in.

```java
public static void printArray(int[] values) {
    for (int value : values) {
        System.out.print(value + " ");
    }
    System.out.println();
}

int[] numbers = {1, 2, 3};
printArray(numbers);
```

> **Array length is not part of the parameter type**
>
> A parameter declared as int[] values accepts an array of any length, three elements, three hundred, or zero. If a method genuinely requires a specific length, that has to be checked explicitly inside the method body, the compiler will not enforce it.

---

## 3. Why a Method Can Mutate the Caller's Array

Java is always **pass by value**. For a reference type like an array, the value being copied into the parameter is the reference itself, not the array's contents. That copied reference still points at the exact same array object on the heap as the caller's original variable.  
Two different variable names, the caller's and the method's, end up pointing at one shared array. A mutation made through either name changes the one array both of them are looking at.

![Both the caller's variable numbers and the method's parameter arr point to the same single array object on the heap](images/passing-arrays-to-methods/1784222489288-853513673.png)

*There is only ever one array here, two different names both point straight at it.*

```java
public static void zeroOutFirst(int[] values) {
    values[0] = 0;
}

int[] numbers = {10, 20, 30};
zeroOutFirst(numbers);
System.out.println(numbers[0]); // 0, the caller's own array was actually changed
```

![Before the call numbers holds 10, 20, 30, the method sets index 0 to 99, after the call numbers holds 99, 20, 30](images/passing-arrays-to-methods/1784222494327-934053177.png)

*The caller sees the mutation immediately after the call returns, because it was always the same array.*

> **A phrase worth remembering**
>
> The precise way to describe this is "pass by value of the reference." Java never passes an object itself into a method, it always passes a copy of whatever reference variable points at that object.

---

## 4. Passing Individual Elements vs the Whole Array

Passing a single element, like numbers[0], is a completely different situation from passing the array itself. An individual int element is a primitive value, so passing it copies just that one value, and changes made to the parameter inside the method never travel back out.

![Passing a single element copies one primitive value with no effect on the array, passing the array itself copies a reference and allows mutation](images/passing-arrays-to-methods/1784222490924-394490122.png)

*The difference is entirely about what kind of value gets copied: one int, or one reference to a shared array.*

```java
public static void tryToDouble(int value) {
    value = value * 2; // only changes this local copy
}

public static void doubleAll(int[] values) {
    for (int i = 0; i < values.length; i++) {
        values[i] = values[i] * 2; // changes the shared array
    }
}

int[] numbers = {1, 2, 3};

tryToDouble(numbers[0]);
System.out.println(numbers[0]); // still 1, unaffected

doubleAll(numbers);
System.out.println(numbers[0]); // 2, actually changed
```

> **A very common beginner surprise**
>
> It is easy to expect tryToDouble(numbers[0]) to behave the same way as passing the whole array, since both look like "passing part of the array." They do not: numbers[0] hands over a plain int, with no connection back to the array once inside the method.

---

## 5. Returning an Array from a Method

A method can return an array just like it can return any other type, simply by declaring the array type as the return type and returning a reference to some array, whether newly created or one it was given.

![A method builds a new array locally, returns a reference to it, and the caller's variable ends up pointing to that array](images/passing-arrays-to-methods/1784222492746-497444839.png)

*Returning an array hands the caller a reference to whatever array the method built or chose to return.*

```java
public static int[] createRange(int n) {
    int[] result = new int[n];
    for (int i = 0; i < n; i++) {
        result[i] = i;
    }
    return result;
}

int[] range = createRange(5); // {0, 1, 2, 3, 4}
```

---

## 6. A Real Example: Filtering and Mutating

A small utility class often needs both patterns at once: a method that mutates the array it was given in place, and a separate method that leaves the original alone and returns a brand new array with just the values that matter.

```java
public static void doubleInPlace(int[] values) {
    for (int i = 0; i < values.length; i++) {
        values[i] *= 2;
    }
}

public static int[] filterEvens(int[] values) {
    int count = 0;
    for (int value : values) {
        if (value % 2 == 0) count++;
    }

    int[] result = new int[count];
    int index = 0;
    for (int value : values) {
        if (value % 2 == 0) {
            result[index++] = value;
        }
    }
    return result;
}
```

```java
int[] original = {1, 2, 3, 4, 5, 6};

int[] evens = filterEvens(original);
System.out.println(java.util.Arrays.toString(evens)); // [2, 4, 6]

doubleInPlace(original);
System.out.println(java.util.Arrays.toString(original)); // [2, 4, 6, 8, 10, 12]
```

filterEvens leaves original completely untouched and hands back a fresh array. doubleInPlace does the opposite on purpose, it reaches into original through the shared reference and changes it directly. Naming a method clearly, InPlace versus a plain noun like filterEvens, is a real habit that helps callers predict which behavior they are getting.

---

## 7. Defensive Copying: Protecting a Stored Array

Shared references cut both ways. If a class stores the exact array reference it was handed in its constructor, the caller can keep a copy of that same reference outside the object and mutate it later, silently changing the object's internal state from the outside.  
The common fix is a **defensive copy**: instead of storing the reference you were given, store a fresh copy of the array, so the object's internal data can never be reached from outside it.

![A method receives the caller's array, makes its own copy, and stores that copy instead of the original reference](images/passing-arrays-to-methods/1784222495797-272942642.png)

*Copying on the way in severs the connection to the caller's original array entirely.*

```java
public class ScoreBoard {
    private int[] scores;

    public ScoreBoard(int[] scores) {
        this.scores = scores.clone(); // store a copy, not the caller's reference
    }
}
```

> **The mechanics of copying come next**
>
> clone(), Arrays.copyOf, and the other real ways to actually copy an array are covered in full in the next topic, copying arrays. For now, the key idea is simply that storing a caller's array reference directly is a common source of subtle bugs.

---

## 8. Key Takeaways

- An array variable holds a reference to the array object on the heap, not the array's data directly, this is why arrays behave differently than primitives across a method call.
- Java is always pass by value, but for a reference type like an array, the value copied is the reference itself, so the caller's variable and the method's parameter end up pointing at the exact same array object.
- Because both names point to the same array, any mutation made through the parameter, such as values[0] = 0, is visible to the caller immediately after the call returns.
- Passing a single primitive element, like numbers[0], only passes a copy of that one value, changes inside the method never reach the original array.
- A method can build and return a brand new array just like any other return type, useful whenever a method needs to produce fresh data instead of mutating what it was given.
- When a class stores a caller-provided array for later use, making a defensive copy on the way in prevents the caller from mutating the object's internal state from outside.
