# Array Traversal

*Java › Arrays*

Source: https://algorithmxlr8.io/languages/java/module-8-arrays/array-traversal

Almost nothing useful happens with an array until you visit its elements one by one. Printing scores, summing totals, searching for a value, they all start with the same basic act: **traversal**, walking every element in a defined order.  
Java gives you two main tools for this: the classic index-based **for loop**, and the simpler **for-each loop**. Knowing when each one fits, and how the pattern extends to 2D arrays and to walking backward, is the subject of this topic.

---

## 1. What Traversal Means

**Traversal** is the act of visiting every element of a data structure exactly once, in some defined order, usually to read, process, accumulate, or transform something based on each value.  
For an array, the most natural order is simply front to back, index 0, then 1, then 2, and so on, though as this topic shows, that is a default, not a rule.

- **Printing**: displaying every value in an array, one per line or on a single row.
- **Accumulating**: computing a running sum, average, minimum, or maximum across all elements.
- **Searching**: checking every element until a match is found, or confirming none exists.
- **Transforming**: producing a new value for every element, such as doubling each number in place.

---

## 2. The Classic for Loop

The classic for loop drives an explicit index variable from the first position to the last, giving you full control over exactly where you are in the array at every step.

![A classic for loop stepping the index i through values 0, 1, 2, 3, and 4](images/array-traversal/1784222352115-266443508.png)

*The index variable i advances one step at a time, giving you its exact position on every iteration.*

```java
int[] scores = {85, 92, 78, 90, 88};
int sum = 0;

for (int i = 0; i < scores.length; i++) {
    sum += scores[i];
}

System.out.println("Total: " + sum);
```

> **The index is what makes this loop powerful**
>
> Because you have i directly, you can do things a plain read-only pass cannot: compare an element to its neighbor, skip every other element, or overwrite scores[i] with a new value as you go.

---

## 3. The Enhanced for-each Loop

When you only need to read every value, without caring about its position, the for-each loop says exactly that and nothing more. It reads naturally as "for each score in scores", and Java quietly handles the indexing for you underneath.

```java
int[] scores = {85, 92, 78, 90, 88};
int sum = 0;

for (int score : scores) {
    sum += score;
}

System.out.println("Total: " + sum);
```

![A for-each loop moving through element values 10, 20, and 30 with no index ever visible](images/array-traversal/1784222354168-477990104.png)

*for-each hides the index entirely, you only ever see the values themselves.*

> **The loop variable is a copy, not a window into the array**
>
> for (int n : numbers) { n = n * 2; } does not change numbers at all. n is a fresh local copy of each element on every iteration, reassigning it only changes that copy, never the original array slot.

---

## 4. for Loop vs for-each: When to Use Which

Neither loop is strictly better, they suit different situations, and picking the right one mostly comes down to whether you need the index or need to write back into the array.

![Decision diagram: needing the index or mutation calls for a classic for loop, a read-only pass calls for for-each](images/array-traversal/1784222355624-401153606.png)

*Let what you actually need from the loop, not habit, decide which form to reach for.*

| Feature | Classic for loop | for-each loop |
|---|---|---|
| Access to the index | Yes | No |
| Can modify array elements | Yes, via the index | No, the loop variable is a copy |
| Best suited for | Needing position, or writing new values | A simple read-only pass over every value |

> **No real performance difference on arrays**
>
> A for-each loop over an array compiles down to essentially the same bytecode as an index-based loop. Choose based on what the loop actually needs to do, not on any assumption about speed.

---

## 5. Traversing 2D Arrays with Nested Loops

Visiting every element of a 2D array means walking every row, and within each row, walking every column. That maps directly onto one loop nested inside another, an outer loop over rows and an inner loop over that row's own elements.

![An outer loop walking each row, and an inner loop walking each column within that row, together visiting every element](images/array-traversal/1784222358584-538874576.png)

*Two loops, one nested inside the other, is the standard pattern for full 2D coverage.*

```java
int[][] grid = {
    {1, 2, 3},
    {4, 5},
    {6, 7, 8, 9}
};

for (int row = 0; row < grid.length; row++) {
    for (int col = 0; col < grid[row].length; col++) {
        System.out.print(grid[row][col] + " ");
    }
    System.out.println();
}
```

```java
for (int[] row : grid) {
    for (int value : row) {
        System.out.print(value + " ");
    }
    System.out.println();
}
```

---

## 6. Traversal Patterns: Forward and Backward

Front to back is the default, but nothing forces it. Starting the index at the last valid position and counting down produces a **backward traversal**, useful whenever you need to process an array from the end inward.

![Forward traversal starting at index 0 and moving toward the last index, backward traversal doing the reverse](images/array-traversal/1784222360222-130808926.png)

*Both directions visit every element exactly once, they just start from opposite ends.*

```java
int[] numbers = {10, 20, 30, 40, 50};

for (int i = numbers.length - 1; i >= 0; i--) {
    System.out.println(numbers[i]);
}
```

| Traversal Direction | Starting Point | Typical Use Case |
|---|---|---|
| Forward | index 0 | Most everyday processing: printing, summing, searching |
| Backward | the last valid index | Reverse output, or algorithms that naturally consume from the end |

> **Backward traversal avoids a classic shifting bug**
>
> When you remove or compact elements while scanning a resizable collection, walking backward means the part of the array you have already visited never shifts underneath you. It is a habit worth having even before you reach resizable collections later in this course.

---

## 7. A Real Example: Checking for a Palindrome Array

A palindrome check is a natural place to combine forward and backward traversal at the same time: a **left pointer** starts at index 0, a **right pointer** starts at the last index, and the two move toward each other, comparing values as they go.

![A left pointer starting at index 0 and a right pointer starting at the last index, moving toward each other](images/array-traversal/1784222361803-367494936.png)

*Two-pointer traversal walks forward from one end and backward from the other, meeting in the middle.*

```java
public static boolean isPalindrome(int[] numbers) {
    int left = 0;
    int right = numbers.length - 1;

    while (left < right) {
        if (numbers[left] != numbers[right]) {
            return false;
        }
        left++;
        right--;
    }

    return true;
}
```

For {1, 2, 3, 2, 1}, left and right keep finding equal values until they meet in the middle, and the method returns true. Any single mismatched pair anywhere along the way returns false immediately, without needing to finish the scan.

---

## 8. Key Takeaways

- Traversal means visiting every element of an array exactly once, in a defined order, to read, process, or accumulate something from each one.
- The classic index-based for loop exposes the position of each element and lets you write new values back into the array.
- The for-each loop is simpler for a plain read-only pass, but its loop variable is a copy, reassigning it never changes the underlying array.
- Traversing a 2D array nests one loop inside another, walking rows on the outside and, on the inside, each row's own elements using that row's own length.
- Forward traversal starts at index 0, backward traversal starts at the last valid index, and a two-pointer traversal can run both directions at once toward the middle.
- Pick the loop style based on what the task actually needs: index access or mutation calls for a classic for loop, a simple read-only pass calls for for-each.
