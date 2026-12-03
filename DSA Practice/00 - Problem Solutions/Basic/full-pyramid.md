# Full Pyramid

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: per-cell space-or-star checks versus building the gap and odd-count star regions directly, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/full-pyramid  
Code editor: https://algorithmxlr8.io/solve-dsa/full-pyramid

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print a centered pyramid of stars with n rows, where row i contains n minus i leading spaces followed by 2 times i minus 1 stars, so every row is centered above the one below it and the whole shape widens symmetrically toward the base.

![](../images/full-pyramid/1784756119151-761455493.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a centered pyramid of stars, n rows, row i containing n minus i leading spaces followed by 2i minus 1 stars, starting from a single centered star and widening symmetrically toward the base. |
| Input | n, a non-negative integer. |
| Output | Printed text: n rows, row i containing n minus i spaces then 2i minus 1 stars; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and row i must contain exactly n minus i spaces followed by 2i minus 1 stars, this ordering and length is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern printing that combines a shrinking gap with an odd, symmetrically growing star region, the shape that makes each row visually centered above the next. |
| Difficulty | Beginner |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing why the star count must be odd, 2i minus 1 rather than i or 2i, for centering to work, and reusing the same known-length direct-construction and output-batching techniques from every other pattern in this division. |

---

## 3. Understand the Problem

Given a positive integer **n**, print a centered pyramid of stars with n rows, where **row i contains n minus i leading spaces followed by 2 times i minus 1 stars**, so every row is centered above the one below it and the whole shape widens symmetrically toward the base.

> **Analogy: A Real Pyramid Viewed from the Front**
> 
> Picture an actual stone pyramid seen from directly in front. The very top is a single block, and every layer below it is centered under the one above, extending equally to the left and right. The odd, growing star counts, 1, 3, 5, 7, and so on, are exactly what keeps every row perfectly centered over the row above it.

![](../images/full-pyramid/1784646245279-38776032.png)

*Row i is n minus i spaces followed by 2i minus 1 stars, centered*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | * | Row 1 has n minus i, which is 3, leading spaces and 2i minus 1, which is 1, star, a single centered star at the very top. |
| Row 2 | *** | One fewer leading space and two more stars than the row above, since the star count always grows by 2 to stay odd. |
| Row 3 | ***** | Continuing the same pattern, one fewer space, two more stars, keeping the row centered under the base. |
| Row 4 | ******* | The final, widest row, no leading spaces at all and 2 times 4 minus 1, which is 7, stars. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

Before writing any code, it is worth pausing on exactly why the star count follows the odd sequence 1, 3, 5, 7, rather than a simpler sequence like 1, 2, 3, 4.

> 💡 **How Should We Think?**
> 
> Observation 1: For row i to look centered, it needs to extend the same distance to the left and to the right of some single middle column, and a row with an odd number of stars is the only shape that has one true middle position with equal stars on both sides.  
>   
> Observation 2: Testing this against a tiny example confirms it: with 1 star there is trivially a center; growing to 3 stars adds exactly one star on each side of that center, keeping it centered; growing to 5 stars adds one more on each side again. Each step adds 2 stars, one per side, which is exactly why the formula is 2i minus 1 and not i or 2i.  
>   
> Observation 3: The leading gap formula, n minus i, is the same shrinking gap already used in the left half pyramid, since it exists purely to push the star region toward the horizontal center as the pattern gets wider.  
>   
> Observation 4: Once both formulas are known for row i, the shrinking gap and the odd, growing star count, the same direct-construction technique used everywhere else in this division still applies without any changes.

That reasoning is what turns "why is it 2i minus 1" from a memorized formula into something derivable from the centering requirement itself.

---

## 6. Brute Force Solution

Use an outer loop for each row i, and an inner loop that checks every column this row actually uses, deciding for each one individually whether it still falls inside the leading gap or has reached the star region.

### Step by step algorithm

- Loop over each row i from 1 to n.
- Compute the gap size for this row, n minus i.
- Check every column from 0 up to n plus i minus 2.
- If the column is still within the gap, print a space, otherwise print a star.
- After finishing a row, move to the next line.

![](../images/full-pyramid/1784646251334-302482278.png)

*Brute force flow: check every column position and decide space or star*

**python**

```python
def full_pyramid(n):
    for i in range(1, n + 1):                  # row i needs n - i spaces then 2i - 1 stars
        gap = n - i
        for j in range(n + i - 1):               # check every column this row actually uses
            if j < gap:
                print(" ", end="")                  # still inside the leading gap
            else:
                print("*", end="")                  # inside the star region
        print()                                  # move to the next line after the row


if __name__ == "__main__":
    full_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void fullPyramid(int n) {
        for (int i = 1; i <= n; i++) {                // row i needs n - i spaces then 2i - 1 stars
            int gap = n - i;
            for (int j = 0; j < n + i - 1; j++) {       // check every column this row actually uses
                if (j < gap) {
                    System.out.print(" ");                 // still inside the leading gap
                } else {
                    System.out.print("*");                 // inside the star region
                }
            }
            System.out.println();                      // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.fullPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void fullPyramid(int n) {
    for (int i = 1; i <= n; i++) {                // row i needs n - i spaces then 2i - 1 stars
        int gap = n - i;
        for (int j = 0; j < n + i - 1; j++) {       // check every column this row actually uses
            if (j < gap) {
                cout << " ";                           // still inside the leading gap
            } else {
                cout << "*";                           // inside the star region
            }
        }
        cout << "\n";                              // move to the next line after the row
    }
}

int main() {
    fullPyramid(4);
    return 0;
}
```

### Why the code is written this way

- gap is computed once per row, using n minus i, before the inner loop begins, so the boundary between the space region and the star region is fixed once rather than re-derived on every column.
- The inner loop's bound, n plus i minus 1, is exactly the total width this row uses, the gap plus the odd star count combined, so every column that matters gets checked exactly once.
- The comparison j less than gap decides space or star for a single column at a time, even though this same boundary never moves within the row, which is exactly the inefficiency the optimized version removes.

---

## 7. Analyze the Brute Force

This is correct, since every column position in every row is individually checked and assigned the right character, keeping each row centered above the next.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since the total stars across all rows is 1 plus 3 plus up to 2n minus 1, proportional to n squared, and every position is checked individually.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** checking every column position one at a time wastes a per cell decision that never changes within a row, since both the gap size and the star count for row i are already known before the row even starts. Both regions can instead be built directly in one operation each, with no per cell checking at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: the same gap-versus-star boundary, fixed at column n minus i for the entire row, gets re-checked on every one of that row's columns instead of being used once.  
>   
> What stays the same as other patterns in this division: the underlying insight, both region lengths, the gap and the stars, are known before the row starts, so both can be built directly.  
>   
> What is different here compared to a plain, non centered pyramid: the star count must follow the odd sequence 2i minus 1, not the plain count i, in order to keep every row centered.  
>   
> Can the same direct-construction technique be reused unchanged: yes, a repeat operation still builds each region in one step regardless of which formula, plain or odd, computed its length.  
>   
> The core idea: build the shrinking gap directly at length n minus i, build the odd, growing star region directly at length 2i minus 1, concatenate them, then print the row once.

For each row i, build the leading gap and the star region directly, using one operation for the n minus i spaces and another for the 2i minus 1 stars, then concatenate them into a single row string. This removes all per cell branching, needing only one print call per row.

---

## 9. Optimized Solution

For each row i, build the leading gap and the odd star region directly, one operation each, then concatenate them into a single row string and print it once.

### Dry run for n = 4

| Row i | Spaces | Stars | Built directly as | Why |
|---|---|---|---|---|
| 1 | 3 | 1 | "   *" | n minus i is 3 spaces and 2i minus 1 is 1 star, a single centered star at the top. |
| 2 | 2 | 3 | "  ***" | One fewer space and two more stars, since the odd star count always grows by 2. |
| 3 | 1 | 5 | " *****" | Continuing the same shrinking gap and odd, growing star count. |
| 4 | 0 | 7 | "*******" | The final, widest row, no gap and 7 stars, since 2 times 4 minus 1 is 7. |

![](../images/full-pyramid/1784646254409-830390997.png)

*Optimized flow: build the spaces and stars directly, one print call per row*

**python**

```python
def full_pyramid(n):
    for i in range(1, n + 1):                  # row i needs n - i spaces then 2i - 1 stars
        row = " " * (n - i) + "*" * (2 * i - 1)    # build spaces and stars directly, no per cell checks
        print(row)                               # one print call per row instead of per character


if __name__ == "__main__":
    full_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void fullPyramid(int n) {
        for (int i = 1; i <= n; i++) {                // row i needs n - i spaces then 2i - 1 stars
            String row = " ".repeat(n - i) + "*".repeat(2 * i - 1);  // build directly, no per cell checks
            System.out.println(row);                    // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.fullPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void fullPyramid(int n) {
    for (int i = 1; i <= n; i++) {                // row i needs n - i spaces then 2i - 1 stars
        string row = string(n - i, ' ') + string(2 * i - 1, '*');  // build directly, no per cell checks
        cout << row << "\n";                       // one print call per row instead of per character
    }
}

int main() {
    fullPyramid(4);
    return 0;
}
```

### Why This Works

This works because both of row i's region lengths, n minus i for the gap and 2i minus 1 for the stars, are fully known ahead of time; a direct repeat operation still constructs each region in one step, with no dependence on any other row. As i increases from 1 to n, the gap n minus i shrinks from n minus 1 down to 0, while the odd star count 2i minus 1 grows from 1 up to 2n minus 1, and concatenating the two produces exactly the right, centered row every time.

| Case | What Happens | Result |
|---|---|---|
| Row i's two lengths, the shrinking gap n minus i and the odd, growing stars 2i minus 1, are both known before the row is built | Two direct repeat operations construct each region in one step, then concatenation joins them | The row is correct and centered immediately, with no incremental character-by-character construction |
| All n rows are built this way, i increasing from 1 to n | Each row has one fewer space and two more stars than the row before it | The full centered pyramid appears correctly, with only n output calls instead of roughly n squared over 2 |

### Code walkthrough

- The gap length is computed as n minus i and the star length as 2 times i minus 1, directly inside the outer loop, so both formulas are evaluated once per row rather than once per column.
- Two direct repeat operations construct the gap and the odd star region separately, exactly the same construction technique used everywhere else in this division, then concatenation joins them into the finished row.
- Each row is printed immediately after being built, one output call per row, with both the shrinking gap and the odd growing star count handled entirely by their formulas, not by any special casing in the loop itself.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) total characters produced, the same as the brute force, but with no per cell branching and only O(n) print calls instead of O(n squared) checks.  
> **Space:** O(n), for the single row string being built and printed at a time.

---

## 10. Further Optimization: A Single Output Call

Every row is already being built directly in one operation, so instead of printing each one separately, all n rows can be built first, joined together with newline characters, and the entire pattern can be produced with a **single** output call.

### Dry run for n = 4

| Step | Result | Why |
|---|---|---|
| Build all 4 rows | "   *", "  ***", " *****", "*******" | Each row is still built directly from its own shrinking gap and odd star lengths, independent of the others. |
| Join with newlines | "   *\n  ***\n *****\n*******" | Joining every row in advance assembles the complete centered pattern as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire centered pyramid, regardless of how many rows it has. |

![](../images/full-pyramid/1784646256628-639938143.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def full_pyramid(n):
    rows = [" " * (n - i) + "*" * (2 * i - 1) for i in range(1, n + 1)]  # build every row directly
    print("\n".join(rows))                        # join every row and output the whole pattern at once


if __name__ == "__main__":
    full_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void fullPyramid(int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= n; i++) {
            sb.append(" ".repeat(n - i)).append("*".repeat(2 * i - 1));  // build every row directly
            if (i < n) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                        // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.fullPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void fullPyramid(int n) {
    string full;
    for (int i = 1; i <= n; i++) {
        full += string(n - i, ' ') + string(2 * i - 1, '*');  // build every row directly
        if (i < n) {
            full += "\n";
        }
    }
    cout << full;                                   // output the whole pattern with a single call
}

int main() {
    fullPyramid(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built directly from its own shrinking gap, n minus i, and odd, growing star count, 2i minus 1, exactly as in the optimized version, the only change is deferring output until every row exists.
- Joining all n rows with newline characters assembles the complete centered pattern as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole pyramid, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check every column, space or star) | O(n squared) checks | O(1) extra | Rows top to bottom, row i must have n minus i spaces then 2i minus 1 stars | Correct, but re-checks a boundary that never moves within a row, once per column. |
| Optimized (build gap and odd stars directly, print n times) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, row i must have n minus i spaces then 2i minus 1 stars | Good default answer, uses both region lengths directly with no per cell checks. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, row i must have n minus i spaces then 2i minus 1 stars | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

A centered pyramid is really just two formulas combined, a shrinking gap and a growing, always odd, star count. Odd numbers are what let each row stay perfectly centered under the one above, since an odd count always has one middle position with equal room on both sides.

### Common Mistakes

- Using an even star count formula like 2i instead of 2i minus 1, which breaks the centering entirely.
- Mixing up the gap formula with the one used for a plain, non centered pyramid.
- Forgetting the n = 0 edge case, where nothing at all should be printed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output, since there are no rows to build. |
| n = 1 | The smallest non-empty pyramid, a single centered star, since n minus i is 0 and 2i minus 1 is 1 when both n and i are 1. |

### Interview Tips

Deriving the odd star count formula, 2i minus 1, by simply testing it against a small example like n = 3 before writing any code is a fast way to avoid an off by one mistake that is very easy to make with centered patterns.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"why must the star count be odd"**, think: an odd count is the only one with a true middle position and equal stars on both sides of it.  
> If the interviewer says **"can you avoid checking every column"**, think: build the shrinking gap and the odd star region directly, using their known lengths.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join with newlines, print once.

### Interview Follow-up Questions

- Why does centering a growing pattern always force the star count to follow an odd sequence?
- Can you derive the total number of stars across the whole pyramid in closed form, and how does it compare to n squared?
- How would you combine this pyramid with its upside down mirror to form a full diamond shape?
- What changes in the formulas if the pyramid needs to grow by 2 stars per row on each side instead of 1?
- How would you adapt this approach to print a centered pyramid using a different repeating character on each row?

### Pattern Connections

- The left half pyramid, whose shrinking gap formula, n minus i, reappears here unchanged.
- The right half pyramid, whose growing star count, i, becomes the odd, growing star count 2i minus 1 here, to achieve centering.
- The inverted full pyramid, which mirrors this shape top to bottom the same way the inverted half pyramids mirror their own counterparts.
- Diamond patterns, which stack a full pyramid and its inverted mirror to form a single centered shape.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: per cell checks in the brute force version, one formula built row per print call in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** pattern printing that combines a shrinking gap with an odd, symmetrically growing star region, the shape that makes each row visually centered above the next.
- **Core Idea:** row i always needs exactly n minus i spaces and 2i minus 1 stars, both lengths known before that row is built, so two direct repeat operations construct each region in one step, and joining every row allows a single output call.
- **Time:** O(n squared) checks for the brute force, O(n) output calls for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** centering a growing shape is not a new algorithm, it is the same known-length direct construction, fed an odd star count formula instead of a plain one.
- **Interview Difficulty:** easy to produce the correct shape by trial and error; explaining why the star count must be odd is what shows real understanding of centering.
- **One line memory trick:** shrinking gap n minus i, odd growing stars 2i minus 1, build both directly and concatenate.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print a full (centered) pyramid of stars with n rows.

Row i (counting from 1 at the top) consists of exactly n - i space characters followed by exactly 2 * i - 1 star characters (*). So the top row has a single star, every following row has two more stars than the row above it, and the last row has 2 * n - 1 stars and no leading spaces. Each row is centered above the bottom row.

Do not print any spaces after the last star of a row. Rows are separated by newline characters.

If n is 0 the pyramid is empty and nothing is printed.

Input format: a single integer n.

Output format: print n lines. Line i contains n - i spaces followed by 2 * i - 1 stars, with no trailing spaces. Print nothing when n is 0.

## Examples

**Example 1**

```
Input:  n = 4
Output:    *
  ***
 *****
*******
```

Row 1 has 3 spaces and 1 star, row 2 has 2 spaces and 3 stars, row 3 has 1 space and 5 stars, and row 4 has no spaces and 7 stars.
**Example 2**

```
Input:  n = 2
Output:  *
***
```

Row 1 has 1 space and 1 star. Row 2 has no spaces and 3 stars.
**Example 3**

```
Input:  n = 1
Output: *
```

A single row with no spaces and 1 star.

## Constraints

- `0 <= n <= 100`

## Hints

<details><summary>Hint 1</summary>

Each row's star count grows by 2 compared to the previous row, an odd number every time.

</details>

<details><summary>Hint 2</summary>

Row i has (2*i - 1) stars, and needs (n - i) leading spaces to keep the whole shape visually centered.

</details>

<details><summary>Hint 3</summary>

Handle n = 0 by printing nothing at all.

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
    // Print n rows, row i (1-indexed) containing (2*i - 1) stars, centered
    // with (n - i) leading spaces.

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
        // Print n rows, row i (1-indexed) containing (2*i - 1) stars, centered
        // with (n - i) leading spaces.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print n rows, row i (1-indexed) containing (2*i - 1) stars, centered
    # with (n - i) leading spaces.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print n rows, row i (1-indexed) containing (2*i - 1) stars, centered
// with (n - i) leading spaces.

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
```

