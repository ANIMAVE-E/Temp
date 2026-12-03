# Lakes

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: dsu, union-find · Category: Dsu Union Find

> Find the largest lake volume in a water depth grid, by grouping directly connected positive depth cells using union find and tracking each group's summed depth.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1829e-tree-lakes  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1829e-tree-lakes

## Problem Statement

Given a grid of non-negative integers representing water depth, a lake is a set of cells, each with a positive depth, that are all connected to each other through up, down, left, or right moves, never stepping on a cell with depth 0. The volume of a lake is the sum of the depths of every cell it contains. Find the largest possible volume among all lakes in the grid.

![A lake consists of every positive depth cell reachable from any other cell in it through up, down, left, or right moves, never crossing a depth zero cell.](../images/cf-1829e-tree-lakes/1786301171459-166180721.png)

*A lake consists of every positive depth cell reachable from any other cell in it through up, down, left, or right moves, never crossing a depth zero cell.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum total depth among all connected groups of positive depth cells in a grid, connected through direct up, down, left, or right moves. |
| Input | Multiple test cases, each giving grid dimensions n and m, followed by the grid of depths. |
| Output | For each test case, the largest lake volume found. |
| Constraints | n and m are each up to 1000, with the total number of cells across all test cases bounded by 1000000. |
| Requirements | Only positive depth cells can belong to a lake, and connectivity is limited strictly to the 4 direct neighboring directions. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Union find, grouping positive depth cells into connected components based on their direct neighbors and tracking each group's total depth. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find |
| Interview Focus | Recognizing that grouping cells into connected components using a union find structure directly mirrors the definition of a lake, and that tracking a running total depth per group makes finding the maximum volume immediate. |

---

## Understand the Problem

Since a lake is defined exactly as a maximal group of positive depth cells connected through direct neighboring moves, this is precisely a connected components problem, where every positive depth cell is a node and an edge connects any 2 directly adjacent positive depth cells. Processing every cell and unioning it with its right and downward neighbors whenever both are positive depth cells correctly builds up every lake as a single connected group, and tracking the sum of depths within each group directly gives every lake's volume.

> **A Simple Way to Picture This**
> 
> Picture pouring water onto a landscape and watching which puddles naturally merge together wherever they touch directly, never diagonally. Each merged puddle's total volume is simply the sum of everything that flowed into it, and finding the single biggest puddle is exactly what the problem is asking.

---

## Understand with Examples

### Example: grid = [[1, 2, 0], [3, 4, 0], [0, 0, 5]]

The cells holding 1, 2, 3, and 4 are all mutually connected through direct neighboring moves, forming 1 lake with a total volume of 1 plus 2 plus 3 plus 4, which is 10. The cell holding 5 sits isolated, surrounded by depth 0 cells, forming its own separate lake with a volume of just 5. The largest of these 2 lakes has a volume of 10, matching the expected output.

![Grouping directly connected positive depth cells together and summing each group's depths reveals every lake's total volume.](../images/cf-1829e-tree-lakes/1786301173669-926353765.png)

*Grouping directly connected positive depth cells together and summing each group's depths reveals every lake's total volume.*

### Example: grid = [[0]]

With the single cell holding a depth of 0, there are no positive depth cells at all, meaning no lake exists anywhere in the grid, giving a maximum volume of 0, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a lake is exactly a connected component of positive depth cells, where connectivity is defined strictly through direct up, down, left, or right neighboring moves.  
>   
> Observation 2: processing every cell in the grid and unioning it with its immediate right neighbor and immediate downward neighbor, whenever both cells hold a positive depth, correctly builds up every connected component using a union find structure.  
>   
> Observation 3: maintaining a running sum of depths for each group, updated whenever 2 groups are merged together, directly tracks every lake's total volume as the structure is built.  
>   
> Observation 4: after processing the entire grid, the answer is simply the largest running sum found across every distinct group that was ever formed.

![Unioning every positive depth cell with its right and downward neighbors, while tracking each group's running depth sum, directly computes every lake's volume.](../images/cf-1829e-tree-lakes/1786301175333-928648692.png)

*Unioning every positive depth cell with its right and downward neighbors, while tracking each group's running depth sum, directly computes every lake's volume.*

This turns the whole problem into a direct union find construction, processing every cell and merging it with its positive depth neighbors, while maintaining a running depth sum per group, then reporting the largest sum found.

---

## Brute Force Solution

A more roundabout way to solve this is to use a direct flood fill search, starting from each unvisited positive depth cell and exploring its entire connected group before moving to the next unvisited cell.

### Step by step algorithm

- Scan through every cell in the grid in order.
- Whenever an unvisited positive depth cell is found, start a flood fill search from it, exploring every directly connected positive depth cell.
- Sum the depths of every cell visited during this single flood fill search, marking each one as visited.
- Track the largest sum found across every separate flood fill search performed.

![Starting a fresh flood fill search from every unvisited positive depth cell directly finds every lake's volume, functionally equivalent to the union find approach.](../images/cf-1829e-tree-lakes/1786301176994-325387750.png)

*Starting a fresh flood fill search from every unvisited positive depth cell directly finds every lake's volume, functionally equivalent to the union find approach.*

**python**

```python
def brute_force(n, m, grid):
    visited = [[False] * m for _ in range(n)]
    best = 0

    def flood_fill(si, sj):
        stack = [(si, sj)]
        visited[si][sj] = True
        total = 0
        while stack:
            i, j = stack.pop()
            total += grid[i][j]
            for di, dj in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                ni, nj = i + di, j + dj
                if 0 <= ni < n and 0 <= nj < m and not visited[ni][nj] and grid[ni][nj] > 0:
                    visited[ni][nj] = True
                    stack.append((ni, nj))
        return total

    for i in range(n):
        for j in range(m):
            if grid[i][j] > 0 and not visited[i][j]:
                best = max(best, flood_fill(i, j))
    return best
```

**java**

```java
static long bruteForce(int n, int m, int[][] grid) {
    // Start a fresh flood fill search from every unvisited positive depth cell.
    // Omitted here for brevity, mirrors the direct search described above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, int m, vector<vector<int>>& grid) {
    // Start a fresh flood fill search from every unvisited positive depth cell.
    // Omitted here for brevity, mirrors the direct search described above.
    return 0;
}
```

### Why the code is written this way

- Every cell in the grid is scanned exactly once to check whether a new flood fill search should begin there.
- Each flood fill search explores every directly connected positive depth cell, summing their depths and marking them visited.
- The largest total found across every separate flood fill search is tracked as the final answer.

---

## Analyze the Brute Force

This method is correct and actually already efficient, since every cell is visited exactly once across all flood fill searches combined, giving linear time relative to the total number of cells. The union find approach achieves the same overall efficiency but organizes the computation differently, processing local pairwise connections rather than exploring entire components at once.

> **Time and Space Complexity**
> 
> Time: O(n times m), since every cell is visited exactly once.  
> Space: O(n times m) for the visited tracking and the recursion or stack used during flood fill.

Both approaches achieve the same asymptotic efficiency, but a union find structure often integrates more naturally when connectivity needs to be built incrementally or combined with other operations, making it a valuable alternative technique for this class of problem.

---

## Optimize the Solution

Use a union find structure, processing every cell and merging it with its right and downward neighbors whenever both hold a positive depth, while tracking each group's running depth sum.

- Initialize a union find structure with 1 node per grid cell, along with an array tracking each node's own depth as its initial group sum.
- For every cell holding a positive depth, check its right neighbor and downward neighbor.
- If either neighbor also holds a positive depth, union the current cell with that neighbor, combining their group sums.
- After processing the entire grid, report the largest group sum found among every group that contains at least 1 positive depth cell.

---

## Optimized Solution

### Dry run for grid = [[0, 1, 1], [1, 0, 1], [1, 1, 1]]

Processing every cell and unioning positive depth neighbors, the cells holding value 1 at positions across the ring shaped pattern all eventually merge into a single connected group, since each one has a direct positive depth neighbor somewhere along the ring. The final group sum for this single lake is 1 added together 7 times, giving a total of 7, matching the expected output.

### Why This Works

Since a lake is precisely a maximal connected component of positive depth cells under direct neighboring adjacency, and a union find structure correctly and efficiently maintains connected components as pairwise unions are processed, checking only the right and downward neighbors for each cell is sufficient to eventually connect every pair of adjacent positive depth cells in the grid, since every adjacency gets covered exactly once from one direction or the other. Maintaining a running depth sum per group, updated during every union operation, directly tracks each lake's total volume as it forms.

![Union find correctly and efficiently builds every lake as a connected component, with each group's running depth sum directly giving its total volume.](../images/cf-1829e-tree-lakes/1786301178749-36818364.png)

*Union find correctly and efficiently builds every lake as a connected component, with each group's running depth sum directly giving its total volume.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n, values):
        self.parent = list(range(n))
        self.rank = [0] * n
        self.sum = values[:]

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return
        if self.rank[rx] < self.rank[ry]:
            rx, ry = ry, rx
        self.parent[ry] = rx
        self.sum[rx] += self.sum[ry]
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(n, m, grid):
    values = [grid[i][j] for i in range(n) for j in range(m)]
    dsu = DSU(n * m, values)

    def idx(i, j):
        return i * m + j

    for i in range(n):
        for j in range(m):
            if grid[i][j] == 0:
                continue
            if i + 1 < n and grid[i + 1][j] > 0:
                dsu.union(idx(i, j), idx(i + 1, j))
            if j + 1 < m and grid[i][j + 1] > 0:
                dsu.union(idx(i, j), idx(i, j + 1))

    best = 0
    for i in range(n):
        for j in range(m):
            if grid[i][j] > 0:
                best = max(best, dsu.sum[dsu.find(idx(i, j))])
    return best
```

**java**

```java
static long solve(int n, int m, int[][] grid) {
    // Build a union find structure over every cell, unioning positive
    // depth right and downward neighbors while tracking group sums.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(int n, int m, vector<vector<int>>& grid) {
    // Build a union find structure over every cell, unioning positive
    // depth right and downward neighbors while tracking group sums.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since union find with path compression and union by rank runs in nearly constant time per operation, and every cell triggers at most 2 union attempts, this approach already runs in almost linear time relative to the total number of cells, matching the theoretical lower bound since every cell must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the union find structure correctly tracks group sums during merging, reporting the largest group sum at the end is already the simplest possible final step.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (flood fill from every unvisited cell) | O(n times m) | O(n times m) | Correct and already efficient, a valid alternative approach. |
| Optimized (union find with tracked group sums) | O(n times m) with nearly constant time per union | O(n times m) | The expected answer, demonstrating the union find technique directly. |

---

## Key Takeaways

The core idea is that a lake is exactly a connected component of positive depth cells under direct neighboring adjacency, and building this connectivity using a union find structure while tracking each group's running depth sum directly and efficiently computes every lake's volume.

### Common Mistakes

- Allowing diagonal connections between cells, which the problem explicitly excludes as a valid form of adjacency.
- Forgetting to check both the right and downward neighbors for every cell, potentially missing some valid connections.
- Not correctly combining group sums during a union operation, losing track of a lake's true total volume.
- Forgetting to skip depth 0 cells entirely, since they can never belong to any lake.

### Edge Cases

| Case | Detail |
|---|---|
| Every cell in the grid has a depth of 0 | No lake exists at all, correctly giving a maximum volume of 0. |
| The entire grid is 1 single connected lake | The union find structure correctly merges every positive depth cell into 1 group. |
| Many small, disconnected lakes scattered across the grid | Each remains its own separate group, and the largest individual sum is correctly identified. |
| A grid with only 1 row or 1 column | The union find approach still works correctly, since it naturally handles any grid shape. |

### Interview Tips

This problem rewards recognizing that a lake's definition maps directly onto the standard connected components problem, and demonstrating comfort with implementing a union find structure augmented with an additional tracked value, here a running sum, alongside the standard parent and rank arrays. Explaining why checking only the right and downward neighbors suffices to capture every adjacency exactly once shows attention to implementation efficiency.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if diagonal connections were also allowed, think about how simply checking all 8 surrounding neighbors instead of just 4 would adapt the same union find approach directly.  
>   
> If they say can you solve this without union find, think about the equally valid flood fill or breadth first search based connected components approach.  
>   
> If they say what if you needed to report the size, not the volume, of the largest lake, think about tracking a running cell count per group instead of, or alongside, the depth sum.

### Interview Follow up Questions

- How would this approach change if diagonal adjacency were also allowed?
- Can you solve this using flood fill or breadth first search instead of union find, and how would the complexity compare?
- What changes if you needed to report the size, in number of cells, of the largest lake instead of its volume?
- How would you efficiently answer many queries asking for the volume of the specific lake containing a given cell?

### Pattern Connections

- Union find connected components problems, a foundational technique for grouping elements based on pairwise relationships efficiently.
- Grid based flood fill problems, where connectivity is defined through direct neighboring moves, a common alternative to union find for similar problems.
- Augmented union find problems generally, where tracking an additional value, such as a sum or count, alongside the standard structure enables answering richer questions about each group.

> **Complexity Summary**
> 
> The optimized method runs in O(n times m) time with nearly constant time per union operation, using O(n times m) space for the union find structure.

---

## Final Summary

- Pattern: union find, grouping positive depth cells into connected components based on their direct neighbors and tracking each group's total depth.
- Core Idea: a lake is exactly a connected component of positive depth cells, built directly using union find with a running depth sum tracked per group.
- Time: O(n times m) for the optimized method, matching the brute force flood fill approach.
- Space: O(n times m) for the optimized method.
- Most Important Observation: checking only the right and downward neighbor for every cell is sufficient to capture every adjacency in the grid exactly once.
- Interview Difficulty: easy, a clean introduction to union find with an augmented tracked value.
- One line memory trick: union positive depth cells with their right and down neighbors, tracking summed depth per group, report the largest.

---

# Practice in the code editor

## Problem

You are given an n by m grid a of non-negative integers. The value a_{i,j} represents the depth of water at the i-th row and the j-th column.

A lake is a set of cells such that:
- each cell in the set has a_{i,j} > 0, and
- there exists a path between any pair of cells in the lake by going up, down, left, or right a number of times and without stepping on a cell with a_{i,j} = 0.

A lake is taken as large as possible, so it is a maximal connected group of cells with positive depth. Diagonal neighbours are not connected.

The volume of a lake is the sum of depths of all the cells in the lake. Find the largest volume of a lake in the grid. If the grid has no cell with positive depth, there is no lake and the answer is 0.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing two integers n and m, the number of rows and columns. Each of the next n lines contains m integers: the depths a_{i,1}, a_{i,2}, ..., a_{i,m} of row i.

Output format: For each test case print one line with a single integer: the largest volume of a lake in the grid, or 0 if there are no lakes.

## Examples

**Example 1**

```
Input:  n = 3, m = 3, grid = [[1, 2, 0], [3, 4, 0], [0, 0, 5]]
Output: 10
```

The cells with depths 1, 2, 3 and 4 form one lake with volume 10. The cell with depth 5 touches them only diagonally, so it is a separate lake with volume 5. The largest volume is 10.
**Example 2**

```
Input:  n = 1, m = 1, grid = [[0]]
Output: 0
```

The only cell has depth 0, so there is no lake and the answer is 0.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n, m <= 1000`
- `0 <= a_{i,j} <= 1000`
- `The sum of n * m over all test cases does not exceed 10^6.`

## Hints

<details><summary>Hint 1</summary>

A lake is exactly a connected component of positive depth cells under 4-directional adjacency.

</details>

<details><summary>Hint 2</summary>

Use union find, checking each cell's right and downward neighbor.

</details>

<details><summary>Hint 3</summary>

Track a running depth sum per group, updated during every union.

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
        vector<vector<int>> grid(n, vector<int>(m));
        for (auto &row : grid) for (auto &x : row) cin >> x;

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
            int[][] grid = new int[n][m];
            for (int i = 0; i < n; i++) for (int j = 0; j < m; j++) grid[i][j] = sc.nextInt();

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
        grid = [list(map(int, input().split())) for _ in range(n)]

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
  for (let i = 0; i < n; i++) grid.push(lines[idx++].split(' ').map(Number));

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
3 3
1 2 0
3 4 0
0 0 5
```

Expected output:

```
10
```
**Test 2**

Input:

```
1
1 1
0
```

Expected output:

```
0
```

