# Igor and his way to work

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: graph-theory, bfs, shortest-paths · Category: Graph Theory Bfs Dfs

> Determine whether a path with at most 2 turns exists between two grid cells while avoiding blocked cells, using a zero-one BFS over an expanded position-and-direction state space.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-793b-igor-and-his-way-to-work  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-793b-igor-and-his-way-to-work

## Problem Statement

A grid of a given number of rows and columns represents a city, with some cells blocked by road works and 2 special cells marking a starting home location and a destination office location. Movement is allowed 1 step at a time in any of the 4 cardinal directions, and a turn occurs whenever the direction of movement changes. Determine whether a path exists from the home to the office that avoids every blocked cell and makes no more than 2 turns in total.

![A valid path may move freely in a chosen direction, but is allowed to change that direction at most 2 times before reaching the destination.](../images/cf-793b-igor-and-his-way-to-work/1786340917023-393778813.png)

*A valid path may move freely in a chosen direction, but is allowed to change that direction at most 2 times before reaching the destination.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a path with at most 2 turns exists between 2 marked cells on a grid, avoiding blocked cells. |
| Input | The grid dimensions and the grid itself, marking empty cells, blocked cells, the home, and the office. |
| Output | Yes if a valid path exists, No otherwise. |
| Constraints | Grid dimensions up to 1000 rows and 1000 columns, with the home and office cells each appearing exactly once. |
| Requirements | The path must avoid every blocked cell entirely and must not exceed 2 total direction changes from start to finish. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | State expanded breadth first search using zero one edge weights, treating a state as a grid cell combined with the current movement direction and the number of turns used so far, where continuing straight costs nothing and turning costs exactly 1. |
| Difficulty | Intermediate |
| Tags | Graph Theory, BFS, Shortest Paths |
| Interview Focus | Recognizing that the number of turns used behaves exactly like an edge weight in a shortest path problem, where moving straight in the current direction costs 0 and switching to a new direction costs 1, letting a specialized breadth first search efficiently compute the minimum number of turns needed to reach every reachable state. |

---

## Understand the Problem

Since a turn only happens when the direction of movement changes, the total number of turns along any path depends entirely on how many distinct straight segments that path is broken into. Treating each combination of a grid cell and a current movement direction as a distinct state, moving 1 step further in the same direction never increases the turn count, while switching to move in a new direction increases the turn count by exactly 1. This structure is exactly analogous to a shortest path problem where some edges have a cost of 0 and others have a cost of 1, letting a specialized breadth first search efficiently compute the minimum number of turns needed to reach every reachable state, and then simply checking whether the office can be reached in any direction using 2 or fewer total turns.

> **A Simple Way to Picture This**
> 
> Picture every step either being a free continuation in the same direction or a costly pivot that uses up 1 of only 2 available turns. The question then becomes whether the office can be reached before running out of pivots, which is naturally answered by exploring cheaper options, meaning smaller turn counts, before more expensive ones.

---

## Understand with Examples

### Example: a 5 by 5 grid with a clear path requiring exactly 2 turns

Starting from home and moving straight down encounters no obstacles until reaching a row that allows a turn to the right, followed by continuing straight until a 2nd turn allows moving downward directly onto the office cell. Since this path uses exactly 2 turns and never crosses a blocked cell, it is a valid path, correctly giving a positive answer.

![A valid path breaks into at most 3 straight segments, joined by at most 2 direction changes, while never crossing a blocked cell.](../images/cf-793b-igor-and-his-way-to-work/1786340918953-494899075.png)

*A valid path breaks into at most 3 straight segments, joined by at most 2 direction changes, while never crossing a blocked cell.*

### Example: a 5 by 5 grid where every valid path requires more than 2 turns

Every possible route between the home and the office in this particular layout is forced to weave around blocked cells in a way that inherently requires at least 4 separate direction changes, exceeding the allowed limit of 2, correctly giving a negative answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a state consisting of a grid cell and a current movement direction fully captures everything needed to determine future movement costs, since only continuing straight or turning matters going forward.  
>   
> Observation 2: continuing to move in the same direction from a given state never increases the turn count, making it a 0 cost transition.  
>   
> Observation 3: switching to a different direction while remaining at the same cell always increases the turn count by exactly 1, making it a cost 1 transition.  
>   
> Observation 4: since transition costs are only ever 0 or 1, a specialized double ended queue based breadth first search can efficiently compute the minimum number of turns needed to reach every state, processing cheaper transitions before more expensive ones.  
>   
> Observation 5: the final answer is determined by checking whether the office cell can be reached, in any of the 4 possible directions, using a minimum turn count of 2 or fewer.

![Processing zero cost transitions before cost 1 transitions, using a double ended queue, efficiently computes the minimum turns needed to reach every reachable state.](../images/cf-793b-igor-and-his-way-to-work/1786340920522-729525441.png)

*Processing zero cost transitions before cost 1 transitions, using a double ended queue, efficiently computes the minimum turns needed to reach every reachable state.*

This turns the problem into a specialized shortest path search over an expanded state space, tracking both position and current direction, where the accumulated cost directly represents the number of turns used so far.

---

## Brute Force Solution

A more roundabout way to solve this is to explore every possible path using a standard search that explicitly branches into all 4 directions at every single step, tracking the exact sequence of directions taken so far to determine the turn count.

### Step by step algorithm

- Starting from the home cell, explore every possible sequence of moves using a standard search such as depth first search.
- At every step, track the full history of directions used so far to determine how many turns have occurred.
- Prune any branch that already exceeds 2 turns or revisits a blocked cell.
- Report success as soon as the office cell is reached within the allowed turn limit.

![Exploring every possible path while tracking the full move history works correctly but revisits the same cell and direction combinations repeatedly, leading to excessive redundant work on larger grids.](../images/cf-793b-igor-and-his-way-to-work/1786340922317-437385802.png)

*Exploring every possible path while tracking the full move history works correctly but revisits the same cell and direction combinations repeatedly, leading to excessive redundant work on larger grids.*

**python**

```python
def brute_force(n, m, grid, sr, sc, tr, tc):
    dirs = [(-1, 0), (1, 0), (0, -1), (0, 1)]
    visited = set()

    def dfs(r, c, d, turns):
        if (r, c) == (tr, tc):
            return True
        state = (r, c, d, turns)
        if state in visited:
            return False
        visited.add(state)
        dr, dc = dirs[d]
        nr, nc = r + dr, c + dc
        if 0 <= nr < n and 0 <= nc < m and grid[nr][nc] != '*':
            if dfs(nr, nc, d, turns):
                return True
        if turns < 2:
            for nd in range(4):
                if nd != d and dfs(r, c, nd, turns + 1):
                    return True
        return False

    for d in range(4):
        if dfs(sr, sc, d, 0):
            return "YES"
    return "NO"
```

**java**

```java
static String bruteForce(int n, int m, char[][] grid, int sr, int sc, int tr, int tc) {
    // Explore every possible path with a standard recursive
    // search, tracking the full turn history at each step.
    // Omitted here for brevity, mirrors the approach above.
    return "NO";
}
```

**cpp**

```cpp
string bruteForce(int n, int m, vector<string>& grid, int sr, int sc, int tr, int tc) {
    // Explore every possible path with a standard recursive
    // search, tracking the full turn history at each step.
    // Omitted here for brevity, mirrors the approach above.
    return "NO";
}
```

### Why the code is written this way

- Every possible direction is explored recursively from every reachable state.
- A visited set prevents revisiting the exact same cell, direction, and turn count combination.
- The search stops immediately and reports success as soon as the office cell is reached within the turn limit.

---

## Analyze the Brute Force

This method is correct, and with proper memoization of visited states it can actually run reasonably efficiently, but a plain depth first search without careful ordering does not guarantee finding the state with the minimum turn count first, and can perform unnecessary redundant exploration compared to a properly ordered shortest path search.

> **Time and Space Complexity**
> 
> Time: O(grid cell count times direction count times turn limit), similar in magnitude to the optimized approach but without guaranteed minimal exploration ordering.  
> Space: O(grid cell count times direction count times turn limit) for the visited state tracking.

Since the turn count behaves exactly like an edge weight in a shortest path problem, a specialized double ended queue based search naturally processes states in the correct minimal cost order, avoiding any need for careful pruning logic.

---

## Optimize the Solution

Treat every combination of grid cell and current movement direction as a distinct state, and use a double ended queue based search where continuing straight is a 0 cost transition placed at the front of the queue, and turning to a new direction is a cost 1 transition placed at the back, efficiently computing the minimum turns needed to reach every state.

- Initialize the search from the home cell in every one of the 4 possible starting directions, each with a turn count of 0.
- When processing a state, attempt to continue moving straight in the current direction, updating that neighboring state's turn count if a lower value is found, and placing it at the front of the queue.
- Also attempt turning to each of the other 3 directions while staying at the same cell, updating those states with 1 additional turn, and placing them at the back of the queue.
- After processing every reachable state, check whether the office cell was reached in any direction with a turn count of 2 or fewer.

---

## Optimized Solution

### Dry run for a small grid with a clear straight then turn then straight path

Starting at the home cell in the downward direction, the search first extends as far as possible straight down at 0 additional cost, then processes a turn to the rightward direction at a cost of 1, extends straight in that new direction at no further cost, then processes a final turn downward at a cost of 2, landing directly on the office cell. Since the search always processes lower cost states before higher cost ones, this correctly finds the office reachable with exactly 2 turns, giving a positive answer.

### Why This Works

Since continuing in the same direction never increases the turn count while switching direction always increases it by exactly 1, this problem is structurally identical to a shortest path problem with only 0 and 1 valued edge weights. A double ended queue based search, placing 0 cost transitions at the front and 1 cost transitions at the back, guarantees that every state is first reached with its true minimum possible turn count, exactly mirroring how such specialized searches correctly solve any shortest path problem restricted to these 2 specific edge weights.

![Placing 0 cost transitions at the front and 1 cost transitions at the back of the queue guarantees every state is reached with its true minimum turn count.](../images/cf-793b-igor-and-his-way-to-work/1786340924054-179000617.png)

*Placing 0 cost transitions at the front and 1 cost transitions at the back of the queue guarantees every state is reached with its true minimum turn count.*

### Code walkthrough

**python**

```python
from collections import deque

def solve(n, m, grid, sr, sc, tr, tc):
    dirs = [(-1, 0), (1, 0), (0, -1), (0, 1)]
    INF = float('inf')
    dist = [[[INF] * 4 for _ in range(m)] for _ in range(n)]
    dq = deque()
    for d in range(4):
        dist[sr][sc][d] = 0
        dq.append((sr, sc, d))

    while dq:
        r, c, d = dq.popleft()
        cur = dist[r][c][d]
        dr, dc = dirs[d]
        nr, nc = r + dr, c + dc
        if 0 <= nr < n and 0 <= nc < m and grid[nr][nc] != '*' and dist[nr][nc][d] > cur:
            dist[nr][nc][d] = cur
            dq.appendleft((nr, nc, d))
        for nd in range(4):
            if nd != d and cur + 1 <= 2 and dist[r][c][nd] > cur + 1:
                dist[r][c][nd] = cur + 1
                dq.append((r, c, nd))

    best = min(dist[tr][tc][d] for d in range(4))
    return "YES" if best <= 2 else "NO"
```

**java**

```java
static String solve(int n, int m, char[][] grid, int sr, int sc, int tr, int tc) {
    int[][] dirs = {{-1,0},{1,0},{0,-1},{0,1}};
    int[][][] dist = new int[n][m][4];
    for (int[][] row : dist) for (int[] cell : row) Arrays.fill(cell, Integer.MAX_VALUE);
    Deque<int[]> dq = new ArrayDeque<>();
    for (int d = 0; d < 4; d++) {
        dist[sr][sc][d] = 0;
        dq.addLast(new int[]{sr, sc, d});
    }
    while (!dq.isEmpty()) {
        int[] cur = dq.pollFirst();
        int r = cur[0], c = cur[1], d = cur[2];
        int val = dist[r][c][d];
        int nr = r + dirs[d][0], nc = c + dirs[d][1];
        if (nr >= 0 && nr < n && nc >= 0 && nc < m && grid[nr][nc] != '*' && dist[nr][nc][d] > val) {
            dist[nr][nc][d] = val;
            dq.addFirst(new int[]{nr, nc, d});
        }
        for (int nd = 0; nd < 4; nd++) {
            if (nd != d && val + 1 <= 2 && dist[r][c][nd] > val + 1) {
                dist[r][c][nd] = val + 1;
                dq.addLast(new int[]{r, c, nd});
            }
        }
    }
    int best = Integer.MAX_VALUE;
    for (int d = 0; d < 4; d++) best = Math.min(best, dist[tr][tc][d]);
    return best <= 2 ? "YES" : "NO";
}
```

**cpp**

```cpp
string solve(int n, int m, vector<string>& grid, int sr, int sc, int tr, int tc) {
    int dr[] = {-1, 1, 0, 0}, dc[] = {0, 0, -1, 1};
    vector<vector<array<int,4>>> dist(n, vector<array<int,4>>(m, {1e9,1e9,1e9,1e9}));
    deque<array<int,3>> dq;
    for (int d = 0; d < 4; d++) {
        dist[sr][sc][d] = 0;
        dq.push_back({sr, sc, d});
    }
    while (!dq.empty()) {
        auto [r, c, d] = dq.front(); dq.pop_front();
        int val = dist[r][c][d];
        int nr = r + dr[d], nc = c + dc[d];
        if (nr >= 0 && nr < n && nc >= 0 && nc < m && grid[nr][nc] != '*' && dist[nr][nc][d] > val) {
            dist[nr][nc][d] = val;
            dq.push_front({nr, nc, d});
        }
        for (int nd = 0; nd < 4; nd++) {
            if (nd != d && val + 1 <= 2 && dist[r][c][nd] > val + 1) {
                dist[r][c][nd] = val + 1;
                dq.push_back({r, c, nd});
            }
        }
    }
    int best = 1e9;
    for (int d = 0; d < 4; d++) best = min(best, dist[tr][tc][d]);
    return best <= 2 ? "YES" : "NO";
}
```

---

## Further Optimization (If Possible)

Since every one of the grid cell and direction states is processed only a constant number of times, and each processing step performs only a constant amount of work checking the 1 straight move and up to 3 possible turns, this approach already runs in time directly proportional to the total number of grid cells, matching the theoretical lower bound since every reachable cell must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the expanded state space correctly captures both position and direction, the specialized double ended queue search is already the simplest and fastest possible way to find the true minimum turn count.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (unordered search with turn history tracking) | O(grid cell count times direction count times turn limit) | O(grid cell count times direction count times turn limit) | Correct but lacks guaranteed minimal cost exploration ordering. |
| Optimized (double ended queue state search) | O(grid cell count) | O(grid cell count) | The expected answer, correctly exploiting the 0 and 1 valued transition costs. |

---

## Key Takeaways

The core idea is that treating turns as edge weights of exactly 0 or 1 within an expanded state space, tracking both position and current direction, reduces this pathfinding problem to a specialized shortest path search solvable efficiently with a double ended queue.

### Common Mistakes

- Forgetting to track the current movement direction as part of the state, which is essential for correctly determining future turn costs.
- Using a plain queue instead of a double ended queue, losing the guarantee that cheaper transitions are always processed before more expensive ones.
- Forgetting to check the office cell across all 4 possible arrival directions before concluding no valid path exists.
- Allowing the turn count to exceed the allowed limit during exploration instead of pruning those transitions early.

### Edge Cases

| Case | Detail |
|---|---|
| The home and office cells are directly adjacent or aligned in a straight line | Correctly requires 0 turns, found immediately during the initial straight line exploration. |
| A path exists but requires exactly 2 turns | Correctly found, since the search explores up to and including the full allowed turn limit. |
| Every possible path requires more than 2 turns | Correctly identified as impossible once no state at the office cell has a turn count of 2 or fewer. |
| A grid heavily obstructed by blocked cells | Correctly handled, since blocked cells are simply never expanded into during the search. |

### Interview Tips

This problem rewards recognizing that a constrained movement rule, limited turns, can be modeled directly as an edge weight within an expanded state space, transforming a seemingly complex path counting question into a standard shortest path problem. Clearly explaining why a double ended queue correctly handles this specific mix of 0 and 1 valued transition costs demonstrates a solid grasp of specialized shortest path techniques.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the turn limit were much larger or unrestricted, think about how the expanded state space would simplify back down to standard plain breadth first search over just position and direction, without needing the turn count dimension at all.  
>   
> If they say can you solve this without expanding the state space by direction, think about how the minimum turn count genuinely depends on the approach direction, making this dimension essential to the state.  
>   
> If they say what if some cells had different movement costs instead of just turns mattering, think about how a general weighted shortest path algorithm would then be needed instead of the specialized double ended queue approach.

### Interview Follow up Questions

- How would this approach simplify if the turn limit were much larger or effectively unrestricted?
- Why is including the current movement direction in the state essential for correctly solving this problem?
- What would you do if some grid cells had different movement costs in addition to the turn constraint?
- Can you explain why a double ended queue correctly handles this specific combination of 0 and 1 valued transition costs?

### Pattern Connections

- Zero one breadth first search, a specialized shortest path technique whenever edge weights are restricted to exactly 0 or 1.
- State expansion with an additional direction dimension, a common technique whenever movement history affects future transition costs.
- Grid based pathfinding with movement constraints, a recurring theme across many interactive and navigation focused problems.

> **Complexity Summary**
> 
> The optimized method runs in O(grid cell count) time using a double ended queue based search, with O(grid cell count) additional space for the expanded state distances.

---

## Final Summary

- Pattern: state expanded double ended queue search treating turns as zero and one valued edge weights.
- Core Idea: continuing straight costs 0 turns while changing direction costs exactly 1, exactly matching a zero one shortest path structure.
- Time: O(grid cell count) for the optimized double ended queue search, compared to a less efficiently ordered brute force search.
- Space: O(grid cell count) for tracking the minimum turn count at every position and direction combination.
- Most Important Observation: including the current movement direction as part of the search state is essential, since it directly determines future turn costs.
- Interview Difficulty: intermediate, requiring recognition of the zero one weighted shortest path structure hidden within the turn constraint.
- One line memory trick: push straight moves to the front of the queue and turns to the back, exactly like a standard zero one BFS.

---

# Practice in the code editor

## Problem

Woken up by the alarm clock, Igor the financial analyst hurried up to work. He ate his breakfast and sat in his car. Sadly, when he opened his GPS navigator, he found that some of the roads in Bankopolis, the city where he lives, are closed due to road works. Moreover, Igor has some problems with the steering wheel, so he can make no more than two turns on his way to his office in the bank.

Bankopolis looks like a grid of n rows and m columns. Igor should find a way from his home to the bank that has no more than two turns and does not contain cells with road works, or determine that it is impossible and he should work from home.

A turn is a change in movement direction. Igor's car can only move to the left, to the right, upward and downward. Initially Igor can choose any direction. Igor is still sleepy, so you should help him.

Notes:
- The car moves one cell at a time to a side neighbour and cannot leave the grid.
- Choosing the first direction is not a turn. Every later change of direction counts as one turn.

Input format:
The first line contains two integers n and m separated by a space. Each of the next n lines contains m characters describing a row of the grid:
- . means an empty cell;
- * means a cell with road works;
- S means the cell where Igor's home is located;
- T means the cell where Igor's office is located.
It is guaranteed that S and T each appear exactly once.

Output format:
Print YES if there is a path from S to T with no more than two turns that avoids cells with road works, otherwise print NO.

## Examples

**Example 1**

```
Input:  grid = ["..S..","****.","T....","****.","....."]
Output: YES
```

From S go right 2 cells to the last column, turn and go down 2 cells to the third row, then turn again and go left 4 cells to T. The path uses exactly 2 turns.
**Example 2**

```
Input:  grid = ["S....","****.",".....",".****","..T.."]
Output: NO
```

The only way through the walls is right along row 1, down the last column to row 3, left along row 3, down the first column to row 5 and right to T. That needs 4 turns, which is more than 2.

## Constraints

- `1 <= n, m <= 1000`
- `Each cell is one of ., *, S, T`
- `S and T each appear exactly once`

## Hints

<details><summary>Hint 1</summary>

Track state as (row, col, direction); moving straight costs 0 turns, changing direction costs 1.

</details>

<details><summary>Hint 2</summary>

Use a zero-one BFS (deque-based) to find the minimum turns to reach every state.

</details>

<details><summary>Hint 3</summary>

Check if the office is reachable in any direction with turns <= 2.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<string> grid(n);
    for (auto &row : grid) cin >> row;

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
        int n = sc.nextInt(), m = sc.nextInt();
        char[][] grid = new char[n][];
        for (int i = 0; i < n; i++) grid[i] = sc.next().toCharArray();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    grid = [input().strip() for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const grid = [];
for (let i = 1; i <= n; i++) grid.push(lines[i]);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 5
..S..
****.
T....
****.
.....
```

Expected output:

```
YES
```
**Test 2**

Input:

```
5 5
S....
****.
.....
.****
..T..
```

Expected output:

```
NO
```

