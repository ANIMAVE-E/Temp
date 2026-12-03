# Trapping Rain Water II

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: matrix · Category: Matrix

> Brute force to optimized: repeated relaxation until convergence versus a min-heap-driven, Dijkstra-like expansion from the grid's border.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/trapping-rain-water-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/trapping-rain-water-ii

## 1. Problem Statement

Given an m x n integer matrix **heightMap** representing the height of each unit cell in a 2D elevation map, return the total volume of water it can trap after raining.

![](../images/trapping-rain-water-ii/1785016957381-88836730.png)

*Border cells start as the initial "walls"; a min-heap always expands inward from the lowest wall found*

| Aspect | Detail |
|---|---|
| Input | An m x n integer matrix heightMap |
| Output | The total volume of water trapped after raining, treating the matrix as a 3D elevation surface |
| Goal | Find this efficiently, generalizing the classic 1D "Trapping Rain Water" problem to two dimensions |
| Constraints | m == heightMap.length; n == heightMap[i].length; 1 <= m, n <= 200; 0 <= heightMap[i][j] <= 2 * 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Water can only be trapped if it's enclosed by walls on ALL SIDES (not just left/right as in the 1D version) | The border of the grid is the only place water can ever escape, making every border cell an initial "wall" of its own height |
| The amount trapped at any interior cell depends on the LOWEST surrounding barrier that still encloses it | Always process the current globally lowest known wall first, a classic min-heap driven, Dijkstra-like expansion |
| Once water is trapped at a cell, that cell effectively becomes part of the wall for whatever is beyond it | When a cell is processed, "push it back" into consideration with an effective height of max(current wall, its own height), extending the wall inward |

---

## 3. Understand the Problem

Given a 2D elevation map, compute how much water would be trapped after rain, where water can only be trapped if it's enclosed on every side by higher (or equal) terrain, with the grid's outer border acting as the only place water can drain away.

> **Analogy: Flooding a Terrain From Its Lowest Border Point Inward**
> 
> Like slowly flooding a bowl-shaped terrain by always breaching its CURRENT lowest boundary point first (since water always finds the lowest escape route), and letting water spread inward from there. Every newly flooded interior point either lets water through freely (if it's already tall enough) or gets partially submerged (trapping water up to the height of the lowest boundary point that let the flood reach it); either way, that point now becomes part of the boundary going forward.

![](../images/trapping-rain-water-ii/1785016959264-192350566.png)

*Popping the lowest wall and pushing discovered neighbors back with a raised effective height*

---

## 4. Understand with Examples

### Example: A 5x5 bowl-shaped elevation (border height 3, ring height 2, center height 1)

| Step | Result | Why |
|---|---|---|
| The 8 cells forming the inner ring (height 2) are each enclosed by the border (height 3) | Each ring cell traps 3 - 2 = 1 unit | 8 ring cells contribute 8 * 1 = 8 units total |
| The single center cell (height 1) is enclosed by the ring, whose effective wall height (after being raised) is 3 | The center cell traps 3 - 1 = 2 units | The ring, once "flooded" to height 3, becomes the effective boundary for the center |
| Answer | 10 | 8 (ring) + 2 (center) = 10 total units of trapped water |

### Edge case: grid smaller than 3x3 in either dimension

If the grid has fewer than 3 rows or fewer than 3 columns, there can be no interior cell fully enclosed on all sides, so no water can ever be trapped, and the answer is 0.

---

## 5. How Should We Think?

Before trying to relax every cell repeatedly against its neighbors until some fixed point is reached, notice that always expanding from the GLOBALLY lowest known boundary first guarantees each cell's true trapped water level is determined the first time it's reached.

> 💡 **Building the Intuition**
> 
> Observation 1: Water can only ever be trapped if it's enclosed by terrain reaching the grid's border on every side, so every border cell is, by definition, already at the "water surface" level (height equal to its own terrain), and no water is trapped there.  
>   
> Observation 2: Starting with all border cells in a min-heap (ordered by height), the LOWEST wall in the entire current boundary is always processed first, since it represents the point where water would first overflow or be constrained.  
>   
> Observation 3: When the lowest wall cell is popped and an unvisited interior neighbor is examined, that neighbor traps water up to the popped cell's height if the neighbor is shorter (max(0, wallHeight - neighborHeight)); the neighbor itself now becomes part of the boundary going forward, with an EFFECTIVE height of max(wallHeight, neighborHeight) (its own height if taller, or the water's surface level if it was shorter).  
>   
> Observation 4: Repeating this process (always popping the currently lowest boundary cell, computing trapped water at each newly discovered neighbor, and pushing that neighbor back with its raised effective height) until every cell has been visited exactly once, correctly computes the total trapped volume.  
>   
> Recognizing that processing cells in strictly increasing order of their EFFECTIVE boundary height (via a min-heap) guarantees each cell's trapped water is correctly and finally determined the moment it's first reached is the key structural insight, directly analogous to Dijkstra's shortest-path algorithm's greedy, priority-ordered expansion.

This is a min-heap-driven, Dijkstra-like expansion pattern: always process the globally lowest known boundary cell next, computing trapped water and extending the effective boundary inward as the search proceeds.

---

## 6. Brute Force Solution

Repeatedly relax every interior cell's water level against its 4 neighbors until no cell's level can be lowered any further (a fixed-point iteration), analogous to Bellman-Ford's repeated edge relaxation instead of Dijkstra's single-pass, priority-ordered approach.

### Step by step algorithm

- Initialize every border cell's water level to its own height (border cells never trap water), and every interior cell's water level to a very large placeholder value.
- Repeatedly scan all interior cells, lowering a cell's water level to the maximum of its own terrain height and the MINIMUM water level among its 4 neighbors, whenever this would decrease its current level; repeat until a full pass makes no changes at all.

**python**

```python
def trap_rain_water(height_map):
    m, n = len(height_map), len(height_map[0])
    if m < 3 or n < 3:
        return 0
    inf = float('inf')
    water = [[inf] * n for _ in range(m)]                                   # water[i][j] = the lowest possible "water surface" level at this cell
    for i in range(m):
        water[i][0] = height_map[i][0]                                     # border cells never trap water; fix their level to their own height
        water[i][n - 1] = height_map[i][n - 1]
    for j in range(n):
        water[0][j] = height_map[0][j]
        water[m - 1][j] = height_map[m - 1][j]

    changed = True
    while changed:                                                          # repeatedly relax every interior cell's level until nothing improves
        changed = False
        for i in range(1, m - 1):
            for j in range(1, n - 1):
                min_neighbor = min(water[i - 1][j], water[i + 1][j], water[i][j - 1], water[i][j + 1])
                new_level = max(height_map[i][j], min_neighbor)
                if new_level < water[i][j]:
                    water[i][j] = new_level
                    changed = True

    total = 0
    for i in range(1, m - 1):
        for j in range(1, n - 1):
            total += water[i][j] - height_map[i][j]
    return total


if __name__ == "__main__":
    height_map = [[1, 4, 3, 1, 3, 2], [3, 2, 1, 3, 2, 4], [2, 3, 3, 2, 3, 1]]
    print(trap_rain_water(height_map))
```

**java**

```java
import java.util.*;

public class Main {
    // Conceptual brute force: repeatedly relax every interior cell's water level
    // against its 4 neighbors until nothing changes (a fixed-point iteration),
    // analogous to Bellman-Ford relaxing edges repeatedly instead of Dijkstra's
    // one-shot, priority-ordered approach.
    int trapRainWaterBruteForce(int[][] heightMap) {
        int m = heightMap.length, n = heightMap[0].length;
        if (m < 3 || n < 3) return 0;
        int[][] water = new int[m][n];
        for (int[] row : water) Arrays.fill(row, Integer.MAX_VALUE);
        for (int i = 0; i < m; i++) {
            water[i][0] = heightMap[i][0];
            water[i][n - 1] = heightMap[i][n - 1];
        }
        for (int j = 0; j < n; j++) {
            water[0][j] = heightMap[0][j];
            water[m - 1][j] = heightMap[m - 1][j];
        }
        boolean changed = true;
        while (changed) {                                                          // repeatedly relax until no cell's level can be lowered further
            changed = false;
            for (int i = 1; i < m - 1; i++) {
                for (int j = 1; j < n - 1; j++) {
                    int minNeighbor = Math.min(Math.min(water[i - 1][j], water[i + 1][j]), Math.min(water[i][j - 1], water[i][j + 1]));
                    int newLevel = Math.max(heightMap[i][j], minNeighbor);
                    if (newLevel < water[i][j]) {
                        water[i][j] = newLevel;
                        changed = true;
                    }
                }
            }
        }
        int total = 0;
        for (int i = 1; i < m - 1; i++) {
            for (int j = 1; j < n - 1; j++) {
                total += water[i][j] - heightMap[i][j];
            }
        }
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] heightMap = {{1, 4, 3, 1, 3, 2}, {3, 2, 1, 3, 2, 4}, {2, 3, 3, 2, 3, 1}};
        System.out.println(solution.trapRainWaterBruteForce(heightMap));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

// Conceptual brute force: repeatedly relax every interior cell's water level
// against its 4 neighbors until nothing changes (a fixed-point iteration).
int trapRainWaterBruteForce(vector<vector<int>>& heightMap) {
    int m = (int)heightMap.size(), n = (int)heightMap[0].size();
    if (m < 3 || n < 3) return 0;
    vector<vector<int>> water(m, vector<int>(n, INT_MAX));
    for (int i = 0; i < m; i++) { water[i][0] = heightMap[i][0]; water[i][n-1] = heightMap[i][n-1]; }
    for (int j = 0; j < n; j++) { water[0][j] = heightMap[0][j]; water[m-1][j] = heightMap[m-1][j]; }
    bool changed = true;
    while (changed) {                                                             // repeatedly relax until no cell's level can be lowered further
        changed = false;
        for (int i = 1; i < m - 1; i++) {
            for (int j = 1; j < n - 1; j++) {
                int minNeighbor = min({water[i-1][j], water[i+1][j], water[i][j-1], water[i][j+1]});
                int newLevel = max(heightMap[i][j], minNeighbor);
                if (newLevel < water[i][j]) {
                    water[i][j] = newLevel;
                    changed = true;
                }
            }
        }
    }
    int total = 0;
    for (int i = 1; i < m - 1; i++)
        for (int j = 1; j < n - 1; j++)
            total += water[i][j] - heightMap[i][j];
    return total;
}

int main() {
    vector<vector<int>> heightMap = {{1, 4, 3, 1, 3, 2}, {3, 2, 1, 3, 2, 4}, {2, 3, 3, 2, 3, 1}};
    cout << trapRainWaterBruteForce(heightMap) << endl;
    return 0;
}
```

### Why the code is written this way

- Border cells are initialized directly to their own height, since they can never trap any water regardless of the surrounding terrain.
- Interior cells start at a very large placeholder value, representing "not yet determined", and are only ever lowered, never raised, as relaxation proceeds.
- The outer while loop repeats until an entire pass produces no changes, guaranteeing every cell has reached its final, correct water level.

---

## 7. Analyze the Brute Force

Repeated relaxation eventually converges to the correct water level for every cell, so the final total is always accurate.

> **Time and Space Complexity**
> 
> **Time:** O((rows * cols) squared) in the worst case, since a full relaxation pass can be needed up to O(rows*cols) times before convergence.  
> **Space:** O(rows * cols) for the water-level grid.

**Limitation:** repeatedly re-scanning and relaxing every interior cell, potentially many times over, ignores that processing cells in strictly increasing order of boundary height (via a min-heap) can determine each cell's final water level in a single, one-shot pass, exactly analogous to why Dijkstra's algorithm outperforms repeated Bellman-Ford-style relaxation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force repeatedly relaxes every cell until convergence. Instead, use a min-heap seeded with every border cell (at its own height), and expand strictly in order of increasing height, exactly like Dijkstra's algorithm. Popping the lowest current boundary cell and examining its unvisited neighbors determines each neighbor's trapped water IMMEDIATELY and CORRECTLY (never needing revision later), since no cell processed afterward could ever present a lower effective boundary than what has already been established. Push each newly discovered neighbor back into the heap with its raised effective height, extending the boundary inward one cell at a time.

Seed a min-heap with every border cell (height, row, col), marking them all visited. While the heap is non-empty, pop the lowest-height cell; for each of its unvisited neighbors, add max(0, poppedHeight - neighborHeight) to the total trapped water, mark the neighbor visited, and push it back with height max(poppedHeight, neighborHeight). Return the accumulated total once the heap empties.

---

## 9. Optimized Solution

Use a min-heap to always expand from the currently lowest boundary cell, computing and accumulating trapped water at each newly discovered neighbor.

### Dry run for a 5x5 bowl (border height 3, ring height 2, center height 1)

| Popped wall (height) | Newly discovered neighbor(s) | Water added | Running total |
|---|---|---|---|
| Border cell, h=3 | One ring cell, h=2 | 3-2=1 | 1 |
| Border cell, h=3 | One ring cell, h=2 | 3-2=1 | 2 |
| Ring cell (now h=3), h=3 | One ring cell, h=2 | 3-2=1 | 3 |
| Ring cell (now h=3), h=3 | Center cell, h=1, AND one ring cell, h=2 | (3-1)+(3-2)=2+1=3 | 6 |
| Ring cell (now h=3), h=3 | One ring cell, h=2 | 3-2=1 | 7 |
| Ring cell (now h=3), h=3 | One ring cell, h=2 | 3-2=1 | 8 |
| Ring cell (now h=3), h=3 | One ring cell, h=2 | 3-2=1 | 9 |
| Ring cell (now h=3), h=3 | One ring cell, h=2 | 3-2=1 | 10 |

> **Final answer**
> 
> The 8 ring cells each contribute 1 unit (8 total), and the single center cell contributes 2 units, giving a final total of 10, matching the expected answer.

**python**

```python
import heapq

def trap_rain_water(height_map):
    m, n = len(height_map), len(height_map[0])
    if m < 3 or n < 3:
        return 0
    visited = [[False] * n for _ in range(m)]
    heap = []                                                               # min-heap of (height, row, col), starting with every border cell
    for i in range(m):
        for j in range(n):
            if i == 0 or i == m - 1 or j == 0 or j == n - 1:
                heapq.heappush(heap, (height_map[i][j], i, j))
                visited[i][j] = True
    dirs = [(-1, 0), (1, 0), (0, -1), (0, 1)]
    water = 0
    while heap:
        height, i, j = heapq.heappop(heap)                                 # always expand from the CURRENT lowest wall
        for di, dj in dirs:
            ni, nj = i + di, j + dj
            if 0 <= ni < m and 0 <= nj < n and not visited[ni][nj]:
                visited[ni][nj] = True
                water += max(0, height - height_map[ni][nj])               # trapped water = wall height minus this cell's own height
                heapq.heappush(heap, (max(height, height_map[ni][nj]), ni, nj))  # push back with the EFFECTIVE (raised) wall height
    return water


if __name__ == "__main__":
    height_map = [[1, 4, 3, 1, 3, 2], [3, 2, 1, 3, 2, 4], [2, 3, 3, 2, 3, 1]]
    print(trap_rain_water(height_map))
```

**java**

```java
import java.util.*;

public class Main {
    int trapRainWater(int[][] heightMap) {
        int m = heightMap.length, n = heightMap[0].length;
        if (m < 3 || n < 3) return 0;
        boolean[][] visited = new boolean[m][n];
        PriorityQueue<int[]> heap = new PriorityQueue<>((a, b) -> a[0] - b[0]);     // min-heap of {height, row, col}, starting with every border cell
        for (int i = 0; i < m; i++) {
            for (int j = 0; j < n; j++) {
                if (i == 0 || i == m - 1 || j == 0 || j == n - 1) {
                    heap.offer(new int[]{heightMap[i][j], i, j});
                    visited[i][j] = true;
                }
            }
        }
        int[][] dirs = {{-1,0},{1,0},{0,-1},{0,1}};
        int water = 0;
        while (!heap.isEmpty()) {
            int[] cur = heap.poll();                                                 // always expand from the CURRENT lowest wall
            int height = cur[0], i = cur[1], j = cur[2];
            for (int[] d : dirs) {
                int ni = i + d[0], nj = j + d[1];
                if (ni >= 0 && ni < m && nj >= 0 && nj < n && !visited[ni][nj]) {
                    visited[ni][nj] = true;
                    water += Math.max(0, height - heightMap[ni][nj]);                  // trapped water = wall height minus this cell's own height
                    heap.offer(new int[]{Math.max(height, heightMap[ni][nj]), ni, nj});  // push back with the EFFECTIVE (raised) wall height
                }
            }
        }
        return water;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] heightMap = {{1, 4, 3, 1, 3, 2}, {3, 2, 1, 3, 2, 4}, {2, 3, 3, 2, 3, 1}};
        System.out.println(solution.trapRainWater(heightMap));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int trapRainWater(vector<vector<int>>& heightMap) {
    int m = (int)heightMap.size(), n = (int)heightMap[0].size();
    if (m < 3 || n < 3) return 0;
    vector<vector<bool>> visited(m, vector<bool>(n, false));
    priority_queue<array<int,3>, vector<array<int,3>>, greater<>> heap;           // min-heap of {height, row, col}, starting with every border cell
    for (int i = 0; i < m; i++) {
        for (int j = 0; j < n; j++) {
            if (i == 0 || i == m - 1 || j == 0 || j == n - 1) {
                heap.push({heightMap[i][j], i, j});
                visited[i][j] = true;
            }
        }
    }
    int dirs[4][2] = {{-1,0},{1,0},{0,-1},{0,1}};
    int water = 0;
    while (!heap.empty()) {
        auto [height, i, j] = heap.top(); heap.pop();                              // always expand from the CURRENT lowest wall
        for (auto& d : dirs) {
            int ni = i + d[0], nj = j + d[1];
            if (ni >= 0 && ni < m && nj >= 0 && nj < n && !visited[ni][nj]) {
                visited[ni][nj] = true;
                water += max(0, height - heightMap[ni][nj]);                          // trapped water = wall height minus this cell's own height
                heap.push({max(height, heightMap[ni][nj]), ni, nj});                    // push back with the EFFECTIVE (raised) wall height
            }
        }
    }
    return water;
}

int main() {
    vector<vector<int>> heightMap = {{1, 4, 3, 1, 3, 2}, {3, 2, 1, 3, 2, 4}, {2, 3, 3, 2, 3, 1}};
    cout << trapRainWater(heightMap) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(rows * cols * log(rows * cols)), since every cell is pushed and popped from the heap at most once, each operation costing O(log(rows*cols)).  
> **Space:** O(rows * cols) for the visited grid and the heap.

### Why This Works

Processing cells in strictly increasing order of their (possibly raised) effective height guarantees that when a cell is popped, every cell that could ever constrain its trapped water level from a LOWER height has already been considered; no cell processed later could ever present a lower boundary. This means the water level computed for a newly discovered neighbor at the moment of its discovery is final and correct, exactly mirroring why Dijkstra's algorithm never needs to revisit or revise a node's shortest distance once it has been finalized.

| Case | What happens |
|---|---|
| A newly discovered neighbor is shorter than the popped wall | It traps water equal to the difference, and is pushed back with the WALL's (raised) height as its new effective boundary height |
| A newly discovered neighbor is taller than or equal to the popped wall | It traps no water, and is pushed back with its OWN height, since it now forms a taller part of the boundary |

### Code walkthrough

- Every border cell is seeded into the heap and marked visited upfront, since border cells can never trap water and always define the initial escape boundary.
- The min-heap ensures cells are always processed in strictly increasing order of their current effective height, mirroring Dijkstra's priority queue.
- max(currentHeight, neighborHeight) correctly computes the neighbor's EFFECTIVE height for future processing, whether it was submerged (raised to the wall's level) or already tall enough (using its own height).

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (repeated relaxation until convergence) | O((rows * cols) squared) | O(rows * cols) | Analogous to Bellman-Ford's repeated edge relaxation |
| Optimized (min-heap, Dijkstra-like expansion) | O(rows * cols * log(rows * cols)) | O(rows * cols) | Each cell's final water level is determined in a single pass, never revised |

---

## 11. Key Takeaways

This problem is a direct 2D generalization of the classic 1D "Trapping Rain Water" problem, solved with a min-heap-driven expansion strategy directly analogous to Dijkstra's shortest-path algorithm: always expand from the currently lowest known boundary, finalizing each cell's value the moment it's first reached.

### Common mistakes

- Forgetting to seed ALL border cells into the heap upfront, which would incorrectly allow water to seem trapped along parts of the border that should actually be free-draining.
- Pushing a discovered neighbor back with its OWN height always, instead of max(current wall height, its own height), which would incorrectly lower the effective boundary for cells beyond it.
- Using a max-heap or unordered processing instead of a min-heap, which would break the crucial "always expand from the lowest boundary first" guarantee that makes each cell's final value correct on first visit.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Grid has fewer than 3 rows or 3 columns | No interior cell can be fully enclosed, so the answer is 0 |
| The entire grid is flat (all the same height) | No water is trapped anywhere, since no cell is lower than its surrounding boundary |
| The grid has a very tall single spike surrounded by a bowl | Correctly handled, since the spike is simply never shorter than any wall reaching it, so it contributes no trapped water at its own position, while cells around it still trap correctly |

### Interview tips

- Explicitly connect this problem to Dijkstra's algorithm (both always expand from the globally lowest/shortest known frontier first), since recognizing this structural analogy demonstrates a much deeper understanding than just memorizing "use a min-heap here".

> **If The Interviewer Says This, Think This**
> 
> "Trapping rain water, but in a 2D grid (not a 1D array)" points toward a min-heap-driven expansion starting from the grid's border, directly analogous to Dijkstra's algorithm, rather than the simpler two-pointer technique used in the classic 1D version.

### Interview Follow-up Questions

- How does this relate to the classic 1D Trapping Rain Water problem? That problem uses a simpler two-pointer technique since water can only escape from exactly 2 directions (left and right); this 2D version needs the full min-heap/Dijkstra-like approach since water can escape through any point on the entire border.
- How would you also report exactly where the trapped water sits (a full water-level map, not just the total volume)? Track the computed effective height at each cell as it's finalized, storing max(0, effectiveHeight - originalHeight) per cell instead of just accumulating a running sum.
- What if the grid had "holes" (missing/undefined cells) partway through? This would require treating those cells as additional border-like escape points, seeding them into the initial heap alongside the true border cells.

### Pattern Connections

- A direct 2D generalization of the classic 1D Trapping Rain Water problem, using a min-heap-driven expansion strategy structurally identical to Dijkstra's shortest-path algorithm.

> **Complexity Summary**
> 
> Brute force: O((rows * cols) squared) time, O(rows * cols) space.  
> Optimized (min-heap, Dijkstra-like expansion): O(rows * cols * log(rows * cols)) time, O(rows * cols) space.

---

## 12. Final Summary

- **Pattern:** Min-heap-driven expansion from the grid's border, directly analogous to Dijkstra's shortest-path algorithm
- **Core Idea:** Always process the currently lowest known boundary cell first; every newly discovered neighbor's trapped water is finalized correctly the moment it's first reached
- **Time:** O(rows * cols * log(rows * cols))
- **Space:** O(rows * cols)
- **Most Important Observation:** Processing cells in strictly increasing order of effective boundary height guarantees each cell's trapped water is determined correctly on first visit, never needing revision
- **Interview Difficulty:** Hard
- **One-line memory trick:** Seed the border into a min-heap; pop the lowest wall, trap water at new neighbors, push them back raised to max(wall, self)

---

# Practice in the code editor

## Problem

Given an m x n integer matrix heightMap representing the height of each unit cell in a 2D elevation map, return the volume of water it can trap after raining.

Each cell is a 1 x 1 column of height heightMap[i][j]. Water flows between cells that share a side (up, down, left or right), never diagonally, and any water that reaches the border of the map runs off it. Because of that, cells on the border can never hold water.

For a cell, consider every path of side-adjacent cells that starts at that cell and leaves the map. The highest cell on a path (including the starting cell) is the wall the water must climb over along that path. The water level of the cell is the smallest such wall height over all paths, and the water trapped on the cell is its water level minus its own height. The answer is the total over all cells.

Input format: the first line contains two integers m and n separated by a space. Each of the next m lines contains n integers separated by single spaces, one row of heightMap.

Output format: print a single integer, the total volume of trapped water.

## Examples

**Example 1**

```
Input:  heightMap = [[1,4,3,1,3,2],[3,2,1,3,2,4],[2,3,3,2,3,1]]
Output: 4
```

After the rain, water is trapped between the blocks. There are two small ponds: the cells of height 2 and 1 in the middle row (columns 1 and 2) fill up to level 3 and hold 1 + 2 = 3 units, and the cell of height 2 in column 4 fills up to level 3 and holds 1 unit. The total volume of water trapped is 4.
**Example 2**

```
Input:  heightMap = [[3,3,3,3,3],[3,2,2,2,3],[3,2,1,2,3],[3,2,2,2,3],[3,3,3,3,3]]
Output: 10
```

The border ring has height 3, so every inner cell fills up to level 3. The eight inner cells of height 2 hold 1 unit each and the centre cell of height 1 holds 2 units, for a total of 8 + 2 = 10.

## Constraints

- `m == heightMap.length`
- `n == heightMap[i].length`
- `1 <= m, n <= 200`
- `0 <= heightMap[i][j] <= 2 * 10^4`

## Hints

<details><summary>Hint 1</summary>

Water can only be trapped if enclosed on every side, and the grid's border is the only place water can escape; seed a min-heap with every border cell at its own height.

</details>

<details><summary>Hint 2</summary>

Always pop the lowest current boundary cell; for each unvisited neighbor, trapped water there is max(0, poppedHeight - neighborHeight).

</details>

<details><summary>Hint 3</summary>

Push each newly discovered neighbor back into the heap with an effective height of max(poppedHeight, neighborHeight), extending the boundary inward.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m, n;
    cin >> m >> n;
    vector<vector<int>> heightMap(m, vector<int>(n));
    for (int i = 0; i < m; i++)
        for (int j = 0; j < n; j++)
            cin >> heightMap[i][j];

    // Write your solution here.
    // Print the total volume of water trapped after raining.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int m = sc.nextInt();
        int n = sc.nextInt();
        int[][] heightMap = new int[m][n];
        for (int i = 0; i < m; i++)
            for (int j = 0; j < n; j++)
                heightMap[i][j] = sc.nextInt();

        // Write your solution here.
        // Print the total volume of water trapped after raining.
    }
}

```

**python**

```python
def main():
    m, n = map(int, input().split())
    height_map = [list(map(int, input().split())) for _ in range(m)]

    # Write your solution here.
    # Print the total volume of water trapped after raining.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [m, n] = data[0].split(' ').map(Number);
const heightMap = [];
for (let i = 0; i < m; i++) heightMap.push(data[i + 1].split(' ').map(Number));

// Write your solution here.
// Print the total volume of water trapped after raining.

```

## Sample test cases

**Test 1**

Input:

```
3 6
1 4 3 1 3 2
3 2 1 3 2 4
2 3 3 2 3 1
```

Expected output:

```
4
```
**Test 2**

Input:

```
5 5
3 3 3 3 3
3 2 2 2 3
3 2 1 2 3
3 2 2 2 3
3 3 3 3 3
```

Expected output:

```
10
```

