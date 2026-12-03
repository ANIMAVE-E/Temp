# Cross (X) Star Pattern

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: dual-diagonal per-cell checks versus placing stars directly at the two known diagonal columns, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cross-x-star-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/cross-x-star-pattern

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print an n by n grid where a star appears on the main diagonal, where the row index equals the column index, and on the anti diagonal, where the row index plus the column index equals n minus 1, with a space everywhere else, forming an X shape.

![](../images/cross-x-star-pattern/1784792400846-330016997.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print an n by n grid, a star at column i and column n minus 1 minus i in every row i, and a space everywhere else, forming an X shape. |
| Input | n, a non-negative integer. |
| Output | Printed text: n rows of n characters each, stars only at the two diagonal columns per row; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and every one of the n by n cells must be exactly a star or a space according to whether it lies on either diagonal, this classification is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Grid pattern printing where only a small, fixed number of positions per row, here always exactly two, ever hold a star, so those exact positions can be placed directly instead of testing every column. |
| Difficulty | Intermediate |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing that a row here is not a contiguous run of stars like the shapes solved so far, but a mostly blank row with stars placed at two known, individually computed column indices. |

---

## 3. Understand the Problem

Given a positive integer **n**, print an n by n grid where a star appears on the main diagonal, where the row index equals the column index, and on the anti diagonal, where the row index plus the column index equals n minus 1, with a space everywhere else.

> **Analogy: Two Ribbons Crossing a Square Tile**
> 
> Picture a square tile with two straight ribbons laid across it, one running from the top left corner to the bottom right corner, and the other from the top right corner to the bottom left corner. Together they cross exactly once, right in the middle, forming an X shape, while the rest of the tile is left bare.

![](../images/cross-x-star-pattern/1784647025468-574087664.png)

*The main diagonal and the anti diagonal cross to form an X shape*

---

## 4. Understand with Examples

### Example: n = 5

| Row | Output | Why |
|---|---|---|
| Row 1 | *   * | Row 0, stars at column 0, the main diagonal, and column 4, the anti diagonal. |
| Row 2 | * * | Row 1, stars at column 1 and column 3, both diagonals have moved one step inward. |
| Row 3 | * | Row 2, the middle row, both diagonal columns land on column 2, so a single star appears. |
| Row 4 | * * | Row 3, stars at column 3 and column 1, the diagonals are now moving back outward. |
| Row 5 | *   * | Row 4, stars at column 4 and column 0, mirroring row 0 exactly. |

### Example: n = 2

| Row | Output |
|---|---|
| Row 1 | ** |
| Row 2 | ** |

With only 2 rows, both diagonal positions land on every cell, so the whole grid fills with stars.

### Edge case: n = 1

A single cell, which sits on both diagonals at once, so it is simply a single star.

---

## 5. How Should We Think?

Every shape solved so far in this division has been built from one or two contiguous runs, a block of spaces followed by a block of stars. This shape looks similar at first glance, but it is worth checking whether that same contiguous-run idea still applies.

> 💡 **How Should We Think?**
> 
> Observation 1: Testing a small example, n equal to 5, shows the stars in a middle row like row 1, at columns 1 and 3, are not next to each other, there is a gap of plain space in between them, so this row is not one contiguous star run like the earlier shapes.  
>   
> Observation 2: What is fixed instead is the exact count of star positions per row, always exactly two, at column i, the main diagonal, and column n minus 1 minus i, the anti diagonal, except when they coincide in the middle row.  
>   
> Observation 3: Since exactly two column indices are already known for every row, the right technique is not to build a contiguous run at all, it is to start from an entirely blank row and place a star directly at each of those two known positions.  
>   
> Observation 4: This is a genuinely different construction technique from the rest of this division, direct index placement into an otherwise blank row, instead of concatenating contiguous space and star runs.

Recognizing that a shape's stars are isolated points rather than a contiguous block is the signal to switch from "build runs and concatenate" to "start blank and place stars at known indices".

---

## 6. Brute Force Solution

Use two nested loops covering every row and column, and for each individual cell, check whether its row and column indices satisfy either diagonal condition.

### Step by step algorithm

- Loop over each row i and each column j inside it.
- For every cell, check if i equals j, the main diagonal, or if i plus j equals n minus 1, the anti diagonal.
- If either is true, print a star.
- Otherwise print a space.

![](../images/cross-x-star-pattern/1784647027417-20579695.png)

*Brute force flow: check both diagonal conditions for every single cell*

**python**

```python
def cross_pattern(n):
    for i in range(n):                          # check every row
        for j in range(n):                       # check every column in that row
            if i == j or i + j == n - 1:
                print("*", end="")                   # this cell is on one of the two diagonals
            else:
                print(" ", end="")                   # everywhere else stays blank
        print()                                  # move to the next line after the row


if __name__ == "__main__":
    cross_pattern(5)
```

**java**

```java
import java.util.*;

public class Main {
    void crossPattern(int n) {
        for (int i = 0; i < n; i++) {                  // check every row
            for (int j = 0; j < n; j++) {                // check every column in that row
                if (i == j || i + j == n - 1) {
                    System.out.print("*");                  // this cell is on one of the two diagonals
                } else {
                    System.out.print(" ");                  // everywhere else stays blank
                }
            }
            System.out.println();                        // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.crossPattern(5);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void crossPattern(int n) {
    for (int i = 0; i < n; i++) {                  // check every row
        for (int j = 0; j < n; j++) {                // check every column in that row
            if (i == j || i + j == n - 1) {
                cout << "*";                             // this cell is on one of the two diagonals
            } else {
                cout << " ";                             // everywhere else stays blank
            }
        }
        cout << "\n";                               // move to the next line after the row
    }
}

int main() {
    crossPattern(5);
    return 0;
}
```

### Why the code is written this way

- Both diagonal conditions, i equals j and i plus j equals n minus 1, are checked together in a single expression, for every one of the n squared cells, even though at most two columns per row will ever satisfy either one.
- The row loop and column loop are fully independent, so no information about which two columns actually matter for this row is carried forward, every column gets tested from scratch.
- A single character, star or space, is printed per innermost iteration, keeping the per cell cost of this version fully visible.

---

## 7. Analyze the Brute Force

This is correct, since every cell is individually tested against both diagonal conditions before deciding what to print.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since every one of the n squared cells requires its own two part condition check.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** checking both diagonal conditions for every single cell is wasteful, since only two columns in each row can ever hold a star, column i and column n minus 1 minus i, every other position in that row is guaranteed to be blank. Testing all n columns individually adds nothing once those two positions are already known.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: for a given row, only 2 of its n columns will ever be a star, yet all n get individually tested against both diagonal conditions.  
>   
> What is genuinely new here compared to earlier shapes in this division: those shapes always built one or two contiguous runs of the same character, here the two star positions are isolated points with plain space between them, so there is no contiguous star run to build at all.  
>   
> What actually changes: instead of concatenating runs, start each row as entirely blank, then place a star directly at exactly the two already-known column indices.  
>   
> Can a direct-construction technique still apply here: yes, just a different one, placing a value at a known index is just as direct an operation as building a run of known length.  
>   
> The core idea: allocate a blank row of n spaces, then place a star at column i and at column n minus 1 minus i, the two positions already known before the row is built.

For each row i, start with a blank row of n spaces, then place a star directly at column i and column n minus 1 minus i, the only two positions that were ever going to hold one. This replaces n conditional checks per row with two direct placements.

---

## 9. Optimized Solution

For each row i, start with a blank row of n spaces, then place a star directly at the two known diagonal columns, and print the row once.

### Dry run for n = 5

| Row i | Star columns | Built directly as | Why |
|---|---|---|---|
| 0 | 0 and 4 | "*   *" | Column i is 0, the main diagonal, and column n minus 1 minus i is 4, the anti diagonal. |
| 1 | 1 and 3 | " * * " | Column i is 1, column n minus 1 minus i is 3, both diagonals one step inward. |
| 2 | 2 and 2 | "  *  " | Both diagonal columns land on column 2, the middle, so only a single star is placed, not two. |
| 3 | 3 and 1 | " * * " | Column i is 3, column n minus 1 minus i is 1, mirroring row 1. |
| 4 | 4 and 0 | "*   *" | Column i is 4, column n minus 1 minus i is 0, mirroring row 0. |

![](../images/cross-x-star-pattern/1784647029023-599127180.png)

*Optimized flow: start blank, place a star at exactly the two known columns*

**python**

```python
def cross_pattern(n):
    for i in range(n):                          # only the two diagonal columns matter per row
        row = [" "] * n                            # start with a blank row of n spaces
        row[i] = "*"                                # the main diagonal position
        row[n - 1 - i] = "*"                        # the anti diagonal position
        print("".join(row))                       # one print call per row instead of per character


if __name__ == "__main__":
    cross_pattern(5)
```

**java**

```java
import java.util.*;

public class Main {
    void crossPattern(int n) {
        for (int i = 0; i < n; i++) {                  // only the two diagonal columns matter per row
            char[] row = new char[n];
            Arrays.fill(row, ' ');                       // start with a blank row of n spaces
            row[i] = '*';                                 // the main diagonal position
            row[n - 1 - i] = '*';                          // the anti diagonal position
            System.out.println(new String(row));         // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.crossPattern(5);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void crossPattern(int n) {
    for (int i = 0; i < n; i++) {                  // only the two diagonal columns matter per row
        string row(n, ' ');                           // start with a blank row of n spaces
        row[i] = '*';                                  // the main diagonal position
        row[n - 1 - i] = '*';                           // the anti diagonal position
        cout << row << "\n";                         // one print call per row instead of per character
    }
}

int main() {
    crossPattern(5);
    return 0;
}
```

### Why This Works

This works because the two positions that must hold a star in row i, column i and column n minus 1 minus i, are both fully known before the row is built; starting from an entirely blank row and placing a star directly at each of those two indices produces exactly the right row, with no need to reason about contiguous runs at all. When the two indices coincide, in the middle row when n is odd, placing a star at the same position twice still leaves exactly one star there, so no special casing is needed for that overlap.

| Case | What Happens | Result |
|---|---|---|
| The two diagonal columns for row i, i and n minus 1 minus i, are distinct | A star is placed at each of the two positions in an otherwise blank row | The row is correct immediately, with exactly two stars |
| The two diagonal columns for row i coincide, the middle row when n is odd | A star is placed at the same single position twice | The row is still correct, with exactly one star, since placing the same character twice at the same index changes nothing |

### Code walkthrough

- A blank row of n spaces is allocated once per row, replacing the need to build any contiguous run of stars at all.
- A star is placed directly at index i, the main diagonal position, a single direct assignment rather than a column-by-column check.
- A star is placed directly at index n minus 1 minus i, the anti diagonal position, using the exact same direct-placement technique, with the middle-row overlap handled naturally rather than through a special case.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) total characters produced, the same as the brute force, since a blank row of length n is still needed, but with only two direct placements per row instead of n conditional checks.  
> **Space:** O(n), for the single row being built and printed at a time.

---

## 10. Further Optimization: A Single Output Call

Every row is already being built directly, so instead of printing each one separately, all n rows can be built first, joined together with newline characters, and the entire pattern can be produced with a **single** output call.

### Dry run for n = 5

| Step | Result | Why |
|---|---|---|
| Build all 5 rows | "*   *", " * * ", "  *  ", " * * ", "*   *" | Each row is still built directly by placing stars at its own two known columns, independent of the others. |
| Join with newlines | All 5 rows joined into one string | Joining every row in advance assembles the complete X shape as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire cross, regardless of how many rows it has. |

![](../images/cross-x-star-pattern/1784647030657-538715373.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def cross_pattern(n):
    rows = []
    for i in range(n):
        row = [" "] * n
        row[i] = "*"
        row[n - 1 - i] = "*"
        rows.append("".join(row))                # build every row directly, one operation each
    print("\n".join(rows))                       # join every row and output the whole pattern at once


if __name__ == "__main__":
    cross_pattern(5)
```

**java**

```java
import java.util.*;

public class Main {
    void crossPattern(int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < n; i++) {
            char[] row = new char[n];
            Arrays.fill(row, ' ');
            row[i] = '*';
            row[n - 1 - i] = '*';
            sb.append(row);                              // build every row directly, one operation each
            if (i < n - 1) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                        // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.crossPattern(5);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void crossPattern(int n) {
    string full;
    for (int i = 0; i < n; i++) {
        string row(n, ' ');
        row[i] = '*';
        row[n - 1 - i] = '*';
        full += row;                                   // build every row directly, one operation each
        if (i < n - 1) {
            full += "\n";
        }
    }
    cout << full;                                     // output the whole pattern with a single call
}

int main() {
    crossPattern(5);
    return 0;
}
```

### Code walkthrough

- Every row is still built by placing stars at its own two known columns, exactly as in the optimized version, the only change is collecting each finished row instead of printing it immediately.
- Joining all n rows with newline characters assembles the complete X shape as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole cross, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check both diagonal conditions per cell) | O(n squared) checks | O(1) extra | Rows top to bottom, every cell must match its on-diagonal-or-not classification | Correct, but tests every column when only two per row can ever be a star. |
| Optimized (start blank, place stars at two known columns, print n times) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, every cell must match its on-diagonal-or-not classification | Good default answer, replaces per cell checks with two direct placements per row. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, every cell must match its on-diagonal-or-not classification | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

When only a small, fixed number of positions in a row can ever hold a star, here always exactly two, it is far more direct to place stars at those known positions than to test every column against a condition. This same idea, knowing exactly where the interesting positions fall, comes up constantly in problems involving diagonals, corners, or fixed offsets.

### Common Mistakes

- Getting the anti diagonal formula wrong, it should be i plus j equals n minus 1, not n.
- Forgetting that the two diagonal positions coincide exactly in the middle row when n is odd, which should still only print a single star there.
- Off by one errors when placing stars directly into a preallocated row, especially in languages using fixed size character arrays.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | A single star, since that one cell sits on both diagonals at once. |
| n = 2 | Every cell in the small grid ends up on one diagonal or the other. |

### Interview Tips

Explicitly stating the two diagonal formulas, row equals column and row plus column equals n minus 1, before writing any code is a strong signal, these two conditions reappear constantly across grid based problems well beyond pattern printing.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how many positions in a row can actually be a star"**, think: name the exact count, here always two, before deciding how to build the row.  
> If the interviewer says **"can you avoid checking every column"**, think: start blank, place stars directly at the already-known indices.  
> If the interviewer says **"what happens when the two positions coincide"**, think: placing a star at the same index twice is harmless, no special case is needed.

### Interview Follow-up Questions

- Why does placing stars at known indices scale better than checking a diagonal condition for every cell?
- How would you extend this same direct-placement technique to a grid with more than two diagonal lines?
- Can you compute, without simulating the whole grid, the total number of star characters printed for a given n?
- How would the approach change if the two diagonals needed to be drawn with different characters?
- How would you adapt this to detect and print a plus shape instead of an X, using row and column midpoints instead of diagonals?

### Pattern Connections

- The plus-shaped and hollow-shape patterns later in this division, which reuse this same direct-index-placement technique for a different, fixed set of positions per row.
- Any grid problem involving diagonals, where the main diagonal, i equals j, and anti diagonal, i plus j equals n minus 1, formulas reappear constantly beyond pattern printing, in matrix rotation, spiral traversal, and dynamic programming on grids.
- The row-classification insight from the hollow square and hollow pyramid, which this problem extends from classifying whole rows into types, to placing individual isolated positions within a row.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: a two part diagonal check for every cell in the brute force version, two direct placements into a blank row in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** grid pattern printing where only a small, fixed number of positions per row, here always exactly two, ever hold a star, so those exact positions can be placed directly instead of testing every column.
- **Core Idea:** row i always has stars at exactly column i and column n minus 1 minus i, both known before the row is built, so starting from a blank row and placing a star at each of those two indices directly is far more efficient than testing every column against a condition.
- **Time:** O(n squared) checks for the brute force, O(n) output calls for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** when a shape's stars are isolated known points rather than a contiguous run, switch from building runs to placing values directly at known indices.
- **Interview Difficulty:** easy to produce the correct shape with two nested conditions; explicitly naming the fixed count of star positions per row is what shows real pattern recognition.
- **One line memory trick:** start blank, place a star at column i and column n minus 1 minus i.

---

# Practice in the code editor

## Problem

Given a non negative integer n, print an X shape made of stars inside an n x n square.

Number the rows and the columns from 0 to n - 1, row 0 at the top and column 0 on the left. The cell in row i and column j contains a star '*' when j == i (the main diagonal, from the top left corner to the bottom right corner) or when j == n - 1 - i (the anti diagonal, from the top right corner to the bottom left corner). Every other cell contains a single space character.

- When n is odd, the two diagonals meet in the middle cell of row (n - 1) / 2, so that row has exactly one star.
- When n is even, the diagonals never share a cell, so every row has exactly two stars, and in the two middle rows the two stars stand next to each other.

Every printed row must be exactly n characters wide, including the spaces after the last star of the row (for n = 5 the second row is " * * " with a space at the end). If n is 0, print nothing.

Input format: a single line containing the integer n.

Output format: print n lines, from row 0 to row n - 1. Each line has exactly n characters, each one either '*' or a space.

## Examples

**Example 1**

```
Input:  n = 5
Output: *   *
 * * 
  *  
 * * 
*   *
```

Row 0 has stars at columns 0 and 4, row 1 at columns 1 and 3, and row 2 (the middle row) has both diagonals meeting at column 2, so a single star. Rows 3 and 4 mirror rows 1 and 0.
**Example 2**

```
Input:  n = 4
Output: *  *
 ** 
 ** 
*  *
```

Row 0 has stars at columns 0 and 3, row 1 at columns 1 and 2, row 2 at columns 2 and 1, and row 3 at columns 3 and 0. Because 4 is even the diagonals never meet, and the two middle rows are both " ** ".
**Example 3**

```
Input:  n = 1
Output: *
```

A single cell lies on both diagonals at once, so the output is one star.

## Constraints

- `0 <= n <= 100`

## Hints

<details><summary>Hint 1</summary>

Every row has at most two star positions, never more, so you never need to check every column individually against some running condition.

</details>

<details><summary>Hint 2</summary>

For row i, the two star columns are always exactly i and (n - 1 - i), directly computable without any inner search.

</details>

<details><summary>Hint 3</summary>

When i equals (n - 1 - i), the row's middle row, both positions are the same column, so only one star should be placed there, not two.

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
    // Print an n x n grid forming an X: row i has a star at column i and
    // column (n - 1 - i), and a space everywhere else. Every row must be
    // exactly n characters wide, including any trailing spaces.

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
        // Print an n x n grid forming an X: row i has a star at column i and
        // column (n - 1 - i), and a space everywhere else. Every row must be
        // exactly n characters wide, including any trailing spaces.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print an n x n grid forming an X: row i has a star at column i and
    # column (n - 1 - i), and a space everywhere else. Every row must be
    # exactly n characters wide, including any trailing spaces.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print an n x n grid forming an X: row i has a star at column i and
// column (n - 1 - i), and a space everywhere else. Every row must be
// exactly n characters wide, including any trailing spaces.

```

## Sample test cases

**Test 1**

Input:

```
5
```

Expected output:

```
*   *
 * * 
  *  
 * * 
*   *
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
2
```

Expected output:

```
**
**
```

