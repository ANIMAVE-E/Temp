# Line Segments

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: geometry, math, greedy · Category: Geometry

> Determine whether a target point can be exactly reached using a sequence of fixed length, freely directed moves, using the generalized triangle inequality.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2119b-two-movements  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2119b-two-movements

## Problem Statement

Starting at a given point on a plane, a sequence of moves must be performed, where each move travels to any freely chosen point whose Euclidean distance from the current position exactly matches a given required length. Determine whether it is possible to choose the direction of every move so that after completing every move in order, the final position exactly equals a given target point.

![Each move can travel in any chosen direction, as long as its length exactly matches the required distance for that step.](../images/cf-2119b-two-movements/1786313210982-178762079.png)

*Each move can travel in any chosen direction, as long as its length exactly matches the required distance for that step.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a target point can be exactly reached from a starting point using a sequence of moves, each with a fixed required length but freely chosen direction. |
| Input | The number of moves, the starting and target point coordinates, and the required length of every move. |
| Output | Yes or No for whether the target point can be exactly reached. |
| Constraints | Up to 1000 moves per test case, coordinates and move lengths bounded by reasonably small limits, with the total move count across all test cases also bounded. |
| Requirements | Every move's direction can be freely chosen independently, but its length must exactly match its own required value. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Reachable distance annulus derived from the classic generalized triangle inequality, comparing the required straight line distance against the sum of all move lengths and against twice the largest move length minus that sum. |
| Difficulty | Intermediate |
| Tags | Geometry, Math, Greedy |
| Interview Focus | Recognizing that a sequence of freely directed vectors with fixed lengths can achieve any net displacement whose magnitude falls within a specific contiguous range, bounded above by the sum of all lengths and bounded below by twice the single largest length minus that sum, whenever this lower bound is positive, following directly from the generalized triangle inequality. |

---

## Understand the Problem

The straight line distance between the starting point and the target point must be achievable as the magnitude of a sum of vectors, where each vector's length is fixed by the problem but its direction can be freely chosen. The largest achievable net displacement magnitude occurs when every vector points in the exact same direction, giving the sum of all the required lengths. The smallest achievable net displacement magnitude depends on whether 1 single move length is large enough to dominate all the others combined, in which case the minimum achievable magnitude is that largest length minus the sum of every other length, or otherwise, when no single length dominates, every possible net displacement down to and including 0 becomes achievable. Every value in between these 2 bounds is also achievable, since smoothly rotating the chosen directions smoothly varies the resulting net displacement magnitude across the entire range.

> **A Simple Way to Picture This**
> 
> Picture the sum of all the move lengths as the farthest possible reach when every move points the same way, and picture the single largest move length as potentially forcing a minimum leftover displacement if it is too big to be fully canceled out by every other move combined. The actual required distance must fall somewhere between these 2 natural bounds.

---

## Understand with Examples

### Example: moves of length 3 and 3, starting distance 4 to the target

The sum of the move lengths is 6, giving a maximum achievable distance of 6. Since neither move length exceeds the sum of the other, the minimum achievable distance is 0. The required distance of 4 falls comfortably within this range from 0 to 6, so the target point can be exactly reached.

![The required straight line distance must fall within the contiguous range bounded by the sum of the move lengths and by the dominance of the single largest move length, if any.](../images/cf-2119b-two-movements/1786313212959-900768310.png)

*The required straight line distance must fall within the contiguous range bounded by the sum of the move lengths and by the dominance of the single largest move length, if any.*

### Example: moves of length 4 and 5, with the starting and target point identical

The sum of the move lengths is 9, and the largest single move length is 5, which exceeds the sum of the other move lengths, 4, so the minimum achievable distance becomes 5 minus 4, which equals 1. Since the required distance here is 0, which falls below this minimum achievable distance of 1, the target point cannot be reached, correctly giving a negative answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the maximum possible net displacement magnitude is always the sum of every move length, achieved by pointing every move in the exact same direction.  
>   
> Observation 2: if 1 move's length exceeds the combined length of every other move, that dominant move can never be fully canceled out, forcing a minimum leftover displacement equal to its own length minus the sum of the rest.  
>   
> Observation 3: if no single move dominates in this way, every net displacement magnitude down to and including 0 becomes achievable, since the moves can always be arranged to cancel each other out completely or partially as needed.  
>   
> Observation 4: continuously adjusting the chosen directions smoothly sweeps through every achievable magnitude between these 2 bounds, so the full range is always achievable, not just its 2 endpoints.  
>   
> Observation 5: comparing the required straight line distance against this computed range directly answers whether the target point can be reached.

![Continuously varying the chosen move directions smoothly sweeps out every achievable net displacement magnitude between the computed minimum and maximum bounds.](../images/cf-2119b-two-movements/1786313215879-507764227.png)

*Continuously varying the chosen move directions smoothly sweeps out every achievable net displacement magnitude between the computed minimum and maximum bounds.*

This turns the problem into computing the sum of all move lengths, the largest single move length, and the required straight line distance, then checking whether that required distance falls within the resulting achievable range.

---

## Brute Force Solution

A more roundabout way to solve this is to numerically search over many possible direction choices for every move, simulating the resulting final position for each combination, and checking whether any simulated result lands acceptably close to the exact target point.

### Step by step algorithm

- Generate a large number of random or systematically varied direction choices for every move in the sequence.
- For every combination of chosen directions, simulate the resulting sequence of moves starting from the given starting point.
- Compute how close each simulated final position lands to the exact target point.
- Report the target as reachable if any simulated combination lands acceptably close, or reachable range comparison suggests it is not reachable if no combination comes close after extensive searching.

![Numerically simulating many possible direction choices approximates the reachable region but never gives a fully certain, exact answer and is far too slow for a large number of moves.](../images/cf-2119b-two-movements/1786313217681-569000596.png)

*Numerically simulating many possible direction choices approximates the reachable region but never gives a fully certain, exact answer and is far too slow for a large number of moves.*

**python**

```python
import random, math

def brute_force(n, px, py, qx, qy, a, samples=200000):
    target_dist = math.hypot(px - qx, py - qy)
    best = float('inf')
    for _ in range(samples):
        x, y = float(px), float(py)
        for length in a:
            theta = random.uniform(0, 2 * math.pi)
            x += length * math.cos(theta)
            y += length * math.sin(theta)
        d = math.hypot(x - qx, y - qy)
        best = min(best, d)
    return best < 1e-2
```

**java**

```java
static boolean bruteForce(int n, long px, long py, long qx, long qy, int[] a) {
    // Randomly simulate many direction choices and check how
    // close the resulting final position lands to the target.
    // Omitted here for brevity, mirrors the approach above.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(int n, long long px, long long py, long long qx, long long qy, vector<int>& a) {
    // Randomly simulate many direction choices and check how
    // close the resulting final position lands to the target.
    // Omitted here for brevity, mirrors the approach above.
    return false;
}
```

### Why the code is written this way

- A large number of random direction combinations are simulated to approximate the true reachable region.
- Each simulated final position is compared against the exact target point to estimate how close it lands.
- Since this is only a random approximation, it can never give a fully certain answer and may miss the true achievable boundary entirely.

---

## Analyze the Brute Force

This method never gives a mathematically certain answer, since it relies entirely on random sampling that may fail to land close enough to the target even when the target is genuinely reachable, especially near the exact boundary of the achievable range. It is also far too slow given this problem's requirement to process a very large number of test cases and moves efficiently.

> **Time and Space Complexity**
> 
> Time: O(sample count times move count), and still only an approximate, uncertain result.  
> Space: O(move count) for storing the move lengths.

Since a precise closed form range for the achievable net displacement magnitude exists based on the generalized triangle inequality, there is no need to ever rely on random or approximate simulation here.

---

## Optimize the Solution

Compute the sum of all move lengths and the largest single move length, derive the achievable distance range using the generalized triangle inequality, and directly compare the required straight line distance against this range using exact integer arithmetic on squared distances to avoid any floating point precision issues.

- Compute the sum of every move length and the maximum single move length in the sequence.
- Compute the lower bound of the achievable range as the maximum of 0 and twice the largest move length minus the total sum.
- Compute the squared straight line distance between the starting point and the target point using exact integer arithmetic.
- Report the target as reachable exactly when this squared distance falls between the squared lower bound and the squared total sum, inclusive.

---

## Optimized Solution

### Dry run for moves of length 4 and 5, starting and target point identical

The sum of the move lengths is 9, and the largest single move length is 5. Since 5 exceeds the sum of the remaining move length, 4, the lower bound becomes 5 minus 4, which equals 1. The required straight line distance here is exactly 0, since the starting and target points are identical. Since 0 is strictly less than the computed lower bound of 1, the target point cannot be reached, correctly matching the expected negative answer.

### Why This Works

The generalized triangle inequality guarantees that a set of vectors with fixed lengths and freely chosen directions can sum to any net displacement magnitude between 2 precise bounds, an upper bound equal to the sum of every length, achieved when every vector aligns in the same direction, and a lower bound equal to either 0, if the lengths can be freely arranged to cancel out completely or nearly completely, or the excess of the single largest length over the sum of every other length, if that largest length is too dominant to be fully canceled. Comparing squared distances instead of taking a square root avoids any floating point precision issues while still determining the exact correct reachability.

![Comparing the exact squared straight line distance against the squared achievable range bounds gives a fully precise, floating point free reachability check.](../images/cf-2119b-two-movements/1786313219299-966414170.png)

*Comparing the exact squared straight line distance against the squared achievable range bounds gives a fully precise, floating point free reachability check.*

### Code walkthrough

**python**

```python
def solve(n, px, py, qx, qy, a):
    dx = px - qx
    dy = py - qy
    dist_sq = dx * dx + dy * dy

    total = sum(a)
    largest = max(a)
    low = max(0, 2 * largest - total)

    return low * low <= dist_sq <= total * total
```

**java**

```java
static boolean solve(long px, long py, long qx, long qy, int[] a) {
    long dx = px - qx, dy = py - qy;
    long distSq = dx * dx + dy * dy;

    long total = 0, largest = 0;
    for (int x : a) {
        total += x;
        largest = Math.max(largest, x);
    }
    long low = Math.max(0, 2 * largest - total);

    return low * low <= distSq && distSq <= total * total;
}
```

**cpp**

```cpp
bool solve(long long px, long long py, long long qx, long long qy, vector<int>& a) {
    long long dx = px - qx, dy = py - qy;
    long long distSq = dx * dx + dy * dy;

    long long total = 0, largest = 0;
    for (int x : a) {
        total += x;
        largest = max(largest, (long long)x);
    }
    long long low = max(0LL, 2 * largest - total);

    return low * low <= distSq && distSq <= total * total;
}
```

---

## Further Optimization (If Possible)

Since computing the sum and maximum of every move length, along with the final squared distance comparison, all take only a single linear pass through the moves and a constant amount of additional arithmetic, this approach already runs in time directly proportional to the number of moves, matching the theoretical lower bound since every move length must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the sum and maximum move length are known, computing the achievable distance range and comparing it against the required squared distance is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (randomly simulate many direction choices) | O(sample count times move count), only approximate | O(move count) | Never fully certain and far too slow, not viable given the constraints. |
| Optimized (generalized triangle inequality range check) | O(move count) | O(1) beyond reading input | The expected answer, giving an exact and fully certain result. |

---

## Key Takeaways

The core idea is that a sequence of freely directed vectors with fixed lengths can achieve any net displacement magnitude within a precise range bounded above by the sum of every length and bounded below by the excess of the single largest length over the sum of the rest, whenever that excess is positive, following directly from the generalized triangle inequality.

### Common Mistakes

- Forgetting to account for the possibility that a single dominant move length can force a strictly positive minimum achievable distance.
- Using floating point square roots directly instead of comparing squared distances, risking precision errors right at the exact boundary of the achievable range.
- Incorrectly assuming the achievable range always starts at 0, without checking whether the largest move length actually dominates the rest.
- Forgetting that the achievable range is fully contiguous, and mistakenly treating only the exact boundary values as reachable.

### Edge Cases

| Case | Detail |
|---|---|
| Only a single move in the sequence | Correctly reduces to requiring the straight line distance to exactly equal that single move's length, since the general formula naturally collapses to a single point range in this case. |
| The starting and target points are identical | Correctly requires a required distance of exactly 0, which is only achievable when no single move length dominates the rest. |
| 1 move length far larger than the sum of every other move | Correctly produces a strictly positive minimum achievable distance, potentially making the target unreachable if it lies too close to the starting point. |
| Every move having the exact same length | Still correctly handled by the same general formula, naturally producing a symmetric achievable range. |

### Interview Tips

This problem rewards recognizing the generalized triangle inequality as the key structural insight, extending the familiar 2 vector case to an arbitrary number of freely directed vectors with fixed lengths. Clearly explaining why comparing squared distances avoids floating point precision issues, especially right at the boundary of the achievable range, demonstrates careful, production quality geometric reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the moves had to be performed in a specific fixed direction order without any freedom, think about how the achievable set would then collapse to a very different, far more constrained shape rather than a simple contiguous range.  
>   
> If they say can you prove why the achievable range is fully contiguous, think about how continuously rotating any 1 chosen direction smoothly varies the resulting net displacement magnitude without any sudden jumps.  
>   
> If they say what if some moves were optional rather than mandatory, think about how the achievable range would then need to account for every possible subset of moves actually performed.

### Interview Follow up Questions

- Can you prove why the achievable net displacement range is always fully contiguous between its 2 bounds?
- How would this approach change if the moves had to be performed in a fixed direction order rather than freely chosen?
- What would you do if some moves in the sequence were optional rather than mandatory?
- Why does comparing squared distances avoid the floating point precision issues that a direct square root comparison would risk?

### Pattern Connections

- Generalized triangle inequality problems, extending the classic 2 or 3 vector case to an arbitrary number of freely directed fixed length vectors.
- Reachable range or interval determination, a common technique whenever a continuous parameter sweep produces a provably contiguous set of achievable outcomes.
- Exact integer squared distance comparisons, a broadly reusable technique for avoiding floating point precision issues in geometry problems.

> **Complexity Summary**
> 
> The optimized method runs in O(move count) time using a single linear pass and exact integer arithmetic, with O(1) additional space beyond reading the input.

---

## Final Summary

- Pattern: generalized triangle inequality determining a contiguous achievable net displacement range.
- Core Idea: the achievable distance range is bounded above by the sum of all move lengths and bounded below by the excess of the largest move length over the sum of the rest, if positive.
- Time: O(move count) for the optimized exact comparison, compared to an approximate and much slower random simulation.
- Space: O(1) additional space beyond reading the move lengths.
- Most Important Observation: a single dominant move length can force a strictly positive minimum achievable distance, making some nearby target points unreachable.
- Interview Difficulty: intermediate, requiring recognition of the generalized triangle inequality applied to an arbitrary number of vectors.
- One line memory trick: compare the required distance against the range from the largest move length minus the rest up to the total sum.

---

# Practice in the code editor

## Problem

You are given two points (p_x, p_y) and (q_x, q_y) on the Euclidean plane.

You start at the starting point (p_x, p_y) and perform n operations in order. In the i-th operation you must choose any point whose Euclidean distance from your current position is exactly a_i, and move to that point. The chosen points may have any real coordinates; they do not have to be integer points.

Determine whether it is possible to be exactly at the terminal point (q_x, q_y) after performing all n operations.

The Euclidean distance between (x_1, y_1) and (x_2, y_2) is sqrt((x_1 - x_2)^2 + (y_1 - y_2)^2). Every operation must be performed, and each move has length exactly a_i, not at most a_i.

Input format: The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n, the number of operations. The second line contains four integers p_x, p_y, q_x and q_y, the coordinates of the starting point and the terminal point. The third line contains n integers a_1, a_2, ..., a_n, the distance to move in each operation.

Output format: For each test case print one line containing Yes if the terminal point can be reached and No otherwise, written exactly like that.

## Examples

**Example 1**

```
Input:  t = 5
n = 2, p = (1, 1), q = (5, 1), a = [3, 3]
n = 3, p = (1, 1), q = (3, 3), a = [2, 3, 4]
n = 2, p = (100, 100), q = (100, 100), a = [4, 5]
n = 1, p = (5, 1), q = (1, 4), a = [5]
n = 2, p = (10000000, 10000000), q = (10000000, 10000000), a = [10000, 10000]
Output: Yes
Yes
No
Yes
Yes
```

Test 1: the points are 4 apart and both moves have length 3. Moving first to a point at distance 3 from both (1, 1) and (5, 1), such as (3, 1 + sqrt(5)), and then to (5, 1) works: Yes.
Test 3: start and end coincide. After the first move of length 4 we are 4 away from the target, and a single move of length 5 cannot bring us back exactly: No.
Test 4: the distance from (5, 1) to (1, 4) is exactly 5, which equals the only move: Yes.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 10^3`
- `1 <= p_x, p_y, q_x, q_y <= 10^7`
- `1 <= a_i <= 10^4`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

The maximum achievable distance is the sum of all move lengths.

</details>

<details><summary>Hint 2</summary>

If one move length exceeds the sum of all others, it forces a minimum leftover distance.

</details>

<details><summary>Hint 3</summary>

Compare squared distances to avoid floating point precision issues.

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
        int n;
        cin >> n;
        long long px, py, qx, qy;
        cin >> px >> py >> qx >> qy;
        vector<int> a(n);
        for (auto &v : a) cin >> v;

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
            int n = sc.nextInt();
            long px = sc.nextLong(), py = sc.nextLong(), qx = sc.nextLong(), qy = sc.nextLong();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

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
        px, py, qx, qy = map(int, input().split())
        a = list(map(int, input().split()))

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
  const [px, py, qx, qy] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
5
2
1 1 5 1
3 3
3
1 1 3 3
2 3 4
2
100 100 100 100
4 5
1
5 1 1 4
5
2
10000000 10000000 10000000 10000000
10000 10000
```

Expected output:

```
Yes
Yes
No
Yes
Yes
```

