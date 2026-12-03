# Inverted Left Half Pyramid

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: per-cell space-or-star checks versus building the gap and star regions directly, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/inverted-left-half-pyramid  
Code editor: https://algorithmxlr8.io/solve-dsa/inverted-left-half-pyramid

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print a right aligned triangle of stars with n rows, where row i contains i minus 1 leading spaces followed by n minus i plus 1 stars, so the widest row comes first, flush against the right edge, and every row after it shrinks by one star while its leading gap grows by one space.

![](../images/inverted-left-half-pyramid/1784755991347-157052578.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a right aligned triangle of stars, n rows, row i containing i minus 1 leading spaces followed by n minus i plus 1 stars, starting wide and shrinking down to a single star while staying flush against the right edge. |
| Input | n, a non-negative integer. |
| Output | Printed text: n rows, row i containing i minus 1 spaces then n minus i plus 1 stars; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and row i must contain exactly i minus 1 spaces followed by n minus i plus 1 stars, this ordering and length is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern printing that combines two formulas at once, a growing leading gap and a shrinking star region, the mirror image of the left half pyramid, built directly instead of checked cell by cell. |
| Difficulty | Beginner |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing that both formulas from the left half pyramid have flipped, the gap formula reverses from shrinking to growing and the star formula reverses from growing to shrinking, while the same direct-construction and output-batching techniques still apply unchanged. |

---

## 3. Understand the Problem

Given a positive integer **n**, print a right aligned triangle of stars with n rows, where **row i contains i minus 1 leading spaces followed by n minus i plus 1 stars**, so the widest row comes first and every row after it shrinks by one star while staying flush against the right edge.

> **Analogy: The Right Aligned Triangle, Flipped**
> 
> This is the same shrinking triangle seen with the plain left aligned version, except every row is pushed against a wall on the right instead of the left. The first row needs no padding at all, and every row after it needs one more space than the row before, exactly enough to keep the shrinking star region flush against that same right wall.

![](../images/inverted-left-half-pyramid/1784646148374-591308416.png)

*Row i is i minus 1 spaces followed by n minus i plus 1 stars*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | **** | Row 1 needs i minus 1, which is 0, leading spaces and n minus i plus 1, which is 4, stars, the widest row, flush against the right edge with no gap yet. |
| Row 2 | *** | One leading space (i minus 1 is 1) and one fewer star (n minus i plus 1 is 3) than the row above. |
| Row 3 | ** | Two leading spaces and two stars, continuing to grow the gap while the star region shrinks by one. |
| Row 4 | * | Three leading spaces and a single star, the final, narrowest row, still flush against the right edge. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

Before writing any code, it helps to notice exactly which formulas from earlier, related patterns are being reused here, and which ones have reversed.

> 💡 **How Should We Think?**
> 
> Observation 1: This shape looks new, but it is really the left half pyramid flipped both top to bottom and formula by formula, not just one property changing but two at once.  
>   
> Observation 2: In the left half pyramid, the gap shrank as i grew, n minus i, while the stars grew as i grew, i itself. Here, both directions reverse: the gap grows as i grows, i minus 1, while the stars shrink as i grows, n minus i plus 1.  
>   
> Observation 3: Even though two formulas changed instead of one, each row's exact gap length and exact star length are both still fully known before that row is built, so nothing about the underlying technique needs to change.  
>   
> Observation 4: The same direct-construction idea, build each region in one operation using its known length, still applies to both the gap and the star region, and every row can still be joined and printed with a single call at the end.

That reasoning already tells us this is not a harder problem, just two already-known formulas, both reversed, combined the same way as before.

---

## 6. Brute Force Solution

Use an outer loop for each row i, and an inner loop that checks every one of the n column positions, deciding for each one individually whether it still falls inside the leading gap or has reached the star region.

### Step by step algorithm

- Loop over each row i from 1 to n.
- Inside that, check every one of the n column positions.
- If the position is still within the first i minus 1 columns, print a space.
- Otherwise, print a star.
- After finishing a row, move to the next line.

![](../images/inverted-left-half-pyramid/1784646152112-414965552.png)

*Brute force flow: check every column position and decide space or star*

**python**

```python
def inverted_left_half_pyramid(n):
    for i in range(1, n + 1):                  # row i needs i - 1 spaces then n - i + 1 stars
        for j in range(n):                      # check every one of the n column positions
            if j < i - 1:
                print(" ", end="")                 # still inside the leading gap
            else:
                print("*", end="")                 # inside the star region
        print()                                 # move to the next line after the row


if __name__ == "__main__":
    inverted_left_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void invertedLeftHalfPyramid(int n) {
        for (int i = 1; i <= n; i++) {                // row i needs i - 1 spaces then n - i + 1 stars
            for (int j = 0; j < n; j++) {              // check every one of the n column positions
                if (j < i - 1) {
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
        solution.invertedLeftHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void invertedLeftHalfPyramid(int n) {
    for (int i = 1; i <= n; i++) {                // row i needs i - 1 spaces then n - i + 1 stars
        for (int j = 0; j < n; j++) {              // check every one of the n column positions
            if (j < i - 1) {
                cout << " ";                          // still inside the leading gap
            } else {
                cout << "*";                          // inside the star region
            }
        }
        cout << "\n";                             // move to the next line after the row
    }
}

int main() {
    invertedLeftHalfPyramid(4);
    return 0;
}
```

### Why the code is written this way

- Every one of the n column positions is checked individually against the boundary i minus 1, so the decision between space and star is made fresh on every single cell, even though that boundary never changes within a row.
- The comparison j less than i minus 1 encodes the entire gap-versus-star boundary as a single condition, making it easy to see exactly where the split happens, at the cost of repeating that same check n times per row.
- The line break happens once per outer iteration, exactly mirroring every other pattern in this division, only the per cell decision inside the row is new here.

---

## 7. Analyze the Brute Force

This is correct, since every column position in every row is individually checked and assigned the right character.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since all n columns are checked in every one of the n rows.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** checking every column position one at a time wastes a per cell decision that never changes within a row, since the exact split point between spaces and stars for row i is already known before the row even starts. Both regions can instead be built directly in one operation each, with no per cell checking at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: the same boundary decision, is this column still in the gap, gets re-evaluated n times per row even though it only actually changes value once, at column i minus 1.  
>   
> What stays the same as the left half pyramid: the underlying insight, both the gap length and the star length are known before the row starts, so both regions can be built directly.  
>   
> What actually changes here: only the two formulas themselves, the gap grows as i minus 1 instead of shrinking as n minus i, and the stars shrink as n minus i plus 1 instead of growing as i.  
>   
> Can the same direct-construction technique be reused unchanged: yes, a repeat operation still builds each region in one step regardless of which formula computed its length, and concatenating the two regions still produces the full row.  
>   
> The core idea: build the growing gap directly at length i minus 1, build the shrinking star region directly at length n minus i plus 1, concatenate them, then print the row once.

For each row i, build the leading gap and the star region directly, using one operation for the i minus 1 spaces and another for the n minus i plus 1 stars, then concatenate them into a single row string. This removes all per cell branching, needing only one print call per row.

---

## 9. Optimized Solution

For each row i, build the leading gap and the star region directly, one operation each, then concatenate them into a single row string and print it once.

### Dry run for n = 4

| Row i | Spaces | Stars | Built directly as | Why |
|---|---|---|---|---|
| 1 | 0 | 4 | "****" | i minus 1 is 0 spaces and n minus i plus 1 is 4 stars, the widest row with no gap yet. |
| 2 | 1 | 3 | " ***" | One more space and one fewer star than the row above. |
| 3 | 2 | 2 | "  **" | The gap keeps growing while the star region keeps shrinking, in lockstep. |
| 4 | 3 | 1 | "   *" | The final row, three spaces and a single star, still flush against the right edge. |

![](../images/inverted-left-half-pyramid/1784646154626-897595655.png)

*Optimized flow: build the spaces and stars directly, one print call per row*

**python**

```python
def inverted_left_half_pyramid(n):
    for i in range(1, n + 1):                  # row i needs i - 1 spaces then n - i + 1 stars
        row = " " * (i - 1) + "*" * (n - i + 1)    # build spaces and stars directly, no per cell checks
        print(row)                               # one print call per row instead of per character


if __name__ == "__main__":
    inverted_left_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void invertedLeftHalfPyramid(int n) {
        for (int i = 1; i <= n; i++) {                // row i needs i - 1 spaces then n - i + 1 stars
            String row = " ".repeat(i - 1) + "*".repeat(n - i + 1);  // build directly, no per cell checks
            System.out.println(row);                    // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.invertedLeftHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void invertedLeftHalfPyramid(int n) {
    for (int i = 1; i <= n; i++) {                // row i needs i - 1 spaces then n - i + 1 stars
        string row = string(i - 1, ' ') + string(n - i + 1, '*');  // build directly, no per cell checks
        cout << row << "\n";                       // one print call per row instead of per character
    }
}

int main() {
    invertedLeftHalfPyramid(4);
    return 0;
}
```

### Why This Works

This works because both of row i's region lengths, i minus 1 for the gap and n minus i plus 1 for the stars, are fully known ahead of time, only their formulas have reversed compared to the left half pyramid; a direct repeat operation still constructs each region in one step, with no dependence on any other row. As i increases from 1 to n, the gap length i minus 1 grows from 0 up to n minus 1, while the star length n minus i plus 1 shrinks from n down to 1, and concatenating the two produces exactly the right row every time.

| Case | What Happens | Result |
|---|---|---|
| Row i's two lengths, the growing gap i minus 1 and the shrinking stars n minus i plus 1, are both known before the row is built | Two direct repeat operations construct each region in one step, then concatenation joins them | The row is correct immediately, with no incremental character-by-character construction |
| All n rows are built this way, i increasing from 1 to n | Each row has one more space and one fewer star than the row before it | The full shrinking, right aligned triangle appears correctly, with only n output calls instead of roughly n squared over 2 |

### Code walkthrough

- The gap length is computed as i minus 1 and the star length as n minus i plus 1, directly inside the outer loop, reversing both formulas from the left half pyramid at once.
- Two direct repeat operations construct the gap and the star region separately, exactly the same construction technique used everywhere else in this division, then concatenation joins them into the finished row.
- Each row is printed immediately after being built, one output call per row, with both the growing gap and the shrinking stars handled entirely by their formulas, not by any special casing in the loop itself.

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
| Build all 4 rows | "****", " ***", "  **", "   *" | Each row is still built directly from its own growing gap and shrinking star lengths, independent of the others. |
| Join with newlines | "****\n ***\n  **\n   *" | Joining every row in advance assembles the complete right aligned pattern as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire shrinking, right aligned triangle, regardless of how many rows it has. |

![](../images/inverted-left-half-pyramid/1784646156505-636390230.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def inverted_left_half_pyramid(n):
    rows = [" " * (i - 1) + "*" * (n - i + 1) for i in range(1, n + 1)]  # build every row directly
    print("\n".join(rows))                        # join every row and output the whole pattern at once


if __name__ == "__main__":
    inverted_left_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void invertedLeftHalfPyramid(int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= n; i++) {
            sb.append(" ".repeat(i - 1)).append("*".repeat(n - i + 1));  // build every row directly
            if (i < n) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                        // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.invertedLeftHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void invertedLeftHalfPyramid(int n) {
    string full;
    for (int i = 1; i <= n; i++) {
        full += string(i - 1, ' ') + string(n - i + 1, '*');  // build every row directly
        if (i < n) {
            full += "\n";
        }
    }
    cout << full;                                   // output the whole pattern with a single call
}

int main() {
    invertedLeftHalfPyramid(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built directly from its own growing gap length, i minus 1, and shrinking star length, n minus i plus 1, exactly as in the optimized version, the only change is deferring output until every row exists.
- Joining all n rows with newline characters assembles the complete right aligned pattern as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole triangle, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check every column, space or star) | O(n squared) checks | O(1) extra | Rows top to bottom, row i must have i minus 1 spaces then n minus i plus 1 stars | Correct, but re-checks a boundary that never changes within a row, n times per row. |
| Optimized (build gap and stars directly, print n times) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, row i must have i minus 1 spaces then n minus i plus 1 stars | Good default answer, uses both region lengths directly with no per cell checks. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, row i must have i minus 1 spaces then n minus i plus 1 stars | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

This pattern combines two ideas already seen separately: a shrinking row length, and a right aligned layout that needs a growing leading gap. Once both formulas are known for a given row, checking every column position individually adds nothing, building each region directly is both clearer and cheaper.

### Common Mistakes

- Mixing up which formula shrinks and which one grows, the gap grows with i while the star region shrinks with i.
- Off by one errors, since row i needs exactly i minus 1 spaces, not i or i minus 2.
- Forgetting the n = 0 edge case, where nothing at all should be printed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output, since there are no rows to build. |
| n = 1 | The smallest non-empty pyramid, a single star with no leading spaces, since i minus 1 is 0 and n minus i plus 1 is 1 when both n and i are 1. |

### Interview Tips

Noticing that a new pattern is really just a known one with one formula flipped, here the row length formula from the shrinking pyramid combined with the gap formula from the right aligned pyramid, is a fast way to derive the right per row formula without working it out from scratch.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how is this different from the left half pyramid"**, think: both formulas reverse direction at once, the gap grows instead of shrinking and the stars shrink instead of growing.  
> If the interviewer says **"can you avoid checking every column"**, think: build the gap and the star region directly, using their known lengths.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join with newlines, print once.

### Interview Follow-up Questions

- Why does flipping a right aligned growing pyramid into a shrinking one require reversing two formulas instead of just one?
- Can you write a single helper function that produces all four half pyramid variants, parameterized only by which two formulas to use?
- How would you combine this shrinking, right aligned triangle with its growing counterpart to form a right aligned diamond?
- What is the sum of all star counts across every row, and how does it compare to the equivalent left aligned pattern?
- How would the two formulas change if the pattern needed to shrink by 2 stars per row instead of 1?

### Pattern Connections

- The left half pyramid, whose gap and star formulas both reverse direction to produce this pattern.
- The inverted right half pyramid, which shares this pattern's shrinking star formula but has no gap at all.
- Right aligned diamond patterns, which combine a growing right aligned triangle and this shrinking one stacked together.
- Other star and pattern printing problems in this same sheet division, which follow the identical known-length-construction to single-call optimization ladder.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: per cell checks in the brute force version, one formula built row per print call in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** pattern printing that combines two formulas at once, a growing leading gap and a shrinking star region, the mirror image of the left half pyramid, built directly instead of checked cell by cell.
- **Core Idea:** row i always needs exactly i minus 1 spaces and n minus i plus 1 stars, both lengths known before that row is built, so two direct repeat operations construct each region in one step, and joining every row allows a single output call.
- **Time:** O(n squared) checks for the brute force, O(n) output calls for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** when two related formulas both reverse at once, the underlying technique still does not need to change, only the two numbers being computed.
- **Interview Difficulty:** easy to produce the correct shape; recognizing which formulas transfer unchanged and which ones flip is what shows real pattern recognition.
- **One line memory trick:** same direct gap-plus-stars construction as the left half pyramid, just with i minus 1 and n minus i plus 1 instead of n minus i and i.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print an inverted half pyramid of stars (*) whose right edge is straight.

The figure has n rows. Row i (1-indexed, from top to bottom) consists of:
- i - 1 leading spaces, followed by
- n - i + 1 stars.

So the first row is n stars, every next row is one star shorter, and the stars are pushed to the right with leading spaces so that every row is exactly n characters wide and ends in the same column. Nothing is printed after the last star of a row, so no row has trailing spaces.

If n is 0 nothing is printed.

Input format: a single integer n.

Output format: print the n rows from top to bottom, one row per line.

## Examples

**Example 1**

```
Input:  n = 4
Output: ****
 ***
  **
   *
```

Rows 1 to 4 have 0, 1, 2 and 3 leading spaces and 4, 3, 2 and 1 stars, so every row ends in the same column.
**Example 2**

```
Input:  n = 1
Output: *
```

A single row with 1 star.
**Example 3**

```
Input:  n = 2
Output: **
 *
```

Row 1 has 2 stars and row 2 has one space and 1 star.

## Constraints

- `0 <= n <= 100`

## Hints

<details><summary>Hint 1</summary>

This combines two ideas at once: the shrinking star count of the inverted right half pyramid, and the right-alignment padding of the left half pyramid.

</details>

<details><summary>Hint 2</summary>

Row i has (n - i + 1) stars, and needs (i - 1) leading spaces so the row still totals n characters wide.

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
    // Print n rows, row i (1-indexed) containing (n - i + 1) stars, right
    // aligned within a total width of n.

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
        // Print n rows, row i (1-indexed) containing (n - i + 1) stars, right
        // aligned within a total width of n.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print n rows, row i (1-indexed) containing (n - i + 1) stars, right
    # aligned within a total width of n.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print n rows, row i (1-indexed) containing (n - i + 1) stars, right
// aligned within a total width of n.

```

## Sample test cases

**Test 1**

Input:

```
4
```

Expected output:

```
****
 ***
  **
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
**
 *
```

