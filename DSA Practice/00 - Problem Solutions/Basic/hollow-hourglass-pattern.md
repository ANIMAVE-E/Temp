# Hollow Hourglass Pattern

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: pattern-printing, loops · Category: Basic

> Brute force to optimized: gap-rim-edge per-cell checks versus classifying each row once and building its star region directly, then batching the whole pattern into one output call.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/hollow-hourglass-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/hollow-hourglass-pattern

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print an hourglass shape with 2n minus 1 rows, where the very top and bottom rows are completely solid, and every row in between is hollow, only its two edges are stars, narrowing down to a single star in the exact middle.

![](../images/hollow-hourglass-pattern/1784793232806-360493957.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print a hollow hourglass, 2n minus 1 rows, where the top row and the bottom row are completely solid, and every row between them is hollow at width 2 times n minus m, plus 1, with only its two edges filled in, m being that row's distance from the nearer edge. |
| Input | n, a non-negative integer. |
| Output | Printed text: 2n minus 1 rows, solid at the very top and bottom, hollow everywhere in between, pinched to a single star in the middle; nothing when n is 0. |
| Constraints | 0 <= n <= 100, the typical range for these pattern printing problems. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, the very first and very last rows must be completely solid, and every other row must be hollow with only its two edges filled in. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Hollow shape printing that combines the special solid-row idea from the hollow pyramid with the plain hourglass's growing gap and shrinking star count, except the special solid row now appears at BOTH extremes instead of only one. |
| Difficulty | Intermediate |
| Tags | Pattern Printing, Loops |
| Interview Focus | Recognizing that a shape which mirrors itself around a middle point needs any single-ended special case, here the hollow pyramid's solid base, applied at both ends instead of just one. |

---

## 3. Understand the Problem

Given a positive integer **n**, print an hourglass shape with 2n minus 1 rows, where the very top and bottom rows are completely solid, and every row in between is hollow, only its two edges are stars, narrowing down to a single star in the exact middle.

> **Analogy: A Real Glass Hourglass**
> 
> Picture an actual sand timer, where the thick glass rim at the very top and very bottom is completely solid, but the tapering sides of the glass in between are just a thin outline, hollow all the way down to the narrow neck in the middle where the two hollow cones meet.

![](../images/hollow-hourglass-pattern/1784647314054-986296954.png)

*The top and bottom rims are solid, every row between them is hollow*

---

## 4. Understand with Examples

### Example: n = 4

| Row | Output | Why |
|---|---|---|
| Row 1 | ******* | m is 1, the top rim, so the entire width 7 star region is solid, not hollow. |
| Row 2 | *   * | m is 2, a hollow row, one space of gap and a star, three hollow spaces, a star. |
| Row 3 | * * | m is 3, a hollow row, two spaces of gap, star, one hollow space, star. |
| Row 4 | * | m is 4, the pinch point, three spaces of gap and exactly one star, too narrow to hollow out. |
| Row 5 | * * | m is 3 again, measured from the bottom edge, matching row 3 as the shape widens back out. |
| Row 6 | *   * | m is 2, continuing to widen toward the bottom rim. |
| Row 7 | ******* | m is 1, the bottom rim, solid again, matching row 1. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 1 | * |

With n = 1, the top and bottom rims collapse into a single row, a single star.

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

This shape looks like a brand new combination, but it is worth checking exactly how the hollow pyramid's special solid-row idea needs to change when applied to a shape that mirrors itself around a middle point instead of ending at a base.

> 💡 **How Should We Think?**
> 
> Observation 1: The distance measurement and the growing-gap, shrinking-star formula here are exactly the same ones already used for the plain hourglass.  
>   
> Observation 2: The hollow pyramid had exactly one special solid row, its base, at the very end of the shape. This shape is symmetric around a middle point instead of ending at a base, so wherever that pyramid had one special end, this shape has two, the top rim and the bottom rim.  
>   
> Observation 3: Testing a small example, n equal to 4, confirms it: both row 1 and row 7, the two rows where m equals 1, need to be completely solid, while every row in between, including the pinch point, follows the hollow edge only rule.  
>   
> Observation 4: Once that doubled special case is identified, m equal to 1 means solid, everything else means hollow, the same edge only construction from the hollow pyramid still builds every non rim row directly.

The key adjustment here is not a new technique at all, it is recognizing that a special case which appeared once in an earlier, one ended shape must appear twice in a shape that mirrors itself around a middle point.

---

## 6. Brute Force Solution

For every row, first work out its distance from the nearer edge, top or bottom, then check every column individually, printing a space while still in the leading gap, and afterward deciding whether this row is a solid rim or a hollow row that only fills in its two edges.

### Step by step algorithm

- Loop over every row r, from 1 to 2n minus 1.
- Compute m, the distance of this row from whichever edge is closer.
- Compute the gap and the star region width from m.
- For each column, print a space while still in the gap.
- Once past the gap, print a star everywhere if this is the top or bottom rim, otherwise print a star only at the first or last position of the star region.

![](../images/hollow-hourglass-pattern/1784647315996-68578668.png)

*Brute force flow: check the gap, then the rim condition, then the edge position*

**python**

```python
def hollow_hourglass(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top edge to bottom edge
        m = min(r, 2 * n - r)                     # this row's distance from the nearest edge
        gap = m - 1
        stars = 2 * (n - m) + 1
        for j in range(gap + stars):               # check every column this row actually uses
            if j < gap:
                print(" ", end="")                    # still inside the leading gap
                continue
            k = j - gap                             # position inside the star region
            if m == 1:
                print("*", end="")                    # the top or bottom rim is completely solid
            elif k == 0 or k == stars - 1:
                print("*", end="")                    # left or right edge of this row
            else:
                print(" ", end="")                    # interior of this row stays hollow
        print()                                    # move to the next line after the row


if __name__ == "__main__":
    hollow_hourglass(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hollowHourglass(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top edge to bottom edge
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest edge
            int gap = m - 1;
            int stars = 2 * (n - m) + 1;
            for (int j = 0; j < gap + stars; j++) {       // check every column this row actually uses
                if (j < gap) {
                    System.out.print(" ");                    // still inside the leading gap
                    continue;
                }
                int k = j - gap;                            // position inside the star region
                if (m == 1) {
                    System.out.print("*");                    // the top or bottom rim is completely solid
                } else if (k == 0 || k == stars - 1) {
                    System.out.print("*");                    // left or right edge of this row
                } else {
                    System.out.print(" ");                    // interior of this row stays hollow
                }
            }
            System.out.println();                          // move to the next line after the row
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hollowHourglass(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hollowHourglass(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top edge to bottom edge
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest edge
        int gap = m - 1;
        int stars = 2 * (n - m) + 1;
        for (int j = 0; j < gap + stars; j++) {       // check every column this row actually uses
            if (j < gap) {
                cout << " ";                              // still inside the leading gap
                continue;
            }
            int k = j - gap;                            // position inside the star region
            if (m == 1) {
                cout << "*";                              // the top or bottom rim is completely solid
            } else if (k == 0 || k == stars - 1) {
                cout << "*";                              // left or right edge of this row
            } else {
                cout << " ";                              // interior of this row stays hollow
            }
        }
        cout << "\n";                                 // move to the next line after the row
    }
}

int main() {
    hollowHourglass(4);
    return 0;
}
```

### Why the code is written this way

- m, gap, and stars are computed once per row using the same formulas as the plain hourglass, before the inner loop even begins.
- The check for m equal to 1, the rim condition, is repeated for every single column in that row, even though it is a row level fact that never changes within the row.
- The edge check, k equal to 0 or k equal to stars minus 1, is also re-evaluated per column, even though only two specific positions in a non rim row will ever satisfy it.

---

## 7. Analyze the Brute Force

This is correct, since every column position is checked against the gap, the rim condition, and the edge condition before deciding what to print.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since the total width across all rows is proportional to n squared, and every position gets its own multi part check.  
> **Space:** O(1) extra space, no string is ever built.

**Limitation:** the row type, whether this is a solid rim or a hollow row between them, is already known before the row even starts, so there is no need to re-check it for every single column. The whole star region for a row can be built directly in one operation, either fully solid or just its two edges, without visiting each position individually.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column works but is wasteful: the row-level fact, is this a rim row, m equal to 1, gets re-checked once per column instead of once per row.  
>   
> What stays the same as two earlier problems: the growing-gap, shrinking-star formula from the plain hourglass, and the edge only construction from the hollow pyramid.  
>   
> What is different here: the hollow pyramid's single special solid row, the base, becomes TWO special solid rows here, the top rim and the bottom rim, both occurring wherever m equals 1.  
>   
> Can the same direct-construction technique be reused unchanged: yes, a solid repeat operation still builds a rim row in one step, and a star-gap-star construction still builds every hollow row in between.  
>   
> The core idea: classify each row once as a rim, m equal to 1, or hollow, everything else, then build its star region directly and attach the leading gap.

For each row, decide once whether it is the solid rim or a hollow row between the two rims. Build the star region directly, either a solid run of stars for the rim, or a star, a gap of spaces, and a star for every other row, then attach the leading gap and print the whole row with one call.

---

## 9. Optimized Solution

For each row, decide once whether it is the solid rim or a hollow row, then build the star region directly, attach the leading gap, and print the row once.

### Dry run for n = 4

| Row r | Distance m | Star region | Built directly as | Why |
|---|---|---|---|---|
| 1 | 1 | "*******" | "*******" | m equals 1, the top rim, so the entire width 7 star region is solid. |
| 2 | 2 | "*   *" | " *   *" | A hollow row, star, three hollow spaces, star, with one leading space of gap. |
| 3 | 3 | "* *" | "  * *" | A hollow row, star, one hollow space, star, with two leading spaces of gap. |
| 4 | 4 | "*" | "   *" | The pinch point, width 1, too narrow to hollow out, just a single star. |

![](../images/hollow-hourglass-pattern/1784647317720-454482985.png)

*Optimized flow: decide the row type once, build the star region directly*

**python**

```python
def hollow_hourglass(n):
    total_rows = 2 * n - 1
    for r in range(1, total_rows + 1):          # r counts every row, top edge to bottom edge
        m = min(r, 2 * n - r)                     # this row's distance from the nearest edge
        gap = m - 1
        stars = 2 * (n - m) + 1
        if m == 1:
            star_region = "*" * stars               # the top or bottom rim is completely solid
        elif stars == 1:
            star_region = "*"                        # the pinch point has no interior to hollow out
        else:
            star_region = "*" + " " * (stars - 2) + "*"  # only the two edges are filled in
        row = " " * gap + star_region
        print(row)                               # one print call per row instead of per character


if __name__ == "__main__":
    hollow_hourglass(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hollowHourglass(int n) {
        int totalRows = 2 * n - 1;
        for (int r = 1; r <= totalRows; r++) {         // r counts every row, top edge to bottom edge
            int m = Math.min(r, 2 * n - r);              // this row's distance from the nearest edge
            int gap = m - 1;
            int stars = 2 * (n - m) + 1;
            String starRegion;
            if (m == 1) {
                starRegion = "*".repeat(stars);             // the top or bottom rim is completely solid
            } else if (stars == 1) {
                starRegion = "*";                            // the pinch point has no interior to hollow out
            } else {
                starRegion = "*" + " ".repeat(stars - 2) + "*";  // only the two edges are filled in
            }
            String row = " ".repeat(gap) + starRegion;
            System.out.println(row);                        // one print call per row instead of per character
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hollowHourglass(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hollowHourglass(int n) {
    int totalRows = 2 * n - 1;
    for (int r = 1; r <= totalRows; r++) {         // r counts every row, top edge to bottom edge
        int m = min(r, 2 * n - r);                   // this row's distance from the nearest edge
        int gap = m - 1;
        int stars = 2 * (n - m) + 1;
        string starRegion;
        if (m == 1) {
            starRegion = string(stars, '*');             // the top or bottom rim is completely solid
        } else if (stars == 1) {
            starRegion = "*";                             // the pinch point has no interior to hollow out
        } else {
            starRegion = "*" + string(stars - 2, ' ') + "*";  // only the two edges are filled in
        }
        string row = string(gap, ' ') + starRegion;
        cout << row << "\n";                          // one print call per row instead of per character
    }
}

int main() {
    hollowHourglass(4);
    return 0;
}
```

### Why This Works

This works because a row's classification, rim or hollow, depends only on whether m equals 1, and once that classification is made, the star region's exact shape is fully determined; a direct repeat operation constructs the solid rim in one step, and a star-gap-star construction, or a lone star at the width 1 pinch point, builds every other row just as directly. Because m equals 1 at both r equal to 1 and r equal to 2n minus 1, this same single condition automatically produces the solid rim at both extremes, with no need to check r directly against either end.

| Case | What Happens | Result |
|---|---|---|
| A row's distance m equals 1 | It is classified as a rim row and built as a solid repeat operation | Both the top row and the bottom row are correct immediately, from the same single condition |
| A row's distance m is greater than 1 | It is classified as hollow and built as a star-gap-star construction, or a lone star at the width 1 pinch point | Every row between the two rims is correct immediately, narrowing down to the single-star middle |

### Code walkthrough

- m, gap, and stars are computed once per row using the same formulas as the plain hourglass.
- The single condition m equal to 1 classifies a row as a rim, automatically catching both r equal to 1 and r equal to 2n minus 1 without checking either end directly.
- Every other row is built as a star-gap-star construction, or a lone star when stars equals 1 at the pinch point, the exact same edge only technique already used for the hollow pyramid.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) total characters produced, the same as the brute force, but with a single row-type decision per row instead of a per cell check, and O(n) print calls instead of O(n squared).  
> **Space:** O(n), for the single row string being built and printed at a time.

---

## 10. Further Optimization: A Single Output Call

Every row is already being built directly in one operation, so instead of printing each one separately, all rows can be built first, joined together with newline characters, and the entire pattern can be produced with a **single** output call.

### Dry run for n = 4

| Step | Result | Why |
|---|---|---|
| Build all 7 rows | "*******", " *   *", "  * *", "   *", "  * *", " *   *", "*******" | Each row is still built directly from its own classification and lengths, independent of the others. |
| Join with newlines | All 7 rows joined into one string | Joining every row in advance assembles the complete hollow hourglass, with its two solid rims, as a single string before any output happens. |
| Print once | The full pattern appears in one call | A single output call now produces the entire hollow hourglass, regardless of how many rows it has. |

![](../images/hollow-hourglass-pattern/1784647319315-261440653.png)

*Further optimization: join every row into one string and output it in a single call*

**python**

```python
def hollow_hourglass(n):
    total_rows = 2 * n - 1
    rows = []
    for r in range(1, total_rows + 1):
        m = min(r, 2 * n - r)
        gap = m - 1
        stars = 2 * (n - m) + 1
        if m == 1:
            star_region = "*" * stars
        elif stars == 1:
            star_region = "*"
        else:
            star_region = "*" + " " * (stars - 2) + "*"
        rows.append(" " * gap + star_region)         # build every row directly, one operation each
    print("\n".join(rows))                        # join every row and output the whole pattern at once


if __name__ == "__main__":
    hollow_hourglass(4)
```

**java**

```java
import java.util.*;

public class Main {
    void hollowHourglass(int n) {
        int totalRows = 2 * n - 1;
        StringBuilder sb = new StringBuilder();
        for (int r = 1; r <= totalRows; r++) {
            int m = Math.min(r, 2 * n - r);
            int gap = m - 1;
            int stars = 2 * (n - m) + 1;
            String starRegion;
            if (m == 1) {
                starRegion = "*".repeat(stars);
            } else if (stars == 1) {
                starRegion = "*";
            } else {
                starRegion = "*" + " ".repeat(stars - 2) + "*";
            }
            sb.append(" ".repeat(gap)).append(starRegion);   // build every row directly, one operation each
            if (r < totalRows) {
                sb.append('\n');
            }
        }
        System.out.println(sb);                          // output the whole pattern with a single call
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.hollowHourglass(4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void hollowHourglass(int n) {
    int totalRows = 2 * n - 1;
    string full;
    for (int r = 1; r <= totalRows; r++) {
        int m = min(r, 2 * n - r);
        int gap = m - 1;
        int stars = 2 * (n - m) + 1;
        string starRegion;
        if (m == 1) {
            starRegion = string(stars, '*');
        } else if (stars == 1) {
            starRegion = "*";
        } else {
            starRegion = "*" + string(stars - 2, ' ') + "*";
        }
        full += string(gap, ' ') + starRegion;           // build every row directly, one operation each
        if (r < totalRows) {
            full += "\n";
        }
    }
    cout << full;                                     // output the whole pattern with a single call
}

int main() {
    hollowHourglass(4);
    return 0;
}
```

### Code walkthrough

- Every row is still built directly from its own classification and lengths, exactly as in the optimized version, the only change is collecting each finished row instead of printing it immediately.
- Joining all 2n minus 1 rows with newline characters assembles the complete hollow hourglass, including both solid rims, as a single string, entirely in memory, before any output call happens.
- A single print call at the very end outputs the whole shape, cutting the operation count down to exactly 1 regardless of how large n is.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same total characters produced.  
> **Space:** O(n squared), to hold every row joined into one string before the single output call. This trades some memory for the fewest possible output calls, exactly one, no matter how large n is.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check gap, rim condition, and edge position per cell) | O(n squared) checks | O(1) extra | Rows top to bottom, both extremes solid, every row between them hollow except its two edges | Correct, but re-derives the same row-level facts once per column instead of once per row. |
| Optimized (classify row once, build directly, print n times) | O(n) output calls | O(n), for the current row being built | Rows top to bottom, both extremes solid, every row between them hollow except its two edges | Good default answer, replaces per cell checks with one classification per row. |
| Further optimized (single output call for the whole pattern) | O(1) output call | O(n squared), to hold the full joined pattern | Rows top to bottom, both extremes solid, every row between them hollow except its two edges | Strongest answer on operation count, at the cost of holding the entire pattern in memory at once. |

---

## 12. Key Takeaways

This shape combines the solid special row idea from the hollow pyramid with the narrowing gap and star count from the plain hourglass, except here the special solid rows sit at both extremes rather than at just one end, since an hourglass mirrors itself around its narrow middle.

### Common Mistakes

- Making only one rim solid, forgetting that both the very top and very bottom rows need the same solid treatment.
- Applying the hollow edge rule to the pinch point at the middle, where the star region is already just one star with nothing to hollow out.
- Reusing the plain hourglass formula without adding the rim special case, leaving every row solid instead of hollow.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces an empty pattern with no output. |
| n = 1 | The top and bottom rims collapse into a single row, a single star. |

### Interview Tips

Explicitly stating which rows are the special solid cases, here both extremes rather than just one, before writing the general formula avoids a common source of off by one style mistakes in shapes that mirror themselves around a center point.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how is this different from the hollow pyramid's special row"**, think: a shape mirrored around its middle needs that same special case applied at both extremes, not just one.  
> If the interviewer says **"can you avoid checking every cell"**, think: classify the row as rim or hollow once, using m equal to 1, then build it directly.  
> If the interviewer says **"can you reduce this to one output call"**, think: build every row first, join with newlines, print once.

### Interview Follow-up Questions

- Why does a single-ended special case become a double-ended one when a shape mirrors around its middle?
- How would this approach change if only the top rim needed to be solid, but not the bottom one?
- Can you combine this hollow hourglass with the hollow butterfly to compare how each handles its own special cases?
- What is the total star count in this shape, and how much less is it than the plain, fully solid hourglass?
- How would you adapt this to make both rims two rows thick instead of just one?

### Pattern Connections

- The plain hourglass, whose distance measurement and growing-gap, shrinking-star formula are reused here unchanged.
- The hollow pyramid, whose solid special-row idea and edge only construction are both reused here, just doubled to apply at both extremes.
- The hollow butterfly, which reuses the same edge only construction technique but for two side by side wings instead of a top to bottom taper.
- Any shape that mirrors around a center point, where a special case discovered at one end of a related, one ended shape usually needs to be applied at both ends here.

> **Complexity Summary**
> 
> All three versions produce the same O(n squared) total characters, since that is fixed by the shape itself. What changes is how that output is organized: multi part per cell checks in the brute force version, one row-type decision per row in the optimized version, and exactly one call for the entire pattern in the further optimized version.

---

## 13. Final Summary

- **Pattern:** hollow shape printing that combines the special solid-row idea from the hollow pyramid with the plain hourglass's growing gap and shrinking star count, except here the special solid rows sit at both extremes rather than at just one end.
- **Core Idea:** classify each row as a rim, when m equals 1, or hollow otherwise, using the same distance measurement as the plain hourglass, then build the rim as a solid run and every hollow row as a star-gap-star construction, or a lone star at the pinch point.
- **Time:** O(n squared) checks for the brute force, O(n) output calls for the optimized version, O(1) for the further optimized version; total characters printed are always O(n squared).
- **Space:** O(1) extra for the brute force, O(n) for the current row, O(n squared) for the fully joined pattern.
- **Most Important Observation:** a special case that appears once in a one ended shape typically needs to appear twice in a shape that mirrors around its middle.
- **Interview Difficulty:** easy to produce the correct shape by adapting the plain hourglass; explicitly naming the doubled special case is what shows real pattern recognition.
- **One line memory trick:** hourglass's distance formula, hollow pyramid's edge rule, solid rim wherever m equals 1.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print a hollow hourglass made of stars (*) and spaces.

The hourglass has 2*n - 1 rows. Number the rows r = 1, 2, ..., 2*n - 1 from top to bottom and let m = min(r, 2*n - r) be the row's distance from the nearer of the top and bottom edges (m is 1 on the first and the last row and n on the middle row). Row r consists of m - 1 leading spaces followed by a region of width 2*(n - m) + 1, where:
- on the first row and on the last row the region is completely filled with stars,
- on every other row only the first and the last positions of the region are stars and every position between them is a space,
- a region of width 1 (the middle row) is a single star.

So the figure is solid along its top and bottom edges, its slanted sides narrow towards a single star in the middle row, and then they widen again. Nothing is printed after the last star of a row, so no row has trailing spaces. When n is 1 the only row is both the first and the last row and it is a single star.

If n is 0 nothing is printed.

Input format: a single integer n.

Output format: print the 2*n - 1 rows of the hourglass from top to bottom, one row per line.

## Examples

**Example 1**

```
Input:  n = 4
Output: *******
 *   *
  * *
   *
  * *
 *   *
*******
```

There are 7 rows. Row 1 is solid: 7 stars. Row 2 has 1 leading space and a hollow region of width 5 ("*   *"). Row 3 has 2 leading spaces and "* *". Row 4 has 3 leading spaces and a single star. Rows 5 and 6 repeat rows 3 and 2, and row 7 is solid again.
**Example 2**

```
Input:  n = 1
Output: *
```

The only row is both the top and the bottom row, so it is one solid star.
**Example 3**

```
Input:  n = 2
Output: ***
 *
***
```

Row 1 is the solid top "***", row 2 is one space and a single star, and row 3 is the solid bottom "***".

## Constraints

- `0 <= n <= 50`

## Hints

<details><summary>Hint 1</summary>

This combines the special solid-row idea from the hollow pyramid with the plain hourglass's growing gap and shrinking star count.

</details>

<details><summary>Hint 2</summary>

Unlike the hollow pyramid, where only the base was solid, here the special solid rows appear at BOTH extremes: the very top row and the very bottom row.

</details>

<details><summary>Hint 3</summary>

Every row strictly between the top and bottom is hollow: only its first and last character are stars, unless its width is exactly 1, in which case there is nothing to hollow out.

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
    // Print a hollow hourglass of (2*n - 1) rows: the top row and bottom row
    // are completely solid, and every row between them is hollow (only its
    // two edges are stars) at width (2*(n - m) + 1), where m is that row's
    // distance from the nearer edge.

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
        // Print a hollow hourglass of (2*n - 1) rows: the top row and bottom row
        // are completely solid, and every row between them is hollow (only its
        // two edges are stars) at width (2*(n - m) + 1), where m is that row's
        // distance from the nearer edge.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print a hollow hourglass of (2*n - 1) rows: the top row and bottom row
    # are completely solid, and every row between them is hollow (only its
    # two edges are stars) at width (2*(n - m) + 1), where m is that row's
    # distance from the nearer edge.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print a hollow hourglass of (2*n - 1) rows: the top row and bottom row
// are completely solid, and every row between them is hollow (only its
// two edges are stars) at width (2*(n - m) + 1), where m is that row's
// distance from the nearer edge.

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
 *   *
  * *
   *
  * *
 *   *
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

