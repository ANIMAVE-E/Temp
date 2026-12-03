# Swim in Rising Water

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: graph, dijkstra, matrix · Category: Graphs

> Brute force to optimized: binary search with reachability checks versus a Dijkstra-like priority search tracking a running maximum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/swim-in-rising-water  
Code editor: https://algorithmxlr8.io/solve-dsa/swim-in-rising-water

## 1. Problem Statement

**Problem Summary:** Given an n by n grid where grid[i][j] is the elevation at that cell, and water level rises by 1 unit every time step (a cell becomes passable once the water level is at least its elevation), return the minimum time until it is possible to swim from the top-left to the bottom-right corner.

![](../images/swim-in-rising-water/1785436001252-384579726.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | grid of elevations |
| Output | Minimum time (water level) at which top-left connects to bottom-right |
| Key Insight | The "cost" of a path is the MAXIMUM elevation along it, not a sum; this is a minimax path problem, solvable with a Dijkstra-like priority search |
| Constraints | Up to 50 by 50 grid |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimize the MAXIMUM value along a path" (not a sum) | A minimax path problem, solvable via a Dijkstra-like greedy priority search (always expanding the lowest-elevation reachable cell next), or via binary search combined with BFS/DFS reachability checks |

---

## 3. Understand the Problem

Unlike standard shortest-path problems that MINIMIZE A SUM of edge weights, this problem minimizes the MAXIMUM elevation encountered along any path from start to destination. The answer is the smallest possible value of "the highest elevation you must pass through" across all possible paths, since you only need the water level to reach that highest point, not every point along the way individually.

> **Analogy: Finding a Hiking Route That Minimizes the Highest Peak You Must Cross**
> 
> Picture planning a hiking route between two points across varied terrain, where the difficulty of a route is determined by its SINGLE HIGHEST peak, not the sum of all elevations along the way. The best route minimizes that one highest peak, even if it means a longer overall path.

![](../images/swim-in-rising-water/1785436003379-461747547.png)

*The path cost is the MAXIMUM elevation along it, not a sum, a minimax path problem*

---

## 4. Understand with Examples

### Example: grid = [[0,2],[1,3]]

Result: 3 (at time 3, all cells are passable, and a path exists; waiting less would leave some required cell impassable).

### Example: grid = [[0,1,2,3,4],[24,23,22,21,5],[12,13,14,15,16],[11,17,18,19,20],[10,9,8,7,6]]

Result: 16.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A path's "cost" is the MAXIMUM elevation of any cell along it, not the sum of elevations, since water level only needs to reach that single highest point for the whole path to become passable.  
>   
> Observation 2: This is analogous to Dijkstra's shortest path algorithm, but instead of summing edge weights, the "distance" to a cell is defined as the maximum elevation seen so far along the best path reaching it.  
>   
> Observation 3: Using a priority structure (always expanding the currently lowest "maximum elevation so far" reachable cell next) correctly and greedily finds the true minimum possible "highest point" needed to reach every cell, analogous to Dijkstra's greedy nearest-node selection.  
>   
> Observation 4: The moment the bottom-right cell is popped from this priority structure, the accumulated maximum elevation along that path is the answer, guaranteed minimal by the same greedy argument that makes Dijkstra's algorithm correct.

This leads to a Dijkstra-like priority search, tracking the maximum elevation seen so far along each path instead of a summed distance.

---

## 6. Brute Force Solution

Binary search on the candidate answer time T; for each T, check via BFS/DFS whether top-left can reach bottom-right using only cells with elevation at most T.

**python**

```python
def swim_in_water_binary_search(grid):
    n = len(grid)
    def can_reach(t):
        if grid[0][0] > t:
            return False
        visited = [[False] * n for _ in range(n)]
        stack = [(0, 0)]
        visited[0][0] = True
        while stack:
            r, c = stack.pop()
            if r == n - 1 and c == n - 1:
                return True
            for dr, dc in [(1,0),(-1,0),(0,1),(0,-1)]:
                nr, nc = r + dr, c + dc
                if 0 <= nr < n and 0 <= nc < n and not visited[nr][nc] and grid[nr][nc] <= t:
                    visited[nr][nc] = True
                    stack.append((nr, nc))
        return False
    lo, hi = 0, n * n - 1
    while lo < hi:                                          # binary search on the answer T
        mid = (lo + hi) // 2
        if can_reach(mid):
            hi = mid
        else:
            lo = mid + 1
    return lo
```

**java**

```java
// Conceptually: binary search on the candidate answer time T, checking
// via BFS/DFS reachability using only cells with elevation at most T for
// each candidate. Correct, and reasonably efficient (O(n^2 log(n^2))),
// but the Dijkstra-like priority search finds the answer directly in a
// single pass without needing repeated reachability checks.
```

### Why the code is written this way

- Binary searching the answer and checking reachability per candidate directly implements a "guess and verify" strategy.
- This requires a fresh reachability check (BFS/DFS) for every candidate T tried during the binary search; a single Dijkstra-like priority search finds the exact answer directly in one pass.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared times log(n squared)), a reachability check per binary search step.  
> **Space:** O(n squared) per check.

**Limitation:** a single Dijkstra-like priority search finds the exact minimal "highest point" needed directly, without repeated reachability checks across a binary search.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Use a priority structure (conceptually a min-heap) seeded with the starting cell, keyed by its own elevation. Repeatedly extract the cell with the SMALLEST key; track a running "answer" as the maximum key extracted so far. If the extracted cell is the destination, return the running answer immediately. Otherwise, for each unvisited neighbor, mark it visited and insert it into the priority structure, keyed by ITS OWN elevation (not accumulated with the path so far, since only the SINGLE highest point along the path matters, not a sum).

Use a Dijkstra-like priority search, tracking the maximum elevation seen so far, expanding the lowest-elevation reachable cell each step.

---

## 9. Optimized Solution

### Dry run for grid = [[0,2],[1,3]]

| Step | Extracted cell (elevation) | Running answer (max so far) |
|---|---|---|
| 1 | (0,0), elevation 0 | 0 |
| 2 | (1,0), elevation 1 (lower than (0,1)=2) | 1 |
| 3 | (0,1), elevation 2 | 2 |
| 4 | (1,1), elevation 3, DESTINATION | answer=3 |

**python**

```python
import heapq

def swim_in_water(grid):
    n = len(grid)
    visited = [[False] * n for _ in range(n)]
    heap = [(grid[0][0], 0, 0)]
    visited[0][0] = True
    ans = 0
    while heap:
        t, r, c = heapq.heappop(heap)                        # smallest elevation reachable next
        ans = max(ans, t)                                       # track the max seen so far
        if r == n - 1 and c == n - 1:
            return ans
        for dr, dc in [(1,0),(-1,0),(0,1),(0,-1)]:
            nr, nc = r + dr, c + dc
            if 0 <= nr < n and 0 <= nc < n and not visited[nr][nc]:
                visited[nr][nc] = True
                heapq.heappush(heap, (grid[nr][nc], nr, nc))       # keyed by its OWN elevation
    return ans
```

**java**

```java
import java.util.*;

public class Main {
    static int swimInWater(int[][] grid) {
        int n = grid.length;
        boolean[][] visited = new boolean[n][n];
        PriorityQueue<int[]> pq = new PriorityQueue<>((a, b) -> a[0] - b[0]);
        pq.add(new int[]{grid[0][0], 0, 0});
        visited[0][0] = true;
        int ans = 0;
        int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
        while (!pq.isEmpty()) {
            int[] cur = pq.poll();                                    // smallest elevation reachable next
            ans = Math.max(ans, cur[0]);                                // track the max seen so far
            if (cur[1] == n - 1 && cur[2] == n - 1) return ans;
            for (int[] d : dirs) {
                int nr = cur[1] + d[0], nc = cur[2] + d[1];
                if (nr >= 0 && nr < n && nc >= 0 && nc < n && !visited[nr][nc]) {
                    visited[nr][nc] = true;
                    pq.add(new int[]{grid[nr][nc], nr, nc});                  // keyed by its OWN elevation
                }
            }
        }
        return ans;
    }
}
```

**cpp**

```cpp
int swimInWater(vector<vector<int>>& grid) {
    int n = grid.size();
    vector<vector<bool>> visited(n, vector<bool>(n, false));
    priority_queue<tuple<int,int,int>, vector<tuple<int,int,int>>, greater<>> pq;
    pq.push({grid[0][0], 0, 0});
    visited[0][0] = true;
    int ans = 0;
    vector<pair<int,int>> dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!pq.empty()) {
        auto [t, r, c] = pq.top(); pq.pop();                             // smallest elevation reachable next
        ans = max(ans, t);                                                 // track the max seen so far
        if (r == n - 1 && c == n - 1) return ans;
        for (auto& [dr, dc] : dirs) {
            int nr = r + dr, nc = c + dc;
            if (nr >= 0 && nr < n && nc >= 0 && nc < n && !visited[nr][nc]) {
                visited[nr][nc] = true;
                pq.push({grid[nr][nc], nr, nc});                                // keyed by its OWN elevation
            }
        }
    }
    return ans;
}
```

### Why This Works

Always expanding the currently lowest-elevation reachable cell next (a Dijkstra-like greedy strategy) guarantees that once a cell is extracted, the running "answer" tracked so far is already the TRUE minimal maximum elevation needed to reach it, since any alternative path would have to pass through some cell with elevation at least as high before reaching it; tracking each candidate cell by its OWN elevation (not a summed cost) correctly reflects that only the single highest point along a path matters, and the moment the destination is extracted, the running answer is exactly the correct minimal answer.

> **Time and Space Complexity**
> 
> **Time:** O(n squared log n), using a priority queue (heap).  
> **Space:** O(n squared) for the visited array and heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Binary search on the answer plus reachability checks | O(n^2 log(n^2)) | O(n^2) per check | Correct and reasonably efficient. |
| Dijkstra-like priority search | O(n^2 log n) | O(n^2) | The expected, direct single-pass solution. |

---

## 11. Key Takeaways

Swim in Rising Water is a classic minimax path problem, a variant of Dijkstra's algorithm where the "cost" tracked is a running maximum rather than a running sum.

### Common Mistakes

- Accumulating elevations as a SUM (like standard Dijkstra) instead of tracking the running MAXIMUM, which would solve a completely different problem.
- Forgetting to mark cells visited immediately upon insertion into the priority structure, potentially processing the same cell multiple times.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single cell grid | The answer is simply that cell's own elevation. |
| grid[0][0] itself has a high elevation | The answer is at least that starting elevation, since water must reach that level just to begin. |

### Interview Tips

Explicitly stating "this is minimax, not min-sum, so track a running maximum instead of accumulating a total" is the single most important distinction to communicate for this problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimize the highest single value encountered along a path"**, think: a Dijkstra-like priority search tracking a running maximum instead of a running sum.

### Interview Follow-up Questions

- How would you solve this using Union-Find instead, adding cells in increasing order of elevation and checking when top-left and bottom-right first connect?

### Pattern Connections

- Path With Minimum Effort, another classic minimax path problem with nearly identical structure.

> **Complexity Summary**
> 
> Binary search plus reachability checks costs O(n^2 log(n^2)); the Dijkstra-like priority search costs O(n^2 log n), a slightly more direct single-pass solution.

---

## 12. Final Summary

- **Pattern:** minimax path search, a Dijkstra variant tracking a running maximum instead of a running sum.
- **Core Idea:** always expand the lowest-elevation reachable cell next; the running maximum extracted so far is the answer once the destination is reached.
- **Time:** O(n^2 log(n^2)) for the binary search approach, O(n^2 log n) for the priority search.
- **Space:** O(n^2) for both.
- **Most Important Observation:** track a running MAXIMUM, not a summed cost, since only the single highest point along a path matters.
- **Interview Difficulty:** a hard, classic minimax-path graph problem.
- **One line memory trick:** Dijkstra, but track the max, not the sum.

---

# Practice in the code editor

## Problem

You are given an n x n integer matrix grid where each value grid[i][j] represents the elevation at that point (i, j).

It starts raining, and water gradually rises over time. At time t, the water level is t, meaning any cell with elevation less than or equal to t is submerged or reachable.

You can swim from a square to another 4-directionally adjacent square if and only if the elevation of both squares individually are at most t. You can swim infinite distances in zero time. Of course, you must stay within the boundaries of the grid during your swim.

Return the minimum time until you can reach the bottom right square (n - 1, n - 1) if you start at the top left square (0, 0). Equivalently, find a path from (0, 0) to (n - 1, n - 1) whose highest elevation is as small as possible and return that highest elevation. For n = 1 the answer is grid[0][0].

Input format: The first line contains the integer n. Each of the next n lines contains n integers separated by spaces, one row of grid.

Output format: Print a single integer, the minimum time needed.

## Examples

**Example 1**

```
Input:  grid = [[0,2],[1,3]]
Output: 3
```

At time 0, you are in grid location (0, 0). You cannot go anywhere else because 4-directionally adjacent neighbors have a higher elevation than t = 0. You cannot reach point (1, 1) until time 3. When the depth of water is 3, we can swim anywhere inside the grid.
**Example 2**

```
Input:  grid = [[0,1,2,3,4],[24,23,22,21,5],[12,13,14,15,16],[11,17,18,19,20],[10,9,8,7,6]]
Output: 16
```

The best route goes along the top row 0, 1, 2, 3, 4, down to 5 and 16, left along the third row 15, 14, 13, 12, down to 11 and 10, and right along the bottom row 9, 8, 7, 6. Its highest cell is 16, and every route to the corner must cross a cell of height at least 16, so the answer is 16.

## Constraints

- `n == grid.length`
- `n == grid[i].length`
- `1 <= n <= 50`
- `0 <= grid[i][j] < n^2`
- `Each value grid[i][j] is unique`

## Hints

<details><summary>Hint 1</summary>

This is minimax: minimize the highest single elevation along a path, not a sum.

</details>

<details><summary>Hint 2</summary>

Use a Dijkstra-like priority search, always expanding the lowest-elevation reachable cell.

</details>

<details><summary>Hint 3</summary>

Track a running maximum; the answer is that maximum when the destination is reached.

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
2
0 2
1 3
```

Expected output:

```
3
```

