# Array Utility Methods

*Java › Arrays*

Source: https://algorithmxlr8.io/languages/java/module-8-arrays/array-utility-methods

A plain array has almost no built-in behavior. It cannot print itself readably, cannot compare its own contents to another array, and cannot resize itself. All of that logic lives instead in one dedicated helper class: **java.util.Arrays**.  
This topic walks through the utility methods you will reach for constantly: printing an array, filling it, comparing it, copying it into a new array, and searching a sorted one, each with a real, working example.

---

## 1. The java.util.Arrays Class

Arrays is a utility class, every method on it is **static**, called directly on the class name rather than on an array instance. You bring it into scope with a single import: import java.util.Arrays;.  
Almost every common array task beyond basic indexing, printing, comparing, copying, searching, sorting, has a ready-made method here instead of needing to be hand-written with a loop every time.

![The Arrays class as a hub connecting to toString, fill, equals, copyOf and copyOfRange, and binarySearch](images/array-utility-methods/1784222631025-759093046.png)

*One utility class, a handful of static methods, each solving one common array task.*

| Method | What It Does |
|---|---|
| Arrays.toString | Builds a readable, comma separated string of an array's elements. |
| Arrays.fill | Overwrites every element, or a chosen range, with a single value. |
| Arrays.equals | Compares two arrays element by element for equal contents. |
| Arrays.copyOf | Builds a new array of a chosen length, copied from an existing one. |
| Arrays.copyOfRange | Builds a new array from a specific slice of an existing one. |
| Arrays.binarySearch | Finds the index of a value in an already sorted array. |

> **These methods do not modify what you would not expect**
>
> Arrays.equals, Arrays.copyOf, Arrays.copyOfRange, and Arrays.binarySearch never change the array you pass in, they only read it. Arrays.fill is the one method in this list that deliberately mutates the array you give it.

---

## 2. Arrays.toString: Printing an Array Readably

Passing an array directly to System.out.println does not print its values, arrays never override the default toString behavior every object inherits, so you get an unhelpful string built from the element type and a memory-derived hash code instead.  
Arrays.toString solves this directly: it returns a proper, readable string listing every element separated by commas inside square brackets.

![Printing an array directly produces an unreadable type and hash code string, Arrays.toString produces a comma separated readable list](images/array-utility-methods/1784222632988-125588153.png)

*The exact same array, two very different printed results depending on which one you call.*

```java
import java.util.Arrays;

int[] numbers = {10, 20, 30};

System.out.println(numbers);                  // something like [I@1540e19d
System.out.println(Arrays.toString(numbers));  // [10, 20, 30]
```

> **2D arrays need deepToString instead**
>
> Arrays.toString on a 2D array prints each inner row as its own unhelpful type and hash code string, not its actual values. Arrays.deepToString(grid) recurses into every nested row and prints the real, fully readable contents.

---

## 3. Arrays.fill: Filling an Array With a Value

Arrays.fill overwrites array elements with a single given value, useful for resetting an array to a known state or seeding it with a sentinel before real data arrives. A second overload accepts a start and end index to fill only part of the array.

![Before Arrays.fill every slot holds 0, after calling Arrays.fill with 7 every slot holds 7](images/array-utility-methods/1784222634509-809557221.png)

*A single call replaces every element with the same value in one pass.*

```java
import java.util.Arrays;

int[] numbers = new int[5];
Arrays.fill(numbers, 7);
System.out.println(Arrays.toString(numbers)); // [7, 7, 7, 7, 7]

Arrays.fill(numbers, 1, 3, 0); // fill indices 1 and 2 only, index 3 is excluded
System.out.println(Arrays.toString(numbers)); // [7, 0, 0, 7, 7]
```

> **fill without a range touches the whole array**
>
> Calling Arrays.fill(numbers, 0) with just two arguments overwrites every single element, not just the first one. Reach for the four argument overload, with explicit start and end indices, whenever you only mean to touch part of the array.

---

## 4. Arrays.equals: Comparing Two Arrays for Content

The double equals operator, when used on two array variables, checks whether they refer to the exact same array object in memory, not whether their contents match. Two separately created arrays holding identical values are never double-equals equal to each other.  
Arrays.equals answers the question most people actually mean to ask: do these two arrays hold the same values, in the same order.

![The double equals operator compares object references and returns false for equal contents, Arrays.equals compares elements and returns true](images/array-utility-methods/1784222636175-289032179.png)

*Same values, different result, depending entirely on which comparison you use.*

```java
import java.util.Arrays;

int[] a = {1, 2, 3};
int[] b = {1, 2, 3};

System.out.println(a == b);              // false, two different array objects
System.out.println(Arrays.equals(a, b)); // true, identical contents
```

| Comparison | What It Checks | Result for These Arrays |
|---|---|---|
| a == b | Whether both variables reference the exact same array object | false |
| Arrays.equals(a, b) | Whether every element at every index matches | true |

> **2D arrays need deepEquals instead**
>
> Arrays.equals on a 2D array only compares the outer row references, not what is inside each row, so it can return false even when every actual value matches. Arrays.deepEquals(g1, g2) recurses into every nested row and compares the real contents.

---

## 5. Arrays.copyOf and Arrays.copyOfRange

Arrays.copyOf builds a brand new array of a length you choose, copying values from the start of the original. A longer target length pads the extra slots with default values, a shorter target length simply truncates.  
Arrays.copyOfRange is more surgical: it builds a new array from a specific slice of the original, given a starting index and an ending index that is not itself included.

![An original array of length 5 copied three ways: grown to length 8 with padding, shrunk to length 3, and sliced from index 1 to 4](images/array-utility-methods/1784222637739-177369317.png)

*copyOf changes the overall size from the start, copyOfRange cuts out one specific middle section.*

```java
import java.util.Arrays;

int[] original = {1, 2, 3, 4, 5};

int[] grown = Arrays.copyOf(original, 8);
System.out.println(Arrays.toString(grown)); // [1, 2, 3, 4, 5, 0, 0, 0]

int[] shrunk = Arrays.copyOf(original, 3);
System.out.println(Arrays.toString(shrunk)); // [1, 2, 3]

int[] slice = Arrays.copyOfRange(original, 1, 4);
System.out.println(Arrays.toString(slice)); // [2, 3, 4], index 4 is excluded
```

| Method | Signature | What It Produces |
|---|---|---|
| Arrays.copyOf | copyOf(array, newLength) | A new array of newLength, padded with defaults or truncated as needed |
| Arrays.copyOfRange | copyOfRange(array, from, to) | A new array holding just the elements from index from up to, but not including, index to |

> **The end index is exclusive**
>
> copyOfRange(original, 1, 4) returns elements at indices 1, 2, and 3, never index 4. Forgetting that the second index is exclusive is an easy off by one mistake when slicing an array.

---

## 6. Arrays.binarySearch: Searching a Sorted Array

Arrays.binarySearch locates a value's index far faster than scanning element by element, by repeatedly checking the middle of the remaining range and discarding the half that cannot contain the target. This only works correctly when the array is already sorted, a requirement the next topic covers in depth.  
When the value is found, binarySearch returns its index. When it is not found, it returns a negative number that still encodes where the value would need to be inserted to keep the array sorted.

![Binary search on a sorted array repeatedly checks the middle element and narrows to the left or right half](images/array-utility-methods/1784222639555-134282741.png)

*Each comparison eliminates roughly half of the remaining possibilities, which is what makes binary search so fast.*

```java
import java.util.Arrays;

int[] sorted = {10, 20, 30, 40, 50};

int index = Arrays.binarySearch(sorted, 30);
System.out.println(index); // 2

int missing = Arrays.binarySearch(sorted, 25);
System.out.println(missing); // negative, encodes where 25 would be inserted
```

> **An unsorted array gives a silently wrong answer**
>
> Calling Arrays.binarySearch on an array that is not actually sorted does not throw an exception, it simply may return the wrong index, or wrongly report a value as missing. There is no built-in check, the responsibility to sort first is entirely yours.

---

## 7. A Real Example: Fixing a Sensor Reading Log

A small weather station logs a temperature reading every hour, but occasionally a sensor glitch leaves a placeholder zero instead of a real value. This example uses several Arrays methods together to snapshot, patch, inspect, slice, and search that log.

```java
import java.util.Arrays;

int[] readings = {68, 70, 0, 72, 75, 0, 74}; // 0 marks a missing sensor reading

int[] original = Arrays.copyOf(readings, readings.length); // snapshot before fixing

Arrays.fill(readings, 2, 3, 71); // patch the missing reading at index 2
Arrays.fill(readings, 5, 6, 73); // patch the missing reading at index 5

System.out.println(Arrays.toString(original)); // [68, 70, 0, 72, 75, 0, 74]
System.out.println(Arrays.toString(readings));  // [68, 70, 71, 72, 75, 73, 74]
System.out.println(Arrays.equals(original, readings)); // false, the log was patched

int[] lastThreeDays = Arrays.copyOfRange(readings, 4, 7);
System.out.println(Arrays.toString(lastThreeDays)); // [75, 73, 74]

int[] sortedReadings = Arrays.copyOf(readings, readings.length);
Arrays.sort(sortedReadings);
System.out.println(Arrays.binarySearch(sortedReadings, 72)); // the index of 72 once sorted
```

Notice that copyOf is used here for two different purposes: first to keep an unpatched snapshot for comparison, and later to get a separate array to sort, so that sorting never disturbs the original hourly order in readings.

---

## 8. Key Takeaways

- java.util.Arrays is a utility class of static helper methods, since a plain array itself has almost no built-in behavior beyond its length field.
- Arrays.toString produces a readable, comma separated view of an array's contents, printing the array directly instead prints an unhelpful type and hash code string.
- Arrays.fill overwrites every element with a single value, or just a chosen range when called with explicit start and end indices.
- The double equals operator on two arrays compares object identity, not contents, Arrays.equals is what actually compares elements to check whether two arrays hold the same values.
- Arrays.copyOf builds a new array of a chosen length, padding or truncating as needed, Arrays.copyOfRange builds a new array from one specific slice of an existing array.
- Arrays.binarySearch finds a value's index far faster than scanning one by one, but only produces a correct result on an array that is already sorted.
