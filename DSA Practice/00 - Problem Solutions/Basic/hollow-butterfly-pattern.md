# Hollow Butterfly Pattern

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: per-cell wing-and-edge checks versus building one hollow wing directly and reusing it on both sides, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/hollow-butterfly-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/hollow-butterfly-pattern

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print a butterfly shape with 2n minus 1 rows, where each of the two wings is hollow, only its own two edges are stars, growing toward each other until they meet at the widest row, then shrinking apart again.

![](../images/hollow-butterfly-pattern/1784793096910-499919357.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a hollow butterfly, 2n minus 1 rows, every row exactly 2n characters wide, split into a hollow left wing of width m, a gap of 2 times n minus m spaces, and the exact same hollow wing reused on the right, where m is that row's distance from the nearer tip. |
| Input | n, a non-negative integer. |
| Output | Printed text: 2n minus 1 rows, each exactly 2n characters wide, two hollow wings meeting at the widest row; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and every row must be exactly 2n characters wide, split into a hollow left wing, a gap, and the identical hollow wing on the right. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern printing that combines the hollow, edge only region idea from the hollow pyramid with the distance-based two-wing structure from the butterfly, plus a new insight, both wings are always identical, so only one ever needs to be built. |
| Difficulty | Intermediate |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing that a wing here is hollow rather than solid, exactly like the hollow pyramid's ordinary rows, and that since both wings share the exact same shape, building one and reusing it saves duplicated work within a single row. |

---

## 3. Understand the Problem

Given a positive integer **n**, print a butterfly shape with 2n minus 1 rows, where each of the two wings is hollow, only its own two edges are stars, growing toward each other until they meet at the widest row, then shrinking apart again.

> **Analogy: Butterfly Wings Made of Wire**
> 
> This is the same butterfly seen earlier, except every wing is now only its outline, bent from thin wire rather than filled in solid. Each wing still grows and shrinks exactly as before, but only its outer tip and its inner edge, closest to the body, are ever solid, everything between them is open space.

![](../images/hollow-butterfly-pattern/1784647213707-353359264.png)

*Each wing is hollow, only its outer tip and its inner edge are stars*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | *      * | m is 1, each wing is a single star, too narrow to hollow out, separated by the largest gap, 6. |
| Row 2 | **    ** | m is 2, each wing is 2 stars with no room for an interior, separated by a gap of 4. |
| Row 3 | * *  * * | m is 3, each wing is now wide enough to hollow out, a star, one hollow space, a star. |
| Row 4 | *  **  * | m is 4, the widest row, each wing is a star, two hollow spaces, a star, and the two wings now sit directly next to each other with no gap. |
| Row 5 | * *  * * | m is 3 again, measured from the bottom tip, matching row 3. |
| Row 6 | **    ** | m is 2, narrowing back toward the bottom tip. |
| Row 7 | *      * | m is 1, the final row, matching row 1. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

With n = 1, both wings collapse into a single touching star, too narrow to hollow out.

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

This shape looks unfamiliar, but it is worth checking how much of it decomposes directly into ideas already used earlier in this division.

> 💡 **How Should We Think?**
> 
> Observation 1: The distance measurement, m equal to min of r and 2n minus r, and the fixed total row width, 2n, are exactly the same ideas already used for the solid butterfly.  
>   
> Observation 2: What changes is that each wing is now hollow, only its outer tip and its inner edge are stars, exactly the same edge only construction already used for the hollow pyramid's ordinary rows, just applied to a wing instead of a full triangle side.  
>   
> Observation 3: Testing a small example, n equal to 4, shows the left wing and the right wing are always exactly the same string, for any given row, since both are built from the exact same m.  
>   
> Observation 4: That means there is no need to construct the right wing separately at all, building one hollow wing string once and reusing it directly on both sides of the gap produces the correct row.

Recognizing that the two halves of a row are literally identical, not just similarly shaped, is what turns "build two hollow wings" into "build one hollow wing and place it twice".

---

## 6. Brute Force Solution

For every row, first work out its distance from the nearer tip, then check every one of the 2n columns individually, deciding whether that position falls inside the left wing, the right wing, or the gap between them, and for either wing, whether it lands on that wing's own edge.

### Step by step algorithm

- Loop over every row r, from 1 to 2n minus 1.
- Compute m, the distance of this row from whichever tip is closer.
- Check every one of the 2n columns for this row.
- If the column falls inside the left wing, print a star only at its first or last position, a space otherwise.
- If the column falls inside the right wing, apply the same edge only rule to that wing.
- Otherwise print a space, the gap between the two wings.

![](../images/hollow-butterfly-pattern/1784647215590-496967201.png)

*Brute force flow: find the distance from the nearest tip, then check wing membership and edge position*

**python**

```python
def hollow_butterfly(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top tip to bottom tip
        m = min(r, 2 * n - r)                     # this row's distance from the nearest tip
        for j in range(2 * n):                      # every row uses the same total width, 2n
            if j < m:
                k = j                                 # position inside the left wing
                print("*" if k == 0 or k == m - 1 else " ", end="")
            elif j >= 2 * n - m:
                k = j - (2 * n - m)                    # position inside the right wing
                print("*" if k == 0 or k == m - 1 else " ", end="")
            else:
                print(" ", end="")                     # the gap between the two wings
        print()                                    # move to the next line after the row


if __name__ == "__main__":
    hollow_butterfly(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hollowButterfly(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest tip
            for (int j = 0; j < 2 * n; j++) {             // every row uses the same total width, 2n
                if (j < m) {
                    int k = j;                               // position inside the left wing
                    System.out.print(k == 0 || k == m - 1 ? "*" : " ");
                } else if (j >= 2 * n - m) {
                    int k = j - (2 * n - m);                 // position inside the right wing
                    System.out.print(k == 0 || k == m - 1 ? "*" : " ");
                } else {
                    System.out.print(" ");                    // the gap between the two wings
                }
            }
            System.out.println();                          // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hollowButterfly(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hollowButterfly(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest tip
        for (int j = 0; j < 2 * n; j++) {             // every row uses the same total width, 2n
            if (j < m) {
                int k = j;                               // position inside the left wing
                cout << (k == 0 || k == m - 1 ? "*" : " ");
            } else if (j >= 2 * n - m) {
                int k = j - (2 * n - m);                 // position inside the right wing
                cout << (k == 0 || k == m - 1 ? "*" : " ");
            } else {
                cout << " ";                              // the gap between the two wings
            }
        }
        cout << "\n";                                 // move to the next line after the row
    }
}

int main() {
    hollowButterfly(4);
    return 0;
}
```

### Why the code is written this way

- m is computed once per row exactly as with the solid butterfly, folding both the widening and narrowing halves into one shared distance value.
- The edge check, k equal to 0 or k equal to m minus 1, is applied separately inside both the left wing branch and the right wing branch, even though the two wings are always built from the exact same m and therefore always produce the exact same shape.
- The inner loop still checks each of the 2n columns one at a time, printing a single character per iteration, which is exactly the inefficiency the optimized version removes.

---

## 7. Analyze the Brute Force

This is correct, since every column in every row is checked against wing membership and, within a wing, against the edge condition, before deciding what to print.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since every row checks a fixed 2n columns and there are proportional to n such rows.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** once the wing size m for a row is known, checking every position inside each wing individually adds nothing, since only the first and last position of a wing ever hold a star. The entire hollow wing shape can instead be built directly in one operation, and reused for both sides, since the two wings are always identical to each other.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: the same edge check is derived independently for the left wing and again for the right wing, even though both wings always share the exact same m and therefore the exact same shape.  
>   
> What stays the same as two earlier problems: the distance measurement and fixed total width from the butterfly, and the hollow edge only construction from the hollow pyramid.  
>   
> What is genuinely new here: since both wings are always identical, building the hollow wing string a single time and placing it on both sides removes the duplicated construction entirely, not just the duplicated per column checking.  
>   
> Can the same direct-construction technique be reused unchanged: yes, a star, a gap of spaces, and a star, or just a single star when m is 1 or 2, builds the one hollow wing needed.  
>   
> The core idea: compute m once per row, build a single hollow wing string from it, then reuse that same string on both sides of the gap.

For each row, compute its distance from the nearer tip once, then build a single hollow wing string directly, either a lone star when the wing is only one star wide, or a star, a gap of spaces, and a star otherwise. Since both wings are always identical, that same wing string can be reused on both sides of the middle gap.

---

## 9. Optimized Solution

For each row, compute its distance from the nearer tip once, build a single hollow wing string, and reuse it directly on both sides of the gap.

### Dry run for n = 4

| Row r | Distance m | Wing built as | Full row | Why |
|---|---|---|---|---|
| 1 | 1 | "*" | "*      *" | A width 1 wing has no interior, so it is just a single star, reused on both sides. |
| 2 | 2 | "**" | "**    **" | A width 2 wing also has no room for an interior, two adjacent stars. |
| 3 | 3 | "* *" | "* *  * *" | A width 3 wing now has room to hollow out, a star, one space, a star. |
| 4 | 4 | "*  *" | "*  **  *" | The widest row, each wing hollow with two interior spaces, and the two wings now sit directly next to each other. |

![](../images/hollow-butterfly-pattern/1784647217114-519695595.png)

*Optimized flow: find the distance from the nearest tip, build one hollow wing and reuse it*

**python**

```python
def hollow_butterfly(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top tip to bottom tip
        m = min(r, 2 * n - r)                     # this row's distance from the nearest tip
        wing = "*" if m == 1 else "*" + " " * (m - 2) + "*"  # a hollow wing, reused on both sides
        gap = 2 * (n - m)
        row = wing + " " * gap + wing               # both wings and the gap, built directly
        print(row)                               # one print call per row instead of per character


if __name__ == "__main__":
    hollow_butterfly(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hollowButterfly(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest tip
            String wing = m == 1 ? "*" : "*" + " ".repeat(m - 2) + "*";  // hollow wing, reused on both sides
            int gap = 2 * (n - m);
            String row = wing + " ".repeat(gap) + wing;    // both wings and the gap, built directly
            System.out.println(row);                       // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hollowButterfly(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hollowButterfly(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top tip to bottom tip
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest tip
        string wing = m == 1 ? "*" : "*" + string(m - 2, ' ') + "*";  // hollow wing, reused on both sides
        int gap = 2 * (n - m);
        string row = wing + string(gap, ' ') + wing;    // both wings and the gap, built directly
        cout << row << "\n";                          // one print call per row instead of per character
    }
}

int main() {
    hollowButterfly(4);
    return 0;
}
```

### Why This Works

This works because m, exactly as with the solid butterfly, correctly measures every row's distance from the nearer tip and determines the width of each wing, and because that same m is used for both the left and right wing, the two are always guaranteed to be identical strings; building one hollow wing, either a single star or a star-gap-star construction, and placing it directly on both sides of the gap produces the correct row, with the special width 1 or 2 case naturally avoiding any attempt to hollow out an interior that does not exist.

| Case | What Happens | Result |
|---|---|---|
| The wing width m is 1 or 2 | The wing is built directly as m stars with no interior gap construction attempted | The narrowest rows, at both tips, are correct immediately |
| The wing width m is 3 or greater | The wing is built by concatenating a star, an m minus 2 space gap, and a star | Every wing, on both sides, shows only its two edges, and the identical wing string is placed on both sides without being rebuilt |

### Code walkthrough

- m is computed once per row as the minimum of r and 2n minus r, exactly the same distance measurement already used for the solid butterfly.
- A single hollow wing string is built from m, either a lone star or a star-gap-star construction, reusing the hollow pyramid's ordinary-row logic but applied to a wing of width m instead of a full pyramid row.
- That one wing string is placed on both sides of the gap by simple concatenation, wing plus gap plus the same wing again, rather than being derived twice.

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
| Build all 7 rows | "*      *", "**    **", "* *  * *", "*  **  *", "* *  * *", "**    **", "*      *" | Each row is still built directly from its own m and single reused wing string, independent of the others. |
| Join with newlines | All 7 rows joined into one string | Joining every row in advance assembles the complete hollow butterfly as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire hollow butterfly, regardless of how many rows it has. |

![](../images/hollow-butterfly-pattern/1784647218599-549255188.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def hollow_butterfly(n):
    total_rows = 2 * n - 1
    rows = []
    for r in range(1, total_rows + 1):
        m = min(r, 2 * n - r)
        wing = "*" if m == 1 else "*" + " " * (m - 2) + "*"
        gap = 2 * (n - m)
        rows.append(wing + " " * gap + wing)         # build every row directly, one operation each
    print("\n".join(rows))                        # join every row and output the whole pattern at once


if __name__ == "__main__":
    hollow_butterfly(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hollowButterfly(int n) {
        int totalRows = 2 * n - 1;
        StringBuilder sb = new StringBuilder();
        for (int r = 1; r <= totalRows; r++) {
            int m = Math.min(r, 2 * n - r);
            String wing = m == 1 ? "*" : "*" + " ".repeat(m - 2) + "*";
            int gap = 2 * (n - m);
            sb.append(wing).append(" ".repeat(gap)).append(wing);  // build every row directly
            if (r < totalRows) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                          // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hollowButterfly(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hollowButterfly(int n) {
    int totalRows = 2 * n - 1;
    string full;
    for (int r = 1; r <= totalRows; r++) {
        int m = min(r, 2 * n - r);
        string wing = m == 1 ? "*" : "*" + string(m - 2, ' ') + "*";
        int gap = 2 * (n - m);
        full += wing + string(gap, ' ') + wing;         // build every row directly
        if (r < totalRows) {
            full += "\n";
        }
    }
    cout << full;                                     // output the whole pattern with a single call
}

int main() {
    hollowButterfly(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built from its own m and single reused wing string, exactly as in the optimized version, the only change is collecting each finished row instead of printing it immediately.
- Joining all 2n minus 1 rows with newline characters assembles the complete hollow butterfly as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole shape, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check wing membership and edge position per cell) | O(n squared) checks | O(1) extra | Rows top to bottom, every row exactly 2n wide, both wings hollow except their edges | Correct, but derives the same wing shape twice per row instead of once. |
| Optimized (build one hollow wing, reuse on both sides, print per row) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, every row exactly 2n wide, both wings hollow except their edges | Good default answer, builds each row's wing shape exactly once and reuses it. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, every row exactly 2n wide, both wings hollow except their edges | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

This shape combines the hollow, edge only region idea from the hollow pyramid with the two-wings-and-a-gap structure from the butterfly. Recognizing that both wings are always identical to each other is what allows one hollow wing string to be built once and reused, rather than being derived separately for each side.

### Common Mistakes

- Forgetting that a wing of width 1 or 2 has no interior to hollow out, and would produce an empty or incorrect string if the general formula is applied blindly.
- Building the left and right wings as if they were different shapes, when they are always exactly the same string.
- Getting the gap formula wrong, it should be 2 times n minus m, the same as the solid butterfly.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output. |
| n = 1 | The two wings collapse into a single touching star, too narrow to hollow out. |

### Interview Tips

Explicitly noting which earlier idea each part of a new shape borrows from, here the hollow edge rule from one problem and the two-wing structure from another, shows a clear ability to decompose an unfamiliar shape into pieces that have already been solved.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"are the two wings really different"**, think: no, they are always identical for a given row, build one and reuse it.  
> If the interviewer says **"how is this related to the hollow pyramid"**, think: the same edge only construction, just applied to a wing of width m instead of a full pyramid row.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join with newlines, print once.

### Interview Follow-up Questions

- Why does recognizing that both wings are identical save more than just per column checks?
- How would you adapt this to a butterfly where each wing has a double thick hollow edge instead of a single thick one?
- Can you combine this hollow butterfly with the hollow diamond to explore other combinations of hollow-edge and multi-region shapes?
- What is the total star count in this hollow butterfly, and how much less is it than the solid butterfly of the same size?
- How would you print only the top half of this hollow butterfly, stopping at the widest row?

### Pattern Connections

- The solid butterfly, whose distance measurement and fixed total row width are reused here unchanged.
- The hollow pyramid, whose edge only row construction is reused here for a single wing instead of a full pyramid row.
- The hollow hourglass pattern later in this division, which applies this same reused-hollow-region idea to the hourglass's inverted growth direction.
- Any shape built from two or more regions that are always identical to each other, where building one and reusing it avoids duplicated construction work.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: per cell wing and edge checks in the brute force version, one hollow wing built once and reused per row in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** pattern printing that combines the hollow, edge only region idea from the hollow pyramid with the distance-based two-wing structure from the butterfly, plus a new insight, both wings are always identical, so only one ever needs to be built.
- **Core Idea:** compute m, a row's distance from the nearer tip, exactly as with the butterfly, build a single hollow wing string from it, either a lone star or a star-gap-star construction, then reuse that exact same string on both sides of the gap.
- **Time:** O(n squared) checks for the brute force, O(n) output calls for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** when two regions in the same row are always identical to each other, build one and reuse it rather than deriving both separately.
- **Interview Difficulty:** easy to produce the correct shape by adapting the butterfly; explicitly noting the wing-reuse opportunity is what shows real pattern recognition.
- **One line memory trick:** hollow pyramid's edge rule applied to a wing, butterfly's distance measurement, build one wing and reuse it twice.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print a hollow butterfly made of stars (*) and spaces.

The figure has 2*n - 1 rows. Number the rows r = 1, 2, ..., 2*n - 1 from top to bottom and let m = min(r, 2*n - r) be the row's distance from the nearer tip, so m is 1 on the first and the last row and n on the middle row. Each row is made of three parts placed side by side:
- a left wing of width m,
- a gap of 2*(n - m) spaces,
- a right wing that is identical to the left wing.

A wing of width m is hollow: its first and last characters are stars and every character between them is a space. A wing of width 1 is a single star and a wing of width 2 is two stars. The two wings and the gap always add up to 2*n characters, so every row is exactly 2*n characters wide and both starts and ends with a star (there are no leading or trailing spaces). On the middle row the gap is empty and the two wings touch.

If n is 0 the figure is empty and nothing is printed.

Input format: a single integer n.

Output format: print the 2*n - 1 rows of the butterfly from top to bottom, one row per line.

## Examples

**Example 1**

```
Input:  n = 4
Output: *      *
**    **
* *  * *
*  **  *
* *  * *
**    **
*      *
```

There are 7 rows and each row is 8 characters wide.
Row 1 (m = 1): wing "*", 6 spaces, wing "*".
Row 2 (m = 2): wing "**", 4 spaces, wing "**".
Row 3 (m = 3): wing "* *", 2 spaces, wing "* *".
Row 4 (m = 4): wing "*  *" twice with no gap, giving "*  **  *".
Rows 5 to 7 repeat rows 3, 2 and 1.
**Example 2**

```
Input:  n = 1
Output: **
```

A single row with m = 1: two wings of one star each and a gap of 0 spaces.
**Example 3**

```
Input:  n = 2
Output: *  *
****
*  *
```

Rows 1 and 3 have m = 1 (a star, 2 spaces, a star). Row 2 has m = 2, so two wings "**" touch with no gap.

## Constraints

- `0 <= n <= 50`

## Hints

<details><summary>Hint 1</summary>

This combines the hollow, edges-only region idea from the hollow pyramid with the two-wing structure from the plain butterfly.

</details>

<details><summary>Hint 2</summary>

Since both wings are always identical in a butterfly shape, build the hollow wing string once per row and reuse it on both the left and right.

</details>

<details><summary>Hint 3</summary>

A wing of width 1 is just a single star, since there is no interior to hollow out yet; only wings of width 2 or more need a hollow middle.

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
    // Print a hollow butterfly of (2*n - 1) rows, each exactly 2*n characters
    // wide: a hollow left wing of width m, a gap of 2*(n - m) spaces, and the
    // exact same hollow wing reused on the right, where m is that row's
    // distance from the nearer tip.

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
        // Print a hollow butterfly of (2*n - 1) rows, each exactly 2*n characters
        // wide: a hollow left wing of width m, a gap of 2*(n - m) spaces, and the
        // exact same hollow wing reused on the right, where m is that row's
        // distance from the nearer tip.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print a hollow butterfly of (2*n - 1) rows, each exactly 2*n characters
    # wide: a hollow left wing of width m, a gap of 2*(n - m) spaces, and the
    # exact same hollow wing reused on the right, where m is that row's
    # distance from the nearer tip.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print a hollow butterfly of (2*n - 1) rows, each exactly 2*n characters
// wide: a hollow left wing of width m, a gap of 2*(n - m) spaces, and the
// exact same hollow wing reused on the right, where m is that row's
// distance from the nearer tip.

```

## Sample test cases

**Test 1**

Input:

```
4
```

Expected output:

```
*      *
**    **
* *  * *
*  **  *
* *  * *
**    **
*      *
```
**Test 2**

Input:

```
1
```

Expected output:

```
**
```
**Test 3**

Input:

```
2
```

Expected output:

```
*  *
****
*  *
```

