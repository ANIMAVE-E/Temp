# Pacific Atlantic Water Flow

Difficulty: **Beginner** · Level 2 · 9 min read · Tags: graph, dfs, bfs, matrix · Category: Graphs

> Brute force to optimized: downhill search from every individual cell versus two reversed multi-source searches from the ocean borders.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/pacific-atlantic-water-flow  
Code editor: https://algorithmxlr8.io/solve-dsa/pacific-atlantic-water-flow

## 1. Problem Statement

**Problem Summary:** Given an m by n heights grid representing an island (the Pacific Ocean touches the top and left edges, the Atlantic touches the bottom and right edges), water flows from a cell to an adjacent cell with height less than or equal to its own. Return the list of cells from which water can reach BOTH oceans.

![](../images/pacific-atlantic-water-flow/1785435432078-782262187.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | heights grid |
| Output | Cells that can flow to both the Pacific and Atlantic |
| Key Insight | Reverse the problem: search UPHILL from each ocean's border cells; a cell can reach an ocean exactly when that ocean's reversed search reaches it |
| Constraints | Up to 200 by 200 grid |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Can water starting at a cell reach a border, flowing only downhill (or equal)?" | Reversing the search direction (searching UPHILL from the border, instead of downhill from every interior cell) turns this into a manageable multi-source BFS/DFS problem |

---

## 3. Understand the Problem

Instead of checking, for EVERY cell, whether water flowing downhill from it eventually reaches each ocean (an expensive check repeated per cell), REVERSE the direction: start a multi-source search from ALL of the Pacific's border cells simultaneously, spreading to any neighbor with height GREATER THAN OR EQUAL TO the current cell (since water flowing the OPPOSITE, forward direction from that neighbor down to the current cell would be valid). This directly identifies every cell that CAN reach the Pacific. Repeat separately for the Atlantic's border. Cells reached by BOTH searches are the answer.

> **Analogy: Tracing Which Mountain Slopes Could Drain Into a Lake, by Working Backward From the Lake**
> 
> Picture determining which points on a mountain range could have rainwater drain down into a specific lake, by working BACKWARD from the lake's edge, uphill, to every point that could possibly feed into it, rather than simulating water flowing down from every single point on the mountain individually.

![](../images/pacific-atlantic-water-flow/1785435434209-97960785.png)

*Reverse the flow direction: search uphill from each ocean's border; a cell reaches an ocean if the reversed search reaches it*

---

## 4. Understand with Examples

### Example: heights = [[1,2,2,3,5],[3,2,3,4,4],[2,4,5,3,1],[6,7,1,4,5],[5,1,1,2,4]]

Result: [[0,4],[1,3],[1,4],[2,2],[3,0],[3,1],[4,0]].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Checking, from EVERY individual cell, whether downhill water flow reaches each ocean border would require a separate search per cell, an expensive repeated computation.  
>   
> Observation 2: REVERSING the direction, a multi-source BFS/DFS starting simultaneously from ALL of one ocean's border cells, spreading to neighbors with height GREATER THAN OR EQUAL TO the current cell, directly identifies every cell water could have flowed FROM to reach that ocean, in a single combined search.  
>   
> Observation 3: Running this reversed search once for the Pacific's border and once for the Atlantic's border produces two boolean grids, marking which cells can reach each ocean respectively.  
>   
> Observation 4: A cell reaching BOTH oceans is exactly a cell marked true in BOTH grids, found by a simple final combined scan.

This leads to two multi-source BFS/DFS searches (one per ocean, traveling uphill from the border), then intersecting the two result sets.

---

## 6. Brute Force Solution

For every individual cell, search downhill (to equal-or-lower neighbors) to check if a path to the Pacific border AND a path to the Atlantic border both exist.

**python**

```python
def pacific_atlantic_brute(heights):
    rows, cols = len(heights), len(heights[0])
    def can_reach(r, c, target_check, visited):
        if target_check(r, c):
            return True
        visited.add((r, c))
        for dr, dc in [(1,0),(-1,0),(0,1),(0,-1)]:
            nr, nc = r+dr, c+dc
            if (0<=nr<rows and 0<=nc<cols and (nr,nc) not in visited
                    and heights[nr][nc] <= heights[r][c]):                # only downhill
                if can_reach(nr, nc, target_check, visited):
                    return True
        return False
    result = []
    for r in range(rows):
        for c in range(cols):
            pac = can_reach(r, c, lambda rr, cc: rr==0 or cc==0, set())      # SEPARATE search per cell
            atl = can_reach(r, c, lambda rr, cc: rr==rows-1 or cc==cols-1, set())
            if pac and atl:
                result.append([r, c])
    return result
```

**java**

```java
// Conceptually: for every individual cell, run a SEPARATE downhill
// search checking if it reaches the Pacific border, and another separate
// downhill search checking the Atlantic border. Correct, but this
// repeats a full search from EVERY cell, costing far more work than
// needed compared to two combined reversed searches from the borders.
```

### Why the code is written this way

- Searching downhill from every cell directly checks the definition of "water can flow from here to the ocean".
- This repeats a full search from EVERY cell, costing O((rows times cols) squared) in the worst case; reversing the direction lets ONE combined search per ocean cover all cells at once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O((rows times cols) squared) worst case, a search per cell.  
> **Space:** O(rows times cols) per search.

**Limitation:** reversing the search direction lets ONE combined multi-source search per ocean (not per cell) determine reachability for every cell simultaneously.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Create two boolean grids, pacific and atlantic, both initially all false. Seed a multi-source BFS (or DFS) starting from ALL of the Pacific's border cells (the entire top row and entire left column) simultaneously, spreading to any UNVISITED neighbor with height GREATER THAN OR EQUAL TO the current cell (the reverse of the downhill flow condition), marking each reached cell true in the pacific grid. Repeat separately, starting from ALL of the Atlantic's border cells (bottom row and right column), marking reached cells true in the atlantic grid. Finally, scan the entire grid and collect every cell marked true in BOTH grids.

Use two multi-source BFS/DFS searches, one per ocean, traveling uphill from the border; the answer is the intersection of both reached sets.

---

## 9. Optimized Solution

### Dry run intuition (partial)

| Search | Seeded from | Spreads to |
|---|---|---|
| Pacific search | entire top row and left column | neighbors with height >= current cell |
| Atlantic search | entire bottom row and right column | neighbors with height >= current cell |
| Final answer | cells marked true in BOTH searches |  |

**python**

```python
from collections import deque

def pacific_atlantic(heights):
    rows, cols = len(heights), len(heights[0])
    def bfs(starts):
        visited = [[False] * cols for _ in range(rows)]
        queue = deque(starts)
        for r, c in starts:
            visited[r][c] = True
        while queue:
            r, c = queue.popleft()
            for dr, dc in [(1,0),(-1,0),(0,1),(0,-1)]:
                nr, nc = r+dr, c+dc
                if (0<=nr<rows and 0<=nc<cols and not visited[nr][nc]
                        and heights[nr][nc] >= heights[r][c]):          # UPHILL (reversed) spread
                    visited[nr][nc] = True
                    queue.append((nr, nc))
        return visited
    pacific_starts = [(r, 0) for r in range(rows)] + [(0, c) for c in range(cols)]
    atlantic_starts = [(r, cols-1) for r in range(rows)] + [(rows-1, c) for c in range(cols)]
    pacific = bfs(pacific_starts)
    atlantic = bfs(atlantic_starts)
    return [[r, c] for r in range(rows) for c in range(cols) if pacific[r][c] and atlantic[r][c]]
```

**java**

```java
// Conceptually identical to Python: run two multi-source BFS searches,
// one seeded from the Pacific's border cells and one from the
// Atlantic's, each spreading to neighbors with height >= the current
// cell (the reversed flow direction). Collect cells marked reached by
// BOTH searches as the final answer.
```

### Why This Works

Water flows from a HIGHER (or equal) cell to a LOWER (or equal) neighboring cell; reversing this, searching from the ocean's border UPHILL to neighbors with GREATER OR EQUAL height, correctly and exactly identifies every cell water COULD have originated from and flowed down to reach that specific ocean, since the reversed search retraces every valid forward flow path in the opposite direction; running this once per ocean (not once per cell) and intersecting the two resulting reachable sets directly finds every cell able to reach BOTH oceans, with no redundant per-cell searches.

> **Time and Space Complexity**
> 
> **Time:** O(rows times cols), each cell processed a constant number of times across both searches.  
> **Space:** O(rows times cols) for the two visited grids.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Downhill search from every individual cell | O((rows times cols)^2) worst case | O(rows times cols) per search | Correct, but far slower. |
| Two reversed multi-source searches (uphill from borders) | O(rows times cols) | O(rows times cols) | The expected, efficient solution. |

---

## 11. Key Takeaways

Pacific Atlantic Water Flow is a hallmark example of the "reverse the search direction" technique: searching from a small set of border cells outward is far cheaper than searching from every interior cell inward.

### Common Mistakes

- Searching downhill from every individual cell instead of reversing the direction, leading to unnecessary repeated work.
- Getting the reversed condition backward (should be height GREATER THAN OR EQUAL TO the current cell when spreading uphill, not less than or equal to).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single cell grid | That cell trivially touches both oceans (it is on every border simultaneously). |
| A completely flat grid (all heights equal) | Every cell can flow everywhere, so every cell reaches both oceans. |

### Interview Tips

Explicitly stating "reverse the search: start from the ocean borders and search uphill, instead of searching downhill from every cell" is the single most important insight for this problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can flow (only downhill) from a cell reach multiple fixed destinations"**, think: reverse the search, starting from each destination and searching uphill instead.

### Interview Follow-up Questions

- How would you extend this to three or more "oceans" (destinations), still using the same reversed multi-source search technique?

### Pattern Connections

- Rotting Oranges and 01 Matrix, other multi-source BFS problems, though without this problem's unique "reverse the direction" twist.

> **Complexity Summary**
> 
> The per-cell downhill search costs O((rows times cols) squared) worst case; the two reversed multi-source searches cost O(rows times cols) total, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** reversed multi-source BFS/DFS, searching uphill from each destination's border.
- **Core Idea:** a cell can reach an ocean exactly when that ocean's reversed uphill search reaches it; intersect both oceans' reachable sets.
- **Time:** O((rows times cols)^2) worst case for the brute force, O(rows times cols) for the reversed-search approach.
- **Space:** O(rows times cols) per search for the brute force, O(rows times cols) total for the reversed-search approach.
- **Most Important Observation:** reversing the search direction turns per-cell searches into just two combined searches total.
- **Interview Difficulty:** a well-known, moderately tricky medium-level graph problem.
- **One line memory trick:** search uphill from each ocean's border, intersect the results.

---

# Practice in the code editor

## Problem

There is an m x n rectangular island that borders both the Pacific Ocean and Atlantic Ocean. The Pacific Ocean touches the island's left and top edges, and the Atlantic Ocean touches the island's right and bottom edges.

The island is partitioned into a grid of square cells. You are given an m x n integer matrix heights where heights[r][c] represents the height above sea level of the cell at coordinate (r, c).

The island receives a lot of rain, and the rain water can flow to neighboring cells directly north, south, east, and west if the neighboring cell's height is less than or equal to the current cell's height. Water can flow from any cell adjacent to an ocean into the ocean. So every cell in the top row or left column drains into the Pacific directly, and every cell in the bottom row or right column drains into the Atlantic directly.

Return a 2D list of grid coordinates result where result[i] = [ri, ci] denotes that rain water can flow from cell (ri, ci) to both the Pacific and Atlantic oceans.

Input format: The first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n space-separated integers, one row of heights.

Output format: Print every cell that can reach both oceans on its own line as two integers "r c" (0-indexed row and column) separated by a space. Print the cells in row-major order: by increasing row, and by increasing column within the same row.

## Examples

**Example 1**

```
Input:  heights = [[1,2,2,3,5],[3,2,3,4,4],[2,4,5,3,1],[6,7,1,4,5],[5,1,1,2,4]]
Output: [[0,4],[1,3],[1,4],[2,2],[3,0],[3,1],[4,0]]
```

[0,4]: [0,4] -> Pacific Ocean, [0,4] -> Atlantic Ocean. [1,3]: [1,3] -> [0,3] -> Pacific Ocean, [1,3] -> [1,4] -> Atlantic Ocean. [1,4]: [1,4] -> [1,3] -> [0,3] -> Pacific Ocean, [1,4] -> Atlantic Ocean. [2,2]: [2,2] -> [1,2] -> [0,2] -> Pacific Ocean, [2,2] -> [2,3] -> [2,4] -> Atlantic Ocean. [3,0]: [3,0] -> Pacific Ocean, [3,0] -> [4,0] -> Atlantic Ocean. [3,1]: [3,1] -> [3,0] -> Pacific Ocean, [3,1] -> [4,1] -> Atlantic Ocean. [4,0]: [4,0] -> Pacific Ocean, [4,0] -> Atlantic Ocean. Note that there are other possible paths for these cells to flow to the Pacific and Atlantic oceans.
**Example 2**

```
Input:  heights = [[1]]
Output: [[0,0]]
```

The water can flow from the only cell to the Pacific and Atlantic oceans.

## Constraints

- `m == heights.length`
- `n == heights[r].length`
- `1 <= m, n <= 200`
- `0 <= heights[r][c] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Reverse the search: start from each ocean's border cells simultaneously.

</details>

<details><summary>Hint 2</summary>

Spread to neighbors with height GREATER THAN OR EQUAL TO the current cell (uphill).

</details>

<details><summary>Hint 3</summary>

A cell qualifies if reached by BOTH reversed searches.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 5
1 2 2 3 5
3 2 3 4 4
2 4 5 3 1
6 7 1 4 5
5 1 1 2 4
```

Expected output:

```
0 4
1 3
1 4
2 2
3 0
3 1
4 0
```

