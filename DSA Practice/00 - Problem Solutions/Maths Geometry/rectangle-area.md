# Rectangle Area

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: math, geometry · Category: Maths Geometry

> Brute force to optimized: discretizing the plane into unit cells versus direct inclusion-exclusion using both areas and the overlap rectangle.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/rectangle-area  
Code editor: https://algorithmxlr8.io/solve-dsa/rectangle-area

## 1. Problem Statement

**Problem Summary:** Given the coordinates of two axis-aligned rectangles, each described by its bottom-left and top-right corners, return the total area covered by the two rectangles combined (counting any overlapping region only once).

![](../images/rectangle-area/1785406788924-218983731.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | Two rectangles, each as (x1, y1, x2, y2) |
| Output | The total area covered by either rectangle, counting overlap once |
| Goal | Compute the combined area directly, using inclusion-exclusion |
| Constraints | -10^4 <= coordinates <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Simply adding both areas double-counts any overlapping region | Inclusion-exclusion: total = area1 + area2 minus the overlap |
| The overlap of two axis-aligned rectangles is itself always an axis-aligned rectangle (or empty) | Compute the overlap's width and height directly from the coordinates |

---

## 3. Understand the Problem

Given two rectangles that may or may not overlap, find the total area of the region covered by at least one of them.

> **Analogy: Combining the Area of Two Overlapping Tarps**
> 
> Picture laying two rectangular tarps on the ground, possibly overlapping. The total ground covered is not simply the sum of both tarps' areas, since that would double-count wherever they overlap; the overlapping patch must be subtracted out once.

![](../images/rectangle-area/1785406791548-201713049.png)

*Adding both areas double-counts the overlap; subtract it once to correct for that*

---

## 4. Understand with Examples

### Example: rectangle A = (-3,0,3,4), rectangle B = (0,-1,9,2)

These two rectangles overlap in a small region; the total covered area is 45.

### Example: rectangle A = (-2,-2,2,2), rectangle B = (-2,-2,2,2)

Both rectangles are identical, fully overlapping each other, so the total covered area is just the area of one of them, 16.

---

## 5. How Should We Think?

Before trying to reason about the combined shape directly, notice that inclusion-exclusion handles the double-counting problem cleanly: add both areas, then subtract whatever they share.

> 💡 **Building the Intuition**
> 
> Observation 1: If the two rectangles do not overlap at all, the total area is simply the sum of their two areas.  
>   
> Observation 2: If they do overlap, that shared region gets counted once in area1 and once again in area2, so it has been counted one time too many.  
>   
> Observation 3: The overlap of two axis-aligned rectangles is itself always an axis-aligned rectangle (or nothing, if they don't truly overlap), whose width is the overlap of their x-ranges and whose height is the overlap of their y-ranges.  
>   
> Observation 4: Computing that overlap width and height directly, clamping to 0 when there is no actual overlap, gives the exact correction needed.

This leads directly to inclusion-exclusion: compute both rectangles' areas, compute their overlap rectangle's area (0 if they don't truly overlap), and return the sum of the two areas minus the overlap.

---

## 6. Brute Force Solution

Discretize the plane into a fine grid of unit cells, mark every cell covered by either rectangle, and count the marked cells.

### Step by step algorithm

- Determine the overall bounding region covering both rectangles.
- For every unit cell within that region, check whether it falls inside rectangle A or rectangle B.
- Count every cell that falls inside at least one of them.

![](../images/rectangle-area/1785406793440-93769202.png)

*Brute force flow: discretize into unit cells, mark and count cells covered by either rectangle*

**python**

```python
def compute_area(ax1, ay1, ax2, ay2, bx1, by1, bx2, by2):
    min_x = min(ax1, bx1)
    max_x = max(ax2, bx2)
    min_y = min(ay1, by1)
    max_y = max(ay2, by2)
    count = 0
    for x in range(min_x, max_x):                  # scan every unit cell in the bounding region
        for y in range(min_y, max_y):
            in_a = ax1 <= x < ax2 and ay1 <= y < ay2
            in_b = bx1 <= x < bx2 and by1 <= y < by2
            if in_a or in_b:
                count += 1
    return count
```

**java**

```java
public class Main {
    static long computeArea(int ax1, int ay1, int ax2, int ay2, int bx1, int by1, int bx2, int by2) {
        int minX = Math.min(ax1, bx1), maxX = Math.max(ax2, bx2);
        int minY = Math.min(ay1, by1), maxY = Math.max(ay2, by2);
        long count = 0;
        for (int x = minX; x < maxX; x++) {             // scan every unit cell in the bounding region
            for (int y = minY; y < maxY; y++) {
                boolean inA = x >= ax1 && x < ax2 && y >= ay1 && y < ay2;
                boolean inB = x >= bx1 && x < bx2 && y >= by1 && y < by2;
                if (inA || inB) count++;
            }
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long computeArea(int ax1, int ay1, int ax2, int ay2, int bx1, int by1, int bx2, int by2) {
    int minX = min(ax1, bx1), maxX = max(ax2, bx2);
    int minY = min(ay1, by1), maxY = max(ay2, by2);
    long long count = 0;
    for (int x = minX; x < maxX; x++) {                 // scan every unit cell in the bounding region
        for (int y = minY; y < maxY; y++) {
            bool inA = x >= ax1 && x < ax2 && y >= ay1 && y < ay2;
            bool inB = x >= bx1 && x < bx2 && y >= by1 && y < by2;
            if (inA || inB) count++;
        }
    }
    return count;
}
```

### Why the code is written this way

- Every unit cell in the entire bounding region is checked individually against both rectangles.
- This correctly counts the covered area, but scales with the full coordinate range, not just the rectangles' actual sizes.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(width times height) of the bounding region, potentially enormous given coordinates up to 10000.  
> **Space:** O(1) beyond the running count.

**Limitation:** discretizing into unit cells scales with the coordinate range, not the problem's true complexity, direct geometric formulas make this entirely unnecessary.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why discretizing is unnecessary: rectangle areas, and the overlap of two axis-aligned rectangles, all have simple closed-form formulas, no need to inspect individual points.  
>   
> How to compute the overlap directly: the overlapping region's x-range is [max of the two left edges, min of the two right edges], and similarly for the y-range; if either range is empty (max exceeds min), there is no overlap.  
>   
> The core idea: compute both rectangles' areas directly, compute the overlap rectangle's area directly (clamped to 0 if no true overlap), and apply inclusion-exclusion: total equals area1 plus area2 minus the overlap.

Compute area1 and area2 directly from their corner coordinates. Compute the overlap width as the overlap of the two x-ranges, and the overlap height as the overlap of the two y-ranges, each clamped to at least 0. Multiply for the overlap area, and return area1 plus area2 minus that overlap.

---

## 9. Optimized Solution

### Dry run for rectangle A = (-3,0,3,4), rectangle B = (0,-1,9,2)

| Quantity | Computation | Value |
|---|---|---|
| area1 | (3 - (-3)) times (4 - 0) | 24 |
| area2 | (9 - 0) times (2 - (-1)) | 27 |
| overlap width | min(3,9) - max(-3,0) = 3 - 0 | 3 |
| overlap height | min(4,2) - max(0,-1) = 2 - 0 | 2 |
| total | 24 + 27 - (3 times 2) | 45 |

![](../images/rectangle-area/1785406795422-387102280.png)

*Optimized flow: compute both areas and the overlap directly, apply inclusion-exclusion*

**python**

```python
def compute_area(ax1, ay1, ax2, ay2, bx1, by1, bx2, by2):
    area1 = (ax2 - ax1) * (ay2 - ay1)
    area2 = (bx2 - bx1) * (by2 - by1)
    overlap_x = max(0, min(ax2, bx2) - max(ax1, bx1))    # 0 if the x-ranges don't truly overlap
    overlap_y = max(0, min(ay2, by2) - max(ay1, by1))    # 0 if the y-ranges don't truly overlap
    return area1 + area2 - overlap_x * overlap_y            # inclusion-exclusion
```

**java**

```java
public class Main {
    static long computeArea(int ax1, int ay1, int ax2, int ay2, int bx1, int by1, int bx2, int by2) {
        long area1 = (long)(ax2 - ax1) * (ay2 - ay1);
        long area2 = (long)(bx2 - bx1) * (by2 - by1);
        long overlapX = Math.max(0, Math.min(ax2, bx2) - Math.max(ax1, bx1));   // 0 if no true overlap
        long overlapY = Math.max(0, Math.min(ay2, by2) - Math.max(ay1, by1));   // 0 if no true overlap
        return area1 + area2 - overlapX * overlapY;                                // inclusion-exclusion
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long computeArea(int ax1, int ay1, int ax2, int ay2, int bx1, int by1, int bx2, int by2) {
    long long area1 = (long long)(ax2 - ax1) * (ay2 - ay1);
    long long area2 = (long long)(bx2 - bx1) * (by2 - by1);
    long long overlapX = max(0, min(ax2, bx2) - max(ax1, bx1));   // 0 if no true overlap
    long long overlapY = max(0, min(ay2, by2) - max(ay1, by1));   // 0 if no true overlap
    return area1 + area2 - overlapX * overlapY;                       // inclusion-exclusion
}
```

### Why This Works

Any point covered by both rectangles is counted once in area1 and once in area2, so it has been counted exactly one extra time; subtracting the overlap area corrects for exactly that double-count, and no more. The overlap rectangle's dimensions follow directly from intersecting the two x-ranges and the two y-ranges, clamped to 0 whenever the rectangles do not truly overlap in that dimension.

> **Time and Space Complexity**
> 
> **Time:** O(1).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (discretize into unit cells) | O(coordinate range squared) | O(1) | Correct, but absurdly slow given the coordinate constraints. |
| Optimized (inclusion-exclusion, direct formula) | O(1) | O(1) | The expected answer, a direct geometric computation. |

---

## 11. Key Takeaways

Rectangle Area is a straightforward application of inclusion-exclusion: add both areas, then subtract the overlap once, where the overlap itself is computed directly from intersecting the two rectangles' x and y ranges.

### Common Mistakes

- Forgetting to clamp the overlap width or height to 0 when the rectangles do not actually overlap in that dimension, which would otherwise produce a negative "overlap" that corrupts the result.
- Computing the overlap using the wrong combination of min/max (using max of the right edges instead of min, or similar mix-ups).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The two rectangles do not overlap at all | The overlap area is 0, and the total is simply the sum of both areas. |
| One rectangle fully contains the other | The overlap equals the smaller rectangle's full area. |

### Interview Tips

Stating the inclusion-exclusion formula explicitly, "total equals area1 plus area2 minus the overlap," before deriving the overlap's dimensions, shows the reasoning clearly and directly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how do you avoid double-counting the overlap"**, think: inclusion-exclusion, subtract the overlap area once.

### Interview Follow-up Questions

- How would this generalize to computing the total area covered by MORE than two rectangles?
- How would you compute the overlap of two rectangles that are not necessarily axis-aligned?

### Pattern Connections

- Any inclusion-exclusion counting or area problem, a very general technique for correcting double-counted overlaps.
- Interval overlap problems in 1D, the same min/max intersection logic applied to just one dimension.

> **Complexity Summary**
> 
> The brute force runs in O(coordinate range squared) time; the optimized inclusion-exclusion formula runs in O(1) time. Both use O(1) space.

---

## 12. Final Summary

- **Pattern:** inclusion-exclusion applied to two overlapping rectangles.
- **Core Idea:** total area equals both rectangles' areas added together minus their overlap; the overlap's dimensions come directly from intersecting the two x-ranges and two y-ranges.
- **Time:** O(coordinate range squared) for the brute force, O(1) for the optimized approach.
- **Space:** O(1) for both.
- **Most Important Observation:** the overlap of two axis-aligned rectangles is itself an axis-aligned rectangle, directly computable, or empty.
- **Interview Difficulty:** a straightforward geometry problem once inclusion-exclusion is recognized.
- **One line memory trick:** add both areas, subtract the overlap once.

---

# Practice in the code editor

## Problem

Given the coordinates of two rectilinear rectangles in a 2D plane, return the total area covered by the two rectangles.

The first rectangle is defined by its bottom-left corner (ax1, ay1) and its top-right corner (ax2, ay2).

The second rectangle is defined by its bottom-left corner (bx1, by1) and its top-right corner (bx2, by2).

Rectilinear means the sides of both rectangles are parallel to the x and y axes. The total area is the area of their union: area(A) + area(B) minus the area of the overlap, so the overlapping region is counted only once. The overlap has width min(ax2, bx2) - max(ax1, bx1) and height min(ay2, by2) - max(ay1, by1); if either of these is zero or negative, the rectangles do not overlap and the overlap area is 0. Rectangles that only touch along an edge or at a corner have no overlap, and if one rectangle lies inside the other the answer is the area of the larger one.

Input format: a single line containing the eight integers ax1 ay1 ax2 ay2 bx1 by1 bx2 by2, separated by spaces.

Output format: print a single integer, the total area covered by the two rectangles.

## Examples

**Example 1**

```
Input:  ax1 = -3, ay1 = 0, ax2 = 3, ay2 = 4, bx1 = 0, by1 = -1, bx2 = 9, by2 = 2
Output: 45
```

The first rectangle has area 6 * 4 = 24 and the second has area 9 * 3 = 27. They overlap from (0, 0) to (3, 2), an area of 3 * 2 = 6. The total is 24 + 27 - 6 = 45.
**Example 2**

```
Input:  ax1 = -2, ay1 = -2, ax2 = 2, ay2 = 2, bx1 = -2, by1 = -2, bx2 = 2, by2 = 2
Output: 16
```

Both rectangles are the same 4 x 4 square, so the overlap is the whole square: 16 + 16 - 16 = 16.

## Constraints

- `-10^4 <= ax1 <= ax2 <= 10^4`
- `-10^4 <= ay1 <= ay2 <= 10^4`
- `-10^4 <= bx1 <= bx2 <= 10^4`
- `-10^4 <= by1 <= by2 <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Total area = area1 + area2 - overlap (inclusion-exclusion).

</details>

<details><summary>Hint 2</summary>

The overlap's width is min(ax2,bx2) - max(ax1,bx1), clamped to at least 0.

</details>

<details><summary>Hint 3</summary>

The overlap's height is min(ay2,by2) - max(ay1,by1), clamped to at least 0.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long ax1, ay1, ax2, ay2, bx1, by1, bx2, by2;
    cin >> ax1 >> ay1 >> ax2 >> ay2 >> bx1 >> by1 >> bx2 >> by2;

    // Write your solution here.
    // Print the total area covered by both rectangles.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long ax1 = sc.nextLong(), ay1 = sc.nextLong(), ax2 = sc.nextLong(), ay2 = sc.nextLong();
        long bx1 = sc.nextLong(), by1 = sc.nextLong(), bx2 = sc.nextLong(), by2 = sc.nextLong();

        // Write your solution here.
        // Print the total area covered by both rectangles.
    }
}

```

**python**

```python
def main():
    ax1, ay1, ax2, ay2, bx1, by1, bx2, by2 = map(int, input().split())

    # Write your solution here.
    # Print the total area covered by both rectangles.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [ax1, ay1, ax2, ay2, bx1, by1, bx2, by2] = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/).map(Number);

// Write your solution here.
// Print the total area covered by both rectangles.

```

## Sample test cases

**Test 1**

Input:

```
-3 0 3 4 0 -1 9 2
```

Expected output:

```
45
```
**Test 2**

Input:

```
-2 -2 2 2 -2 -2 2 2
```

Expected output:

```
16
```

