# X Axis

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: geometry, math · Category: Geometry

> Find the minimum total distance from a chosen point to 3 given points on a number line, using the direct formula of the gap between the largest and smallest coordinates.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1986a-x-axis  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1986a-x-axis

## Problem Statement

Given 3 points with integer coordinates on a number line, choose any integer point on the same line to minimize the total distance from this chosen point to all 3 given points. Find this smallest possible total distance.

![Choosing the chosen point to sit between the outermost 2 given points always minimizes the total distance to all 3 points combined.](../images/cf-1986a-x-axis/1786310728498-460792920.png)

*Choosing the chosen point to sit between the outermost 2 given points always minimizes the total distance to all 3 points combined.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total distance from some chosen integer point to 3 given integer points on a number line. |
| Input | The number of test cases, followed by each test case's 3 coordinates. |
| Output | The smallest achievable total distance for each test case. |
| Constraints | Every coordinate is between 1 and 10. |
| Requirements | The chosen point may coincide with any of the 3 given points, and distance is measured as the absolute difference between coordinates. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct formula application, recognizing that the minimum total distance to 3 points on a line always equals the distance between the 2 outermost points. |
| Difficulty | Beginner |
| Tags | Geometry, Math |
| Interview Focus | Recognizing that minimizing the sum of absolute distances to a set of points on a line is always achieved by choosing a point between the smallest and largest coordinates, and that this minimum total distance always equals exactly the gap between the smallest and largest coordinates. |

---

## Understand the Problem

When choosing a point to minimize the total distance to several points on a number line, placing the chosen point anywhere between the smallest and largest of those coordinates always achieves the minimum possible total distance, since moving away from this middle range in either direction only ever increases the total distance to at least 1 of the outer points more than it decreases the distance to the others. For exactly 3 points, this minimum total distance always comes out to exactly the difference between the largest and the smallest of the 3 given coordinates.

> **A Simple Way to Picture This**
> 
> Picture 3 friends standing at different spots along a straight hallway, all wanting to meet at a single spot that minimizes their combined total walking distance. Meeting anywhere between the 2 friends standing furthest apart always works out to the same minimal combined distance, exactly the length of hallway separating those 2 extreme friends.

---

## Understand with Examples

### Example: coordinates 1, 5, 9

Choosing the middle coordinate, 5, as the meeting point gives a total distance of 4 plus 0 plus 4, which is exactly 8. This matches exactly the difference between the largest coordinate, 9, and the smallest coordinate, 1, confirming the direct formula gives the correct minimum total distance.

![The minimum total distance to these 3 points always equals exactly the gap between the largest and smallest coordinates among them.](../images/cf-1986a-x-axis/1786310730587-168493606.png)

*The minimum total distance to these 3 points always equals exactly the gap between the largest and smallest coordinates among them.*

### Example: coordinates 1, 1, 1

Since all 3 given coordinates are identical, choosing that exact same point as the meeting spot gives a total distance of exactly 0, matching the difference between the largest and smallest coordinates, which are also both exactly 1 here, giving a gap of 0.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: minimizing the sum of absolute distances to several points on a line is always achieved by choosing a point somewhere between the smallest and largest of those coordinates.  
>   
> Observation 2: any point chosen strictly outside this range always increases the total distance, since it moves further away from every point on the far side without meaningfully getting closer to the ones already passed.  
>   
> Observation 3: for exactly 3 points, the minimum achievable total distance always works out to exactly the difference between the largest and the smallest coordinate among them.  
>   
> Observation 4: no further computation or search is needed beyond directly finding the maximum and minimum coordinate and subtracting them.

![Directly computing the difference between the largest and smallest of the 3 given coordinates immediately gives the minimum achievable total distance.](../images/cf-1986a-x-axis/1786310732733-564165778.png)

*Directly computing the difference between the largest and smallest of the 3 given coordinates immediately gives the minimum achievable total distance.*

This turns the whole problem into a single direct computation, finding the maximum and minimum coordinate among the 3 given points and subtracting them.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every possible integer position along the relevant range of the number line as the chosen meeting point, computing the total distance for each candidate and tracking the smallest one found.

### Step by step algorithm

- For every possible integer coordinate within the range covered by the 3 given points, treat it as a candidate meeting point.
- Compute the total distance from this candidate point to all 3 given points combined.
- Track the smallest total distance found across every candidate point tried.
- Report this smallest total distance found as the final answer.

![Directly trying every possible candidate meeting point works correctly but performs unnecessary repeated computation compared to the direct formula.](../images/cf-1986a-x-axis/1786310735166-598436330.png)

*Directly trying every possible candidate meeting point works correctly but performs unnecessary repeated computation compared to the direct formula.*

**python**

```python
def brute_force(x1, x2, x3):
    lo = min(x1, x2, x3)
    hi = max(x1, x2, x3)
    best = float('inf')
    for a in range(lo, hi + 1):
        total = abs(a - x1) + abs(a - x2) + abs(a - x3)
        best = min(best, total)
    return best
```

**java**

```java
static int bruteForce(int x1, int x2, int x3) {
    // Try every possible candidate meeting point within the range,
    // computing the total distance for each one directly.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int x1, int x2, int x3) {
    // Try every possible candidate meeting point within the range,
    // computing the total distance for each one directly.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible candidate meeting point within the range spanning the 3 given coordinates is directly tried.
- For each candidate, the total distance to all 3 given points is computed fresh from scratch.
- The smallest total distance found across every candidate becomes the final answer.

---

## Analyze the Brute Force

This method is correct, and given the very small coordinate range here, it remains extremely fast in practice, but it performs unnecessary repeated computation across many candidate points when the true minimum can instead be computed directly using a simple formula.

> **Time and Space Complexity**
> 
> Time: O(range of coordinates) per test case, extremely small given this problem's tiny constraints.  
> Space: O(1) beyond the loop counter.

Since this problem's coordinate range is already very small, both this approach and the direct formula run essentially instantly, but the direct formula remains the cleaner and more elegant solution, avoiding any search entirely.

---

## Optimize the Solution

Directly compute the difference between the largest and smallest of the 3 given coordinates, since this always equals the true minimum achievable total distance.

- Find the maximum value among the 3 given coordinates.
- Find the minimum value among the 3 given coordinates.
- Subtract the minimum from the maximum.
- Report this difference directly as the final minimum total distance.

---

## Optimized Solution

### Dry run for coordinates 10, 9, 3

The maximum value among these 3 coordinates is 10, and the minimum value is 3. Subtracting the minimum from the maximum gives exactly 7, directly matching the expected minimum total distance, since choosing the meeting point at coordinate 9, for example, gives a total distance of 1 plus 0 plus 6, which also equals exactly 7.

### Why This Works

Since choosing a meeting point anywhere between the smallest and largest of the given coordinates always achieves the minimum possible total distance, and this minimum total distance for exactly 3 points always works out to exactly the gap between the largest and smallest coordinate, directly computing this difference correctly and completely answers the question without needing to check any specific meeting point at all.

![The gap between the largest and smallest coordinate always equals the true minimum achievable total distance to all 3 points.](../images/cf-1986a-x-axis/1786310736839-600204795.png)

*The gap between the largest and smallest coordinate always equals the true minimum achievable total distance to all 3 points.*

### Code walkthrough

**python**

```python
def solve(x1, x2, x3):
    return max(x1, x2, x3) - min(x1, x2, x3)
```

**java**

```java
static int solve(int x1, int x2, int x3) {
    // Directly compute the difference between the maximum and
    // minimum of the 3 given coordinates.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
int solve(int x1, int x2, int x3) {
    // Directly compute the difference between the maximum and
    // minimum of the 3 given coordinates.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since this approach only requires finding the maximum and minimum among exactly 3 fixed values, a constant amount of work regardless of the specific coordinates involved, it already runs in constant time per test case, matching the theoretical lower bound since every given coordinate must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the maximum and minimum of the 3 given coordinates are correctly identified, subtracting them directly is already the simplest possible way to compute the true minimum total distance.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every candidate meeting point directly) | O(range of coordinates) per test case | O(1) | Correct and fast enough here, though it performs unnecessary repeated work. |
| Optimized (direct maximum minus minimum computation) | O(1) per test case | O(1) | The expected answer, cleanly demonstrating a direct geometric formula. |

---

## Key Takeaways

The core idea is that minimizing the total distance to several points on a line is always achieved by choosing a point between the smallest and largest coordinates, and for exactly 3 points, this minimum total distance always equals exactly the gap between the largest and smallest coordinate.

### Common Mistakes

- Attempting to search through candidate meeting points directly, which is unnecessary once the direct formula is recognized.
- Forgetting that the meeting point does not need to be 1 of the given points itself, only somewhere within their overall range.
- Miscomputing the maximum or minimum among the 3 given coordinates, especially when 2 or more of them happen to be equal.
- Assuming the median coordinate itself needs to be explicitly identified, when only the maximum and minimum actually matter for the final answer.

### Edge Cases

| Case | Detail |
|---|---|
| All 3 given coordinates are identical | The minimum total distance is exactly 0, since the meeting point can simply be that same shared coordinate. |
| 2 of the 3 coordinates are identical | The formula still applies correctly, using whichever 2 distinct values happen to be the true maximum and minimum. |
| The 3 coordinates are already sorted in increasing order | The formula still works identically, regardless of the original input order. |
| The coordinates span the entire allowed range from 1 to 10 | Correctly gives a minimum total distance of exactly 9, the maximum possible gap under this problem's constraints. |

### Interview Tips

This problem rewards recognizing the classic geometric fact that minimizing total absolute distance to a set of points on a line is achieved anywhere within the range spanning the extreme points, then correctly translating this into a simple direct formula for exactly 3 points. Clearly explaining why any point outside this range would only ever increase the total distance demonstrates solid geometric reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were many more than just 3 points instead, think about how the exact same median based reasoning still applies, though the minimum total distance would then need to be computed by summing distances from the true median point rather than using a simple maximum minus minimum shortcut.  
>   
> If they say can you also report the actual optimal meeting point chosen, think about how any point within the range from the minimum to the maximum coordinate works equally well.  
>   
> If they say what if distances were measured differently, such as squared distance instead of absolute distance, think about how the optimal meeting point would then shift to the true average instead of anywhere within the extreme range.

### Interview Follow up Questions

- How would this problem change if there were many more points instead of exactly 3?
- Can you also report a specific valid optimal meeting point, not just the minimum total distance itself?
- What if distances were measured as squared distance instead of absolute distance, how would the optimal point change?
- How would you prove that any point outside the range from the minimum to the maximum coordinate can never be optimal?

### Pattern Connections

- Minimizing sum of absolute distances on a line, a classic geometric fact appearing across many optimization problems.
- Direct formula based problems generally, where recognizing an underlying mathematical shortcut avoids the need for any search at all.
- Median based optimization, a foundational concept extending naturally to problems involving many more than just 3 points.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time per test case, using O(1) additional space beyond the 3 given coordinates.

---

## Final Summary

- Pattern: direct formula application, computing the gap between the largest and smallest of the 3 given coordinates.
- Core Idea: minimizing total distance to points on a line is always achieved anywhere between the smallest and largest coordinates.
- Time: O(1) per test case for the optimized method, compared to a small search range for the brute force.
- Space: O(1) for the optimized method.
- Most Important Observation: for exactly 3 points, the minimum total distance always equals exactly the maximum minus the minimum coordinate.
- Interview Difficulty: beginner, a clean introduction to a classic geometric minimization fact.
- One line memory trick: the answer is simply the largest coordinate minus the smallest coordinate.

---

# Practice in the code editor

## Problem

You are given three points with integer coordinates x_1, x_2 and x_3 on the X axis. You can choose any point with an integer coordinate a on the X axis. The point a may coincide with x_1, x_2 or x_3.

Let f(a) be the total distance from the three given points to the point a, where the distance between points a and b is |a - b|. In other words, f(a) = |a - x_1| + |a - x_2| + |a - x_3|.

Find the smallest possible value of f(a) over all integer points a.

The three given points do not have to be distinct; two or even all three of them may coincide.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains three integers x_1, x_2 and x_3.

Output format: For each test case print one line with a single integer, the smallest value of f(a).

## Examples

**Example 1**

```
Input:  t = 1
(x_1, x_2, x_3) = (1, 5, 9)
Output: 8
```

Choosing a = 5 gives f(5) = |5 - 1| + |5 - 5| + |5 - 9| = 4 + 0 + 4 = 8. No integer point gives a smaller total.
**Example 2**

```
Input:  t = 1
(x_1, x_2, x_3) = (1, 1, 1)
Output: 0
```

All three points are at 1, so choosing a = 1 gives a total distance of 0.

## Constraints

- `1 <= t <= 10^3`
- `1 <= x_i <= 10`

## Hints

<details><summary>Hint 1</summary>

The optimal point is anywhere between the smallest and largest coordinate.

</details>

<details><summary>Hint 2</summary>

The minimum total distance for 3 points equals max - min.

</details>

<details><summary>Hint 3</summary>

No search is needed, just compute the max and min directly.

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
        int x1, x2, x3;
        cin >> x1 >> x2 >> x3;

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
            int x1 = sc.nextInt(), x2 = sc.nextInt(), x3 = sc.nextInt();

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
        x1, x2, x3 = map(int, input().split())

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
  const [x1, x2, x3] = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
1 5 9
```

Expected output:

```
8
```
**Test 2**

Input:

```
1
1 1 1
```

Expected output:

```
0
```

