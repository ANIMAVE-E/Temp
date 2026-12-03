# Draw a Square

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: geometry, math · Category: Geometry

> Determine whether 4 points sitting on the coordinate axes at given distances from the origin form a valid square, using a direct 4 way equality check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2074a-square-time  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2074a-square-time

## Problem Statement

Given 4 positive integers describing how far 4 points sit from the origin along each of the 4 directions on the axes, negative l on the left, r on the right, negative d below, and u above, determine whether connecting these 4 points in order forms a valid square.

![Since these 4 points always sit exactly on the 2 coordinate axes, connecting them always forms a diamond shape with perpendicular diagonals meeting at the origin, and whether this diamond is a true square depends entirely on how these 4 distances compare to each other.](../images/cf-2074a-square-time/1786311215999-309095453.png)

*Since these 4 points always sit exactly on the 2 coordinate axes, connecting them always forms a diamond shape with perpendicular diagonals meeting at the origin, and whether this diamond is a true square depends entirely on how these 4 distances compare to each other.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether 4 points sitting on the coordinate axes at given distances from the origin form a valid square when connected. |
| Input | The number of test cases, followed by each test case's 4 distance values. |
| Output | Yes if the 4 points form a valid square, otherwise No, for each test case. |
| Constraints | Every distance value is between 1 and 10. |
| Requirements | The 4 points sit on the 4 axis directions, forming a quadrilateral with diagonals along the horizontal and vertical axes. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct geometric condition checking, recognizing that the resulting shape is always a diamond with perpendicular diagonals, and determining exactly when this diamond becomes a true square. |
| Difficulty | Beginner |
| Tags | Geometry, Math |
| Interview Focus | Recognizing that since the diagonals of the resulting shape always lie exactly on the coordinate axes and always intersect at the origin, a true square requires both diagonals to be bisected equally by the origin and to share exactly the same total length, directly reducing to a simple equality check among the 4 given distances. |

---

## Understand the Problem

Since the 4 given points always sit exactly on the horizontal and vertical axes, connecting them in order always produces a quadrilateral whose 2 diagonals lie exactly along these same 2 axes, always meeting exactly at the origin and always perpendicular to each other. For this quadrilateral to be a genuine square, both diagonals must be exactly bisected by their intersection point, meaning the left and right distances must match each other, and separately the down and up distances must match each other, and additionally both diagonals must share exactly the same total length, meaning the horizontal distance pair must match the vertical distance pair as well.

> **A Simple Way to Picture This**
> 
> Picture a kite shape whose crossing strings always meet at a fixed central point, where the kite becomes a perfectly symmetric diamond shape only when each string is split into 2 exactly equal halves, and both strings also happen to be exactly the same total length as each other. Checking these simple equal length conditions directly determines whether the resulting kite shape is a true square.

---

## Understand with Examples

### Example: distances 2, 2, 2, 2

Since the left and right distances are both exactly 2, the horizontal diagonal is perfectly bisected by the origin. Since the down and up distances are also both exactly 2, the vertical diagonal is likewise perfectly bisected. Since both diagonals also share the exact same total length of 4, every required condition for a true square is satisfied, correctly giving an answer of Yes.

![When all 4 given distances are exactly equal, every condition required for a true square is automatically satisfied.](../images/cf-2074a-square-time/1786311217965-806865762.png)

*When all 4 given distances are exactly equal, every condition required for a true square is automatically satisfied.*

### Example: distances 1, 2, 3, 4

Since the left distance of 1 does not match the right distance of 2, the horizontal diagonal is not evenly bisected by the origin at all, immediately disqualifying this configuration from ever forming a true square, correctly giving an answer of No without needing to check any further conditions.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since the 4 given points always sit exactly on the coordinate axes, the resulting quadrilateral's diagonals always lie exactly along these same axes and always meet exactly at the origin.  
>   
> Observation 2: for a true square, both diagonals must be perfectly bisected by their intersection point, requiring the left and right distances to match each other, and separately the down and up distances to match each other.  
>   
> Observation 3: a true square additionally requires both diagonals to share exactly the same total length, meaning the horizontal distance pair's combined length must equal the vertical distance pair's combined length.  
>   
> Observation 4: combining every one of these required conditions together reduces directly to checking whether all 4 given distances are exactly equal to each other.

![Combining every required condition for a true square directly reduces to a single simple check that all 4 given distances are exactly equal.](../images/cf-2074a-square-time/1786311219524-993657038.png)

*Combining every required condition for a true square directly reduces to a single simple check that all 4 given distances are exactly equal.*

This turns the whole problem into a single direct equality check among the 4 given distance values, with no further computation needed.

---

## Brute Force Solution

A more roundabout way to solve this is to directly compute the actual coordinates of all 4 given points, then explicitly compute the length of every side and every angle of the resulting quadrilateral, checking each one individually against the formal definition of a square.

### Step by step algorithm

- Compute the exact coordinates of all 4 given points based on their given distances from the origin.
- Compute the length of every one of the 4 sides connecting these points in order.
- Check whether all 4 computed side lengths are exactly equal to each other.
- Separately verify that every inner angle of the resulting quadrilateral is exactly 90 degrees, confirming a true square only if every one of these checks passes.

![Directly computing every side length and every angle explicitly works correctly but performs far more computation than is ever actually necessary here.](../images/cf-2074a-square-time/1786311221172-874645790.png)

*Directly computing every side length and every angle explicitly works correctly but performs far more computation than is ever actually necessary here.*

**python**

```python
import math

def brute_force(l, r, d, u):
    points = [(-l, 0), (0, u), (r, 0), (0, -d)]

    def dist(p1, p2):
        return math.hypot(p1[0] - p2[0], p1[1] - p2[1])

    sides = [dist(points[i], points[(i + 1) % 4]) for i in range(4)]
    if not all(abs(s - sides[0]) < 1e-9 for s in sides):
        return "No"

    def dot(v1, v2):
        return v1[0] * v2[0] + v1[1] * v2[1]

    for i in range(4):
        p0, p1, p2 = points[i], points[(i + 1) % 4], points[(i + 2) % 4]
        v1 = (p0[0] - p1[0], p0[1] - p1[1])
        v2 = (p2[0] - p1[0], p2[1] - p1[1])
        if abs(dot(v1, v2)) > 1e-9:
            return "No"
    return "Yes"
```

**java**

```java
static String bruteForce(int l, int r, int d, int u) {
    // Compute exact coordinates, then explicitly check every side
    // length and every angle against the formal square definition.
    // Omitted here for brevity, mirrors the direct approach above.
    return "No";
}
```

**cpp**

```cpp
string bruteForce(int l, int r, int d, int u) {
    // Compute exact coordinates, then explicitly check every side
    // length and every angle against the formal square definition.
    // Omitted here for brevity, mirrors the direct approach above.
    return "No";
}
```

### Why the code is written this way

- Every one of the 4 point coordinates is explicitly computed based on the given distances.
- Every side length and every inner angle is explicitly computed and checked against the formal square definition.
- This approach performs a substantial amount of geometric computation that turns out to be unnecessary given the specific structure of this problem.

---

## Analyze the Brute Force

This method is correct, and given this problem's very small constraints, it remains fast enough in practice, but it performs considerably more computation than necessary, since the specific axis aligned structure of the given points allows the entire square condition to reduce to a much simpler direct check.

> **Time and Space Complexity**
> 
> Time: O(1) per test case, involving a small, fixed number of geometric computations.  
> Space: O(1) beyond storing the 4 point coordinates.

Since both this brute force approach and the simplified direct check run in constant time here, the real benefit of the simplified approach is its clarity and directness, avoiding any unnecessary geometric computation entirely.

---

## Optimize the Solution

Directly check whether all 4 given distances are exactly equal to each other, since this single condition alone fully determines whether the resulting shape is a true square.

- Compare the left distance and the right distance for exact equality.
- Compare the down distance and the up distance for exact equality.
- Compare either of these matched pairs against the other pair for exact equality.
- Report Yes only if every one of these comparisons confirms equality, otherwise report No.

---

## Optimized Solution

### Dry run for distances 2, 2, 2, 2

Comparing the left distance of 2 against the right distance of 2 confirms equality. Comparing the down distance of 2 against the up distance of 2 also confirms equality. Comparing these 2 matched pairs against each other confirms they are also equal, satisfying every required condition and correctly giving an answer of Yes.

### Why This Works

Since the 4 given points always sit exactly on the coordinate axes, the resulting quadrilateral's diagonals always lie exactly along these axes, always intersecting exactly at the origin and always perpendicular to each other, meaning the only remaining requirements for a true square are that both diagonals are exactly bisected by the origin and that both diagonals share exactly the same total length, conditions which together are fully and completely captured by checking that all 4 given distances are exactly equal to each other.

![The specific axis aligned structure of this problem allows the full formal square definition to reduce directly to a single simple equality check.](../images/cf-2074a-square-time/1786311222903-412906010.png)

*The specific axis aligned structure of this problem allows the full formal square definition to reduce directly to a single simple equality check.*

### Code walkthrough

**python**

```python
def solve(l, r, d, u):
    return "Yes" if l == r == d == u else "No"
```

**java**

```java
static String solve(int l, int r, int d, int u) {
    // Directly check whether all 4 given distances are exactly
    // equal to each other.
    // Omitted here for brevity, mirrors the logic described above.
    return "No";
}
```

**cpp**

```cpp
string solve(int l, int r, int d, int u) {
    // Directly check whether all 4 given distances are exactly
    // equal to each other.
    // Omitted here for brevity, mirrors the logic described above.
    return "No";
}
```

---

## Further Optimization (If Possible)

Since this approach only requires a small, fixed number of direct comparisons among the 4 given values, it already runs in constant time per test case, matching the theoretical lower bound since every given distance value must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the underlying geometric reasoning correctly reduces the square condition to a single equality check, directly comparing all 4 given distances is already the simplest possible way to determine the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explicit side length and angle checking) | O(1) per test case | O(1) | Correct and fast enough here, though it performs unnecessary geometric computation. |
| Optimized (direct 4 way equality check) | O(1) per test case | O(1) | The expected answer, cleanly demonstrating a simplified geometric reduction. |

---

## Key Takeaways

The core idea is that the specific axis aligned structure of the given points reduces the entire formal square definition down to a single, simple check that all 4 given distance values are exactly equal to each other.

### Common Mistakes

- Overcomplicating the problem by explicitly computing side lengths and angles, when the specific axis aligned structure allows a much simpler direct check.
- Forgetting that all 4 given distances need to match, not just the horizontal pair or just the vertical pair alone.
- Assuming any rhombus shaped quadrilateral automatically qualifies as a square, without also verifying the diagonals share the same total length.
- Mixing up which given distance corresponds to which specific direction, leading to an incorrect comparison.

### Edge Cases

| Case | Detail |
|---|---|
| All 4 given distances happen to be identical | Always correctly forms a true square, regardless of the specific shared value. |
| The horizontal pair matches but the vertical pair does not | Correctly disqualified, since the vertical diagonal would not be evenly bisected. |
| Both pairs are individually matched but differ from each other | Correctly disqualified, since this forms a rhombus with unequal diagonal lengths, not a true square. |
| The smallest and largest allowed distance values used together | Correctly handled by the same simple direct equality check regardless of the specific magnitudes involved. |

### Interview Tips

This problem rewards recognizing that a specific geometric structure, here points constrained to lie exactly on the coordinate axes, can dramatically simplify what might initially look like a more general square verification problem. Clearly explaining the underlying diagonal bisection and equal length reasoning behind the final simple equality check demonstrates solid geometric intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the 4 points were not constrained to lie exactly on the coordinate axes, think about how the more general side length and angle checking approach would then become genuinely necessary.  
>   
> If they say can you also determine the resulting square's exact side length when one exists, think about how it can be directly computed from the shared distance value using the standard diagonal to side length relationship for a square.  
>   
> If they say what if the points could also form some other special quadrilateral, like a rectangle instead of specifically a square, think about how only the equal diagonal length condition would then be required, without needing the bisection conditions to also produce equal side lengths specifically.

### Interview Follow up Questions

- How would this approach need to change if the 4 points were not constrained to lie exactly on the coordinate axes?
- Can you also compute the resulting square's exact side length whenever a valid square is found?
- What if the problem instead asked about forming a rectangle rather than specifically a square, how would the condition change?
- How would you extend this reasoning to check for other special quadrilateral shapes given similarly constrained points?

### Pattern Connections

- Direct geometric condition simplification, a recurring technique whenever a specific problem structure allows a general formal definition to reduce to a much simpler check.
- Diagonal based quadrilateral classification, a foundational geometric concept distinguishing squares, rectangles, and rhombuses from each other.
- Axis aligned geometry problems generally, where constraining points to lie on specific lines often unlocks significant simplifications.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time per test case, using O(1) additional space beyond the 4 given distance values.

---

## Final Summary

- Pattern: direct geometric condition checking, reducing the formal square definition to a single simple equality check.
- Core Idea: since the given points always lie exactly on the coordinate axes, a true square requires all 4 given distances to be exactly equal.
- Time: O(1) per test case for the optimized method, matching the brute force in this problem's small constraints.
- Space: O(1) for the optimized method.
- Most Important Observation: both diagonal bisection and equal diagonal length conditions together reduce to checking all 4 distances match.
- Interview Difficulty: beginner, a clean introduction to simplifying a geometric definition using a specific problem structure.
- One line memory trick: the answer is Yes exactly when all 4 given distances are equal to each other.

---

# Practice in the code editor

## Problem

You are given four positive integers l, r, d and u. Consider the four points (-l, 0), (r, 0), (0, -d) and (0, u) on the coordinate plane: two of them lie on the x axis on opposite sides of the origin, and two lie on the y axis on opposite sides of the origin.

Determine whether these four points can be used as the vertices of a square. A square here is a polygon with 4 vertices, all sides of equal length and all interior angles equal (90 degrees), whose edges do not intersect each other.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains four integers l, r, d and u.

Output format: For each test case print one line containing Yes if the four points form a square and No otherwise, written exactly like that.

## Examples

**Example 1**

```
Input:  t = 1
(l, r, d, u) = (2, 2, 2, 2)
Output: Yes
```

The points are (-2, 0), (2, 0), (0, -2) and (0, 2). Going around them in order, every side has length sqrt(2^2 + 2^2) and both diagonals have length 4, so they form a square (a diamond rotated by 45 degrees). The answer is Yes.
**Example 2**

```
Input:  t = 1
(l, r, d, u) = (1, 2, 3, 4)
Output: No
```

The points are (-1, 0), (2, 0), (0, -3) and (0, 4). The diagonals have lengths 3 and 7, but the diagonals of a square are equal, so the answer is No.

## Constraints

- `1 <= t <= 10^4`
- `1 <= l, r, d, u <= 10`

## Hints

<details><summary>Hint 1</summary>

The 4 points always form a diamond with diagonals on the axes, meeting at the origin.

</details>

<details><summary>Hint 2</summary>

A true square needs both diagonals bisected equally and of equal length.

</details>

<details><summary>Hint 3</summary>

This reduces to checking l == r == d == u.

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
        int l, r, d, u;
        cin >> l >> r >> d >> u;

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
            int l = sc.nextInt(), r = sc.nextInt(), d = sc.nextInt(), u = sc.nextInt();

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
        l, r, d, u = map(int, input().split())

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
  const [l, r, d, u] = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
2 2 2 2
```

Expected output:

```
Yes
```
**Test 2**

Input:

```
1
1 2 3 4
```

Expected output:

```
No
```

