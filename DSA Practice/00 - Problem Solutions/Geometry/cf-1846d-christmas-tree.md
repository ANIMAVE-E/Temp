# Christmas Tree

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: geometry, math, simulation · Category: Geometry

> Find the total combined area of several triangular tree branches, correctly subtracting overlap between consecutive branches using similar triangle scaling.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1846d-christmas-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1846d-christmas-tree

## Problem Statement

A vertical trunk has several triangular branches attached at different heights. Each branch is an isosceles triangle with a given base width and a given height, with its base centered on the trunk and its apex pointing straight upward. The base of each branch is located at a given height along the trunk, with all base heights given in strictly increasing order. Some branches may visually overlap with the branch immediately above them. Find the total area actually covered by all the branches combined, counting any overlapping regions only once.

![Each triangular branch has its base centered on the trunk and narrows linearly to a point at the top, with consecutive branches sometimes overlapping near their tips.](../images/cf-1846d-christmas-tree/1786312337927-901995655.png)

*Each triangular branch has its base centered on the trunk and narrows linearly to a point at the top, with consecutive branches sometimes overlapping near their tips.*

| Field | Detail |
|---|---|
| Problem Summary | Find the total combined area covered by several triangular tree branches, correctly accounting for any overlap between consecutive branches. |
| Input | The number of branches, the shared base width, the shared height, and the strictly increasing base heights of every branch. |
| Output | A single real number, the total combined area, accurate to within a small error tolerance. |
| Constraints | Number of branches, base width, and height each up to 2e5, base heights up to 1e9, with the total branch count across all test cases bounded. |
| Requirements | Correctly avoid double counting any region where 2 consecutive branches overlap near their tips. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sum of individual shape areas minus pairwise overlap correction between consecutive shapes, using similar triangle scaling to compute each overlap directly. |
| Difficulty | Intermediate |
| Tags | Geometry, Math, Simulation |
| Interview Focus | Recognizing that since every branch narrows at the exact same rate, only consecutive branches can ever overlap, and each such overlap region is itself a smaller triangle similar to the original, whose area scales with the square of the reduced overlap height. |

---

## Understand the Problem

Every branch is shaped identically, an isosceles triangle whose width shrinks linearly from the full base width at its own base height down to 0 exactly 1 height unit's worth above, at its apex. If 2 consecutive branches are close enough in base height that the lower branch's apex would extend above the upper branch's own base height, their triangular shapes overlap in the region between the upper branch's base and the lower branch's apex. Since the upper branch, having started more recently, is always wider than the lower branch at any shared height within this overlap, the actual covered width in that region is the lower branch's shrinking width, which itself traces out a smaller triangle similar to the original branch shape.

> **A Simple Way to Picture This**
> 
> Picture 2 branches, an older one below and a newer one above, both narrowing upward at the same rate. Where they overlap, the newer branch is always the wider one, so the union of both branches in that overlapping strip is fully determined by tracing the shrinking outline of the older, lower branch.

---

## Understand with Examples

### Example: base width 4, height 2, branches at heights 1, 4, 5

The branch at height 1 has its apex at height 3, well below the next branch's base at height 4, so these 2 branches do not overlap at all. The branch at height 4 has its apex at height 6, while the next branch begins at height 5, so these 2 branches do overlap between heights 5 and 6, a region 1 unit tall. Each full branch has area 4, giving 12 total before correction, and the overlap region forms a smaller similar triangle with a reduced height of 1 instead of the original 2, giving an overlap area of 1. Subtracting this overlap gives a final combined area of 11.

![Only the pair of branches whose base and apex heights are close enough actually overlap, forming a smaller similar triangle in the shared region.](../images/cf-1846d-christmas-tree/1786312339977-151460813.png)

*Only the pair of branches whose base and apex heights are close enough actually overlap, forming a smaller similar triangle in the shared region.*

### Example: base width 1, height 200000, branches at heights 1 and 200000

The first branch's apex reaches height 200001, extending just 1 unit above the second branch's base at height 200000. This tiny overlap region forms an extremely small similar triangle, since its reduced height is only 1 unit out of the full 200000 unit height, making its area a very small fraction of a single full branch's area, matching the expected result of just barely under 200000.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since every branch shares the exact same base width and height, and narrows to 0 at the same fixed rate, 2 branches can only ever overlap if their base heights differ by less than the shared branch height.  
>   
> Observation 2: because base heights are strictly increasing, if 2 consecutive branches do not overlap, then no branch further apart can possibly overlap either, meaning only immediately consecutive pairs ever need to be checked.  
>   
> Observation 3: within any overlapping region, the more recently based branch is always the wider one, so the actual overlap width exactly matches the older branch's own shrinking outline.  
>   
> Observation 4: this overlap region is itself a smaller triangle, similar in shape to a full branch, whose area scales with the square of its reduced height relative to the full branch height, following the standard similar triangle area scaling relationship.

![Because the branches narrow at identical rates, only consecutive pairs can ever overlap, letting the total area be found with a single pass comparing neighboring base heights.](../images/cf-1846d-christmas-tree/1786312341845-694790119.png)

*Because the branches narrow at identical rates, only consecutive pairs can ever overlap, letting the total area be found with a single pass comparing neighboring base heights.*

This turns the problem into summing every branch's full individual area, then subtracting a similar-triangle overlap correction for every consecutive pair of branches whose base heights are close enough to overlap.

---

## Brute Force Solution

A more roundabout way to solve this is to numerically approximate the total combined area by slicing the entire height range into many thin horizontal strips, and at every strip computing the maximum width among all branches that are active at that height, then summing up each strip's contribution.

### Step by step algorithm

- Determine the full height range spanned by every branch, from the very first base height to the very last branch's apex height.
- Divide this range into a very large number of extremely thin horizontal strips.
- For every strip, compute the width of every branch that is active at that strip's height, and take the maximum such width.
- Sum up every strip's width multiplied by its thin height to approximate the total combined area.

![Numerically slicing the whole height range into thin strips and summing the widest active branch at each strip approximates the correct total area, but never gives an exact result and is far slower than needed.](../images/cf-1846d-christmas-tree/1786312343644-664126554.png)

*Numerically slicing the whole height range into thin strips and summing the widest active branch at each strip approximates the correct total area, but never gives an exact result and is far slower than needed.*

**python**

```python
def brute_force(ys, d, h, steps=2_000_000):
    lo = ys[0]
    hi = ys[-1] + h
    dy = (hi - lo) / steps
    area = 0.0
    for i in range(steps):
        y = lo + (i + 0.5) * dy
        best = 0.0
        for yi in ys:
            if yi <= y <= yi + h:
                best = max(best, d * (1 - (y - yi) / h))
        area += best * dy
    return area
```

**java**

```java
static double bruteForce(long[] ys, long d, long h, int steps) {
    // Slice the full height range into many thin strips and
    // sum the widest active branch width at each strip.
    // Omitted here for brevity, mirrors the approach above.
    return 0.0;
}
```

**cpp**

```cpp
double bruteForce(vector<long long>& ys, long long d, long long h, int steps) {
    // Slice the full height range into many thin strips and
    // sum the widest active branch width at each strip.
    // Omitted here for brevity, mirrors the approach above.
    return 0.0;
}
```

### Why the code is written this way

- The full height range is divided into a very large number of thin strips to approximate the true continuous area.
- At every strip, every branch is individually checked for whether it is currently active at that height, giving quadratic style behavior.
- The maximum active width at each strip is taken, since the combined shape's true outline is the upper envelope of every active branch.

---

## Analyze the Brute Force

This method only produces an approximate answer, never an exact one, and its accuracy depends entirely on how many thin strips are used, requiring an impractically large number of strips to reach the required precision. It is also far too slow given this problem's constraints, since checking every branch at every strip scales with the product of the branch count and the strip count.

> **Time and Space Complexity**
> 
> Time: O(branch count times strip count), and still only approximate.  
> Space: O(branch count) for storing the branch base heights.

Since an exact closed form calculation exists using similar triangle scaling, there is no need to rely on any slow or imprecise numerical approximation here.

---

## Optimize the Solution

Sum up the full area of every individual branch, then subtract an exact overlap correction for every consecutive pair of branches whose base height gap is smaller than the shared branch height, using the similar triangle area scaling relationship to compute each overlap directly.

- Compute the area of a single full branch using the standard triangle area formula.
- Multiply this single branch area by the total number of branches to get the uncorrected total.
- For every consecutive pair of branches, compute the gap between their base heights.
- If this gap is smaller than the shared branch height, compute the reduced overlap height as the branch height minus the gap, and subtract the resulting smaller similar triangle's area from the running total.

---

## Optimized Solution

### Dry run for base width 6, height 6, branches at heights 1, 2, 3, 4

Each full branch has area 18, giving 72 total before correction across all 4 branches. Every consecutive pair has a base height gap of exactly 1, which is smaller than the branch height of 6, giving a reduced overlap height of 5 for each of the 3 consecutive pairs. Each such overlap has area 12.5, following the similar triangle scaling relationship, for a total correction of 37.5. Subtracting this from 72 gives the final combined area of 34.5, exactly matching the expected result.

### Why This Works

Since every branch narrows at the exact same fixed rate, base heights that are close enough guarantee overlap only with the immediately next branch, never with any branch further away, because if 2 consecutive branches already do not overlap, every base height gap beyond that must be even larger. Within any overlapping region, the more recently based branch is always the wider one, meaning the union area in that region is entirely defined by the older, lower branch's own shrinking outline, which forms a smaller triangle similar to a full branch. Since similar triangles scale their area by the square of their linear scale factor, this smaller triangle's area is exactly the full branch area multiplied by the squared ratio of the reduced overlap height to the full branch height.

![Each overlap correction is computed directly using the similar triangle area scaling relationship, giving an exact result without any numerical approximation.](../images/cf-1846d-christmas-tree/1786312345418-66792895.png)

*Each overlap correction is computed directly using the similar triangle area scaling relationship, giving an exact result without any numerical approximation.*

### Code walkthrough

**python**

```python
def solve(ys, d, h):
    n = len(ys)
    total = n * 0.5 * d * h
    for i in range(n - 1):
        gap = ys[i + 1] - ys[i]
        if gap < h:
            overlap_height = h - gap
            total -= 0.5 * d * overlap_height * overlap_height / h
    return total
```

**java**

```java
static double solve(long[] ys, long d, long h) {
    int n = ys.length;
    double total = n * 0.5 * d * h;
    for (int i = 0; i < n - 1; i++) {
        long gap = ys[i + 1] - ys[i];
        if (gap < h) {
            long overlapHeight = h - gap;
            total -= 0.5 * d * overlapHeight * overlapHeight / (double) h;
        }
    }
    return total;
}
```

**cpp**

```cpp
double solve(vector<long long>& ys, long long d, long long h) {
    int n = ys.size();
    double total = n * 0.5 * d * h;
    for (int i = 0; i < n - 1; i++) {
        long long gap = ys[i + 1] - ys[i];
        if (gap < h) {
            long long overlapHeight = h - gap;
            total -= 0.5 * d * overlapHeight * overlapHeight / (double) h;
        }
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since this approach already performs only a single pass through the branches, doing a constant amount of work per consecutive pair, it already runs in time directly proportional to the number of branches, matching the theoretical lower bound since every branch's base height must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every consecutive pair's overlap is correctly identified and subtracted using similar triangle scaling, this already gives the exact answer without needing any further refinement or approximation.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (numerically slice and sum thin strips) | O(branch count times strip count), only approximate | O(branch count) | Never exact and far too slow, not viable given the constraints. |
| Optimized (similar triangle overlap subtraction) | O(branch count) | O(1) beyond reading input | The expected answer, giving an exact result in a single linear pass. |

---

## Key Takeaways

The core idea is that since every branch narrows at an identical fixed rate, only immediately consecutive branches can ever overlap, and each such overlap forms a smaller triangle similar to a full branch, whose area is found directly using the similar triangle area scaling relationship.

### Common Mistakes

- Forgetting that non-consecutive branches can never overlap if their immediately neighboring pairs already do not overlap, and unnecessarily checking every possible pair.
- Using a linear area scaling factor instead of correctly squaring the reduced height ratio for the similar triangle overlap area.
- Forgetting to skip the overlap subtraction entirely when the base height gap is already at least as large as the branch height.
- Using integer arithmetic throughout and losing the required fractional precision in the final area.

### Edge Cases

| Case | Detail |
|---|---|
| Only a single branch present | Correctly requires no overlap correction at all, since there is no neighboring branch to overlap with. |
| Every consecutive pair's base height gap exactly equals the branch height | Correctly requires no overlap correction, since the branches exactly touch at a single point without any actual overlapping area. |
| Every branch densely packed with very small base height gaps | Still correctly handled, since each overlap correction only ever depends on its own immediately neighboring pair. |
| Very large base heights and branch heights near the given limits | Requires using a wide enough numeric type and floating point precision to avoid overflow or rounding errors. |

### Interview Tips

This problem rewards recognizing the similar triangle relationship that lets an overlapping region be computed directly through a simple scaling formula, rather than resorting to any numerical integration. Clearly explaining why only consecutive pairs ever need to be checked, using the strictly increasing base height ordering, demonstrates a solid geometric proof alongside the final implementation.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the branches could have different base widths or heights from each other, think about how the overlap region would then need to be computed using the actual intersection of 2 differently shaped triangles rather than a simple similar triangle scaling.  
>   
> If they say can you prove non-consecutive branches never overlap, think about how the strictly increasing base heights guarantee that any gap beyond an already non-overlapping neighboring pair must be even larger.  
>   
> If they say what if 3 or more branches could overlap simultaneously in the same region, think about whether an inclusion exclusion correction would be needed, and whether the specific narrowing rate guarantees this never actually happens here.

### Interview Follow up Questions

- How would you prove that non-consecutive branches can never overlap given the problem's constraints?
- What would change if the branches had differing base widths or heights from one another?
- Can you explain precisely why the overlap region's area follows the similar triangle scaling relationship?
- How would you adapt this approach if 3 or more branches could overlap in the exact same region simultaneously?

### Pattern Connections

- Similar shape area scaling problems generally, where a smaller overlapping region shares the same proportions as the original larger shape.
- Sum of areas minus pairwise overlap correction, a common technique whenever only adjacent elements can ever overlap due to a sorted ordering.
- Geometric problems relying on strictly increasing input ordering to bound which pairs of elements ever need to be directly compared.

> **Complexity Summary**
> 
> The optimized method runs in O(branch count) time using a single linear pass, with O(1) extra space beyond the input itself.

---

## Final Summary

- Pattern: sum of individual triangle areas minus pairwise overlap correction using similar triangle scaling.
- Core Idea: only immediately consecutive branches can ever overlap, and each overlap forms a smaller triangle similar to a full branch.
- Time: O(branch count) for the optimized linear pass, compared to an approximate and far slower numerical slicing approach.
- Space: O(1) extra space for the optimized method, beyond storing the input base heights.
- Most Important Observation: overlap area scales with the square of the reduced overlap height relative to the full branch height.
- Interview Difficulty: intermediate, combining a geometric proof about adjacency with a similar triangle area formula.
- One line memory trick: sum every branch's area, then subtract the squared scaled overlap for every touching consecutive pair.

---

# Practice in the code editor

## Problem

Vlad and Nastya decorated a Christmas tree. The tree consists of a vertical trunk with n triangular branches. Every branch is an isosceles triangle with base d and height h. The base of the i-th branch is horizontal, lies at height y_i above the ground and is centred on the trunk, and the apex of the branch is on the trunk at height y_i + h.

The heights are given in strictly increasing order, y_1 < y_2 < ... < y_n. Branches may overlap: when y_{i+1} < y_i + h, the upper part of branch i is covered by branch i + 1.

Find the area of the whole tree, that is, the area of the union of all the branches. Overlapping parts are counted only once. The trunk itself has no area.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains three integers n, d and h: the number of branches, the base length and the height of each branch. The second line contains n integers y_1, y_2, ..., y_n, the heights of the bases, in strictly increasing order.

Output format: for each test case print the area of the union of all triangles with exactly 7 digits after the decimal point.

## Examples

**Example 1**

```
Input:  t = 5, (n, d, h, y) = (3, 4, 2, [1,4,5]), (1, 5, 1, [3]), (4, 6, 6, [1,2,3,4]), (2, 1, 200000, [1,200000]), (2, 4, 3, [9,11])
Output: 11.0000000
2.5000000
34.5000000
199999.9999975
11.3333333
```

First test: each triangle has area 4 * 2 / 2 = 4. The gap between y = 1 and y = 4 is at least h, so the first triangle counts fully. Between y = 4 and y = 5 the gap is 1 < h, so the top part of height 1 (base 2, area 1) is hidden under the next triangle and the second counts 3. The last counts 4. Total 4 + 3 + 4 = 11.
**Example 2**

```
Input:  t = 1, n = 3, d = 3, h = 3, y = [1,2,4]
Output: 11.0000000
```

Each triangle alone has area 4.5. The first is covered above height 1 by the next one, losing a triangle of height 2 and base 2 (area 2), so it adds 2.5. The second loses a triangle of height 1 and base 1 (area 0.5), adding 4. The last adds 4.5. Total 11.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n, d, h <= 2 * 10^5`
- `1 <= y_i <= 10^9`
- `y_1 < y_2 < ... < y_n`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

Only consecutive branches can ever overlap, since base heights are strictly increasing.

</details>

<details><summary>Hint 2</summary>

An overlap forms a smaller triangle similar to a full branch.

</details>

<details><summary>Hint 3</summary>

Similar triangle area scales with the square of the linear scale factor.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        long long n, d, h;
        cin >> n >> d >> h;
        vector<long long> y(n);
        for (auto &v : y) cin >> v;

        // Write your solution here.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            long n = sc.nextLong(), d = sc.nextLong(), h = sc.nextLong();
            long[] y = new long[(int) n];
            for (int i = 0; i < n; i++) y[i] = sc.nextLong();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, d, h = map(int, input().split())
        y = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [n, d, h] = lines[idx++].split(' ').map(Number);
  const y = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
5
3 4 2
1 4 5
1 5 1
3
4 6 6
1 2 3 4
2 1 200000
1 200000
2 4 3
9 11
```

Expected output:

```
11.0000000
2.5000000
34.5000000
199999.9999975
11.3333333
```

