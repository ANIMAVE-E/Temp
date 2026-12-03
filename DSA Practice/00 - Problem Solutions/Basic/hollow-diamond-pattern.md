# Hollow Diamond Pattern

Difficulty: **Beginner** · Level 2 · 9 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: gap-and-edge per-cell checks versus measuring each row by its distance from the nearest tip and building its edges directly, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/hollow-diamond-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/hollow-diamond-pattern

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print the outline of a diamond with 2n minus 1 rows, where only the two slanted edges of every row are stars, and everything between them, including the widest middle row, is a space.

![](../images/hollow-diamond-pattern/1784791985502-693486489.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a hollow diamond outline, 2n minus 1 rows, where row r has n minus m leading spaces and a width of 2m minus 1, hollow except for its two edge positions, m being that row's distance from the nearer tip. |
| Input | n, a non-negative integer. |
| Output | Printed text: 2n minus 1 rows, each showing only the two slanted edges of the diamond; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and every row, including the widest middle one, must be hollow, with only its first and last star-region position filled in. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Hollow shape printing that combines the edge-only row construction from the hollow pyramid with the distance-from-nearest-tip measurement from the solid diamond, but with no special solid row anywhere. |
| Difficulty | Beginner |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing that this shape is a direct combination of two already-solved ideas, and specifically noticing that unlike the hollow pyramid, there is no flat base here, so no row is ever a special, fully solid case. |

---

## 3. Understand the Problem

Given a positive integer **n**, print the outline of a diamond with 2n minus 1 rows, where only the two slanted edges of every row are stars, and everything between them, including the widest middle row, is a space.

> **Analogy: A Diamond Shaped Wire Frame**
> 
> Picture a diamond shape bent entirely out of thin wire, with nothing filling the inside, not even at its widest point in the middle. Every row is just the two points where that wire frame crosses it, with empty space everywhere in between.

![](../images/hollow-diamond-pattern/1784646729664-112511122.png)

*Only the first and last position of every row are stars, even at the widest point*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | * | m is 1, width 1, the apex has no interior to hollow out, so it is just a single star. |
| Row 2 | * * | m is 2, width 3, a star, one hollow space, a star. |
| Row 3 | *   * | m is 3, width 5, a star, three hollow spaces, a star. |
| Row 4 | *     * | m is 4, the widest row, width 7, still only its two edges are stars, unlike a solid diamond. |
| Row 5 | *   * | m is 3 again, measured from the bottom tip, giving the same width 5 hollow shape as row 3. |
| Row 6 | * * | m is 2, narrowing toward the bottom tip. |
| Row 7 | * | m is 1, the final row, a single star. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

This shape looks like it needs entirely new reasoning, but it is worth checking how much of it can be assembled directly from the two closely related problems already solved earlier in this division.

> 💡 **How Should We Think?**
> 
> Observation 1: The distance-from-nearest-tip measurement, m equal to min of r and 2n minus r, is exactly the same idea already used for the solid diamond, and it still correctly folds both the widening and narrowing halves into one shared value.  
>   
> Observation 2: The edge-only row construction, a star, a hollow gap, and a star, is exactly the same idea already used for the hollow pyramid's ordinary rows.  
>   
> Observation 3: The one genuine difference from the hollow pyramid is that there is no flat base here, a diamond has two single-point tips, not a solid foundation, so unlike the hollow pyramid, no row is ever a special, fully solid case, not even the widest middle row.  
>   
> Observation 4: So this shape needs no new construction technique at all, it is simply the diamond's distance measurement combined with the pyramid's hollow-edge row shape, applied uniformly to every single row.

Explicitly noting that missing special case, no solid row anywhere, is exactly the kind of detail that separates a shallow copy-paste from a solution that shows real understanding of what changed between two related problems.

---

## 6. Brute Force Solution

For every row, first work out its distance from the nearer tip, then check every column individually, printing a space while still in the leading gap, a star at the first or last position of the star region, and a space everywhere else in between.

### Step by step algorithm

- Loop over every row r, from 1 to 2n minus 1.
- Compute m, the distance of this row from whichever tip is closer.
- Compute the gap, n minus m, and the star region width, 2m minus 1.
- For each column, print a space while still in the gap.
- Once past the gap, print a star only at the first or last position of the star region, and a space everywhere else in between.

![](../images/hollow-diamond-pattern/1784646731567-789488615.png)

*Brute force flow: find the distance from the nearest tip, then check gap and edge per column*

**python**

```python
def hollow_diamond(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top tip to bottom tip
        m = min(r, 2 * n - r)                     # this row's distance from the nearest tip
        gap = n - m
        width = 2 * m - 1
        for j in range(gap + width):               # check every column this row actually uses
            if j < gap:
                print(" ", end="")                    # still inside the leading gap
                continue
            k = j - gap                             # position inside the star region
            if k == 0 or k == width - 1:
                print("*", end="")                    # left or right edge of this row
            else:
                print(" ", end="")                    # interior of this row stays hollow
        print()                                    # move to the next line after the row


if __name__ == "__main__":
    hollow_diamond(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hollowDiamond(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest tip
            int gap = n - m;
            int width = 2 * m - 1;
            for (int j = 0; j < gap + width; j++) {       // check every column this row actually uses
                if (j < gap) {
                    System.out.print(" ");                    // still inside the leading gap
                    continue;
                }
                int k = j - gap;                            // position inside the star region
                if (k == 0 || k == width - 1) {
                    System.out.print("*");                    // left or right edge of this row
                } else {
                    System.out.print(" ");                    // interior of this row stays hollow
                }
            }
            System.out.println();                          // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hollowDiamond(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hollowDiamond(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest tip
        int gap = n - m;
        int width = 2 * m - 1;
        for (int j = 0; j < gap + width; j++) {       // check every column this row actually uses
            if (j < gap) {
                cout << " ";                              // still inside the leading gap
                continue;
            }
            int k = j - gap;                            // position inside the star region
            if (k == 0 || k == width - 1) {
                cout << "*";                              // left or right edge of this row
            } else {
                cout << " ";                              // interior of this row stays hollow
            }
        }
        cout << "\n";                                 // move to the next line after the row
    }
}

int main() {
    hollowDiamond(4);
    return 0;
}
```

### Why the code is written this way

- m is computed once per row exactly as with the solid diamond, folding both the widening and narrowing halves into one shared distance value.
- gap and width are derived from m using the same formulas as the hollow pyramid's ordinary rows, n minus m and 2m minus 1, applied here to every row with no exception for the widest one.
- The edge check, k equal to 0 or k equal to width minus 1, is still re-evaluated once per column, even though only two specific positions in the row will ever be stars.

---

## 7. Analyze the Brute Force

This is correct, since every row correctly measures its distance from the nearer tip, and every column within that row is checked against both the gap and the edge condition.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since the total width across the full diamond outline is proportional to n squared, and every position gets its own check.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** once the gap and width for a row are known, checking every interior column one at a time is unnecessary, since only the first and last position of the star region ever hold a star. That entire region can be built directly in one operation, without visiting each position individually.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: once m and the resulting width are known for a row, checking every interior position for whether it is the first or last one repeats a decision that only ever has two true outcomes per row.  
>   
> What stays the same as two earlier problems: the distance measurement from the solid diamond, and the edge-only row construction from the hollow pyramid, both transfer here completely unchanged.  
>   
> What is different here: there is no special solid row, since a diamond's tips are single points rather than a flat base, every row, including the widest one, follows the exact same hollow-edge rule.  
>   
> Can the same direct-construction technique be reused unchanged: yes, a star, a gap of spaces, and a star, or just a single star when the width is only 1, builds each row's star region in one or two operations.  
>   
> The core idea: compute m once per row, then build the hollow star region directly from it, with no special case for any row, not even the widest one.

For each row, compute its distance from the nearer tip once, then build the leading gap directly, and build the star region as either a single star, when the row is only one star wide, or a star, a gap of spaces, and a star otherwise. Concatenate both pieces and print the row with a single call.

---

## 9. Optimized Solution

For each row, compute its distance from the nearer tip once, then build the hollow star region directly and print the whole row with a single call.

### Dry run for n = 4

| Row r | Distance m | Built directly as | Why |
|---|---|---|---|
| 1 | 1 | "   *" | Width 1, the apex, has no interior to hollow out, so it is just a single star. |
| 2 | 2 | "  * *" | Width 3, a star, one hollow space, a star. |
| 3 | 3 | " *   *" | Width 5, a star, three hollow spaces, a star. |
| 4 | 4 | "*     *" | The widest row, width 7, still hollow, no special solid case here. |
| 5 | 3 | " *   *" | m is 3 again, measured from the bottom tip, matching row 3. |
| 6 | 2 | "  * *" | Narrowing toward the bottom tip. |
| 7 | 1 | "   *" | The final row, a single star. |

![](../images/hollow-diamond-pattern/1784646733282-920254617.png)

*Optimized flow: find the distance from the nearest tip, build the row directly*

**python**

```python
def hollow_diamond(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top tip to bottom tip
        m = min(r, 2 * n - r)                     # this row's distance from the nearest tip
        gap = n - m
        width = 2 * m - 1
        stars = "*" if width == 1 else "*" + " " * (width - 2) + "*"  # only the two edges, direct
        row = " " * gap + stars
        print(row)                               # one print call per row instead of per character


if __name__ == "__main__":
    hollow_diamond(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hollowDiamond(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest tip
            int gap = n - m;
            int width = 2 * m - 1;
            String stars = width == 1 ? "*" : "*" + " ".repeat(width - 2) + "*";  // only the two edges
            String row = " ".repeat(gap) + stars;
            System.out.println(row);                       // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hollowDiamond(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hollowDiamond(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest tip
        int gap = n - m;
        int width = 2 * m - 1;
        string stars = width == 1 ? "*" : "*" + string(width - 2, ' ') + "*";  // only the two edges
        string row = string(gap, ' ') + stars;
        cout << row << "\n";                          // one print call per row instead of per character
    }
}

int main() {
    hollowDiamond(4);
    return 0;
}
```

### Why This Works

This works because m still correctly measures every row's distance from the nearer tip, exactly as with the solid diamond, and because a row's hollow star region depends only on its width, exactly as with the hollow pyramid's ordinary rows; since a diamond has no flat base, that same hollow-edge construction applies uniformly to every single row, including the widest one, with no special case anywhere.

| Case | What Happens | Result |
|---|---|---|
| A row's width, 2m minus 1, is exactly 1 | It is built directly as a single star with no gap construction needed | The narrowest rows, at both tips, are correct immediately |
| A row's width is greater than 1, including the widest middle row | It is built by concatenating a star, a width minus 2 space gap, and a star | Every row, with no exception, shows only its two hollow edges |

### Code walkthrough

- m is computed once per row as the minimum of r and 2n minus r, exactly the same distance measurement already used for the solid diamond.
- The star region is built as either a single star or a star-gap-star construction depending only on width, reusing the hollow pyramid's ordinary-row logic for every row with no exception.
- Concatenating the leading gap and the star region and printing once per row completes the entire hollow diamond without ever special casing the widest row.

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
| Build all 7 rows | "   *", "  * *", " *   *", "*     *", " *   *", "  * *", "   *" | Each row is still built directly from its own m value and width, independent of the others. |
| Join with newlines | All 7 rows joined into one string | Joining every row in advance assembles the complete hollow diamond as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire hollow diamond, regardless of how many rows it has. |

![](../images/hollow-diamond-pattern/1784646734848-223357212.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def hollow_diamond(n):
    total_rows = 2 * n - 1
    rows = []
    for r in range(1, total_rows + 1):
        m = min(r, 2 * n - r)
        gap = n - m
        width = 2 * m - 1
        stars = "*" if width == 1 else "*" + " " * (width - 2) + "*"
        rows.append(" " * gap + stars)              # build every row directly, one operation each
    print("\n".join(rows))                        # join every row and output the whole pattern at once


if __name__ == "__main__":
    hollow_diamond(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hollowDiamond(int n) {
        int totalRows = 2 * n - 1;
        StringBuilder sb = new StringBuilder();
        for (int r = 1; r <= totalRows; r++) {
            int m = Math.min(r, 2 * n - r);
            int gap = n - m;
            int width = 2 * m - 1;
            String stars = width == 1 ? "*" : "*" + " ".repeat(width - 2) + "*";
            sb.append(" ".repeat(gap)).append(stars);       // build every row directly, one operation each
            if (r < totalRows) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                          // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hollowDiamond(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hollowDiamond(int n) {
    int totalRows = 2 * n - 1;
    string full;
    for (int r = 1; r <= totalRows; r++) {
        int m = min(r, 2 * n - r);
        int gap = n - m;
        int width = 2 * m - 1;
        string stars = width == 1 ? "*" : "*" + string(width - 2, ' ') + "*";
        full += string(gap, ' ') + stars;               // build every row directly, one operation each
        if (r < totalRows) {
            full += "\n";
        }
    }
    cout << full;                                     // output the whole pattern with a single call
}

int main() {
    hollowDiamond(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built directly from its own m and width, exactly as in the optimized version, the only change is collecting each finished row instead of printing it immediately.
- Joining all 2n minus 1 rows with newline characters assembles the complete hollow diamond as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole outline, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check gap and edge per column) | O(n squared) checks | O(1) extra | Rows top to bottom, every row, with no exception, must be hollow except its two edges | Correct, but re-derives the same row-level fact once per column instead of once per row. |
| Optimized (measure distance, build hollow row directly, print per row) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, every row, with no exception, must be hollow except its two edges | Good default answer, combines the diamond's distance measurement with the pyramid's hollow-edge construction. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, every row, with no exception, must be hollow except its two edges | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

A hollow diamond combines the edge only row logic from a hollow pyramid with the distance from the nearest tip idea from a solid diamond, but unlike the hollow pyramid, there is no special solid row anywhere, since a diamond has no flat base, both tips are single points and the shape is symmetric all the way through.

### Common Mistakes

- Copying the hollow pyramid solution directly and accidentally making the widest middle row solid, when it should stay hollow like every other row.
- Forgetting that a width of 1 star has no interior to hollow out, and would otherwise produce an empty string.
- Getting the distance from the nearest tip formula wrong, which breaks the symmetry between the top and bottom halves.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output. |
| n = 1 | The diamond collapses to a single row, a single star. |

### Interview Tips

Explicitly noting that this shape has no special row, unlike the hollow pyramid solved earlier, shows a clear understanding of exactly which structural detail changed between two closely related problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how is this different from the hollow pyramid"**, think: a diamond has two point tips instead of a flat base, so no row is ever a special, fully solid case.  
> If the interviewer says **"can you reuse work from an earlier problem"**, think: combine the diamond's distance measurement with the pyramid's hollow-edge row construction directly.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join with newlines, print once.

### Interview Follow-up Questions

- Why does a diamond have no special solid row while a pyramid does?
- Can you extend this hollow diamond into a hollow butterfly by cutting it in half at the widest row?
- How would you print a hollow diamond where the two edges are two characters thick instead of one?
- What is the total star count in this hollow diamond, and how much less is it than the solid diamond of the same size?
- How would you adapt this approach to draw a hollow diamond that is wider than it is tall?

### Pattern Connections

- The solid diamond, whose distance-from-nearest-tip measurement, m equal to min of r and 2n minus r, is reused here completely unchanged.
- The hollow pyramid, whose edge-only row construction is reused here for every row, but without that problem's special solid base case.
- The butterfly and hourglass patterns later in this division, which split this same symmetric, distance-based idea into two independent halves.
- Any problem built by combining two already-solved techniques, where the real skill is correctly identifying which parts transfer and which single detail, here the missing special row, does not.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: gap-and-edge per cell checks in the brute force version, one formula built row per print call in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** hollow shape printing that combines the edge-only row construction from the hollow pyramid with the distance-from-nearest-tip measurement from the solid diamond, but with no special solid row anywhere.
- **Core Idea:** compute m, a row's distance from the nearer tip, exactly as with the solid diamond, then build that row's hollow star region, a single star or a star-gap-star, exactly as with the hollow pyramid's ordinary rows, applied uniformly with no special case for any row.
- **Time:** O(n squared) checks for the brute force, O(n) output calls for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** combining two previously solved techniques often works directly, but only after carefully checking whether any special case from either original problem still applies.
- **Interview Difficulty:** easy to produce the correct shape by adapting the hollow pyramid; explicitly noting the missing special row is what shows real pattern recognition.
- **One line memory trick:** diamond's distance measurement plus pyramid's hollow-edge row, but with no solid row anywhere.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print the outline of a diamond made of stars (*) and spaces.

The diamond has 2*n - 1 rows. Number the rows r = 1, 2, ..., 2*n - 1 from top to bottom and let m = min(r, 2*n - r), so m grows from 1 at the top tip to n on the widest middle row and shrinks back to 1 at the bottom tip. Row r consists of:
- n - m leading spaces, then
- a region of width 2*m - 1 in which only the first and the last positions are stars and every position between them is a space.

When m is 1 the region is a single star, so the top and bottom tips are one star each. The widest row (m = n) has no leading spaces. Nothing is printed after the last star of a row, so no row has trailing spaces.

If n is 0 nothing is printed.

Input format: a single integer n.

Output format: print the 2*n - 1 rows of the diamond from top to bottom, one row per line.

## Examples

**Example 1**

```
Input:  n = 4
Output:    *
  * *
 *   *
*     *
 *   *
  * *
   *
```

There are 7 rows. Row 1 (m = 1) is 3 spaces and one star. Row 2 (m = 2) is 2 spaces then "* *". Row 3 (m = 3) is 1 space then "*   *". Row 4 (m = 4) has no leading space and is "*     *". Rows 5 to 7 repeat rows 3, 2 and 1.
**Example 2**

```
Input:  n = 1
Output: *
```

A single row with m = 1, which is just one star.
**Example 3**

```
Input:  n = 2
Output:  *
* *
 *
```

Rows 1 and 3 are one space and one star. Row 2 has width 3 with only its two edges filled, giving "* *".

## Constraints

- `0 <= n <= 50`

## Hints

<details><summary>Hint 1</summary>

This combines two ideas you may already have used elsewhere: measuring distance from the nearer tip (from a solid diamond), and drawing only the two edges of a region (from a hollow pyramid).

</details>

<details><summary>Hint 2</summary>

For a row whose star region has width w, only its first and last character are stars; every position strictly between them is a space.

</details>

<details><summary>Hint 3</summary>

Unlike a hollow pyramid, there is no special solid row here at all, not even at the widest point, since a diamond has two pointed tips rather than one flat base.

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
    // Print a hollow diamond outline of (2*n - 1) rows. Row r has (n - m)
    // leading spaces and a width of (2*m - 1), hollow except for its two
    // edge positions, where m is that row's distance from the nearer tip.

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
        // Print a hollow diamond outline of (2*n - 1) rows. Row r has (n - m)
        // leading spaces and a width of (2*m - 1), hollow except for its two
        // edge positions, where m is that row's distance from the nearer tip.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print a hollow diamond outline of (2*n - 1) rows. Row r has (n - m)
    # leading spaces and a width of (2*m - 1), hollow except for its two
    # edge positions, where m is that row's distance from the nearer tip.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print a hollow diamond outline of (2*n - 1) rows. Row r has (n - m)
// leading spaces and a width of (2*m - 1), hollow except for its two
// edge positions, where m is that row's distance from the nearer tip.

```

## Sample test cases

**Test 1**

Input:

```
4
```

Expected output:

```
   *
  * *
 *   *
*     *
 *   *
  * *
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
2
```

Expected output:

```
 *
* *
 *
```

