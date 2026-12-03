# Left Half Pyramid

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: per-cell space-or-star checks versus building the gap and star regions directly, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/left-half-pyramid  
Code editor: https://algorithmxlr8.io/solve-dsa/left-half-pyramid

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print a right aligned triangle of stars with n rows, where row i has n minus i leading spaces followed by i stars.

![](../images/left-half-pyramid/1784755483576-435197276.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a right aligned triangle of stars, n rows, row i containing n minus i leading spaces followed by exactly i stars. |
| Input | n, a non-negative integer. |
| Output | Printed text: n rows, each n characters wide; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Row i's exact space count, n minus i, and star count, i, are the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern printing with two distinct, known-size regions per row, a leading gap and a star region, built directly instead of decided cell by cell. |
| Difficulty | Beginner |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing the split point between regions is known in advance for every row, eliminating per-cell branching, and the same output-call-batching ladder used across star pattern problems. |

---

## 3. Understand the Problem

Given a positive integer **n**, print a right aligned triangle of stars with n rows, where **row i contains n minus i leading spaces followed by i stars**, so every row ends flush against the same right edge.

> **Analogy: A Triangle Leaning Against the Right Wall**
> 
> Picture the same growing rows of bricks as a plain pyramid, except this time every row is pushed all the way to the right, against a wall. The shorter rows need padding on the left to reach that wall, and as the rows get longer, less padding is needed, until the last row needs none at all.

![](../images/left-half-pyramid/1784643626456-115831975.png)

*Row i is n minus i spaces followed by exactly i stars*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | * | 3 leading spaces, n minus i, followed by 1 star, i. |
| Row 2 | ** | 2 leading spaces followed by 2 stars. |
| Row 3 | *** | 1 leading space followed by 3 stars. |
| Row 4 | **** | 0 leading spaces followed by 4 stars, flush against the right edge. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

Before writing any code, it helps to reason about what is actually being decided at each position.

> 💡 **How Should We Think?**
> 
> Observation 1: Unlike the plain left aligned pyramid, each row here has two distinct parts, a leading gap of spaces and a trailing region of stars.  
>   
> Observation 2: The size of both parts is fully determined by the row number before the row is even started, row i always needs exactly n minus i spaces and exactly i stars.  
>   
> Observation 3: Checking each of the n column positions individually to decide space or star repeats the same, already-known split point over and over, once per column, when that split point never actually changes within a row.  
>   
> Observation 4: Since both region sizes are known in advance, each region can be built directly in one operation and simply concatenated together, with no per cell decision needed at all.

That reasoning alone already replaces per-column checking with direct construction of two known-size regions.

---

## 6. Brute Force Solution

Use an outer loop for each row i, and an inner loop that checks every one of the n column positions, deciding for each one individually whether it still falls inside the leading gap or has reached the star region.

### Step by step algorithm

- Loop over each row i from 1 to n.
- Inside that, check every one of the n column positions.
- If the position is still within the first n minus i columns, print a space.
- Otherwise, print a star.
- After finishing a row, move to the next line.

![](../images/left-half-pyramid/1784643629175-831303997.png)

*Brute force flow: check every column position and decide space or star*

**python**

```python
def left_half_pyramid(n):
    for i in range(1, n + 1):                  # row i needs n - i spaces then i stars
        for j in range(n):                      # check every one of the n column positions
            if j < n - i:
                print(" ", end="")                 # still inside the leading gap
            else:
                print("*", end="")                 # inside the star region
        print()                                 # move to the next line after the row


if __name__ == "__main__":
    left_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void leftHalfPyramid(int n) {
        for (int i = 1; i <= n; i++) {                // row i needs n - i spaces then i stars
            for (int j = 0; j < n; j++) {              // check every one of the n column positions
                if (j < n - i) {
                    System.out.print(" ");                // still inside the leading gap
                } else {
                    System.out.print("*");                // inside the star region
                }
            }
            System.out.println();                     // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.leftHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void leftHalfPyramid(int n) {
    for (int i = 1; i <= n; i++) {                // row i needs n - i spaces then i stars
        for (int j = 0; j < n; j++) {              // check every one of the n column positions
            if (j < n - i) {
                cout << " ";                          // still inside the leading gap
            } else {
                cout << "*";                          // inside the star region
            }
        }
        cout << "\n";                             // move to the next line after the row
    }
}

int main() {
    leftHalfPyramid(4);
    return 0;
}
```

### Why the code is written this way

- The inner loop checks all n column positions individually, deliberately mirroring a naive character-by-character rendering where each position's identity, space or star, gets decided fresh every time.
- The comparison against the split point n minus i is recomputed on every single column check, even though that split point never changes across all n checks within the same row.
- Printing happens immediately inside the inner loop, one character at a time, rather than assembling the row first, which is exactly the per-cell overhead the next section removes.

---

## 7. Analyze the Brute Force

This is correct, since every column position in every row is individually checked and assigned the right character.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since all n columns are checked in every one of the n rows.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** checking every column position one at a time, even though the split point between spaces and stars is already known in advance for each row, wastes a per cell decision that never actually changes within a row. The exact count of spaces and stars for row i is already known before the row even starts, so both regions can be built directly in one operation each, with no per cell checking at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: the split point between spaces and stars, n minus i, is exactly the same for every single column check within a row, yet it gets re-evaluated n times per row anyway.  
>   
> What is already known before the row starts: both region sizes, n minus i spaces and i stars, are fully determined the moment row i begins.  
>   
> Can both regions be built without checking individual positions: yes, a direct repeat operation builds a region of any known size in one step, with no per-position decision needed.  
>   
> What happens once both regions exist: they are simply concatenated together, in order, to form the complete row.  
>   
> The core idea: build the space region and the star region directly, using their already-known sizes, then concatenate them into one row.

For each row i, build the leading gap and the star region directly, using one operation for the n minus i spaces and another for the i stars, then concatenate them into a single row string. This removes all per cell branching, needing only one print call per row.

---

## 9. Optimized Solution

For each row i, build both regions directly using their known sizes, then concatenate and print.

### Dry run for n = 4

| Row i | Spaces | Stars | Built directly as | Why |
|---|---|---|---|---|
| 1 | 3 | 1 | "   *" | Row 1 needs n minus i, 3, spaces and i, 1, star, both built directly and concatenated. |
| 2 | 2 | 2 | "  **" | Row 2 needs 2 spaces and 2 stars, following the same direct construction. |
| 3 | 1 | 3 | " ***" | Row 3 needs 1 space and 3 stars. |
| 4 | 0 | 4 | "****" | Row 4 needs 0 spaces, an empty region, and 4 stars, flush against the right edge. |

![](../images/left-half-pyramid/1784643630861-66607457.png)

*Optimized flow: build the spaces and stars directly, one print call per row*

**python**

```python
def left_half_pyramid(n):
    for i in range(1, n + 1):                  # row i needs n - i spaces then i stars
        row = " " * (n - i) + "*" * i             # build spaces and stars directly, no per cell checks
        print(row)                               # one print call per row instead of per character


if __name__ == "__main__":
    left_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void leftHalfPyramid(int n) {
        for (int i = 1; i <= n; i++) {                // row i needs n - i spaces then i stars
            String row = " ".repeat(n - i) + "*".repeat(i);  // build spaces and stars directly, no per cell checks
            System.out.println(row);                    // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.leftHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void leftHalfPyramid(int n) {
    for (int i = 1; i <= n; i++) {                // row i needs n - i spaces then i stars
        string row = string(n - i, ' ') + string(i, '*');  // build spaces and stars directly, no per cell checks
        cout << row << "\n";                       // one print call per row instead of per character
    }
}

int main() {
    leftHalfPyramid(4);
    return 0;
}
```

### Why This Works

This works because a row's two regions, the leading gap and the star region, have sizes that are both simple, known functions of the row number, n minus i and i respectively, so directly repeating a space character n minus i times and a star character i times, then concatenating the two results, produces exactly the same row that checking every column individually would have produced, just without ever making a per-position decision. Since the two region sizes always add up to exactly n, the concatenated row is always exactly n characters wide, matching every other row.

| Case | What Happens | Result |
|---|---|---|
| A row's spaces and stars are each built with their own direct repeat operation | Two short strings are produced, one of length n minus i, one of length i | Both regions are correct immediately, with no per-column checking |
| The two regions are concatenated in order, spaces first, then stars | A single row string of exactly n characters is formed | The row matches exactly what per-cell checking would have produced, built far more directly |

### Code walkthrough

- The space region and star region are each built with their own direct repeat operation, one call for n minus i spaces, one call for i stars, rather than any loop deciding between them position by position.
- The two regions are concatenated in a single expression, spaces first then stars, which is what determines the correct left to right ordering of the finished row.
- No comparison or branching survives into this version at all, both region sizes are simply used directly as repeat counts.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) total characters produced, the same as the brute force, since that is the size of the output, but with no per cell branching and only O(n) print calls instead of O(n squared) checks.  
> **Space:** O(n), for the single row string being built and printed at a time.

---

## 10. Further Optimization: A Single Output Call

Every row is already being built directly in one operation, so instead of printing each one separately, all n rows can be built first, joined together with newline characters, and the entire pattern can be produced with a **single** output call.

### Dry run for n = 4

| Step | Result | Why |
|---|---|---|
| Build all 4 rows | "   *", "  **", " ***", "****" | Each row is still built directly from its own two region sizes, independent of the others. |
| Join with newlines | "   *\n  **\n ***\n****" | Joining every row in advance assembles the complete pattern as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire triangle, regardless of how many rows it has. |

![](../images/left-half-pyramid/1784643632416-643885896.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def left_half_pyramid(n):
    rows = [" " * (n - i) + "*" * i for i in range(1, n + 1)]  # build every row directly, one operation each
    print("\n".join(rows))                       # join every row and output the whole pattern at once


if __name__ == "__main__":
    left_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void leftHalfPyramid(int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= n; i++) {
            sb.append(" ".repeat(n - i)).append("*".repeat(i));  // build every row directly, one operation each
            if (i < n) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                      // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.leftHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void leftHalfPyramid(int n) {
    string full;
    for (int i = 1; i <= n; i++) {
        full += string(n - i, ' ') + string(i, '*');  // build every row directly, one operation each
        if (i < n) {
            full += "\n";
        }
    }
    cout << full;                                  // output the whole pattern with a single call
}

int main() {
    leftHalfPyramid(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built from its own two directly constructed regions, exactly as in the optimized version, the only change is deferring output until every row exists.
- Joining all n rows with newline characters assembles the complete multi-line pattern as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole triangle, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check every column, space or star) | O(n squared) checks and output calls | O(1) extra | Rows top to bottom, each row exactly n minus i spaces then i stars | Correct, but repeats the same already-known split point decision n times per row. |
| Optimized (build both regions directly, print n times) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, each row exactly n minus i spaces then i stars | Good default answer, eliminates all per-cell branching by using known region sizes directly. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, each row exactly n minus i spaces then i stars | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

Whenever a row can be split into clearly defined regions, like a leading gap and a star region here, checking each position individually is unnecessary once the exact size of every region is known in advance. Building each region directly and concatenating them is both simpler to reason about and far cheaper in terms of output operations.

### Common Mistakes

- Swapping the space and star counts, using i spaces and n minus i stars instead of the other way around.
- Off by one errors in the gap size, since row i needs exactly n minus i spaces, not n minus i plus one or n minus i minus one.
- Forgetting the n = 0 edge case, where nothing at all should be printed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output, since there are no rows to build. |
| n = 1 | The smallest non-empty pyramid, a single star with zero leading spaces, n minus i equals 0. |

### Interview Tips

Right aligned patterns like this one are the natural next step after a plain left aligned pyramid, and the same space count plus star count formula reused here shows up again, with small variations, in diamonds, hourglasses, and butterfly patterns later on.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every column"**, think: both region sizes, spaces and stars, are known before the row starts, build them directly.  
> If the interviewer says **"how do the two regions combine"**, think: simple concatenation, spaces first, then stars, since their sizes always sum to n.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join with newlines, print once.

### Interview Follow-up Questions

- Why do the space count and star count for row i always add up to exactly n?
- How would this change for a pattern with three or more distinct regions per row instead of just two?
- What would happen if the space and star counts were accidentally swapped, and how would you catch that bug quickly?
- Can you build this pattern using a single formula per row instead of two separate repeat operations?
- How would you adapt this two-region direct construction idea to a diamond or hourglass shape?

### Pattern Connections

- Diamond, hourglass, and butterfly patterns, which extend this same idea to three or more known-size regions per row instead of just two.
- Any pattern printing problem with a clearly defined split point between regions, where checking each position individually is unnecessary once both region sizes are known.
- Right aligned or centered text formatting in general, which relies on the same leading-padding-plus-content structure used here.
- Other star and pattern printing problems in this same sheet division, which follow the identical direct-region-construction to single-call optimization ladder.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: per cell checks in the brute force version, one formula built row per print call in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** pattern printing with two distinct, known-size regions per row, a leading gap and a star region, built directly instead of decided cell by cell.
- **Core Idea:** row i always needs exactly n minus i spaces and i stars, both known before the row starts, so each region is built with its own direct repeat operation and simply concatenated, then every row can be batched into a single output call.
- **Time:** O(n squared) checks and calls for the brute force, O(n) calls for the optimized version, O(1) call for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** once a row's regions have known, fixed sizes, per-position checking is pure overhead, direct construction and concatenation always suffice.
- **Interview Difficulty:** easy to get the shape right with per-cell checks; recognizing and eliminating the redundant per-column decision is what shows real efficiency awareness.
- **One line memory trick:** build the gap and the stars directly from their known sizes, concatenate, then batch into one output call.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print a left half pyramid of stars with n rows.

Row i (1-indexed, from top to bottom) contains exactly i stars '*'. The stars of every row are pushed to the right edge, so row i starts with n - i spaces followed by i stars, and every row is exactly n characters wide. The first row has a single star at the far right, and the last row is n stars with no spaces.

There are no spaces between stars and no trailing spaces at the end of a row. If n is 0, the pyramid has no rows and nothing is printed.

Input format: A single line containing the integer n.

Output format: Print n lines. Line i consists of n - i spaces followed by i '*' characters.

## Examples

**Example 1**

```
Input:  n = 4
Output:    *
  **
 ***
****
```

There are 4 rows. Row 1 has 3 spaces and 1 star, row 2 has 2 spaces and 2 stars, row 3 has 1 space and 3 stars, and row 4 has 4 stars.
**Example 2**

```
Input:  n = 2
Output:  *
**
```

Row 1 is one space followed by one star, and row 2 is two stars.
**Example 3**

```
Input:  n = 1
Output: *
```

A single row with a single star.

## Constraints

- `0 <= n <= 100`

## Hints

<details><summary>Hint 1</summary>

Row i needs exactly i stars, but they must all end up flush against the right edge of an n-character-wide row.

</details>

<details><summary>Hint 2</summary>

The number of leading spaces on row i is exactly n - i, decreasing as the stars increase.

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
    // Print n rows, row i (1-indexed) containing i stars, right aligned
    // within a total width of n.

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
        // Print n rows, row i (1-indexed) containing i stars, right aligned
        // within a total width of n.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print n rows, row i (1-indexed) containing i stars, right aligned
    # within a total width of n.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print n rows, row i (1-indexed) containing i stars, right aligned
// within a total width of n.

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
  **
 ***
****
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
**
```

