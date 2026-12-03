# Minimum Moves to Reach Target with Rotations

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: Queue, BFS, Matrix · Category: Queues

> Move and rotate a 2-cell snake across a grid to a target position, using BFS over an (anchor, orientation) state space.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-moves-to-reach-target-with-rotations  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-moves-to-reach-target-with-rotations

## 1. Problem Statement

An n x n grid has 0 for empty cells and 1 for obstacles. A snake occupies 2 cells, starting horizontally at (0,0) and (0,1). In one move, the snake can move right, move down, or rotate clockwise (switching between horizontal and vertical), as long as the cells it moves into or sweeps through during rotation are empty and within bounds. Return the minimum number of moves to reach the target, horizontal, occupying (n-1, n-2) and (n-1, n-1). Return -1 if impossible.

![](../images/minimum-moves-to-reach-target-with-rotations/1785060522388-688209702.png)

*BFS over (anchor cell, orientation) states finds the shortest sequence of slides and rotations.*

| Field | Details |
|---|---|
| Grid | n x n, 0 (empty) or 1 (obstacle) |
| Start | Horizontal, occupying (0,0) and (0,1) |
| Target | Horizontal, occupying (n-1,n-2) and (n-1,n-1) |
| Moves | Right, down, or rotate clockwise, all requiring the swept cells to be clear |

---

## 2. Pattern Detection

Minimum moves to reach a target configuration is BFS, but the snake's configuration is more than just a single cell: it needs an anchor position AND an orientation (horizontal or vertical). This is another instance of expanding the BFS state beyond raw position, this time adding a discrete orientation flag rather than a numeric budget.

> 💡 **Connection**
> 
> Similar in spirit to Shortest Path with Alternating Colors, where the state needed an extra dimension (there, required edge color; here, snake orientation) beyond plain position.

---

## 3. Understand the Problem

Picture a 2-cell-long rigid piece navigating a maze, like sliding a domino. It can slide right or down as a whole, or pivot 90 degrees around its head, but a pivot sweeps through a 2x2 area, so all 4 cells of that area must be clear, not just the 2 the piece is moving into.

![](../images/minimum-moves-to-reach-target-with-rotations/1785060524815-316567105.png)

*A rotation pivots around the head, sweeping a 2x2 area that must be fully clear.*

- Represent state as (anchor row, anchor col, orientation), where the anchor is the top-left of the snake's 2 occupied cells.
- Horizontal at (r,c) occupies (r,c) and (r,c+1); vertical at (r,c) occupies (r,c) and (r+1,c).
- A rotation from horizontal to vertical (or back) requires the OTHER two cells of the 2x2 block, not just the destination cells, to be clear and in bounds.

---

## 4. Understand with Examples

A 3x3 empty grid (no obstacles). Start (0,0) horizontal, target (2,1) horizontal.

| BFS layer | States reached (row, col, orientation) |
|---|---|
| 1 | (1,0,H) via move down, (0,0,V) via rotate |
| 2 | (1,1,H), (2,0,H), (1,0,V), (0,1,V), (0,0,H) |
| 3 | reaches (2,1,H), the target |

> **Answer**
> 
> The target is first reached at BFS layer 3, matching a hand-traceable path: move right to (0,1,H), move down to (1,1,H), move down to (2,1,H). A blocked variant where the target cells themselves are obstacles correctly returns -1, since the target state can never be validly reached.

---

## 5. How Should We Think?

A brute-force BFS explores this same state space but recomputes each move's validity from scratch inline within the transition logic, which is already reasonably efficient; the real risk is getting the rotation validity condition wrong (checking only the destination cells instead of the full swept 2x2 area).

The optimized version is the same BFS, processed strictly layer by layer so the step count is implicit, with the target check performed at generation time (the moment a new state is produced) rather than only when dequeued, avoiding one unnecessary extra layer.

---

## 6. Brute Force Solution

BFS over (row, col, orientation) states using a general visited set, checking for the target only when a state is dequeued.

**python**

```python
from collections import deque


def minimum_moves(grid):
    n = len(grid)

    def is_clear(r, c):
        return 0 <= r < n and 0 <= c < n and grid[r][c] == 0

    start = (0, 0, 0)
    target = (n - 1, n - 2, 0)
    if start == target:
        return 0

    visited = {start}
    queue = deque([(0, 0, 0, 0)])

    while queue:
        r, c, orient, d = queue.popleft()
        candidates = []
        if orient == 0:
            if is_clear(r, c + 2):
                candidates.append((r, c + 1, 0))
            if is_clear(r + 1, c) and is_clear(r + 1, c + 1):
                candidates.append((r + 1, c, 0))
                candidates.append((r, c, 1))
        else:
            if is_clear(r + 2, c):
                candidates.append((r + 1, c, 1))
            if is_clear(r, c + 1) and is_clear(r + 1, c + 1):
                candidates.append((r, c + 1, 1))
                candidates.append((r, c, 0))

        for state in candidates:
            if state in visited:
                continue
            visited.add(state)
            if state == target:
                return d + 1
            queue.append((state[0], state[1], state[2], d + 1))

    return -1


if __name__ == "__main__":
    print(minimum_moves([[0, 0, 0], [0, 0, 0], [0, 0, 0]]))
    print(minimum_moves([[0, 0, 0], [0, 0, 0], [0, 1, 1]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int minimumMoves(int[][] grid) {
        int n = grid.length;
        boolean[][][] visited = new boolean[n][n][2];
        visited[0][0][0] = true;
        if (n - 1 == 0 && n - 2 == 0) return 0;

        Queue<int[]> queue = new LinkedList<>();
        queue.add(new int[]{0, 0, 0, 0});

        while (!queue.isEmpty()) {
            int[] cur = queue.poll();
            int r = cur[0], c = cur[1], orient = cur[2], d = cur[3];
            List<int[]> candidates = new ArrayList<>();

            if (orient == 0) {
                if (isClear(grid, n, r, c + 2)) candidates.add(new int[]{r, c + 1, 0});
                if (isClear(grid, n, r + 1, c) && isClear(grid, n, r + 1, c + 1)) {
                    candidates.add(new int[]{r + 1, c, 0});
                    candidates.add(new int[]{r, c, 1});
                }
            } else {
                if (isClear(grid, n, r + 2, c)) candidates.add(new int[]{r + 1, c, 1});
                if (isClear(grid, n, r, c + 1) && isClear(grid, n, r + 1, c + 1)) {
                    candidates.add(new int[]{r, c + 1, 1});
                    candidates.add(new int[]{r, c, 0});
                }
            }

            for (int[] s : candidates) {
                if (visited[s[0]][s[1]][s[2]]) continue;
                visited[s[0]][s[1]][s[2]] = true;
                if (s[0] == n - 1 && s[1] == n - 2 && s[2] == 0) return d + 1;
                queue.add(new int[]{s[0], s[1], s[2], d + 1});
            }
        }
        return -1;
    }

    static boolean isClear(int[][] grid, int n, int r, int c) {
        return r >= 0 && r < n && c >= 0 && c < n && grid[r][c] == 0;
    }

    public static void main(String[] args) {
        System.out.println(minimumMoves(new int[][]{{0, 0, 0}, {0, 0, 0}, {0, 0, 0}}));
        System.out.println(minimumMoves(new int[][]{{0, 0, 0}, {0, 0, 0}, {0, 1, 1}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isClear(vector<vector<int>>& grid, int n, int r, int c) {
    return r >= 0 && r < n && c >= 0 && c < n && grid[r][c] == 0;
}

int minimumMoves(vector<vector<int>>& grid) {
    int n = grid.size();
    if (n - 1 == 0 && n - 2 == 0) return 0;

    vector<vector<vector<bool>>> visited(n, vector<vector<bool>>(n, vector<bool>(2, false)));
    visited[0][0][0] = true;
    queue<tuple<int,int,int,int>> q;
    q.push({0, 0, 0, 0});

    while (!q.empty()) {
        auto [r, c, orient, d] = q.front(); q.pop();
        vector<array<int,3>> candidates;

        if (orient == 0) {
            if (isClear(grid, n, r, c + 2)) candidates.push_back({r, c + 1, 0});
            if (isClear(grid, n, r + 1, c) && isClear(grid, n, r + 1, c + 1)) {
                candidates.push_back({r + 1, c, 0});
                candidates.push_back({r, c, 1});
            }
        } else {
            if (isClear(grid, n, r + 2, c)) candidates.push_back({r + 1, c, 1});
            if (isClear(grid, n, r, c + 1) && isClear(grid, n, r + 1, c + 1)) {
                candidates.push_back({r, c + 1, 1});
                candidates.push_back({r, c, 0});
            }
        }

        for (auto& s : candidates) {
            if (visited[s[0]][s[1]][s[2]]) continue;
            visited[s[0]][s[1]][s[2]] = true;
            if (s[0] == n - 1 && s[1] == n - 2 && s[2] == 0) return d + 1;
            q.push({s[0], s[1], s[2], d + 1});
        }
    }
    return -1;
}

int main() {
    vector<vector<int>> g1 = {{0, 0, 0}, {0, 0, 0}, {0, 0, 0}};
    cout << minimumMoves(g1) << endl;
    vector<vector<int>> g2 = {{0, 0, 0}, {0, 0, 0}, {0, 1, 1}};
    cout << minimumMoves(g2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) | At most 2 orientations per cell, each visited once |
| Space | O(n^2) | Visited array plus the BFS queue |

> **Note**
> 
> This approach is already asymptotically optimal for this problem; the main refinement below is a small efficiency and clarity improvement, not a different complexity class.

---

## 8. Optimize the Solution

Process the BFS queue strictly layer by layer, and check whether a newly generated state IS the target the moment it is produced, returning immediately. This avoids storing a distance value in each queue entry and returns as early as possible within the correct BFS layer.

- A 3D boolean array visited[row][col][orientation] gives O(1) state lookups.
- For each state, generate valid moves: slide right/down (if the destination cells are clear), and rotate (if the OTHER two cells of the swept 2x2 block are clear).
- Check the target condition immediately when a new state is generated, returning the current layer count.

---

## 9. Optimized Solution

**python**

```python
from collections import deque


def minimum_moves(grid):
    n = len(grid)

    def is_clear(r, c):
        return 0 <= r < n and 0 <= c < n and grid[r][c] == 0

    if n - 1 == 0 and n - 2 == 0:
        return 0

    visited = {(0, 0, 0)}
    queue = deque([(0, 0, 0)])
    steps = 0

    while queue:
        steps += 1
        for _ in range(len(queue)):
            r, c, orient = queue.popleft()
            candidates = []
            if orient == 0:
                if is_clear(r, c + 2):
                    candidates.append((r, c + 1, 0))
                if is_clear(r + 1, c) and is_clear(r + 1, c + 1):
                    candidates.append((r + 1, c, 0))
                    candidates.append((r, c, 1))
            else:
                if is_clear(r + 2, c):
                    candidates.append((r + 1, c, 1))
                if is_clear(r, c + 1) and is_clear(r + 1, c + 1):
                    candidates.append((r, c + 1, 1))
                    candidates.append((r, c, 0))

            for state in candidates:
                if state in visited:
                    continue
                visited.add(state)
                if state == (n - 1, n - 2, 0):
                    return steps
                queue.append(state)

    return -1


if __name__ == "__main__":
    print(minimum_moves([[0, 0, 0], [0, 0, 0], [0, 0, 0]]))
    print(minimum_moves([[0, 0, 0], [0, 0, 0], [0, 1, 1]]))
```

**java**

```java
import java.util.*;

public class Main {
    static boolean isClear(int[][] grid, int n, int r, int c) {
        return r >= 0 && r < n && c >= 0 && c < n && grid[r][c] == 0;
    }

    static int minimumMoves(int[][] grid) {
        int n = grid.length;
        if (n - 1 == 0 && n - 2 == 0) return 0;

        boolean[][][] visited = new boolean[n][n][2];
        visited[0][0][0] = true;
        Queue<int[]> queue = new LinkedList<>();
        queue.add(new int[]{0, 0, 0});
        int steps = 0;

        while (!queue.isEmpty()) {
            steps++;
            int size = queue.size();
            for (int k = 0; k < size; k++) {
                int[] cur = queue.poll();
                int r = cur[0], c = cur[1], orient = cur[2];
                List<int[]> candidates = new ArrayList<>();

                if (orient == 0) {
                    if (isClear(grid, n, r, c + 2)) candidates.add(new int[]{r, c + 1, 0});
                    if (isClear(grid, n, r + 1, c) && isClear(grid, n, r + 1, c + 1)) {
                        candidates.add(new int[]{r + 1, c, 0});
                        candidates.add(new int[]{r, c, 1});
                    }
                } else {
                    if (isClear(grid, n, r + 2, c)) candidates.add(new int[]{r + 1, c, 1});
                    if (isClear(grid, n, r, c + 1) && isClear(grid, n, r + 1, c + 1)) {
                        candidates.add(new int[]{r, c + 1, 1});
                        candidates.add(new int[]{r, c, 0});
                    }
                }

                for (int[] s : candidates) {
                    if (visited[s[0]][s[1]][s[2]]) continue;
                    visited[s[0]][s[1]][s[2]] = true;
                    if (s[0] == n - 1 && s[1] == n - 2 && s[2] == 0) return steps;
                    queue.add(s);
                }
            }
        }
        return -1;
    }

    public static void main(String[] args) {
        System.out.println(minimumMoves(new int[][]{{0, 0, 0}, {0, 0, 0}, {0, 0, 0}}));
        System.out.println(minimumMoves(new int[][]{{0, 0, 0}, {0, 0, 0}, {0, 1, 1}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isClear(vector<vector<int>>& grid, int n, int r, int c) {
    return r >= 0 && r < n && c >= 0 && c < n && grid[r][c] == 0;
}

int minimumMoves(vector<vector<int>>& grid) {
    int n = grid.size();
    if (n - 1 == 0 && n - 2 == 0) return 0;

    vector<vector<vector<bool>>> visited(n, vector<vector<bool>>(n, vector<bool>(2, false)));
    visited[0][0][0] = true;
    queue<array<int,3>> q;
    q.push({0, 0, 0});
    int steps = 0;

    while (!q.empty()) {
        steps++;
        int size = q.size();
        for (int k = 0; k < size; k++) {
            auto cur = q.front(); q.pop();
            int r = cur[0], c = cur[1], orient = cur[2];
            vector<array<int,3>> candidates;

            if (orient == 0) {
                if (isClear(grid, n, r, c + 2)) candidates.push_back({r, c + 1, 0});
                if (isClear(grid, n, r + 1, c) && isClear(grid, n, r + 1, c + 1)) {
                    candidates.push_back({r + 1, c, 0});
                    candidates.push_back({r, c, 1});
                }
            } else {
                if (isClear(grid, n, r + 2, c)) candidates.push_back({r + 1, c, 1});
                if (isClear(grid, n, r, c + 1) && isClear(grid, n, r + 1, c + 1)) {
                    candidates.push_back({r, c + 1, 1});
                    candidates.push_back({r, c, 0});
                }
            }

            for (auto& s : candidates) {
                if (visited[s[0]][s[1]][s[2]]) continue;
                visited[s[0]][s[1]][s[2]] = true;
                if (s[0] == n - 1 && s[1] == n - 2 && s[2] == 0) return steps;
                q.push(s);
            }
        }
    }
    return -1;
}

int main() {
    vector<vector<int>> g1 = {{0, 0, 0}, {0, 0, 0}, {0, 0, 0}};
    cout << minimumMoves(g1) << endl;
    vector<vector<int>> g2 = {{0, 0, 0}, {0, 0, 0}, {0, 1, 1}};
    cout << minimumMoves(g2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, dequeue-time target check | O(n^2) | O(n^2) |
| Optimized, layer-by-layer with generation-time check | O(n^2) | O(n^2) |

---

## 11. Key Takeaways

- A multi-cell object's configuration (position plus orientation) becomes the BFS state, not just a single cell.
- A rotation that sweeps through cells needs ALL swept cells validated, not just the final destination cells.
- This state-expansion pattern (position plus an extra discrete or numeric dimension) recurs across nearly every "harder" grid BFS problem in this category.

---

## 12. Final Summary

Minimum Moves to Reach Target with Rotations is solved with BFS over (anchor position, orientation) states. Sliding moves check the destination cells, while rotation moves check the full swept 2x2 area, and the first BFS layer reaching the target orientation and position gives the minimum number of moves, all in O(n^2) time.

---

# Practice in the code editor

## Problem

In an n*n grid, there is a snake that spans 2 cells and starts moving from the top left corner at (0, 0) and (0, 1). The grid has empty cells represented by zeros and blocked cells represented by ones. The snake wants to reach the lower right corner at (n-1, n-2) and (n-1, n-1).

In one move the snake can:
- Move one cell to the right if there are no blocked cells there. This move keeps the horizontal/vertical position of the snake as it is.
- Move down one cell if there are no blocked cells there. This move keeps the horizontal/vertical position of the snake as it is.
- Rotate clockwise if it's in a horizontal position and the two cells under it are both empty. In that case the snake moves from (r, c) and (r, c+1) to (r, c) and (r+1, c).
- Rotate counterclockwise if it's in a vertical position and the two cells to its right are both empty. In that case the snake moves from (r, c) and (r+1, c) to (r, c) and (r, c+1).

Return the minimum number of moves to reach the target. If there is no way to reach the target, return -1.

The snake may never leave the grid. The target is reached only when the snake is horizontal and occupies exactly (n-1, n-2) and (n-1, n-1).

Input format: the first line contains an integer n. Each of the next n lines contains n integers (0 or 1) separated by spaces, one row of the grid.

Output format: print a single integer, the minimum number of moves, or -1 if the target cannot be reached.

## Examples

**Example 1**

```
Input:  grid = [[0,0,0,0,0,1],[1,1,0,0,1,0],[0,0,0,0,1,1],[0,0,1,0,1,0],[0,1,1,0,0,0],[0,1,1,0,0,0]]
Output: 11
```

One possible solution is [right, right, rotate clockwise, right, down, down, down, down, rotate counterclockwise, right, down]. That is 11 moves, and no shorter sequence reaches the target.
**Example 2**

```
Input:  grid = [[0,0,0],[0,0,0],[0,0,0]]
Output: 3
```

The snake starts at (0,0) and (0,1). Move right to (0,1) and (0,2), then move down twice to (2,1) and (2,2), which is the target. That is 3 moves.
**Example 3**

```
Input:  grid = [[0,0,0],[0,0,0],[0,1,1]]
Output: -1
```

The target cells (2,1) and (2,2) are blocked, so the snake can never reach them and the answer is -1.

## Constraints

- `2 <= n <= 100`
- `0 <= grid[i][j] <= 1`
- `It is guaranteed that the snake starts at empty cells`

## Hints

<details><summary>Hint 1</summary>

Represent state as (anchor row, anchor col, orientation), where the anchor is the top-left of the snake's 2 occupied cells.

</details>

<details><summary>Hint 2</summary>

A slide move (right or down) only needs the new destination cells to be clear.

</details>

<details><summary>Hint 3</summary>

A rotation needs the OTHER two cells of the swept 2x2 block to be clear too, not just the cells the snake ends up occupying.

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
    // BFS over states (row, col, orientation), where (row,col) is the
    // snake's anchor (top-left occupied cell) and orientation is
    // horizontal or vertical. Slides check the destination cells; a
    // rotation checks the OTHER two cells of the swept 2x2 area. Print
    // the min moves to reach (n-1, n-2) horizontal, or -1.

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
        // BFS over states (row, col, orientation), where (row,col) is the
        // snake's anchor (top-left occupied cell) and orientation is
        // horizontal or vertical. Slides check the destination cells; a
        // rotation checks the OTHER two cells of the swept 2x2 area. Print
        // the min moves to reach (n-1, n-2) horizontal, or -1.
    }
}

```

**python**

```python
def main():
    n = int(input())
    grid = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # BFS over states (row, col, orientation), where (row,col) is the
    # snake's anchor (top-left occupied cell) and orientation is
    # horizontal or vertical. Slides check the destination cells; a
    # rotation checks the OTHER two cells of the swept 2x2 area. Print
    # the min moves to reach (n-1, n-2) horizontal, or -1.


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
// BFS over states (row, col, orientation), where (row,col) is the
// snake's anchor (top-left occupied cell) and orientation is
// horizontal or vertical. Slides check the destination cells; a
// rotation checks the OTHER two cells of the swept 2x2 area. Print
// the min moves to reach (n-1, n-2) horizontal, or -1.

```

## Sample test cases

**Test 1**

Input:

```
3
0 0 0
0 0 0
0 0 0
```

Expected output:

```
3
```
**Test 2**

Input:

```
3
0 0 0
0 0 0
0 1 1
```

Expected output:

```
-1
```
**Test 3**

Input:

```
6
0 0 0 0 0 1
1 1 0 0 1 0
0 0 0 0 1 1
0 0 1 0 1 0
0 1 1 0 0 0
0 1 1 0 0 0
```

Expected output:

```
11
```

