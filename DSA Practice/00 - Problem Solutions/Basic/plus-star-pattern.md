# Plus (+) Star Pattern

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: dual row-or-column per-cell checks versus classifying each row once and building it directly, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/plus-star-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/plus-star-pattern

## 1. Problem Statement

**Problem Summary:** Given a positive odd integer n, print an n by n grid where a star appears anywhere on the single middle row or the single middle column, with a space everywhere else, forming a plus shape.

![](../images/plus-star-pattern/1784792945267-800399500.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given odd n, print an n by n grid, a star on the entire middle row and the entire middle column, and a space everywhere else, forming a plus shape. |
| Input | n, a positive odd integer. |
| Output | Printed text: n rows of n characters each, the middle row solid stars, every other row a single star at the middle column. |
| Constraints | n is odd, typically 1 <= n <= 99, so a single middle row and column always exist. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and every one of the n by n cells must be exactly a star or a space according to whether it lies on the middle row or middle column, this classification is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Grid pattern printing that combines two ideas already used in this division, classifying rows into a small number of types, and placing an isolated star at one directly known column index. |
| Difficulty | Intermediate |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing this shape reduces to exactly two row types, exactly like the hollow square, and that the single star in every other row is placed directly, exactly like the cross pattern's diagonal placements. |

---

## 3. Understand the Problem

Given a positive odd integer **n**, print an n by n grid where a star appears anywhere on the single middle row or the single middle column, with a space everywhere else, forming a plus shape.

> **Analogy: Two Strips of Tape Forming a Plus Sign**
> 
> Picture two straight strips of tape laid across a square sheet of paper, one running horizontally through the exact middle row, and the other running vertically through the exact middle column. Together, right where they overlap, they form a plus sign, while the four corner regions of the sheet stay completely bare.

![](../images/plus-star-pattern/1784647102377-271693325.png)

*The middle row and the middle column together form a plus shape*

---

## 4. Understand with Examples

### Example: n = 5

| Row | Output | Why |
|---|---|---|
| Row 1 | * | A side row, not the middle row, so only column mid, which is 2, gets a star. |
| Row 2 | * | Still a side row, the same single star at column mid. |
| Row 3 | ***** | This is row mid, the middle row, so the entire row is solid stars. |
| Row 4 | * | Back to a side row, the single star at column mid again. |
| Row 5 | * | The final side row, matching every other side row exactly. |

### Example: n = 3

| Row | Output |
|---|---|
| Row 1 | * |
| Row 2 | *** |
| Row 3 | * |

### Edge case: n = 1

A single cell, which is both the middle row and the middle column at once, so it is simply a single star.

---

## 5. How Should We Think?

This shape looks new, but it is worth checking how much of it is already covered by two ideas already used earlier in this division.

> 💡 **How Should We Think?**
> 
> Observation 1: Just like the hollow square, testing a small example shows this shape has only two distinct row types, the single middle row, which is entirely solid stars, and every other row, which is otherwise identical to every other side row.  
>   
> Observation 2: Unlike the hollow square's middle rows, which had two stars at fixed edge columns, here every side row has exactly one star, and it always sits at the same known column, mid, regardless of which side row it is.  
>   
> Observation 3: That single, isolated star at a known column index is exactly the direct-index-placement idea already used for the cross pattern's two diagonal stars, just applied here to only one star instead of two.  
>   
> Observation 4: So this shape needs no new technique at all, it is the hollow square's two-row-type classification combined with the cross pattern's direct single-index placement, applied to whichever row type a given row belongs to.

Naming both of those reused ideas explicitly, row classification and direct index placement, turns this from an unfamiliar shape into a straightforward combination of two techniques already in hand.

---

## 6. Brute Force Solution

Use two nested loops covering every row and column, and for each individual cell, check whether its row is the middle row or its column is the middle column.

### Step by step algorithm

- Compute mid, the index of the single middle row and column.
- Loop over each row i and each column j inside it.
- For every cell, check if i equals mid, or j equals mid.
- If either is true, print a star.
- Otherwise print a space.

![](../images/plus-star-pattern/1784647104388-768706820.png)

*Brute force flow: check both the middle row and middle column conditions for every cell*

**python**

```python
def plus_pattern(n):
    mid = n // 2                                # the single middle row and column index
    for i in range(n):                          # check every row
        for j in range(n):                       # check every column in that row
            if i == mid or j == mid:
                print("*", end="")                   # this cell is on the middle row or column
            else:
                print(" ", end="")                   # everywhere else stays blank
        print()                                  # move to the next line after the row


if __name__ == "__main__":
    plus_pattern(5)
```

**java**

```java
import java.util.*;

public class Main {
    void plusPattern(int n) {
        int mid = n / 2;                               // the single middle row and column index
        for (int i = 0; i < n; i++) {                  // check every row
            for (int j = 0; j < n; j++) {                // check every column in that row
                if (i == mid || j == mid) {
                    System.out.print("*");                  // this cell is on the middle row or column
                } else {
                    System.out.print(" ");                  // everywhere else stays blank
                }
            }
            System.out.println();                        // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.plusPattern(5);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void plusPattern(int n) {
    int mid = n / 2;                               // the single middle row and column index
    for (int i = 0; i < n; i++) {                  // check every row
        for (int j = 0; j < n; j++) {                // check every column in that row
            if (i == mid || j == mid) {
                cout << "*";                             // this cell is on the middle row or column
            } else {
                cout << " ";                             // everywhere else stays blank
            }
        }
        cout << "\n";                               // move to the next line after the row
    }
}

int main() {
    plusPattern(5);
    return 0;
}
```

### Why the code is written this way

- mid is computed once for the whole grid, since the middle row and column index never changes across any row or column.
- Both conditions, i equals mid and j equals mid, are checked together for every one of the n squared cells, even though for most rows only one column, mid, will ever be a star.
- A single character, star or space, is printed per innermost iteration, keeping the per cell cost of this version fully visible.

---

## 7. Analyze the Brute Force

This is correct, since every cell is individually tested against both the middle row and middle column conditions before deciding what to print.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since every one of the n squared cells requires its own two part condition check.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** checking both conditions for every single cell is wasteful, since a row is either entirely the middle row, every cell a star, or it is one of the other rows, with exactly one star at the middle column. That classification only needs to happen once per row, not once per cell.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: the row-level fact, is this the middle row, and the single known star column, mid, both get re-derived once per column instead of once per row.  
>   
> What stays the same as two earlier problems in this division: the two-row-type classification from the hollow square, and the direct single-index star placement from the cross pattern.  
>   
> What is different here: the middle row is solid, exactly like the hollow square's border rows, but every side row has only a single, isolated star, placed directly at mid, exactly like one of the cross pattern's two diagonal placements.  
>   
> Can both reused techniques apply unchanged: yes, classify the row once, then either build it as a solid run, or start it blank and place one star directly at mid.  
>   
> The core idea: classify each row as the middle row or a side row, then build the middle row as a solid run of stars, or a side row as a blank row with a single star placed directly at column mid.

Classify each row just once: the middle row is entirely stars, while every other row is blank except for a single star at the middle column. Build that row directly with one operation, replacing n individual cell checks with a single row level decision.

---

## 9. Optimized Solution

For each row, decide once whether it is the middle row or a side row, then build that row directly and print it once.

### Dry run for n = 5

| Row | Row type | Built directly as | Why |
|---|---|---|---|
| 1 | Side row | "  *  " | Not the middle row, so a single star is placed directly at column mid, which is 2. |
| 2 | Side row | "  *  " | Every side row is identical, since the classification does not depend on which side row it is. |
| 3 | Middle row | "*****" | Row index mid, 2, is the middle row, so the entire row is solid stars. |
| 4 | Side row | "  *  " | Back to a side row, matching every other side row. |
| 5 | Side row | "  *  " | The final side row, matching every other side row. |

![](../images/plus-star-pattern/1784647105948-202479684.png)

*Optimized flow: decide the row type once, then build it directly*

**python**

```python
def plus_pattern(n):
    mid = n // 2                                # the single middle row and column index
    for i in range(n):                          # check only what kind of row this is
        if i == mid:
            row = "*" * n                           # the middle row is entirely stars
        else:
            row = " " * mid + "*" + " " * (n - mid - 1)  # every other row has a single star
        print(row)                               # one print call per row instead of per character


if __name__ == "__main__":
    plus_pattern(5)
```

**java**

```java
import java.util.*;

public class Main {
    void plusPattern(int n) {
        int mid = n / 2;                               // the single middle row and column index
        for (int i = 0; i < n; i++) {                  // check only what kind of row this is
            String row;
            if (i == mid) {
                row = "*".repeat(n);                       // the middle row is entirely stars
            } else {
                row = " ".repeat(mid) + "*" + " ".repeat(n - mid - 1);  // every other row has one star
            }
            System.out.println(row);                     // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.plusPattern(5);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void plusPattern(int n) {
    int mid = n / 2;                               // the single middle row and column index
    for (int i = 0; i < n; i++) {                  // check only what kind of row this is
        string row;
        if (i == mid) {
            row = string(n, '*');                       // the middle row is entirely stars
        } else {
            row = string(mid, ' ') + "*" + string(n - mid - 1, ' ');  // every other row has one star
        }
        cout << row << "\n";                        // one print call per row instead of per character
    }
}

int main() {
    plusPattern(5);
    return 0;
}
```

### Why This Works

This works because a row's entire shape depends only on whether its row index equals mid, a single per row decision, and once that classification is made, the row content is fully determined; a direct repeat operation constructs the solid middle row in one step, and a blank row with a single star placed directly at index mid constructs every side row just as directly, with no dependence on checking individual columns.

| Case | What Happens | Result |
|---|---|---|
| A row's index equals mid | It is classified as the middle row and built as n stars in one repeat operation | The row is correct immediately, with no per column checking |
| A row's index is not mid | It is classified as a side row and built as a blank row with a single star placed directly at index mid | The row is correct immediately, and every side row looks identical regardless of which one it is |

### Code walkthrough

- mid is computed once for the entire grid, since it never changes across rows or columns.
- The middle row is built with a single repeat operation producing n stars, exactly the same direct-construction technique used for solid rows throughout this division.
- Every side row is built by starting from a blank row of n spaces and placing a single star directly at index mid, the exact same direct-index-placement technique already used for the cross pattern's diagonal stars.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) total characters produced, the same as the brute force, but with only one row level decision per row instead of n per cell checks, and O(n) print calls instead of O(n squared).  
> **Space:** O(n), for the single row string being built and printed at a time.

---

## 10. Further Optimization: A Single Output Call

Since there are only ever two distinct row shapes, the solid middle row and the single star side row, both can be built once, reused for every matching row, joined together with newline characters, and the entire pattern can be produced with a **single** output call.

### Dry run for n = 5

| Step | Result | Why |
|---|---|---|
| Build both row shapes once | fullRow = "*****", sideRow = "  *  " | Since only two distinct row shapes ever occur, each needs to be constructed only a single time, no matter how large n is. |
| Assemble all 5 rows | "  *  ", "  *  ", "*****", "  *  ", "  *  " | Every row simply reuses one of the two already-built shapes, according to its classification. |
| Join and print once | The full pattern appears in one call | A single output call now produces the entire plus shape, regardless of how many rows it has. |

![](../images/plus-star-pattern/1784647107444-119506110.png)

*Further optimization: reuse the two row shapes and output the whole pattern in one call*

**python**

```python
def plus_pattern(n):
    mid = n // 2
    full_row = "*" * n                          # the middle row is identical to itself only once
    side_row = " " * mid + "*" + " " * (n - mid - 1)  # every other row is identical to each other
    rows = [full_row if i == mid else side_row for i in range(n)]
    print("\n".join(rows))                       # join every row and output the whole pattern at once


if __name__ == "__main__":
    plus_pattern(5)
```

**java**

```java
import java.util.*;

public class Main {
    void plusPattern(int n) {
        int mid = n / 2;
        String fullRow = "*".repeat(n);                 // the middle row is identical to itself only once
        String sideRow = " ".repeat(mid) + "*" + " ".repeat(n - mid - 1);  // every other row matches this
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < n; i++) {
            sb.append(i == mid ? fullRow : sideRow);
            if (i < n - 1) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                        // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.plusPattern(5);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void plusPattern(int n) {
    int mid = n / 2;
    string fullRow(n, '*');                          // the middle row is identical to itself only once
    string sideRow = string(mid, ' ') + "*" + string(n - mid - 1, ' ');  // every other row matches this
    string full;
    for (int i = 0; i < n; i++) {
        full += (i == mid) ? fullRow : sideRow;
        if (i < n - 1) {
            full += "\n";
        }
    }
    cout << full;                                     // output the whole pattern with a single call
}

int main() {
    plusPattern(5);
    return 0;
}
```

### Code walkthrough

- The solid middle row shape and the single-star side row shape are each built exactly once, before any row assembly begins, since reusing them is possible precisely because only two distinct shapes ever occur.
- Every row in the final list simply selects one of those two already-built shapes according to its classification, with no repeated construction work per row.
- Joining all n selected rows with newline characters and printing once collapses the output down to a single call, regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check middle row or middle column per cell) | O(n squared) checks | O(1) extra | Rows top to bottom, every cell must match its middle-row-or-column classification | Correct, but re-checks the same row-level fact once per column instead of once per row. |
| Optimized (classify row once, build directly, print n times) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, every cell must match its middle-row-or-column classification | Good default answer, replaces per cell checks with one classification and one direct placement per row. |
| Further optimized (reuse the two row shapes, single output call) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, every cell must match its middle-row-or-column classification | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

Like the hollow square solved earlier, this shape has only two distinct row forms, and recognizing that up front turns a dense grid of per cell checks into a handful of direct row level operations. Any pattern built from full rows and columns, rather than diagonals, tends to reduce to this same small number of row shapes.

### Common Mistakes

- Using integer division incorrectly for the middle index on an even n, this pattern is normally only defined for odd n, where a single middle row and column both exist.
- Forgetting that the middle row itself is entirely stars, not a single star like every other row.
- Off by one errors in the side row, the single star should land exactly at column mid, not mid plus or minus one.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | A single star, since that one cell is both the middle row and the middle column. |
| Even n | Has no single middle row or column, so this pattern is normally only defined for odd n. |

### Interview Tips

Stating up front that this shape reduces to exactly two row types, just like the earlier hollow square, is a strong signal of pattern recognition, and it is worth explicitly asking whether n is guaranteed to be odd before writing any code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how many row types does this shape have"**, think: exactly two, just like the hollow square, name them explicitly before coding.  
> If the interviewer says **"can you avoid checking every cell"**, think: classify the row once, then either build a solid run or place a single star directly at mid.  
> If the interviewer says **"what if n is even"**, think: there is no single middle row or column, so clarify that assumption with the interviewer first.

### Interview Follow-up Questions

- Why does this shape reduce to exactly two row types, the same count as the hollow square?
- How would you adapt this approach to draw a plus sign whose arms are wider than a single row or column?
- Can you combine the plus pattern and the cross pattern into a single asterisk shape formed by all four lines at once?
- What is the total star count in this shape, and how does it compare to the cross pattern's total for the same n?
- How would you handle this problem gracefully if n were passed in as an even number?

### Pattern Connections

- The hollow square, whose two-row-type classification, decide once, build directly, is reused here unchanged.
- The cross (X) pattern, whose direct single-index star placement is reused here for every side row, just with one star instead of two.
- The hollow butterfly and hollow hourglass patterns later in this division, which combine row classification with edge-only construction in yet another arrangement.
- Any grid problem defined by full rows or columns rather than diagonals, which tends to reduce to a small, nameable set of row shapes.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: a two part per cell check in the brute force version, a single row-type decision per row in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** grid pattern printing that combines two ideas already used in this division, classifying rows into a small number of types, and placing an isolated star at one directly known column index.
- **Core Idea:** classify each row as the middle row or a side row, then build the middle row as a solid run of stars, or a side row as a blank row with a single star placed directly at column mid, reusing the hollow square's row classification and the cross pattern's direct placement.
- **Time:** O(n squared) checks for the brute force, O(n) output calls for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** an unfamiliar shape can often be assembled directly from two techniques already used on earlier problems, row classification and direct index placement.
- **Interview Difficulty:** easy to produce the correct shape with two conditions per cell; explicitly naming both reused techniques is what shows real pattern recognition.
- **One line memory trick:** two row types, like the hollow square; a single star at mid, like the cross pattern.

---

# Practice in the code editor

## Problem

Given a positive odd integer n, print a plus sign made of stars ('*') inside an n x n grid.

The grid has n rows and n columns, numbered from 0 to n - 1. Let mid = (n - 1) / 2 be the index of the middle row and also of the middle column. A cell in row r and column c contains a star when it lies on the middle row (r == mid) or on the middle column (c == mid). Every other cell contains a single space.

This means:
- Row mid is completely filled with n stars.
- Every other row contains exactly one star, at column mid, with mid spaces before it and mid spaces after it.

Every printed line must be exactly n characters wide, so the rows other than the middle row keep their trailing spaces. When n = 1 the grid is a single cell and the output is a single star.

Input format: a single line containing the odd integer n.

Output format: print n lines, the rows of the grid from top to bottom. Each line has exactly n characters, made only of stars and spaces as described above.

## Examples

**Example 1**

```
Input:  n = 5
Output:   *  
  *  
*****
  *  
  *  
```

mid = 2. Row 2 is five stars. Rows 0, 1, 3 and 4 have a star only at column 2, with two spaces on each side, so every line is 5 characters wide.
**Example 2**

```
Input:  n = 3
Output:  * 
***
 * 
```

mid = 1. Row 1 is three stars and rows 0 and 2 are a space, a star and a space.
**Example 3**

```
Input:  n = 1
Output: *
```

The grid is a single cell, which lies on the middle row, so the only line is one star.

## Constraints

- `1 <= n <= 99`
- `n is odd`

## Hints

<details><summary>Hint 1</summary>

Since n is always odd, there is exactly one well-defined middle row and middle column.

</details>

<details><summary>Hint 2</summary>

Classify each row into one of two types: the middle row (entirely stars) or any other row (a single star at the middle column, spaces elsewhere).

</details>

<details><summary>Hint 3</summary>

The middle column index is n / 2, using integer division.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // Print an n x n grid forming a plus sign: the entire middle row is
    // solid stars, and every other row has a single star at the middle
    // column. Every row must be exactly n characters wide.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();

        // Write your solution here.
        // Print an n x n grid forming a plus sign: the entire middle row is
        // solid stars, and every other row has a single star at the middle
        // column. Every row must be exactly n characters wide.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print an n x n grid forming a plus sign: the entire middle row is
    # solid stars, and every other row has a single star at the middle
    # column. Every row must be exactly n characters wide.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print an n x n grid forming a plus sign: the entire middle row is
// solid stars, and every other row has a single star at the middle
// column. Every row must be exactly n characters wide.

```

## Sample test cases

**Test 1**

Input:

```
5
```

Expected output:

```
  *  
  *  
*****
  *  
  *  
```
**Test 2**

Input:

```
1
```

Expected output:

```
*
```
**Test 3**

Input:

```
3
```

Expected output:

```
 * 
***
 * 
```

