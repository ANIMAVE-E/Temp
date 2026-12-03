# Shortest Bridge

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: Queue, BFS, DFS, Matrix · Category: Queues

> Find the minimum bridge length connecting two islands in a grid, using flood fill to identify one island and multi-source BFS to reach the other.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/shortest-bridge  
Code editor: https://algorithmxlr8.io/solve-dsa/shortest-bridge

## 1. Problem Statement

Given an n x n binary grid containing exactly two islands (maximal 4-directionally connected groups of 1s), find the minimum number of 0s that must be flipped to 1 to connect the two islands into one. Equivalently, return the minimum length of a bridge of 0-cells connecting them.

![](../images/shortest-bridge/1785059677028-222703663.png)

*A multi-source BFS from every cell of the first island finds the nearest cell of the second island.*

| Field | Details |
|---|---|
| Grid | n x n, exactly two islands, each of 4-directionally connected 1-cells |
| Move | 4-directional, through 0-cells |
| Goal | Minimum number of 0-cells to flip (bridge length) to connect the two islands |
| Note | The bridge does not include the islands themselves, only the 0-cells crossed |

---

## 2. Pattern Detection

The shortest distance between two connected regions in an unweighted grid is a classic multi-source BFS: treat every cell of the first island as a simultaneous starting point, and expand outward through 0-cells until any cell of the second island is reached. This is a two-step process: first identify one full island (via DFS or BFS flood fill), then BFS outward from all of its cells at once.

> 💡 **Connection**
> 
> Multi-source BFS reuses the same layer-by-layer queue technique as single-source BFS problems like Open the Lock, just seeded with many starting points instead of one.

---

## 3. Understand the Problem

Picture two islands separated by open water. Ripples spread outward simultaneously from every point along the first island's coastline. The first moment a ripple touches the second island, the distance it traveled is exactly the shortest possible bridge length.

![](../images/shortest-bridge/1785059678995-617140758.png)

*Ripples spreading from the whole first island reach the second island at the shortest possible distance.*

- First, identify all cells of ONE island using a flood fill (DFS or BFS), marking them visited.
- Seed a BFS queue with every cell of that island simultaneously, each at distance 0.
- Expand through 0-cells layer by layer; the first 1-cell encountered belongs to the OTHER island, and the current layer's distance is the answer.

---

## 4. Understand with Examples

grid = [[0,1,0],[0,0,0],[0,0,1]]. Island 1 is the single cell (0,1). BFS expands outward.

| BFS layer (distance) | Cells reached |
|---|---|
| 0 | (0,1) - island 1 itself |
| 1 | (1,1), (0,2), (0,0) |
| 2 | (2,1), (1,2), (1,0), and (2,2) which is a 1-cell, part of island 2 |

> **Answer**
> 
> The second island is first reached at distance 2 (cell (2,2)), matching the expected output. The bridge consists of 2 flipped 0-cells to connect the islands.

---

## 5. How Should We Think?

A conceptually simple but slow approach might try flipping different sets of 0-cells and checking connectivity after each, which is combinatorially infeasible.

The efficient insight: since every cell of island 1 starts a search simultaneously (distance 0), BFS naturally finds the SHORTEST path from the island's combined coastline to island 2, without needing to try individual starting cells one at a time. This is because BFS explores in strict order of increasing distance, and seeding multiple sources at once still preserves that guarantee across the whole frontier.

---

## 6. Brute Force Solution

This is already the standard efficient technique for this problem: find island 1 via DFS, then run multi-source BFS from all its cells. The "brute force" here uses recursive DFS (which can be less predictable for very large grids due to recursion depth) to find the first island before the BFS phase.

**python**

```python
from collections import deque


def shortest_bridge(grid):
    n, m = len(grid), len(grid[0])
    dirs = [(1, 0), (-1, 0), (0, 1), (0, -1)]
    visited = [[False] * m for _ in range(n)]

    def in_bounds(r, c):
        return 0 <= r < n and 0 <= c < m

    def dfs(r, c, island_cells):
        if not in_bounds(r, c) or visited[r][c] or grid[r][c] == 0:
            return
        visited[r][c] = True
        island_cells.append((r, c))
        for dr, dc in dirs:
            dfs(r + dr, c + dc, island_cells)

    island1 = []
    found = False
    for r in range(n):
        for c in range(m):
            if grid[r][c] == 1:
                dfs(r, c, island1)
                found = True
                break
        if found:
            break

    queue = deque((r, c, 0) for r, c in island1)
    while queue:
        r, c, d = queue.popleft()
        for dr, dc in dirs:
            nr, nc = r + dr, c + dc
            if not in_bounds(nr, nc) or visited[nr][nc]:
                continue
            if grid[nr][nc] == 1:
                return d
            visited[nr][nc] = True
            queue.append((nr, nc, d + 1))

    return -1


if __name__ == "__main__":
    print(shortest_bridge([[0, 1], [1, 0]]))
    print(shortest_bridge([[0, 1, 0], [0, 0, 0], [0, 0, 1]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] dirs = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
    static boolean[][] visited;
    static int n, m;

    static void dfs(int r, int c, int[][] grid, List<int[]> cells) {
        if (r < 0 || r >= n || c < 0 || c >= m || visited[r][c] || grid[r][c] == 0) return;
        visited[r][c] = true;
        cells.add(new int[]{r, c});
        for (int[] d : dirs) dfs(r + d[0], c + d[1], grid, cells);
    }

    static int shortestBridge(int[][] grid) {
        n = grid.length; m = grid[0].length;
        visited = new boolean[n][m];
        List<int[]> island1 = new ArrayList<>();

        outer:
        for (int r = 0; r < n; r++) {
            for (int c = 0; c < m; c++) {
                if (grid[r][c] == 1) {
                    dfs(r, c, grid, island1);
                    break outer;
                }
            }
        }

        Queue<int[]> queue = new LinkedList<>();
        for (int[] cell : island1) queue.add(new int[]{cell[0], cell[1], 0});

        while (!queue.isEmpty()) {
            int[] cur = queue.poll();
            int r = cur[0], c = cur[1], d = cur[2];
            for (int[] dir : dirs) {
                int nr = r + dir[0], nc = c + dir[1];
                if (nr < 0 || nr >= n || nc < 0 || nc >= m || visited[nr][nc]) continue;
                if (grid[nr][nc] == 1) return d;
                visited[nr][nc] = true;
                queue.add(new int[]{nr, nc, d + 1});
            }
        }
        return -1;
    }

    public static void main(String[] args) {
        System.out.println(shortestBridge(new int[][]{{0, 1}, {1, 0}}));
        System.out.println(shortestBridge(new int[][]{{0, 1, 0}, {0, 0, 0}, {0, 0, 1}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int dr4[] = {1, -1, 0, 0};
int dc4[] = {0, 0, 1, -1};
vector<vector<bool>> visited;
int n, m;

void dfs(int r, int c, vector<vector<int>>& grid, vector<pair<int,int>>& cells) {
    if (r < 0 || r >= n || c < 0 || c >= m || visited[r][c] || grid[r][c] == 0) return;
    visited[r][c] = true;
    cells.push_back({r, c});
    for (int i = 0; i < 4; i++) dfs(r + dr4[i], c + dc4[i], grid, cells);
}

int shortestBridge(vector<vector<int>>& grid) {
    n = grid.size(); m = grid[0].size();
    visited.assign(n, vector<bool>(m, false));
    vector<pair<int,int>> island1;

    bool found = false;
    for (int r = 0; r < n && !found; r++) {
        for (int c = 0; c < m && !found; c++) {
            if (grid[r][c] == 1) {
                dfs(r, c, grid, island1);
                found = true;
            }
        }
    }

    queue<tuple<int,int,int>> q;
    for (auto& [r, c] : island1) q.push({r, c, 0});

    while (!q.empty()) {
        auto [r, c, d] = q.front(); q.pop();
        for (int i = 0; i < 4; i++) {
            int nr = r + dr4[i], nc = c + dc4[i];
            if (nr < 0 || nr >= n || nc < 0 || nc >= m || visited[nr][nc]) continue;
            if (grid[nr][nc] == 1) return d;
            visited[nr][nc] = true;
            q.push({nr, nc, d + 1});
        }
    }
    return -1;
}

int main() {
    vector<vector<int>> g1 = {{0, 1}, {1, 0}};
    cout << shortestBridge(g1) << endl;
    vector<vector<int>> g2 = {{0, 1, 0}, {0, 0, 0}, {0, 0, 1}};
    cout << shortestBridge(g2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) | DFS visits island 1 once, BFS visits every 0-cell at most once |
| Space | O(n^2) | Visited grid plus the BFS queue and recursion stack |

> **Note**
> 
> This approach is already asymptotically optimal; the risk with recursive DFS is stack depth on very large, densely connected islands (up to n^2 cells deep in the worst case).

---

## 8. Optimize the Solution

The algorithm stays the same; the main practical refinement is combining the DFS island-finding phase directly with seeding the BFS queue in one pass, avoiding a separate list allocation, and processing the BFS strictly layer by layer so the returned distance is exact without needing to store it per queue entry.

- DFS from the first found 1-cell, marking visited and pushing each cell directly into the multi-source BFS queue.
- BFS outward through unvisited 0-cells, marking each visited as it is enqueued.
- The moment a 1-cell is reached during expansion, its current distance is the answer.

---

## 9. Optimized Solution

**python**

```python
from collections import deque


def shortest_bridge(grid):
    n, m = len(grid), len(grid[0])
    dirs = [(1, 0), (-1, 0), (0, 1), (0, -1)]
    visited = [[False] * m for _ in range(n)]

    def in_bounds(r, c):
        return 0 <= r < n and 0 <= c < m

    def dfs(r, c, queue):
        if not in_bounds(r, c) or visited[r][c] or grid[r][c] == 0:
            return
        visited[r][c] = True
        queue.append((r, c, 0))
        for dr, dc in dirs:
            dfs(r + dr, c + dc, queue)

    queue = deque()
    found = False
    for r in range(n):
        for c in range(m):
            if grid[r][c] == 1:
                dfs(r, c, queue)
                found = True
                break
        if found:
            break

    while queue:
        r, c, d = queue.popleft()
        for dr, dc in dirs:
            nr, nc = r + dr, c + dc
            if not in_bounds(nr, nc) or visited[nr][nc]:
                continue
            if grid[nr][nc] == 1:
                return d
            visited[nr][nc] = True
            queue.append((nr, nc, d + 1))

    return -1


if __name__ == "__main__":
    print(shortest_bridge([[0, 1], [1, 0]]))
    print(shortest_bridge([[0, 1, 0], [0, 0, 0], [0, 0, 1]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] dirs = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
    static boolean[][] visited;
    static int n, m;

    static void dfs(int r, int c, int[][] grid, Queue<int[]> queue) {
        if (r < 0 || r >= n || c < 0 || c >= m || visited[r][c] || grid[r][c] == 0) return;
        visited[r][c] = true;
        queue.add(new int[]{r, c, 0});
        for (int[] d : dirs) dfs(r + d[0], c + d[1], grid, queue);
    }

    static int shortestBridge(int[][] grid) {
        n = grid.length; m = grid[0].length;
        visited = new boolean[n][m];
        Queue<int[]> queue = new LinkedList<>();

        outer:
        for (int r = 0; r < n; r++) {
            for (int c = 0; c < m; c++) {
                if (grid[r][c] == 1) {
                    dfs(r, c, grid, queue);
                    break outer;
                }
            }
        }

        while (!queue.isEmpty()) {
            int[] cur = queue.poll();
            int r = cur[0], c = cur[1], d = cur[2];
            for (int[] dir : dirs) {
                int nr = r + dir[0], nc = c + dir[1];
                if (nr < 0 || nr >= n || nc < 0 || nc >= m || visited[nr][nc]) continue;
                if (grid[nr][nc] == 1) return d;
                visited[nr][nc] = true;
                queue.add(new int[]{nr, nc, d + 1});
            }
        }
        return -1;
    }

    public static void main(String[] args) {
        System.out.println(shortestBridge(new int[][]{{0, 1}, {1, 0}}));
        System.out.println(shortestBridge(new int[][]{{0, 1, 0}, {0, 0, 0}, {0, 0, 1}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int dr4[] = {1, -1, 0, 0};
int dc4[] = {0, 0, 1, -1};
vector<vector<bool>> visited;
int n, m;

void dfs(int r, int c, vector<vector<int>>& grid, queue<tuple<int,int,int>>& q) {
    if (r < 0 || r >= n || c < 0 || c >= m || visited[r][c] || grid[r][c] == 0) return;
    visited[r][c] = true;
    q.push({r, c, 0});
    for (int i = 0; i < 4; i++) dfs(r + dr4[i], c + dc4[i], grid, q);
}

int shortestBridge(vector<vector<int>>& grid) {
    n = grid.size(); m = grid[0].size();
    visited.assign(n, vector<bool>(m, false));
    queue<tuple<int,int,int>> q;

    bool found = false;
    for (int r = 0; r < n && !found; r++) {
        for (int c = 0; c < m && !found; c++) {
            if (grid[r][c] == 1) {
                dfs(r, c, grid, q);
                found = true;
            }
        }
    }

    while (!q.empty()) {
        auto [r, c, d] = q.front(); q.pop();
        for (int i = 0; i < 4; i++) {
            int nr = r + dr4[i], nc = c + dc4[i];
            if (nr < 0 || nr >= n || nc < 0 || nc >= m || visited[nr][nc]) continue;
            if (grid[nr][nc] == 1) return d;
            visited[nr][nc] = true;
            q.push({nr, nc, d + 1});
        }
    }
    return -1;
}

int main() {
    vector<vector<int>> g1 = {{0, 1}, {1, 0}};
    cout << shortestBridge(g1) << endl;
    vector<vector<int>> g2 = {{0, 1, 0}, {0, 0, 0}, {0, 0, 1}};
    cout << shortestBridge(g2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, separate DFS then BFS | O(n^2) | O(n^2) |
| Optimized, combined DFS-seeded multi-source BFS | O(n^2) | O(n^2) |

---

## 11. Key Takeaways

- Multi-source BFS finds the shortest distance from ANY of several starting points simultaneously, exactly what "shortest bridge between two regions" needs.
- A flood fill (DFS or BFS) is the standard way to identify one connected region before searching outward from it.
- The pattern "flood fill one region, then multi-source BFS to the other" generalizes to any "shortest connection between two groups" grid problem.

---

## 12. Final Summary

Shortest Bridge is solved by first flood-filling one island to identify all its cells, then running a multi-source BFS seeded from every one of those cells simultaneously. The first 1-cell reached during this expansion belongs to the second island, and its BFS distance is exactly the minimum bridge length, all in O(n^2) time.

---

# Practice in the code editor

## Problem

You are given an n x n binary matrix grid where 1 represents land and 0 represents water.

An island is a 4-directionally connected group of 1's not connected to any other 1's. There are exactly two islands in grid.

You may change 0's to 1's to connect the two islands to form one island.

Return the smallest number of 0's you must flip to connect the two islands.

Two cells are 4-directionally connected when they share an edge (up, down, left or right); touching only at a corner does not connect them. Because the two islands are separate, the answer is always at least 1. Equivalently, the answer is the smallest number of water cells on a 4-directional path that starts on one island and ends on the other.

Input format: The first line contains an integer n. Each of the next n lines contains n values (0 or 1) separated by single spaces, one row of the grid.

Output format: Print a single integer, the minimum number of 0's that must be flipped.

## Examples

**Example 1**

```
Input:  grid = [[0,1],[1,0]]
Output: 1
```

The islands are the single cells (0,1) and (1,0). They touch only at a corner, so flipping either (0,0) or (1,1) connects them with 1 flip.
**Example 2**

```
Input:  grid = [[0,1,0],[0,0,0],[0,0,1]]
Output: 2
```

The islands are (0,1) and (2,2). Flipping (1,1) and (1,2), for example, builds a 4-directional bridge between them, and no single flip is enough.
**Example 3**

```
Input:  grid = [[1,1,1,1,1],[1,0,0,0,1],[1,0,1,0,1],[1,0,0,0,1],[1,1,1,1,1]]
Output: 1
```

The outer ring is one island and the centre cell (2,2) is the other. Flipping (1,2) connects them.

## Constraints

- `n == grid.length == grid[i].length`
- `2 <= n <= 100`
- `grid[i][j] is either 0 or 1`
- `There are exactly two islands in grid`

## Hints

<details><summary>Hint 1</summary>

Use DFS (flood fill) to find and mark every cell of one island first.

</details>

<details><summary>Hint 2</summary>

Seed a multi-source BFS queue with all of that island's cells simultaneously, each at distance 0.

</details>

<details><summary>Hint 3</summary>

Expand the BFS through 0-cells; the first 1-cell reached belongs to the other island, and its distance is the answer.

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
    // Flood-fill (DFS) the first island found, seeding a multi-source
    // BFS queue with all its cells at distance 0. BFS outward through
    // 0-cells; the first 1-cell reached belongs to the second island.
    // Print that distance.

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
        // Flood-fill (DFS) the first island found, seeding a multi-source
        // BFS queue with all its cells at distance 0. BFS outward through
        // 0-cells; the first 1-cell reached belongs to the second island.
        // Print that distance.
    }
}

```

**python**

```python
def main():
    n = int(input())
    grid = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Flood-fill (DFS) the first island found, seeding a multi-source
    # BFS queue with all its cells at distance 0. BFS outward through
    # 0-cells; the first 1-cell reached belongs to the second island.
    # Print that distance.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const grid = [];
for (let i = 0; i < n; i++) grid.push(data[1 + i].split(' ').map(Number));

// Write your solution here.
// Flood-fill (DFS) the first island found, seeding a multi-source
// BFS queue with all its cells at distance 0. BFS outward through
// 0-cells; the first 1-cell reached belongs to the second island.
// Print that distance.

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
1
```
**Test 2**

Input:

```
3
0 1 0
0 0 0
0 0 1
```

Expected output:

```
2
```
**Test 3**

Input:

```
5
1 1 1 1 1
1 0 0 0 1
1 0 1 0 1
1 0 0 0 1
1 1 1 1 1
```

Expected output:

```
1
```

