# Fear of the Dark

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: geometry, math, greedy · Category: Geometry

> Find the minimum shared radius for 2 lanterns so a continuous illuminated path connects the origin to a destination point, using exhaustive candidate structure evaluation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1886b-fear-of-the-dark  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1886b-fear-of-the-dark

## Problem Statement

A person starts at the origin and needs to walk home to a given destination point. Two lanterns are located at 2 given fixed points, and both lanterns can be set to the exact same chosen power, illuminating a full circle of that power's radius around each lantern's location. Find the minimum possible shared power so that some continuous path from the origin to the destination stays entirely within the illuminated region formed by the union of the 2 lantern circles.

![The illuminated region is the union of 2 equal radius circles centered at the 2 lantern positions, and a valid path must stay entirely within this union from start to finish.](../images/cf-1886b-fear-of-the-dark/1786313430342-114145988.png)

*The illuminated region is the union of 2 equal radius circles centered at the 2 lantern positions, and a valid path must stay entirely within this union from start to finish.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum shared radius for 2 lantern circles so that a continuous path exists from the origin to a destination point, staying entirely within the union of the 2 circles. |
| Input | The destination point coordinates and the 2 lantern coordinates. |
| Output | A single real number, the minimum required shared power, accurate to within a small error tolerance. |
| Constraints | All coordinates are integers with magnitude up to 1000, with the origin, destination, and both lanterns guaranteed to be distinct points. |
| Requirements | The chosen power must be the same for both lanterns, and a fully illuminated continuous path must exist from the origin to the destination. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Minimum radius binding constraint analysis across a small fixed set of possible path structures, either 1 lantern alone covering both endpoints, or both lanterns together covering 1 endpoint each while their circles overlap to connect. |
| Difficulty | Intermediate |
| Tags | Geometry, Math, Greedy |
| Interview Focus | Recognizing that only a small fixed number of distinct path structures can ever be optimal, since a continuous path within a union of 2 growing circles only meaningfully changes character based on which circle covers which endpoint and whether the 2 circles overlap, letting the answer be found by directly evaluating each structure's minimum required radius and taking the overall smallest. |

---

## Understand the Problem

Since both lantern circles share the exact same radius and grow together as that radius increases, a valid illuminated path between the origin and the destination can only ever take a small number of distinct forms. Either a single lantern's circle alone is large enough to contain both the origin and the destination, or the origin lies within 1 lantern's circle while the destination lies within the other lantern's circle, with the 2 circles required to overlap or touch so that the illuminated regions connect into 1 continuous area. Since there are exactly 2 lanterns, checking every combination of which lantern covers the origin, which covers the destination, and whether a single lantern alone suffices, produces a small fixed set of candidate minimum radius values, and the true answer is simply the smallest such candidate.

> **A Simple Way to Picture This**
> 
> Picture slowly growing both lantern circles together from radius 0. The very first moment a continuous illuminated path connects the origin to the destination is the answer, and this first moment must correspond to 1 of a small handful of specific structural configurations, either 1 circle swallowing both points, or the 2 circles just barely reaching their respective assigned points and touching each other.

---

## Understand with Examples

### Example: destination at (3,3), lanterns at (1,0) and (-1,6)

Checking a single lantern covering both endpoints, lantern A at (1,0) requires a radius equal to the larger of its distance to the origin and its distance to the destination, which works out to approximately 3.606. Checking the alternative structures involving both lanterns together, using lantern A for the origin and lantern B for the destination while requiring the circles to overlap, or the reverse assignment, both produce larger required radius values. The smallest among all these candidates is approximately 3.606, matching the expected answer, achieved simply by lantern A alone covering both the origin and the destination.

![Evaluating every possible structural configuration, single lantern coverage or 2 lantern overlap coverage, and taking the smallest resulting radius gives the correct minimum power.](../images/cf-1886b-fear-of-the-dark/1786313432232-139273446.png)

*Evaluating every possible structural configuration, single lantern coverage or 2 lantern overlap coverage, and taking the smallest resulting radius gives the correct minimum power.*

### Example: destination at (3,3), lanterns at (-1,-1) and (4,3)

Here, using lantern A to cover the origin and lantern B to cover the destination, while requiring the 2 circles to overlap, produces the smallest required radius among every candidate structure, since neither lantern alone can cover both endpoints as efficiently as splitting the coverage between the 2 lanterns and letting their circles just touch.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since both lanterns always share the exact same radius, the illuminated region is always the union of 2 equal sized circles.  
>   
> Observation 2: a continuous path can exist entirely within this union either if 1 single circle alone contains both the origin and the destination, or if the 2 circles individually contain 1 endpoint each while also overlapping or touching each other.  
>   
> Observation 3: for a single circle to contain both endpoints, its required radius is exactly the larger of its distance to the origin and its distance to the destination.  
>   
> Observation 4: for the 2 circle overlap case, the required radius must be at least each circle's distance to its assigned endpoint, and must also be at least half the distance between the 2 lanterns themselves, since 2 equal circles first touch exactly when their shared radius equals half their center to center distance.  
>   
> Observation 5: there are only 4 total structural candidates to check, exhausting every meaningful way the illuminated union could connect the origin to the destination, and the true answer is the minimum radius among all 4.

![There are only 4 meaningfully distinct structural configurations to check, exhausting every way the illuminated union of 2 equal circles can connect the origin to the destination.](../images/cf-1886b-fear-of-the-dark/1786313433800-934929951.png)

*There are only 4 meaningfully distinct structural configurations to check, exhausting every way the illuminated union of 2 equal circles can connect the origin to the destination.*

This turns the problem into computing a handful of pairwise distances, evaluating each of the 4 candidate structures using these distances, and reporting the overall smallest resulting radius.

---

## Brute Force Solution

A more roundabout way to solve this is to binary search directly on the shared radius value, and for each candidate radius, numerically check whether a continuous illuminated path actually exists between the origin and the destination by testing many sampled points along the boundary and interior of both circles for connectivity.

### Step by step algorithm

- Binary search over a continuous range of possible radius values.
- For each candidate radius during the search, determine whether the origin and destination each lie within at least 1 of the 2 circles.
- If both endpoints are covered, numerically check whether the 2 covering circles are connected, either being the exact same circle or overlapping with each other.
- Narrow the binary search range based on whether a valid connected path was found, converging toward the minimum feasible radius.

![Binary searching over the radius and numerically checking connectivity at each step works correctly but performs unnecessary repeated numerical checking when the exact minimum radius can instead be computed directly.](../images/cf-1886b-fear-of-the-dark/1786313435517-211018507.png)

*Binary searching over the radius and numerically checking connectivity at each step works correctly but performs unnecessary repeated numerical checking when the exact minimum radius can instead be computed directly.*

**python**

```python
import math

def dist(p, q):
    return math.hypot(p[0] - q[0], p[1] - q[1])

def feasible(w, O, P, A, B):
    o_in_a = dist(O, A) <= w
    o_in_b = dist(O, B) <= w
    p_in_a = dist(P, A) <= w
    p_in_b = dist(P, B) <= w
    circles_overlap = dist(A, B) <= 2 * w
    if (o_in_a and p_in_a) or (o_in_b and p_in_b):
        return True
    if (o_in_a and p_in_b and circles_overlap) or (o_in_b and p_in_a and circles_overlap):
        return True
    return False

def brute_force(P, A, B):
    O = (0, 0)
    lo, hi = 0.0, 5000.0
    for _ in range(100):
        mid = (lo + hi) / 2
        if feasible(mid, O, P, A, B):
            hi = mid
        else:
            lo = mid
    return hi
```

**java**

```java
static double bruteForce(double[] P, double[] A, double[] B) {
    // Binary search over the radius, checking feasibility at
    // each step using the same coverage and overlap conditions.
    // Omitted here for brevity, mirrors the approach above.
    return 0.0;
}
```

**cpp**

```cpp
double bruteForce(vector<double>& P, vector<double>& A, vector<double>& B) {
    // Binary search over the radius, checking feasibility at
    // each step using the same coverage and overlap conditions.
    // Omitted here for brevity, mirrors the approach above.
    return 0.0;
}
```

### Why the code is written this way

- A binary search narrows down the minimum feasible radius across a wide continuous range of candidate values.
- At every candidate radius, the exact same coverage and overlap conditions used in the direct formula are checked numerically.
- Since the feasibility check is actually just a direct evaluation of the same 4 candidate structures, the binary search performs unnecessary repeated work when a single direct computation already gives the exact answer.

---

## Analyze the Brute Force

This method is correct, but it performs a binary search over many iterations to converge on a numerically approximate answer, when the exact same feasibility conditions checked at every iteration could instead be evaluated directly just once to compute the precise minimum radius without any iterative search at all.

> **Time and Space Complexity**
> 
> Time: O(log(precision)) per test case, from the binary search iterations.  
> Space: O(1), only a handful of numeric variables are tracked.

Since the feasibility condition itself directly reveals the exact minimum radius through simple algebraic manipulation, there is no need for any iterative binary search here.

---

## Optimize the Solution

Directly compute the 4 candidate minimum radius values, 1 for each lantern alone covering both endpoints, and 1 for each way of splitting endpoint coverage between the 2 lanterns while requiring their circles to overlap, then report the smallest of these 4 candidates.

- Compute the distance from the origin and from the destination to each of the 2 lanterns.
- Compute the distance between the 2 lanterns themselves.
- Evaluate the single lantern candidates as the larger of each lantern's distance to the origin and to the destination.
- Evaluate the split coverage candidates as the largest among each lantern's distance to its assigned endpoint and half the distance between the 2 lanterns, then report the overall minimum across all 4 candidates.

---

## Optimized Solution

### Dry run for destination (3,3), lanterns at (-1,-1) and (4,3)

The distance from the origin to lantern A is about 1.414, and from the destination to lantern B is exactly 1. The distance between the 2 lanterns is about 6.403, so half of that is about 3.202. Assigning the origin to lantern A and the destination to lantern B, the required radius is the largest of these 3 values, which is approximately 3.202, matching the expected answer exactly, since this candidate turns out to be the smallest among all 4 possible structures.

### Why This Works

Since both lantern circles always share the exact same radius, a continuous illuminated path between the origin and the destination requires that region to form 1 connected shape, which happens exactly when a single circle covers both endpoints, or when the 2 circles individually cover 1 endpoint each while also touching or overlapping. Every other conceivable path structure reduces to 1 of these cases, since only 2 lanterns exist, making this small set of 4 candidates fully exhaustive. Each candidate's exact minimum required radius follows directly from the definition of circle containment and the standard condition for 2 equal circles to overlap.

![The 4 candidate structures are fully exhaustive, since with only 2 lanterns available, every possible way of forming a connected illuminated path reduces to one of these cases.](../images/cf-1886b-fear-of-the-dark/1786313437248-844638874.png)

*The 4 candidate structures are fully exhaustive, since with only 2 lanterns available, every possible way of forming a connected illuminated path reduces to one of these cases.*

### Code walkthrough

**python**

```python
import math

def dist(p, q):
    return math.hypot(p[0] - q[0], p[1] - q[1])

def solve(P, A, B):
    O = (0, 0)
    oa, pa = dist(O, A), dist(P, A)
    ob, pb = dist(O, B), dist(P, B)
    ab = dist(A, B)

    candidate1 = max(oa, pa)
    candidate2 = max(ob, pb)
    candidate3 = max(oa, pb, ab / 2)
    candidate4 = max(ob, pa, ab / 2)

    return min(candidate1, candidate2, candidate3, candidate4)
```

**java**

```java
static double solve(double[] P, double[] A, double[] B) {
    double[] O = {0, 0};
    double oa = dist(O, A), pa = dist(P, A);
    double ob = dist(O, B), pb = dist(P, B);
    double ab = dist(A, B);

    double c1 = Math.max(oa, pa);
    double c2 = Math.max(ob, pb);
    double c3 = Math.max(oa, Math.max(pb, ab / 2));
    double c4 = Math.max(ob, Math.max(pa, ab / 2));

    return Math.min(Math.min(c1, c2), Math.min(c3, c4));
}

static double dist(double[] p, double[] q) {
    return Math.hypot(p[0] - q[0], p[1] - q[1]);
}
```

**cpp**

```cpp
double dist(vector<double>& p, vector<double>& q) {
    return hypot(p[0] - q[0], p[1] - q[1]);
}

double solve(vector<double>& P, vector<double>& A, vector<double>& B) {
    vector<double> O = {0, 0};
    double oa = dist(O, A), pa = dist(P, A);
    double ob = dist(O, B), pb = dist(P, B);
    double ab = dist(A, B);

    double c1 = max(oa, pa);
    double c2 = max(ob, pb);
    double c3 = max({oa, pb, ab / 2});
    double c4 = max({ob, pa, ab / 2});

    return min({c1, c2, c3, c4});
}
```

---

## Further Optimization (If Possible)

Since computing every pairwise distance and evaluating all 4 candidate structures takes only a small constant number of arithmetic operations per test case, this approach already runs in constant time per test case, matching the theoretical lower bound since every distance between the 4 relevant points must be computed at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every relevant pairwise distance is computed, evaluating the 4 exhaustive candidate structures and taking the minimum is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (binary search with numerical feasibility checks) | O(log(precision)) per test case | O(1) | Correct but performs unnecessary iterative work compared to a direct formula. |
| Optimized (4 candidate structure evaluation) | O(1) per test case | O(1) | The expected answer, directly computing the exact minimum radius. |

---

## Key Takeaways

The core idea is that with only 2 lanterns sharing the exact same radius, every possible way of forming a connected illuminated path between the origin and the destination reduces to 1 of exactly 4 exhaustive candidate structures, letting the exact minimum radius be computed directly without any iterative search.

### Common Mistakes

- Forgetting to check the case where a single lantern alone covers both the origin and the destination, only considering the 2 lantern overlap case.
- Using the full distance between the 2 lanterns instead of half that distance when checking whether 2 equal radius circles overlap.
- Performing an unnecessary iterative binary search when the exact answer can be computed directly from a small fixed set of candidates.
- Forgetting that the origin and destination assignments to the 2 lanterns can be swapped, missing 1 of the 4 total candidate structures.

### Edge Cases

| Case | Detail |
|---|---|
| 1 lantern already very close to both the origin and the destination | Correctly favors the single lantern candidate, giving a small resulting minimum radius. |
| The 2 lanterns positioned very far apart from each other | Correctly makes the 2 lantern overlap candidates require a larger radius, potentially favoring a single lantern instead. |
| The origin and destination positioned very close to each other | Still correctly handled by the same 4 candidate evaluation, naturally producing a small resulting radius. |
| 1 lantern positioned exactly between the origin and the destination | Still correctly handled, since the single lantern candidate naturally accounts for this favorable positioning. |

### Interview Tips

This problem rewards recognizing that a seemingly continuous optimization problem over an infinite range of possible paths actually reduces to checking a small, fully exhaustive set of discrete candidate structures. Clearly explaining why exactly 4 candidates suffice, given only 2 lanterns are available, demonstrates a rigorous, proof backed simplification rather than a guessed shortcut.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were 3 or more lanterns instead of just 2, think about how the number of candidate structures would grow substantially, likely requiring a more general graph based connectivity approach instead of direct enumeration.  
>   
> If they say can you avoid the binary search entirely, think about how each feasibility condition checked during the search can instead be solved directly for its own minimum required radius.  
>   
> If they say what if the 2 lanterns could have independently different radii, think about how the overlap and coverage conditions would need to be reformulated using 2 separate radius variables instead of a single shared one.

### Interview Follow up Questions

- How would this approach need to change if there were 3 or more lanterns instead of just 2?
- Can you explain why exactly 4 candidate structures are sufficient to cover every possible case here?
- What would change if the 2 lanterns were allowed to have independently different radius values?
- Why does half the distance between 2 equal circles' centers determine exactly when they first touch?

### Pattern Connections

- Minimum radius or minimum power optimization problems, where a small fixed set of structural candidates fully exhausts the search space.
- Circle overlap and containment conditions, a foundational building block across many geometry problems involving coverage or connectivity.
- Exhaustive case enumeration over a small fixed number of structural configurations, a common technique whenever a problem's limited entity count bounds the number of meaningfully distinct scenarios.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time per test case using a small constant number of distance computations, with O(1) additional space.

---

## Final Summary

- Pattern: exhaustive evaluation of a small fixed set of structural candidates for minimum radius coverage using 2 equal circles.
- Core Idea: the answer is the smallest radius among 4 candidates, either 1 lantern alone covering both endpoints, or the 2 lanterns splitting endpoint coverage while their circles overlap.
- Time: O(1) per test case for the optimized direct computation, compared to an iterative binary search approach.
- Space: O(1) for both approaches.
- Most Important Observation: with only 2 lanterns available, every possible connected path structure reduces to exactly 4 exhaustive candidates.
- Interview Difficulty: intermediate, requiring a careful case analysis to identify the fully exhaustive set of candidate structures.
- One line memory trick: check both single lantern coverage options and both split coverage with overlap options, then take the minimum.

---

# Practice in the code editor

## Problem

Monocarp tries to get home from work. He is currently at the point O = (0, 0) of a two dimensional plane; his house is at the point P = (P_x, P_y).

Unfortunately, it is late in the evening, so it is very dark. Monocarp is afraid of the darkness. He would like to go home along a path illuminated by something. Thankfully, there are two lanterns, located at the points A = (A_x, A_y) and B = (B_x, B_y). You can choose any non-negative number w and set the power of both lanterns to w. If a lantern's power is set to w, it illuminates a circle of radius w centred at the lantern location (including the border of the circle).

You have to choose the minimum non-negative value w for the power of the lanterns such that there is a path from the point O to the point P which is completely illuminated. You may assume that the lanterns do not interfere with Monocarp's movement.

The path may lie inside one circle only, or pass from one circle to the other; in the latter case the two circles must touch or intersect so that the path stays lit where it crosses from one to the other.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of three lines. The first line contains two integers P_x and P_y, the coordinates of Monocarp's home. The second line contains two integers A_x and A_y, the coordinates of the first lantern. The third line contains two integers B_x and B_y, the coordinates of the second lantern.

Output format: For each test case print one line with a single real number: the minimum possible w. Your answer is considered correct if its absolute or relative error does not exceed 10^-6; printing 10 digits after the decimal point is enough.

## Examples

**Example 1**

```
Input:  t = 2
P = (3, 3), A = (1, 0), B = (-1, 6)
P = (3, 3), A = (-1, -1), B = (4, 3)
Output: 3.6055512755
3.2015621187
```

Test 1: lantern A alone can light both O and P if w is at least max(|OA|, |PA|) = max(1, sqrt(13)) = sqrt(13) = 3.6055512755. Every other option needs a larger w.
Test 2: let lantern A light O (distance sqrt(2)) and lantern B light P (distance 1). The two circles must also touch, which needs w >= |AB| / 2 = sqrt(41) / 2 = 3.2015621187. This is smaller than using one lantern alone (5 for B, sqrt(32) for A), so the answer is 3.2015621187.

## Constraints

- `1 <= t <= 10^4`
- `-10^3 <= P_x, P_y, A_x, A_y, B_x, B_y <= 10^3`
- `The points O, P, A and B are pairwise different.`

## Hints

<details><summary>Hint 1</summary>

The illuminated region is the union of two equal-radius circles.

</details>

<details><summary>Hint 2</summary>

Check whether a single lantern alone can cover both endpoints.

</details>

<details><summary>Hint 3</summary>

Check whether splitting coverage between the two lanterns, with their circles overlapping, gives a smaller radius.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    cout << fixed << setprecision(10);
    while (t--) {
        double px, py, ax, ay, bx, by;
        cin >> px >> py >> ax >> ay >> bx >> by;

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
            double px = sc.nextDouble(), py = sc.nextDouble();
            double ax = sc.nextDouble(), ay = sc.nextDouble();
            double bx = sc.nextDouble(), by = sc.nextDouble();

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
        px, py = map(int, input().split())
        ax, ay = map(int, input().split())
        bx, by = map(int, input().split())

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
  const [px, py] = lines[idx++].split(' ').map(Number);
  const [ax, ay] = lines[idx++].split(' ').map(Number);
  const [bx, by] = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
2
3 3
1 0
-1 6
3 3
-1 -1
4 3
```

Expected output:

```
3.6055512755
3.2015621187
```

