# Rotting Oranges

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: graph, bfs, matrix · Category: Graphs

> Brute force to optimized: rescanning the entire grid every minute versus a multi-source BFS processed round by round.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/rotting-oranges  
Code editor: https://algorithmxlr8.io/solve-dsa/rotting-oranges

## 1. Problem Statement

**Problem Summary:** Given a grid of 0 (empty), 1 (fresh orange), and 2 (rotten orange), every minute any fresh orange 4-directionally adjacent to a rotten orange becomes rotten. Return the minimum number of minutes until no fresh orange remains, or -1 if that is impossible.

![](../images/rotting-oranges/1785435011384-184275880.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | grid of 0s, 1s, 2s |
| Output | Minutes until no fresh orange remains, or -1 |
| Key Insight | A multi-source BFS starting simultaneously from EVERY initially rotten orange naturally models the simultaneous spread, level by level, exactly matching the minute-by-minute process |
| Constraints | Up to 10 by 10 grid |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Something spreads simultaneously from MULTIPLE sources, minute by minute" | A multi-source BFS: seed the queue with every source at once, and the BFS depth (level) directly corresponds to elapsed time |

---

## 3. Understand the Problem

Since ALL rotten oranges spread simultaneously each minute, this is a MULTI-SOURCE BFS: seed the initial queue with every rotten orange's position at once (all at "minute 0"), then process the queue level by level, exactly as a normal BFS would, with each level corresponding to one elapsed minute. This naturally and correctly models the simultaneous spread without needing separate tracking per source.

> **Analogy: An Infection Spreading Simultaneously From Multiple Initial Carriers**
> 
> Picture an infection that spreads to any adjacent healthy person once per time step, starting from several initially infected people scattered around a room simultaneously. Tracking the spread level by level (everyone infected in the SAME time step processed together) correctly models how many steps it takes for the infection to reach everyone reachable.

![](../images/rotting-oranges/1785435013106-366605513.png)

*Multi-source BFS from all rotten oranges simultaneously; BFS depth equals elapsed minutes*

---

## 4. Understand with Examples

### Example grid: [[2,1,1],[1,1,0],[0,1,1]]

Result: 4 minutes.

### Example grid: [[2,1,1],[0,1,1],[1,0,1]]

Result: -1 (the orange at bottom-left is isolated by empty cells, never reachable).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Scan the grid once, collecting the positions of every initially rotten orange into a BFS queue simultaneously, and counting the total number of fresh oranges.  
>   
> Observation 2: Process the queue in ROUNDS (levels): each round represents exactly one minute, during which every currently-queued rotten orange spreads to its 4-directional fresh neighbors, turning them rotten and decrementing the fresh count.  
>   
> Observation 3: Continue processing rounds as long as the queue is non-empty AND fresh oranges remain; each completed round increments the elapsed minutes counter.  
>   
> Observation 4: After the BFS finishes, if the fresh count has reached 0, the elapsed minutes counter is the answer; otherwise, some fresh oranges were never reachable, so return -1.

This leads to a multi-source BFS, seeded with every initially rotten orange, processed round by round, counting elapsed minutes.

---

## 6. Brute Force Solution

Simulate minute by minute, rescanning the ENTIRE grid at each minute to find and rot every fresh orange adjacent to a currently rotten one.

**python**

```python
def oranges_rotting_brute(grid):
    rows, cols = len(grid), len(grid[0])
    minutes = 0
    while True:
        to_rot = []
        for r in range(rows):                                  # rescan the ENTIRE grid every minute
            for c in range(cols):
                if grid[r][c] == 1:
                    for dr, dc in [(1,0),(-1,0),(0,1),(0,-1)]:
                        nr, nc = r+dr, c+dc
                        if 0<=nr<rows and 0<=nc<cols and grid[nr][nc]==2:
                            to_rot.append((r, c))
                            break
        if not to_rot:
            break
        for r, c in to_rot:
            grid[r][c] = 2
        minutes += 1
    if any(1 in row for row in grid):
        return -1
    return minutes
```

**java**

```java
// Conceptually: simulate minute by minute, rescanning the ENTIRE grid
// at each minute to find every fresh orange adjacent to a currently
// rotten one, rotting them all, and repeating until no more changes
// occur. Correct, but rescans the whole grid every single minute,
// wasteful compared to a direct BFS that processes each cell exactly
// once overall.
```

### Why the code is written this way

- Rescanning the grid each minute directly simulates the spreading process.
- This costs a full grid rescan for EVERY minute elapsed, wasteful; a BFS processes each cell exactly once overall, regardless of how many minutes elapse.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O((rows times cols) times minutes elapsed), since the grid is rescanned every minute.  
> **Space:** O(1) extra beyond the grid.

**Limitation:** a multi-source BFS processes each cell exactly once overall, regardless of how many minutes elapse, avoiding repeated full-grid rescans.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Scan the grid once, seeding a BFS queue with every initially rotten orange's position, and counting the total fresh oranges. While the queue is non-empty AND fresh oranges remain, process one ROUND: for every position currently in the queue, check its 4 neighbors; any fresh neighbor becomes rotten (decrementing fresh count) and is added to the NEXT round's queue. After processing a full round, increment the elapsed minutes counter. Once the loop ends, return the minutes counter if fresh reached 0, otherwise return -1.

Use a multi-source BFS, seeded with every initially rotten orange, processed round by round.

---

## 9. Optimized Solution

### Dry run for grid = [[2,1,1],[1,1,0],[0,1,1]]

| Round (minute) | Newly rotted |
|---|---|
| 1 | (0,1) and (1,0), adjacent to the initial (0,0) |
| 2 | (0,2) and (1,1) |
| 3 | (2,1) or similar, spreading further |
| 4 (final) | remaining fresh oranges, fresh count reaches 0 |

**python**

```python
from collections import deque

def oranges_rotting(grid):
    rows, cols = len(grid), len(grid[0])
    queue = deque()
    fresh = 0
    for r in range(rows):
        for c in range(cols):
            if grid[r][c] == 2:
                queue.append((r, c))                              # seed with ALL rotten oranges
            elif grid[r][c] == 1:
                fresh += 1
    minutes = 0
    while queue and fresh > 0:
        for _ in range(len(queue)):                               # process one ROUND (minute)
            r, c = queue.popleft()
            for dr, dc in [(1,0),(-1,0),(0,1),(0,-1)]:
                nr, nc = r+dr, c+dc
                if 0<=nr<rows and 0<=nc<cols and grid[nr][nc]==1:
                    grid[nr][nc] = 2
                    fresh -= 1
                    queue.append((nr, nc))
        minutes += 1
    return minutes if fresh == 0 else -1
```

**java**

```java
import java.util.*;

public class Main {
    static int orangesRotting(int[][] grid) {
        int rows = grid.length, cols = grid[0].length;
        Queue<int[]> queue = new LinkedList<>();
        int fresh = 0;
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (grid[r][c] == 2) queue.add(new int[]{r, c});          // seed with ALL rotten oranges
                else if (grid[r][c] == 1) fresh++;
            }
        }
        int minutes = 0;
        int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
        while (!queue.isEmpty() && fresh > 0) {
            int size = queue.size();
            for (int i = 0; i < size; i++) {                              // process one ROUND (minute)
                int[] cur = queue.poll();
                for (int[] d : dirs) {
                    int nr = cur[0] + d[0], nc = cur[1] + d[1];
                    if (nr >= 0 && nr < rows && nc >= 0 && nc < cols && grid[nr][nc] == 1) {
                        grid[nr][nc] = 2;
                        fresh--;
                        queue.add(new int[]{nr, nc});
                    }
                }
            }
            minutes++;
        }
        return fresh == 0 ? minutes : -1;
    }
}
```

**cpp**

```cpp
int orangesRotting(vector<vector<int>>& grid) {
    int rows = grid.size(), cols = grid[0].size();
    queue<pair<int,int>> q;
    int fresh = 0;
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            if (grid[r][c] == 2) q.push({r, c});                              // seed with ALL rotten oranges
            else if (grid[r][c] == 1) fresh++;
        }
    }
    int minutes = 0;
    vector<pair<int,int>> dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!q.empty() && fresh > 0) {
        int size = q.size();
        for (int i = 0; i < size; i++) {                                     // process one ROUND (minute)
            auto [r, c] = q.front(); q.pop();
            for (auto& [dr, dc] : dirs) {
                int nr = r + dr, nc = c + dc;
                if (nr >= 0 && nr < rows && nc >= 0 && nc < cols && grid[nr][nc] == 1) {
                    grid[nr][nc] = 2;
                    fresh--;
                    q.push({nr, nc});
                }
            }
        }
        minutes++;
    }
    return fresh == 0 ? minutes : -1;
}
```

### Why This Works

Seeding the BFS queue with ALL initially rotten oranges at once correctly models them all rotting neighbors SIMULTANEOUSLY, and processing the queue in discrete rounds (using the standard "snapshot queue size" BFS technique) correctly corresponds one-to-one with elapsed minutes; the loop naturally terminates either when every reachable fresh orange has been rotted (fresh reaches 0) or when the queue empties with fresh oranges still remaining (meaning they were never reachable, correctly signaling -1).

> **Time and Space Complexity**
> 
> **Time:** O(rows times cols), each cell processed once.  
> **Space:** O(rows times cols) for the queue in the worst case.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Rescan the entire grid every minute | O((rows times cols) times minutes) | O(1) extra | Correct, but rescans repeatedly. |
| Multi-source BFS, round by round | O(rows times cols) | O(rows times cols) | The expected, efficient solution. |

---

## 11. Key Takeaways

Rotting Oranges is the canonical multi-source BFS problem: seeding the queue with ALL sources simultaneously correctly models parallel spreading.

### Common Mistakes

- Seeding the BFS with only ONE rotten orange instead of all of them, incorrectly modeling sequential rather than simultaneous spreading.
- Forgetting to check for remaining fresh oranges at the end, incorrectly returning the elapsed minutes even when some oranges were never actually reachable.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No fresh oranges at all initially | Returns 0 minutes immediately. |
| A fresh orange completely isolated by empty cells | Never reachable, correctly returns -1. |

### Interview Tips

Explicitly stating "seed the BFS with every source simultaneously, since they all spread in parallel" is the key insight that distinguishes multi-source BFS from a single-source BFS run multiple times.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"something spreads simultaneously from multiple starting points, minute by minute"**, think: multi-source BFS, seeding the queue with every source at once.

### Interview Follow-up Questions

- How would you adapt this if oranges could also spread diagonally, not just 4-directionally?

### Pattern Connections

- Walls and Gates and 01 Matrix, other classic multi-source BFS problems.

> **Complexity Summary**
> 
> The repeated-rescanning brute force costs O((rows times cols) times minutes); the multi-source BFS costs O(rows times cols), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** multi-source BFS, seeding the queue with every source simultaneously.
- **Core Idea:** process the queue in rounds; each round corresponds to exactly one minute of simultaneous spreading.
- **Time:** O((rows times cols) times minutes) for the brute force, O(rows times cols) for the BFS approach.
- **Space:** O(1) extra for the brute force, O(rows times cols) for the BFS approach.
- **Most Important Observation:** seeding with ALL sources at once correctly models simultaneous, parallel spreading.
- **Interview Difficulty:** a very frequently asked, foundational medium-level BFS problem.
- **One line memory trick:** seed with every source, count the rounds.

---

# Practice in the code editor

## Problem

You are given an m x n grid where each cell can have one of three values:
- 0 representing an empty cell,
- 1 representing a fresh orange, or
- 2 representing a rotten orange.

Every minute, any fresh orange that is 4-directionally adjacent to a rotten orange becomes rotten.

Return the minimum number of minutes that must elapse until no cell has a fresh orange. If this is impossible, return -1.

4-directionally adjacent means sharing a side: up, down, left or right, not diagonal. All rotten oranges spread at the same time, so a breadth first search that starts from every rotten orange at once gives the minute at which each fresh orange rots; the answer is the largest of these. If a fresh orange can never be reached (for example it is surrounded by empty cells or the grid edge), the answer is -1. If there are no fresh oranges at the start, the answer is 0.

Input format: the first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n integers (0, 1 or 2) separated by spaces.

Output format: print a single integer, the minimum number of minutes, or -1 if some orange never rots.

## Examples

**Example 1**

```
Input:  grid = [[2,1,1],[1,1,0],[0,1,1]]
Output: 4
```

Minute 1: the oranges at (0,1) and (1,0) rot. Minute 2: (0,2) and (1,1) rot. Minute 3: (2,1) rots. Minute 4: (2,2) rots. No fresh orange is left after 4 minutes.
**Example 2**

```
Input:  grid = [[2,1,1],[0,1,1],[1,0,1]]
Output: -1
```

The orange in the bottom left corner (row 2, column 0) has only empty cells next to it, so it is never rotten, because rotting only happens 4-directionally.

## Constraints

- `m == grid.length`
- `n == grid[i].length`
- `1 <= m, n <= 10`
- `grid[i][j] is 0, 1, or 2`

## Hints

<details><summary>Hint 1</summary>

Seed a BFS queue with every initially rotten orange at once.

</details>

<details><summary>Hint 2</summary>

Process the queue in rounds; each round is one minute.

</details>

<details><summary>Hint 3</summary>

If fresh oranges remain after the queue empties, return -1.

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
2 1 1
1 1 0
0 1 1
```

Expected output:

```
4
```

