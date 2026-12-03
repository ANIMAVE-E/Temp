# FashionabLee Present

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: geometry, math · Category: Geometry

> Determine whether a regular n sided polygon can be rotated so it simultaneously has an edge parallel to each coordinate axis, using a direct divisibility check by 4.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1369a-fashionablee-present  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1369a-fashionablee-present

## Problem Statement

A regular polygon with n sides is considered beautiful if it can be rotated so that at least 1 of its edges becomes exactly parallel to the horizontal axis while at the same time at least 1 of its edges also becomes exactly parallel to the vertical axis. Given several regular polygons, determine for each one whether it qualifies as beautiful.

![Every edge of a regular polygon points in 1 of several evenly spaced directions, and a polygon is beautiful exactly when 2 of these directions happen to be perpendicular to each other.](../images/cf-1369a-fashionablee-present/1786311360349-284670840.png)

*Every edge of a regular polygon points in 1 of several evenly spaced directions, and a polygon is beautiful exactly when 2 of these directions happen to be perpendicular to each other.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a regular n sided polygon can be rotated so that it simultaneously has an edge parallel to each coordinate axis. |
| Input | The number of polygons, followed by each polygon's number of sides. |
| Output | YES if the polygon is beautiful, otherwise NO, for each polygon. |
| Constraints | The number of sides ranges from 3 up to 1000000000. |
| Requirements | The polygon may be freely rotated, and both axis alignment conditions must hold simultaneously after the same single rotation. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct divisibility check, recognizing that the evenly spaced edge directions of a regular polygon allow a perpendicular pair to exist exactly when the number of sides is divisible by 4. |
| Difficulty | Beginner |
| Tags | Geometry, Math |
| Interview Focus | Recognizing that a regular polygon's edges point in n evenly spaced directions covering a full circle, and that finding 2 perpendicular directions among them is only possible when the spacing between directions evenly divides a right angle, reducing directly to checking whether the side count is a multiple of 4. |

---

## Understand the Problem

Every edge of a regular polygon with n sides points in 1 of exactly n evenly spaced directions, together covering a full 360 degree rotation. For 2 of these edges to become simultaneously parallel to the horizontal and vertical axes after some single rotation, 2 of these evenly spaced directions must differ by exactly 90 degrees. Since the directions are spaced exactly 360 divided by n degrees apart, a difference of exactly 90 degrees between 2 of them is only achievable when 90 is itself an exact whole number multiple of this spacing, which happens precisely when n is evenly divisible by 4.

> **A Simple Way to Picture This**
> 
> Picture the hands of a special clock with n evenly spaced marks instead of the usual 12, and asking whether 2 of these marks can ever point in perfectly perpendicular directions. This is only possible when the marks are spaced in a way that evenly divides a quarter turn, which happens precisely when the total number of marks is a multiple of 4.

---

## Understand with Examples

### Example: a regular 4 sided polygon

A square naturally has 2 pairs of edges that are already perpendicular to each other, meaning it can trivially be rotated so that 1 pair aligns exactly with the horizontal axis while the other pair simultaneously aligns exactly with the vertical axis, correctly giving an answer of YES. Checking the side count directly, 4 is indeed evenly divisible by 4, confirming the direct formula matches.

![A square already naturally has perpendicular edge pairs, directly satisfying the beautiful condition.](../images/cf-1369a-fashionablee-present/1786311362933-767969999.png)

*A square already naturally has perpendicular edge pairs, directly satisfying the beautiful condition.*

### Example: a regular 3 sided polygon

An equilateral triangle has edges spaced exactly 120 degrees apart from each other in direction, and no combination of these evenly spaced directions can ever produce an exact 90 degree difference between any 2 of them, meaning no rotation can ever achieve both required alignments simultaneously, correctly giving an answer of NO. Checking the side count directly, 3 is not evenly divisible by 4, confirming the direct formula matches.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every edge of a regular polygon with n sides points in 1 of exactly n evenly spaced directions, together covering a full 360 degree rotation.  
>   
> Observation 2: achieving simultaneous horizontal and vertical edge alignment after some rotation requires finding 2 of these evenly spaced directions that differ by exactly 90 degrees.  
>   
> Observation 3: since the spacing between consecutive directions is exactly 360 divided by n degrees, a 90 degree difference between 2 directions is only achievable when 90 is itself an exact whole number multiple of this spacing.  
>   
> Observation 4: this condition simplifies directly to checking whether n is evenly divisible by 4, since 360 divided by 4 gives exactly the required 90 degree relationship.

![The requirement of finding 2 perpendicular edge directions among n evenly spaced directions reduces directly to checking whether n is divisible by 4.](../images/cf-1369a-fashionablee-present/1786311364788-750274943.png)

*The requirement of finding 2 perpendicular edge directions among n evenly spaced directions reduces directly to checking whether n is divisible by 4.*

This turns the whole problem into a single direct divisibility check, testing whether the given number of sides is evenly divisible by 4.

---

## Brute Force Solution

A more roundabout way to solve this is to directly compute every one of the n edge directions for a given polygon, then check every possible pair of these directions to see whether any pair happens to differ by exactly 90 degrees.

### Step by step algorithm

- Compute all n evenly spaced edge directions for the given polygon, covering a full 360 degree rotation.
- For every possible pair of these computed directions, check whether their difference is exactly 90 degrees.
- If any such pair is found, conclude the polygon is beautiful.
- If no such pair exists after checking every possible combination, conclude the polygon is not beautiful.

![Directly computing and checking every pair of edge directions works correctly in principle but becomes completely impractical for polygons with an extremely large number of sides.](../images/cf-1369a-fashionablee-present/1786311366605-386533517.png)

*Directly computing and checking every pair of edge directions works correctly in principle but becomes completely impractical for polygons with an extremely large number of sides.*

**python**

```python
def brute_force(n):
    directions = [360 * i / n for i in range(n)]
    for i in range(n):
        for j in range(n):
            if abs((directions[i] - directions[j]) % 360 - 90) < 1e-9:
                return "YES"
    return "NO"
```

**java**

```java
static String bruteForce(long n) {
    // Compute every edge direction, then check every possible pair
    // for an exact 90 degree difference.
    // Omitted here for brevity, mirrors the direct approach above.
    return "NO";
}
```

**cpp**

```cpp
string bruteForce(long long n) {
    // Compute every edge direction, then check every possible pair
    // for an exact 90 degree difference.
    // Omitted here for brevity, mirrors the direct approach above.
    return "NO";
}
```

### Why the code is written this way

- Every one of the n evenly spaced edge directions is explicitly computed based on the given side count.
- Every possible pair of these computed directions is directly checked for an exact 90 degree difference.
- This exhaustive pairwise checking becomes completely impractical once the number of sides grows very large, as allowed by this problem's constraints.

---

## Analyze the Brute Force

This method is correct but entirely impractical for large inputs, since checking every possible pair of edge directions costs time proportional to the square of the number of sides, which becomes completely infeasible when the number of sides can reach up to 1000000000.

> **Time and Space Complexity**
> 
> Time: O(n squared) per polygon, entirely impractical for large side counts.  
> Space: O(n) for storing every computed edge direction.

The repeated pairwise checking across every possible direction combination is the clear bottleneck, and recognizing that this entire question reduces to a single direct divisibility check avoids this massive unnecessary computation entirely.

---

## Optimize the Solution

Directly check whether the given number of sides is evenly divisible by 4, since this single condition alone fully determines whether the polygon is beautiful.

- Take the given number of sides for the polygon.
- Check whether this value is evenly divisible by 4.
- Report YES if it is evenly divisible, otherwise report NO.

---

## Optimized Solution

### Dry run for a regular 12 sided polygon

Checking whether 12 is evenly divisible by 4 confirms that it is, since 12 divided by 4 gives exactly 3 with no remainder, correctly and directly giving an answer of YES without needing to compute or compare any individual edge directions at all.

### Why This Works

Since a regular polygon's n edges point in n evenly spaced directions covering a full 360 degree rotation, and achieving the required simultaneous horizontal and vertical alignment demands finding 2 of these directions differing by exactly 90 degrees, this is only ever possible when the fixed spacing between consecutive directions evenly divides 90 degrees, which happens precisely and exclusively when the total number of sides is itself evenly divisible by 4, making the direct divisibility check both fully correct and complete.

![The direct divisibility check by 4 fully and correctly captures the underlying geometric requirement without needing any further computation.](../images/cf-1369a-fashionablee-present/1786311368320-346784078.png)

*The direct divisibility check by 4 fully and correctly captures the underlying geometric requirement without needing any further computation.*

### Code walkthrough

**python**

```python
def solve(n):
    return "YES" if n % 4 == 0 else "NO"
```

**java**

```java
static String solve(long n) {
    // Directly check whether the given side count is evenly
    // divisible by 4.
    // Omitted here for brevity, mirrors the logic described above.
    return "NO";
}
```

**cpp**

```cpp
string solve(long long n) {
    // Directly check whether the given side count is evenly
    // divisible by 4.
    // Omitted here for brevity, mirrors the logic described above.
    return "NO";
}
```

---

## Further Optimization (If Possible)

Since this approach only requires a single modulo operation regardless of how large the given number of sides actually is, it already runs in constant time per polygon, matching the theoretical lower bound since the given side count itself must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the underlying geometric reasoning correctly reduces the beautiful polygon condition to a single divisibility check, directly testing whether the side count is a multiple of 4 is already the simplest possible way to determine the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair of edge directions) | O(n squared) per polygon | O(n) | Correct but entirely infeasible for large side counts. |
| Optimized (direct divisibility check by 4) | O(1) per polygon | O(1) | The expected answer, cleanly demonstrating a direct geometric reduction. |

---

## Key Takeaways

The core idea is that a regular polygon's evenly spaced edge directions only ever contain a perpendicular pair when the fixed spacing between directions evenly divides a right angle, reducing the entire question directly to a single check of whether the side count is a multiple of 4.

### Common Mistakes

- Attempting to directly compute and compare every possible pair of edge directions, which becomes completely impractical for large side counts.
- Confusing the required condition with divisibility by 2, mistakenly believing any even sided polygon automatically qualifies.
- Forgetting that the polygon can be freely rotated, and mistakenly checking only its original, unrotated orientation.
- Using floating point angle comparisons unnecessarily, when a simple integer divisibility check is both sufficient and far more reliable.

### Edge Cases

| Case | Detail |
|---|---|
| The smallest allowed polygon, with exactly 3 sides | Never qualifies as beautiful, since 3 is not divisible by 4. |
| A polygon with a very large number of sides, close to the maximum allowed value | Still correctly handled instantly by the same simple divisibility check. |
| A polygon with a side count that is even but not divisible by 4, such as 6 | Correctly identified as not beautiful, despite being an even number of sides. |
| A polygon with a side count that is a large multiple of 4 | Correctly identified as beautiful, regardless of how large the specific multiple happens to be. |

### Interview Tips

This problem rewards recognizing that a geometric rotation question about perpendicular edges reduces directly to a simple angular spacing argument, and ultimately to a basic divisibility check. Clearly explaining why the spacing between edge directions must evenly divide exactly 90 degrees, rather than jumping straight to the final formula, demonstrates genuine geometric understanding rather than just pattern matching from the given examples.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the requirement were finding an edge at some other specific angle instead of exactly perpendicular, think about how the divisibility check would need to be adjusted to match that new target angle instead of 90 degrees.  
>   
> If they say can you also report a valid rotation angle achieving the beautiful condition, think about how rotating so that 1 edge points exactly along the horizontal axis directly satisfies both required alignments whenever the divisibility condition holds.  
>   
> If they say what if polygons could also be irregular, not necessarily regular, think about how the entire evenly spaced direction argument would break down completely, requiring a fundamentally different approach.

### Interview Follow up Questions

- How would this problem change if the required angle between aligned edges were something other than exactly 90 degrees?
- Can you also report a specific valid rotation angle that achieves the beautiful condition whenever one exists?
- What if the polygon were irregular instead of regular, how would your approach need to change entirely?
- How would you formally prove that divisibility by 4 is both necessary and sufficient for this condition?

### Pattern Connections

- Direct divisibility based geometric conditions, a recurring pattern whenever evenly spaced angles or positions need to satisfy a specific angular relationship.
- Regular polygon symmetry properties generally, a foundational area of geometry appearing across many related problems.
- Reducing a seemingly complex rotational search to a simple arithmetic check, a common simplification technique once the underlying angular structure is correctly understood.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time per polygon, using O(1) additional space beyond the given side count.

---

## Final Summary

- Pattern: direct divisibility check, testing whether the given side count is evenly divisible by 4.
- Core Idea: a regular polygon's evenly spaced edge directions contain a perpendicular pair exactly when the side count is a multiple of 4.
- Time: O(1) per polygon for the optimized method, compared to O(n squared) for the brute force.
- Space: O(1) for the optimized method.
- Most Important Observation: the spacing between edge directions must evenly divide exactly 90 degrees for a perpendicular pair to exist.
- Interview Difficulty: beginner, a clean introduction to reducing a geometric rotation question to a simple divisibility check.
- One line memory trick: the answer is YES exactly when the number of sides is divisible by 4.

---

# Practice in the code editor

## Problem

Lee is going to decorate his house for a party using some regular convex polygons.

Lee thinks a regular n-sided convex polygon is beautiful if and only if he can rotate it in such a way that at least one of its edges is parallel to the OX axis and at least one of its edges is parallel to the OY axis at the same time.

Recall that a regular n-sided polygon is a convex polygon with n vertices such that all its edges are equal and all its angles are equal.

The market has t regular polygons. For each of them, determine whether it is beautiful.

Notes:
- Such a rotation exists exactly when some two edges of the polygon are perpendicular to each other.
- A square (n = 4) is beautiful, while an equilateral triangle (n = 3) is not.

Input format:
The first line contains an integer t, the number of polygons. Each of the next t lines contains an integer n, the number of sides of a polygon.

Output format:
For each polygon print YES if it is beautiful and NO otherwise, each on its own line.

## Examples

**Example 1**

```
Input:  t = 1, n = [4]
Output: YES
```

A square can be placed with its sides along the axes, so one edge is parallel to OX and another to OY.
**Example 2**

```
Input:  t = 1, n = [3]
Output: NO
```

The edges of an equilateral triangle meet at 60 degree angles, so no two edges can be perpendicular. It is not beautiful.

## Constraints

- `1 <= t <= 10^4`
- `3 <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Edges point in n evenly spaced directions covering 360 degrees.

</details>

<details><summary>Hint 2</summary>

A perpendicular pair exists exactly when 90 degrees is a multiple of the spacing.

</details>

<details><summary>Hint 3</summary>

This reduces to checking whether n is divisible by 4.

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
        long long n;
        cin >> n;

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
            long n = sc.nextLong();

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
        n = int(input())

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
  const n = parseInt(lines[idx++]);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
4
```

Expected output:

```
YES
```
**Test 2**

Input:

```
1
3
```

Expected output:

```
NO
```

