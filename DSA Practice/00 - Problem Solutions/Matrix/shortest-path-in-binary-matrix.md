# Shortest Path in Binary Matrix

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: matrix · Category: Matrix

> Brute force to optimized: exploring every path via DFS and backtracking versus level-by-level BFS guaranteeing the shortest path is found first.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/shortest-path-in-binary-matrix  
Code editor: https://algorithmxlr8.io/solve-dsa/shortest-path-in-binary-matrix

## 1. Problem Statement

Given an n x n binary matrix **grid**, return the length of the shortest CLEAR path from the top-left cell to the bottom-right cell. A clear path consists only of cells valued 0, moving between any of the 8 adjacent cells (including diagonals) at each step, and its length is the total NUMBER OF VISITED CELLS (including both endpoints). Return -1 if no clear path exists.

![](../images/shortest-path-in-binary-matrix/1785016446108-998317934.png)

*BFS explores the grid level by level (ring by ring), guaranteeing the shortest path is found first*

| Aspect | Detail |
|---|---|
| Input | An n x n binary matrix grid (0 = clear, 1 = blocked) |
| Output | The length (cell count) of the shortest clear path from top-left to bottom-right, using 8-directional movement, or -1 if none exists |
| Goal | Find the SHORTEST such path efficiently, not just any path |
| Constraints | n == grid.length == grid[i].length; 1 <= n <= 100; grid[i][j] is 0 or 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the SHORTEST path in an unweighted grid (every move costs the same) | Breadth-first search (BFS), which explores level by level and guarantees the shortest path is found first |
| Movement in 8 directions (including diagonals), not just 4 | Simply expand the direction list to all 8 neighbor offsets; the BFS structure itself is unchanged |
| Cells must not be revisited, to avoid infinite loops or wasted work | Track visited cells, marking them the moment they're added to the queue (not when they're processed) |

---

## 3. Understand the Problem

Given a binary grid, find the length of the shortest path (in terms of number of cells visited) from the top-left corner to the bottom-right corner, moving through only 0-valued cells, using 8-directional adjacency.

> **Analogy: Ripples Spreading Outward From a Dropped Stone**
> 
> Like dropping a stone into a pond at the top-left corner and watching ripples spread outward in expanding rings, one ring per unit of time; the very first ripple to reach the bottom-right corner traveled there by the shortest possible route, since ripples spread uniformly in all directions at the same speed.

![](../images/shortest-path-in-binary-matrix/1785016448380-613935155.png)

*The destination is guaranteed to be found via the shortest path the very first time it's reached*

---

## 4. Understand with Examples

### Example: grid = [[0,0,0],[1,1,0],[1,1,0]]

| Step | Result | Why |
|---|---|---|
| Path: (0,0) -> (0,1) -> (0,2) -> (2,2), moving diagonally where helpful | Path length: 4 cells | This is the shortest possible clear path from corner to corner |
| Answer | 4 | No shorter clear path exists between the two corners |

### Example: grid = [[1,0,0],[1,1,0],[1,1,0]]

| Step | Result | Why |
|---|---|---|
| The starting cell (0,0) itself is blocked (value 1) | No path can even begin | A clear path must start on a 0-valued cell, which this grid does not have at the top-left |
| Answer | -1 | No clear path exists at all, since the starting cell is blocked |

---

## 5. How Should We Think?

Before exploring every possible path via depth-first search and comparing their lengths, notice that BFS naturally explores the grid in order of distance from the start, guaranteeing the shortest path is found the first time the destination is reached.

> 💡 **Building the Intuition**
> 
> Observation 1: In an unweighted grid where every move costs the same (1 step), breadth-first search explores all cells at distance 1 before any cell at distance 2, all cells at distance 2 before distance 3, and so on.  
>   
> Observation 2: This means the very FIRST time BFS reaches the destination cell, it must be via the shortest possible path, since every cell explored earlier is strictly closer to the start.  
>   
> Observation 3: Marking a cell as visited the MOMENT it's added to the queue (not when it's later processed) is essential, since otherwise the same cell could be added to the queue multiple times from different directions before being marked, wasting work.  
>   
> Observation 4: Processing the queue one full "level" (all cells at the current distance) at a time, rather than one cell at a time, makes it easy to track the current distance and increment it exactly once per level.  
>   
> Recognizing that BFS's level-by-level exploration order directly corresponds to increasing path length is the fundamental reason BFS (not DFS) is the correct tool whenever a SHORTEST path in an unweighted graph or grid is needed.

This is the classic BFS shortest-path pattern, applied to a grid with 8-directional adjacency instead of the more common 4-directional case.

---

## 6. Brute Force Solution

Explore every possible path via depth-first search with backtracking, tracking the shortest path length found across all of them.

### Step by step algorithm

- Starting from the top-left cell, recursively explore all 8 directions, marking cells visited for the duration of the current path attempt.
- Whenever the destination is reached, compare the current path's length against the best found so far, then backtrack to explore other paths.

**python**

```python
def shortest_path_binary_matrix(grid):
    n = len(grid)
    if grid[0][0] != 0 or grid[n - 1][n - 1] != 0:
        return -1
    dirs = [(-1,-1),(-1,0),(-1,1),(0,-1),(0,1),(1,-1),(1,0),(1,1)]
    best = [float('inf')]

    def dfs(i, j, visited, length):
        if i == n - 1 and j == n - 1:
            best[0] = min(best[0], length)                                  # explore every possible path, tracking the shortest found
            return
        for di, dj in dirs:
            ni, nj = i + di, j + dj
            if 0 <= ni < n and 0 <= nj < n and grid[ni][nj] == 0 and (ni, nj) not in visited:
                visited.add((ni, nj))
                dfs(ni, nj, visited, length + 1)
                visited.remove((ni, nj))                                    # backtrack: this cell is free again for other path attempts

    dfs(0, 0, {(0, 0)}, 1)
    return best[0] if best[0] != float('inf') else -1


if __name__ == "__main__":
    grid = [[0, 0, 0], [1, 1, 0], [1, 1, 0]]
    print(shortest_path_binary_matrix(grid))
```

**java**

```java
import java.util.*;

public class Main {
    int best;

    int shortestPathBinaryMatrix(int[][] grid) {
        int n = grid.length;
        if (grid[0][0] != 0 || grid[n - 1][n - 1] != 0) return -1;
        best = Integer.MAX_VALUE;
        boolean[][] visited = new boolean[n][n];
        visited[0][0] = true;
        dfs(grid, 0, 0, visited, 1);
        return best == Integer.MAX_VALUE ? -1 : best;
    }

    void dfs(int[][] grid, int i, int j, boolean[][] visited, int length) {
        int n = grid.length;
        if (i == n - 1 && j == n - 1) {
            best = Math.min(best, length);                                        // explore every possible path, tracking the shortest found
            return;
        }
        int[][] dirs = {{-1,-1},{-1,0},{-1,1},{0,-1},{0,1},{1,-1},{1,0},{1,1}};
        for (int[] d : dirs) {
            int ni = i + d[0], nj = j + d[1];
            if (ni >= 0 && ni < n && nj >= 0 && nj < n && grid[ni][nj] == 0 && !visited[ni][nj]) {
                visited[ni][nj] = true;
                dfs(grid, ni, nj, visited, length + 1);
                visited[ni][nj] = false;                                             // backtrack: this cell is free again for other path attempts
            }
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] grid = {{0, 0, 0}, {1, 1, 0}, {1, 1, 0}};
        System.out.println(solution.shortestPathBinaryMatrix(grid));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int best;

void dfs(vector<vector<int>>& grid, int i, int j, vector<vector<bool>>& visited, int length) {
    int n = (int)grid.size();
    if (i == n - 1 && j == n - 1) {
        best = min(best, length);                                                // explore every possible path, tracking the shortest found
        return;
    }
    int dirs[8][2] = {{-1,-1},{-1,0},{-1,1},{0,-1},{0,1},{1,-1},{1,0},{1,1}};
    for (auto& d : dirs) {
        int ni = i + d[0], nj = j + d[1];
        if (ni >= 0 && ni < n && nj >= 0 && nj < n && grid[ni][nj] == 0 && !visited[ni][nj]) {
            visited[ni][nj] = true;
            dfs(grid, ni, nj, visited, length + 1);
            visited[ni][nj] = false;                                                 // backtrack: this cell is free again for other path attempts
        }
    }
}

int shortestPathBinaryMatrix(vector<vector<int>>& grid) {
    int n = (int)grid.size();
    if (grid[0][0] != 0 || grid[n - 1][n - 1] != 0) return -1;
    best = INT_MAX;
    vector<vector<bool>> visited(n, vector<bool>(n, false));
    visited[0][0] = true;
    dfs(grid, 0, 0, visited, 1);
    return best == INT_MAX ? -1 : best;
}

int main() {
    vector<vector<int>> grid = {{0, 0, 0}, {1, 1, 0}, {1, 1, 0}};
    cout << shortestPathBinaryMatrix(grid) << endl;
    return 0;
}
```

### Why the code is written this way

- Every possible path is explored via DFS, since this brute force does not yet exploit BFS's "explore closest cells first" property.
- best is updated only when the destination is actually reached, tracking the minimum path length found across every complete path explored.
- The visited marking is undone (backtracked) after each recursive call, allowing OTHER paths to reuse the same cell along a different route.

---

## 7. Analyze the Brute Force

Every possible path from start to destination is explored, so the correct shortest path length is always found eventually.

> **Time and Space Complexity**
> 
> **Time:** O(8^(n squared)) in the worst case, since every cell can branch into up to 8 directions, and paths can be as long as the entire grid.  
> **Space:** O(n squared) for the recursion stack and visited tracking in the worst case.

**Limitation:** exploring every possible path exhaustively (via DFS) ignores that a level-by-level BFS exploration guarantees the shortest path is found immediately upon first reaching the destination, without ever needing to compare multiple complete paths against each other.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force explores every possible path via DFS. Instead, use BFS starting from the top-left cell, processing the queue one full level at a time. Mark cells visited the instant they're enqueued (not when dequeued), to avoid duplicate work. The moment the destination cell is dequeued, its current level number is exactly the shortest path length, since BFS guarantees every cell at an earlier level was strictly closer to the start.

Check that both the start and destination cells are clear (0); if not, return -1 immediately. Initialize a queue with the start cell, marked visited, and a distance counter starting at 1. Repeatedly process one full level of the queue: for each cell, if it's the destination, return the current distance; otherwise, enqueue every valid, unvisited, clear neighbor (marking it visited immediately). Increment the distance after each full level. Return -1 if the queue empties without reaching the destination.

---

## 9. Optimized Solution

Use BFS, processing one full level at a time, returning the current distance the instant the destination is dequeued.

### Dry run for grid = [[0,0,0],[1,1,0],[1,1,0]]

| dist | Queue (cells at this level) | Action |
|---|---|---|
| 1 | [(0,0)] | Not the destination; discovers (0,1), its only clear, unvisited neighbor |
| 2 | [(0,1)] | Not the destination; discovers BOTH (0,2) (to its right) and (1,2) (diagonally down-right) |
| 3 | [(0,2), (1,2)] | Neither is the destination; (1,2) discovers (2,2) (directly below it) |
| 4 | [(2,2)] | (2,2) is the destination; dequeued at distance 4, which is returned |

> **Final answer**
> 
> The destination (2,2) is reached at distance 4, matching the expected answer.

**python**

```python
from collections import deque

def shortest_path_binary_matrix(grid):
    n = len(grid)
    if grid[0][0] != 0 or grid[n - 1][n - 1] != 0:
        return -1
    dirs = [(-1,-1),(-1,0),(-1,1),(0,-1),(0,1),(1,-1),(1,0),(1,1)]
    visited = [[False] * n for _ in range(n)]
    visited[0][0] = True
    queue = deque([(0, 0)])
    dist = 1
    while queue:
        for _ in range(len(queue)):                                        # process one full "ring" (BFS level) at a time
            i, j = queue.popleft()
            if i == n - 1 and j == n - 1:
                return dist                                                 # the FIRST time the destination is reached is via the shortest path
            for di, dj in dirs:
                ni, nj = i + di, j + dj
                if 0 <= ni < n and 0 <= nj < n and not visited[ni][nj] and grid[ni][nj] == 0:
                    visited[ni][nj] = True
                    queue.append((ni, nj))
        dist += 1
    return -1


if __name__ == "__main__":
    grid = [[0, 0, 0], [1, 1, 0], [1, 1, 0]]
    print(shortest_path_binary_matrix(grid))
```

**java**

```java
import java.util.*;

public class Main {
    int shortestPathBinaryMatrix(int[][] grid) {
        int n = grid.length;
        if (grid[0][0] != 0 || grid[n - 1][n - 1] != 0) return -1;
        int[][] dirs = {{-1,-1},{-1,0},{-1,1},{0,-1},{0,1},{1,-1},{1,0},{1,1}};
        boolean[][] visited = new boolean[n][n];
        visited[0][0] = true;
        Queue<int[]> queue = new LinkedList<>();
        queue.offer(new int[]{0, 0});
        int dist = 1;
        while (!queue.isEmpty()) {
            int size = queue.size();
            for (int k = 0; k < size; k++) {                                       // process one full "ring" (BFS level) at a time
                int[] cur = queue.poll();
                int i = cur[0], j = cur[1];
                if (i == n - 1 && j == n - 1) return dist;                           // the FIRST time the destination is reached is via the shortest path
                for (int[] d : dirs) {
                    int ni = i + d[0], nj = j + d[1];
                    if (ni >= 0 && ni < n && nj >= 0 && nj < n && !visited[ni][nj] && grid[ni][nj] == 0) {
                        visited[ni][nj] = true;
                        queue.offer(new int[]{ni, nj});
                    }
                }
            }
            dist++;
        }
        return -1;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] grid = {{0, 0, 0}, {1, 1, 0}, {1, 1, 0}};
        System.out.println(solution.shortestPathBinaryMatrix(grid));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int shortestPathBinaryMatrix(vector<vector<int>>& grid) {
    int n = (int)grid.size();
    if (grid[0][0] != 0 || grid[n - 1][n - 1] != 0) return -1;
    int dirs[8][2] = {{-1,-1},{-1,0},{-1,1},{0,-1},{0,1},{1,-1},{1,0},{1,1}};
    vector<vector<bool>> visited(n, vector<bool>(n, false));
    visited[0][0] = true;
    queue<pair<int,int>> q;
    q.push({0, 0});
    int dist = 1;
    while (!q.empty()) {
        int size = (int)q.size();
        for (int k = 0; k < size; k++) {                                          // process one full "ring" (BFS level) at a time
            auto [i, j] = q.front(); q.pop();
            if (i == n - 1 && j == n - 1) return dist;                             // the FIRST time the destination is reached is via the shortest path
            for (auto& d : dirs) {
                int ni = i + d[0], nj = j + d[1];
                if (ni >= 0 && ni < n && nj >= 0 && nj < n && !visited[ni][nj] && grid[ni][nj] == 0) {
                    visited[ni][nj] = true;
                    q.push({ni, nj});
                }
            }
        }
        dist++;
    }
    return -1;
}

int main() {
    vector<vector<int>> grid = {{0, 0, 0}, {1, 1, 0}, {1, 1, 0}};
    cout << shortestPathBinaryMatrix(grid) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since every cell is enqueued and processed at most once.  
> **Space:** O(n squared) for the visited grid and the BFS queue.

### Why This Works

BFS explores cells in strictly non-decreasing order of their true shortest distance from the start, since it fully processes all cells at distance d before moving on to any cell at distance d+1. This guarantees that the very first time the destination cell is dequeued, the current distance value is exactly its shortest possible distance from the start, with no need to explore any further or compare against other paths.

| Case | What happens |
|---|---|
| Destination cell is dequeued | The current distance is exactly the shortest path length; return it immediately |
| A clear, unvisited neighbor is found | Mark it visited immediately and enqueue it for the next level |
| The queue empties without ever reaching the destination | No clear path exists; return -1 |

### Code walkthrough

- Marking visited[ni][nj] = true happens at the moment of enqueueing, not when the cell is later dequeued, preventing the same cell from being added to the queue multiple times.
- The inner for loop processes exactly size = queue.size() cells (captured before the loop begins), correctly isolating one full BFS level even as new cells are being added to the same queue.
- dist starts at 1 (since the starting cell itself counts as the first cell of the path) and increments exactly once per fully-processed level.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (DFS exploring every path) | O(8^(n squared)) | O(n squared) | Exhaustively explores every possible path, comparing lengths at the end |
| Optimized (level-by-level BFS) | O(n squared) | O(n squared) | Guarantees the shortest path is found the first time the destination is reached |

---

## 11. Key Takeaways

Whenever the shortest path in an UNWEIGHTED graph or grid is needed, BFS is the correct tool, since its level-by-level exploration order directly guarantees the first arrival at any node is via the shortest path.

### Common mistakes

- Using DFS instead of BFS for a shortest-path problem, which explores all possible paths (correct, but far slower) instead of directly guaranteeing the shortest one is found first.
- Marking a cell as visited when it's DEQUEUED instead of when it's ENQUEUED, which can cause the same cell to be added to the queue multiple times from different directions before being marked.
- Forgetting to check that BOTH the start and destination cells are clear (0) before beginning the search, missing an immediate -1 case.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| grid has only 1 cell, and it's clear (0) | The path length is 1, since the start and destination are the same single cell |
| The starting or destination cell is blocked (1) | The answer is immediately -1, with no search needed |
| No clear path exists between the corners at all | BFS exhausts every reachable cell without finding the destination, correctly returning -1 |

### Interview tips

- Explicitly state why BFS (not DFS) is the correct choice for shortest-path problems in unweighted grids, since this justification (rather than just producing correct code) is what interviewers are specifically listening for.

> **If The Interviewer Says This, Think This**
> 
> "Shortest path in an unweighted grid/graph" points immediately toward BFS, exploring level by level and returning the moment the destination is first reached.

### Interview Follow-up Questions

- How would you also report the actual path, not just its length? Track a parent/predecessor pointer for each cell as it's enqueued, then walk backward from the destination once found.
- How would this change if diagonal moves cost more than orthogonal moves (a weighted grid)? BFS would no longer directly guarantee shortest paths; Dijkstra's algorithm (using a priority queue) would be needed instead.
- How would you solve this bidirectionally (searching from both the start and destination simultaneously) to potentially speed things up? Run two simultaneous BFS searches, one from each end, stopping when their explored regions meet, which can reduce the effective search space significantly for large grids.

### Pattern Connections

- The canonical BFS shortest-path-in-a-grid pattern, here using 8-directional adjacency instead of the more common 4-directional case seen in many other grid traversal problems.

> **Complexity Summary**
> 
> Brute force: O(8^(n squared)) time, O(n squared) space.  
> Optimized (level-by-level BFS): O(n squared) time, O(n squared) space.

---

## 12. Final Summary

- **Pattern:** Breadth-first search (BFS), processing one full level at a time, with 8-directional adjacency
- **Core Idea:** BFS explores cells in strictly increasing order of true distance from the start, so the destination's first discovery is always via the shortest path
- **Time:** O(n squared)
- **Space:** O(n squared)
- **Most Important Observation:** BFS (not DFS) guarantees the shortest path in any unweighted grid or graph, due to its strict level-by-level exploration order
- **Interview Difficulty:** Medium
- **One-line memory trick:** BFS level by level, mark visited on enqueue, return the level number when the destination is dequeued

---

# Practice in the code editor

## Problem

Given an n x n binary matrix grid, return the length of the shortest clear path in the matrix. If there is no clear path, return -1.

A clear path in a binary matrix is a path from the top-left cell (i.e., (0, 0)) to the bottom-right cell (i.e., (n - 1, n - 1)) such that:
- All the visited cells of the path are 0.
- All the adjacent cells of the path are 8-directionally connected (i.e., they are different and they share an edge or a corner).

The length of a clear path is the number of visited cells of this path.

Both the start cell and the end cell are counted. If grid[0][0] or grid[n - 1][n - 1] is 1 there is no clear path and the answer is -1. When n = 1 and the only cell is 0, the path consists of that single cell and its length is 1.

Input format: The first line contains an integer n. Each of the next n lines contains n values (0 or 1) separated by single spaces, one row of the grid.

Output format: Print a single integer, the length of the shortest clear path, or -1 if no clear path exists.

## Examples

**Example 1**

```
Input:  grid = [[0,1],[1,0]]
Output: 2
```

The path goes diagonally from (0,0) to (1,1). It visits 2 cells, so its length is 2.
**Example 2**

```
Input:  grid = [[0,0,0],[1,1,0],[1,1,0]]
Output: 4
```

One shortest clear path is (0,0) -> (0,1) -> (1,2) -> (2,2), which visits 4 cells.
**Example 3**

```
Input:  grid = [[1,0,0],[1,1,0],[1,1,0]]
Output: -1
```

The top-left cell is 1, so no clear path can start there.

## Constraints

- `n == grid.length`
- `n == grid[i].length`
- `1 <= n <= 100`
- `grid[i][j] is 0 or 1`

## Hints

<details><summary>Hint 1</summary>

This is a shortest-path problem in an unweighted grid, which points directly toward breadth-first search (BFS), not DFS.

</details>

<details><summary>Hint 2</summary>

Explore all 8 directions (including diagonals) from each cell, marking a cell visited the moment it's enqueued, not when it's later processed.

</details>

<details><summary>Hint 3</summary>

Process the queue one full level at a time; the first time the destination cell is dequeued, the current level number is exactly the shortest path length.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<vector<int>> grid(n, vector<int>(n));
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++)
            cin >> grid[i][j];

    // Write your solution here.
    // Print the length of the shortest clear (all-0) path from
    // top-left to bottom-right, using 8-directional adjacency,
    // or -1 if no such path exists.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[][] grid = new int[n][n];
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                grid[i][j] = sc.nextInt();

        // Write your solution here.
        // Print the length of the shortest clear (all-0) path from
        // top-left to bottom-right, using 8-directional adjacency,
        // or -1 if no such path exists.
    }
}

```

**python**

```python
def main():
    n = int(input())
    grid = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the length of the shortest clear (all-0) path from
    # top-left to bottom-right, using 8-directional adjacency,
    # or -1 if no such path exists.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const grid = [];
for (let i = 0; i < n; i++) grid.push(data[i + 1].split(' ').map(Number));

// Write your solution here.
// Print the length of the shortest clear (all-0) path from
// top-left to bottom-right, using 8-directional adjacency,
// or -1 if no such path exists.

```

## Sample test cases

**Test 1**

Input:

```
2
0 1
1 0
```

Expected output:

```
2
```
**Test 2**

Input:

```
3
0 0 0
1 1 0
1 1 0
```

Expected output:

```
4
```
**Test 3**

Input:

```
3
1 0 0
1 1 0
1 1 0
```

Expected output:

```
-1
```

