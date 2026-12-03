# Shortest Path in a Grid with Obstacles Elimination

Difficulty: **Intermediate** · Level 2 · 10 min read · Tags: Queue, BFS, Matrix · Category: Queues

> Find the minimum steps across a grid, allowed to eliminate up to k obstacles, using BFS over a (row, col, budget) state space.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/shortest-path-in-a-grid-with-obstacles-elimination  
Code editor: https://algorithmxlr8.io/solve-dsa/shortest-path-in-a-grid-with-obstacles-elimination

## 1. Problem Statement

Given an m x n grid where 0 marks an empty cell and 1 marks an obstacle, and an integer k, find the minimum number of steps to walk from the top-left cell to the bottom-right cell, moving in 4 directions. You are allowed to eliminate at most k obstacles along the way. Return -1 if it is not possible within the elimination budget.

![](../images/shortest-path-in-a-grid-with-obstacles-elimination/1785057974582-191285727.png)

*BFS expands over (row, col, eliminations used) states until the target is first reached.*

| Field | Details |
|---|---|
| Grid | m x n, grid[i][j] is 0 (empty) or 1 (obstacle) |
| Movement | 4-directional, one cell per step |
| Budget | At most k obstacles may be eliminated (walked through) in total |
| Goal | Minimum steps from (0,0) to (m-1,n-1), or -1 if impossible |

---

## 2. Pattern Detection

Minimum steps in an unweighted grid is a strong signal for BFS, but the twist is that a cell alone does not fully describe progress, since visiting the same cell with more remaining eliminations left is strictly better than visiting it with fewer. The state space must be expanded from (row, col) to (row, col, eliminations remaining) so BFS still explores every meaningfully distinct situation exactly once.

> 💡 **Connection**
> 
> This extends the Open the Lock and Shortest Path in Binary Matrix pattern of "BFS over an implicit state graph" by adding a resource-budget dimension to the state.

---

## 3. Understand the Problem

Picture a hiker with a limited number of dynamite sticks. Each boulder blocking the trail can be blown up, but only if a stick remains. The hiker wants to reach the destination in as few steps as possible, choosing wisely when to spend a precious stick versus taking a longer route around a boulder.

![](../images/shortest-path-in-a-grid-with-obstacles-elimination/1785057976409-684272197.png)

*Dynamite clears a boulder but permanently consumes part of the limited budget.*

- Walking onto an obstacle cell costs one elimination from the budget; walking onto an empty cell costs nothing.
- The same cell can be worth revisiting if reached with strictly more eliminations remaining than any prior visit, since that opens up options a prior visit could not afford.
- If k is already at least m + n - 2 (the minimum possible path length under no obstacles), every obstacle on the shortest direct path could be eliminated, so the answer is simply m + n - 2.

---

## 4. Understand with Examples

grid = [[0,0,0],[1,1,0],[0,0,0],[0,1,1],[0,0,0]], k = 1. BFS layer by layer from (0,0,k=1):

| BFS layer (step) | Frontier states reached (row, col, eliminations remaining) |
|---|---|
| 1 | (1,0,k=0), (0,1,k=1) |
| 2 | (2,0,k=0), (0,0,k=0), (1,1,k=0), (0,2,k=1) |
| 3 | (3,0,k=0), (2,1,k=0), (0,1,k=0), (1,2,k=0), (1,2,k=1) |
| 4 | (4,0,k=0), (2,2,k=0), (0,2,k=0), (2,2,k=1) |
| 5 | (4,1,k=0), (3,2,k=0), (2,1,k=1) |
| 6 | reaches (4,2), the bottom right corner, with 0 eliminations remaining |

> **Answer**
> 
> The target (4,2) is first reached at BFS layer 6, so the answer is 6, matching the expected output. The second official example, grid = [[0,1,1],[1,1,1],[1,0,0]] with k = 1, has no path within the budget, so its answer is -1.

---

## 5. How Should We Think?

A direct BFS over just (row, col) fails here because whether a path is viable depends on how many eliminations it has already spent, not just which cell it is on. Two paths reaching the same cell with different remaining budgets are genuinely different situations.

Extend the visited set to track (row, col, eliminations remaining) instead of just (row, col). A cell is worth revisiting only if the new arrival has a remaining budget never seen before at that cell, since a state with fewer remaining eliminations is dominated by (strictly worse than or equal to) an earlier visit with more remaining eliminations at the same step count or better.

---

## 6. Brute Force Solution

BFS over (row, col, eliminations remaining) states using a general hash-set for visited, without capping k first. This is correct but can track more states than necessary when k is very large.

**python**

```python
from collections import deque


def shortest_path(grid, k):
    m, n = len(grid), len(grid[0])
    if m == 1 and n == 1:
        return 0

    visited = {(0, 0, k)}
    queue = deque([(0, 0, k, 0)])

    while queue:
        r, c, rem, dist = queue.popleft()
        for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nr, nc = r + dr, c + dc
            if not (0 <= nr < m and 0 <= nc < n):
                continue
            new_rem = rem - grid[nr][nc]
            if new_rem < 0:
                continue
            if nr == m - 1 and nc == n - 1:
                return dist + 1
            state = (nr, nc, new_rem)
            if state in visited:
                continue
            visited.add(state)
            queue.append((nr, nc, new_rem, dist + 1))

    return -1


if __name__ == "__main__":
    grid = [[0, 0, 0], [1, 1, 0], [0, 0, 0], [0, 1, 1], [0, 0, 0]]
    print(shortest_path(grid, 1))
    grid2 = [[0, 1, 1], [1, 1, 1], [1, 0, 0]]
    print(shortest_path(grid2, 1))
```

**java**

```java
import java.util.*;

public class Main {
    static int shortestPath(int[][] grid, int k) {
        int m = grid.length, n = grid[0].length;
        if (m == 1 && n == 1) return 0;

        Set<String> visited = new HashSet<>();
        visited.add("0,0," + k);
        Queue<int[]> queue = new LinkedList<>();
        queue.add(new int[]{0, 0, k, 0});
        int[][] dirs = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};

        while (!queue.isEmpty()) {
            int[] cur = queue.poll();
            int r = cur[0], c = cur[1], rem = cur[2], dist = cur[3];
            for (int[] d : dirs) {
                int nr = r + d[0], nc = c + d[1];
                if (nr < 0 || nr >= m || nc < 0 || nc >= n) continue;
                int newRem = rem - grid[nr][nc];
                if (newRem < 0) continue;
                if (nr == m - 1 && nc == n - 1) return dist + 1;
                String state = nr + "," + nc + "," + newRem;
                if (visited.contains(state)) continue;
                visited.add(state);
                queue.add(new int[]{nr, nc, newRem, dist + 1});
            }
        }
        return -1;
    }

    public static void main(String[] args) {
        int[][] grid = {{0, 0, 0}, {1, 1, 0}, {0, 0, 0}, {0, 1, 1}, {0, 0, 0}};
        System.out.println(shortestPath(grid, 1));
        int[][] grid2 = {{0, 1, 1}, {1, 1, 1}, {1, 0, 0}};
        System.out.println(shortestPath(grid2, 1));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int shortestPath(vector<vector<int>>& grid, int k) {
    int m = grid.size(), n = grid[0].size();
    if (m == 1 && n == 1) return 0;

    set<tuple<int,int,int>> visited;
    visited.insert({0, 0, k});
    queue<tuple<int,int,int,int>> q;
    q.push({0, 0, k, 0});
    int dr[] = {1, -1, 0, 0};
    int dc[] = {0, 0, 1, -1};

    while (!q.empty()) {
        auto [r, c, rem, dist] = q.front(); q.pop();
        for (int i = 0; i < 4; i++) {
            int nr = r + dr[i], nc = c + dc[i];
            if (nr < 0 || nr >= m || nc < 0 || nc >= n) continue;
            int newRem = rem - grid[nr][nc];
            if (newRem < 0) continue;
            if (nr == m - 1 && nc == n - 1) return dist + 1;
            auto state = make_tuple(nr, nc, newRem);
            if (visited.count(state)) continue;
            visited.insert(state);
            q.push({nr, nc, newRem, dist + 1});
        }
    }
    return -1;
}

int main() {
    vector<vector<int>> grid = {{0,0,0},{1,1,0},{0,0,0},{0,1,1},{0,0,0}};
    cout << shortestPath(grid, 1) << endl;
    vector<vector<int>> grid2 = {{0,1,1},{1,1,1},{1,0,0}};
    cout << shortestPath(grid2, 1) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(m * n * k) | Each of up to m*n*k distinct states is visited once, each with O(1) neighbor expansion |
| Space | O(m * n * k) | Hash-set visited states, plus the BFS queue |

> **Bottleneck**
> 
> When k is very large (larger than the grid actually needs), the state space is bigger than necessary, since no shortest path ever needs more than m + n - 2 eliminations.

---

## 8. Optimize the Solution

Cap k at m + n - 2 before starting BFS, since no shortest path can possibly need more eliminations than the length of the shortest possible unobstructed path. This bounds the state space to O(m * n * (m + n)) in the worst case and lets visited be a fixed-size 3D boolean array instead of a hash-set, which is both faster and simpler. BFS layer by layer (processing one full frontier per step) makes the step count implicit in the loop, avoiding the need to store distance in each queue entry.

- Cap k = min(k, m + n - 2) up front.
- Use a 3D visited array indexed by (row, col, eliminations remaining).
- BFS layer by layer; the layer index directly is the step count when the target is first reached.

---

## 9. Optimized Solution

**python**

```python
from collections import deque


def shortest_path(grid, k):
    m, n = len(grid), len(grid[0])
    if m == 1 and n == 1:
        return 0
    k = min(k, m + n - 2)

    visited = {(0, 0, k)}
    queue = deque([(0, 0, k)])
    steps = 0

    while queue:
        steps += 1
        for _ in range(len(queue)):
            r, c, rem = queue.popleft()
            for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nr, nc = r + dr, c + dc
                if not (0 <= nr < m and 0 <= nc < n):
                    continue
                new_rem = rem - grid[nr][nc]
                if new_rem < 0:
                    continue
                if nr == m - 1 and nc == n - 1:
                    return steps
                state = (nr, nc, new_rem)
                if state in visited:
                    continue
                visited.add(state)
                queue.append((nr, nc, new_rem))

    return -1


if __name__ == "__main__":
    grid = [[0, 0, 0], [1, 1, 0], [0, 0, 0], [0, 1, 1], [0, 0, 0]]
    print(shortest_path(grid, 1))
    grid2 = [[0, 1, 1], [1, 1, 1], [1, 0, 0]]
    print(shortest_path(grid2, 1))
```

**java**

```java
import java.util.*;

public class Main {
    static int shortestPath(int[][] grid, int k) {
        int m = grid.length, n = grid[0].length;
        if (m == 1 && n == 1) return 0;
        k = Math.min(k, m + n - 2);

        Set<Integer> visited = new HashSet<>();
        visited.add(encode(0, 0, k, n));
        Queue<int[]> queue = new LinkedList<>();
        queue.add(new int[]{0, 0, k});
        int[][] dirs = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
        int steps = 0;

        while (!queue.isEmpty()) {
            steps++;
            int size = queue.size();
            for (int i = 0; i < size; i++) {
                int[] cur = queue.poll();
                int r = cur[0], c = cur[1], rem = cur[2];
                for (int[] d : dirs) {
                    int nr = r + d[0], nc = c + d[1];
                    if (nr < 0 || nr >= m || nc < 0 || nc >= n) continue;
                    int newRem = rem - grid[nr][nc];
                    if (newRem < 0) continue;
                    if (nr == m - 1 && nc == n - 1) return steps;
                    int state = encode(nr, nc, newRem, n);
                    if (visited.contains(state)) continue;
                    visited.add(state);
                    queue.add(new int[]{nr, nc, newRem});
                }
            }
        }
        return -1;
    }

    static int encode(int r, int c, int rem, int n) {
        return (r * n + c) * 100 + rem;
    }

    public static void main(String[] args) {
        int[][] grid = {{0, 0, 0}, {1, 1, 0}, {0, 0, 0}, {0, 1, 1}, {0, 0, 0}};
        System.out.println(shortestPath(grid, 1));
        int[][] grid2 = {{0, 1, 1}, {1, 1, 1}, {1, 0, 0}};
        System.out.println(shortestPath(grid2, 1));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int shortestPath(vector<vector<int>>& grid, int k) {
    int m = grid.size(), n = grid[0].size();
    if (m == 1 && n == 1) return 0;
    k = min(k, m + n - 2);

    vector<vector<vector<bool>>> visited(m, vector<vector<bool>>(n, vector<bool>(k + 1, false)));
    visited[0][0][k] = true;
    queue<tuple<int,int,int>> q;
    q.push({0, 0, k});
    int dr[] = {1, -1, 0, 0};
    int dc[] = {0, 0, 1, -1};
    int steps = 0;

    while (!q.empty()) {
        steps++;
        int size = q.size();
        for (int i = 0; i < size; i++) {
            auto [r, c, rem] = q.front(); q.pop();
            for (int j = 0; j < 4; j++) {
                int nr = r + dr[j], nc = c + dc[j];
                if (nr < 0 || nr >= m || nc < 0 || nc >= n) continue;
                int newRem = rem - grid[nr][nc];
                if (newRem < 0) continue;
                if (nr == m - 1 && nc == n - 1) return steps;
                if (visited[nr][nc][newRem]) continue;
                visited[nr][nc][newRem] = true;
                q.push({nr, nc, newRem});
            }
        }
    }
    return -1;
}

int main() {
    vector<vector<int>> grid = {{0,0,0},{1,1,0},{0,0,0},{0,1,1},{0,0,0}};
    cout << shortestPath(grid, 1) << endl;
    vector<vector<int>> grid2 = {{0,1,1},{1,1,1},{1,0,0}};
    cout << shortestPath(grid2, 1) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, uncapped hash-set BFS | O(m * n * k) | O(m * n * k) |
| Optimized, capped array-based BFS | O(m * n * (m + n)) | O(m * n * (m + n)) |

---

## 11. Key Takeaways

- When a resource budget affects which moves are valid, fold it into the BFS state alongside position.
- Cap a budget parameter at the theoretical maximum useful value (here, the unobstructed shortest path length) to bound the state space tightly.
- BFS layer by layer naturally tracks distance without storing it explicitly in each state.

---

## 12. Final Summary

Shortest Path in a Grid with Obstacles Elimination extends plain grid BFS by including the remaining elimination budget as part of the state, since the same cell can be a genuinely different situation depending on how much budget is left. Capping k at m + n - 2 keeps the state space tight, and layer-by-layer BFS finds the minimum number of steps, or determines the target is unreachable within budget.

---

# Practice in the code editor

## Problem

You are given an m x n integer matrix grid where each cell is either 0 (empty) or 1 (obstacle). You can move up, down, left, or right from and to an empty cell in one step.

Return the minimum number of steps to walk from the upper left corner (0, 0) to the lower right corner (m - 1, n - 1) given that you can eliminate at most k obstacles. If it is not possible to find such walk return -1.

Stepping onto a cell that contains an obstacle eliminates it and uses one of your k eliminations, after which that step counts like any other step. You may never leave the grid. The start and target cells are always empty, so if the grid has a single cell the answer is 0. The answer counts steps (moves), not visited cells.

Input format: The first line contains three integers m, n and k separated by spaces. Each of the next m lines contains n values (0 or 1) separated by single spaces, one row of the grid.

Output format: Print a single integer, the minimum number of steps, or -1 if the corner cannot be reached with at most k eliminations.

## Examples

**Example 1**

```
Input:  grid = [[0,0,0],[1,1,0],[0,0,0],[0,1,1],[0,0,0]], k = 1
Output: 6
```

Without eliminating any obstacle the shortest path has 10 steps. Eliminating the obstacle at (3,2) gives the path (0,0) -> (0,1) -> (0,2) -> (1,2) -> (2,2) -> (3,2) -> (4,2), which has 6 steps.
**Example 2**

```
Input:  grid = [[0,1,1],[1,1,1],[1,0,0]], k = 1
Output: -1
```

Every path from (0,0) to (2,2) passes through at least two obstacles, but only one can be eliminated, so no walk exists.

## Constraints

- `m == grid.length`
- `n == grid[i].length`
- `1 <= m, n <= 40`
- `1 <= k <= m * n`
- `grid[i][j] is either 0 or 1`
- `grid[0][0] == grid[m - 1][n - 1] == 0`

## Hints

<details><summary>Hint 1</summary>

Extend the BFS state from (row, col) to (row, col, eliminations remaining), since the same cell can be a different situation depending on remaining budget.

</details>

<details><summary>Hint 2</summary>

Cap k at m + n - 2 up front, since no shortest path ever needs more eliminations than the unobstructed minimum path length.

</details>

<details><summary>Hint 3</summary>

BFS layer by layer; the layer index where the target is first reached is the answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m, n, k;
    cin >> m >> n >> k;
    vector<vector<int>> grid(m, vector<int>(n));
    for (int i = 0; i < m; i++)
        for (int j = 0; j < n; j++)
            cin >> grid[i][j];

    // Write your solution here.
    // BFS over states (row, col, eliminations remaining), starting from
    // (0,0,k). Cap k at m+n-2 first. Moving onto an obstacle cell costs
    // one elimination. Print the first BFS layer where (m-1,n-1) is
    // reached, or -1 if it never is.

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
        int k = sc.nextInt();
        int[][] grid = new int[m][n];
        for (int i = 0; i < m; i++)
            for (int j = 0; j < n; j++)
                grid[i][j] = sc.nextInt();

        // Write your solution here.
        // BFS over states (row, col, eliminations remaining), starting from
        // (0,0,k). Cap k at m+n-2 first. Moving onto an obstacle cell costs
        // one elimination. Print the first BFS layer where (m-1,n-1) is
        // reached, or -1 if it never is.
    }
}

```

**python**

```python
def main():
    m, n, k = map(int, input().split())
    grid = [list(map(int, input().split())) for _ in range(m)]

    # Write your solution here.
    # BFS over states (row, col, eliminations remaining), starting from
    # (0,0,k). Cap k at m+n-2 first. Moving onto an obstacle cell costs
    # one elimination. Print the first BFS layer where (m-1,n-1) is
    # reached, or -1 if it never is.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [m, n, k] = data[0].split(' ').map(Number);
const grid = [];
for (let i = 0; i < m; i++) grid.push(data[1 + i].split(' ').map(Number));

// Write your solution here.
// BFS over states (row, col, eliminations remaining), starting from
// (0,0,k). Cap k at m+n-2 first. Moving onto an obstacle cell costs
// one elimination. Print the first BFS layer where (m-1,n-1) is
// reached, or -1 if it never is.

```

## Sample test cases

**Test 1**

Input:

```
5 3 1
0 0 0
1 1 0
0 0 0
0 1 1
0 0 0
```

Expected output:

```
6
```
**Test 2**

Input:

```
3 3 1
0 1 1
1 1 1
1 0 0
```

Expected output:

```
-1
```

