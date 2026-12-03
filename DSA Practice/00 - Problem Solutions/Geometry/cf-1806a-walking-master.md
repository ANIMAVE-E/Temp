# Walking Master

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: geometry, math · Category: Geometry

> Find the minimum number of moves to reach a target point using only diagonal up right moves and horizontal left moves, using a direct formula based on the vertical and horizontal coordinate differences.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1806a-walking-master  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1806a-walking-master

## Problem Statement

Starting at a point on an infinite grid, only 2 kinds of moves are allowed, moving 1 unit diagonally up and to the right, or moving 1 unit directly left. Find the minimum number of moves needed to reach a specific target point from the starting point, or determine that reaching it is impossible.

![Since only 1 kind of move ever changes the vertical coordinate, the exact number of diagonal moves needed is always completely determined by the required vertical distance alone.](../images/cf-1806a-walking-master/1786310889636-959890680.png)

*Since only 1 kind of move ever changes the vertical coordinate, the exact number of diagonal moves needed is always completely determined by the required vertical distance alone.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of moves to reach a target point from a starting point, using only diagonal up right moves and horizontal left moves. |
| Input | The number of test cases, followed by each test case's starting and target coordinates. |
| Output | The minimum number of moves for each test case, or negative 1 if reaching the target is impossible. |
| Constraints | Coordinates can range from negative 100000000 to 100000000. |
| Requirements | Only diagonal up right moves and horizontal left moves are allowed, with no other movement options available. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct formula application, recognizing that the vertical coordinate change fully determines the required number of diagonal moves, which then directly determines the required number of left moves. |
| Difficulty | Beginner |
| Tags | Geometry, Math |
| Interview Focus | Recognizing that since only 1 move type ever changes the vertical coordinate, the exact number of that move type is completely fixed by the required vertical distance, and the remaining horizontal requirement then directly determines the exact number of the other move type needed. |

---

## Understand the Problem

Since only the diagonal up right move ever changes the vertical coordinate, and it always increases it by exactly 1 each time, the total number of diagonal moves must be exactly equal to the required increase in the vertical coordinate. If the target's vertical coordinate is actually lower than the starting vertical coordinate, reaching it becomes immediately impossible, since the vertical coordinate can never decrease. Once the exact number of diagonal moves is known, since each diagonal move also increases the horizontal coordinate by 1, the exact number of additional left moves needed to reach the target's horizontal coordinate can be directly computed, and if this comes out negative, reaching the target is also impossible.

> **A Simple Way to Picture This**
> 
> Picture climbing a staircase where every single step upward also nudges forward slightly, but stepping backward never changes height at all. The exact number of upward steps needed is completely fixed by how much higher the destination sits, and once that is settled, the remaining forward or backward adjustment needed determines everything else.

---

## Understand with Examples

### Example: from negative 1, 0 to negative 1, 2

Since the vertical coordinate needs to increase by exactly 2, exactly 2 diagonal moves are required, which also increases the horizontal coordinate by 2 along the way. Since the target's horizontal coordinate matches the starting horizontal coordinate exactly, 2 additional left moves are needed to cancel out this extra horizontal shift, giving a total of 2 plus 2, which is exactly 4 moves, matching the expected output.

![The exact number of diagonal moves is fixed by the required vertical change, and the remaining horizontal adjustment then determines the number of left moves needed.](../images/cf-1806a-walking-master/1786310891971-627090594.png)

*The exact number of diagonal moves is fixed by the required vertical change, and the remaining horizontal adjustment then determines the number of left moves needed.*

### Example: from negative 2, negative 1 to 1, 1

Since the vertical coordinate needs to increase by exactly 2, exactly 2 diagonal moves are required, which increases the horizontal coordinate from negative 2 up to exactly 0. Since the target's horizontal coordinate is 1, which is actually greater than this resulting position, no number of left moves could ever reach it, since left moves only ever decrease the horizontal coordinate further, making this specific target impossible to reach, correctly giving an answer of negative 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since only the diagonal move ever changes the vertical coordinate, and always increases it by exactly 1, the exact number of diagonal moves needed is completely fixed by the required vertical distance.  
>   
> Observation 2: if the target's vertical coordinate is lower than the starting vertical coordinate, reaching it becomes immediately impossible, since the vertical coordinate can never decrease through any available move.  
>   
> Observation 3: after accounting for the horizontal shift caused by the required diagonal moves, the exact number of additional left moves needed to reach the target's horizontal coordinate can be directly computed.  
>   
> Observation 4: if this computed number of left moves comes out negative, meaning the diagonal moves alone already overshoot the target horizontally with no way back, reaching the target is also impossible.

![Directly computing the required number of diagonal moves from the vertical distance, then the required number of left moves from the remaining horizontal distance, immediately gives the answer.](../images/cf-1806a-walking-master/1786310894468-274095313.png)

*Directly computing the required number of diagonal moves from the vertical distance, then the required number of left moves from the remaining horizontal distance, immediately gives the answer.*

This turns the whole problem into a direct 2 step calculation, first fixing the exact number of diagonal moves from the vertical requirement, then computing the exact number of left moves from the remaining horizontal requirement.

---

## Brute Force Solution

A more roundabout way to solve this is to directly explore every possible sequence of moves, treating this as a general shortest path search across every reachable point until the target is found or every reasonable possibility has been exhausted.

### Step by step algorithm

- Starting from the initial point, explore every possible move, either diagonal or left, generating every newly reachable point.
- Track the number of moves taken to reach each newly discovered point.
- Continue this exploration outward, always trying both possible moves from every reached point, until the target point is found.
- Report the number of moves taken to first reach the target, or conclude it is unreachable if the search exhausts every reasonable possibility.

![Directly exploring every possible sequence of moves works correctly in principle but explores far more possibilities than are ever actually necessary.](../images/cf-1806a-walking-master/1786310896707-722419037.png)

*Directly exploring every possible sequence of moves works correctly in principle but explores far more possibilities than are ever actually necessary.*

**python**

```python
from collections import deque

def brute_force(a, b, c, d):
    if d < b:
        return -1
    visited = {(a, b): 0}
    queue = deque([(a, b)])
    while queue:
        x, y = queue.popleft()
        if (x, y) == (c, d):
            return visited[(x, y)]
        for nx, ny in [(x + 1, y + 1), (x - 1, y)]:
            if ny <= d and (nx, ny) not in visited:
                visited[(nx, ny)] = visited[(x, y)] + 1
                queue.append((nx, ny))
    return -1
```

**java**

```java
static int bruteForce(int a, int b, int c, int d) {
    // Explore every possible sequence of moves as a general shortest
    // path search across every reachable point.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(int a, int b, int c, int d) {
    // Explore every possible sequence of moves as a general shortest
    // path search across every reachable point.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return -1;
}
```

### Why the code is written this way

- Every possible move from every reached point is explored, generating new candidate points to continue searching from.
- A breadth first search style exploration guarantees the shortest number of moves to any newly reached point is found first.
- The search continues until either the target point is found or every reasonable possibility has been exhausted.

---

## Analyze the Brute Force

This method is correct but extremely slow, since the coordinates involved can range up to 100000000 in magnitude, making any direct search across individual points completely infeasible, as the number of points that would need to be explored grows far beyond any reasonable limit.

> **Time and Space Complexity**
> 
> Time: proportional to the number of points explored, entirely impractical given the large coordinate range.  
> Space: proportional to the number of points explored, equally impractical.

The repeated exploration of individual points is the clear bottleneck, and recognizing that the exact number of each move type is completely determined by simple coordinate differences allows the answer to be computed directly without any search at all.

---

## Optimize the Solution

Directly compute the required number of diagonal moves from the vertical coordinate difference, then compute the required number of left moves from the remaining horizontal coordinate difference, checking both for validity.

- Compute the required number of diagonal moves as the difference between the target and starting vertical coordinates.
- If this value is negative, immediately report that reaching the target is impossible.
- Compute the required number of left moves as the starting horizontal coordinate plus the diagonal move count, minus the target horizontal coordinate.
- If this value is negative, report that reaching the target is impossible, otherwise report the sum of both move counts as the final answer.

---

## Optimized Solution

### Dry run for starting point 1, 1 and target point 0, 2

The required number of diagonal moves is 2 minus 1, which is exactly 1, a valid non negative value. After this single diagonal move, the horizontal coordinate becomes 1 plus 1, which is 2, and the required number of left moves to reach the target horizontal coordinate of 0 becomes 2 minus 0, which is exactly 2. Adding these together gives a total of 1 plus 2, which is exactly 3, matching the expected output.

### Why This Works

Since the diagonal move is the only available move that ever changes the vertical coordinate, and always increases it by exactly 1, the total number of diagonal moves needed is always completely and uniquely determined by the required vertical distance, with no flexibility whatsoever. Once this exact count is fixed, the resulting horizontal position after all diagonal moves is also fully determined, meaning the remaining horizontal adjustment needed, achieved entirely through left moves, is likewise a single, directly computable value, correctly giving the true minimum total move count whenever both computed values are valid non negative numbers.

![Since diagonal moves are the sole source of vertical change, both required move counts are always uniquely and directly determined.](../images/cf-1806a-walking-master/1786310898539-537519917.png)

*Since diagonal moves are the sole source of vertical change, both required move counts are always uniquely and directly determined.*

### Code walkthrough

**python**

```python
def solve(a, b, c, d):
    diagonal_moves = d - b
    if diagonal_moves < 0:
        return -1

    left_moves = a + diagonal_moves - c
    if left_moves < 0:
        return -1

    return diagonal_moves + left_moves
```

**java**

```java
static long solve(long a, long b, long c, long d) {
    // Compute the required diagonal moves from the vertical
    // difference, then the required left moves from the remaining
    // horizontal difference, checking both for validity.
    // Omitted here for brevity, mirrors the logic described above.
    return -1;
}
```

**cpp**

```cpp
long long solve(long long a, long long b, long long c, long long d) {
    // Compute the required diagonal moves from the vertical
    // difference, then the required left moves from the remaining
    // horizontal difference, checking both for validity.
    // Omitted here for brevity, mirrors the logic described above.
    return -1;
}
```

---

## Further Optimization (If Possible)

Since this approach only requires a small, fixed number of arithmetic operations regardless of how large the actual coordinate values are, it already runs in constant time per test case, matching the theoretical lower bound since every given coordinate must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the exact number of diagonal moves is correctly fixed by the vertical requirement, computing the exact number of left moves from the remaining horizontal requirement is already the simplest possible way to determine the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (general shortest path search) | Proportional to the number of points explored, entirely impractical | Equally impractical | Correct in principle but infeasible given the large coordinate range. |
| Optimized (direct 2 step formula computation) | O(1) per test case | O(1) | The expected answer, cleanly demonstrating a direct coordinate based calculation. |

---

## Key Takeaways

The core idea is that since only 1 move type ever changes the vertical coordinate, the exact number of that move type is completely fixed by the required vertical distance, and this then directly determines the exact number of the other move type needed to fix the remaining horizontal distance.

### Common Mistakes

- Forgetting to check that the required number of diagonal moves is non negative before proceeding, potentially producing an invalid negative move count.
- Forgetting that diagonal moves also affect the horizontal coordinate, and not accounting for this shift when computing the required number of left moves.
- Not checking that the final computed number of left moves is also non negative, potentially missing a genuinely impossible configuration.
- Using data types that cannot safely hold the required range of coordinate values, given how large they can become in this problem.

### Edge Cases

| Case | Detail |
|---|---|
| The target's vertical coordinate is lower than the starting vertical coordinate | Immediately impossible, since the vertical coordinate can never decrease. |
| The starting point already exactly matches the target point | Correctly requires exactly 0 moves. |
| The diagonal moves alone already overshoot the target horizontally | Correctly identified as impossible, since left moves can only ever decrease the horizontal coordinate further. |
| Coordinates at the extreme allowed range, close to 100000000 in magnitude | Correctly handled by using appropriately large integer types throughout the calculation. |

### Interview Tips

This problem rewards recognizing that having only 1 move type affect a given coordinate axis completely removes any ambiguity about how many of that move type are needed, transforming what might look like a search problem into a direct, deterministic calculation. Clearly explaining why both computed move counts must be checked for validity, not just assumed correct, demonstrates careful and complete correctness reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if a third move type were introduced, giving more flexibility, think about how the previously unique determination of move counts would likely break down, requiring a more general search or optimization approach instead.  
>   
> If they say can you also reconstruct 1 valid sequence of moves achieving the minimum, think about simply performing all the required diagonal moves first, followed by all the required left moves, in any convenient order.  
>   
> If they say what if moves had different associated costs instead of all counting equally, think about how the total move count calculation would need to become a weighted sum instead of a simple count.

### Interview Follow up Questions

- How would this problem change if a third type of move were introduced, offering more flexibility?
- Can you reconstruct 1 valid sequence of moves that actually achieves the computed minimum?
- What if each move type had a different associated cost instead of counting equally, how would the calculation change?
- How would you verify your formula's correctness across a wide range of coordinate values through direct testing?

### Pattern Connections

- Direct coordinate based formula problems generally, where recognizing that 1 move type uniquely determines a required count avoids the need for any search at all.
- Grid movement problems with restricted move sets, a common theme across many geometry and simulation problems.
- Feasibility checking combined with direct calculation, a recurring pattern whenever a computed value must also be validated as non negative or otherwise reasonable.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time per test case, using O(1) additional space beyond the input coordinates.

---

## Final Summary

- Pattern: direct formula application, computing the required diagonal moves from the vertical difference, then the required left moves from the remaining horizontal difference.
- Core Idea: since only 1 move type changes the vertical coordinate, its exact count is completely fixed by the required vertical distance.
- Time: O(1) per test case for the optimized method, compared to an entirely impractical search based brute force.
- Space: O(1) for the optimized method.
- Most Important Observation: both computed move counts must be checked for non negativity to correctly determine feasibility.
- Interview Difficulty: beginner, a clean introduction to direct coordinate based movement calculations.
- One line memory trick: diagonal moves equal the vertical gap, left moves equal the resulting horizontal overshoot, both must be non negative.

---

# Practice in the code editor

## Problem

YunQian is standing on an infinite plane with the Cartesian coordinate system on it. In one move, she can move to the diagonally adjacent point on the top right or to the adjacent point on the left. That is, if she is standing on point (x, y), she can either move to point (x + 1, y + 1) or to point (x - 1, y).

YunQian initially stands at point (a, b) and wants to move to point (c, d). Find the minimum number of moves she needs to make, or declare that it is impossible.

Observe that the y coordinate never decreases (it grows by exactly 1 with each diagonal move and stays the same with each left move), and the x coordinate can only grow through diagonal moves. In particular, if the target is below the start it can never be reached.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains four integers a, b, c and d: the starting point (a, b) and the target point (c, d).

Output format: For each test case print one line with a single integer: the minimum number of moves needed to get from (a, b) to (c, d), or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  a = -1, b = 0, c = -1, d = 2
Output: 4
```

The y coordinate must grow by 2, so two diagonal moves are needed: (-1, 0) -> (0, 1) -> (1, 2). Then two left moves reach (-1, 2). In total 4 moves.
**Example 2**

```
Input:  a = -2, b = -1, c = 1, d = 1
Output: -1
```

Exactly two diagonal moves are needed to raise y from -1 to 1, which brings x from -2 to 0 at most. There is no other way to increase x, so x = 1 can never be reached and the answer is -1.

## Constraints

- `1 <= t <= 10^4`
- `-10^8 <= a, b, c, d <= 10^8`

## Hints

<details><summary>Hint 1</summary>

Only the diagonal move changes the vertical coordinate, fixing its exact count as d-b.

</details>

<details><summary>Hint 2</summary>

If d-b is negative, it's impossible.

</details>

<details><summary>Hint 3</summary>

The number of left moves is a + (d-b) - c; if negative, it's also impossible.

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
        long long a, b, c, d;
        cin >> a >> b >> c >> d;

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
            long a = sc.nextLong(), b = sc.nextLong(), c = sc.nextLong(), d = sc.nextLong();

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
        a, b, c, d = map(int, input().split())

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
  const [a, b, c, d] = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
-1 0 -1 2
```

Expected output:

```
4
```
**Test 2**

Input:

```
1
-2 -1 1 1
```

Expected output:

```
-1
```

