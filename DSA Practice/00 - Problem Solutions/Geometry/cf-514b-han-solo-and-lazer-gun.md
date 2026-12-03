# Han Solo and Lazer Gun

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: geometry, math, hashing · Category: Geometry

> Find the minimum number of straight line shots from a fixed point needed to destroy every target, by counting distinct normalized direction vectors.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-514b-han-solo-and-lazer-gun  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-514b-han-solo-and-lazer-gun

## Problem Statement

A gun sits at a fixed point on a plane, and a number of targets are scattered at various coordinates. A single shot destroys every target that lies exactly on some straight line passing through the gun's position. Find the minimum number of shots needed to destroy every target.

![Every shot travels along 1 straight line through the gun, destroying all targets that happen to lie exactly on that line.](../images/cf-514b-han-solo-and-lazer-gun/1786312471896-964193089.png)

*Every shot travels along 1 straight line through the gun, destroying all targets that happen to lie exactly on that line.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of straight line shots from a fixed point needed to destroy every target on the plane. |
| Input | The number of targets, the gun's coordinates, and each target's coordinates. |
| Output | A single integer, the minimum number of shots required. |
| Constraints | Up to 1000 targets, with coordinates as integers up to 1e4 in magnitude, no target situated exactly at the gun's own position. |
| Requirements | Count the minimum number of distinct lines through the gun needed to cover every target, where multiple targets can share the same line. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Counting distinct lines through a fixed point by normalizing each target's direction vector into a canonical reduced form and counting unique directions. |
| Difficulty | Beginner |
| Tags | Geometry, Math, Hashing |
| Interview Focus | Recognizing that a single shot covers every target sharing the same direction from the gun, in either the forward or the exact opposite direction, so the answer is simply the count of distinct lines, found by reducing each direction vector by its greatest common divisor and fixing a consistent sign convention. |

---

## Understand the Problem

Every target defines a direction vector relative to the gun's fixed position, found by subtracting the gun's coordinates from the target's coordinates. Two targets lie on the exact same line through the gun exactly when their direction vectors point along the same line, meaning 1 vector is a positive or negative scalar multiple of the other. Reducing every direction vector by dividing out its greatest common divisor, and then fixing a consistent sign so that opposite direction vectors along the same line map to the identical canonical form, lets every target be grouped by exactly which line it lies on. The minimum number of shots is then simply the count of distinct such lines.

> **A Simple Way to Picture This**
> 
> Picture drawing a ray from the gun through every single target, then merging together any 2 rays that actually form the same straight line, whether they point the same way or in exact opposite directions from the gun. The number of shots needed is just the number of these merged, distinct lines.

---

## Understand with Examples

### Example: gun at (0,0), targets at (1,1), (2,2), (2,0), (-1,-1)

The target at (1,1) and the target at (2,2) both share the exact same direction vector once reduced, namely (1,1). The target at (-1,-1) points in the exact opposite direction along that very same line, so after fixing a consistent sign, it also reduces to the canonical form (1,1). The target at (2,0) reduces to the direction (1,0), a completely different line. This gives exactly 2 distinct lines, so 2 shots are needed.

![Targets whose direction vectors reduce to the same canonical form, even when pointing in opposite directions, all lie on the exact same line through the gun.](../images/cf-514b-han-solo-and-lazer-gun/1786312474085-447587880.png)

*Targets whose direction vectors reduce to the same canonical form, even when pointing in opposite directions, all lie on the exact same line through the gun.*

### Example: gun at (1,2), targets at (1,1), (1,0)

The direction from the gun to the first target is (0,-1), and the direction to the second target is (0,-2), which reduces to the exact same direction (0,-1) after dividing by its greatest common divisor. Since both targets share this identical canonical direction, only 1 shot is needed to destroy both.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a single shot destroys every target lying on 1 specific line through the gun, regardless of which side of the gun each target happens to be on.  
>   
> Observation 2: 2 targets share a line exactly when their direction vectors from the gun are scalar multiples of each other, including negative multiples for targets on opposite sides.  
>   
> Observation 3: dividing each direction vector by its own greatest common divisor removes any scaling differences between targets on the same ray.  
>   
> Observation 4: fixing a single consistent sign convention, so that a direction and its exact opposite always reduce to the identical canonical form, correctly merges targets on opposite sides of the gun onto the same line.  
>   
> Observation 5: counting the number of distinct canonical direction forms across every target directly gives the minimum number of shots needed.

![Reducing every direction vector to a sign consistent canonical form and counting the distinct results directly gives the minimum shot count.](../images/cf-514b-han-solo-and-lazer-gun/1786312475706-902950042.png)

*Reducing every direction vector to a sign consistent canonical form and counting the distinct results directly gives the minimum shot count.*

This turns the problem into a simple counting task, normalizing every target's direction vector and counting how many distinct normalized directions result.

---

## Brute Force Solution

A more roundabout way to solve this is to repeatedly pick any target that has not yet been destroyed, form the line through the gun and that target, then mark every other remaining target that also lies exactly on that same line as destroyed, counting 1 shot for each such round.

### Step by step algorithm

- Maintain a collection of targets not yet destroyed.
- While any target remains undestroyed, pick any 1 of them and form the line through the gun and that target.
- Check every remaining undestroyed target to see whether it lies exactly on this same line, using the cross product of their direction vectors to test for collinearity, and mark every such target as destroyed.
- Count 1 shot for this round, then repeat until no targets remain.

![Repeatedly picking an undestroyed target and eliminating every other target collinear with it and the gun works correctly but checks every remaining pair far more times than necessary.](../images/cf-514b-han-solo-and-lazer-gun/1786312477721-198226737.png)

*Repeatedly picking an undestroyed target and eliminating every other target collinear with it and the gun works correctly but checks every remaining pair far more times than necessary.*

**python**

```python
def brute_force(x0, y0, points):
    remaining = list(points)
    shots = 0
    while remaining:
        shots += 1
        px, py = remaining[0]
        dx1, dy1 = px - x0, py - y0
        survivors = []
        for x, y in remaining:
            dx2, dy2 = x - x0, y - y0
            if dx1 * dy2 - dy1 * dx2 != 0:
                survivors.append((x, y))
        remaining = survivors
    return shots
```

**java**

```java
static int bruteForce(int x0, int y0, int[][] points) {
    // Repeatedly pick an undestroyed target, eliminate every
    // other target collinear with it and the gun using a cross
    // product test, and count 1 shot per round.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int x0, int y0, vector<pair<int,int>>& points) {
    // Repeatedly pick an undestroyed target, eliminate every
    // other target collinear with it and the gun using a cross
    // product test, and count 1 shot per round.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- Each round picks any 1 undestroyed target and forms the line through it and the gun.
- A cross product test between direction vectors correctly determines collinearity without needing any floating point slope computation.
- Every remaining target is rechecked in every round, causing repeated work proportional to the square of the target count in the worst case.

---

## Analyze the Brute Force

This method is correct, but it can require checking every remaining target against every chosen line, leading to quadratic behavior in the worst case when many distinct lines are needed, which becomes noticeably slower as the target count grows toward this problem's upper limit.

> **Time and Space Complexity**
> 
> Time: O(target count squared) in the worst case, from repeatedly rechecking every remaining target.  
> Space: O(target count) for tracking the remaining undestroyed targets.

Since every target's line membership can instead be determined directly and independently using a single normalized direction computation, there is no need for this repeated elimination process at all.

---

## Optimize the Solution

Compute a canonical, sign consistent, reduced direction vector for every target relative to the gun, collect these canonical forms into a set to automatically merge duplicates, and report the final size of that set as the answer.

- For every target, compute its direction vector by subtracting the gun's coordinates from the target's coordinates.
- Reduce this direction vector by dividing both components by their greatest common divisor.
- Fix a consistent sign convention so that a direction vector and its exact negation always reduce to the identical canonical form.
- Insert every canonical direction into a set, and report the set's final size as the minimum number of shots.

---

## Optimized Solution

### Dry run for gun at (0,0), targets at (1,1), (2,2), (2,0), (-1,-1)

The direction to (1,1) reduces to (1,1), already in canonical form. The direction to (2,2) also reduces to (1,1) after dividing by its greatest common divisor of 2. The direction to (2,0) reduces to (1,0). The direction to (-1,-1) reduces to (-1,-1), which after applying the sign convention becomes (1,1), matching the first target's canonical form. This leaves exactly 2 distinct canonical directions in the set, giving the correct answer of 2 shots.

### Why This Works

Since a straight line through the gun and a target is fully determined by that target's direction from the gun up to any positive or negative scaling, dividing out the greatest common divisor removes scaling differences between targets on the exact same ray, and fixing a single sign convention correctly merges targets on opposite rays of the same line. This guarantees that 2 targets receive the identical canonical direction exactly when they truly lie on the same line through the gun, making a simple set of these canonical directions an exact count of the distinct lines needed.

![A consistent sign convention applied after reducing by the greatest common divisor guarantees that opposite-direction targets on the same line always produce the identical canonical form.](../images/cf-514b-han-solo-and-lazer-gun/1786312479567-296298234.png)

*A consistent sign convention applied after reducing by the greatest common divisor guarantees that opposite-direction targets on the same line always produce the identical canonical form.*

### Code walkthrough

**python**

```python
import math

def solve(x0, y0, points):
    lines = set()
    for x, y in points:
        dx, dy = x - x0, y - y0
        g = math.gcd(abs(dx), abs(dy))
        dx //= g
        dy //= g
        if dx < 0 or (dx == 0 and dy < 0):
            dx, dy = -dx, -dy
        lines.add((dx, dy))
    return len(lines)
```

**java**

```java
static int solve(int x0, int y0, int[][] points) {
    Set<String> lines = new HashSet<>();
    for (int[] p : points) {
        int dx = p[0] - x0, dy = p[1] - y0;
        int g = gcd(Math.abs(dx), Math.abs(dy));
        dx /= g;
        dy /= g;
        if (dx < 0 || (dx == 0 && dy < 0)) {
            dx = -dx;
            dy = -dy;
        }
        lines.add(dx + "," + dy);
    }
    return lines.size();
}

static int gcd(int a, int b) {
    return b == 0 ? a : gcd(b, a % b);
}
```

**cpp**

```cpp
int solve(int x0, int y0, vector<pair<int,int>>& points) {
    set<pair<int,int>> lines;
    for (auto& [x, y] : points) {
        int dx = x - x0, dy = y - y0;
        int g = __gcd(abs(dx), abs(dy));
        dx /= g;
        dy /= g;
        if (dx < 0 || (dx == 0 && dy < 0)) {
            dx = -dx;
            dy = -dy;
        }
        lines.insert({dx, dy});
    }
    return lines.size();
}
```

---

## Further Optimization (If Possible)

Since every target's canonical direction is computed independently in constant time using a single greatest common divisor calculation, and inserting into a hash based set also takes constant time on average, this approach already runs in time directly proportional to the number of targets, matching the theoretical lower bound since every target must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every target's canonical direction is correctly computed with a consistent sign convention, counting the distinct results is already the simplest and fastest possible way to find the answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (repeatedly eliminate collinear targets) | O(target count squared) | O(target count) | Correct but noticeably slower for larger inputs with many distinct lines. |
| Optimized (canonical direction set) | O(target count) | O(target count) | The expected answer, using a direct hash set of normalized directions. |

---

## Key Takeaways

The core idea is that every target's line through the gun is fully determined by its direction vector up to scaling and sign, so reducing each direction by its greatest common divisor and fixing a consistent sign convention lets a simple set count the exact number of distinct lines, and therefore the minimum number of shots.

### Common Mistakes

- Forgetting to apply a consistent sign convention, causing targets on opposite sides of the gun along the same line to be incorrectly counted as 2 separate lines.
- Using floating point slope values instead of exact integer reduced direction vectors, risking precision errors that incorrectly split or merge lines.
- Forgetting to handle a direction vector where 1 component is 0, requiring a careful special case in both the greatest common divisor computation and the sign convention.
- Not translating target coordinates relative to the gun's position before computing the direction vector.

### Edge Cases

| Case | Detail |
|---|---|
| Only a single target present | Correctly requires exactly 1 shot. |
| Multiple targets located at the exact same coordinates | Correctly counted as needing only 1 shot together, since they share the identical direction vector. |
| Targets directly above, below, left, or right of the gun | Correctly handled by the greatest common divisor reduction even when 1 direction component is 0. |
| Targets on exact opposite sides of the gun along the same line | Correctly merged into the same canonical direction using the sign convention, requiring only 1 shot. |

### Interview Tips

This problem rewards recognizing that a line through a fixed point is fully captured by a direction vector's reduced form, and that a consistent sign convention is essential to correctly merge opposite direction targets onto the same line. Clearly explaining why integer based reduction using the greatest common divisor avoids floating point precision issues demonstrates careful, production quality geometric reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the gun could also move between shots, think about how the fixed point assumption underlying the whole direction vector approach would no longer hold, requiring a completely different strategy.  
>   
> If they say can you avoid floating point entirely, think about using exact integer greatest common divisor reduction instead of computing actual slope values.  
>   
> If they say what if some targets could be destroyed by multiple different valid line choices, think about how the counting approach here already naturally handles this, since only the canonical direction matters, not which specific target defines a given line.

### Interview Follow up Questions

- How would you avoid floating point precision issues while grouping targets onto the same line?
- Why is a consistent sign convention necessary when reducing direction vectors?
- How would this approach change if the gun's position could also move between shots?
- Can you explain why dividing by the greatest common divisor correctly merges targets on the same ray from the gun?

### Pattern Connections

- Counting distinct lines through a fixed point, a common building block in geometry problems involving visibility or line of sight.
- Direction vector normalization using the greatest common divisor, a broadly reusable technique for exact, floating point free collinearity grouping.
- Hash set based counting of normalized keys, a pattern that recurs whenever equivalent items must be merged before counting.

> **Complexity Summary**
> 
> The optimized method runs in O(target count) time using integer arithmetic and a hash set, with O(target count) additional space for storing the canonical directions.

---

## Final Summary

- Pattern: counting distinct lines through a fixed point by normalizing direction vectors into a sign consistent canonical form.
- Core Idea: reduce every target's direction vector by its greatest common divisor and fix a consistent sign so opposite directions along the same line merge together.
- Time: O(target count) for the optimized set based counting, compared to O(target count squared) for the brute force elimination approach.
- Space: O(target count) for both approaches, storing either remaining targets or canonical directions.
- Most Important Observation: a consistent sign convention is essential to correctly merge targets on opposite sides of the gun along the same line.
- Interview Difficulty: beginner, a clean introduction to exact integer based geometric line grouping.
- One line memory trick: reduce every direction by its greatest common divisor, fix the sign, and count the distinct results.

---

# Practice in the code editor

## Problem

There are n Imperial stormtroopers on a battlefield, which is a plane with a Cartesian coordinate system. Each stormtrooper stands at some point (x, y).

Han Solo has a lazer gun located at the point (x0, y0). In one shot it destroys all the stormtroopers that stand on some straight line passing through the point (x0, y0). The gun shoots so fast that the stormtroopers do not move between shots.

Determine the minimum number of shots Han Solo needs to destroy all the stormtroopers.

Notes:
- No stormtrooper stands at the same point as the gun.
- Several stormtroopers may stand at the same point.
- Two stormtroopers are destroyed by the same shot exactly when they lie on the same line through the gun, which can be checked by reducing the direction (x - x0, y - y0) by its greatest common divisor and fixing its sign, or by comparing cross products.

Input format: the first line contains three integers n, x0 and y0. Each of the next n lines contains two integers x_i and y_i, the position of one stormtrooper.

Output format: print one integer, the minimum number of shots.

## Examples

**Example 1**

```
Input:  n = 4, gun = (0,0), troopers = [[1,1],[2,2],[2,0],[-1,-1]]
Output: 2
```

The points (1,1), (2,2) and (-1,-1) lie on the line y = x through the gun, and (2,0) lies on the line y = 0. Two shots are enough.
**Example 2**

```
Input:  n = 2, gun = (1,2), troopers = [[1,1],[1,0]]
Output: 1
```

Both stormtroopers lie on the vertical line x = 1 that passes through the gun, so one shot destroys them both.

## Constraints

- `1 <= n <= 1000`
- `-10^4 <= x0, y0, x_i, y_i <= 10^4`
- `no stormtrooper stands at the gun's position`

## Hints

<details><summary>Hint 1</summary>

Compute each target's direction vector relative to the gun.

</details>

<details><summary>Hint 2</summary>

Reduce each direction by its greatest common divisor to remove scaling differences.

</details>

<details><summary>Hint 3</summary>

Fix a consistent sign so opposite directions along the same line merge into one canonical form.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, x0, y0;
    cin >> n >> x0 >> y0;
    vector<pair<int,int>> points(n);
    for (auto &p : points) cin >> p.first >> p.second;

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
        int n = sc.nextInt(), x0 = sc.nextInt(), y0 = sc.nextInt();
        int[][] points = new int[n][2];
        for (int i = 0; i < n; i++) {
            points[i][0] = sc.nextInt();
            points[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, x0, y0 = map(int, input().split())
    points = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, x0, y0] = lines[0].split(' ').map(Number);
const points = [];
for (let i = 1; i <= n; i++) points.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 0 0
1 1
2 2
2 0
-1 -1
```

Expected output:

```
2
```
**Test 2**

Input:

```
2 1 2
1 1
1 0
```

Expected output:

```
1
```

