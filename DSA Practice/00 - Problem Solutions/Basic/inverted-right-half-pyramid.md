# Inverted Right Half Pyramid

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: per-character printing versus building each shrinking row directly by its known length, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/inverted-right-half-pyramid  
Code editor: https://algorithmxlr8.io/solve-dsa/inverted-right-half-pyramid

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print a right angled triangle of stars with n rows, where row i contains n minus i plus 1 stars, shrinking by one star every row.

![](../images/inverted-right-half-pyramid/1784755841186-879864960.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a right angled triangle of stars, n rows, row i containing exactly n minus i plus 1 stars, left aligned, starting wide and shrinking down to 1. |
| Input | n, a non-negative integer. |
| Output | Printed text: n rows, row i containing n minus i plus 1 stars; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and row i must contain exactly n minus i plus 1 stars, this ordering and length is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern printing where each row's length is known in advance via a shrinking formula, the mirror image of a growing pyramid, built directly instead of character by character. |
| Difficulty | Beginner |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing that the length formula simply reverses direction compared to the growing pyramid, and reusing the exact same known-length direct-construction and output-batching techniques. |

---

## 3. Understand the Problem

Given a positive integer **n**, print a right angled triangle of stars with n rows, where **row i contains n minus i plus 1 stars**, left aligned, so the pattern starts wide and shrinks by one star on every following row.

> **Analogy: A Pyramid Turned Upside Down**
> 
> This is the same growing triangle seen earlier, just flipped from top to bottom. Instead of starting with one star and growing wider, it starts as wide as possible and loses exactly one star on every row that follows, until only a single star remains on the very last row.

![](../images/inverted-right-half-pyramid/1784643699304-697678101.png)

*Row i always holds n minus i plus 1 stars, shrinking down toward 1*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | **** | Row 1 has n minus i plus 1, which is 4, the widest row in the whole pattern. |
| Row 2 | *** | One fewer star than the row above, following the shrinking formula. |
| Row 3 | ** | Continuing to shrink by one star per row. |
| Row 4 | * | The final, narrowest row, exactly 1 star as the formula guarantees. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

Before writing any code, it helps to reason about what genuinely changes when a familiar pattern gets flipped.

> 💡 **How Should We Think?**
> 
> Observation 1: This shape is the exact same triangle as before, just flipped top to bottom, so instead of growing by one star per row it shrinks by one star per row.  
>   
> Observation 2: Despite shrinking instead of growing, row i's exact length is still fully known in advance, simply n minus i plus 1 instead of i.  
>   
> Observation 3: Since only the length formula changed, not the underlying technique, the same direct-construction idea, build a row of known length in one operation, applies without any further changes.  
>   
> Observation 4: And since every row's construction is still independent of the others, all n rows can still be built first and joined into a single output call, exactly as with the growing version.

That reasoning alone already tells us this is not a new problem, just a new formula plugged into the same known technique.

---

## 6. Brute Force Solution

Use an outer loop for each row i from 1 to n, and an inner loop that runs exactly n minus i plus 1 times, printing a single star character on every iteration.

### Step by step algorithm

- Loop over each row i from 1 to n.
- Compute how many stars this row needs, n minus i plus 1.
- Print a single star for each of those, one print call per character.
- After finishing a row, move to the next line.

![](../images/inverted-right-half-pyramid/1784643701837-271393237.png)

*Brute force flow: print one star at a time, one call per character*

**python**

```python
def inverted_right_half_pyramid(n):
    for i in range(1, n + 1):                  # row i needs n - i + 1 stars
        stars = n - i + 1
        for j in range(stars):                  # print each star in this row
            print("*", end="")                    # one call per character
        print()                                 # move to the next line after the row


if __name__ == "__main__":
    inverted_right_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void invertedRightHalfPyramid(int n) {
        for (int i = 1; i <= n; i++) {                // row i needs n - i + 1 stars
            int stars = n - i + 1;
            for (int j = 0; j < stars; j++) {          // print each star in this row
                System.out.print("*");                    // one call per character
            }
            System.out.println();                     // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.invertedRightHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void invertedRightHalfPyramid(int n) {
    for (int i = 1; i <= n; i++) {                // row i needs n - i + 1 stars
        int stars = n - i + 1;
        for (int j = 0; j < stars; j++) {          // print each star in this row
            cout << "*";                              // one call per character
        }
        cout << "\n";                             // move to the next line after the row
    }
}

int main() {
    invertedRightHalfPyramid(4);
    return 0;
}
```

### Why the code is written this way

- stars is computed once per row, using the shrinking formula n minus i plus 1, before the inner loop even begins, so the inner loop's bound is set once rather than recomputed on every character.
- A single star is printed per innermost iteration, the smallest possible unit of output, keeping the true per-character cost of this version fully visible.
- The line break happens once per outer iteration, exactly mirroring the growing version's structure, only the row-length formula itself has changed.

---

## 7. Analyze the Brute Force

This is correct, since row i always ends up with exactly n minus i plus 1 stars printed, one at a time.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since the total stars across all rows is n plus n minus 1 plus down to 1, proportional to n squared, and each star costs its own print call.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** printing one character at a time means as many output calls as there are stars. Since the exact length of each row is already known in advance, that entire row can be built in a single operation instead, needing only one print call per row rather than one per character.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why printing one star at a time works but is wasteful: it is the same roughly n squared over 2 total output calls as the growing version, just shrinking instead of growing.  
>   
> What stays the same as the growing pyramid: the underlying insight, row length is known before the row starts, so it can be built directly.  
>   
> What actually changes here: only the formula for that known length, n minus i plus 1 instead of i.  
>   
> Can the same direct-construction technique be reused unchanged: yes, a repeat operation still builds the row in one step, regardless of which formula computed the length.  
>   
> The core idea: build each row directly at its shrinking length, n minus i plus 1, then print it once.

For each row i, build a string of exactly n minus i plus 1 stars in one operation, using a direct repeat rather than appending characters one by one, then print that row with a single call. This cuts the number of print calls from roughly n squared down to just n, one per row.

---

## 9. Optimized Solution

For each row i, build the row directly at its shrinking length, n minus i plus 1, then print it once.

### Dry run for n = 4

| Row i | Stars needed | Built directly as | Why |
|---|---|---|---|
| 1 | 4 | "****" | Row 1 needs n minus i plus 1, which is 4 when i is 1, the widest row in the whole pattern. |
| 2 | 3 | "***" | One fewer star than the row above, following the shrinking formula. |
| 3 | 2 | "**" | Continuing to shrink by one star per row. |
| 4 | 1 | "*" | The final, narrowest row, exactly 1 star as the formula guarantees. |

![](../images/inverted-right-half-pyramid/1784643703620-635339657.png)

*Optimized flow: build each shrinking row directly, one print call per row*

**python**

```python
def inverted_right_half_pyramid(n):
    for i in range(1, n + 1):                  # row i needs n - i + 1 stars
        row = "*" * (n - i + 1)                    # build the whole row in a single operation
        print(row)                               # one print call per row instead of per character


if __name__ == "__main__":
    inverted_right_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void invertedRightHalfPyramid(int n) {
        for (int i = 1; i <= n; i++) {                // row i needs n - i + 1 stars
            String row = "*".repeat(n - i + 1);           // build the whole row in a single operation
            System.out.println(row);                    // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.invertedRightHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void invertedRightHalfPyramid(int n) {
    for (int i = 1; i <= n; i++) {                // row i needs n - i + 1 stars
        string row(n - i + 1, '*');                   // build the whole row in a single operation
        cout << row << "\n";                        // one print call per row instead of per character
    }
}

int main() {
    invertedRightHalfPyramid(4);
    return 0;
}
```

### Why This Works

This works because row i's length, n minus i plus 1, is just as fully known ahead of time as it was in the growing version, only the formula itself has reversed direction; a direct repeat operation still constructs exactly that many stars in one step, with no dependence on any other row's contents. As i increases from 1 to n, n minus i plus 1 decreases from n down to 1, producing the correct shrinking sequence of row lengths.

| Case | What Happens | Result |
|---|---|---|
| Row i's shrinking length, n minus i plus 1, is known before the row is built | A direct repeat operation constructs exactly that many stars in one step | The row is correct immediately, with no incremental character-by-character construction |
| All n rows are built this way, i increasing from 1 to n | Each row is one star shorter than the row before it | The full shrinking triangle appears correctly, with only n output calls instead of roughly n squared over 2 |

### Code walkthrough

- The row length is computed as n minus i plus 1 directly inside the outer loop, immediately reversing the growing formula from the earlier pyramid problem into a shrinking one.
- A direct repeat operation constructs the entire row using that computed length in one step, exactly the same construction technique as the growing version, just fed a different number.
- Each row is printed immediately after being built, one output call per row, with the natural shrinkage handled entirely by the length formula, not by any special casing in the loop itself.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) total characters produced, the same as the brute force, since that is the size of the output, but only O(n) print calls are made instead of O(n squared).  
> **Space:** O(n), for the single row string being built and printed at a time.

---

## 10. Further Optimization: A Single Output Call

Every row is already being built directly in one operation, so instead of printing each one separately, all n rows can be built first, joined together with newline characters, and the entire pattern can be produced with a **single** output call.

### Dry run for n = 4

| Step | Result | Why |
|---|---|---|
| Build all 4 rows | "****", "***", "**", "*" | Each row is still built directly at its own shrinking length, independent of the others. |
| Join with newlines | "****\n***\n**\n*" | Joining every row in advance assembles the complete shrinking pattern as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire shrinking triangle, regardless of how many rows it has. |

![](../images/inverted-right-half-pyramid/1784643705534-549803784.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def inverted_right_half_pyramid(n):
    rows = ["*" * (n - i + 1) for i in range(1, n + 1)]  # build every row directly, one operation each
    print("\n".join(rows))                        # join every row and output the whole pattern at once


if __name__ == "__main__":
    inverted_right_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void invertedRightHalfPyramid(int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= n; i++) {
            sb.append("*".repeat(n - i + 1));             // build every row directly, one operation each
            if (i < n) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                        // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.invertedRightHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void invertedRightHalfPyramid(int n) {
    string full;
    for (int i = 1; i <= n; i++) {
        full += string(n - i + 1, '*');                // build every row directly, one operation each
        if (i < n) {
            full += "\n";
        }
    }
    cout << full;                                   // output the whole pattern with a single call
}

int main() {
    invertedRightHalfPyramid(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built directly at its own shrinking length, n minus i plus 1, exactly as in the optimized version, the only change is deferring output until every row exists.
- Joining all n rows with newline characters assembles the complete shrinking pattern as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole triangle, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (print one star at a time) | O(n squared) output calls | O(1) extra | Rows top to bottom, row i must contain exactly n minus i plus 1 stars | Correct, but issues far more output calls than the shrinking row lengths require. |
| Optimized (build each shrinking row directly, print n times) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, row i must contain exactly n minus i plus 1 stars | Good default answer, uses each row's known shrinking length directly. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, row i must contain exactly n minus i plus 1 stars | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

Flipping a familiar pattern upside down is usually just a matter of reversing the formula that determines row length, from growing by 1 each row to shrinking by 1 each row. The same output batching ideas, building a full row in one operation and then the full pattern in one call, apply just as well here as they did for the growing version.

### Common Mistakes

- Using the wrong formula for row length, n minus i instead of n minus i plus 1, which shifts every row off by one star.
- Forgetting that the very last row still needs exactly 1 star, not 0.
- Forgetting the n = 0 edge case, where nothing at all should be printed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output, since there are no rows to build. |
| n = 1 | The smallest non-empty pyramid, a single row containing exactly one star, since n minus i plus 1 equals 1 when both n and i are 1. |

### Interview Tips

Recognizing that this pattern is simply the mirror image, top to bottom, of an earlier one is a useful shortcut, it means the same row building and output batching approach can be reused directly, with only the length formula needing to change.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how is this different from the growing pyramid"**, think: only the length formula reverses direction, n minus i plus 1 instead of i, the underlying technique is identical.  
> If the interviewer says **"can you avoid growing the row one character at a time"**, think: build each row directly at its known, shrinking length.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join with newlines, print once.

### Interview Follow-up Questions

- Why does reversing a growing pattern into a shrinking one only require changing the length formula, not the overall algorithm structure?
- Can you print both the growing and shrinking versions using a single shared helper function, parameterized only by the length formula?
- How would you combine this shrinking triangle with the earlier growing one to form a full diamond shape?
- What is the sum of all star counts across every row, and how does it relate to the triangle number formula?
- How would this approach change if the shrinkage rate were 2 stars per row instead of 1?

### Pattern Connections

- The growing right half pyramid, whose direct-construction and batching techniques transfer here unchanged, only the length formula reverses.
- Diamond patterns, which combine a growing triangle and a shrinking triangle stacked together, reusing both formulas in sequence.
- Any pattern where reversing a known sequence, rather than recomputing it from scratch, produces the mirrored shape.
- Other star and pattern printing problems in this same sheet division, which follow the identical known-length-construction to single-call optimization ladder.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is the number of output operations: roughly O(n squared) individual calls in the brute force version, O(n) calls in the optimized version, and exactly one call in the further optimized version.

---

## 13. Final Summary

- **Pattern:** pattern printing where each row's length is known in advance via a shrinking formula, the mirror image of a growing pyramid, built directly instead of character by character.
- **Core Idea:** row i always needs exactly n minus i plus 1 stars, a length known before that row is built and reached by simply reversing the growing formula, so a direct repeat operation constructs it in one step, and joining every row allows a single output call.
- **Time:** O(n squared) output calls for the brute force, O(n) for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** reversing a familiar pattern's direction is usually just a formula change, not a new algorithm.
- **Interview Difficulty:** easy to produce the correct shrinking shape; recognizing it as the same technique as the growing version, just mirrored, is what shows real pattern recognition.
- **One line memory trick:** same known-length direct construction as the growing pyramid, just with n minus i plus 1 instead of i.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print an inverted half pyramid of stars (*) whose left edge is straight.

The figure has n rows. Row i (1-indexed, from top to bottom) consists of n - i + 1 stars with no leading spaces.

So the first row is n stars, every next row is one star shorter, and the last row is a single star. All rows start at the first column. Nothing is printed after the last star of a row, so no row has trailing spaces.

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

Rows 1 to 4 have 4, 3, 2 and 1 stars, all starting at the first column.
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

Row 1 has 2 stars and row 2 has 1 star.

## Constraints

- `0 <= n <= 100`

## Hints

<details><summary>Hint 1</summary>

This is the mirror image of the right half pyramid, shrinking instead of growing.

</details>

<details><summary>Hint 2</summary>

Row i contains (n - i + 1) stars, so the first row is the widest and the last row has just 1 star.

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
    // Print n rows, row i (1-indexed) containing (n - i + 1) stars, left aligned.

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
        // Print n rows, row i (1-indexed) containing (n - i + 1) stars, left aligned.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print n rows, row i (1-indexed) containing (n - i + 1) stars, left aligned.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print n rows, row i (1-indexed) containing (n - i + 1) stars, left aligned.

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

