# Path With Minimum Effort

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: graphs, dijkstra, shortest path, matrix, binary search · Category: Heaps

> Brute force to optimized: testing every possible effort limit with BFS versus a minimax Dijkstra that settles cells in order of effort.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/path-with-minimum-effort  
Code editor: https://algorithmxlr8.io/solve-dsa/path-with-minimum-effort

## 1. Problem Statement

**Problem Summary:** Walk from the top-left to the bottom-right cell of a height grid, moving in four directions, so that the largest height difference between consecutive cells on the route is as small as possible. Return that smallest possible maximum.

| Aspect | Detail |
|---|---|
| Input | A rows x columns grid heights |
| Output | The minimum possible effort, where effort is the largest absolute height difference along the route |
| Key Insight | It is a shortest path problem where a route's cost is its largest edge instead of the sum, and Dijkstra still works for that cost |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimise the maximum" along a route | Minimax path: Dijkstra with max instead of plus, binary search on the answer, or union find |
| Grid moves in four directions with a different cost per step | Cells are nodes, neighbours are weighted edges |
| Up to 10^4 cells and heights up to 10^6 | O(R * C * log(R * C)) or O(R * C * log(maxHeight)) is expected |

---

## 3. Understand the Problem

Think of every cell as a node and every pair of neighbouring cells as an edge whose weight is their absolute height difference. A route's effort is the heaviest edge on it, and we want the route whose heaviest edge is as light as possible. Plain BFS ignores weights and ordinary shortest paths add weights, so neither fits directly. But the effort of a route never decreases when the route gets longer, which is exactly the property that makes Dijkstra correct. So we run Dijkstra where extending a route by one edge gives max(current effort, edge weight).

> **Analogy: Hiking With a Bad Knee**
> 
> A hiker with a bad knee does not care how long the trail is, only about the single steepest step, because that step decides whether the knee survives. Among all trails to the hut, they choose the one whose steepest step is the gentlest.

---

## 4. Understand with Examples

### Example: heights = [[1,2,2],[3,8,2],[5,3,5]]

Going down the left column and along the bottom row visits 1, 3, 5, 3, 5. Every step has a difference of 2, so the effort is 2. Going along the top row and down the right column ends with a step from 2 to 5, an effort of 3.

### Example: heights = [[1,2,3],[3,8,4],[5,3,5]]

The route 1 -> 2 -> 3 -> 4 -> 5 along the top row and down the right column only has steps of size 1, so the effort is 1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If a route works with effort limit k, it also works with any larger limit, so feasibility is monotonic in k.  
>   
> Observation 2: The answer is always 0 or one of the height differences between neighbouring cells.  
>   
> Observation 3: Extending a route can only keep or increase its effort, so the cell with the smallest effort on the frontier can be settled first, as in Dijkstra.

So we can either test limits (one by one or with binary search) or run Dijkstra on the max cost directly.

---

## 6. Brute Force Solution

Collect every possible answer: 0 and the absolute difference of every pair of neighbouring cells. Try them in increasing order. For each limit, run a BFS from (0, 0) that may only cross edges whose difference is at most the limit. The first limit for which the BFS reaches the bottom-right cell is the answer.

**python**

```python
from collections import deque


def minimum_effort_path(heights):
    rows, cols = len(heights), len(heights[0])
    cand = {0}
    for r in range(rows):
        for c in range(cols):
            if r + 1 < rows:
                cand.add(abs(heights[r][c] - heights[r + 1][c]))
            if c + 1 < cols:
                cand.add(abs(heights[r][c] - heights[r][c + 1]))
    for limit in sorted(cand):
        seen = [[False] * cols for _ in range(rows)]
        seen[0][0] = True
        q = deque([(0, 0)])
        while q:
            r, c = q.popleft()
            for a, b in ((r + 1, c), (r - 1, c), (r, c + 1), (r, c - 1)):
                if 0 <= a < rows and 0 <= b < cols and not seen[a][b] and abs(heights[a][b] - heights[r][c]) <= limit:
                    seen[a][b] = True
                    q.append((a, b))
        if seen[rows - 1][cols - 1]:
            return limit
    return 0
```

**java**

```java
import java.util.*;

class Solution {
    public int minimumEffortPath(int[][] heights) {
        int rows = heights.length, cols = heights[0].length;
        TreeSet<Integer> cand = new TreeSet<>();
        cand.add(0);
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (r + 1 < rows) cand.add(Math.abs(heights[r][c] - heights[r + 1][c]));
                if (c + 1 < cols) cand.add(Math.abs(heights[r][c] - heights[r][c + 1]));
            }
        }
        int[] dr = {1, -1, 0, 0};
        int[] dc = {0, 0, 1, -1};
        for (int limit : cand) {
            boolean[][] seen = new boolean[rows][cols];
            seen[0][0] = true;
            ArrayDeque<int[]> q = new ArrayDeque<>();
            q.offer(new int[]{0, 0});
            while (!q.isEmpty()) {
                int[] cur = q.poll();
                for (int d = 0; d < 4; d++) {
                    int a = cur[0] + dr[d], b = cur[1] + dc[d];
                    if (a >= 0 && a < rows && b >= 0 && b < cols && !seen[a][b]
                            && Math.abs(heights[a][b] - heights[cur[0]][cur[1]]) <= limit) {
                        seen[a][b] = true;
                        q.offer(new int[]{a, b});
                    }
                }
            }
            if (seen[rows - 1][cols - 1]) return limit;
        }
        return 0;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minimumEffortPath(vector<vector<int>>& heights) {
        int rows = heights.size(), cols = heights[0].size();
        set<int> cand = {0};
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (r + 1 < rows) cand.insert(abs(heights[r][c] - heights[r + 1][c]));
                if (c + 1 < cols) cand.insert(abs(heights[r][c] - heights[r][c + 1]));
            }
        }
        int dr[4] = {1, -1, 0, 0};
        int dc[4] = {0, 0, 1, -1};
        for (int limit : cand) {
            vector<vector<bool>> seen(rows, vector<bool>(cols, false));
            seen[0][0] = true;
            queue<pair<int, int>> q;
            q.push({0, 0});
            while (!q.empty()) {
                auto [r, c] = q.front();
                q.pop();
                for (int d = 0; d < 4; d++) {
                    int a = r + dr[d], b = c + dc[d];
                    if (a >= 0 && a < rows && b >= 0 && b < cols && !seen[a][b] && abs(heights[a][b] - heights[r][c]) <= limit) {
                        seen[a][b] = true;
                        q.push({a, b});
                    }
                }
            }
            if (seen[rows - 1][cols - 1]) return limit;
        }
        return 0;
    }
};
```

### Why the code is written this way

- The effort of the best route equals the weight of one of its edges (or 0 for a single cell), so the answer is in the candidate set.
- A BFS limited to edges of weight at most k reaches the target exactly when some route has effort at most k.
- Trying the limits from small to large returns the smallest feasible one.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O((R * C)^2), up to about 2 * R * C distinct limits and an O(R * C) BFS for each.  
> **Space:** O(R * C) for the candidate set, the visited array and the queue.

**Limitation:** with 10^4 cells there can be around 2 * 10^4 different limits, so this is about 2 * 10^8 cell visits. Feasibility is monotonic, so checking every limit one by one wastes most of that work.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> There are two ways to use the structure. Because feasibility is monotonic, we could binary search the limit between 0 and 10^6 with one BFS per guess, which costs O(R * C * log(10^6)). The more direct way is Dijkstra. Let dist[cell] be the smallest effort of any route found so far to that cell. Pop the cell with the smallest effort from a min heap. Moving to a neighbour gives the effort max(current effort, |height difference|), and the neighbour is updated and pushed if that is smaller than its dist. Skip heap entries whose effort is larger than the recorded dist. Since efforts never decrease along a route, the first time the bottom-right cell is popped its effort is final.

Minimax Dijkstra finds the answer in O(R * C * log(R * C)).

---

## 9. Optimized Solution

### Dry run for heights = [[1,2,2],[3,8,2],[5,3,5]]

| Pop (effort, cell) | Height | Updates | Heap after |
|---|---|---|---|
| (0, (0,0)) | 1 | (1,0) gets 2, (0,1) gets 1 | (1,(0,1)), (2,(1,0)) |
| (1, (0,1)) | 2 | (1,1) gets 6, (0,2) gets 1 | (1,(0,2)), (2,(1,0)), (6,(1,1)) |
| (1, (0,2)) | 2 | (1,2) gets 1 | (1,(1,2)), (2,(1,0)), (6,(1,1)) |
| (1, (1,2)) | 2 | (2,2) gets max(1, 3) = 3; (1,1) would get 6, no better | (2,(1,0)), (3,(2,2)), (6,(1,1)) |
| (2, (1,0)) | 3 | (2,0) gets 2, (1,1) improves to max(2, 5) = 5 | (2,(2,0)), (3,(2,2)), (5,(1,1)), (6,(1,1)) |
| (2, (2,0)) | 5 | (2,1) gets max(2, 2) = 2 | (2,(2,1)), (3,(2,2)), (5,(1,1)), (6,(1,1)) |
| (2, (2,1)) | 3 | (2,2) improves to max(2, 2) = 2 | (2,(2,2)), (3,(2,2)), (5,(1,1)), (6,(1,1)) |
| (2, (2,2)) | 5 | target popped, return 2 | - |

**python**

```python
import heapq


def minimum_effort_path(heights):
    rows, cols = len(heights), len(heights[0])
    dist = [[float("inf")] * cols for _ in range(rows)]
    dist[0][0] = 0
    heap = [(0, 0, 0)]
    while heap:
        effort, r, c = heapq.heappop(heap)
        if effort > dist[r][c]:
            continue
        if r == rows - 1 and c == cols - 1:
            return effort
        for a, b in ((r + 1, c), (r - 1, c), (r, c + 1), (r, c - 1)):
            if 0 <= a < rows and 0 <= b < cols:
                nxt = max(effort, abs(heights[a][b] - heights[r][c]))
                if nxt < dist[a][b]:
                    dist[a][b] = nxt
                    heapq.heappush(heap, (nxt, a, b))
    return 0
```

**java**

```java
import java.util.*;

class Solution {
    public int minimumEffortPath(int[][] heights) {
        int rows = heights.length, cols = heights[0].length;
        int[][] dist = new int[rows][cols];
        for (int[] row : dist) Arrays.fill(row, Integer.MAX_VALUE);
        dist[0][0] = 0;
        PriorityQueue<int[]> pq = new PriorityQueue<>((x, y) -> Integer.compare(x[0], y[0]));
        pq.offer(new int[]{0, 0, 0});
        int[] dr = {1, -1, 0, 0};
        int[] dc = {0, 0, 1, -1};
        while (!pq.isEmpty()) {
            int[] cur = pq.poll();
            int effort = cur[0], r = cur[1], c = cur[2];
            if (effort > dist[r][c]) continue;
            if (r == rows - 1 && c == cols - 1) return effort;
            for (int d = 0; d < 4; d++) {
                int a = r + dr[d], b = c + dc[d];
                if (a < 0 || a >= rows || b < 0 || b >= cols) continue;
                int next = Math.max(effort, Math.abs(heights[a][b] - heights[r][c]));
                if (next < dist[a][b]) {
                    dist[a][b] = next;
                    pq.offer(new int[]{next, a, b});
                }
            }
        }
        return 0;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minimumEffortPath(vector<vector<int>>& heights) {
        int rows = heights.size(), cols = heights[0].size();
        vector<vector<int>> dist(rows, vector<int>(cols, INT_MAX));
        dist[0][0] = 0;
        priority_queue<array<int, 3>, vector<array<int, 3>>, greater<array<int, 3>>> pq;
        pq.push({0, 0, 0});
        int dr[4] = {1, -1, 0, 0};
        int dc[4] = {0, 0, 1, -1};
        while (!pq.empty()) {
            auto [effort, r, c] = pq.top();
            pq.pop();
            if (effort > dist[r][c]) continue;
            if (r == rows - 1 && c == cols - 1) return effort;
            for (int d = 0; d < 4; d++) {
                int a = r + dr[d], b = c + dc[d];
                if (a < 0 || a >= rows || b < 0 || b >= cols) continue;
                int next = max(effort, abs(heights[a][b] - heights[r][c]));
                if (next < dist[a][b]) {
                    dist[a][b] = next;
                    pq.push({next, a, b});
                }
            }
        }
        return 0;
    }
};
```

### Why This Works

Dijkstra relies on one property: extending a route never makes its cost smaller. That holds for max just as it holds for sums of non-negative weights. When a cell is popped with the smallest effort in the heap, any other route to it must leave the heap through some cell whose effort is at least as large, and extending that route cannot lower the effort, so nothing found later can beat it. In particular, the first time the bottom-right cell is popped, its effort is the minimum possible. Entries whose effort is larger than the recorded dist are stale and skipped.

> **Time and Space Complexity**
> 
> **Time:** O(R * C * log(R * C)), each cell has at most four edges and each successful update pushes one heap entry.  
> **Space:** O(R * C) for dist and the heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every candidate limit with BFS | O((R * C)^2) | O(R * C) | Too slow at the limits. |
| Binary search the limit with BFS | O(R * C * log(maxHeight)) | O(R * C) | Good alternative. |
| Union find, adding edges from lightest until the corners connect | O(R * C * log(R * C)) | O(R * C) | Good alternative. |
| Minimax Dijkstra | O(R * C * log(R * C)) | O(R * C) | Recommended. |

---

## 11. Key Takeaways

Dijkstra works for any route cost that never decreases when the route is extended. For "minimise the largest step", replace the sum with max and keep everything else the same.

### Common Mistakes

- Using plain BFS, which minimises the number of steps instead of the largest step.
- Adding the differences instead of taking their maximum.
- Returning when a cell is pushed instead of when it is popped.
- Forgetting the 1 x 1 grid, where the answer is 0.
- In the binary search version, setting the upper bound below the largest real difference.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| 1 x 1 grid | 0, you are already at the target. |
| Single row or single column | The largest difference between consecutive cells, since the route is forced. |
| All heights equal | 0. |
| A wall of very high cells | The best route may go far around the wall to keep every step small. |

### Interview Tips

Mention that there are three ways to solve it (binary search plus BFS, union find on sorted edges, minimax Dijkstra) and then commit to one. Showing that you see the monotonic structure is worth as much as the code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"you may also move diagonally"**, think: only the neighbour list changes, from four directions to eight; the minimax Dijkstra stays exactly the same.

### Interview Follow-up Questions

- How would you also return the route itself?
- How would you solve it with union find, adding edges from lightest to heaviest?
- What if the effort were the sum of the differences instead of the maximum?

### Pattern Connections

- Swim in Rising Water (a minimax path where the cost is the cell height).
- Path With Maximum Minimum Value (maximise the smallest value on a route).
- Network Delay Time (classic Dijkstra with sums).

> **Complexity Summary**
> 
> Trying every limit with BFS is O((R * C)^2). Binary search on the limit is O(R * C * log(maxHeight)), and minimax Dijkstra is O(R * C * log(R * C)) time with O(R * C) space.

---

## 12. Final Summary

- **Pattern:** minimax shortest path with Dijkstra.
- **Step 1:** dist[0][0] = 0, push (0, 0, 0) into a min heap.
- **Step 2:** pop the smallest effort, relax neighbours with max(effort, |height difference|), return when the target is popped.
- **Time:** O(R * C * log(R * C)); **Space:** O(R * C).

---

# Practice in the code editor

## Problem

You are a hiker preparing for an upcoming hike. You are given heights, a 2D array of size rows x columns, where heights[row][col] represents the height of cell (row, col). You are situated in the top-left cell, (0, 0), and you hope to travel to the bottom-right cell, (rows-1, columns-1) (i.e., 0-indexed). You can move up, down, left, or right, and you wish to find a route that requires the minimum effort.

A route's effort is the maximum absolute difference in heights between two consecutive cells of the route.

Return the minimum effort required to travel from the top-left cell to the bottom-right cell.

The length of the route does not matter, only its single largest step. When the grid has just one cell you are already at the destination and the effort is 0.

Input format: the first line has rows and columns. Each of the next rows lines holds one row of heights as columns integers separated by spaces.

Output format: a single integer, the minimum effort needed to travel from the top-left cell to the bottom-right cell.

## Examples

**Example 1**

```
Input:  heights = [[1,2,2],[3,8,2],[5,3,5]]
Output: 2
```

The route of [1,3,5,3,5] has a maximum absolute difference of 2 in consecutive cells. This is better than the route of [1,2,2,2,5], where the maximum absolute difference is 3.
**Example 2**

```
Input:  heights = [[1,2,3],[3,8,4],[5,3,5]]
Output: 1
```

The route of [1,2,3,4,5] has a maximum absolute difference of 1 in consecutive cells, which is better than route [1,3,5,3,5].
**Example 3**

```
Input:  heights = [[1,2,1,1,1],[1,2,1,2,1],[1,2,1,2,1],[1,2,1,2,1],[1,1,1,2,1]]
Output: 0
```

This route does not require any effort.

## Constraints

- `rows == heights.length`
- `columns == heights[i].length`
- `1 <= rows, columns <= 100`
- `1 <= heights[i][j] <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Treat each cell as a node and each pair of neighbouring cells as an edge weighted by their absolute height difference.

</details>

<details><summary>Hint 2</summary>

If a route with effort at most k exists, then one exists for every larger k too, so you could binary search k and check each guess with BFS.

</details>

<details><summary>Hint 3</summary>

Or run Dijkstra where extending a route costs max(current effort, edge weight) instead of a sum; the first time the target leaves the heap, its effort is the answer.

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
1 2 2
3 8 2
5 3 5
```

Expected output:

```
2
```
**Test 2**

Input:

```
3 3
1 2 3
3 8 4
5 3 5
```

Expected output:

```
1
```
**Test 3**

Input:

```
5 5
1 2 1 1 1
1 2 1 2 1
1 2 1 2 1
1 2 1 2 1
1 1 1 2 1
```

Expected output:

```
0
```

