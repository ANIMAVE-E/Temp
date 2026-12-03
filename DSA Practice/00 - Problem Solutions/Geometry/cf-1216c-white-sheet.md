# White Sheet

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: geometry, simulation, math · Category: Geometry

> Determine whether any part of a white rectangle remains visible after 2 black rectangles are placed on top of it, using structural axis split checking.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1216c-white-sheet  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1216c-white-sheet

## Problem Statement

A white rectangular sheet lies on a table with its sides parallel to the table's edges. Afterward, 2 black rectangular sheets are placed on top of it, also with sides parallel to the table's edges. Determine whether any part of the white sheet remains visible from above, meaning whether there exists at least 1 point lying within or on the border of the white sheet that is not strictly inside either black sheet.

![The white sheet remains partly visible whenever some point within its boundary escapes being strictly covered by both black sheets.](../images/cf-1216c-white-sheet/1786314151321-237201827.png)

*The white sheet remains partly visible whenever some point within its boundary escapes being strictly covered by both black sheets.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether any part of a white rectangle remains visible after 2 black rectangles are placed on top of it. |
| Input | The coordinates of the white rectangle's bottom left and top right corners, followed by the same for both black rectangles. |
| Output | Yes if some part of the white rectangle remains visible, No if it is fully covered. |
| Constraints | All coordinates are integers bounded by 1e6, with every rectangle having strictly positive width and height. |
| Requirements | A point counts as visible if it lies within or on the border of the white rectangle and strictly outside both black rectangles. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Axis aligned rectangle coverage checking through a small fixed set of structural split configurations, testing whether the 2 black rectangles jointly cover the white rectangle by splitting it along either the horizontal or vertical axis. |
| Difficulty | Advanced |
| Tags | Geometry, Simulation, Math |
| Interview Focus | Recognizing that with only 2 covering rectangles, full coverage of the white rectangle can only happen through a small number of clean structural patterns, either 1 black rectangle alone fully contains the white rectangle, or the white rectangle is split along a single axis into a left and right or a top and bottom portion, with each portion individually and fully covered by 1 of the 2 black rectangles. |

---

## Understand the Problem

Since only 2 black rectangles are available, the only way they can jointly cover the entire white rectangle is through 1 of a small number of clean geometric patterns. Either 1 black rectangle alone is large enough to fully contain the white rectangle, making the second black rectangle irrelevant, or the white rectangle must be split into 2 adjacent regions along a single straight line, either a vertical split producing a left and a right region, or a horizontal split producing a bottom and a top region, with each of the 2 resulting regions being fully covered by exactly 1 of the 2 black rectangles, requiring that rectangle to span the white rectangle's full extent in the perpendicular direction and to meet or overlap the other rectangle's coverage with no gap in between.

> **A Simple Way to Picture This**
> 
> Picture trying to slice the white rectangle with a single straight cut, either vertical or horizontal, so that each resulting half can be handed off entirely to 1 of the 2 black rectangles. If no such single cut, in either direction, lets both halves be fully assigned this way, and if neither black rectangle alone swallows the entire white rectangle, then some part of the white sheet must remain visible.

---

## Understand with Examples

### Example: white rectangle from (2,2) to (4,4), black rectangles from (1,1) to (3,5) and from (3,1) to (5,5)

Both black rectangles individually span the white rectangle's full vertical extent from 2 to 4, since their own vertical ranges, 1 to 5 and 1 to 5, both comfortably cover it. The first black rectangle's horizontal range starts at 1, before the white rectangle's left edge at 2, and extends to 3. The second black rectangle's horizontal range starts at 3, exactly where the first one ends, and extends to 5, past the white rectangle's right edge at 4. Since these 2 horizontal ranges meet with no gap and together span from before 2 to past 4, the white rectangle is fully covered by this vertical split, correctly giving a negative answer.

![A clean vertical split, where 1 black rectangle covers the left portion and the other covers the right portion with no gap between them, fully hides the white rectangle.](../images/cf-1216c-white-sheet/1786314153347-632640544.png)

*A clean vertical split, where 1 black rectangle covers the left portion and the other covers the right portion with no gap between them, fully hides the white rectangle.*

### Example: white rectangle from (3,3) to (7,5), black rectangles from (0,0) to (4,6) and from (0,0) to (7,4)

Neither black rectangle alone fully contains the white rectangle, and checking every possible single axis split, vertical or horizontal, in either assignment order, finds that no clean split covers the entire white rectangle without leaving some gap. For example, the point at horizontal position 6.5 and vertical position 4.5 lies within the white rectangle's boundary but strictly outside both black rectangles, confirming that part of the white sheet remains visible.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: with only 2 black rectangles, full coverage of the white rectangle can only occur through a small number of clean structural patterns, since arbitrary overlapping shapes with more pieces would be needed to cover more complex configurations.  
>   
> Observation 2: a vertical split requires both black rectangles to individually span the white rectangle's full vertical extent, while their horizontal extents together, with no gap, cover the white rectangle's full horizontal extent.  
>   
> Observation 3: a horizontal split works exactly the same way with the roles of the horizontal and vertical axes swapped.  
>   
> Observation 4: since either black rectangle could be assigned to the left or bottom portion and the other to the right or top portion, both possible assignments must be checked for each split direction.  
>   
> Observation 5: if a single black rectangle happens to fully contain the white rectangle on its own, this case is automatically captured by the same split check, since that rectangle's own horizontal extent would already reach past the white rectangle's far edge without needing any contribution from the second rectangle.

![Checking both split directions, and both possible assignments of which black rectangle covers which side, exhausts every clean way 2 rectangles can jointly cover the white rectangle.](../images/cf-1216c-white-sheet/1786314155128-865591690.png)

*Checking both split directions, and both possible assignments of which black rectangle covers which side, exhausts every clean way 2 rectangles can jointly cover the white rectangle.*

This turns the problem into checking a small fixed number of structural coverage conditions directly, using simple coordinate comparisons between the white rectangle and each black rectangle.

---

## Brute Force Solution

A more roundabout way to solve this is to overlay a fine grid of candidate points across the white rectangle's area and border, and directly check each candidate point to see whether it lies strictly outside both black rectangles, reporting visibility as soon as any such point is found.

### Step by step algorithm

- Generate a large number of candidate points spread across the white rectangle's interior and border.
- For every candidate point, check whether it lies strictly outside the first black rectangle and strictly outside the second black rectangle.
- Report the white sheet as visible as soon as any candidate point satisfies both strict outside conditions.
- If no candidate point satisfies both conditions after checking every generated point, report the white sheet as fully covered.

![Sampling many candidate points across the white rectangle and checking each one directly against both black rectangles can miss the true answer if the sampling is not fine enough, and is far slower than a direct structural check.](../images/cf-1216c-white-sheet/1786314156759-935655312.png)

*Sampling many candidate points across the white rectangle and checking each one directly against both black rectangles can miss the true answer if the sampling is not fine enough, and is far slower than a direct structural check.*

**python**

```python
def brute_force(w, r1, r2, samples=2000):
    wx1, wy1, wx2, wy2 = w
    def strictly_inside(x, y, r):
        x1, y1, x2, y2 = r
        return x1 < x < x2 and y1 < y < y2

    for i in range(samples + 1):
        x = wx1 + (wx2 - wx1) * i / samples
        for j in range(samples + 1):
            y = wy1 + (wy2 - wy1) * j / samples
            if not strictly_inside(x, y, r1) and not strictly_inside(x, y, r2):
                return True
    return False
```

**java**

```java
static boolean bruteForce(int[] w, int[] r1, int[] r2, int samples) {
    // Sample a fine grid of candidate points across the white
    // rectangle and check each one against both black rectangles.
    // Omitted here for brevity, mirrors the approach above.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(vector<int>& w, vector<int>& r1, vector<int>& r2, int samples) {
    // Sample a fine grid of candidate points across the white
    // rectangle and check each one against both black rectangles.
    // Omitted here for brevity, mirrors the approach above.
    return false;
}
```

### Why the code is written this way

- A fine grid of candidate points is generated across the white rectangle's full extent.
- Every candidate point is checked against both black rectangles using a strict interior containment test.
- The method can only ever approximate the true answer, since a genuinely visible sliver could theoretically be missed if it falls entirely between sampled grid points.

---

## Analyze the Brute Force

This method never gives a fully certain answer, since it relies on a finite sampling grid that could miss an extremely thin visible sliver of the white rectangle if the grid resolution is not fine enough, and increasing the resolution to guarantee correctness given this problem's coordinate range would require an impractically large number of sampled points.

> **Time and Space Complexity**
> 
> Time: O(sample count squared), and still only an approximate, potentially incorrect result.  
> Space: O(1), only a few numeric variables are tracked.

Since the exact structural conditions for full coverage by 2 axis aligned rectangles can be characterized directly using simple coordinate comparisons, there is no need to rely on any approximate grid sampling here.

---

## Optimize the Solution

Directly check whether the white rectangle can be split along either the horizontal or the vertical axis into 2 adjacent regions, with each region fully and individually covered by 1 of the 2 black rectangles, trying both possible assignments of which black rectangle covers which side.

- Check whether a vertical split works, with 1 black rectangle spanning the white rectangle's full height and starting from or before its left edge, and the other black rectangle also spanning the full height and covering the remaining horizontal distance with no gap.
- Repeat this exact same vertical split check with the roles of the 2 black rectangles swapped.
- Check whether a horizontal split works using the same logic with the horizontal and vertical axes swapped, again trying both role assignments.
- Report the white sheet as fully covered if any of these structural checks succeeds, and otherwise report it as visible.

---

## Optimized Solution

### Dry run for the white rectangle from (0,0) to (1000000,1000000), black rectangles from (0,0) to (499999,1000000) and from (500000,0) to (1000000,1000000)

Both black rectangles individually span the white rectangle's full vertical extent from 0 to 1000000. The first black rectangle's horizontal range starts at 0, exactly at the white rectangle's left edge, and extends to 499999. The second black rectangle's horizontal range starts at 500000, which is 1 more than where the first one ends, leaving a tiny gap between 499999 and 500000 uncovered. Since this gap exists, the vertical split check fails, and after confirming every other structural check also fails, the white sheet is correctly reported as visible.

### Why This Works

With only 2 black rectangles available, full coverage of the white rectangle can only be achieved through 1 of a small number of clean structural patterns, since any more complicated partial overlapping arrangement would necessarily leave some corner or edge of the white rectangle exposed. A single axis split, requiring both rectangles to fully span the perpendicular direction while their extents along the split direction meet with no gap, exhaustively captures every way 2 rectangles can jointly and exactly tile a rectangular region, including the degenerate case where 1 rectangle alone is large enough to cover everything.

![A single axis split exhaustively captures every clean way 2 rectangles can jointly cover the white rectangle, including the degenerate single rectangle full containment case.](../images/cf-1216c-white-sheet/1786314158364-571358036.png)

*A single axis split exhaustively captures every clean way 2 rectangles can jointly cover the white rectangle, including the degenerate single rectangle full containment case.*

### Code walkthrough

**python**

```python
def try_split(w, a, b):
    wx1, wy1, wx2, wy2 = w
    ax1, ay1, ax2, ay2 = a
    bx1, by1, bx2, by2 = b
    if not (ay1 <= wy1 and ay2 >= wy2):
        return False
    if ax1 <= wx1:
        if ax2 >= wx2:
            return True
        if by1 <= wy1 and by2 >= wy2 and bx1 <= ax2 and bx2 >= wx2:
            return True
    return False

def solve(w, r1, r2):
    if try_split(w, r1, r2) or try_split(w, r2, r1):
        return "NO"

    def swap(r):
        x1, y1, x2, y2 = r
        return (y1, x1, y2, x2)

    ws, r1s, r2s = swap(w), swap(r1), swap(r2)
    if try_split(ws, r1s, r2s) or try_split(ws, r2s, r1s):
        return "NO"

    return "YES"
```

**java**

```java
static boolean trySplit(int[] w, int[] a, int[] b) {
    if (!(a[1] <= w[1] && a[3] >= w[3])) return false;
    if (a[0] <= w[0]) {
        if (a[2] >= w[2]) return true;
        if (b[1] <= w[1] && b[3] >= w[3] && b[0] <= a[2] && b[2] >= w[2]) return true;
    }
    return false;
}

static int[] swapAxes(int[] r) {
    return new int[]{r[1], r[0], r[3], r[2]};
}

static String solve(int[] w, int[] r1, int[] r2) {
    if (trySplit(w, r1, r2) || trySplit(w, r2, r1)) return "NO";
    int[] ws = swapAxes(w), r1s = swapAxes(r1), r2s = swapAxes(r2);
    if (trySplit(ws, r1s, r2s) || trySplit(ws, r2s, r1s)) return "NO";
    return "YES";
}
```

**cpp**

```cpp
bool trySplit(vector<int>& w, vector<int>& a, vector<int>& b) {
    if (!(a[1] <= w[1] && a[3] >= w[3])) return false;
    if (a[0] <= w[0]) {
        if (a[2] >= w[2]) return true;
        if (b[1] <= w[1] && b[3] >= w[3] && b[0] <= a[2] && b[2] >= w[2]) return true;
    }
    return false;
}

vector<int> swapAxes(vector<int>& r) {
    return {r[1], r[0], r[3], r[2]};
}

string solve(vector<int>& w, vector<int>& r1, vector<int>& r2) {
    if (trySplit(w, r1, r2) || trySplit(w, r2, r1)) return "NO";
    vector<int> ws = swapAxes(w), r1s = swapAxes(r1), r2s = swapAxes(r2);
    if (trySplit(ws, r1s, r2s) || trySplit(ws, r2s, r1s)) return "NO";
    return "YES";
}
```

---

## Further Optimization (If Possible)

Since every structural check performs only a small constant number of coordinate comparisons, and only 4 total such checks are ever needed, this approach already runs in constant time overall, matching the theoretical lower bound since every relevant coordinate must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the small fixed set of structural split checks is correctly derived, evaluating them directly is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (fine grid sampling) | O(sample count squared), and still potentially incorrect | O(1) | Never fully reliable and far too slow, not viable given the constraints. |
| Optimized (structural axis split checking) | O(1) | O(1) | The expected answer, giving an exact and fully certain result. |

---

## Key Takeaways

The core idea is that with only 2 black rectangles available, full coverage of the white rectangle can only be achieved through 1 of a small fixed number of clean axis aligned split patterns, letting the answer be determined through a handful of direct coordinate comparisons rather than any sampling or simulation.

### Common Mistakes

- Forgetting to check both possible assignments of which black rectangle covers the left or bottom side versus the right or top side.
- Forgetting to check both the vertical split and the horizontal split directions, only considering 1 axis.
- Using strict inequalities where non-strict ones are required, or vice versa, when checking whether 1 rectangle's extent starts at or before the white rectangle's edge.
- Relying on grid based numerical sampling instead of the exact structural conditions, risking missed thin visible slivers.

### Edge Cases

| Case | Detail |
|---|---|
| A single black rectangle fully contains the white rectangle | Correctly captured by the same split check, since that rectangle's own extent already reaches past the white rectangle's far edge. |
| The 2 black rectangles' covering ranges meet exactly with no gap or overlap | Correctly treated as fully covering, since meeting exactly still counts as covering with no visible gap. |
| The 2 black rectangles' covering ranges leave even the smallest possible gap | Correctly detected as leaving the white sheet visible, since any strictly outside point within that gap counts. |
| Neither black rectangle spans the white rectangle's full extent in either perpendicular direction | Correctly falls through every structural check, reporting the white sheet as visible. |

### Interview Tips

This problem rewards recognizing that with only 2 covering shapes, a seemingly complex 2 dimensional coverage question reduces to a small, enumerable set of clean structural patterns. Clearly explaining why checking a single axis split direction, with both role assignments, is fully sufficient given the fixed rectangular shapes involved demonstrates a rigorous, proof backed simplification rather than a guessed shortcut.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were 3 or more black rectangles instead of just 2, think about how the small fixed number of structural split patterns would need to expand considerably, likely requiring a more general coordinate compression and grid based coverage approach instead.  
>   
> If they say can you avoid any risk of numerical sampling errors entirely, think about how every check here relies purely on exact integer coordinate comparisons, with no floating point arithmetic involved at all.  
>   
> If they say what if the black rectangles were not required to have sides parallel to the white rectangle's sides, think about how the clean axis aligned split structure would break down entirely, requiring a fundamentally different general polygon coverage approach.

### Interview Follow up Questions

- How would this approach need to change if there were 3 or more black rectangles instead of just 2?
- Can you explain why checking only a single axis split direction, in both role assignments, is fully sufficient here?
- What would happen if the black rectangles were not required to be axis aligned with the white rectangle?
- Why does this approach avoid any floating point precision concerns entirely?

### Pattern Connections

- Rectangle coverage and containment problems generally, where a small fixed number of covering shapes limits the possible structural configurations.
- Exhaustive case enumeration over a small fixed number of structural patterns, a common technique whenever a problem's limited entity count bounds the number of meaningfully distinct scenarios.
- Axis aligned interval splitting, a foundational technique whenever 2 dimensional coverage can be decomposed into independent 1 dimensional interval coverage checks.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time using a small fixed number of coordinate comparisons, with O(1) additional space.

---

## Final Summary

- Pattern: structural axis split checking for full coverage of a rectangle by exactly 2 other axis aligned rectangles.
- Core Idea: full coverage can only happen through a vertical or horizontal split where both black rectangles span the perpendicular direction fully and meet with no gap along the split direction.
- Time: O(1) for the optimized direct structural check, compared to an unreliable and much slower grid sampling approach.
- Space: O(1) for both approaches.
- Most Important Observation: with only 2 covering rectangles, every possible full coverage configuration reduces to a small fixed number of clean structural split patterns.
- Interview Difficulty: advanced, requiring careful geometric case analysis to identify the fully exhaustive set of coverage patterns.
- One line memory trick: try both split directions and both role assignments, checking full perpendicular span and no gap along the split.

---

# Practice in the code editor

## Problem

There is a white sheet of paper lying on a rectangular table. The sheet is a rectangle with its sides parallel to the sides of the table. Looking from above, with the bottom left corner of the table at (0, 0) and the axes along its left and bottom sides, the bottom left corner of the white sheet is (x1, y1) and its top right corner is (x2, y2).

After that, two black sheets of paper are placed on the table. Their sides are also parallel to the sides of the table. The first black sheet has bottom left corner (x3, y3) and top right corner (x4, y4). The second black sheet has bottom left corner (x5, y5) and top right corner (x6, y6).

Determine whether some part of the white sheet can still be seen from above after the two black sheets are placed. A part of the white sheet can be seen if there is at least one point that lies inside the white sheet or on its border, and lies strictly outside both black sheets (not inside and not on the border of either black sheet).

Input format: The first line contains four integers x1 y1 x2 y2 (the white sheet). The second line contains four integers x3 y3 x4 y4 (the first black sheet). The third line contains four integers x5 y5 x6 y6 (the second black sheet).

Output format: Print YES if some part of the white sheet can be seen, and NO otherwise.

## Examples

**Example 1**

```
Input:  white = [2,2,4,4], black1 = [1,1,3,5], black2 = [3,1,5,5]
Output: NO
```

The first black sheet covers the part of the white sheet with x = 3. Together they cover the whole white sheet, so nothing is visible.
**Example 2**

```
Input:  white = [3,3,7,5], black1 = [0,0,4,6], black2 = [0,0,7,4]
Output: YES
```

The point (6.5, 4.5) lies on the white sheet. It is to the right of the first black sheet (x > 4) and above the second one (y > 4), so it is visible.
**Example 3**

```
Input:  white = [0,0,1000000,1000000], black1 = [0,0,499999,1000000], black2 = [500000,0,1000000,1000000]
Output: YES
```

The black sheets leave the strip 499999 < x < 500000 uncovered, for example the point (499999.5, 1) is visible.

## Constraints

- `0 <= x1 < x2 <= 10^6`
- `0 <= y1 < y2 <= 10^6`
- `0 <= x3 < x4 <= 10^6`
- `0 <= y3 < y4 <= 10^6`
- `0 <= x5 < x6 <= 10^6`
- `0 <= y5 < y6 <= 10^6`

## Hints

<details><summary>Hint 1</summary>

With only 2 covering rectangles, full coverage reduces to a small set of clean split patterns.

</details>

<details><summary>Hint 2</summary>

Check a vertical split: both rectangles span the full height, and their horizontal ranges meet with no gap.

</details>

<details><summary>Hint 3</summary>

Check the same for a horizontal split by swapping the x and y roles.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int x1, y1, x2, y2, x3, y3, x4, y4, x5, y5, x6, y6;
    cin >> x1 >> y1 >> x2 >> y2;
    cin >> x3 >> y3 >> x4 >> y4;
    cin >> x5 >> y5 >> x6 >> y6;

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int[] w = new int[4], r1 = new int[4], r2 = new int[4];
        for (int i = 0; i < 4; i++) w[i] = sc.nextInt();
        for (int i = 0; i < 4; i++) r1[i] = sc.nextInt();
        for (int i = 0; i < 4; i++) r2[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    w = list(map(int, input().split()))
    r1 = list(map(int, input().split()))
    r2 = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const w = lines[0].split(' ').map(Number);
const r1 = lines[1].split(' ').map(Number);
const r2 = lines[2].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 2 4 4
1 1 3 5
3 1 5 5
```

Expected output:

```
NO
```
**Test 2**

Input:

```
3 3 7 5
0 0 4 6
0 0 7 4
```

Expected output:

```
YES
```
**Test 3**

Input:

```
5 2 10 5
3 1 7 6
8 1 11 7
```

Expected output:

```
YES
```
**Test 4**

Input:

```
0 0 1000000 1000000
0 0 499999 1000000
500000 0 1000000 1000000
```

Expected output:

```
YES
```

