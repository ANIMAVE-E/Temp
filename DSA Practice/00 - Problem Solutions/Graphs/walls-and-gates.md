# Walls and Gates

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: graphs, bfs, matrix · Category: Graphs

> Searching outward from every room separately versus a single multi source search starting from every gate at once.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/walls-and-gates  
Code editor: https://algorithmxlr8.io/solve-dsa/walls-and-gates

## 1. Problem Statement

**Problem Summary:** Given a grid where each cell is a wall, a gate, or an empty room, fill every empty room with the distance to its nearest gate. If a room cannot reach any gate at all, it should be left with its original large placeholder value, representing infinity.

![](../images/walls-and-gates/1786174410467-387944591.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | A 2D grid, where minus 1 marks a wall, 0 marks a gate, and a large placeholder value marks an empty room. |
| Output | The same grid, with every empty room updated to hold the shortest distance, measured in steps, to its nearest gate. |
| Constraint | Movement between rooms is only allowed up, down, left, or right, never diagonally, and never through a wall. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Multi source breadth first search, starting the search from every gate at the same time instead of one at a time. |
| Difficulty | Intermediate |
| Tags | Graphs, Breadth First Search, Matrix |
| Interview Focus | Realising that starting a single combined search from all gates together, rather than searching separately from each room, avoids massively repeated work. |

---

## 3. Understand the Problem

This is a shortest distance problem on a grid, where the destinations, the gates, are already known in advance. Since there can be many gates and many rooms, the challenge is finding the shortest distance from every room to whichever gate is nearest to it, all together, efficiently.

> **Imagine water being poured into every gate at exactly the same moment, and watching it spread outward one step at a time through the empty rooms, stopping at walls. The very first moment water reaches a room marks that room's true shortest distance to its nearest gate.**
> 
> Analogy: Water Flooding Outward From Every Drain At Once

![](../images/walls-and-gates/1786174411269-108002402.png)

*Distance grows by one for each empty room further from the gate, walls are never crossed*

---

## 4. Understand with Examples

### Example: a grid with a gate in one corner and rooms extending away from it

| Step | Result |
|---|---|
| Room directly next to the gate | distance 1 |
| Room two steps away | distance 2 |
| Room blocked entirely by walls from every gate | stays at its original large placeholder value |

### Example: a grid with two gates on opposite sides

| Step | Result |
|---|---|
| A room closer to the left gate | takes the smaller distance from the left gate |
| A room closer to the right gate | takes the smaller distance from the right gate |

### Edge case: a grid with no gates at all

With no gates present anywhere, no room can reach one, so every empty room simply keeps its original large placeholder value unchanged.

---

## 5. How Should We Think?

Searching outward from every single room separately would work, but it wastes enormous effort since neighbouring rooms would repeat almost the same search. Flipping the direction of the search solves this.

> 💡 **How Should We Think?**
> 
> Observation 1: Instead of asking each room to search outward for its nearest gate, every gate can search outward together at the same time, since breadth first search naturally expands one full ring of distance at a time.  
>   
> Observation 2: Placing every gate into the search queue at once, all starting at distance 0, means the search grows outward from all of them simultaneously, layer by layer.  
>   
> Observation 3: Because breadth first search always reaches nearer cells before farther ones, the very first time any room is reached during this combined search is guaranteed to be its true shortest distance to the nearest gate.  
>   
> Observation 4: Once a room has been reached and given a distance, it never needs to be visited again, since no later, longer path could ever beat the first, shortest one found.

![](../images/walls-and-gates/1786174412316-906208351.png)

*Multi source breadth first search, starting from every gate simultaneously*

Starting the search from every gate together, instead of from every room separately, is the single idea that turns a very slow brute force into an efficient combined search.

---

## 6. Brute Force Solution

For every empty room individually, run a fresh breadth first search outward until the nearest gate is found, and record that distance.

### Step by step algorithm

- For every cell that is an empty room, start a new breadth first search from it.
- Expand outward through neighbouring empty cells and gates, never through walls.
- Stop as soon as a gate is reached, and record that number of steps as the distance for this room.

![](../images/walls-and-gates/1786174412951-953778032.png)

*Brute force, a separate search starting from every single empty room*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

const int INF = 2147483647;

int bfsFromRoom(vector<vector<int>>& rooms, int startR, int startC) {
    int rows = (int)rooms.size(), cols = (int)rooms[0].size();
    vector<vector<bool>> visited(rows, vector<bool>(cols, false));
    queue<pair<int,int>> q;
    q.push({startR, startC});
    visited[startR][startC] = true;
    int steps = 0;
    int dr[] = {-1, 1, 0, 0}, dc[] = {0, 0, -1, 1};
    while (!q.empty()) {
        int size = (int)q.size();
        for (int i = 0; i < size; i++) {
            auto [r, c] = q.front(); q.pop();
            if (rooms[r][c] == 0) return steps;       // reached a gate
            for (int d = 0; d < 4; d++) {
                int nr = r + dr[d], nc = c + dc[d];
                if (nr >= 0 && nr < rows && nc >= 0 && nc < cols &&
                    !visited[nr][nc] && rooms[nr][nc] != -1) {
                    visited[nr][nc] = true;
                    q.push({nr, nc});
                }
            }
        }
        steps++;
    }
    return INF;
}

void wallsAndGates(vector<vector<int>>& rooms) {
    int rows = (int)rooms.size(), cols = (int)rooms[0].size();
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            if (rooms[r][c] == INF) {
                rooms[r][c] = bfsFromRoom(rooms, r, c);   // a fresh search for every single room
            }
        }
    }
}
```

**java**

```java
import java.util.*;

public class Main {
    static final int INF = Integer.MAX_VALUE;

    int bfsFromRoom(int[][] rooms, int startR, int startC) {
        int rows = rooms.length, cols = rooms[0].length;
        boolean[][] visited = new boolean[rows][cols];
        Queue<int[]> queue = new LinkedList<>();
        queue.offer(new int[]{startR, startC});
        visited[startR][startC] = true;
        int steps = 0;
        int[] dr = {-1, 1, 0, 0}, dc = {0, 0, -1, 1};
        while (!queue.isEmpty()) {
            int size = queue.size();
            for (int i = 0; i < size; i++) {
                int[] cur = queue.poll();
                if (rooms[cur[0]][cur[1]] == 0) return steps;   // reached a gate
                for (int d = 0; d < 4; d++) {
                    int nr = cur[0] + dr[d], nc = cur[1] + dc[d];
                    if (nr >= 0 && nr < rows && nc >= 0 && nc < cols &&
                        !visited[nr][nc] && rooms[nr][nc] != -1) {
                        visited[nr][nc] = true;
                        queue.offer(new int[]{nr, nc});
                    }
                }
            }
            steps++;
        }
        return INF;
    }

    void wallsAndGates(int[][] rooms) {
        int rows = rooms.length, cols = rooms[0].length;
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (rooms[r][c] == INF) {
                    rooms[r][c] = bfsFromRoom(rooms, r, c);      // a fresh search for every single room
                }
            }
        }
    }
}
```

**python**

```python
from collections import deque

INF = 2147483647


def bfs_from_room(rooms, start_r, start_c):
    rows, cols = len(rooms), len(rooms[0])
    visited = [[False] * cols for _ in range(rows)]
    queue = deque([(start_r, start_c)])
    visited[start_r][start_c] = True
    steps = 0
    directions = [(-1, 0), (1, 0), (0, -1), (0, 1)]
    while queue:
        for _ in range(len(queue)):
            r, c = queue.popleft()
            if rooms[r][c] == 0:
                return steps          # reached a gate
            for dr, dc in directions:
                nr, nc = r + dr, c + dc
                if 0 <= nr < rows and 0 <= nc < cols and not visited[nr][nc] and rooms[nr][nc] != -1:
                    visited[nr][nc] = True
                    queue.append((nr, nc))
        steps += 1
    return INF


def walls_and_gates(rooms):
    rows, cols = len(rooms), len(rooms[0])
    for r in range(rows):
        for c in range(cols):
            if rooms[r][c] == INF:
                rooms[r][c] = bfs_from_room(rooms, r, c)   # a fresh search for every single room
```

### Why the code is written this way

- A completely independent breadth first search is run for every single empty room, guaranteeing the correct shortest distance is found each time.
- Each search uses its own visited set, since different rooms may reach gates through completely different paths.

---

## 7. Analyze the Brute Force

Each individual search correctly finds the shortest distance from its starting room to the nearest gate.

> **Note**
> 
> **Time:** O of rows times cols, all squared, in the worst case, since every empty room can trigger a search that visits a large part of the grid.  
> **Space:** O of rows times cols, for the visited grid used in each search.

**Limitation:** neighbouring rooms end up repeating almost identical searches, exploring largely the same paths again and again, which becomes very slow on larger grids.

---

## 8. Optimize the Solution

> 💡 **Why Searching From The Gates Is Far Faster**
> 
> Why searching from every room is wasteful: two neighbouring rooms searching for the same nearby gate end up exploring almost the exact same cells, just starting one step apart.  
>   
> What changes: instead of searching outward from every room toward the gates, search outward from every gate toward the rooms, all at the same time, using a single combined breadth first search.

Place every gate into a queue at once, each starting at distance 0. Repeatedly take cells from the queue, and for each neighbouring empty room that has not been assigned a distance yet, set its distance to one more than the current cell's distance, and add it to the queue. Continue until the queue is empty.

---

## 9. Optimized Solution

Because every gate starts the search together, and breadth first search always finishes one full distance ring before starting the next, every room is guaranteed to be reached for the very first time at its true shortest distance.

### Dry run for a grid with one gate and rooms extending outward from it

| Distance | Cells Reached |
|---|---|
| 0 | the gate itself |
| 1 | every empty room directly next to the gate |
| 2 | every empty room next to a distance 1 room, not yet visited |

![](../images/walls-and-gates/1786174413604-548500016.png)

*Distances grow outward in rings from every gate at the same time*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void wallsAndGates(vector<vector<int>>& rooms) {
    if (rooms.empty()) return;
    int rows = (int)rooms.size(), cols = (int)rooms[0].size();
    queue<pair<int,int>> q;
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            if (rooms[r][c] == 0) q.push({r, c});       // start from every gate at once
        }
    }
    int dr[] = {-1, 1, 0, 0}, dc[] = {0, 0, -1, 1};
    while (!q.empty()) {
        auto [r, c] = q.front(); q.pop();
        for (int d = 0; d < 4; d++) {
            int nr = r + dr[d], nc = c + dc[d];
            if (nr >= 0 && nr < rows && nc >= 0 && nc < cols && rooms[nr][nc] == INT_MAX) {
                rooms[nr][nc] = rooms[r][c] + 1;         // this is guaranteed to be the shortest distance
                q.push({nr, nc});
            }
        }
    }
}
```

**java**

```java
import java.util.*;

public class Main {
    void wallsAndGates(int[][] rooms) {
        if (rooms.length == 0) return;
        int rows = rooms.length, cols = rooms[0].length;
        Queue<int[]> queue = new LinkedList<>();
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (rooms[r][c] == 0) queue.offer(new int[]{r, c});   // start from every gate at once
            }
        }
        int[] dr = {-1, 1, 0, 0}, dc = {0, 0, -1, 1};
        while (!queue.isEmpty()) {
            int[] cur = queue.poll();
            for (int d = 0; d < 4; d++) {
                int nr = cur[0] + dr[d], nc = cur[1] + dc[d];
                if (nr >= 0 && nr < rows && nc >= 0 && nc < cols && rooms[nr][nc] == Integer.MAX_VALUE) {
                    rooms[nr][nc] = rooms[cur[0]][cur[1]] + 1;        // this is guaranteed to be the shortest distance
                    queue.offer(new int[]{nr, nc});
                }
            }
        }
    }
}
```

**python**

```python
from collections import deque


def walls_and_gates(rooms):
    if not rooms:
        return
    rows, cols = len(rooms), len(rooms[0])
    queue = deque()
    for r in range(rows):
        for c in range(cols):
            if rooms[r][c] == 0:
                queue.append((r, c))          # start from every gate at once
    directions = [(-1, 0), (1, 0), (0, -1), (0, 1)]
    while queue:
        r, c = queue.popleft()
        for dr, dc in directions:
            nr, nc = r + dr, c + dc
            if 0 <= nr < rows and 0 <= nc < cols and rooms[nr][nc] == 2147483647:
                rooms[nr][nc] = rooms[r][c] + 1   # this is guaranteed to be the shortest distance
                queue.append((nr, nc))
```

### Why This Works

Breadth first search always visits every cell at distance d before any cell at distance d plus 1, regardless of how many starting points it has. Starting from every gate simultaneously means the first time any room is reached, it is being reached along the shortest possible path from whichever gate is actually nearest to it, so no room is ever assigned a distance larger than its true shortest one.

> **Note**
> 
> **Time:** O of rows times cols, since every cell is visited and processed at most once.  
> **Space:** O of rows times cols, for the queue, in the worst case holding a large portion of the grid at once.

---

## 10. Complexity Comparison

![](../images/walls-and-gates/1786174414400-166412869.png)

*Starting from all gates together avoids ever redoing the same distance calculation*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Search from every room separately | O of rows times cols, squared | O of rows times cols | Correct but far too slow on larger grids. |
| Search from every gate at once | O of rows times cols | O of rows times cols | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is the standard example of multi source breadth first search, a technique that comes up whenever the shortest distance to any of several known targets is needed for every other cell.

### Common Mistakes

- Running a separate search from every room instead of starting from all gates together, missing the key optimization entirely.
- Forgetting to mark a room as visited by updating its distance immediately when it is added to the queue, which can cause it to be added more than once.
- Not skipping walls correctly, accidentally allowing the search to pass straight through them.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No gates at all | Every room keeps its original large placeholder value, since none can ever be reached. |
| A room completely walled off from every gate | Also keeps its original large placeholder value. |
| A grid that is entirely gates and walls, no empty rooms | Nothing needs to change, there are no rooms to fill in. |

### Interview Tips

Explicitly name this as multi source breadth first search, since interviewers often want to hear that exact term, and explain clearly why starting from the gates avoids the repeated work of the brute force.

> **Note**
> 
> If the interviewer asks **"how is this different from ordinary breadth first search"**, think: the queue simply starts with multiple sources at once, all at distance 0, instead of a single starting point, everything else about the traversal stays the same.

### Interview Follow-up Questions

- How would you find only the single closest gate for one specific room, rather than filling in the whole grid?
- How would this change if some walls could later be removed, and distances needed to be updated?
- Can you solve this with Dijkstra's algorithm instead, if moving through certain rooms had a different cost?

### Pattern Connections

- Rotting Oranges, which uses the exact same multi source breadth first search idea, starting from every rotten orange at once.
- 01 Matrix, which finds the distance from every cell to its nearest zero using this same technique.

> **Note**
> 
> Brute force: O of rows times cols squared time, O of rows times cols space. Optimized: O of rows times cols time, O of rows times cols space.

---

## 12. Final Summary

- **Pattern:** multi source breadth first search, starting from every known target at once.
- **Core Idea:** searching outward from all gates together finds every room's true shortest distance in a single combined pass.
- **Time:** O of rows times cols squared for the brute force, O of rows times cols for the optimized version.
- **Space:** O of rows times cols for both solutions.
- **Most Important Observation:** breadth first search naturally finishes closer cells before farther ones, which is exactly why starting from multiple sources still guarantees shortest distances.
- **Interview Difficulty:** medium, recognising the multi source trick is the main leap from brute force to optimal.
- **One line memory trick:** start the search from every gate together, not from every room separately.

---

# Practice in the code editor

## Problem

You are given an m x n grid rooms initialized with these three possible values:
- -1 A wall or an obstacle.
- 0 A gate.
- INF Infinity means an empty room. We use the value 2^31 - 1 = 2147483647 to represent INF as you may assume that the distance to a gate is less than 2147483647.

Fill each empty room with the distance to its nearest gate. If it is impossible to reach a gate, it should be filled with INF.

The distance is the number of steps in the shortest walk from the room to any gate, where one step moves to a cell directly up, down, left or right. A walk can pass through empty rooms and gates but never through walls, and it may not leave the grid. Walls and gates keep their values -1 and 0, and an empty room that no gate can reach keeps the value 2147483647.

Input format: the first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n integers separated by single spaces, one row of rooms, where each value is -1, 0 or 2147483647.

Output format: print the grid after filling it, one row per line, with the values separated by single spaces.

## Examples

**Example 1**

```
Input:  rooms = [[2147483647,-1,0,2147483647],[2147483647,2147483647,2147483647,-1],[2147483647,-1,2147483647,-1],[0,-1,2147483647,2147483647]]
Output: [[3,-1,0,1],[2,2,1,-1],[1,-1,2,-1],[0,-1,3,4]]
```

There are two gates, at (0,2) and (3,0). For example, the room at (0,0) is 3 steps from the gate at (3,0) by walking down through (1,0) and (2,0), and the room at (3,3) is 4 steps from the gate at (0,2) by the path (2,2), (1,2), (0,2) after first moving left to (3,2).
**Example 2**

```
Input:  rooms = [[0,2147483647],[2147483647,2147483647]]
Output: [[0,1],[1,2]]
```

The only gate is at the top-left corner. Its two neighbours are 1 step away and the bottom-right room is 2 steps away.
**Example 3**

```
Input:  rooms = [[2147483647,-1,0],[2147483647,-1,2147483647]]
Output: [[2147483647,-1,0],[2147483647,-1,1]]
```

The wall column in the middle separates the two rooms on the left from the gate, so they stay INF. The room below the gate is 1 step away.

## Constraints

- `m == rooms.length`
- `n == rooms[i].length`
- `1 <= m, n <= 250`
- `rooms[i][j] is -1, 0, or 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Searching from every room is slow.

</details>

<details><summary>Hint 2</summary>

Start a multi-source BFS from all gates at once.

</details>

<details><summary>Hint 3</summary>

The first time BFS reaches a room, that is its shortest distance.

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
4 4
2147483647 -1 0 2147483647
2147483647 2147483647 2147483647 -1
2147483647 -1 2147483647 -1
0 -1 2147483647 2147483647
```

Expected output:

```
3 -1 0 1
2 2 1 -1
1 -1 2 -1
0 -1 3 4
```

