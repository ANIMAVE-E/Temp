# Zigzag Star Pattern

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: a per-column closed-form reflection formula versus a running bounce pointer, then a further space-optimized version that builds each row directly with no auxiliary array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/zigzag-star-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/zigzag-star-pattern

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, the number of columns, print a zigzag wave of stars across a fixed 4 rows and n columns: the star position starts at row 0, moves down one row per column until it reaches row 3, then moves back up one row per column until it reaches row 0, repeating this bounce for as many columns as needed.

![](../images/zigzag-star-pattern/1785397208088-998776775.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, the number of columns in the pattern |
| Output | Exactly 4 lines, each exactly n characters wide, tracing a bouncing zigzag of stars |
| Goal | Print the pattern directly, without drifting from the bounce rule as columns accumulate |
| Constraints | 0 <= n <= 200 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The star position moves by exactly one row per column | A single moving pointer, not a per-cell formula computed independently for every column |
| The direction reverses exactly at the top row and the bottom row | A direction flag that flips at the two boundary rows, the same shape as a ball bouncing between a floor and a ceiling |
| Only 4 rows exist no matter how large n gets | The row dimension is fixed and small; all the growth happens across columns |

---

## 3. Understand the Problem

Given a positive integer **n**, print a zigzag wave of stars across a fixed 4 rows and n columns: the star position starts at row 0, moves down one row per column until it reaches row 3, then moves back up one row per column until it reaches row 0, repeating this bounce for as many columns as the input requires.

> **Analogy: A Ball Bouncing Between a Floor and a Ceiling**
> 
> Picture a ball dropped between a floor and a ceiling four rows apart. Each column is one moment in time: the ball moves down one row, and the instant it touches the ceiling or the floor, it reverses direction and moves back the other way, tracing the same zigzag shape forever.

![](../images/zigzag-star-pattern/1785397210624-230934519.png)

*The star position bounces between row 0 and row 3, one row per column*

---

## 4. Understand with Examples

### Example: n = 9

| Row | Output | Why |
|---|---|---|
| Row 0 | *     * | The bounce touches row 0 at columns 0 and 6, the two moments the ball is at the top |
| Row 1 | *   * * | Row 1 is crossed on the way down (column 1) and on the way up, twice more (columns 5 and 7) |
| Row 2 | * *   * | Row 2 is crossed on the way down (column 2), on the way up (column 4), and again starting the next descent (column 8) |
| Row 3 | * | The bounce only reaches the very bottom once in 9 columns, at column 3, before heading back up |

### Example: n = 4

With only 4 columns, the ball has just enough room to travel from the ceiling to the floor once, without yet bouncing back: *    /  *   /   *  /    *.

### Edge case: n = 1

A single column only ever shows the very first moment of the bounce, the star at row 0, with the remaining three rows blank.

---

## 5. How Should We Think?

Before writing any code, notice that the star's row position changes by exactly one row between any two neighboring columns, it is never computed independently from scratch.

> 💡 **Building the Intuition**
> 
> Observation 1: The row sequence across columns is 0, 1, 2, 3, 2, 1, 0, 1, 2, 3, ... a value that changes by exactly plus 1 or minus 1 at every step, never jumping.  
>   
> Observation 2: The direction only ever needs to flip at the two boundary rows, row 0 and row 3, exactly where a bouncing ball would hit the ceiling or the floor.  
>   
> Observation 3: This sequence has period 6 (down 0 to 3 takes 3 steps, up 3 to 0 takes 3 more), so the row at column c can also be reached by reflecting c mod 6 back into the 0 to 3 range.  
>   
> Observation 4: Tracking a running row and a running direction avoids the reflection arithmetic entirely, and generalizes immediately if the row count ever changed.

Two equally valid approaches follow from this: compute each column's row directly with a closed-form reflection formula, or simulate the bounce with a running pointer and a direction flag.

---

## 6. Brute Force Solution

For every column, compute its star row directly from the closed-form reflection of c mod 6 back into the 0 to 3 range, store the full 4 by n grid, then print it.

### Step by step algorithm

- For every column c from 0 to n minus 1, compute m = c mod 6.
- Reflect m back into the 0 to 3 range: if m is greater than 3, the row is 6 minus m, otherwise the row is m itself.
- Mark that (row, c) position with a star in a full 4 by n grid of spaces.
- Print all 4 rows of the grid, top to bottom.

![](../images/zigzag-star-pattern/1785397212175-558814442.png)

*Brute force flow: reflect c mod 6 into a row, for every single column independently*

**python**

```python
def zigzag_star_pattern(n):
    ROWS = 4
    grid = [[' '] * n for _ in range(ROWS)]
    for c in range(n):
        m = c % 6                                # closed-form reflection, computed fresh every column
        row = m if m <= 3 else 6 - m
        grid[row][c] = '*'
    for row in grid:
        print(''.join(row))


if __name__ == "__main__":
    zigzag_star_pattern(9)
```

**java**

```java
public class Main {
    static void zigzagStarPattern(int n) {
        int ROWS = 4;
        char[][] grid = new char[ROWS][n];
        for (char[] row : grid) java.util.Arrays.fill(row, ' ');
        for (int c = 0; c < n; c++) {
            int m = c % 6;                           // closed-form reflection, computed fresh every column
            int row = (m <= 3) ? m : 6 - m;
            grid[row][c] = '*';
        }
        for (char[] row : grid) System.out.println(new String(row));
    }

    public static void main(String[] args) {
        zigzagStarPattern(9);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void zigzagStarPattern(int n) {
    int ROWS = 4;
    vector<string> grid(ROWS, string(n, ' '));
    for (int c = 0; c < n; c++) {
        int m = c % 6;                               // closed-form reflection, computed fresh every column
        int row = (m <= 3) ? m : 6 - m;
        grid[row][c] = '*';
    }
    for (auto& row : grid) cout << row << "\n";
}

int main() {
    zigzagStarPattern(9);
    return 0;
}
```

### Why the code is written this way

- A full 4 by n grid of spaces is allocated up front, so every position starts blank and only the star positions need to be overwritten.
- The reflection formula, m if m is at most 3 otherwise 6 minus m, is recomputed independently for every single column, with no memory of the previous column's row.
- Printing happens only after the entire grid has been filled, one pass over every row.

---

## 7. Analyze the Brute Force

### Dry run for n = 6

| Column c | c mod 6 | Row |
|---|---|---|
| 0 | 0 | 0 |
| 1 | 1 | 1 |
| 2 | 2 | 2 |
| 3 | 3 | 3 |
| 4 | 4 | 6 - 4 = 2 |
| 5 | 5 | 6 - 5 = 1 |

Every column lands on the correct row, since the reflection formula is applied directly to its own position.

> **Time and Space Complexity**
> 
> **Time:** O(rows times n), a constant 4 times n, since every one of the n columns needs one reflection computation and one grid write.  
> **Space:** O(rows times n) for the full grid, even though only one cell per column is ever a star.

**Limitation:** the grid stores far more than is ever needed, 4 times n cells when only n of them are stars, and the reflection formula must be re-derived correctly for every column instead of reusing the previous column's answer.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why compute the row from scratch every time: the reflection formula works, but it treats every column as an independent problem, ignoring that neighboring columns differ by exactly one row.  
>   
> What is the actual relationship between neighboring columns: the row moves by plus 1 or minus 1 from one column to the next, never further.  
>   
> When does the direction change: only at the two boundary rows, row 0 and row 3, exactly where the bounce reverses.  
>   
> Can the full 2D grid be avoided: yes, only one star row per column ever matters, so a single array of n values (or even no array at all) replaces the full 4 by n grid.  
>   
> The core idea: track a running row and a running direction, flipping the direction only at the two boundary rows, instead of re-deriving every column's row independently.

Track a current row and a direction, starting at row 0 moving downward. After recording each column's row, flip the direction whenever the current row is about to move past row 0 or row 3, and store the answer in a single array of length n instead of a full 4 by n grid.

---

## 9. Optimized Solution

### Dry run for n = 9

| Column c | Row recorded | Direction after this column |
|---|---|---|
| 0 | 0 | still +1 (was at row 0) |
| 1 | 1 | +1 |
| 2 | 2 | +1 |
| 3 | 3 | flips to -1 (hit row 3) |
| 4 | 2 | -1 |
| 5 | 1 | -1 |
| 6 | 0 | flips to +1 (hit row 0) |
| 7 | 1 | +1 |
| 8 | 2 | +1 |

![](../images/zigzag-star-pattern/1785397214111-268319480.png)

*Optimized flow: track one running row and direction, flipping only at the two boundary rows*

**python**

```python
def zigzag_star_pattern(n):
    ROWS = 4
    star_row = [0] * n
    cur, direction = 0, 1
    for c in range(n):
        star_row[c] = cur                        # O(1) work per column, no formula re-derived
        if cur == 0:
            direction = 1
        elif cur == ROWS - 1:
            direction = -1
        cur += direction
    for row in range(ROWS):
        print(''.join('*' if star_row[c] == row else ' ' for c in range(n)))


if __name__ == "__main__":
    zigzag_star_pattern(9)
```

**java**

```java
public class Main {
    static void zigzagStarPattern(int n) {
        int ROWS = 4;
        int[] starRow = new int[n];
        int cur = 0, direction = 1;
        for (int c = 0; c < n; c++) {
            starRow[c] = cur;                       // O(1) work per column, no formula re-derived
            if (cur == 0) direction = 1;
            else if (cur == ROWS - 1) direction = -1;
            cur += direction;
        }
        for (int row = 0; row < ROWS; row++) {
            StringBuilder line = new StringBuilder();
            for (int c = 0; c < n; c++) line.append(starRow[c] == row ? '*' : ' ');
            System.out.println(line);
        }
    }

    public static void main(String[] args) {
        zigzagStarPattern(9);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void zigzagStarPattern(int n) {
    int ROWS = 4;
    vector<int> starRow(n);
    int cur = 0, direction = 1;
    for (int c = 0; c < n; c++) {
        starRow[c] = cur;                          // O(1) work per column, no formula re-derived
        if (cur == 0) direction = 1;
        else if (cur == ROWS - 1) direction = -1;
        cur += direction;
    }
    for (int row = 0; row < ROWS; row++) {
        string line(n, ' ');
        for (int c = 0; c < n; c++) if (starRow[c] == row) line[c] = '*';
        cout << line << "\n";
    }
}

int main() {
    zigzagStarPattern(9);
    return 0;
}
```

### Why This Works

Recording the running row for every column is exactly equivalent to the closed-form reflection, since both describe the same bounce, but tracking it directly needs only a comparison and an addition per column instead of a modulo and a reflection formula, and it generalizes immediately if the number of rows ever changed.

> **Time and Space Complexity**
> 
> **Time:** O(rows times n), the same order as the brute force, but with simpler, cheaper per-column work.  
> **Space:** O(n) for the star row array, down from O(rows times n) for the full grid.

---

## 10. Further Optimization: Building Each Row Directly, No Array

The running-pointer version above already drops the space from a full grid down to one array of length n, but that array still stores information for every column even though each row only touches roughly a quarter of them. Since the bounce has period 6 (3 steps down, 3 steps up), each of the 4 fixed rows can be built directly by striding through its own matching columns, with no auxiliary array of any size.

### Dry run for row 2, n = 12

| Offsets within one period of 6 | Matching columns for row 2 | Why |
|---|---|---|
| 2 and 4 | 2, 4, 8, 10 | Row 2 is touched once on the way down (offset 2) and once on the way up (offset 4) in every period of 6 columns |

![](../images/zigzag-star-pattern/1785397215586-835903301.png)

*Further optimization: derive each row's star columns directly from the period, no array at all*

**python**

```python
def zigzag_star_pattern(n):
    ROWS = 4
    period = 2 * (ROWS - 1)                      # 6: 3 steps down, 3 steps up
    for row in range(ROWS):
        chars = [' '] * n
        for c in range(row, n, period):
            chars[c] = '*'                          # on the way down
        if row != 0 and row != ROWS - 1:
            for c in range(period - row, n, period):
                chars[c] = '*'                      # on the way back up
        print(''.join(chars))


if __name__ == "__main__":
    zigzag_star_pattern(9)
```

**java**

```java
public class Main {
    static void zigzagStarPattern(int n) {
        int ROWS = 4;
        int period = 2 * (ROWS - 1);                 // 6: 3 steps down, 3 steps up
        for (int row = 0; row < ROWS; row++) {
            char[] chars = new char[n];
            java.util.Arrays.fill(chars, ' ');
            for (int c = row; c < n; c += period) chars[c] = '*';               // on the way down
            if (row != 0 && row != ROWS - 1) {
                for (int c = period - row; c < n; c += period) chars[c] = '*';  // on the way back up
            }
            System.out.println(new String(chars));
        }
    }

    public static void main(String[] args) {
        zigzagStarPattern(9);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void zigzagStarPattern(int n) {
    int ROWS = 4;
    int period = 2 * (ROWS - 1);                  // 6: 3 steps down, 3 steps up
    for (int row = 0; row < ROWS; row++) {
        string chars(n, ' ');
        for (int c = row; c < n; c += period) chars[c] = '*';                  // on the way down
        if (row != 0 && row != ROWS - 1) {
            for (int c = period - row; c < n; c += period) chars[c] = '*';     // on the way back up
        }
        cout << chars << "\n";
    }
}

int main() {
    zigzagStarPattern(9);
    return 0;
}
```

### Code walkthrough

- period is 2 times (rows minus 1), the number of columns it takes to go from row 0 down to the last row and back, 6 for 4 rows.
- The descending pass marks every column at offset row, row + period, row + 2 times period, and so on.
- Interior rows (not the two boundary rows) also get an ascending pass, at offset period minus row, since those rows are crossed twice per period.

> **Time and Space Complexity**
> 
> **Time:** O(rows times n), unchanged, every star position still needs to be written once.  
> **Space:** O(1) extra beyond the single row string being built, no auxiliary array covering all n columns is ever kept.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (closed-form reflection per cell) | O(rows times n) | O(rows times n) for the full grid | Correct, but wastes space storing a full grid when only one star per column matters. |
| Optimized (running pointer + direction flip) | O(rows times n) | O(n) for the star row array | Good default answer, simulates the bounce directly instead of re-deriving a formula each time. |
| Further optimized (direct per-row stride) | O(rows times n) | O(1) extra beyond the current row | Most space-efficient, and reads naturally once the fixed period is recognized. |

---

## 12. Key Takeaways

The zigzag pattern looks like a geometry problem, but its real structure is a bouncing sequence with a fixed period, once that period is recognized, the whole pattern can be built either by simulating the bounce column by column, or by striding directly through each row's matching columns without any array at all.

### Common Mistakes

- Forgetting to flip the direction at both boundary rows, only handling the bottom and not the top (or vice versa).
- Allocating a full rows by n grid when only one star position per column is ever needed.
- Getting the ascending-pass offset wrong for interior rows, it is period minus row, not row itself.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces no output at all. |
| n = 1 | A single star at row 0, the other 3 rows entirely blank. |

### Interview Tips

Describing the row position as a value that bounces between two boundaries, exactly like a ball between a floor and a ceiling, is usually the fastest way to make the direction-flip logic obvious, and mentioning the fixed period, 2 times rows minus 1, shows the pattern has been fully understood rather than just simulated.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid the full 2D grid"**, think: track only the current row and direction, one array of size n instead of rows times n.  
> If the interviewer says **"can you avoid extra space entirely"**, think: build each fixed row directly by striding through its matching columns using the period.  
> If the interviewer says **"what if the number of rows changed"**, think: the running-pointer version generalizes immediately, only the boundary check changes.

### Interview Follow-up Questions

- How would the direction-flip logic change if the pattern used 6 rows instead of 4?
- Can you derive the closed-form reflection formula directly from the running-pointer simulation?
- How would you build the pattern column by column instead of row by row, printing top to bottom as columns arrive one at a time?
- What is the period in terms of the row count, and why is it exactly twice the number of interior bounces?

### Pattern Connections

- Any pattern-printing problem where a position moves by a fixed step and reflects off a boundary, the same running-pointer technique applies directly.
- The reflection formula here is the same idea used to fold a value back into a fixed range, seen again in problems that map a growing index onto a small cyclic range.

> **Complexity Summary**
> 
> The brute force and optimized versions both run in O(rows times n) time; space drops from O(rows times n) for the full grid, to O(n) for the running-pointer array, to O(1) extra for the direct per-row stride version.

---

## 13. Final Summary

- **Pattern:** a bouncing-pointer pattern, the star position moves by one row per column and reflects off two fixed boundary rows.
- **Core Idea:** track a running row and direction, flipping direction only at the two boundary rows, instead of computing each column's row independently.
- **Time:** O(rows times n) for all three approaches.
- **Space:** O(rows times n) for the brute force grid, O(n) for the running-pointer array, O(1) extra for the direct per-row stride version.
- **Most Important Observation:** the star row changes by exactly one between neighboring columns, so it never needs to be recomputed from scratch.
- **Interview Difficulty:** straightforward once the bounce is recognized; the direction-flip boundary condition is the one detail worth double-checking.
- **One line memory trick:** a ball bouncing between a floor and a ceiling, one row per column.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, draw a zigzag wave of stars on a grid of exactly 4 rows and n columns.

Each column contains exactly one star. In column 0 the star is in row 0 (the top row). Moving to the next column, the star moves down one row at a time until it reaches row 3 (the bottom row), then moves back up one row at a time until it reaches row 0, and this bounce repeats for as many columns as needed. So the star rows for columns 0, 1, 2, 3, ... are 0, 1, 2, 3, 2, 1, 0, 1, 2, 3, 2, 1, 0, ..., a cycle of length 6.

Every other cell of the grid is a space. The grid is printed exactly, including the spaces at the end of a line, so every printed line has exactly n characters.

If n is 0, the grid has no columns and nothing is printed.

Input format: a single line containing the integer n.

Output format: print 4 lines, from row 0 to row 3, each exactly n characters long, where the character in column j is '*' if the star of column j is in that row and a space otherwise. If n is 0, print nothing.

## Examples

**Example 1**

```
Input:  n = 9
Output: *     *  
 *   * * 
  * *   *
   *     
```

The star rows across the 9 columns are 0, 1, 2, 3, 2, 1, 0, 1, 2. Row 0 has stars in columns 0 and 6, row 1 in columns 1, 5 and 7, row 2 in columns 2, 4 and 8, and row 3 only in column 3. Each line is padded with spaces to 9 characters.
**Example 2**

```
Input:  n = 4
Output: *   
 *  
  * 
   *
```

With only 4 columns the star goes straight down from row 0 to row 3, reaching the bottom row in the very last column with no room yet to bounce back.
**Example 3**

```
Input:  n = 12
Output: *     *     
 *   * *   *
  * *   * * 
   *     *  
```

The 6 column cycle 0, 1, 2, 3, 2, 1 repeats twice. Row 0 has stars in columns 0 and 6, row 1 in 1, 5, 7 and 11, row 2 in 2, 4, 8 and 10, and row 3 in 3 and 9.

## Constraints

- `0 <= n <= 200`

## Hints

<details><summary>Hint 1</summary>

Track a current row and a direction, starting at row 0 moving downward.

</details>

<details><summary>Hint 2</summary>

Flip the direction to upward the moment the current row reaches row 3, and back to downward the moment it returns to row 0.

</details>

<details><summary>Hint 3</summary>

Build one array of the star's row per column first, then print each of the 4 rows by checking that array.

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
    // Print exactly 4 lines, each n characters wide, tracing a zigzag
    // bounce between row 0 and row 3, one row per column.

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
        // Print exactly 4 lines, each n characters wide, tracing a zigzag
        // bounce between row 0 and row 3, one row per column.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print exactly 4 lines, each n characters wide, tracing a zigzag
    # bounce between row 0 and row 3, one row per column.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print exactly 4 lines, each n characters wide, tracing a zigzag
// bounce between row 0 and row 3, one row per column.

```

## Sample test cases

**Test 1**

Input:

```
9
```

Expected output:

```
*     *  
 *   * * 
  * *   *
   *     
```
**Test 2**

Input:

```
4
```

Expected output:

```
*   
 *  
  * 
   *
```
**Test 3**

Input:

```
1
```

Expected output:

```
*
 
 
 
```

