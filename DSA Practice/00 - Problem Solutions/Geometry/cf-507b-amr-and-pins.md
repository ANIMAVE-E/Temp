# Amr and Pins

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: geometry, math, greedy · Category: Geometry

> Find the minimum number of pin and rotate operations needed to move a circle's center from a starting point to a destination point.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-507b-amr-and-pins  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-507b-amr-and-pins

## Problem Statement

A circle of a given radius starts with its center at 1 point and needs to reach a destination center point. In 1 step, a pin can be placed anywhere on the circle's border, and the circle can then be rotated around that pin by any chosen angle, moving the center to a new location on the border of a circle of the same radius drawn around the pin. Find the minimum number of such steps needed to move the center from its starting point to its destination point.

![Each pinned rotation can move the circle's center by any distance from 0 up to exactly twice the radius, the diameter.](../images/cf-507b-amr-and-pins/1786312056450-335899180.png)

*Each pinned rotation can move the circle's center by any distance from 0 up to exactly twice the radius, the diameter.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of pin and rotate steps needed to move a circle's center from a starting point to a destination point. |
| Input | The circle's radius, the starting center coordinates, and the destination center coordinates. |
| Output | A single integer, the minimum number of steps required. |
| Constraints | Radius and all coordinates are integers up to 1e5 in magnitude. |
| Requirements | Determine the minimum count of pin and rotate operations needed, where each operation can move the center by any distance up to the diameter. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Distance based greedy geometry, dividing the straight line distance between the 2 centers by the maximum possible movement per step, the diameter, and rounding up. |
| Difficulty | Beginner |
| Tags | Geometry, Math, Greedy |
| Interview Focus | Recognizing that pinning at the border and rotating by any angle lets the center move anywhere on a circle of radius equal to the original radius around the chosen pin, meaning the maximum useful movement per step is exactly the diameter, achieved by picking the pin directly along the line toward the destination. |

---

## Understand the Problem

When a pin is placed on the circle's border and the circle is rotated around it, the center traces out a full circle of radius equal to the original circle's radius, centered at the pin. This means in a single step, the center can move to any point whose distance from its current position is at most twice the radius, the diameter, since the farthest reachable point directly across that traced circle is exactly 1 diameter away when the pin is chosen along the direction toward the destination. Since any distance from 0 up to the diameter is achievable in a single step by simply choosing a smaller rotation angle, the problem reduces to dividing the total straight line distance between the 2 centers by the diameter and rounding up to the nearest whole step.

> **A Simple Way to Picture This**
> 
> Picture taking the largest possible hop toward the destination each time, where the biggest a single hop can ever be is exactly the circle's diameter, achieved by placing the pin exactly on the straight line connecting the current center to the destination and rotating by a full half turn.

---

## Understand with Examples

### Example: radius 2, moving from (0,0) to (0,4)

The straight line distance between the 2 centers is exactly 4, which exactly equals the diameter of 4. A single pin placed at (0,2), the midpoint, followed by a half turn rotation, moves the center directly from (0,0) to (0,4), so exactly 1 step suffices.

![Placing the pin exactly at the midpoint between the current and destination centers achieves a full diameter of movement in a single rotation.](../images/cf-507b-amr-and-pins/1786312080046-599927982.png)

*Placing the pin exactly at the midpoint between the current and destination centers achieves a full diameter of movement in a single rotation.*

### Example: radius 1, moving from (1,1) to (4,4)

The straight line distance between the 2 centers is the square root of 18, which is approximately 4.243. The diameter here is exactly 2, so dividing 4.243 by 2 gives approximately 2.121, which rounds up to exactly 3 steps.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: pinning the circle's border and rotating traces out every point at exactly the original radius's distance from the chosen pin, meaning the center can land anywhere within that traced circle's reach in a single step.  
>   
> Observation 2: choosing the pin exactly along the straight line toward the destination and rotating by a half turn moves the center by exactly 1 full diameter, the maximum possible single step movement.  
>   
> Observation 3: any smaller movement is also achievable by choosing a smaller rotation angle, meaning the reachable movement per step is any value from 0 up to the diameter.  
>   
> Observation 4: since each step can cover up to a full diameter of straight line distance, the minimum number of steps is simply the total distance divided by the diameter, rounded up to the next whole step.

![Repeating full diameter hops directly along the straight line toward the destination reaches it in the fewest possible steps.](../images/cf-507b-amr-and-pins/1786312084119-364202741.png)

*Repeating full diameter hops directly along the straight line toward the destination reaches it in the fewest possible steps.*

This turns the problem into a simple distance division, computing the straight line distance between the 2 centers and dividing by the diameter, rounding up whenever there is any remaining fractional distance.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate taking a full diameter step at a time, repeatedly checking whether the remaining distance to the destination has dropped to 0 or below the diameter, counting each step taken.

### Step by step algorithm

- Compute the straight line distance between the starting center and the destination center.
- If this distance is 0, no steps are ever needed.
- Otherwise, repeatedly subtract 1 full diameter's worth of distance from the remaining distance, counting each subtraction as 1 step.
- Stop as soon as the remaining distance drops to 0 or below, and report the total steps taken.

![Repeatedly subtracting a full diameter from the remaining distance and counting steps works correctly but performs unnecessary repeated work when a direct division already gives the same answer instantly.](../images/cf-507b-amr-and-pins/1786312087268-722014437.png)

*Repeatedly subtracting a full diameter from the remaining distance and counting steps works correctly but performs unnecessary repeated work when a direct division already gives the same answer instantly.*

**python**

```python
def brute_force(r, x, y, x2, y2):
    dist = ((x - x2) ** 2 + (y - y2) ** 2) ** 0.5
    if dist == 0:
        return 0

    diameter = 2 * r
    steps = 0
    remaining = dist
    while remaining > 1e-9:
        remaining -= diameter
        steps += 1
    return steps
```

**java**

```java
static int bruteForce(int r, int x, int y, int x2, int y2) {
    double dist = Math.hypot(x - x2, y - y2);
    if (dist == 0) return 0;

    double diameter = 2.0 * r;
    int steps = 0;
    double remaining = dist;
    while (remaining > 1e-9) {
        remaining -= diameter;
        steps++;
    }
    return steps;
}
```

**cpp**

```cpp
int bruteForce(int r, int x, int y, int x2, int y2) {
    double dist = hypot((double)(x - x2), (double)(y - y2));
    if (dist == 0) return 0;

    double diameter = 2.0 * r;
    int steps = 0;
    double remaining = dist;
    while (remaining > 1e-9) {
        remaining -= diameter;
        steps++;
    }
    return steps;
}
```

### Why the code is written this way

- The straight line distance is computed once at the start using the standard distance formula.
- Each loop iteration represents taking 1 full diameter step directly toward the destination.
- A small tolerance value avoids incorrectly looping 1 extra time due to floating point rounding when the remaining distance is extremely close to 0.

---

## Analyze the Brute Force

This method is correct, but it performs repeated subtraction work proportional to the actual answer, which can require up to roughly 141422 iterations given this problem's maximum possible distance and minimum possible diameter, when a single direct division already computes the exact same answer instantly.

> **Time and Space Complexity**
> 
> Time: O(distance divided by diameter), proportional to the final answer itself.  
> Space: O(1), only a few numeric variables are tracked.

Even though this repeated subtraction remains fast enough given the problem's small constraints, replacing it with a single direct division and rounding operation is both simpler and considerably faster.

---

## Optimize the Solution

Directly compute the straight line distance between the 2 centers, then divide by the diameter and round up to the nearest whole step, using integer squared distance comparisons instead of floating point square roots to avoid any precision issues.

- Compute the squared straight line distance between the starting and destination centers using only integer arithmetic.
- If this squared distance is 0, the answer is 0 steps.
- Otherwise, binary search for the smallest integer number of steps k such that the squared value of k times the diameter is at least the squared distance.
- Report this smallest k as the minimum number of steps required.

---

## Optimized Solution

### Dry run for radius 1, moving from (1,1) to (4,4)

The squared straight line distance is 3 squared plus 3 squared, which equals 18. The diameter is 2. Testing k equal to 2 gives a squared reach of 4 squared, which is 16, still less than 18, so 2 steps are not enough. Testing k equal to 3 gives a squared reach of 6 squared, which is 36, now at least 18, so 3 steps exactly suffice, matching the expected answer.

### Why This Works

Since each step can move the center by any distance from 0 up to exactly the diameter, and since these movements can all be aimed directly along the straight line toward the destination, the minimum number of steps needed is exactly the smallest whole number of diameters whose total length is at least the straight line distance between the 2 centers. Comparing squared distances instead of taking a square root avoids any floating point precision issues while still finding the exact correct minimal step count.

![Binary searching over the integer step count using squared distance comparisons avoids floating point precision issues entirely.](../images/cf-507b-amr-and-pins/1786312089685-620097654.png)

*Binary searching over the integer step count using squared distance comparisons avoids floating point precision issues entirely.*

### Code walkthrough

**python**

```python
def solve(r, x, y, x2, y2):
    dx = x - x2
    dy = y - y2
    dist_sq = dx * dx + dy * dy

    if dist_sq == 0:
        return 0

    lo, hi = 1, 400000
    while lo < hi:
        mid = (lo + hi) // 2
        reach = 2 * r * mid
        if reach * reach >= dist_sq:
            hi = mid
        else:
            lo = mid + 1
    return lo
```

**java**

```java
static long solve(long r, long x, long y, long x2, long y2) {
    long dx = x - x2;
    long dy = y - y2;
    long distSq = dx * dx + dy * dy;

    if (distSq == 0) return 0;

    long lo = 1, hi = 400000;
    while (lo < hi) {
        long mid = (lo + hi) / 2;
        long reach = 2 * r * mid;
        if (reach * reach >= distSq) {
            hi = mid;
        } else {
            lo = mid + 1;
        }
    }
    return lo;
}
```

**cpp**

```cpp
long long solve(long long r, long long x, long long y, long long x2, long long y2) {
    long long dx = x - x2;
    long long dy = y - y2;
    long long distSq = dx * dx + dy * dy;

    if (distSq == 0) return 0;

    long long lo = 1, hi = 400000;
    while (lo < hi) {
        long long mid = (lo + hi) / 2;
        long long reach = 2 * r * mid;
        if (reach * reach >= distSq) {
            hi = mid;
        } else {
            lo = mid + 1;
        }
    }
    return lo;
}
```

---

## Further Optimization (If Possible)

Since the binary search already narrows down the correct step count in only about 19 comparisons given the maximum possible answer, and each comparison performs only constant time integer arithmetic, this approach already runs essentially instantly. A direct formula using a carefully rounded division would also work, but the integer binary search avoids any risk of floating point rounding errors entirely, making it the safer and equally fast choice.

> **Why There Is Only One Real Rule Here**
> 
> Once the squared distance and diameter are known, finding the smallest sufficient integer step count is already the simplest possible way to get the exact correct answer without any precision risk.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (repeatedly subtract 1 diameter at a time) | O(distance divided by diameter) | O(1) | Correct but noticeably slower than needed for larger distances. |
| Optimized (integer squared distance binary search) | O(log(max steps)) | O(1) | The expected answer, avoiding floating point precision issues entirely. |

---

## Key Takeaways

The core idea is that pinning the circle's border and rotating allows the center to move by any distance up to exactly the diameter in a single step, so the minimum number of steps is simply the straight line distance between the 2 centers divided by the diameter, rounded up to the next whole step.

### Common Mistakes

- Using the radius instead of the diameter as the maximum single step movement, forgetting that a full half turn rotation moves the center by twice the radius.
- Using floating point square roots and division directly, risking incorrect rounding right at exact diameter multiples due to precision errors.
- Forgetting to handle the case where the starting and destination centers are already exactly the same point, which requires exactly 0 steps.
- Off by 1 errors when rounding up a distance that divides the diameter exactly evenly.

### Edge Cases

| Case | Detail |
|---|---|
| The starting and destination centers are identical | Correctly requires exactly 0 steps, since no movement is needed at all. |
| The straight line distance exactly equals a whole number of diameters | Correctly requires exactly that many steps, with no extra rounding up needed. |
| The straight line distance is only slightly more than a whole number of diameters | Correctly rounds up to 1 additional step beyond that whole number. |
| The radius is at its maximum allowed value while the distance is small | Correctly still requires only a small number of steps, since a single large diameter step can easily cover a small distance. |

### Interview Tips

This problem rewards recognizing the true maximum reach of a single geometric operation, here the diameter rather than the radius, and then reducing the entire problem to a simple division. Clearly explaining why using squared integer distances during the comparison avoids floating point precision pitfalls demonstrates careful, production quality geometric reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the pin could only be placed at certain fixed positions on the border rather than anywhere, think about how the maximum reachable movement per step could shrink below the full diameter, changing the answer.  
>   
> If they say can you avoid floating point entirely, think about comparing squared integer distances instead of taking a square root at any point.  
>   
> If they say what if multiple circles of different radii were available to choose from at each step, think about how the maximum useful diameter would then need to be selected per step to minimize the total step count.

### Interview Follow up Questions

- How would you avoid floating point precision issues entirely while solving this problem?
- What changes if the pin can only be placed at certain fixed positions on the circle's border?
- How would you adapt this approach if multiple circles of different radii were available at each step?
- Can you prove that a full diameter is indeed the maximum possible single step movement?

### Pattern Connections

- Distance based greedy geometry problems generally, where the answer reduces to dividing a total distance by a fixed maximum per step movement.
- Integer based distance comparisons, a common technique for avoiding floating point precision issues in geometry problems.
- Binary search over an answer count, a broadly reusable technique whenever the feasibility of a given step count can be directly checked.

> **Complexity Summary**
> 
> The optimized method runs in O(log(max steps)) time using only integer arithmetic, with O(1) additional space.

---

## Final Summary

- Pattern: distance based greedy geometry, dividing the straight line distance by the maximum single step movement, the diameter.
- Core Idea: each pin and rotate step can move the center by any distance up to exactly the diameter, so the minimum steps is the distance divided by the diameter, rounded up.
- Time: O(log(max steps)) for the optimized integer binary search, compared to O(distance divided by diameter) for the brute force.
- Space: O(1) for both approaches.
- Most Important Observation: the maximum useful single step movement is the diameter, not the radius, achieved by pinning directly along the line toward the destination.
- Interview Difficulty: beginner, a clean introduction to reducing a geometric operation to a simple distance division.
- One line memory trick: divide the distance by the diameter and round up, using squared integer comparisons to stay precise.

---

# Practice in the code editor

## Problem

Amr has a circle of radius r with its center at the point (x, y). He wants to move the circle so that its center ends up at the point (x', y').

In one step Amr can put a pin at any point on the border of the circle, rotate the circle around that pin by any angle, and then remove the pin.

Find the minimum number of steps needed to move the center to (x', y').

In one step the center moves along a circle of radius r around the pin, so it can be moved to any point at distance at most 2r from where it was. If the distance between the two centers is D, the answer is the smallest integer k with 2r * k >= D, that is, ceil(D / (2r)). When the centers already coincide, the answer is 0. To avoid precision issues you can compare (2rk)^2 with the squared distance using integers.

Input format: a single line with five integers r, x, y, x' and y'.

Output format: print one integer, the minimum number of steps.

## Examples

**Example 1**

```
Input:  r = 2, x = 0, y = 0, x' = 0, y' = 4
Output: 1
```

The distance between the centers is 4, which equals 2r. Pinning the circle at (0,2) and rotating it by 180 degrees moves the center to (0,4) in one step.
**Example 2**

```
Input:  r = 1, x = 1, y = 1, x' = 4, y' = 4
Output: 3
```

The distance is sqrt(18), about 4.24. Each step moves the center at most 2, so 2 steps cover at most 4 and 3 steps are needed.
**Example 3**

```
Input:  r = 4, x = 5, y = 6, x' = 5, y' = 6
Output: 0
```

The center is already at the target, so no step is needed.

## Constraints

- `1 <= r <= 10^5`
- `-10^5 <= x, y, x', y' <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Each step can move the center by any distance from 0 up to the diameter, 2r.

</details>

<details><summary>Hint 2</summary>

Compute the straight line distance and divide by the diameter, rounding up.

</details>

<details><summary>Hint 3</summary>

Use squared integer distances to avoid floating point precision issues.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long r, x, y, x2, y2;
    cin >> r >> x >> y >> x2 >> y2;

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
        long r = sc.nextLong(), x = sc.nextLong(), y = sc.nextLong();
        long x2 = sc.nextLong(), y2 = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    r, x, y, x2, y2 = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [r, x, y, x2, y2] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 0 0 0 4
```

Expected output:

```
1
```
**Test 2**

Input:

```
1 1 1 4 4
```

Expected output:

```
3
```
**Test 3**

Input:

```
4 5 6 5 6
```

Expected output:

```
0
```

