# Diamond Star Pattern

Difficulty: **Beginner** · Level 2 · 9 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: per-cell space-or-star checks versus measuring each row by its distance from the nearest tip and building it directly, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/diamond-star-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/diamond-star-pattern

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print a solid diamond made of stars with 2n minus 1 rows, widening from a single star at the top down to a widest row of 2n minus 1 stars in the middle, then narrowing back down to a single star at the bottom.

![](../images/diamond-star-pattern/1784791856019-465371908.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a solid diamond, 2n minus 1 rows, where row r is n minus m spaces followed by 2m minus 1 stars, and m is that row's distance from the nearer of the two tips, top or bottom. |
| Input | n, a non-negative integer. |
| Output | Printed text: 2n minus 1 rows, each centered and widening then narrowing symmetrically; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and row r must contain exactly n minus m spaces followed by 2m minus 1 stars, where m is min of r and 2n minus r, this ordering and length is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern printing where a shape symmetric about its middle row is measured by distance from the nearer tip, reusing a single formula for both the widening and narrowing halves instead of writing two separate loops. |
| Difficulty | Beginner |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing that a diamond is two centered pyramids sharing their widest row, and that measuring distance from the nearer tip lets one single formula, reused from the full pyramid, describe the entire shape. |

---

## 3. Understand the Problem

Given a positive integer **n**, print a solid diamond made of stars with 2n minus 1 rows, widening from a single star at the top down to a widest row of 2n minus 1 stars in the middle, then narrowing back down to a single star at the bottom.

> **Analogy: A Pyramid Stacked on Its Own Reflection**
> 
> A diamond is simply the centered pyramid seen earlier, stacked directly on top of its own upside down reflection, with the widest row shared between the two halves. Distance from either the very top tip or the very bottom tip determines exactly how wide that row needs to be.

![](../images/diamond-star-pattern/1784646633240-438586372.png)

*Each row widens toward the middle, then narrows again toward the bottom tip*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | * | Distance from the nearest tip, m, is 1, since row 1 is 1 step from the top tip, giving 2m minus 1 equal to 1 star. |
| Row 2 | *** | m is 2, one step further from the top tip, giving 3 stars. |
| Row 3 | ***** | m is 3, still widening toward the middle. |
| Row 4 | ******* | m is 4, the widest row, exactly midway between both tips. |
| Row 5 | ***** | m is 3 again, now measured from the bottom tip instead of the top, since row 5 is 3 steps from row 7. |
| Row 6 | *** | m is 2, narrowing toward the bottom tip. |
| Row 7 | * | m is 1, the final row, a single step from the bottom tip. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

With n = 1, both tips collapse into the same single row, a single star.

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

The most tempting first approach is to write one loop for the widening top half and a second loop for the narrowing bottom half. It is worth pausing to ask whether both halves can actually share a single formula.

> 💡 **How Should We Think?**
> 
> Observation 1: A diamond is symmetric about its middle row, so the top half and the bottom half are mirror images of each other, both governed by the exact same odd, growing-then-shrinking star count.  
>   
> Observation 2: Rather than tracking which half a row belongs to, each row can instead be measured by a single number, its distance from whichever tip, top or bottom, happens to be nearer.  
>   
> Observation 3: Testing this against a small example, n equal to 4, confirms it: row 3 and row 5 are both distance 3 from their nearer tip and produce the exact same star count, even though one is in the top half and the other is in the bottom half.  
>   
> Observation 4: Once that single distance value is known for row r, the exact same gap-and-odd-star-count formula already derived for the full pyramid applies directly, with no separate logic needed for which half the row is in.

That reframing, measuring distance from the nearer tip instead of tracking which half a row is in, is what collapses two separate loops into one shared formula.

---

## 6. Brute Force Solution

For every row, first work out how far that row is from the nearer of the two tips, then use two nested loops, printing a single space or star one character at a time based on the leading gap for that row.

### Step by step algorithm

- Loop over every row r, from 1 to 2n minus 1.
- Compute m, the distance of this row from whichever tip is closer, top or bottom.
- Compute the gap, n minus m, and the star count, 2m minus 1.
- Check every column, printing a space while still in the gap, and a star afterward.
- After finishing a row, move to the next line.

![](../images/diamond-star-pattern/1784646635285-464431882.png)

*Brute force flow: find the distance from the nearest tip, then print space or star per column*

**python**

```python
def diamond_pattern(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top tip to bottom tip
        m = min(r, 2 * n - r)                     # this row's distance from the nearest tip
        gap = n - m
        stars = 2 * m - 1
        for j in range(gap + stars):               # check every column this row actually uses
            if j < gap:
                print(" ", end="")                    # still inside the leading gap
            else:
                print("*", end="")                    # inside the star region
        print()                                    # move to the next line after the row


if __name__ == "__main__":
    diamond_pattern(4)
```

**java**

```java
import java.util.*;

public class Main {
    void diamondPattern(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest tip
            int gap = n - m;
            int stars = 2 * m - 1;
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
        solution.diamondPattern(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void diamondPattern(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest tip
        int gap = n - m;
        int stars = 2 * m - 1;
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
    diamondPattern(4);
    return 0;
}
```

### Why the code is written this way

- m is computed once per row as the minimum of r and 2n minus r, capturing in a single number whether this row is still widening toward the middle or already narrowing toward the bottom tip.
- gap and stars are derived from m using the exact same formulas as the plain full pyramid, n minus m and 2m minus 1, so the shape of each individual row still needs no special casing for which half it belongs to.
- The inner loop still checks each column one at a time, printing a single character per iteration, which is exactly the inefficiency the optimized version removes.

---

## 7. Analyze the Brute Force

This is correct, since every row correctly measures its distance from the nearer tip, and every column within that row is checked individually against the resulting gap.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since the total stars across the full diamond is proportional to n squared, and every position is checked one at a time.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** once the gap and star count for a row are known, checking every column individually adds nothing, both regions can be built directly in a single operation each, exactly as with the plain centered pyramid earlier.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: once m is already known for a row, printing its gap and star region one character at a time repeats a decision that a single direct construction could make in one step.  
>   
> What stays the same as the full pyramid: the underlying formula, n minus m spaces and 2m minus 1 stars, is identical, only the meaning of the row number has changed from i to a distance-from-nearest-tip value m.  
>   
> What is genuinely new here: a single formula now covers both the widening top half and the narrowing bottom half, because m already folds both directions into one number.  
>   
> Can the same direct-construction technique be reused unchanged: yes, exactly as with the full pyramid, a repeat operation builds the gap and another builds the star region, regardless of which half the row is measured from.  
>   
> The core idea: compute m once per row, then build the gap and star region directly from it, exactly as with a plain full pyramid.

For each row, compute its distance from the nearer tip once, then build the leading gap and the star region directly, using one operation each, and concatenate them into a single row string. This removes all per cell branching, needing only one print call per row.

---

## 9. Optimized Solution

For each row, compute its distance from the nearer tip once, then build the gap and the star region directly and print the whole row with a single call.

### Dry run for n = 4

| Row r | Distance m | Built directly as | Why |
|---|---|---|---|
| 1 | 1 | "   *" | Row 1 is a single step from the top tip. |
| 2 | 2 | "  ***" | Two steps from the top tip, still widening. |
| 3 | 3 | " *****" | Three steps from the top tip. |
| 4 | 4 | "*******" | The widest row, exactly midway between both tips. |
| 5 | 3 | " *****" | Now three steps from the bottom tip instead, producing the same width as row 3. |
| 6 | 2 | "  ***" | Two steps from the bottom tip, narrowing. |
| 7 | 1 | "   *" | The final row, one step from the bottom tip. |

![](../images/diamond-star-pattern/1784646636901-690830793.png)

*Optimized flow: find the distance from the nearest tip, build the row directly*

**python**

```python
def diamond_pattern(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top tip to bottom tip
        m = min(r, 2 * n - r)                     # this row's distance from the nearest tip
        row = " " * (n - m) + "*" * (2 * m - 1)     # build spaces and stars directly, no per cell checks
        print(row)                               # one print call per row instead of per character


if __name__ == "__main__":
    diamond_pattern(4)
```

**java**

```java
import java.util.*;

public class Main {
    void diamondPattern(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest tip
            String row = " ".repeat(n - m) + "*".repeat(2 * m - 1);  // build directly, no per cell checks
            System.out.println(row);                       // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.diamondPattern(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void diamondPattern(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest tip
        string row = string(n - m, ' ') + string(2 * m - 1, '*');  // build directly, no per cell checks
        cout << row << "\n";                          // one print call per row instead of per character
    }
}

int main() {
    diamondPattern(4);
    return 0;
}
```

### Why This Works

This works because m, the minimum of r and 2n minus r, correctly measures every row's distance from whichever tip is nearer, so the same n minus m spaces and 2m minus 1 stars formula from the full pyramid applies uniformly across the entire diamond; a direct repeat operation still constructs each region in one step, with no dependence on tracking which half a row belongs to. As r increases from 1 to n, m grows from 1 to n; as r continues past n up to 2n minus 1, m shrinks back down from n minus 1 to 1, producing the correct widen-then-narrow shape automatically.

| Case | What Happens | Result |
|---|---|---|
| Row r's distance from the nearer tip, m, is computed as min of r and 2n minus r | The exact same gap and star count formula from the full pyramid is applied using m | Both the widening and narrowing halves are handled correctly by one shared formula |
| All 2n minus 1 rows are built this way | Each row's gap and star count are derived directly from its own m | The full diamond appears correctly, with only 2n minus 1 output calls instead of a much larger number of individual character checks |

### Code walkthrough

- m is computed once per row as the minimum of r and 2n minus r, the single value that captures both which half the row is in and how far it is from that half's tip.
- A direct repeat operation builds the n minus m space gap, and another builds the 2m minus 1 star region, exactly the same construction technique already used for the plain full pyramid.
- Concatenating those two pieces and printing once per row completes the entire diamond without ever writing separate logic for the top half versus the bottom half.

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
| Build all 7 rows | "   *", "  ***", " *****", "*******", " *****", "  ***", "   *" | Each row is still built directly from its own distance-from-nearest-tip value m, independent of the others. |
| Join with newlines | All 7 rows joined into one string | Joining every row in advance assembles the complete diamond as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire diamond, regardless of how many rows it has. |

![](../images/diamond-star-pattern/1784646638451-121139389.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def diamond_pattern(n):
    total_rows = 2 * n - 1
    rows = []
    for r in range(1, total_rows + 1):
        m = min(r, 2 * n - r)
        rows.append(" " * (n - m) + "*" * (2 * m - 1))  # build every row directly, one operation each
    print("\n".join(rows))                        # join every row and output the whole pattern at once


if __name__ == "__main__":
    diamond_pattern(4)
```

**java**

```java
import java.util.*;

public class Main {
    void diamondPattern(int n) {
        int totalRows = 2 * n - 1;
        StringBuilder sb = new StringBuilder();
        for (int r = 1; r <= totalRows; r++) {
            int m = Math.min(r, 2 * n - r);
            sb.append(" ".repeat(n - m)).append("*".repeat(2 * m - 1));  // build every row directly
            if (r < totalRows) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                          // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.diamondPattern(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void diamondPattern(int n) {
    int totalRows = 2 * n - 1;
    string full;
    for (int r = 1; r <= totalRows; r++) {
        int m = min(r, 2 * n - r);
        full += string(n - m, ' ') + string(2 * m - 1, '*');  // build every row directly
        if (r < totalRows) {
            full += "\n";
        }
    }
    cout << full;                                     // output the whole pattern with a single call
}

int main() {
    diamondPattern(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built directly from its own m value, exactly as in the optimized version, the only change is collecting each finished row instead of printing it immediately.
- Joining all 2n minus 1 rows with newline characters assembles the complete diamond as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole diamond, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check every column, space or star) | O(n squared) checks | O(1) extra | Rows top to bottom, row r must have n minus m spaces then 2m minus 1 stars | Correct, but checks every column individually after already knowing the row's exact shape. |
| Optimized (measure distance from nearer tip, build directly, print per row) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, row r must have n minus m spaces then 2m minus 1 stars | Good default answer, reuses the full pyramid's formula for the entire diamond via a single distance measurement. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, row r must have n minus m spaces then 2m minus 1 stars | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

A diamond is simply two centered pyramids joined at their widest row, and measuring a row by its distance from the nearer tip lets the exact same gap and star count formula from a plain pyramid be reused for the entire shape, without treating the top and bottom halves as separate cases.

### Common Mistakes

- Printing the widest row twice, once for the bottom of the top half and again for the top of the bottom half, instead of sharing it once.
- Using the row index directly instead of its distance from the nearer tip, which breaks the narrowing bottom half.
- Forgetting the n = 0 edge case, where nothing at all should be printed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output. |
| n = 1 | The diamond collapses to a single row, a single star, since both tips are the same row. |

### Interview Tips

Framing a diamond as a distance from the nearest tip, rather than as two separate loops for a top half and a bottom half, is a cleaner mental model that avoids duplicating the row formula and the risk of getting the two halves slightly out of sync.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can this be one loop instead of two"**, think: measure each row's distance from the nearer tip, min of r and 2n minus r, and reuse a single formula.  
> If the interviewer says **"how is this related to the full pyramid"**, think: it is the same gap and odd star count formula, just fed a distance-from-nearest-tip value instead of the row index directly.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join with newlines, print once.

### Interview Follow-up Questions

- Why does measuring distance from the nearer tip avoid the need for two separate loops?
- How would you print a diamond built from the hollow pyramid instead of the solid full pyramid?
- Can you derive the total star count in the whole diamond in closed form, in terms of n?
- How would the distance formula change if the diamond needed an even, not odd, number of rows?
- How would you extend this same distance-from-nearest-tip idea to a diamond that is wider than it is tall?

### Pattern Connections

- The full pyramid, whose gap and odd star count formula is reused here unchanged, driven by a distance value instead of the row index.
- The inverted full pyramid, which is exactly the bottom half of this diamond on its own.
- The hollow diamond and butterfly patterns later in this division, which apply this same distance-from-nearest-tip idea to hollow and split shapes.
- Any symmetric shape where measuring distance from the nearer of two reference points collapses what looks like two cases into one shared formula.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: per cell checks in the brute force version, one formula built row per print call in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** pattern printing where a shape symmetric about its middle row is measured by distance from the nearer tip, reusing a single formula for both the widening and narrowing halves instead of writing two separate loops.
- **Core Idea:** compute m, a row's distance from whichever tip is nearer, as min of r and 2n minus r, then reuse the full pyramid's n minus m spaces and 2m minus 1 stars formula directly, with no special casing for which half the row is in.
- **Time:** O(n squared) checks for the brute force, O(n) output calls for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** a shape that looks symmetric about a middle point can often be described by a single distance-based formula instead of two separate halves.
- **Interview Difficulty:** easy to produce the correct shape with two loops; collapsing both halves into one distance measurement is what shows real pattern recognition.
- **One line memory trick:** m equals min of r and 2n minus r, then reuse the full pyramid's formula on m.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print a solid diamond made of star characters (*).

The diamond has 2 * n - 1 rows, numbered i = 1 to 2 * n - 1 from top to bottom. For row i let m = min(i, 2 * n - i), which is how far the row is from the nearer tip counting the tip row as 1. Row i consists of n - m spaces followed by 2 * m - 1 stars.

So the rows grow from 1 star at the top tip to 2 * n - 1 stars in the middle row (row n, with no leading spaces), and then shrink back to 1 star at the bottom tip. The pattern is symmetric both left to right and top to bottom.

Rules:
- Do not print any spaces after the last star of a row.
- If n is 0 the diamond has no rows, so print nothing.

Input format: a single line with the integer n.

Output format: print the 2 * n - 1 rows of the diamond, one per line, each with its leading spaces and stars as described.

## Examples

**Example 1**

```
Input:  n = 4
Output:    *
  ***
 *****
*******
 *****
  ***
   *
```

There are 2 * 4 - 1 = 7 rows. Row 1 has m = 1, so 3 spaces and 1 star. Row 4 is the middle with m = 4, so 0 spaces and 7 stars. Rows 5 to 7 mirror rows 3 to 1.
**Example 2**

```
Input:  n = 2
Output:  *
***
 *
```

There are 3 rows: 1 space and 1 star, then 3 stars, then 1 space and 1 star.
**Example 3**

```
Input:  n = 1
Output: *
```

A diamond of size 1 is a single row with one star.

## Constraints

- `0 <= n <= 50`

## Hints

<details><summary>Hint 1</summary>

A diamond is symmetric about its middle row, so the same formula should describe both the widening top half and the narrowing bottom half.

</details>

<details><summary>Hint 2</summary>

Instead of tracking 'am I above or below the middle', measure each row's distance from whichever tip (top or bottom) is nearer.

</details>

<details><summary>Hint 3</summary>

That single distance value m determines both the leading spaces (n - m) and the star count (2*m - 1) for every row, top half or bottom half alike.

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
    // Print a solid diamond of (2*n - 1) rows. Row r is (n - m) leading spaces
    // followed by (2*m - 1) stars, where m is that row's distance from the
    // nearer of the two tips (top or bottom).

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
        // Print a solid diamond of (2*n - 1) rows. Row r is (n - m) leading spaces
        // followed by (2*m - 1) stars, where m is that row's distance from the
        // nearer of the two tips (top or bottom).
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print a solid diamond of (2*n - 1) rows. Row r is (n - m) leading spaces
    # followed by (2*m - 1) stars, where m is that row's distance from the
    # nearer of the two tips (top or bottom).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print a solid diamond of (2*n - 1) rows. Row r is (n - m) leading spaces
// followed by (2*m - 1) stars, where m is that row's distance from the
// nearer of the two tips (top or bottom).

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
  ***
 *****
*******
 *****
  ***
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
***
 *
```

