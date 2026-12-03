# Right Half Pyramid

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: per-character printing versus building each row directly by its known length, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/right-half-pyramid  
Code editor: https://algorithmxlr8.io/solve-dsa/right-half-pyramid

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print a right angled triangle of stars with n rows, where row i contains exactly i stars, left aligned.

![](../images/right-half-pyramid/1784755172658-856358877.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a right angled triangle of stars, n rows, row i containing exactly i stars, left aligned with no leading spaces. |
| Input | n, a non-negative integer. |
| Output | Printed text: n rows, row i containing i stars; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and row i must contain exactly i stars, this ordering and length is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern printing where each row's length is known in advance (row i needs i stars), so it can be built directly in one operation instead of grown character by character. |
| Difficulty | Beginner |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing a row's exact length is known ahead of time, so it never needs to be grown one character at a time, and the same output-call-batching ladder used across star pattern problems. |

---

## 3. Understand the Problem

Given a positive integer **n**, print a right angled triangle of stars with n rows, where **row i contains exactly i stars**, left aligned with no leading spaces.

> **Analogy: Stacking Growing Rows of Bricks**
> 
> Picture stacking rows of bricks against a wall, where the very first row has just one brick, the next row has two, and each row after that has one more brick than the row above it. Every row starts flush against the same wall, so nothing ever needs to be shifted, each row is simply longer than the last.

![](../images/right-half-pyramid/1784643538125-66912886.png)

*Row i always holds exactly i stars, growing from 1 up to n*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | * | Row i always contains exactly i stars; row 1 has just one. |
| Row 2 | ** | Row 2 has exactly two stars, one more than the row above it. |
| Row 3 | *** | Row 3 continues the same one-more-star-per-row growth. |
| Row 4 | **** | The final row, with exactly n stars. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

Before writing any code, it helps to reason about what is actually known ahead of time here.

> 💡 **How Should We Think?**
> 
> Observation 1: Unlike a solid square, the rows here are not all identical, row i always has exactly i stars, one more than the row before it.  
>   
> Observation 2: Even though the rows differ, the exact length of each row is completely known in advance, before that row is even started, since row i's length is simply the value i itself.  
>   
> Observation 3: Whenever a row's exact length is known ahead of time, there is no need to grow it one character at a time, it can be built in a single direct operation instead, exactly the number of characters needed.  
>   
> Observation 4: Since every row's construction is independent of the others, all n rows can be built first and then joined into one single string, letting the entire pattern be produced with just one output call.

That reasoning alone already reframes the problem: not "print each star" but "construct each already-known-length row directly."

---

## 6. Brute Force Solution

Use an outer loop for each row i from 1 to n, and an inner loop that runs exactly i times, printing a single star character on every iteration.

### Step by step algorithm

- Loop over each row i from 1 to n.
- Inside that, loop exactly i times.
- Print a single star for every one of those i iterations, one print call per character.
- After finishing a row, move to the next line.

![](../images/right-half-pyramid/1784643540531-598801124.png)

*Brute force flow: print one star at a time, one call per character*

**python**

```python
def right_half_pyramid(n):
    for i in range(1, n + 1):                # row i needs exactly i stars
        for j in range(i):                    # print each of the i stars in this row
            print("*", end="")                  # one call per character
        print()                              # move to the next line after the row


if __name__ == "__main__":
    right_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void rightHalfPyramid(int n) {
        for (int i = 1; i <= n; i++) {              // row i needs exactly i stars
            for (int j = 0; j < i; j++) {            // print each of the i stars in this row
                System.out.print("*");                // one call per character
            }
            System.out.println();                  // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.rightHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void rightHalfPyramid(int n) {
    for (int i = 1; i <= n; i++) {              // row i needs exactly i stars
        for (int j = 0; j < i; j++) {            // print each of the i stars in this row
            cout << "*";                           // one call per character
        }
        cout << "\n";                           // move to the next line after the row
    }
}

int main() {
    rightHalfPyramid(4);
    return 0;
}
```

### Why the code is written this way

- The inner loop runs exactly i times for row i, deliberately tying the loop bound directly to the row number, since that relationship, row i needs i stars, is the entire definition of this shape.
- A single star is printed per innermost iteration, the smallest possible unit of output, making the true per-character cost of this version fully visible.
- The line break happens once per outer iteration, after the inner loop completes, since every row's stars must appear together before moving to the next line.

---

## 7. Analyze the Brute Force

This is correct, since row i always ends up with exactly i stars printed, one at a time.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since the total number of stars across all rows is 1 plus 2 plus up to n, which is proportional to n squared, and each star costs its own print call.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** printing one character at a time means as many output calls as there are stars, roughly n squared over 2 of them. Since the exact length of each row is already known in advance, that entire row can be built in a single operation instead, needing only one print call per row rather than one per character.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why printing one star at a time works but is wasteful: each row's exact length is already known the moment the outer loop reaches it, yet the brute force still grows it one character at a time.  
>   
> What is being ignored: the fact that row i's length, i, is available immediately, with no need to discover it through repeated printing.  
>   
> Can a row be built directly at its known length: yes, using a direct repeat operation that produces exactly i stars in one step.  
>   
> What does that save: the number of print calls drops from roughly n squared over 2, the total star count, down to just n, one per row.  
>   
> The core idea: for each row i, build a string of exactly i stars directly, then print it once.

For each row i, build a string of exactly i stars in one operation, using a direct repeat rather than appending characters one by one, then print that row with a single call. This cuts the number of print calls from roughly n squared down to just n, one per row.

---

## 9. Optimized Solution

For each row i, build the row directly at its known length using a repeat operation, then print it with a single call.

### Dry run for n = 4

| Row i | Built directly as | Why |
|---|---|---|
| 1 | "*" | A direct repeat of 1 star matches row 1's known length exactly. |
| 2 | "**" | Row 2's known length, 2, is used directly to build the row in one step. |
| 3 | "***" | Same direct construction, now at length 3. |
| 4 | "****" | The final row, built directly at its full known length, 4. |

![](../images/right-half-pyramid/1784643542517-341856703.png)

*Optimized flow: build each row directly by its known length, one print call per row*

**python**

```python
def right_half_pyramid(n):
    for i in range(1, n + 1):                # row i needs exactly i stars
        row = "*" * i                          # build the whole row in a single operation
        print(row)                             # one print call per row instead of per character


if __name__ == "__main__":
    right_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void rightHalfPyramid(int n) {
        for (int i = 1; i <= n; i++) {              // row i needs exactly i stars
            String row = "*".repeat(i);               // build the whole row in a single operation
            System.out.println(row);                  // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.rightHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void rightHalfPyramid(int n) {
    for (int i = 1; i <= n; i++) {              // row i needs exactly i stars
        string row(i, '*');                        // build the whole row in a single operation
        cout << row << "\n";                      // one print call per row instead of per character
    }
}

int main() {
    rightHalfPyramid(4);
    return 0;
}
```

### Why This Works

This works because a row's length is determined entirely by its row number, known before that row is ever built, so directly repeating the star character exactly i times for row i produces precisely the same visible row as printing i individual stars would, just without needing to actually count up to i one print call at a time. Since every row's construction only depends on its own row number, nothing from any other row needs to be referenced or reused.

| Case | What Happens | Result |
|---|---|---|
| Row i's length, i, is known before the row is built | A direct repeat operation constructs exactly i stars in one step | The row is correct immediately, with no incremental character-by-character construction |
| All n rows are built this way, one per outer loop iteration | Each row is printed once, immediately after being built | The full triangle appears correctly, with only n output calls instead of roughly n squared over 2 |

### Code walkthrough

- The row is built directly inside the outer loop, using i itself as the repeat count, so no separate length calculation or inner loop is needed at all.
- A direct repeat operation constructs the entire row of i stars in one step, rather than appending one star at a time as the row number grows.
- Each row is printed immediately after being built, one output call per row, rather than accumulating anything across rows at this stage.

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
| Build all 4 rows | "*", "**", "***", "****" | Each row is still built directly at its own known length, i, independent of the others. |
| Join with newlines | "*\n**\n***\n****" | Joining every row in advance assembles the complete pattern as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire triangle, regardless of how many rows it has. |

![](../images/right-half-pyramid/1784643544652-737872177.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def right_half_pyramid(n):
    rows = ["*" * i for i in range(1, n + 1)]  # build every row directly, one operation each
    print("\n".join(rows))                      # join every row and output the whole pattern at once


if __name__ == "__main__":
    right_half_pyramid(4)
```

**java**

```java
import java.util.*;

public class Main {
    void rightHalfPyramid(int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= n; i++) {
            sb.append("*".repeat(i));                  // build every row directly, one operation each
            if (i < n) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                      // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.rightHalfPyramid(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void rightHalfPyramid(int n) {
    string full;
    for (int i = 1; i <= n; i++) {
        full += string(i, '*');                     // build every row directly, one operation each
        if (i < n) {
            full += "\n";
        }
    }
    cout << full;                                  // output the whole pattern with a single call
}

int main() {
    rightHalfPyramid(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built directly at its own known length, i, exactly as in the optimized version, the only change is deferring output until every row exists.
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
| Brute force (print one star at a time) | O(n squared) output calls | O(1) extra | Rows must appear top to bottom, row i must contain exactly i stars | Correct, but issues far more output calls than the row lengths require. |
| Optimized (build each row directly by length, print n times) | O(n) output calls | O(n), for the current row being built | Rows must appear top to bottom, row i must contain exactly i stars | Good default answer, uses each row's known length directly instead of growing it character by character. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows must appear top to bottom, row i must contain exactly i stars | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

When a row length is already known ahead of time, there is no need to build it up one character at a time, it can be constructed directly in a single operation. And when the shape of every row is known in advance, all of the output work can be batched together, first at the row level and then, if useful, across the entire pattern at once.

### Common Mistakes

- Printing character by character even when the length of the row is already known before the inner loop starts.
- Miscounting the number of stars per row, an off by one error here is one of the most common mistakes in pattern problems.
- Forgetting the n = 0 edge case, where nothing at all should be printed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output, since there are no rows to build. |
| n = 1 | The smallest non-empty pyramid, a single row containing exactly one star. |

### Interview Tips

This pattern is often the very first building block for more elaborate shapes, like pyramids with spaces or diamonds, so being fluent with exactly how row i relates to i stars is worth internalizing before moving on to shapes that mix stars and spaces together.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid growing the row one character at a time"**, think: build each row directly using its already-known length, i.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join them with newlines, print once.  
> If the interviewer says **"why is this different from a solid square"**, think: here every row has a different, but still known in advance, length, rather than every row being identical.

### Interview Follow-up Questions

- Why is knowing a row's length in advance enough to avoid character-by-character construction?
- How would this change for a pyramid that also needs leading spaces to center each row?
- What is the total number of stars printed across all n rows, and how does that relate to the O(n squared) time complexity?
- Can you print this pattern in reverse, from n stars down to 1, using the same direct-length-construction idea?
- How would you adapt this approach if row lengths followed a different rule, like only even numbers?

### Pattern Connections

- Inverted pyramids and other patterns where each row's length is a simple, known function of the row number, reusing this same direct-construction idea.
- Any output problem where the size of a piece of work is known before that work begins, favoring direct construction over incremental growth.
- Other star and pattern printing problems in this same sheet division, which follow the identical known-length-construction to single-call optimization ladder.
- Precomputing sizes or lengths ahead of time in general, a common technique for avoiding repeated reallocation or incremental appends in performance sensitive code.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is the number of output operations: roughly O(n squared) individual calls in the brute force version, O(n) calls in the optimized version, and exactly one call in the further optimized version.

---

## 13. Final Summary

- **Pattern:** pattern printing where each row's length is known in advance, so it can be built directly instead of grown character by character, further batched into a single output call.
- **Core Idea:** row i always needs exactly i stars, a length known before that row is built, so a direct repeat operation constructs it in one step, and joining every row together allows the entire pattern to be produced with a single output call.
- **Time:** O(n squared) output calls for the brute force, O(n) for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row being built, O(n squared) to hold the entire joined pattern in the further optimized version.
- **Most Important Observation:** whenever a piece of output's exact size is known ahead of time, it should be constructed directly rather than grown incrementally.
- **Interview Difficulty:** easy to produce the correct shape; recognizing that row lengths are already known, and batching output calls accordingly, is what shows real efficiency awareness.
- **One line memory trick:** build each row directly at its known length, then batch every row into a single output call.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print a right half pyramid made of stars with n rows.

The pyramid is built row by row from top to bottom. Row i (counting rows from 1 at the top) contains exactly i star characters '*', written next to each other with no spaces between them. Every row starts at the left edge, with no leading spaces, so the left side of the shape is a straight vertical line and the right side grows by one star per row like a staircase. The first row therefore has 1 star and the last row has n stars, and the whole pattern uses 1 + 2 + ... + n = n * (n + 1) / 2 stars.

Do not print trailing spaces at the end of a row. If n is 0, the pyramid has no rows and nothing is printed.

Input format: a single line containing the integer n.

Output format: print n lines; line i contains i stars and nothing else.

## Examples

**Example 1**

```
Input:  n = 4
Output: *
**
***
****
```

There are 4 rows. Row 1 has 1 star, row 2 has 2 stars, row 3 has 3 stars and row 4 has 4 stars, all aligned to the left.
**Example 2**

```
Input:  n = 1
Output: *
```

A pyramid with one row is a single star.
**Example 3**

```
Input:  n = 3
Output: *
**
***
```

Three rows with 1, 2 and 3 stars.

## Constraints

- `0 <= n <= 100`

## Hints

<details><summary>Hint 1</summary>

Row i always contains exactly i stars, with no leading spaces.

</details>

<details><summary>Hint 2</summary>

Loop i from 1 to n, and print i stars on each iteration.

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
    // Print n rows, row i (1-indexed) containing i stars, left aligned.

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
        // Print n rows, row i (1-indexed) containing i stars, left aligned.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print n rows, row i (1-indexed) containing i stars, left aligned.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print n rows, row i (1-indexed) containing i stars, left aligned.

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

