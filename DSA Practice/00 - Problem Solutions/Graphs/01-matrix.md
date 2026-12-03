# 01 Matrix

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: graphs, bfs, multi-source bfs, matrix · Category: Graphs

> Brute force to optimized: a separate BFS from every 1 versus one multi-source BFS that starts from all the zeros together.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/01-matrix  
Code editor: https://algorithmxlr8.io/solve-dsa/01-matrix

## 1. Problem Statement

**Problem Summary:** For every cell of a binary matrix, return the number of steps (up, down, left, right) to the nearest cell that contains 0.

| Aspect | Detail |
|---|---|
| Input | An m x n matrix mat of 0s and 1s with at least one 0 |
| Output | An m x n matrix where each cell holds the distance to its nearest 0 |
| Key Insight | Start one BFS from all the zeros at the same time; the first time a cell is reached, its distance is final |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Distance to the nearest" something in a grid | Breadth first search, since every step costs 1 |
| Many sources and one answer per cell | Multi-source BFS: push every source into the queue at the start |
| Grid with up to 10^4 cells | An O(m * n) traversal is expected |

---

## 3. Understand the Problem

Each cell wants the length of the shortest walk to any 0. Shortest walks with steps of cost 1 are exactly what BFS computes. Searching outward from each 1 separately works, but the searches overlap heavily. Flip the direction: the zeros are the sources. If every 0 starts in the queue at distance 0, the BFS spreads out in rings, and the first ring to touch a cell comes from the closest 0.

> **Analogy: Ink Drops on Paper**
> 
> Drop ink on every 0 at the same moment. The ink spreads one cell per second in all four directions. The second at which the ink first reaches a cell is its distance to the nearest 0, because the ink from the closest drop always arrives first.

---

## 4. Understand with Examples

### Example: mat = [[0,0,0],[0,1,0],[1,1,1]]

The five zeros start at distance 0. The first wave reaches (1,1), (2,0) and (2,2) with distance 1. The second wave reaches (2,1) with distance 2.

### Example: mat = [[1,1,0,1,1]]

The single 0 in the middle spreads left and right: distances 2 1 0 1 2.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: BFS visits cells in increasing order of distance from its sources.  
>   
> Observation 2: With all zeros as sources, a cell is first visited at its distance to the closest 0.  
>   
> Observation 3: Once a cell has a distance it never needs to change, so each cell enters the queue once.

One BFS over the whole grid gives every answer in O(m * n).

---

## 6. Brute Force Solution

For every cell that holds 1, run its own BFS outward until the search meets a 0. The level at which it meets the first 0 is the answer for that cell.

**python**

```python
from collections import deque


def update_matrix(mat):
    m, n = len(mat), len(mat[0])
    res = [[0] * n for _ in range(m)]
    for i in range(m):
        for j in range(n):
            if mat[i][j] == 0:
                continue
            seen = [[False] * n for _ in range(m)]
            seen[i][j] = True
            q = deque([(i, j, 0)])
            while q:
                r, c, d = q.popleft()
                if mat[r][c] == 0:
                    res[i][j] = d
                    break
                for nr, nc in ((r + 1, c), (r - 1, c), (r, c + 1), (r, c - 1)):
                    if 0 <= nr < m and 0 <= nc < n and not seen[nr][nc]:
                        seen[nr][nc] = True
                        q.append((nr, nc, d + 1))
    return res
```

**java**

```java
import java.util.*;

class Solution {
    public int[][] updateMatrix(int[][] mat) {
        int m = mat.length, n = mat[0].length;
        int[][] res = new int[m][n];
        int[][] dirs = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
        for (int i = 0; i < m; i++) {
            for (int j = 0; j < n; j++) {
                if (mat[i][j] == 0) continue;
                boolean[][] seen = new boolean[m][n];
                ArrayDeque<int[]> q = new ArrayDeque<>();
                q.add(new int[]{i, j, 0});
                seen[i][j] = true;
                while (!q.isEmpty()) {
                    int[] cur = q.poll();
                    if (mat[cur[0]][cur[1]] == 0) {
                        res[i][j] = cur[2];
                        break;
                    }
                    for (int[] d : dirs) {
                        int r = cur[0] + d[0], c = cur[1] + d[1];
                        if (r >= 0 && r < m && c >= 0 && c < n && !seen[r][c]) {
                            seen[r][c] = true;
                            q.add(new int[]{r, c, cur[2] + 1});
                        }
                    }
                }
            }
        }
        return res;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<vector<int>> updateMatrix(vector<vector<int>>& mat) {
        int m = mat.size(), n = mat[0].size();
        vector<vector<int>> res(m, vector<int>(n, 0));
        int dr[4] = {1, -1, 0, 0}, dc[4] = {0, 0, 1, -1};
        for (int i = 0; i < m; i++) {
            for (int j = 0; j < n; j++) {
                if (mat[i][j] == 0) continue;
                vector<vector<bool>> seen(m, vector<bool>(n, false));
                queue<array<int, 3>> q;
                q.push({i, j, 0});
                seen[i][j] = true;
                while (!q.empty()) {
                    auto [r, c, d] = q.front();
                    q.pop();
                    if (mat[r][c] == 0) {
                        res[i][j] = d;
                        break;
                    }
                    for (int k = 0; k < 4; k++) {
                        int nr = r + dr[k], nc = c + dc[k];
                        if (nr >= 0 && nr < m && nc >= 0 && nc < n && !seen[nr][nc]) {
                            seen[nr][nc] = true;
                            q.push({nr, nc, d + 1});
                        }
                    }
                }
            }
        }
        return res;
    }
};
```

### Why the code is written this way

- BFS from a cell explores cells in order of their distance from it.
- So the first 0 it pops is the nearest 0, and its level is the answer.
- Cells that are already 0 keep distance 0 and need no search.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O((m * n)^2) in the worst case, since each of the m * n cells may scan the whole grid.  
> **Space:** O(m * n) for the visited array and the queue of one search.

**Limitation:** with 10^4 cells and a single 0 in a corner, every search walks most of the grid, about 10^8 steps. The searches repeat the same work over and over.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Instead of searching from each 1 toward the zeros, search from the zeros toward the 1s. Put every 0 into the queue with distance 0 and mark every 1 as unknown (-1). Pop cells in BFS order; for each neighbour that is still unknown, set its distance to the popped cell's distance plus 1 and push it. Because BFS processes cells in order of distance from the nearest source, the first value written into a cell is already the minimum, so every cell is written and pushed exactly once.

One multi-source BFS from all zeros fills the whole answer in O(m * n).

---

## 9. Optimized Solution

### Dry run for mat = [[0,0,0],[0,1,0],[1,1,1]]

| Pop | dist | Newly set neighbours | Queue after |
|---|---|---|---|
| start | - | all five zeros get 0 | (0,0) (0,1) (0,2) (1,0) (1,2) |
| (0,0) | 0 | none | (0,1) (0,2) (1,0) (1,2) |
| (0,1) | 0 | (1,1) = 1 | (0,2) (1,0) (1,2) (1,1) |
| (0,2) | 0 | none | (1,0) (1,2) (1,1) |
| (1,0) | 0 | (2,0) = 1 | (1,2) (1,1) (2,0) |
| (1,2) | 0 | (2,2) = 1 | (1,1) (2,0) (2,2) |
| (1,1) | 1 | (2,1) = 2 | (2,0) (2,2) (2,1) |
| (2,0) | 1 | none | (2,2) (2,1) |
| (2,2) | 1 | none | (2,1) |
| (2,1) | 2 | none | empty, result [[0,0,0],[0,1,0],[1,2,1]] |

**python**

```python
from collections import deque


def update_matrix(mat):
    m, n = len(mat), len(mat[0])
    dist = [[-1] * n for _ in range(m)]
    q = deque()
    for i in range(m):
        for j in range(n):
            if mat[i][j] == 0:
                dist[i][j] = 0
                q.append((i, j))
    while q:
        r, c = q.popleft()
        for nr, nc in ((r + 1, c), (r - 1, c), (r, c + 1), (r, c - 1)):
            if 0 <= nr < m and 0 <= nc < n and dist[nr][nc] == -1:
                dist[nr][nc] = dist[r][c] + 1
                q.append((nr, nc))
    return dist
```

**java**

```java
import java.util.*;

class Solution {
    public int[][] updateMatrix(int[][] mat) {
        int m = mat.length, n = mat[0].length;
        int[][] dist = new int[m][n];
        ArrayDeque<int[]> q = new ArrayDeque<>();
        for (int i = 0; i < m; i++) {
            for (int j = 0; j < n; j++) {
                if (mat[i][j] == 0) {
                    q.add(new int[]{i, j});
                } else {
                    dist[i][j] = -1;
                }
            }
        }
        int[][] dirs = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
        while (!q.isEmpty()) {
            int[] cur = q.poll();
            for (int[] d : dirs) {
                int r = cur[0] + d[0], c = cur[1] + d[1];
                if (r >= 0 && r < m && c >= 0 && c < n && dist[r][c] == -1) {
                    dist[r][c] = dist[cur[0]][cur[1]] + 1;
                    q.add(new int[]{r, c});
                }
            }
        }
        return dist;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<vector<int>> updateMatrix(vector<vector<int>>& mat) {
        int m = mat.size(), n = mat[0].size();
        vector<vector<int>> dist(m, vector<int>(n, -1));
        queue<pair<int, int>> q;
        for (int i = 0; i < m; i++) {
            for (int j = 0; j < n; j++) {
                if (mat[i][j] == 0) {
                    dist[i][j] = 0;
                    q.push({i, j});
                }
            }
        }
        int dr[4] = {1, -1, 0, 0}, dc[4] = {0, 0, 1, -1};
        while (!q.empty()) {
            auto [r, c] = q.front();
            q.pop();
            for (int k = 0; k < 4; k++) {
                int nr = r + dr[k], nc = c + dc[k];
                if (nr >= 0 && nr < m && nc >= 0 && nc < n && dist[nr][nc] == -1) {
                    dist[nr][nc] = dist[r][c] + 1;
                    q.push({nr, nc});
                }
            }
        }
        return dist;
    }
};
```

### Why This Works

Think of an imaginary super source joined to every 0 by an edge of length 0. A BFS from that super source is exactly a BFS that starts with all zeros in the queue. BFS pops cells in non decreasing order of distance from the source, so when an unknown cell is first discovered from a popped cell at distance d, no 0 can be closer than d + 1: a closer 0 would have reached it in an earlier wave. Hence the first written value is final and each cell is processed once.

> **Time and Space Complexity**
> 
> **Time:** O(m * n), every cell is pushed and popped at most once and checks four neighbours.  
> **Space:** O(m * n) for the distance matrix and the queue.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| BFS from every 1 | O((m * n)^2) | O(m * n) | Correct but far too slow on big grids. |
| Two pass DP (top left, then bottom right) | O(m * n) | O(1) extra | Also optimal, a nice alternative. |
| Multi-source BFS from all zeros | O(m * n) | O(m * n) | Recommended. |

---

## 11. Key Takeaways

When many sources compete to reach each cell first, push all of them into the BFS queue at the start. One multi-source BFS replaces many single-source searches and gives the nearest source distance for every cell.

### Common Mistakes

- Starting the BFS from the 1s instead of the zeros, which brings back the quadratic cost.
- Initialising 1 cells with 0 and then not being able to tell visited from unvisited cells; use -1 or infinity.
- Updating a cell more than once, which breaks the one visit per cell guarantee.
- Allowing diagonal moves; only the four edge neighbours count.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The whole matrix is 0 | The answer equals the input. |
| A single 0 in a corner | Distances grow like the Manhattan distance from that corner. |
| One row or one column | Distances go up and down along the line. |
| A 1 x 1 matrix | It must be 0, so the answer is [[0]]. |

### Interview Tips

Say "multi-source BFS" out loud and explain the super source idea. It proves in one sentence why starting from all zeros gives correct distances.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"solve it without a queue"**, think: two DP passes. First go top left to bottom right using the top and left neighbours, then bottom right to top left using the bottom and right neighbours, taking the minimum each time.

### Interview Follow-up Questions

- Can you solve it with O(1) extra space using two DP passes?
- What changes if diagonal moves are allowed too?
- How would you return the coordinates of the nearest 0 for each cell instead of the distance?

### Pattern Connections

- Rotting Oranges (multi-source BFS over time).
- Walls and Gates (distance to the nearest gate).
- As Far from Land as Possible (multi-source BFS from land cells).
- Map of Highest Peak (the same problem with water cells as sources).

> **Complexity Summary**
> 
> A BFS from every 1 costs O((m * n)^2); a single multi-source BFS from all zeros costs O(m * n) time and space.

---

## 12. Final Summary

- **Pattern:** multi-source BFS on a grid.
- **Step 1:** push every 0 with distance 0, mark the 1s as unknown.
- **Step 2:** BFS; an unknown neighbour gets the current distance plus 1.
- **Time:** O(m * n); **Space:** O(m * n).

---

# Practice in the code editor

## Problem

Given an m x n binary matrix mat, return the distance of the nearest 0 for each cell.

The distance between two cells sharing a common edge is 1.

In other words, for every cell (i, j) of the result, store the smallest number of steps needed to walk from (i, j) to any cell that contains 0, where one step moves up, down, left or right to a neighbouring cell. Cells that already contain 0 have distance 0. The matrix is guaranteed to contain at least one 0.

Input format: the first line has m and n, the number of rows and columns. Each of the next m lines holds one row of mat as n values (0 or 1) separated by spaces.

Output format: print the resulting m x n matrix: m lines, each with the n distances of that row separated by spaces.

## Examples

**Example 1**

```
Input:  mat = [[0,0,0],[0,1,0],[0,0,0]]
Output: [[0,0,0],[0,1,0],[0,0,0]]
```

The only 1 is in the centre and it has a 0 directly above it, so its distance is 1. Every other cell is already 0.
**Example 2**

```
Input:  mat = [[0,0,0],[0,1,0],[1,1,1]]
Output: [[0,0,0],[0,1,0],[1,2,1]]
```

The cells (1,1), (2,0) and (2,2) each touch a 0, so their distance is 1. Cell (2,1) is surrounded by 1s below the top row, and the nearest 0 is two steps away, for example (2,1) -> (1,1) -> (0,1).

## Constraints

- `m == mat.length`
- `n == mat[i].length`
- `1 <= m, n <= 10^4`
- `1 <= m * n <= 10^4`
- `mat[i][j] is either 0 or 1.`
- `There is at least one 0 in mat.`

## Hints

<details><summary>Hint 1</summary>

A BFS from every 1 to its nearest 0 is correct but repeats a lot of work. Can you reverse the direction of the search?

</details>

<details><summary>Hint 2</summary>

Put every 0 cell into the queue at the start with distance 0 and run one BFS from all of them at once.

</details>

<details><summary>Hint 3</summary>

The first time the BFS reaches a cell, the distance it carries is the distance to the nearest 0. Mark it and never update it again.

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
3 3
0 0 0
0 1 0
0 0 0
```

Expected output:

```
0 0 0
0 1 0
0 0 0
```
**Test 2**

Input:

```
3 3
0 0 0
0 1 0
1 1 1
```

Expected output:

```
0 0 0
0 1 0
1 2 1
```

