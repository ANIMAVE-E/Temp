# Jagged Arrays

*Java › Arrays*

Source: https://algorithmxlr8.io/languages/java/module-8-arrays/jagged-arrays

The 2D arrays covered so far have all been **rectangular**: every row holds the same number of columns. Real data is not always that tidy.  
A **jagged array** is a two-dimensional array where rows are allowed to have different lengths, named for the uneven, jagged edge it forms when you sketch it out row by row.

Jagged arrays are not a special Java feature bolted on for this one case, they fall directly out of the array of arrays mental model from the previous topic. Once you see why that is true, jagged arrays stop looking like an exception and start looking like the natural, default behavior.

---

## 1. What Is a Jagged Array

In a rectangular 2D array, every row array happens to have the same length. A jagged array simply drops that constraint: row 0 might hold two values, row 1 might hold four, and row 2 might hold just one.  
Both are still, structurally, an outer array of row references. The only difference is whether those row arrays were all created with the same size or not.

![A rectangular array where every row has length 3, next to a jagged array where rows have lengths 2, 4, and 1](images/jagged-arrays/1784222224774-415692476.png)

*Rectangular and jagged arrays are built from the exact same mechanism, only the row sizes differ.*

- **Triangular data**: structures like Pascal's triangle, where each row is naturally one element longer than the last.
- **Sparse or variable records**: a classroom where each row holds a different number of students, or a survey where each respondent answered a different number of questions.
- **Memory efficiency**: avoiding wasted space by not padding short rows out to match the longest row.

---

## 2. Why Jagged Arrays Are Natural in Java

Recall that a Java 2D array is really an outer array holding references to independent row arrays. Nothing in that structure requires the row arrays to be the same size, they are simply separate objects that happen to sit next to each other in the outer array.  
This is different from languages with true native multi-dimensional arrays, a single contiguous block of memory addressed with a fixed row width. In that model, every row is forced to be the same length by construction, and representing jagged data requires an extra layer of indirection on top. In Java, jagged is not an add-on, it is simply what an array of arrays already supports for free.

![An outer jagged array holding three row references with lengths 2, 4, and 1](images/jagged-arrays/1784222226831-544957257.png)

*Each row is its own independent array object, so nothing forces them to share a length.*

> **Rectangular is a special case, not the default**
>
> A rectangular 2D array is really just a jagged array where every row happens to have been allocated with the same size. Java does not track or enforce rectangularity anywhere, it is purely a byproduct of how you chose to build the rows.

---

## 3. Declaring and Building a Jagged Array

One common way to build a jagged array is to allocate only the outer array first, with the column dimension left empty, and then assign each row separately with whatever size that row actually needs.

![Allocate the outer array with 3 rows and no columns, then assign each row separately with its own size](images/jagged-arrays/1784222228445-777694243.png)

*The outer array exists immediately, but each row stays null until you explicitly assign it.*

```java
int[][] jagged = new int[3][]; // 3 rows, no columns allocated yet

jagged[0] = new int[]{1, 2};
jagged[1] = new int[]{1, 2, 3, 4};
jagged[2] = new int[]{1};
```

> **An unassigned row is null, not empty**
>
> Right after new int[3][], every row reference is null, not a zero-length array. Reading jagged[1][0] before assigning row 1 throws a NullPointerException, not an ArrayIndexOutOfBoundsException, because there is no row array there yet at all.

---

## 4. Initializing with Nested Literals of Different Lengths

When the row values are known up front, nested array literals are the most direct way to build a jagged array, each inner group of braces simply has however many values it needs.

```java
int[][] jagged = {
    {1, 2},
    {1, 2, 3, 4},
    {1}
};

System.out.println(jagged[0].length); // 2
System.out.println(jagged[1].length); // 4
System.out.println(jagged[2].length); // 1
```

| Row Index | Row Length | Values |
|---|---|---|
| 0 | 2 | 1, 2 |
| 1 | 4 | 1, 2, 3, 4 |
| 2 | 1 | 1 |

---

## 5. Traversing a Jagged Array Safely

Traversal follows the same nested loop pattern as any 2D array, with one important adjustment: the inner loop's bound must come from that specific row, not from a single number assumed to apply to every row.

![The inner loop bound must read jagged at the current row, then length, never a single fixed column count](images/jagged-arrays/1784222230071-867053457.png)

*Each row supplies its own length for the inner loop, since rows are not guaranteed to match.*

```java
int[][] jagged = {
    {1, 2},
    {1, 2, 3, 4},
    {1}
};

for (int row = 0; row < jagged.length; row++) {
    for (int col = 0; col < jagged[row].length; col++) {
        System.out.print(jagged[row][col] + " ");
    }
    System.out.println();
}
```

> **Do not reuse row 0's length for every row**
>
> Writing the inner bound as col < jagged[0].length instead of col < jagged[row].length works fine for row 0, then throws an ArrayIndexOutOfBoundsException the moment it reaches a shorter row like row 2 above.

---

## 6. A Real Example: Pascal's Triangle

Pascal's triangle is a classic structure where row i naturally holds exactly i plus one values, each one computed from the row above it. That growing row length makes it a textbook fit for a jagged array rather than a padded rectangular one.

![Pascal's triangle drawn as four growing rows: 1, then 1 1, then 1 2 1, then 1 3 3 1](images/jagged-arrays/1784222231693-585576839.png)

*Each row is one element longer than the last, exactly the shape a jagged array is built for.*

```java
int rows = 6;
int[][] triangle = new int[rows][];

for (int i = 0; i < rows; i++) {
    triangle[i] = new int[i + 1];
    triangle[i][0] = 1;
    triangle[i][i] = 1;
    for (int j = 1; j < i; j++) {
        triangle[i][j] = triangle[i - 1][j - 1] + triangle[i - 1][j];
    }
}

for (int[] row : triangle) {
    for (int value : row) {
        System.out.print(value + " ");
    }
    System.out.println();
}
```

---

## 7. Jagged vs Rectangular: When to Use Each

Both shapes are the same underlying structure, so the choice comes down to whether the data you are modeling genuinely has a uniform width or not.

![A simple decision: if every row needs the same length, use a rectangular array, otherwise use a jagged array](images/jagged-arrays/1784222233593-560503456.png)

*The deciding question is always about the shape of the real data, not a technical limitation of either form.*

| Situation | Better Fit |
|---|---|
| Every row genuinely needs the same number of columns, like a fixed size game board | Rectangular 2D array |
| Row sizes vary by nature, like Pascal's triangle or a classroom with a different student count per row | Jagged array |
| You want to avoid wasting memory padding short rows out to match the longest row | Jagged array |

> **A real memory saving, not just a style choice**
>
> A rectangular array sized to fit its longest row wastes space on every shorter row that gets padded with unused default values. A jagged array only ever allocates exactly what each row needs.

---

## 8. Key Takeaways

- A jagged array is a 2D array whose rows are independent array objects, allowed to have different lengths.
- This is possible in Java specifically because a 2D array is already an array of array references, nothing requires those references to point to equal-length arrays.
- Build one by allocating only the outer array with new type[n][], then assigning each row separately, or by using nested literals whose inner groups are different sizes.
- Always bound the inner traversal loop with jagged[row].length, never a single fixed column count, to avoid an ArrayIndexOutOfBoundsException on shorter rows.
- Pascal's triangle, where row i naturally holds i plus one values, is a genuine real world case that maps perfectly onto a jagged array.
- Choose a jagged array when row sizes truly vary, and a rectangular array when every row needs the same fixed width.
