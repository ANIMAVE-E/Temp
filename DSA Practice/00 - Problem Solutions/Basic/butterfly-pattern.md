# Butterfly Pattern

Difficulty: **Beginner** · Level 2 · 9 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: per-cell left-wing/right-wing/gap checks versus measuring each row by its distance from the nearest tip and building both wings directly, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/butterfly-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/butterfly-pattern

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print a butterfly shape with 2n minus 1 rows, where every row has two wings of stars, one on the left and one on the right, growing toward each other until they meet at the widest row, then shrinking apart again.

![](../images/butterfly-pattern/1784792114421-100599078.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a butterfly shape, 2n minus 1 rows, every row exactly 2n characters wide, split into a left wing of m stars, a gap of 2 times n minus m spaces, and a right wing of m stars, where m is that row's distance from the nearer tip. |
| Input | n, a non-negative integer. |
| Output | Printed text: 2n minus 1 rows, each exactly 2n characters wide, two wings meeting at the widest row; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and every row must be exactly 2n characters wide, split into a left wing, a gap, and a right wing according to that row's distance from the nearer tip. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern printing that reuses the diamond's distance-from-nearest-tip measurement, but splits each row into two independent, mirrored wings around a shrinking central gap instead of a single growing block with a leading gap. |
| Difficulty | Beginner |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing that the total row width, 2n, never changes across the whole shape, only how that fixed width is split between the two wings and the gap between them. |

---

## 3. Understand the Problem

Given a positive integer **n**, print a butterfly shape with 2n minus 1 rows, where every row has two wings of stars, one on the left and one on the right, growing toward each other until they meet at the widest row, then shrinking apart again.

> **Analogy: A Butterfly Opening and Closing Its Wings**
> 
> Picture a butterfly at the moment its two wings meet fully open, flat against each other with no gap left between them, and then imagine that same butterfly gradually closing its wings both above and below that moment, leaving a growing gap between the two wingtips the further a row is from that middle point.

![](../images/butterfly-pattern/1784646818483-71521485.png)

*Two wings of stars grow toward each other, meeting at the widest row*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | *      * | m is 1, both wings are a single star, separated by the largest possible gap, 2 times 4 minus 1, which is 6. |
| Row 2 | **    ** | m is 2, both wings grow to 2 stars, the gap shrinks to 4. |
| Row 3 | ***  *** | m is 3, both wings grow to 3 stars, the gap shrinks to 2. |
| Row 4 | ******** | m is 4, the widest row, both wings meet completely, no gap left at all. |
| Row 5 | ***  *** | m is 3 again, measured from the bottom tip, the wings begin separating. |
| Row 6 | **    ** | m is 2, the gap keeps growing as the wings shrink. |
| Row 7 | *      * | m is 1, the final row, the widest possible gap again. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

With n = 1, the two wings collapse into a single touching star.

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

The diamond already showed that measuring a row's distance from the nearer tip collapses a widen-then-narrow shape into a single formula. It is worth checking exactly what changes and what stays the same when a row is split into two separate wings instead of one block.

> 💡 **How Should We Think?**
> 
> Observation 1: The same distance-from-nearest-tip value, m equal to min of r and 2n minus r, still correctly describes how far along the shape any given row is, exactly as with the diamond.  
>   
> Observation 2: The genuine difference here is what that distance controls, in the diamond it set a single growing star region with a leading gap, here it instead sets the size of two separate wings, one on each side, with the gap sitting between them instead of in front of them.  
>   
> Observation 3: Testing a small example, n equal to 4, shows that every single row is exactly 2n characters wide, no matter how large or small its wings are, only the split between stars and gap changes, never the total.  
>   
> Observation 4: Since m already gives the size of each wing directly, the gap size follows immediately as whatever is left over, 2 times n minus m, and all three pieces, left wing, gap, right wing, can be built directly and concatenated.

Checking that the total row width never changes is a simple but powerful self check, if any built row comes out a different length than 2n, something in the wing or gap formula is wrong.

---

## 6. Brute Force Solution

For every row, first work out its distance from the nearer tip, then check every one of the 2n columns individually, deciding whether that position falls inside the left wing, the right wing, or the gap between them.

### Step by step algorithm

- Loop over every row r, from 1 to 2n minus 1.
- Compute m, the distance of this row from whichever tip is closer.
- Check every one of the 2n columns for this row.
- Print a star if the column is inside the first m positions, the left wing.
- Print a star if the column is inside the last m positions, the right wing.
- Otherwise print a space, the gap between the two wings.

![](../images/butterfly-pattern/1784646820599-691782231.png)

*Brute force flow: find the distance from the nearest tip, then check left wing, right wing, or gap*

**python**

```python
def butterfly_pattern(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top tip to bottom tip
        m = min(r, 2 * n - r)                     # this row's distance from the nearest tip
        for j in range(2 * n):                      # every row uses the same total width, 2n
            if j < m:
                print("*", end="")                     # inside the left wing
            elif j >= 2 * n - m:
                print("*", end="")                     # inside the right wing
            else:
                print(" ", end="")                     # the gap between the two wings
        print()                                    # move to the next line after the row


if __name__ == "__main__":
    butterfly_pattern(4)
```

**java**

```java
import java.util.*;

public class Main {
    void butterflyPattern(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest tip
            for (int j = 0; j < 2 * n; j++) {             // every row uses the same total width, 2n
                if (j < m) {
                    System.out.print("*");                    // inside the left wing
                } else if (j >= 2 * n - m) {
                    System.out.print("*");                    // inside the right wing
                } else {
                    System.out.print(" ");                    // the gap between the two wings
                }
            }
            System.out.println();                          // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.butterflyPattern(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void butterflyPattern(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest tip
        for (int j = 0; j < 2 * n; j++) {             // every row uses the same total width, 2n
            if (j < m) {
                cout << "*";                              // inside the left wing
            } else if (j >= 2 * n - m) {
                cout << "*";                              // inside the right wing
            } else {
                cout << " ";                              // the gap between the two wings
            }
        }
        cout << "\n";                                 // move to the next line after the row
    }
}

int main() {
    butterflyPattern(4);
    return 0;
}
```

### Why the code is written this way

- m is computed once per row exactly as with the diamond, folding both the widening and narrowing halves into one shared distance value.
- The inner loop always runs the same fixed 2n times per row, reflecting that the total row width never changes across the whole shape.
- Each of the 2n columns is checked individually against both the left wing and right wing boundary, even though those boundaries only ever change at two specific positions per row.

---

## 7. Analyze the Brute Force

This is correct, since every column in every row is checked against both wing conditions before deciding what to print.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since every row checks a fixed 2n columns and there are proportional to n such rows.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** once the wing size m and the gap size for a row are known, checking every column individually adds nothing, since only the boundary positions of the two wings ever change, everything in between them is always the same character. Both wings and the gap can instead be built directly, in three single operations.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: once m is known, checking whether each of the 2n columns belongs to the left wing, the right wing, or the gap repeats a decision that only ever changes at two fixed boundary positions.  
>   
> What stays the same as the diamond: the underlying insight, m equal to min of r and 2n minus r, still measures every row's progress through the shape in one shared value.  
>   
> What is different here: instead of one growing star region with a leading gap, there are now two independently sized wings with the gap sitting between them, and the total row width, 2n, stays fixed the entire time.  
>   
> Can the same direct-construction technique be reused unchanged: yes, three repeat operations, one for the left wing, one for the gap, one for the right wing, build the entire row in three steps instead of 2n individual checks.  
>   
> The core idea: compute m once per row, then build the left wing, the gap, and the right wing directly, and concatenate all three.

For each row, compute its distance from the nearer tip once, then build the left wing, the gap, and the right wing directly, each with a single operation, and concatenate all three into one row string. This removes all per cell branching, needing only one print call per row.

---

## 9. Optimized Solution

For each row, compute its distance from the nearer tip once, then build both wings and the gap between them directly, and print the whole row with a single call.

### Dry run for n = 4

| Row r | Distance m | Built directly as | Why |
|---|---|---|---|
| 1 | 1 | "*      *" | A wing of 1 star on each side, the widest possible gap, 6, in between. |
| 2 | 2 | "**    **" | Both wings grow to 2 stars, the gap shrinks to 4. |
| 3 | 3 | "***  ***" | Both wings grow to 3 stars, the gap shrinks to 2. |
| 4 | 4 | "********" | The widest row, both wings meet, no gap at all. |
| 5 | 3 | "***  ***" | m is 3 again, measured from the bottom tip, matching row 3. |
| 6 | 2 | "**    **" | Narrowing back toward the bottom tip. |
| 7 | 1 | "*      *" | The final row, matching row 1. |

![](../images/butterfly-pattern/1784646822579-508539096.png)

*Optimized flow: find the distance from the nearest tip, build both wings and the gap directly*

**python**

```python
def butterfly_pattern(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top tip to bottom tip
        m = min(r, 2 * n - r)                     # this row's distance from the nearest tip
        gap = 2 * (n - m)
        row = "*" * m + " " * gap + "*" * m         # build both wings and the gap directly
        print(row)                               # one print call per row instead of per character


if __name__ == "__main__":
    butterfly_pattern(4)
```

**java**

```java
import java.util.*;

public class Main {
    void butterflyPattern(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest tip
            int gap = 2 * (n - m);
            String row = "*".repeat(m) + " ".repeat(gap) + "*".repeat(m);  // build both wings directly
            System.out.println(row);                       // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.butterflyPattern(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void butterflyPattern(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest tip
        int gap = 2 * (n - m);
        string row = string(m, '*') + string(gap, ' ') + string(m, '*');  // build both wings directly
        cout << row << "\n";                          // one print call per row instead of per character
    }
}

int main() {
    butterflyPattern(4);
    return 0;
}
```

### Why This Works

This works because m, exactly as with the diamond, correctly measures every row's distance from the nearer tip, and because the total row width is always fixed at 2n, the gap size follows immediately as whatever remains after both wings are accounted for, 2 times n minus m; a direct repeat operation constructs each wing in one step, and another constructs the gap, with no dependence on checking individual columns.

| Case | What Happens | Result |
|---|---|---|
| Row r's distance from the nearer tip, m, is computed as min of r and 2n minus r | Both wings are built directly as m stars each, and the gap as the remaining 2n minus 2m positions | The row is correct immediately, with its total width always exactly 2n |
| All 2n minus 1 rows are built this way | Each row's wing size and gap size are derived directly from its own m | The full butterfly appears correctly, with only 2n minus 1 output calls instead of a much larger number of individual column checks |

### Code walkthrough

- m is computed once per row as the minimum of r and 2n minus r, exactly the same distance measurement already used for the diamond.
- A direct repeat operation builds the left wing as m stars, another builds the gap as 2 times n minus m spaces, and a third builds the right wing as m more stars.
- Concatenating those three pieces and printing once per row completes the entire butterfly without ever checking an individual column.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) total characters produced, the same as the brute force, but with no per cell branching and only O(n) print calls instead of O(n squared) checks.  
> **Space:** O(n), for the single row string being built and printed at a time.

---

## 10. Further Optimization: A Single Output Call

Every row is already being built directly in one operation, so instead of printing each one separately, all rows can be built first, joined together with newline characters, and the entire pattern can be produced with a **single** output call.

### Dry run for n = 4

| Step | Result | Why |
|---|---|---|
| Build all 7 rows | "*      *", "**    **", "***  ***", "********", "***  ***", "**    **", "*      *" | Each row is still built directly from its own m value, independent of the others. |
| Join with newlines | All 7 rows joined into one string | Joining every row in advance assembles the complete butterfly as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire butterfly, regardless of how many rows it has. |

![](../images/butterfly-pattern/1784646824378-822823391.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def butterfly_pattern(n):
    total_rows = 2 * n - 1
    rows = []
    for r in range(1, total_rows + 1):
        m = min(r, 2 * n - r)
        gap = 2 * (n - m)
        rows.append("*" * m + " " * gap + "*" * m)   # build every row directly, one operation each
    print("\n".join(rows))                        # join every row and output the whole pattern at once


if __name__ == "__main__":
    butterfly_pattern(4)
```

**java**

```java
import java.util.*;

public class Main {
    void butterflyPattern(int n) {
        int totalRows = 2 * n - 1;
        StringBuilder sb = new StringBuilder();
        for (int r = 1; r <= totalRows; r++) {
            int m = Math.min(r, 2 * n - r);
            int gap = 2 * (n - m);
            sb.append("*".repeat(m)).append(" ".repeat(gap)).append("*".repeat(m));  // build directly
            if (r < totalRows) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                          // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.butterflyPattern(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void butterflyPattern(int n) {
    int totalRows = 2 * n - 1;
    string full;
    for (int r = 1; r <= totalRows; r++) {
        int m = min(r, 2 * n - r);
        int gap = 2 * (n - m);
        full += string(m, '*') + string(gap, ' ') + string(m, '*');  // build every row directly
        if (r < totalRows) {
            full += "\n";
        }
    }
    cout << full;                                     // output the whole pattern with a single call
}

int main() {
    butterflyPattern(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built directly from its own m value, exactly as in the optimized version, the only change is collecting each finished row instead of printing it immediately.
- Joining all 2n minus 1 rows with newline characters assembles the complete butterfly as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole shape, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check every column for left wing, right wing, or gap) | O(n squared) checks | O(1) extra | Rows top to bottom, every row exactly 2n wide, split into left wing, gap, right wing | Correct, but checks every column individually when only two boundary positions per row actually matter. |
| Optimized (measure distance, build both wings and gap directly, print per row) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, every row exactly 2n wide, split into left wing, gap, right wing | Good default answer, builds all three pieces of a row directly from a single distance measurement. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, every row exactly 2n wide, split into left wing, gap, right wing | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

A butterfly shares the exact same distance from the nearest tip idea used for the diamond, the only real difference is what each row is built from, two growing wings with a shrinking gap between them, instead of a single growing block of stars with a leading gap.

### Common Mistakes

- Forgetting that the total row width, 2n, stays exactly the same for every row, only how that width is split between wings and gap changes.
- Mixing up the gap formula, it should be 2 times n minus m, not simply n minus m.
- Forgetting the n = 0 edge case, where nothing at all should be printed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output. |
| n = 1 | The two wings collapse into a single touching star. |

### Interview Tips

Noticing that the total row width never changes across the whole shape, only the split between stars and the gap does, is a useful check to verify a solution against, every row should always have exactly the same length.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how is this related to the diamond"**, think: it reuses the same distance-from-nearest-tip measurement, but splits the row into two wings and a gap instead of one block and a leading gap.  
> If the interviewer says **"does every row have the same total width"**, think: yes, always 2n, verify any built row against that as a sanity check.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join with newlines, print once.

### Interview Follow-up Questions

- Why does the total row width stay fixed at 2n even though the wings and gap both change size every row?
- How would you print a hollow butterfly, where each wing is only its outer edge instead of solid?
- Can you derive the total star count across the whole butterfly in closed form, in terms of n?
- How would this approach change if the two wings needed to be different sizes instead of mirror images of each other?
- How would you adapt this to print only the top half of the butterfly, stopping at the widest row?

### Pattern Connections

- The solid diamond, whose distance-from-nearest-tip measurement, m equal to min of r and 2n minus r, is reused here completely unchanged.
- The hourglass pattern later in this division, which mirrors this same two-wing idea but growing apart instead of together.
- The hollow diamond, whose edge-only construction could be combined with this butterfly's two-wing split to build a hollow butterfly.
- Any shape built from two independent, mirrored regions with a gap between them, where the gap size always follows from the total width minus both regions.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: per cell wing checks in the brute force version, two wings and a gap built per row in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** pattern printing that reuses the diamond's distance-from-nearest-tip measurement, but splits each row into two independent, mirrored wings around a shrinking central gap instead of a single growing block with a leading gap.
- **Core Idea:** compute m, a row's distance from the nearer tip, exactly as with the diamond, then build a left wing of m stars, a gap of 2n minus 2m spaces, and a right wing of m stars, all three pieces built directly and concatenated.
- **Time:** O(n squared) checks for the brute force, O(n) output calls for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** a fixed total row width is a strong invariant, verifying it holds for every row is a fast way to catch a wrong wing or gap formula.
- **Interview Difficulty:** easy to produce the correct shape with two nested loops; explaining the fixed-width invariant and the shared distance measurement is what shows real pattern recognition.
- **One line memory trick:** m equals min of r and 2n minus r, then build wing, gap, wing, of sizes m, 2n minus 2m, m.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print a butterfly made of stars.

The butterfly has 2 * n - 1 rows, and every row is exactly 2 * n characters wide. Number the rows from 1 to 2 * n - 1. For row i, let m = min(i, 2 * n - i), which is the distance from row i to the nearer tip (top or bottom), counting the tip row itself as 1. Row i consists of:

- a left wing of m stars,
- a gap of 2 * (n - m) spaces,
- a right wing of m stars.

So both wings start with one star in the first row, grow by one star per row until they touch in the middle row (row n, which is 2 * n stars with no gap), and then shrink back to one star each in the last row. The pattern is symmetric from left to right and from top to bottom.

If n is 0, there are no rows and nothing is printed.

Input format: a single line containing the integer n.

Output format: print the 2 * n - 1 rows of the butterfly, one per line. Every row starts and ends with a star, so there are no leading or trailing spaces.

## Examples

**Example 1**

```
Input:  n = 4
Output: *      *
**    **
***  ***
********
***  ***
**    **
*      *
```

There are 7 rows of width 8. Row 1 has one star per wing and a gap of 6 spaces, row 2 has two stars per wing and a gap of 4, row 3 has three stars per wing and a gap of 2, and row 4 has four stars per wing and no gap. Rows 5 to 7 mirror rows 3 to 1.
**Example 2**

```
Input:  n = 1
Output: **
```

There is a single row of width 2. Each wing has one star and the gap is 0, so the row is two stars.
**Example 3**

```
Input:  n = 2
Output: *  *
****
*  *
```

3 rows of width 4: the wings start one star wide with a gap of 2 spaces, meet fully in the middle row, then separate again.

## Constraints

- `0 <= n <= 50`

## Hints

<details><summary>Hint 1</summary>

Reuse the same distance-from-nearer-tip measurement m as a solid diamond.

</details>

<details><summary>Hint 2</summary>

Unlike the diamond, split each row into two independent, mirrored wings, rather than one growing block with a leading gap.

</details>

<details><summary>Hint 3</summary>

Every row must total exactly 2*n characters: the left wing (m stars), the gap ((n - m) spaces on each side, or 2*(n - m) total between the wings), and the right wing (m stars).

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
    // Print a butterfly of (2*n - 1) rows, each exactly 2*n characters wide:
    // a left wing of m stars, a gap of 2*(n - m) spaces, and a right wing of
    // m stars, where m is that row's distance from the nearer tip.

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
        // Print a butterfly of (2*n - 1) rows, each exactly 2*n characters wide:
        // a left wing of m stars, a gap of 2*(n - m) spaces, and a right wing of
        // m stars, where m is that row's distance from the nearer tip.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print a butterfly of (2*n - 1) rows, each exactly 2*n characters wide:
    # a left wing of m stars, a gap of 2*(n - m) spaces, and a right wing of
    # m stars, where m is that row's distance from the nearer tip.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print a butterfly of (2*n - 1) rows, each exactly 2*n characters wide:
// a left wing of m stars, a gap of 2*(n - m) spaces, and a right wing of
// m stars, where m is that row's distance from the nearer tip.

```

## Sample test cases

**Test 1**

Input:

```
4
```

Expected output:

```
*      *
**    **
***  ***
********
***  ***
**    **
*      *
```
**Test 2**

Input:

```
1
```

Expected output:

```
**
```
**Test 3**

Input:

```
2
```

Expected output:

```
*  *
****
*  *
```

