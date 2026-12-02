# Nested Loops

*Java › Loops*

Source: https://algorithmxlr8.io/languages/java/module-6-loops/nested-loops

Some problems are not flat, a single loop that visits a simple list of values, but genuinely two dimensional, like a grid, a table, or every pair formed by combining elements from two different collections. Handling that shape needs a loop inside another loop.  
A **nested loop** is exactly that, an outer loop whose body contains a complete inner loop. For every single pass the outer loop makes, the inner loop runs through its entire cycle from start to finish before the outer loop moves on.

---

## 1. What Are Nested Loops

A **nested loop** is simply one loop written inside the body of another. The outer loop controls how many times the entire inner loop runs, and the inner loop runs its own full cycle, from its own start to its own finish, once for every single pass of the outer loop.  
Any combination of loop types can be nested, a for inside a for, a while inside a for, or any other pairing, the nesting is about structure, not about which specific loop keywords are involved.

![The outer loop runs once per value of i, and for each of those passes the entire inner loop runs through every value of j before control returns to the outer loop](images/nested-loops/1784220509295-175038386.png)

*The inner loop is part of the outer loop body, so it is treated as a single step from the outer loop’s point of view.*

```java
public class BasicNestedLoop {
    public static void main(String[] args) {
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                System.out.println("i=" + i + ", j=" + j);
            }
        }
    }
}
```

---

## 2. Execution Order: Inner Completes Fully Per Outer Iteration

The order nested loops execute in follows one strict rule: the inner loop always runs to completion before the outer loop advances to its next value. The outer loop does not interleave with the inner loop, it pauses entirely while the inner loop does all of its own work.  
This means the total number of times the innermost body runs is the outer loop's iteration count multiplied by the inner loop's iteration count, not the sum of the two.

![The inner loop runs completely for i equal to 0, printing every value of j, and only then does the outer loop move on to i equal to 1 and repeat the same full inner cycle](images/nested-loops/1784220512173-674384755.png)

*Each full run of the inner loop counts as just one step of the outer loop.*

> **Total iterations multiply, they do not add**
>
> A nested loop where the outer loop runs 3 times and the inner loop runs 3 times on each pass executes its innermost body 9 times in total, 3 multiplied by 3, not 6, 3 plus 3. This is easy to get wrong when estimating how much work a piece of nested loop code actually does.

---

## 3. A Real Example: Multiplication Table

Printing a multiplication table is one of the clearest, most common real examples of nested loops. The outer loop picks a row number, and for that single row, the inner loop walks across every column, multiplying the row number by each column number in turn.

![For i equal to 1 the inner loop prints the products 1, 2, 3, 4, and 5, then for i equal to 2 it prints 2, 4, 6, 8, and 10, one full inner pass per outer row](images/nested-loops/1784220514276-157981236.png)

*Each outer iteration produces one complete row of the table.*

```java
public class MultiplicationTable {
    public static void main(String[] args) {
        for (int i = 1; i <= 5; i++) {
            for (int j = 1; j <= 5; j++) {
                System.out.print(i * j + "\t");
            }
            System.out.println();
        }
    }
}
```

---

## 4. A Real Example: 2D Array Traversal

A two dimensional array, declared with two sets of square brackets, is essentially an array of arrays, a grid of rows and columns. Visiting every single cell in that grid needs an outer loop for the row index and an inner loop for the column index within that row.

![The outer loop selects each row in turn, and for every row the inner loop visits every column within that row before moving to the next row](images/nested-loops/1784220516129-456280462.png)

*grid.length gives the number of rows, and grid at a given row’s length gives the number of columns in that specific row.*

```java
public class Traverse2DArray {
    public static void main(String[] args) {
        int[][] grid = {
            {1, 2, 3},
            {4, 5, 6},
            {7, 8, 9}
        };
        int sum = 0;

        for (int row = 0; row < grid.length; row++) {
            for (int col = 0; col < grid[row].length; col++) {
                sum += grid[row][col];
            }
        }

        System.out.println("Sum: " + sum);
    }
}
```

---

## 5. Time Complexity Intuition

Nesting loops has a direct, intuitive cost, every extra level of nesting multiplies the amount of work rather than adding to it. A single loop over n elements does roughly n units of work. Two loops nested inside each other, both running roughly n times, do roughly n multiplied by n units of work, which grows much faster as n increases.  
This is only an intuition here, a full treatment of how to formally analyze this growth belongs to algorithm complexity, covered in depth elsewhere in this curriculum, but the shape of the idea is worth having early: more nesting means more work, and it grows fast.

| Loop depth | Typical growth as n increases | Example |
|---|---|---|
| Single loop | Linear, roughly n steps | for i from 0 to n |
| Two nested loops, both size n | Quadratic, roughly n times n steps | for i, then for j, both 0 to n |
| Three nested loops, all size n | Cubic, roughly n times n times n steps | for i, for j, for k, all 0 to n |

> **Nested loops are not automatically bad**
>
> Plenty of genuinely necessary tasks, like the 2D array traversal above, require nested loops and there is no simpler way to visit every cell. The intuition here is about being aware of the cost as loops get deeper and data gets larger, not about avoiding nesting altogether.

---

## 6. Common Pitfalls

Reusing the same loop variable name for an inner loop is a frequent source of confusion, since i and j look nearly identical when skimmed quickly, and mixing them up inside a deeply nested block is an easy typo to make. Giving each loop level a distinct, meaningful name helps far more than it might seem.  
Another common surprise is that a plain **break** statement inside a nested loop only exits the **innermost** loop it is directly inside. It does not stop the outer loop at all, the outer loop simply continues on to its next iteration as if nothing happened.

![A break statement written inside the inner loop only stops that inner loop, execution returns to the outer loop and its next iteration begins normally](images/nested-loops/1784220517928-425738119.png)

*Stopping the outer loop too requires a labeled break, covered in a later topic in this module.*

```java
public class BreakOnlyExitsInner {
    public static void main(String[] args) {
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                if (j == 1) {
                    break; // exits only the inner loop
                }
                System.out.println("i=" + i + ", j=" + j);
            }
            System.out.println("outer loop continues, i is now " + i);
        }
    }
}
```

> **Name loop variables for their role, not just i and j**
>
> In loops more than two levels deep, or wherever the meaning is not obvious, names like row and col, or outerIndex and innerIndex, read far better than i, j, and k, and they make bugs like the wrong variable being updated in the wrong loop much easier to spot.

---

## 7. Key Takeaways

- A **nested loop** is a loop written inside the body of another, with the inner loop running its full cycle once for every single pass of the outer loop.
- The total number of times the innermost body runs is the outer count multiplied by the inner count, not the sum of the two.
- A multiplication table and a 2D array traversal are two of the clearest real world examples where nested loops are the natural, correct tool.
- Every extra level of nesting multiplies the amount of work rather than adding to it, which is worth an early intuition even before formal complexity analysis.
- A plain break inside a nested loop only exits the innermost loop it is directly inside, the outer loop is completely unaffected and keeps running.
- Giving each nested loop's variable a distinct, meaningful name meaningfully reduces the chance of mixing up which loop controls which index.
