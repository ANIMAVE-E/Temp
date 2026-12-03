# Square Star Pattern

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: per-character printing versus building and reusing a single row, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/square-star-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/square-star-pattern

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print a solid square made of stars, with n rows and n columns.

![](../images/square-star-pattern/1784754985381-358402470.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a solid square of stars, n rows and n columns, every position filled. |
| Input | n, a non-negative integer. |
| Output | Printed text (or a returned string): n rows of n stars each; nothing at all when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom and characters left to right within each row, this ordering is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern printing: reducing per-character output calls to per-row calls, then to a single call for the whole pattern, by recognizing every row of a solid square is identical. |
| Difficulty | Beginner |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing that total characters printed is fixed by the shape, and the real optimization lever is how many output operations are used, not changing the underlying complexity class. |

---

## 3. Understand the Problem

Given a positive integer **n**, print a solid square made of stars, with exactly **n rows and n columns**, every position filled with a star character.

> **Analogy: Tiling a Floor**
> 
> Picture tiling a perfectly square floor with n rows and n columns of identical star shaped tiles. Every single tile is the same, so once one row of tiles is laid down, the remaining rows are just that same row repeated, no new tile design is needed for the rest of the floor.

![](../images/square-star-pattern/1784643425625-573547286.png)

*An n by n grid where every single cell is a star*

---

## 4. Understand with Examples

### Example: n = 3

| Row | Output | Why |
|---|---|---|
| Row 1 | *** | Every row of a solid n by n square is completely identical, all stars, since nothing varies by row. |
| Row 2 | *** | Same reasoning applies to every subsequent row. |
| Row 3 | *** | And once more for the final row. |

### Example: n = 1

| Row | Output | Why |
|---|---|---|
| Row 1 | * | With n equal to 1, the single row is just one star, the smallest possible square. |

A single row with a single star, the smallest possible square.

### Edge case: n = 0

No rows and no columns, so nothing is printed at all, an empty pattern.

---

## 5. How Should We Think?

Before writing any code, it helps to reason about what genuinely varies between different solutions here.

> 💡 **How Should We Think?**
> 
> Observation 1: A solid n by n square has n times n characters total, and that total is completely fixed by the shape itself, no algorithm can print fewer characters than that.  
>   
> Observation 2: What genuinely differs between solutions is not how many characters are produced, but how many separate output operations are used to produce them.  
>   
> Observation 3: Since every row of a solid square is exactly identical, all stars, there is no reason to rebuild that row's characters one at a time for every single row.  
>   
> Observation 4: Taking this further, since all n rows are also identical to each other, there is no reason to issue a separate output call per row either, every row can be joined together and printed with one single call for the whole pattern.

That reasoning alone already reframes the entire problem: not "how do I print fewer characters" but "how do I print this fixed number of characters using fewer operations."

---

## 6. Brute Force Solution

The most direct approach uses two nested loops, an outer loop for each row and an inner loop for each column, printing a single star character one at a time.

### Step by step algorithm

- Loop over each of the n rows.
- Inside that, loop over each of the n columns.
- Print a single star for every column position, one print call per character.
- After finishing a row, move to the next line.

![](../images/square-star-pattern/1784643427780-159661212.png)

*Brute force flow: print one star at a time, one call per character*

**python**

```python
def square_pattern(n):
    for i in range(n):                     # one iteration per row
        for j in range(n):                  # one iteration per column
            print("*", end="")                # print a single star, one call per character
        print()                             # move to the next line after the row


if __name__ == "__main__":
    square_pattern(3)
```

**java**

```java
import java.util.*;

public class Main {
    void squarePattern(int n) {
        for (int i = 0; i < n; i++) {              // one iteration per row
            for (int j = 0; j < n; j++) {           // one iteration per column
                System.out.print("*");                // print a single star, one call per character
            }
            System.out.println();                  // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.squarePattern(3);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void squarePattern(int n) {
    for (int i = 0; i < n; i++) {              // one iteration per row
        for (int j = 0; j < n; j++) {           // one iteration per column
            cout << "*";                          // print a single star, one call per character
        }
        cout << "\n";                           // move to the next line after the row
    }
}

int main() {
    squarePattern(3);
    return 0;
}
```

### Why the code is written this way

- Two separate loop variables, one for rows and one for columns, are used specifically because a solid square genuinely has two independent dimensions to walk through, even though both happen to run for exactly n iterations here.
- A single star is printed per innermost iteration, deliberately the smallest possible unit of output, so the true cost of one-output-call-per-character is fully visible in this version before anything gets optimized away.
- The line break is printed once per row, outside the inner loop, since a row's stars must all appear on the same line before moving to the next one.

---

## 7. Analyze the Brute Force

This produces the correct n by n square, since every one of the n times n positions is visited and printed.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) individual print calls, one for every character in the output.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** issuing one print call per character means n squared separate output operations, and every one of those calls carries its own overhead. Since every row of this particular pattern looks exactly the same, that row can be built once and reused, instead of being reconstructed character by character on every single row.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why printing one star at a time works but is wasteful: it issues n times n separate output calls to produce a shape where every single row looks exactly the same.  
>   
> What is being rebuilt unnecessarily: the exact same row of n stars, character by character, on every single one of the n rows, when nothing about that row ever changes.  
>   
> Can the repeated row be built just once: yes, using a direct repeat operation, no character-by-character construction needed at all.  
>   
> What does reusing it buy: the number of output calls drops from n times n down to just n, one per row, since the same built row string can be printed again and again.  
>   
> The core idea: build the row of stars once, then print that same string n times.

Build one row of n stars in a single operation, using a direct repeat rather than appending one character at a time. Since every row of a solid square is identical, that one row string can be printed n times, cutting the number of print calls from n squared down to just n, one per row.

---

## 9. Optimized Solution

Build the row of n stars once, using a direct repeat operation, then print that same row string n times, once per row of the square.

### Dry run for n = 3

| Step | Result | Why |
|---|---|---|
| Build the row once | "***" | A direct repeat operation constructs the entire row in a single step, no character-by-character loop needed. |
| Print it 3 times | "***" printed on 3 separate lines | Since every row is identical, the same built string is simply printed again for each of the 3 rows. |

![](../images/square-star-pattern/1784643429649-340442053.png)

*Optimized flow: build the row once, reuse it for every row*

**python**

```python
def square_pattern(n):
    row = "*" * n                           # build one full row of stars in a single operation
    for i in range(n):                       # every row is identical, so reuse it directly
        print(row)                             # one print call per row instead of per character


if __name__ == "__main__":
    square_pattern(3)
```

**java**

```java
import java.util.*;

public class Main {
    void squarePattern(int n) {
        StringBuilder sb = new StringBuilder();
        for (int j = 0; j < n; j++) {
            sb.append('*');                        // build one full row of stars in a single pass
        }
        String row = sb.toString();
        for (int i = 0; i < n; i++) {              // every row is identical, so reuse it directly
            System.out.println(row);                 // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.squarePattern(3);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void squarePattern(int n) {
    string row(n, '*');                       // build one full row of stars in a single operation
    for (int i = 0; i < n; i++) {              // every row is identical, so reuse it directly
        cout << row << "\n";                     // one print call per row instead of per character
    }
}

int main() {
    squarePattern(3);
    return 0;
}
```

### Why This Works

This works because every row of a solid n by n square is exactly identical, there is no row-specific information that needs to be recomputed, so building the row string once and printing it n times produces exactly the same visible output as building and printing each row independently, just with far fewer underlying operations. The total number of characters printed is unchanged, still n times n, only the number of separate operations needed to produce them has dropped.

| Case | What Happens | Result |
|---|---|---|
| Row is built once, before any printing begins | A single string of n stars is constructed one time only | That same string reference is reused for every row, with zero rebuilding cost |
| The same row string is printed n times in a loop | Each print call outputs an identical, already-built row | The full square appears correctly, with only n output calls instead of n times n |

### Code walkthrough

- The row string is built completely before the printing loop begins, deliberately separating "construct the repeated piece" from "output it repeatedly," so the construction work is never repeated.
- A direct repeat operation builds the entire row in one operation, rather than appending one star at a time in a loop.
- The printing loop now only ever does one thing, print the same already-built row, once per row of the square, with no per-character work left inside it at all.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) characters are still produced, since that is the size of the output, but only O(n) print calls are made rather than O(n squared).  
> **Space:** O(n), for the single row string that gets reused.

---

## 10. Further Optimization: A Single Output Call

The row is already being reused n times, so instead of issuing n separate print calls, all n copies of that row can be joined together with newline characters into one complete string, and the entire pattern can be output with a **single** call.

### Dry run for n = 3

| Step | Result | Why |
|---|---|---|
| Build the row once | "***" | Same single-operation row construction as the optimized version. |
| Join 3 copies with newlines | "***\n***\n***" | Joining every row together in advance builds the entire pattern as one string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the whole square, regardless of how many rows it has. |

![](../images/square-star-pattern/1784643431377-894318057.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def square_pattern(n):
    row = "*" * n                           # build one full row of stars in a single operation
    full_pattern = "\n".join([row] * n)      # stack n copies of that row into the final pattern
    print(full_pattern)                     # a single call outputs the entire pattern at once


if __name__ == "__main__":
    square_pattern(3)
```

**java**

```java
import java.util.*;

public class Main {
    void squarePattern(int n) {
        String row = "*".repeat(n);                // build one full row of stars in a single operation
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < n; i++) {
            sb.append(row);
            if (i < n - 1) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                    // a single call outputs the entire pattern at once
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.squarePattern(3);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void squarePattern(int n) {
    string row(n, '*');                        // build one full row of stars in a single operation
    string full;
    for (int i = 0; i < n; i++) {
        full += row;
        if (i < n - 1) {
            full += "\n";
        }
    }
    cout << full;                                // a single call outputs the entire pattern at once
}

int main() {
    squarePattern(3);
    return 0;
}
```

### Code walkthrough

- Joining n copies of the row with newline characters between them builds the entire pattern as one single string, before any output call happens at all.
- A single output call at the very end is what reduces the operation count from n calls down to exactly 1, regardless of how large n is.
- This trades increased memory, the full pattern must be held as one string, for the fewest possible number of output operations, a deliberate space-for-call-count tradeoff, not a reduction in total characters produced.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold the entire joined pattern before the single output call. This trades some memory for the fewest possible number of output calls, exactly one, regardless of how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (print one star at a time) | O(n squared) output calls | O(1) extra | Rows must appear top to bottom, characters left to right within each row | Correct, but issues far more output calls than necessary; expect a follow up asking to reduce them. |
| Optimized (build row once, print n times) | O(n) output calls | O(n), for the single reused row | Rows must appear top to bottom, characters left to right within each row | Good default answer, a real reduction in operation count with minimal extra memory. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows must appear top to bottom, characters left to right within each row | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

Pattern printing problems are rarely about changing how many characters get produced, that total is fixed by the shape itself. The real optimization lever is **how the output work is organized**: replacing many small per-character operations with fewer, larger ones, first at the row level, then, when possible, across the entire pattern at once.

### Common Mistakes

- Rebuilding a row from scratch on every iteration even when that row never changes.
- Assuming that fewer print calls always means asymptotically less total work, the total characters produced still depend on the shape being printed.
- Forgetting the n = 0 edge case, where nothing at all should be printed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output at all, since there are no rows or columns to fill. |
| n = 1 | The smallest non-empty square, a single row containing a single star. |

### Interview Tips

When a pattern has repeated or symmetric rows, pointing out that repetition out loud, and building the repeated piece only once, is a simple detail that shows real attention to how the code actually executes, not just whether it produces the right shape.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you reduce the number of print calls"**, think: build the repeated row once, then reuse it instead of rebuilding it.  
> If the interviewer says **"can you do this in a single output call"**, think: join every row together into one string first, then print once.  
> If the interviewer says **"does this change the time complexity"**, think: no, the total characters printed are always n squared, only the number of output operations changes.

### Interview Follow-up Questions

- Why doesn't reducing the number of print calls change the problem's underlying time complexity?
- How would this approach change for a pattern where rows are not all identical, like a triangle?
- What is the tradeoff being made in the further optimized, single-call version, and when might it not be worth it?
- Can you print this pattern using a single nested loop with no helper row variable at all, and would that be better or worse?
- How would you adapt this row-reuse idea to a 3D version of this pattern, printed layer by layer?

### Pattern Connections

- Any pattern printing problem with repeated or symmetric rows, columns, or regions, where the repeated piece can be built once and reused, the same idea as this problem's optimized version.
- Batching output operations in general, a real world performance concern whenever many small writes, to a console, a file, or a network socket, can be combined into fewer, larger ones.
- String building patterns, where appending piece by piece in a loop is often replaced with a single, larger construction operation for better performance.
- Other star and pattern printing problems in this same sheet division, which follow this identical brute-force to per-row to single-call optimization ladder.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) characters, since that is fixed by the shape itself. What changes is the number of output operations: O(n squared) individual calls in the brute force version, O(n) calls in the optimized version, and exactly one call in the further optimized version.

---

## 13. Final Summary

- **Pattern:** pattern printing where reducing per-character output calls to per-row, then to a single call for the whole pattern, is the real optimization lever, not the total character count.
- **Core Idea:** every row of a solid square is identical, so building that row once and reusing it n times cuts output calls from n squared to n, and joining all rows into a single string cuts that further down to exactly one call.
- **Time:** O(n squared) output calls for the brute force, O(n) for the optimized version, O(1) for the further optimized version; total characters printed are always n squared.
- **Space:** O(1) extra for the brute force, O(n) for the reused row, O(n squared) to hold the entire joined pattern in the further optimized version.
- **Most Important Observation:** pattern printing problems rarely change how much gets printed, the real skill is recognizing repetition and reducing how many separate operations produce that fixed amount of output.
- **Interview Difficulty:** easy to produce the correct shape; recognizing and eliminating repeated work at the row level, then at the whole-pattern level, is what shows real attention to execution efficiency.
- **One line memory trick:** build the repeated row once, then batch every row into a single output call.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print a solid square of stars with n rows and n columns.

Every row of the square contains exactly n star characters (*) written next to each other with no spaces between them, and there are exactly n such rows. Each row is printed on its own line, so the output forms an n x n block of stars.

This is a basic pattern printing exercise: use one loop for the rows and, inside it, a second loop (or a repeated string) that prints n stars before moving to the next line. If n is 0 the square is empty and nothing is printed.

Input format: A single line containing the integer n.

Output format: Print n lines. Each line contains exactly n * characters and nothing else.

## Examples

**Example 1**

```
Input:  n = 4
Output: ****
****
****
****
```

There are 4 rows and each row has 4 stars, giving a 4 x 4 square.
**Example 2**

```
Input:  n = 1
Output: *
```

A 1 x 1 square is a single star.
**Example 3**

```
Input:  n = 2
Output: **
**
```

Two rows of two stars each.

## Constraints

- `0 <= n <= 100`

## Hints

<details><summary>Hint 1</summary>

Every row of this pattern looks identical: n stars in a row.

</details>

<details><summary>Hint 2</summary>

You can build one row's worth of stars once and print it n times, or use a nested loop where the inner loop always runs exactly n times.

</details>

<details><summary>Hint 3</summary>

Handle n = 0 by printing nothing at all, not an empty line.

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
    // Print an n x n square of stars, one row per line.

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
        // Print an n x n square of stars, one row per line.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print an n x n square of stars, one row per line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print an n x n square of stars, one row per line.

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
****
****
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
**
**
```

