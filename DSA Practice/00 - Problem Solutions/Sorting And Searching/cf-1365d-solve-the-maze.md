# Solve The Maze

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: graph-theory, greedy, grid · Category: Sorting And Searching

> Determine whether empty cells can be turned into walls so every good person reaches the exit while no bad person does, by walling the neighbors of bad people and searching once from the exit.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1365d-solve-the-maze  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1365d-solve-the-maze

## Problem Statement

You are given a grid maze with empty cells, walls, good people, and bad people. The only exit is at the grid's bottom right corner. A person can move between 2 cells that share a side, as long as neither cell is a wall. You may turn any number of empty cells into walls, but cells already containing a good or bad person can never be turned into walls, though people may still freely move through them. Determine whether some choice of walls exists so that every good person can reach the exit while no bad person ever can.

![Turning some empty cells into walls, without ever blocking a person's own cell, must let every good person reach the exit while blocking every bad person from it.](../images/cf-1365d-solve-the-maze/1786397359727-250697999.png)

*Turning some empty cells into walls, without ever blocking a person's own cell, must let every good person reach the exit while blocking every bad person from it.*

| Field | Detail |
|---|---|
| Problem Summary | Decide whether empty cells can be turned into walls so every good person reaches the exit and no bad person does. |
| Input | The grid's dimensions, followed by the grid itself, marking empty cells, walls, good people, and bad people. |
| Output | Whether such a wall placement exists, for each given grid. |
| Constraints | The grid can be large enough that testing every possible combination of new walls directly is far too slow. |
| Requirements | Cells already containing a good or bad person can never become walls, and the exit cell itself must always remain reachable in principle. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy maximal blocking followed by verification search, recognizing that walling every empty cell adjacent to a bad person is always the single best possible wall placement, then simply checking reachability once from the exit. |
| Difficulty | Advanced |
| Tags | Graph Theory (BFS/DFS), Greedy, Grid |
| Interview Focus | Recognizing that a constraint satisfaction question over many possible configurations often reduces to checking 1 single, provably optimal configuration, rather than searching over every alternative. |

---

## Understand the Problem

Since walls can only ever be placed on empty cells, and every bad person must be completely prevented from reaching the exit, the most effective way to restrict a bad person's movement is to wall off every empty cell immediately touching them, since leaving any such cell open only ever gives that bad person more freedom to move, never less. This single, maximally restrictive wall placement is always at least as good for blocking bad people as any other possible choice, while also being the least restrictive possible choice for every good person, since no other empty cell is ever touched.

> **A Simple Way to Picture This**
> 
> Picture drawing a tight fence around every bad person, using only the empty ground immediately around them, and then checking whether the good people can still find their way to the exit through whatever ground remains open.

---

## Understand with Examples

### Example: a bad person far from the exit

In a grid where a bad person sits away from the exit with several empty cells surrounding them, walling off exactly those empty neighboring cells traps the bad person within a small pocket, while the good person elsewhere and the exit remain connected through the rest of the grid, allowing the answer to be yes.

![Walling every empty cell immediately around a bad person traps them, while leaving the rest of the grid, including any good person's path to the exit, untouched.](../images/cf-1365d-solve-the-maze/1786397362053-280729440.png)

*Walling every empty cell immediately around a bad person traps them, while leaving the rest of the grid, including any good person's path to the exit, untouched.*

### Example: a bad person directly beside the exit

If a bad person sits in a cell sharing a side with the exit itself, no wall can ever separate them, since the exit cell must remain open for anyone to escape through it at all, and the bad person's own cell can never become a wall, making the answer no regardless of anything else in the grid.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: only empty cells can ever become walls, and a person's own cell always remains walkable by anyone passing through it.  
>   
> Observation 2: walling an empty cell next to a bad person only ever restricts that bad person, and can only ever hurt a good person's options, never help them, so there is never a reason to wall an empty cell that is not adjacent to some bad person.  
>   
> Observation 3: the exit cell itself can never be turned into a wall, since it must remain open for anyone to actually escape through it.  
>   
> Observation 4: walling every empty cell adjacent to a bad person, except the exit cell, is therefore always the single most effective and least harmful wall placement possible.  
>   
> Observation 5: after applying this placement, a single search outward from the exit over whatever remains open determines whether every good person is reachable and no bad person is.

![Walling every empty cell next to a bad person, except the exit, and then searching once from the exit, correctly determines whether the goal is achievable.](../images/cf-1365d-solve-the-maze/1786397363940-237167626.png)

*Walling every empty cell next to a bad person, except the exit, and then searching once from the exit, correctly determines whether the goal is achievable.*

This turns the problem into 1 pass to place walls, followed by 1 search from the exit.

---

## Brute Force Solution

A brute force approach might try every possible combination of turning empty cells into walls, and for each combination, check whether every good person can still reach the exit while no bad person can.

### Step by step algorithm

- Consider every possible subset of empty cells to turn into walls.
- For each subset, build the resulting grid and search from the exit over every cell that is not a wall.
- Check whether every good person is reachable from the exit in this search.
- Check whether every bad person is not reachable from the exit in this search.
- Report success if some subset satisfies both conditions, or failure if none do.

![Trying every possible combination of new walls repeats work that walling exactly the neighbors of bad people would avoid entirely.](../images/cf-1365d-solve-the-maze/1786397365655-946989753.png)

*Trying every possible combination of new walls repeats work that walling exactly the neighbors of bad people would avoid entirely.*

**python**

```python
def brute_force(grid):
    from itertools import product
    from collections import deque

    n, m = len(grid), len(grid[0])
    empties = [(x, y) for x in range(n) for y in range(m) if grid[x][y] == '.']
    ex, ey = n - 1, m - 1

    def neighbors(x, y):
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < n and 0 <= ny < m:
                yield nx, ny

    for choice in product([0, 1], repeat=len(empties)):
        g = [list(row) for row in grid]
        for (x, y), pick in zip(empties, choice):
            if pick and not (x == ex and y == ey):
                g[x][y] = '#'
        if g[ex][ey] == '#':
            continue

        visited = [[False] * m for _ in range(n)]
        dq = deque([(ex, ey)])
        visited[ex][ey] = True
        while dq:
            cx, cy = dq.popleft()
            for nx, ny in neighbors(cx, cy):
                if not visited[nx][ny] and g[nx][ny] != '#':
                    visited[nx][ny] = True
                    dq.append((nx, ny))

        ok = True
        for x in range(n):
            for y in range(m):
                if grid[x][y] == 'G' and not visited[x][y]:
                    ok = False
                if grid[x][y] == 'B' and visited[x][y]:
                    ok = False
        if ok:
            return True

    return False
```

**java**

```java
static boolean bruteForce(char[][] grid) {
    // Try every possible combination of new walls directly,
    // far too slow once the grid grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(vector<string>& grid) {
    // Try every possible combination of new walls directly,
    // far too slow once the grid grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

### Why the code is written this way

- Every possible combination of new walls is tried directly, guaranteeing correctness by exhaustive search.
- Rechecking reachability for every combination matches the problem's own requirement exactly.
- This approach works correctly on tiny grids, but the number of possible wall combinations grows explosively as the grid grows.

---

## Analyze the Brute Force

Trying every possible combination of new walls means the total work grows exponentially with the number of empty cells, which becomes utterly impractical well before the given limits are reached, especially since a single, provably optimal wall placement, built directly from where the bad people are, already determines the answer without any further search over alternatives.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of the number of empty cells, times the cost of 1 search).  
> Space: O(grid size), for tracking a wall configuration.

This motivates walling exactly the empty neighbors of bad people, then verifying with a single search from the exit.

---

## Optimize the Solution

Turn every empty cell adjacent to a bad person into a wall, except the exit cell itself, which must always stay open. Then, starting from the exit, search outward over every cell that is not a wall, and check that every good person is included in this search while no bad person is.

![Walling the empty neighbors of bad people once, then searching from the exit a single time, replaces trying every possible wall combination.](../images/cf-1365d-solve-the-maze/1786397367336-548190995.png)

*Walling the empty neighbors of bad people once, then searching from the exit a single time, replaces trying every possible wall combination.*

- Scan the grid once, and for every bad person found, turn each of their empty neighboring cells into a wall, skipping the exit cell if it happens to be 1 of them.
- If the exit cell itself is now a wall or was originally a bad person's own cell, immediately report failure.
- Starting from the exit cell, search outward over every neighboring cell that is not a wall, marking each one visited.
- Check that every good person's cell was marked visited during this search.
- Check that no bad person's cell was marked visited during this search, and report success only if both checks pass.

---

## Optimized Solution

### Dry run for a small grid with 1 good person and 1 bad person

With a good person in the top left corner, a bad person in the top right corner, and empty cells elsewhere in a 3 by 3 grid, walling the bad person's empty neighboring cells isolates them from the rest of the grid, while a search from the bottom right exit still reaches the good person through the remaining open cells, correctly reporting success.

### Why This Works

Since walling an empty cell can only ever restrict movement, never expand it, walling every empty neighbor of every bad person is always the most effective possible restriction on where bad people can go, while simultaneously being the least restrictive possible choice for everyone else, because no cell that is not touching a bad person is ever affected, so if this single best possible placement still fails to satisfy every condition, no other, strictly less restrictive placement targeting bad people could ever succeed either.

### Code walkthrough

**python**

```python
from collections import deque

def solve(grid):
    n, m = len(grid), len(grid[0])
    g = [list(row) for row in grid]
    ex, ey = n - 1, m - 1

    def neighbors(x, y):
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < n and 0 <= ny < m:
                yield nx, ny

    for x in range(n):
        for y in range(m):
            if g[x][y] == 'B':
                for nx, ny in neighbors(x, y):
                    if g[nx][ny] == '.' and not (nx == ex and ny == ey):
                        g[nx][ny] = '#'

    if g[ex][ey] == '#':
        return False

    visited = [[False] * m for _ in range(n)]
    dq = deque([(ex, ey)])
    visited[ex][ey] = True
    while dq:
        x, y = dq.popleft()
        for nx, ny in neighbors(x, y):
            if not visited[nx][ny] and g[nx][ny] != '#':
                visited[nx][ny] = True
                dq.append((nx, ny))

    for x in range(n):
        for y in range(m):
            if grid[x][y] == 'G' and not visited[x][y]:
                return False
            if grid[x][y] == 'B' and visited[x][y]:
                return False

    return True
```

**java**

```java
static boolean solve(char[][] grid) {
    int n = grid.length, m = grid[0].length;
    char[][] g = new char[n][];
    for (int i = 0; i < n; i++) g[i] = grid[i].clone();
    int ex = n - 1, ey = m - 1;
    int[] dx = {1, -1, 0, 0}, dy = {0, 0, 1, -1};

    for (int x = 0; x < n; x++) {
        for (int y = 0; y < m; y++) {
            if (g[x][y] == 'B') {
                for (int d = 0; d < 4; d++) {
                    int nx = x + dx[d], ny = y + dy[d];
                    if (nx >= 0 && nx < n && ny >= 0 && ny < m && g[nx][ny] == '.' && !(nx == ex && ny == ey)) {
                        g[nx][ny] = '#';
                    }
                }
            }
        }
    }

    if (g[ex][ey] == '#') return false;

    boolean[][] visited = new boolean[n][m];
    Deque<int[]> queue = new ArrayDeque<>();
    queue.add(new int[]{ex, ey});
    visited[ex][ey] = true;
    while (!queue.isEmpty()) {
        int[] cur = queue.poll();
        for (int d = 0; d < 4; d++) {
            int nx = cur[0] + dx[d], ny = cur[1] + dy[d];
            if (nx >= 0 && nx < n && ny >= 0 && ny < m && !visited[nx][ny] && g[nx][ny] != '#') {
                visited[nx][ny] = true;
                queue.add(new int[]{nx, ny});
            }
        }
    }

    for (int x = 0; x < n; x++) {
        for (int y = 0; y < m; y++) {
            if (grid[x][y] == 'G' && !visited[x][y]) return false;
            if (grid[x][y] == 'B' && visited[x][y]) return false;
        }
    }
    return true;
}
```

**cpp**

```cpp
bool solve(vector<string> grid) {
    int n = grid.size(), m = grid[0].size();
    vector<string> g = grid;
    int ex = n - 1, ey = m - 1;
    int dx[] = {1, -1, 0, 0}, dy[] = {0, 0, 1, -1};

    for (int x = 0; x < n; x++) {
        for (int y = 0; y < m; y++) {
            if (g[x][y] == 'B') {
                for (int d = 0; d < 4; d++) {
                    int nx = x + dx[d], ny = y + dy[d];
                    if (nx >= 0 && nx < n && ny >= 0 && ny < m && g[nx][ny] == '.' && !(nx == ex && ny == ey)) {
                        g[nx][ny] = '#';
                    }
                }
            }
        }
    }

    if (g[ex][ey] == '#') return false;

    vector<vector<bool>> visited(n, vector<bool>(m, false));
    queue<pair<int,int>> q;
    q.push({ex, ey});
    visited[ex][ey] = true;
    while (!q.empty()) {
        auto [x, y] = q.front(); q.pop();
        for (int d = 0; d < 4; d++) {
            int nx = x + dx[d], ny = y + dy[d];
            if (nx >= 0 && nx < n && ny >= 0 && ny < m && !visited[nx][ny] && g[nx][ny] != '#') {
                visited[nx][ny] = true;
                q.push({nx, ny});
            }
        }
    }

    for (int x = 0; x < n; x++) {
        for (int y = 0; y < m; y++) {
            if (grid[x][y] == 'G' && !visited[x][y]) return false;
            if (grid[x][y] == 'B' && visited[x][y]) return false;
        }
    }
    return true;
}
```

---

## Further Optimization (If Possible)

Since walling the neighbors of bad people takes time proportional to the grid size, and the search from the exit also takes time proportional to the grid size, this approach already runs in linear time relative to the number of cells, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every cell must be examined at least once to determine whether it holds a bad person or needs to be visited during the search, so no approach can skip fewer than 1 full pass over the grid.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every wall combination) | O(2 to the power of the number of empty cells) | O(grid size) | Correct only on tiny grids, utterly infeasible otherwise. |
| Wall bad neighbors, search once from exit | O(grid size) | O(grid size), for the visited tracking | The expected and correct approach, exploiting the single optimal wall placement. |

---

## Key Takeaways

The core idea is that when a wall placement can only ever restrict movement, the single most restrictive placement targeting exactly the entities that need blocking is always at least as good as any other choice, reducing an exponential search to 1 direct construction followed by 1 verification search.

### Common Mistakes

- Accidentally walling the exit cell itself when it happens to be adjacent to a bad person, instead of leaving it open and letting the reachability check correctly fail.
- Forgetting that people can move freely through cells containing other people, and only walls actually block movement.
- Walling cells not adjacent to any bad person, unnecessarily restricting good people without any benefit.
- Searching from a good person's cell instead of from the exit, missing cases where multiple good people need to be checked at once.

### Edge Cases

| Case | Detail |
|---|---|
| A bad person directly adjacent to the exit | Correctly results in failure, since the exit cannot be walled and the bad person's own cell cannot be walled either. |
| No bad people in the grid at all | Correctly reduces to simply checking that every good person can reach the exit through the unmodified grid. |
| No good people in the grid at all | Correctly succeeds automatically, as long as no bad person can reach the exit. |
| A good person and a bad person sharing no empty cells between them | Correctly handled, since the wall placement only ever affects cells actually adjacent to a bad person. |

### Interview Tips

This problem rewards recognizing that a constraint satisfaction question over exponentially many configurations can often be answered by checking just 1 provably optimal configuration. Clearly explaining why walling exactly the neighbors of the entities needing restriction is never worse than any other placement demonstrates a strong grasp of greedy optimality arguments in graph based problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were multiple exits instead of just 1, think about how the same wall placement idea would still apply, but the verification search would need to start from every exit at once.  
>   
> If they say what if good and bad people could also move diagonally, think about how the neighbor definition used throughout this approach would simply need to include diagonal directions.  
>   
> If they say can you also report which walls to build, not just whether it is possible, think about how the walled cells identified during construction already answer that directly.

### Interview Follow up Questions

- How would this approach change if there were multiple exit cells instead of just 1?
- How would you adapt this approach if movement were also allowed diagonally?
- What would change if good and bad people needed to reach different, separate destinations instead of a shared exit?
- How would you also report the exact set of walls built, not just whether a valid placement exists?

### Pattern Connections

- Greedy maximal restriction, a recurring technique whenever a modification can only ever narrow down options, making the most extreme valid modification always at least as good as any partial one.
- Multi-source and single-source breadth first search over a grid, a foundational pattern across many grid connectivity and reachability problems.
- Reducing an exponential search to a single verification check, a widely applicable strategy whenever 1 configuration can be proven optimal ahead of time.

> **Complexity Summary**
> 
> The wall bad neighbors, search once from exit approach runs in O(grid size) time, using O(grid size) space for the visited tracking.

---

## Final Summary

- Pattern: greedy maximal blocking followed by a single verification search.
- Core Idea: walling every empty cell adjacent to a bad person, except the exit, is always the single best possible wall placement.
- Time: O(grid size), from 1 pass to place walls and 1 search from the exit.
- Space: O(grid size), for the visited tracking during the search.
- Most Important Observation: a wall placement can only ever restrict movement, so the most restrictive valid choice is never worse than any other.
- Interview Difficulty: advanced, a rewarding exercise in greedy optimality arguments over grid connectivity.
- One line memory trick: wall the empty neighbors of every bad person, except the exit, then search once from the exit.

---

# Practice in the code editor

## Problem

Vivek has a maze that can be represented as an n x m grid. Each cell contains one of the following:
- '.' an empty cell
- '#' a wall
- 'G' a good person
- 'B' a bad person

The only escape from the maze is the cell (n, m), the bottom right cell. A person can move to a cell only if it shares a side with their current cell and does not contain a wall.

Vivek wants to block some of the empty cells by turning them into walls, so that all the good people are able to escape while none of the bad people are able to. A cell that initially contains 'G' or 'B' cannot be blocked and can be walked through by anyone.

Determine whether there is a way to turn some (zero or more) empty cells into walls so that both conditions hold. It is guaranteed that the cell (n, m) is empty, and Vivek may also block that cell (which is useful when there are no good people at all).

Notes:
- If a bad person stands next to a good person, the answer is No, because the bad person could follow the good person's path.
- If there are no good people, the answer is always Yes (block the exit).

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains two integers n and m. Each of the next n lines contains a string of m characters describing one row of the maze.

Output format:
For each test case print Yes if such a placement of walls exists and No otherwise, each on its own line.

## Examples

**Example 1**

```
Input:  grid = ["G.B","...","..."]
Output: Yes
```

Turn cells (1,2) and (2,3) into walls. The bad person at (1,3) is then surrounded by walls and the border, while the good person walks (1,1) -> (2,1) -> (3,1) -> (3,2) -> (3,3) and escapes.
**Example 2**

```
Input:  grid = ["G.","B."]
Output: No
```

The bad person at (2,1) is right next to the exit (2,2). The only way to stop him is to block the exit, but then the good person cannot escape either.
**Example 3**

```
Input:  grid = ["G.B","...",".B."]
Output: No
```

The bad person at (3,2) is adjacent to the exit (3,3), so the exit must be blocked, and then the good person cannot escape.

## Constraints

- `1 <= t <= 100`
- `1 <= n, m <= 50`
- `Each grid character is '.', '#', 'G' or 'B'`
- `The cell (n, m) is empty`

## Hints

<details><summary>Hint 1</summary>

Only empty cells can become walls, and people can freely pass through each other's cells.

</details>

<details><summary>Hint 2</summary>

Walling every empty cell adjacent to a bad person, except the exit, is always the most effective placement.

</details>

<details><summary>Hint 3</summary>

Search once from the exit and check every good person is reached while no bad person is.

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
        int n, m;
        cin >> n >> m;
        vector<string> grid(n);
        for (auto &row : grid) cin >> row;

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
            int n = sc.nextInt(), m = sc.nextInt();
            String[] grid = new String[n];
            for (int i = 0; i < n; i++) grid[i] = sc.next();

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
        n, m = map(int, input().split())
        grid = [input() for _ in range(n)]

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
  const [n, m] = lines[idx++].split(' ').map(Number);
  const grid = [];
  for (let i = 0; i < n; i++) grid.push(lines[idx++]);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
3 3
G.B
...
...
```

Expected output:

```
Yes
```

