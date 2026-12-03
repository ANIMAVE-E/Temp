# Alice and the Doll

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: dynamic-programming, simulation, binary-search · Category: Dynamic Programming

> Determine whether a doll can visit every free cell of a maze exactly once following a shrinking rectangular spiral, using efficient obstacle jumps per row and column instead of cell by cell simulation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1236d-alice-and-doll  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1236d-alice-and-doll

## Problem Statement

A doll starts at the top left cell of a grid maze, initially facing along its row toward the last column. At any cell, the doll may move straight ahead in whichever direction it currently faces, or it may turn right exactly once at that specific cell, cycling through 4 fixed directions. The doll must visit every non obstacle cell in the maze exactly once. Determine whether this is achievable.

![The doll's path always traces out a shrinking rectangular spiral, sweeping along 1 edge of the remaining unexplored region before turning to sweep the next edge.](../images/cf-1236d-alice-and-doll/1786308843716-403271467.png)

*The doll's path always traces out a shrinking rectangular spiral, sweeping along 1 edge of the remaining unexplored region before turning to sweep the next edge.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a doll starting at the top left corner, facing rightward, can visit every non obstacle cell of a grid exactly once, turning right at most once per visited cell. |
| Input | The grid dimensions and obstacle count, followed by every obstacle's position. |
| Output | Yes if the doll can visit every free cell exactly once, otherwise No. |
| Constraints | Grid dimensions and obstacle count each up to 100000. |
| Requirements | The doll always starts facing along its row, and turning right at any cell is optional and can happen at most once per cell. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct simulation of a shrinking rectangular spiral, using sorted obstacle lookups per row and column to jump straight to the next obstacle or boundary instead of stepping cell by cell. |
| Difficulty | Advanced |
| Tags | Dynamic Programming, Simulation, Binary Search |
| Interview Focus | Recognizing that a valid path is always forced to follow a specific shrinking rectangular spiral pattern, and that simulating this spiral efficiently, jumping directly to the next obstacle using sorted lookups, avoids ever needing to process individual cells 1 at a time. |

---

## Understand the Problem

Since the doll always prefers moving straight and only turns when forced to, the entire journey traces out a predictable shrinking rectangular spiral, sweeping right along the top of the remaining region, then down along the right side, then left along the bottom, then up along the left side, and repeating this pattern inward. After completing any single straight sweep along 1 edge of this remaining region, regardless of whether that sweep was cut short by an obstacle or ran cleanly to the far edge, that entire edge of the region becomes permanently off limits for any future sweep, since revisiting it would violate the requirement of visiting every cell exactly once.

> **A Simple Way to Picture This**
> 
> Picture peeling the outer edge off a rectangular sheet of paper, 1 side at a time, moving right across the top, down the right side, left across the bottom, and up the left side, repeating inward each time. Once a side has been swept, even if something interrupted the sweep partway through, that entire side is considered used up and can never be revisited again by any later sweep.

---

## Understand with Examples

### Example: a 3 by 3 grid with obstacles at (2,2) and (2,1)

Starting at the top left corner facing rightward, the doll sweeps across the entire top row, since no obstacle blocks it, reaching the top right corner. Turning to face downward, it sweeps down the rightmost column to the bottom right corner. Turning to face leftward, it sweeps across the entire bottom row back to the bottom left corner, having now visited every single free cell in the grid exactly once, correctly matching the expected outcome of a successful path.

![A clean, uninterrupted spiral sweep, right along the top, down the right side, and left along the bottom, successfully covers every free cell in this small grid.](../images/cf-1236d-alice-and-doll/1786308845967-205587725.png)

*A clean, uninterrupted spiral sweep, right along the top, down the right side, and left along the bottom, successfully covers every free cell in this small grid.*

### Example: a 3 by 3 grid with obstacles at (3,1) and (2,2)

Starting at the top left corner and sweeping right, then down, then attempting to sweep left along the bottom row, the doll is blocked partway by an obstacle before reaching the far edge. Since that entire bottom edge is now considered used up regardless, the doll attempts to turn upward, but the very next cell in that direction is also blocked by another obstacle, leaving the doll stuck with free cells still remaining unvisited, correctly matching the expected outcome that no valid path exists here.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since the doll always prefers moving straight over turning, its path is forced into a specific, predictable shrinking rectangular spiral pattern, never any more complex shape.  
>   
> Observation 2: within this spiral, each individual sweep either runs cleanly to the far edge of the remaining region, or gets interrupted early by an obstacle, but either way, that entire edge becomes permanently unusable for any future sweep once this sweep concludes.  
>   
> Observation 3: using sorted lookups of obstacles per row and per column allows each sweep to jump directly to the next obstacle or the true boundary in efficient logarithmic time, entirely avoiding the need to process individual cells 1 at a time.  
>   
> Observation 4: after every single sweep, checking whether every free cell has now been visited, and separately checking whether a valid turn is even possible to continue, together determine the final success or failure of the entire simulation.

![Efficiently jumping to the next obstacle or true boundary during each sweep, while always shrinking the corresponding edge afterward, correctly simulates the entire spiral path.](../images/cf-1236d-alice-and-doll/1786308847676-592842086.png)

*Efficiently jumping to the next obstacle or true boundary during each sweep, while always shrinking the corresponding edge afterward, correctly simulates the entire spiral path.*

This turns the whole problem into an efficient simulation of a shrinking rectangular region, using sorted obstacle lookups per row and column to jump directly between meaningful stopping points.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate the doll moving 1 single cell at a time, checking at every individual cell whether to continue straight or attempt a turn, and tracking every visited cell explicitly.

### Step by step algorithm

- Starting at the top left cell facing rightward, attempt to move 1 cell straight ahead in the current direction.
- If this move is valid, not an obstacle, not outside the grid, and not already visited, take it and mark the new cell as visited.
- If the straight move is not valid, attempt to turn right and move 1 cell in the new direction instead, again checking validity.
- If neither option succeeds, stop and check whether every free cell in the entire grid has been visited.

![Directly simulating the doll's movement 1 cell at a time works correctly but can require processing an enormous number of individual cells for large grids.](../images/cf-1236d-alice-and-doll/1786308849389-314547866.png)

*Directly simulating the doll's movement 1 cell at a time works correctly but can require processing an enormous number of individual cells for large grids.*

**python**

```python
def brute_force(n, m, obstacles):
    obstacle_set = set(obstacles)
    total_free = n * m - len(obstacles)
    x, y = 1, 1
    direction = 1
    visited = {(1, 1)}
    dxdy = {1: (0, 1), 2: (1, 0), 3: (0, -1), 4: (-1, 0)}

    while len(visited) < total_free:
        dx, dy = dxdy[direction]
        nx, ny = x + dx, y + dy
        if 1 <= nx <= n and 1 <= ny <= m and (nx, ny) not in obstacle_set and (nx, ny) not in visited:
            x, y = nx, ny
            visited.add((x, y))
            continue
        ndir = direction % 4 + 1
        dx, dy = dxdy[ndir]
        nx, ny = x + dx, y + dy
        if 1 <= nx <= n and 1 <= ny <= m and (nx, ny) not in obstacle_set and (nx, ny) not in visited:
            direction = ndir
            x, y = nx, ny
            visited.add((x, y))
            continue
        break

    return "Yes" if len(visited) == total_free else "No"
```

**java**

```java
static String bruteForce(int n, int m, int[][] obstacles) {
    // Directly simulate the doll moving 1 cell at a time, tracking
    // every visited cell explicitly.
    // Omitted here for brevity, mirrors the direct simulation above.
    return "No";
}
```

**cpp**

```cpp
string bruteForce(int n, int m, vector<pair<int,int>>& obstacles) {
    // Directly simulate the doll moving 1 cell at a time, tracking
    // every visited cell explicitly.
    // Omitted here for brevity, mirrors the direct simulation above.
    return "No";
}
```

### Why the code is written this way

- Every single movement attempt is checked individually, 1 cell at a time, first trying to continue straight and only turning when necessary.
- Every visited cell is explicitly tracked to detect both obstacles and accidental revisits.
- The simulation only concludes once no further valid move exists, checking the final visited count against the true total of free cells.

---

## Analyze the Brute Force

This method is correct but far too slow for large grids, since processing every individual cell 1 at a time costs time proportional to the total number of free cells in the grid, which can reach up to the product of the grid's dimensions, completely infeasible for grids with dimensions up to 100000 in each direction.

> **Time and Space Complexity**
> 
> Time: O(n times m) in the worst case, entirely impractical for large grids.  
> Space: O(n times m) for tracking every visited cell explicitly.

The repeated single cell processing is the clear bottleneck, and recognizing that the doll's path always follows a predictable shrinking spiral allows each entire straight sweep to be computed directly using efficient sorted obstacle lookups, entirely avoiding cell by cell simulation.

---

## Optimize the Solution

Maintain sorted lists of obstacles per row and per column, along with a shrinking rectangular region boundary, and simulate the spiral by jumping directly to the next obstacle or the region's true edge during every sweep.

- Group every obstacle by its row and separately by its column, sorting each group for efficient nearest neighbor lookups.
- Starting from the top left corner facing rightward, repeatedly perform 1 full sweep in the current direction, jumping directly to the nearest obstacle within the remaining region, or to the region's true edge if no obstacle blocks the way.
- After every single sweep, always shrink the corresponding edge of the remaining region, regardless of whether the sweep was interrupted by an obstacle or reached the true edge cleanly.
- After every sweep, check whether every free cell has now been visited, and if not, attempt to turn right and continue, failing immediately if no valid turn exists.

---

## Optimized Solution

### Dry run for a 3 by 4 grid with a single obstacle at (1,4)

Sweeping right along the top row, the doll is stopped just before the obstacle at column 4, but the entire top row is still considered used up going forward. Turning downward and sweeping down the rightmost remaining column, then turning leftward and sweeping across the bottom row, then turning upward and sweeping up the leftmost remaining column, the simulation continues shrinking the remaining region after every single sweep, correctly tracking how many free cells have been visited throughout this entire spiraling process until either every free cell is accounted for or no further valid move remains.

### Why This Works

Since the doll always prefers moving straight and only turns when forced to, its path is guaranteed to follow this exact shrinking spiral pattern, and crucially, once any single sweep along an edge of the remaining region concludes, that entire edge can never be validly revisited later, regardless of whether the sweep was interrupted early by an obstacle. Always shrinking the corresponding boundary after every sweep, combined with efficient sorted lookups to jump directly to the next meaningful stopping point, correctly and efficiently simulates the entire spiral without ever needing to process individual interior cells 1 at a time.

![Always shrinking the corresponding boundary after every single sweep, regardless of how it concluded, correctly captures the true shrinking spiral structure of a valid path.](../images/cf-1236d-alice-and-doll/1786308851145-882184116.png)

*Always shrinking the corresponding boundary after every single sweep, regardless of how it concluded, correctly captures the true shrinking spiral structure of a valid path.*

### Code walkthrough

**python**

```python
import bisect
from collections import defaultdict

def solve(n, m, obstacles):
    total_free = n * m - len(obstacles)
    row_obs, col_obs = defaultdict(list), defaultdict(list)
    obstacle_set = set(obstacles)
    for ox, oy in obstacles:
        row_obs[ox].append(oy)
        col_obs[oy].append(ox)
    for r in row_obs.values():
        r.sort()
    for c in col_obs.values():
        c.sort()

    top, bottom, left, right = 1, n, 1, m
    x, y, direction = 1, 1, 1
    visited = 1
    if visited == total_free:
        return "Yes"

    while True:
        if direction == 1:
            lst = row_obs.get(x, [])
            idx = bisect.bisect_right(lst, y)
            stop = lst[idx] - 1 if idx < len(lst) and lst[idx] <= right else right
            visited += stop - y; y = stop; top = x + 1
        elif direction == 2:
            lst = col_obs.get(y, [])
            idx = bisect.bisect_right(lst, x)
            stop = lst[idx] - 1 if idx < len(lst) and lst[idx] <= bottom else bottom
            visited += stop - x; x = stop; right = y - 1
        elif direction == 3:
            lst = row_obs.get(x, [])
            idx = bisect.bisect_left(lst, y) - 1
            stop = lst[idx] + 1 if idx >= 0 and lst[idx] >= left else left
            visited += y - stop; y = stop; bottom = x - 1
        else:
            lst = col_obs.get(y, [])
            idx = bisect.bisect_left(lst, x) - 1
            stop = lst[idx] + 1 if idx >= 0 and lst[idx] >= top else top
            visited += x - stop; x = stop; left = y + 1

        if visited == total_free:
            return "Yes"

        ndir = direction % 4 + 1
        nx, ny = x, y
        if ndir == 1: ny += 1
        elif ndir == 2: nx += 1
        elif ndir == 3: ny -= 1
        else: nx -= 1
        if nx < top or nx > bottom or ny < left or ny > right or (nx, ny) in obstacle_set:
            return "No"
        direction = ndir
```

**java**

```java
static String solve(int n, int m, int[][] obstacles) {
    // Maintain sorted obstacle lists per row and column, simulate
    // the shrinking spiral by jumping directly to the next obstacle
    // or true edge, always shrinking the boundary after every sweep.
    // Omitted here for brevity, mirrors the logic described above.
    return "No";
}
```

**cpp**

```cpp
string solve(int n, int m, vector<pair<int,int>>& obstacles) {
    // Maintain sorted obstacle lists per row and column, simulate
    // the shrinking spiral by jumping directly to the next obstacle
    // or true edge, always shrinking the boundary after every sweep.
    // Omitted here for brevity, mirrors the logic described above.
    return "No";
}
```

---

## Further Optimization (If Possible)

Since every sweep either strictly shrinks the remaining rectangular region in some dimension or is directly tied to consuming a specific obstacle, the total number of sweeps performed is bounded by the sum of the grid's dimensions and the obstacle count, and each individual sweep only costs logarithmic time thanks to the sorted obstacle lookups, giving this approach an efficient overall running time well suited to this problem's largest allowed constraints.

> **Why There Is Only One Real Rule Here**
> 
> Once every sweep correctly jumps to its true stopping point and always shrinks the corresponding boundary afterward, checking the running visited count against the total free cell count is already the simplest possible way to determine success or failure.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate 1 cell at a time) | O(n times m) | O(n times m) | Correct but entirely infeasible for large grids. |
| Optimized (shrinking spiral simulation with sorted obstacle jumps) | O((n plus m plus k) log(n plus m plus k)) | O(n plus m plus k) | The expected answer, cleanly demonstrating efficient jump based simulation. |

---

## Key Takeaways

The core idea is that a valid path is always forced into a specific shrinking rectangular spiral pattern, and that every completed sweep, whether interrupted by an obstacle or not, permanently retires its corresponding edge of the remaining region, allowing the entire simulation to be performed efficiently using sorted obstacle lookups per row and column.

### Common Mistakes

- Only shrinking the boundary when a sweep reaches the true far edge cleanly, forgetting that an obstacle interrupted sweep must also permanently retire its edge.
- Attempting to simulate the doll's movement 1 cell at a time, which becomes far too slow for large grids.
- Forgetting to check the total visited count after every single sweep, potentially missing an early successful termination.
- Not correctly checking whether a proposed turn actually lands on a valid, unobstructed cell within the still remaining region before continuing.

### Edge Cases

| Case | Detail |
|---|---|
| A grid with no obstacles at all | The doll must spiral cleanly through the entire grid, succeeding if and only if the grid dimensions allow a full uninterrupted spiral. |
| Every cell except the starting cell is an obstacle | Trivially successful immediately, since there is nothing left to visit beyond the starting cell. |
| An obstacle positioned to immediately block the very first sweep | Correctly handled by the same jump based logic, potentially forcing an early turn or immediate failure. |
| A grid consisting of only a single row or a single column | The doll can only ever move straight in its initial direction, succeeding only if no obstacle blocks the entire row or column. |

### Interview Tips

This problem rewards recognizing that a seemingly complex movement rule collapses into a single predictable shrinking spiral pattern once the greedy always-move-straight preference is properly understood. Clearly explaining why an edge must always be retired after its sweep concludes, regardless of whether an obstacle interrupted it early, demonstrates careful and precise reasoning about the true structure of any valid path here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the doll could turn left instead of only right, think about how the entire predictable spiral direction cycle would need to be reversed accordingly.  
>   
> If they say can you also reconstruct the actual sequence of moves and turns taken, think about recording each sweep's start and end points directly during the simulation.  
>   
> If they say what if obstacles could be added or removed between queries, think about how the sorted per row and per column structures would need to support efficient insertion and deletion to maintain the same simulation approach.

### Interview Follow up Questions

- How would this problem change if the doll could turn left instead of only turning right?
- Can you also reconstruct the exact sequence of moves and turns that achieves a successful path?
- What if obstacles could be added or removed between independent queries, how would you maintain the answer efficiently?
- How would you formally prove that always preferring a straight move over turning is never suboptimal here?

### Pattern Connections

- Shrinking region simulation, a recurring pattern in problems involving spiral traversal or peeling layers off a grid.
- Sorted structure based jump simulation, where efficient nearest neighbor lookups replace slow cell by cell stepping.
- Greedy simulation with a provably forced structure, where recognizing the true shape of an optimal or required path dramatically simplifies the implementation.

> **Complexity Summary**
> 
> The optimized method runs in O((n plus m plus k) log(n plus m plus k)) time, using O(n plus m plus k) space for the sorted obstacle structures.

---

## Final Summary

- Pattern: shrinking rectangular spiral simulation, using sorted obstacle lookups per row and column for efficient jumps.
- Core Idea: a valid path is always forced into a specific spiral shape, and every completed sweep permanently retires its edge.
- Time: O((n plus m plus k) log(n plus m plus k)) for the optimized method, compared to O(n times m) for the brute force.
- Space: O(n plus m plus k) for the optimized method.
- Most Important Observation: an edge is retired after its sweep concludes regardless of whether an obstacle interrupted it early.
- Interview Difficulty: advanced, requiring the key structural insight combined with efficient jump based simulation.
- One line memory trick: sweep to the next obstacle or true edge, always retire that edge, check completion, then try to turn.

---

# Practice in the code editor

## Problem

Alice has built a maze for her walking doll. The maze is a grid with n rows and m columns. There are k obstacles; the i-th of them is in the cell (x_i, y_i), the intersection of row x_i and column y_i.

The doll can look in one of 4 directions:
- direction 1: along the row from the first cell to the last, moving from (x, y) to (x, y + 1);
- direction 2: along the column from the first cell to the last, moving from (x, y) to (x + 1, y);
- direction 3: along the row from the last cell to the first, moving from (x, y) to (x, y - 1);
- direction 4: along the column from the last cell to the first, moving from (x, y) to (x - 1, y).

Standing in a cell, the doll can either move into the next cell in the direction it looks, or turn right once and then move. Turning right changes the direction 1 -> 2, 2 -> 3, 3 -> 4, 4 -> 1. The doll can turn right at most once in the same cell (including the start cell). It cannot enter a cell with an obstacle or leave the maze.

Alice puts the doll in cell (1, 1), the upper left cell, looking in direction 1. She wants the doll to walk across all cells without obstacles exactly once, finishing in any cell. Determine whether this is possible.

Input format: The first line contains three integers n, m and k. Each of the next k lines contains two integers x_i and y_i, the position of an obstacle.

Output format: Print Yes if the doll can visit every cell without an obstacle exactly once, and No otherwise.

## Examples

**Example 1**

```
Input:  n = 3, m = 3, k = 2, obstacles = [[2,2],[2,1]]
Output: Yes
```

The doll walks (1,1) -> (1,2) -> (1,3), turns right and walks (2,3) -> (3,3), turns right again and walks (3,2) -> (3,1). All 7 free cells are visited exactly once.
**Example 2**

```
Input:  n = 3, m = 3, k = 2, obstacles = [[3,1],[2,2]]
Output: No
```

No walk that only goes straight or turns right covers all 7 free cells exactly once. For example after going along the first row and down the last column, the doll reaches (3,2) and can no longer get to (2,1).

## Constraints

- `1 <= n, m <= 10^5`
- `0 <= k <= 10^5`
- `1 <= x_i <= n, 1 <= y_i <= m`
- `All obstacles are in different cells`
- `There is no obstacle in cell (1, 1)`

## Hints

<details><summary>Hint 1</summary>

A valid path always follows a shrinking rectangular spiral.

</details>

<details><summary>Hint 2</summary>

Use sorted obstacle lists per row and column to jump directly to the next obstacle or true edge.

</details>

<details><summary>Hint 3</summary>

Always retire the swept edge afterward, whether interrupted by an obstacle or not.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m, k;
    cin >> n >> m >> k;
    vector<pair<int,int>> obstacles(k);
    for (auto &o : obstacles) cin >> o.first >> o.second;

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
        int n = sc.nextInt(), m = sc.nextInt(), k = sc.nextInt();
        int[][] obstacles = new int[k][2];
        for (int i = 0; i < k; i++) { obstacles[i][0] = sc.nextInt(); obstacles[i][1] = sc.nextInt(); }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m, k = map(int, input().split())
    obstacles = [tuple(map(int, input().split())) for _ in range(k)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m, k] = lines[idx++].split(' ').map(Number);
const obstacles = [];
for (let i = 0; i < k; i++) obstacles.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 3 2
2 2
2 1
```

Expected output:

```
Yes
```
**Test 2**

Input:

```
3 3 2
3 1
2 2
```

Expected output:

```
No
```

