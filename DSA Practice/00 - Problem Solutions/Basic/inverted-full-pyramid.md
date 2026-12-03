# Inverted Full Pyramid

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: per-cell space-or-star checks versus building the gap and shrinking odd-count star regions directly, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/inverted-full-pyramid  
Code editor: https://algorithmxlr8.io/solve-dsa/inverted-full-pyramid

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print a centered pyramid of stars turned upside down, with n rows, where row i contains i minus 1 leading spaces followed by a shrinking, always odd, star count, so the widest row comes first and the shape narrows down to a single centered star at the base.

![](../images/inverted-full-pyramid/1784756238943-878692106.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a centered pyramid of stars turned upside down, n rows, row i containing i minus 1 leading spaces followed by 2 times n minus i plus 1, minus 1, stars, starting from the widest centered row and narrowing down to a single star. |
| Input | n, a non-negative integer. |
| Output | Printed text: n rows, row i containing i minus 1 spaces then a shrinking odd star count; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and row i must contain exactly i minus 1 spaces followed by its shrinking odd star count, this ordering and length is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern printing that mirrors the full pyramid both top to bottom and formula by formula, a growing gap combined with a shrinking, always odd, star region. |
| Difficulty | Beginner |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing this as the full synthesis of every formula reversal already seen in this division, the growing gap from the inverted half pyramids and the shrinking odd star count that mirrors the full pyramid, combined into one shape. |

---

## 3. Understand the Problem

Given a positive integer **n**, print a centered pyramid of stars turned upside down, with n rows, where **row i contains i minus 1 leading spaces followed by a shrinking, always odd, star count**, so the widest row comes first and the shape narrows down to a single star at the base.

> **Analogy: A Pyramid Reflected in Water**
> 
> Picture the same centered pyramid seen earlier, reflected upside down as if in a still pool of water below it. The widest layer is now on top, and every layer below it narrows by two stars while staying centered, the exact mirror image of the shape seen right side up.

![](../images/inverted-full-pyramid/1784646327479-136749836.png)

*Row i is i minus 1 spaces followed by a shrinking odd star count*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | ******* | Row 1 needs i minus 1, which is 0, leading spaces and 2 times n minus i plus 1, minus 1, which is 7, stars, the widest, fully centered row. |
| Row 2 | ***** | One leading space and two fewer stars than the row above, since the odd star count always shrinks by 2. |
| Row 3 | *** | Two leading spaces and three stars, continuing to grow the gap while the odd star count keeps shrinking. |
| Row 4 | * | Three leading spaces and a single star, the final, narrowest row. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

Before writing any code, it is worth noticing that this single shape is really the combination of every formula reversal already seen earlier in this same division.

> 💡 **How Should We Think?**
> 
> Observation 1: The gap here grows as i minus 1, exactly the same growing gap formula already derived for the inverted left half pyramid, since both shapes are right aligned versions of a mirrored triangle.  
>   
> Observation 2: The star count here shrinks, following 2 times n minus i plus 1, minus 1, which is exactly the full pyramid's odd formula, 2i minus 1, with i replaced by n minus i plus 1, the same substitution used to mirror the inverted right half pyramid from the plain one.  
>   
> Observation 3: So nothing about this shape is genuinely new, it is the growing gap already known from one earlier problem, combined with the shrinking odd star count derived by mirroring another.  
>   
> Observation 4: Since both region lengths are still fully known before each row is built, the same direct-construction and single-call output batching used throughout this division apply here without any further changes.

That reasoning turns what looks like the hardest shape in the division into a straightforward combination of two formulas already derived elsewhere.

---

## 6. Brute Force Solution

Use an outer loop for each row i, and an inner loop that checks every column this row actually uses, deciding for each one individually whether it still falls inside the leading gap or has reached the star region.

### Step by step algorithm

- Loop over each row i from 1 to n.
- Compute the gap size, i minus 1, and the star count, 2 times n minus i plus 1, minus 1.
- Check every column from 0 up to the row width minus 1.
- If the column is still within the gap, print a space, otherwise print a star.
- After finishing a row, move to the next line.

![](../images/inverted-full-pyramid/1784646329490-886186742.png)

*Brute force flow: check every column position and decide space or star*

**python**

```python
def inverted_full_pyramid(n):
    for i in range(1, n + 1):                  # row i needs i - 1 spaces then a shrinking star count
        gap = i - 1
        stars = 2 * (n - i + 1) - 1
        for j in range(gap + stars):              # check every column this row actually uses
            if j < gap:
                print(" ", end="")                   # still inside the leading gap
            else:
                print("*", end="")                   # inside the star region
        print()                                   # move to the next line after the row


if __name__ == "__main__":
    inverted_full_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void invertedFullPyramid(int n) {
        for (int i = 1; i <= n; i++) {                // row i needs i - 1 spaces then a shrinking star count
            int gap = i - 1;
            int stars = 2 * (n - i + 1) - 1;
            for (int j = 0; j < gap + stars; j++) {     // check every column this row actually uses
                if (j < gap) {
                    System.out.print(" ");                  // still inside the leading gap
                } else {
                    System.out.print("*");                  // inside the star region
                }
            }
            System.out.println();                       // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.invertedFullPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void invertedFullPyramid(int n) {
    for (int i = 1; i <= n; i++) {                // row i needs i - 1 spaces then a shrinking star count
        int gap = i - 1;
        int stars = 2 * (n - i + 1) - 1;
        for (int j = 0; j < gap + stars; j++) {     // check every column this row actually uses
            if (j < gap) {
                cout << " ";                            // still inside the leading gap
            } else {
                cout << "*";                            // inside the star region
            }
        }
        cout << "\n";                               // move to the next line after the row
    }
}

int main() {
    invertedFullPyramid(4);
    return 0;
}
```

### Why the code is written this way

- gap and stars are both computed once per row, before the inner loop begins, using formulas that combine the growing gap from one earlier problem with the shrinking odd star count from another.
- The inner loop's bound, gap plus stars, is exactly the total width this row uses, so every column that matters gets checked exactly once, in order.
- The comparison j less than gap decides space or star for a single column at a time, even though this same boundary never moves within the row, which is exactly the inefficiency the optimized version removes.

---

## 7. Analyze the Brute Force

This is correct, since every column position in every row is individually checked and assigned the right character, keeping each row centered above the next as the shape narrows.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since the total stars across all rows is 2n minus 1 down to 1, proportional to n squared, and every position is checked individually.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** checking every column position one at a time wastes a per cell decision that never changes within a row, since both the gap size and the star count for row i are already known before the row even starts. Both regions can instead be built directly in one operation each, with no per cell checking at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: the same gap-versus-star boundary, fixed at column i minus 1 for the entire row, gets re-checked on every one of that row's columns instead of being used once.  
>   
> What stays the same as every other pattern in this division: the underlying insight, both region lengths are known before the row starts, so both can be built directly.  
>   
> What is different here: both formulas are themselves combinations of earlier ones, a growing gap borrowed from the inverted left half pyramid and a shrinking odd star count derived by mirroring the full pyramid.  
>   
> Can the same direct-construction technique be reused unchanged: yes, a repeat operation still builds each region in one step regardless of how its formula was derived.  
>   
> The core idea: build the growing gap directly at length i minus 1, build the shrinking odd star region directly at its computed length, concatenate them, then print the row once.

For each row i, build the leading gap and the star region directly, using one operation for the i minus 1 spaces and another for the shrinking star count, then concatenate them into a single row string. This removes all per cell branching, needing only one print call per row.

---

## 9. Optimized Solution

For each row i, build the growing gap and the shrinking odd star region directly, one operation each, then concatenate them into a single row string and print it once.

### Dry run for n = 4

| Row i | Spaces | Stars | Built directly as | Why |
|---|---|---|---|---|
| 1 | 0 | 7 | "*******" | i minus 1 is 0 spaces and 2 times 4 minus 1 plus 1, minus 1, which is 7, stars, the widest centered row. |
| 2 | 1 | 5 | " *****" | One more space and two fewer stars than the row above. |
| 3 | 2 | 3 | "  ***" | The gap keeps growing while the odd star count keeps shrinking, in lockstep. |
| 4 | 3 | 1 | "   *" | The final row, three spaces and a single star. |

![](../images/inverted-full-pyramid/1784646331179-380658225.png)

*Optimized flow: build the spaces and shrinking star count directly, one print call per row*

**python**

```python
def inverted_full_pyramid(n):
    for i in range(1, n + 1):                  # row i needs i - 1 spaces then a shrinking star count
        stars = 2 * (n - i + 1) - 1
        row = " " * (i - 1) + "*" * stars          # build spaces and stars directly, no per cell checks
        print(row)                                # one print call per row instead of per character


if __name__ == "__main__":
    inverted_full_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void invertedFullPyramid(int n) {
        for (int i = 1; i <= n; i++) {                // row i needs i - 1 spaces then a shrinking star count
            int stars = 2 * (n - i + 1) - 1;
            String row = " ".repeat(i - 1) + "*".repeat(stars);  // build directly, no per cell checks
            System.out.println(row);                     // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.invertedFullPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void invertedFullPyramid(int n) {
    for (int i = 1; i <= n; i++) {                // row i needs i - 1 spaces then a shrinking star count
        int stars = 2 * (n - i + 1) - 1;
        string row = string(i - 1, ' ') + string(stars, '*');  // build directly, no per cell checks
        cout << row << "\n";                        // one print call per row instead of per character
    }
}

int main() {
    invertedFullPyramid(4);
    return 0;
}
```

### Why This Works

This works because both of row i's region lengths, i minus 1 for the gap and 2 times n minus i plus 1, minus 1, for the stars, are fully known ahead of time, each one derived by combining formulas already established elsewhere in this division; a direct repeat operation still constructs each region in one step, with no dependence on any other row. As i increases from 1 to n, the gap i minus 1 grows from 0 up to n minus 1, while the odd star count shrinks from 2n minus 1 down to 1, and concatenating the two produces exactly the right, narrowing, centered row every time.

| Case | What Happens | Result |
|---|---|---|
| Row i's two lengths, the growing gap i minus 1 and the shrinking odd stars, are both known before the row is built | Two direct repeat operations construct each region in one step, then concatenation joins them | The row is correct and centered immediately, with no incremental character-by-character construction |
| All n rows are built this way, i increasing from 1 to n | Each row has one more space and two fewer stars than the row before it | The full, narrowing, centered pyramid appears correctly, with only n output calls instead of roughly n squared over 2 |

### Code walkthrough

- The star count is computed as 2 times n minus i plus 1, minus 1, and the gap as i minus 1, directly inside the outer loop, each formula a direct combination of ones already derived for earlier problems in this division.
- Two direct repeat operations construct the gap and the shrinking odd star region separately, exactly the same construction technique used everywhere else in this division, then concatenation joins them into the finished row.
- Each row is printed immediately after being built, one output call per row, with both the growing gap and the shrinking odd star count handled entirely by their formulas, not by any special casing in the loop itself.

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
| Build all 4 rows | "*******", " *****", "  ***", "   *" | Each row is still built directly from its own growing gap and shrinking odd star lengths, independent of the others. |
| Join with newlines | "*******\n *****\n  ***\n   *" | Joining every row in advance assembles the complete inverted, centered pattern as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire narrowing, centered pyramid, regardless of how many rows it has. |

![](../images/inverted-full-pyramid/1784646332709-478047845.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def inverted_full_pyramid(n):
    rows = [" " * (i - 1) + "*" * (2 * (n - i + 1) - 1) for i in range(1, n + 1)]  # build directly
    print("\n".join(rows))                         # join every row and output the whole pattern at once


if __name__ == "__main__":
    inverted_full_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void invertedFullPyramid(int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= n; i++) {
            int stars = 2 * (n - i + 1) - 1;
            sb.append(" ".repeat(i - 1)).append("*".repeat(stars));  // build every row directly
            if (i < n) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                         // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.invertedFullPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void invertedFullPyramid(int n) {
    string full;
    for (int i = 1; i <= n; i++) {
        int stars = 2 * (n - i + 1) - 1;
        full += string(i - 1, ' ') + string(stars, '*');  // build every row directly
        if (i < n) {
            full += "\n";
        }
    }
    cout << full;                                    // output the whole pattern with a single call
}

int main() {
    invertedFullPyramid(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built directly from its own growing gap, i minus 1, and shrinking odd star count, exactly as in the optimized version, the only change is deferring output until every row exists.
- Joining all n rows with newline characters assembles the complete inverted, centered pattern as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole pyramid, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check every column, space or star) | O(n squared) checks | O(1) extra | Rows top to bottom, row i must have i minus 1 spaces then its shrinking odd star count | Correct, but re-checks a boundary that never moves within a row, once per column. |
| Optimized (build gap and shrinking stars directly, print n times) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, row i must have i minus 1 spaces then its shrinking odd star count | Good default answer, uses both region lengths directly with no per cell checks. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, row i must have i minus 1 spaces then its shrinking odd star count | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

This shape is the mirror image of a centered pyramid, so its formulas can be derived directly from that earlier one by substituting n minus i plus 1 wherever i previously appeared in the star count, while the gap now grows instead of shrinks.

### Common Mistakes

- Reusing the growing gap formula from the upright pyramid instead of the shrinking one this shape actually needs.
- Getting the mirrored row index wrong, using n minus i instead of n minus i plus 1 in the star count formula.
- Forgetting the n = 0 edge case, where nothing at all should be printed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output, since there are no rows to build. |
| n = 1 | The smallest non-empty pyramid, a single centered star, since i minus 1 is 0 and the star count is 1 when both n and i are 1. |

### Interview Tips

Recognizing a shape as the mirror image of one already solved is a reliable shortcut, substitute the mirrored row index into the known formula rather than re-deriving the whole pattern from scratch.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how is this related to the full pyramid"**, think: substitute n minus i plus 1 for i in the odd star count formula, and flip the gap from shrinking to growing.  
> If the interviewer says **"can you avoid checking every column"**, think: build the growing gap and the shrinking odd star region directly, using their known lengths.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join with newlines, print once.

### Interview Follow-up Questions

- Why does mirroring a centered pyramid require substituting the row index rather than deriving an entirely new formula?
- Can you combine this shape with the plain full pyramid to print a complete, centered diamond?
- How would you write one shared function that produces all four pyramid variants seen in this division, parameterized only by which two formulas to use?
- What is the total star count across the whole shape, and how does it compare to the plain full pyramid's total?
- How would the formulas change if the shape needed to shrink by 4 stars per row on each side instead of 2?

### Pattern Connections

- The full pyramid, whose odd star count formula is mirrored here by substituting n minus i plus 1 for i.
- The inverted left half pyramid, whose growing gap formula, i minus 1, reappears here unchanged.
- The inverted right half pyramid, which shares this pattern's general mirroring approach but with no gap and a plain, not odd, star count.
- Diamond patterns, which stack the full pyramid and this inverted mirror together to form one complete centered shape.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: per cell checks in the brute force version, one formula built row per print call in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** pattern printing that mirrors the full pyramid both top to bottom and formula by formula, a growing gap combined with a shrinking, always odd, star region.
- **Core Idea:** row i always needs exactly i minus 1 spaces and a shrinking odd star count, 2 times n minus i plus 1, minus 1, both lengths derived by combining formulas already known from earlier problems in this division, so two direct repeat operations construct each region in one step.
- **Time:** O(n squared) checks for the brute force, O(n) output calls for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** a shape that looks entirely new can often be assembled from formulas already derived for two separate, earlier problems.
- **Interview Difficulty:** easy to produce the correct shape by trial and error; explaining exactly which two earlier formulas were combined, and how, is what shows real pattern recognition.
- **One line memory trick:** growing gap i minus 1 from the inverted left half pyramid, shrinking odd stars from mirroring the full pyramid, build both directly and concatenate.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print an inverted centered pyramid of stars (*).

The figure has n rows. Row i (1-indexed, from top to bottom) consists of:
- i - 1 leading spaces, followed by
- 2*(n - i) + 1 stars.

So the first row is the widest with 2*n - 1 stars, every next row loses one star on each side, and the last row is a single star. Each row is centered under the one above it. Nothing is printed after the last star of a row, so no row has trailing spaces.

If n is 0 nothing is printed.

Input format: a single integer n.

Output format: print the n rows from top to bottom, one row per line.

## Examples

**Example 1**

```
Input:  n = 4
Output: *******
 *****
  ***
   *
```

Rows 1 to 4 have 0, 1, 2 and 3 leading spaces and 7, 5, 3 and 1 stars.
**Example 2**

```
Input:  n = 1
Output: *
```

A single row with 1 star.
**Example 3**

```
Input:  n = 2
Output: ***
 *
```

Row 1 has 3 stars and row 2 has one space and 1 star.

## Constraints

- `0 <= n <= 100`

## Hints

<details><summary>Hint 1</summary>

This is the mirror image of the full pyramid, upside down: the widest row comes first.

</details>

<details><summary>Hint 2</summary>

You can reuse the full pyramid's formulas by mirroring the row index: think of row i here as playing the role of row (n - i + 1) there.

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
    // Print n rows, row i (1-indexed) containing (2*(n - i + 1) - 1) stars,
    // centered with (i - 1) leading spaces.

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
        // Print n rows, row i (1-indexed) containing (2*(n - i + 1) - 1) stars,
        // centered with (i - 1) leading spaces.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print n rows, row i (1-indexed) containing (2*(n - i + 1) - 1) stars,
    # centered with (i - 1) leading spaces.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print n rows, row i (1-indexed) containing (2*(n - i + 1) - 1) stars,
// centered with (i - 1) leading spaces.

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
```

