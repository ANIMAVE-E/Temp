# Hourglass Pattern

Difficulty: **Beginner** · Level 2 · 9 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: per-cell space-or-star checks versus measuring each row by its distance from the nearest edge and building it directly, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/hourglass-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/hourglass-pattern

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print an hourglass shape with 2n minus 1 rows, wide and solid at the top, narrowing down to a single star in the exact middle, then widening back out to a solid row at the bottom.

![](../images/hourglass-pattern/1784792238415-736145083.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print an hourglass, 2n minus 1 rows, where row r has m minus 1 leading spaces followed by 2 times n minus m, plus 1, stars, and m is that row's distance from the nearer of the top or bottom edge. |
| Input | n, a non-negative integer. |
| Output | Printed text: 2n minus 1 rows, solid and wide at the top and bottom, pinched to a single star in the middle; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and row r must contain exactly m minus 1 spaces followed by 2 times n minus m, plus 1, stars, where m is min of r and 2n minus r, this ordering and length is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern printing that reuses the diamond's distance-from-nearest-edge measurement, but with the growth direction inverted, the star region shrinks toward the middle while the gap grows, instead of the other way around. |
| Difficulty | Beginner |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing that this shape is the diamond with the roles of the gap and the star region swapped, and deriving the new formula directly from the diamond's instead of working it out from scratch. |

---

## 3. Understand the Problem

Given a positive integer **n**, print an hourglass shape with 2n minus 1 rows, wide and solid at the top, narrowing down to a single star in the exact middle, then widening back out to a solid row at the bottom.

> **Analogy: A Sand Timer**
> 
> Picture an actual hourglass sand timer, wide at the top chamber, pinched down to a single narrow neck in the middle where the sand passes through, and wide again at the bottom chamber. The pinch point is a single grain wide, exactly one star, with both sides mirroring each other around it.

![](../images/hourglass-pattern/1784646925051-144670381.png)

*Rows narrow down to a single star in the middle, then widen back out*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | ******* | m is 1, the top edge, no gap yet, and 2 times 4 minus 1, plus 1, which is 7, stars, the widest row. |
| Row 2 | ***** | m is 2, one space of gap appears, and the star count shrinks to 5. |
| Row 3 | *** | m is 3, the gap grows to 2, the star count shrinks to 3. |
| Row 4 | * | m is 4, the middle row, the pinch point, gap of 3 and exactly 1 star. |
| Row 5 | *** | m is 3 again, measured from the bottom edge, matching row 3 as the shape widens back out. |
| Row 6 | ***** | m is 2, continuing to widen toward the bottom edge. |
| Row 7 | ******* | m is 1, the final row, the widest row again, matching row 1. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

With n = 1, the top and bottom chambers collapse into a single row, a single star.

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

Since the diamond already established the distance-from-nearest-tip idea, it is worth checking exactly what has to change to turn a diamond inside out into an hourglass.

> 💡 **How Should We Think?**
> 
> Observation 1: The same distance measurement, m equal to min of r and 2n minus r, still applies here, since this shape is still symmetric about its middle row, exactly like the diamond.  
>   
> Observation 2: The genuine difference is which quantity grows and which one shrinks toward the middle, in the diamond the star region grew toward the middle while the gap shrank, here it is the exact opposite, the star region shrinks toward the middle while the gap grows.  
>   
> Observation 3: Testing this against a small example, n equal to 4, confirms it: the middle row, m equal to n, has the largest gap and the smallest star count, exactly one star, the pinch point of the hourglass.  
>   
> Observation 4: Once that swap is made, gap equals m minus 1 instead of n minus m, and stars equal 2 times n minus m, plus 1, instead of 2m minus 1, the same direct-construction and distance-measurement techniques from the diamond still apply without any further changes.

That single swap, growing and shrinking trading places, is the entire difference between deriving this formula from scratch and deriving it directly from the diamond already solved.

---

## 6. Brute Force Solution

For every row, first work out its distance from the nearer edge, top or bottom, then use two nested loops, printing a single space or star one character at a time based on the leading gap for that row.

### Step by step algorithm

- Loop over every row r, from 1 to 2n minus 1.
- Compute m, the distance of this row from whichever edge is closer, top or bottom.
- Compute the gap, m minus 1, and the star count, 2 times n minus m, plus 1.
- Check every column, printing a space while still in the gap, and a star afterward.
- After finishing a row, move to the next line.

![](../images/hourglass-pattern/1784646926862-990908887.png)

*Brute force flow: find the distance from the nearest edge, then print space or star per column*

**python**

```python
def hourglass_pattern(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top edge to bottom edge
        m = min(r, 2 * n - r)                     # this row's distance from the nearest tip
        gap = m - 1
        stars = 2 * (n - m) + 1
        for j in range(gap + stars):               # check every column this row actually uses
            if j < gap:
                print(" ", end="")                    # still inside the leading gap
            else:
                print("*", end="")                    # inside the star region
        print()                                    # move to the next line after the row


if __name__ == "__main__":
    hourglass_pattern(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hourglassPattern(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top edge to bottom edge
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest tip
            int gap = m - 1;
            int stars = 2 * (n - m) + 1;
            for (int j = 0; j < gap + stars; j++) {       // check every column this row actually uses
                if (j < gap) {
                    System.out.print(" ");                    // still inside the leading gap
                } else {
                    System.out.print("*");                    // inside the star region
                }
            }
            System.out.println();                          // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hourglassPattern(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hourglassPattern(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top edge to bottom edge
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest tip
        int gap = m - 1;
        int stars = 2 * (n - m) + 1;
        for (int j = 0; j < gap + stars; j++) {       // check every column this row actually uses
            if (j < gap) {
                cout << " ";                              // still inside the leading gap
            } else {
                cout << "*";                              // inside the star region
            }
        }
        cout << "\n";                                 // move to the next line after the row
    }
}

int main() {
    hourglassPattern(4);
    return 0;
}
```

### Why the code is written this way

- m is computed once per row exactly as with the diamond, but here it drives a gap that grows toward the middle instead of shrinking.
- gap and stars are derived from m using formulas with the growth direction swapped from the diamond, m minus 1 and 2 times n minus m, plus 1, instead of n minus m and 2m minus 1.
- The inner loop still checks each column one at a time, printing a single character per iteration, which is exactly the inefficiency the optimized version removes.

---

## 7. Analyze the Brute Force

This is correct, since every row correctly measures its distance from the nearer edge, and every column within that row is checked individually against the resulting gap.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since the total stars across the full hourglass is proportional to n squared, and every position is checked one at a time.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** once the gap and star count for a row are known, checking every column individually adds nothing, both regions can be built directly in a single operation each, exactly as with the plain centered pyramid solved earlier.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: once m, and therefore the gap and star count, are already known for a row, printing them one character at a time repeats a decision a single direct construction could make in one step.  
>   
> What stays the same as the diamond: the distance measurement, m equal to min of r and 2n minus r, and the overall direct-construction technique both transfer unchanged.  
>   
> What is different here: the roles of the gap and the star region are swapped, the gap now grows toward the middle, m minus 1, and the star count now shrinks toward the middle, 2 times n minus m, plus 1.  
>   
> Can the same direct-construction technique be reused unchanged: yes, a repeat operation still builds the gap in one step and another builds the star region, regardless of which one is growing and which is shrinking.  
>   
> The core idea: compute m once per row, then build the gap and the star region directly using the swapped formulas, exactly as with the diamond.

For each row, compute its distance from the nearer edge once, then build the leading gap and the star region directly, using one operation each, and concatenate them into a single row string. This removes all per cell branching, needing only one print call per row.

---

## 9. Optimized Solution

For each row, compute its distance from the nearer edge once, then build the gap and the shrinking star region directly and print the whole row with a single call.

### Dry run for n = 4

| Row r | Distance m | Built directly as | Why |
|---|---|---|---|
| 1 | 1 | "*******" | m minus 1 is 0 spaces, and 2 times 4 minus 1, plus 1, which is 7, stars, the widest row. |
| 2 | 2 | " *****" | One space of gap, and the star count shrinks to 5. |
| 3 | 3 | "  ***" | Two spaces of gap, and the star count shrinks to 3. |
| 4 | 4 | "   *" | The middle row, the pinch point, three spaces of gap and exactly 1 star. |
| 5 | 3 | "  ***" | m is 3 again, measured from the bottom edge, matching row 3 as the shape widens back out. |
| 6 | 2 | " *****" | Continuing to widen toward the bottom edge. |
| 7 | 1 | "*******" | The final row, matching row 1. |

![](../images/hourglass-pattern/1784646928449-731740044.png)

*Optimized flow: find the distance from the nearest edge, build the row directly*

**python**

```python
def hourglass_pattern(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top edge to bottom edge
        m = min(r, 2 * n - r)                     # this row's distance from the nearest tip
        row = " " * (m - 1) + "*" * (2 * (n - m) + 1)  # build the gap and star run directly
        print(row)                               # one print call per row instead of per character


if __name__ == "__main__":
    hourglass_pattern(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hourglassPattern(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top edge to bottom edge
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest tip
            String row = " ".repeat(m - 1) + "*".repeat(2 * (n - m) + 1);  // build directly
            System.out.println(row);                       // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hourglassPattern(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hourglassPattern(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top edge to bottom edge
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest tip
        string row = string(m - 1, ' ') + string(2 * (n - m) + 1, '*');  // build directly
        cout << row << "\n";                          // one print call per row instead of per character
    }
}

int main() {
    hourglassPattern(4);
    return 0;
}
```

### Why This Works

This works because m, exactly as with the diamond, correctly measures every row's distance from the nearer edge, and because the gap and star formulas here are simply the diamond's formulas with growth and shrinkage swapped, m minus 1 instead of n minus m, and 2 times n minus m, plus 1, instead of 2m minus 1; a direct repeat operation still constructs each region in one step, producing the correct pinch at the middle row where m equals n.

| Case | What Happens | Result |
|---|---|---|
| Row r's distance from the nearer edge, m, is computed as min of r and 2n minus r | The gap, m minus 1, and the star count, 2n minus 2m plus 1, are built directly from it | The row is correct immediately, growing narrower as m increases toward n |
| All 2n minus 1 rows are built this way | Each row's gap and star count are derived directly from its own m | The full hourglass appears correctly, pinched to a single star exactly at the middle row |

### Code walkthrough

- m is computed once per row as the minimum of r and 2n minus r, exactly the same distance measurement already used for the diamond.
- A direct repeat operation builds the m minus 1 space gap, and another builds the 2 times n minus m, plus 1, star region, the same construction technique as the diamond, just fed the swapped formulas.
- Concatenating those two pieces and printing once per row completes the entire hourglass, correctly narrowing to a single star exactly when m equals n.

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
| Build all 7 rows | "*******", " *****", "  ***", "   *", "  ***", " *****", "*******" | Each row is still built directly from its own m value, independent of the others. |
| Join with newlines | All 7 rows joined into one string | Joining every row in advance assembles the complete hourglass as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire hourglass, regardless of how many rows it has. |

![](../images/hourglass-pattern/1784646930010-428768059.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def hourglass_pattern(n):
    total_rows = 2 * n - 1
    rows = []
    for r in range(1, total_rows + 1):
        m = min(r, 2 * n - r)
        rows.append(" " * (m - 1) + "*" * (2 * (n - m) + 1))  # build every row directly
    print("\n".join(rows))                        # join every row and output the whole pattern at once


if __name__ == "__main__":
    hourglass_pattern(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hourglassPattern(int n) {
        int totalRows = 2 * n - 1;
        StringBuilder sb = new StringBuilder();
        for (int r = 1; r <= totalRows; r++) {
            int m = Math.min(r, 2 * n - r);
            sb.append(" ".repeat(m - 1)).append("*".repeat(2 * (n - m) + 1));  // build every row directly
            if (r < totalRows) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                          // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hourglassPattern(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hourglassPattern(int n) {
    int totalRows = 2 * n - 1;
    string full;
    for (int r = 1; r <= totalRows; r++) {
        int m = min(r, 2 * n - r);
        full += string(m - 1, ' ') + string(2 * (n - m) + 1, '*');  // build every row directly
        if (r < totalRows) {
            full += "\n";
        }
    }
    cout << full;                                     // output the whole pattern with a single call
}

int main() {
    hourglassPattern(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built directly from its own m value, exactly as in the optimized version, the only change is collecting each finished row instead of printing it immediately.
- Joining all 2n minus 1 rows with newline characters assembles the complete hourglass as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole shape, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check every column, space or star) | O(n squared) checks | O(1) extra | Rows top to bottom, row r must have m minus 1 spaces then 2n minus 2m plus 1 stars | Correct, but checks every column individually after already knowing the row's exact shape. |
| Optimized (measure distance, build gap and shrinking stars directly, print per row) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, row r must have m minus 1 spaces then 2n minus 2m plus 1 stars | Good default answer, reuses the diamond's distance measurement with the growth direction swapped. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, row r must have m minus 1 spaces then 2n minus 2m plus 1 stars | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

An hourglass is the diamond seen earlier turned inside out, instead of a growing gap moving toward the middle, the star count itself shrinks toward the middle while the gap grows, pinching down to a single star before widening back out symmetrically.

### Common Mistakes

- Reusing the diamond formula directly without swapping which quantity grows and which one shrinks toward the middle row.
- Miscounting the pinch point, the middle row should always be exactly one star, never zero and never more than one.
- Forgetting the n = 0 edge case, where nothing at all should be printed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output. |
| n = 1 | The top and bottom chambers collapse into a single row, a single star. |

### Interview Tips

Recognizing that an hourglass is a diamond with the growth direction flipped, gap growing instead of shrinking toward the middle, is a fast way to derive its formula directly from one already solved, rather than working it out from scratch.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how is this related to the diamond"**, think: it is the same distance measurement, m equal to min of r and 2n minus r, with growth and shrinkage swapped between the gap and the star region.  
> If the interviewer says **"where is the narrowest point"**, think: exactly at the middle row, where m equals n, producing a gap of n minus 1 and exactly 1 star.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join with newlines, print once.

### Interview Follow-up Questions

- Why does swapping which quantity grows and which shrinks turn a diamond directly into an hourglass?
- Can you print a hollow hourglass, where each half shows only its outer edge instead of being solid?
- How would you derive the total star count across the whole hourglass in closed form, in terms of n?
- How would the formulas change if the pinch point needed to be 3 stars wide instead of exactly 1?
- How would you combine a diamond and an hourglass of the same size to explore how their star counts compare row by row?

### Pattern Connections

- The solid diamond, whose distance measurement is reused here unchanged, with the growth and shrinkage of the gap and star region swapped.
- The full pyramid and inverted full pyramid, whose growing and shrinking odd star count formulas each appear here, split across the top and bottom halves.
- The butterfly pattern, which also splits a row into a star region and a gap, but keeps the total row width fixed, unlike this shape's continuously changing width.
- Any pair of shapes related by swapping which quantity grows and which shrinks, a common way new pattern variants are derived from ones already solved.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: per cell checks in the brute force version, one formula built row per print call in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** pattern printing that reuses the diamond's distance-from-nearest-edge measurement, but with the growth direction inverted, the star region shrinks toward the middle while the gap grows, instead of the other way around.
- **Core Idea:** compute m, a row's distance from the nearer edge, exactly as with the diamond, then build a gap of m minus 1 spaces and a star region of 2n minus 2m plus 1 stars, the diamond's formulas with growth and shrinkage swapped.
- **Time:** O(n squared) checks for the brute force, O(n) output calls for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** a new shape can sometimes be derived entirely by swapping which quantity grows and which one shrinks in a formula already solved.
- **Interview Difficulty:** easy to produce the correct shape with enough care; deriving it directly from the diamond by naming the swap explicitly is what shows real pattern recognition.
- **One line memory trick:** same m as the diamond, but gap equals m minus 1 and stars equal 2n minus 2m plus 1, growth and shrinkage swapped.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print a solid hourglass made of stars (*) and spaces.

The hourglass has 2*n - 1 rows. Number the rows r = 1, 2, ..., 2*n - 1 from top to bottom and let m = min(r, 2*n - r) be the row's distance from the nearer of the top and bottom edges (m is 1 on the first and the last row and n on the middle row). Row r consists of:
- m - 1 leading spaces, followed by
- 2*(n - m) + 1 stars.

So the first row has 2*n - 1 stars, each following row loses one star on each side until the middle row is a single star, and then the rows grow back in the same way. Every row is centered, and nothing is printed after the last star of a row, so no row has trailing spaces.

If n is 0 nothing is printed.

Input format: a single integer n.

Output format: print the 2*n - 1 rows of the hourglass from top to bottom, one row per line.

## Examples

**Example 1**

```
Input:  n = 4
Output: *******
 *****
  ***
   *
  ***
 *****
*******
```

Rows 1 to 4 have 0, 1, 2 and 3 leading spaces and 7, 5, 3 and 1 stars. Rows 5 to 7 repeat rows 3, 2 and 1.
**Example 2**

```
Input:  n = 1
Output: *
```

There is a single row with m = 1, which is 1 star.
**Example 3**

```
Input:  n = 2
Output: ***
 *
***
```

Row 1 is 3 stars, row 2 is one space and 1 star, and row 3 is 3 stars again.

## Constraints

- `0 <= n <= 50`

## Hints

<details><summary>Hint 1</summary>

This reuses the same distance-from-nearer-edge measurement m as a diamond, but the growth direction is reversed.

</details>

<details><summary>Hint 2</summary>

Here, the star region shrinks toward the middle while the leading gap grows, the opposite of how a diamond behaves.

</details>

<details><summary>Hint 3</summary>

Row r has (m - 1) leading spaces and (2*(n - m) + 1) stars; check that this gives a full-width solid row exactly at the top and bottom, and a single star exactly in the middle.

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
    // Print an hourglass of (2*n - 1) rows. Row r has (m - 1) leading spaces
    // followed by (2*(n - m) + 1) stars, where m is that row's distance from
    // the nearer of the top or bottom edge.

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
        // Print an hourglass of (2*n - 1) rows. Row r has (m - 1) leading spaces
        // followed by (2*(n - m) + 1) stars, where m is that row's distance from
        // the nearer of the top or bottom edge.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print an hourglass of (2*n - 1) rows. Row r has (m - 1) leading spaces
    # followed by (2*(n - m) + 1) stars, where m is that row's distance from
    # the nearer of the top or bottom edge.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print an hourglass of (2*n - 1) rows. Row r has (m - 1) leading spaces
// followed by (2*(n - m) + 1) stars, where m is that row's distance from
// the nearer of the top or bottom edge.

```

## Sample test cases

**Test 1**

Input:

```
4
```

Expected output:

```
*******
 *****
  ***
   *
  ***
 *****
*******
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
***
 *
***
```

