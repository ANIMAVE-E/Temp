# Number of Islands

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: graph, dfs, bfs, matrix · Category: Graphs

> Brute force to optimized: repeated full-grid merging scans versus DFS/BFS "sinking" each island once.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-islands  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-islands

## 1. Problem Statement

**Problem Summary:** Given an m by n grid of "1" (land) and "0" (water), return the number of islands, where an island is a group of land cells connected 4-directionally (horizontally or vertically, not diagonally).

![](../images/number-of-islands/1785434805603-587824632.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | grid of "1"s and "0"s |
| Output | Number of connected land regions (islands) |
| Goal | For every unvisited land cell, run DFS/BFS to sink its entire connected landmass, counting how many such searches start |
| Constraints | Up to 300 by 300 grid |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Count connected regions of a value on a grid" | The classic grid connected-components counting problem, solved via DFS or BFS "sinking" each discovered island |

---

## 3. Understand the Problem

This is a grid version of connected-components counting: every time an unvisited land cell is found, it must belong to a NEW island (since anything connected to a previously found island would already be marked visited). A DFS or BFS from that cell, spreading to all 4-directionally adjacent land cells and marking them visited ("sinking" them), correctly discovers and consumes the entire island in one search.

> **Analogy: Counting Separate Landmasses on a Satellite Map**
> 
> Picture counting distinct landmasses on a satellite map made of a grid of land and water pixels. Starting from any unmarked land pixel, spreading outward through every directly touching land pixel and marking them all as "counted" reveals the full extent of one landmass before moving to look for the next one.

![](../images/number-of-islands/1785434807503-269047879.png)

*Each unvisited land cell starts a new island; DFS/BFS sinks the entire connected landmass*

---

## 4. Understand with Examples

### Example grid: [["1","1","1","1","0"],["1","1","0","1","0"],["1","1","0","0","0"],["0","0","0","0","0"]]

Result: 1 (one large connected landmass).

### Example grid: [["1","1","0","0","0"],["1","1","0","0","0"],["0","0","1","0","0"],["0","0","0","1","1"]]

Result: 3 (three separate islands).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Scanning the grid cell by cell, any land cell not yet visited must belong to an island not yet counted.  
>   
> Observation 2: Running DFS (or BFS) from that cell, recursively visiting every 4-directionally adjacent land cell and marking each visited (for instance, by changing it to water, or using a separate visited array), correctly discovers the ENTIRE connected island in one search.  
>   
> Observation 3: Incrementing a counter each time such a fresh search is STARTED (not for every cell visited) correctly counts the total number of distinct islands.

This leads to scanning every cell, running DFS/BFS from each still-unvisited land cell, and counting how many such searches are started.

---

## 6. Brute Force Solution

Conceptually, repeatedly scan the entire grid, merging any two land cells into the same group whenever a new direct connection between different groups is discovered, looping until a full scan produces no further merges.

**python**

```python
def num_islands_brute(grid):
    rows, cols = len(grid), len(grid[0])
    group = {}
    next_id = 0
    for r in range(rows):
        for c in range(cols):
            if grid[r][c] == '1':
                group[(r, c)] = next_id
                next_id += 1
    changed = True
    while changed:
        changed = False
        for r in range(rows):
            for c in range(cols):
                if grid[r][c] == '1':
                    for dr, dc in [(1,0),(0,1)]:
                        nr, nc = r+dr, c+dc
                        if nr<rows and nc<cols and grid[nr][nc]=='1' and group[(nr,nc)] != group[(r,c)]:
                            old, new = group[(nr,nc)], group[(r,c)]
                            for key in group:                              # repeated full scans to merge
                                if group[key] == old:
                                    group[key] = new
                            changed = True
    return len(set(group.values()))
```

**java**

```java
// Conceptually: assign every land cell its own initial group id, then
// repeatedly scan the grid, merging groups whenever two adjacent land
// cells belong to different groups, looping until a full pass makes no
// further merges. Correct, but this repeats many redundant full scans
// compared to a single DFS/BFS per unvisited land cell.
```

### Why the code is written this way

- Repeatedly merging groups until no changes occur eventually reaches the correct grouping.
- This costs many redundant full-grid scans; a single DFS/BFS per unvisited land cell directly discovers each entire island in one pass.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O((rows times cols) squared) worst case, due to repeated full scans.  
> **Space:** O(rows times cols) for the group map.

**Limitation:** a single DFS/BFS from every still-unvisited land cell discovers each entire island in one pass, without repeated scanning.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Scan the grid cell by cell. Whenever a "1" (land) cell is found, increment the island count, then run DFS (or BFS) from that cell, recursively "sinking" it and every connected land cell (setting them to "0", or marking them visited in a separate structure) so they are never counted again. Continue scanning until every cell has been processed.

Scan the grid once, running DFS/BFS from each still-unvisited land cell, counting how many searches are started.

---

## 9. Optimized Solution

### Dry run for grid = [["1","1","0"],["0","1","0"],["0","0","1"]]

| Cell | Action |
|---|---|
| (0,0)="1" | new island, DFS sinks (0,0),(0,1),(1,1), count=1 |
| (2,2)="1" | new island, DFS sinks just (2,2), count=2 |

**python**

```python
def num_islands(grid):
    rows, cols = len(grid), len(grid[0])
    def dfs(r, c):
        if r < 0 or r >= rows or c < 0 or c >= cols or grid[r][c] != '1':
            return
        grid[r][c] = '0'                                        # sink this land cell
        dfs(r + 1, c); dfs(r - 1, c); dfs(r, c + 1); dfs(r, c - 1)
    count = 0
    for r in range(rows):
        for c in range(cols):
            if grid[r][c] == '1':
                count += 1                                          # a NEW island found
                dfs(r, c)
    return count
```

**java**

```java
public class Main {
    static char[][] grid;
    static int rows, cols;

    static int numIslands(char[][] g) {
        grid = g;
        rows = g.length;
        cols = g[0].length;
        int count = 0;
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (grid[r][c] == '1') {
                    count++;                                              // a NEW island found
                    dfs(r, c);
                }
            }
        }
        return count;
    }

    static void dfs(int r, int c) {
        if (r < 0 || r >= rows || c < 0 || c >= cols || grid[r][c] != '1') return;
        grid[r][c] = '0';                                                // sink this land cell
        dfs(r + 1, c); dfs(r - 1, c); dfs(r, c + 1); dfs(r, c - 1);
    }
}
```

**cpp**

```cpp
vector<vector<char>> grid;
int rows, cols;

void dfs(int r, int c) {
    if (r < 0 || r >= rows || c < 0 || c >= cols || grid[r][c] != '1') return;
    grid[r][c] = '0';                                                     // sink this land cell
    dfs(r + 1, c); dfs(r - 1, c); dfs(r, c + 1); dfs(r, c - 1);
}

int numIslands(vector<vector<char>>& g) {
    grid = g;
    rows = g.size();
    cols = g[0].size();
    int count = 0;
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            if (grid[r][c] == '1') {
                count++;                                                      // a NEW island found
                dfs(r, c);
            }
        }
    }
    return count;
}
```

### Why This Works

DFS (or BFS) from any land cell correctly visits and "sinks" every land cell reachable from it via 4-directional connections (its entire island), so starting a fresh search only when a land cell is STILL marked "1" (unvisited) guarantees each distinct island is discovered exactly once, and the running count of such fresh searches exactly equals the number of islands.

> **Time and Space Complexity**
> 
> **Time:** O(rows times cols).  
> **Space:** O(rows times cols) recursion depth worst case.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Repeated full-grid merging scans | O((rows times cols)^2) worst case | O(rows times cols) | Correct, but far slower. |
| DFS/BFS per unvisited land cell | O(rows times cols) | O(rows times cols) recursion depth | The expected, efficient solution. |

---

## 11. Key Takeaways

Number of Islands is the quintessential grid-based connected-components counting problem, a direct application of the flood-fill technique.

### Common Mistakes

- Using 8-directional (including diagonal) connectivity when the problem specifies only 4-directional.
- Forgetting to mark cells visited (sink them) during the DFS/BFS, causing infinite recursion or incorrect recounting.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An entirely water grid | Returns 0, no islands. |
| An entirely land grid | Returns 1, one single connected island. |

### Interview Tips

Explicitly stating "this is connected-components counting via DFS/BFS, applied to a grid instead of an adjacency list" connects this problem immediately to a familiar technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"count connected regions on a grid"**, think: DFS/BFS from each unvisited cell, counting how many searches are started.

### Interview Follow-up Questions

- How would you also find the AREA of the largest island (Max Area of Island), not just the count?

### Pattern Connections

- Flood Fill and Max Area of Island, both closely related grid DFS/BFS problems.

> **Complexity Summary**
> 
> The repeated-merging brute force costs O((rows times cols) squared) worst case; the DFS/BFS-per-unvisited-cell approach costs O(rows times cols), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** grid connected-components counting via DFS/BFS flood fill.
- **Core Idea:** every unvisited land cell starts a new island; DFS/BFS sinks its entire connected landmass.
- **Time:** O((rows times cols)^2) worst case for the brute force, O(rows times cols) for the DFS/BFS approach.
- **Space:** O(rows times cols) for both.
- **Most Important Observation:** a fresh search should only start from a genuinely unvisited land cell.
- **Interview Difficulty:** a very frequently asked, foundational medium-level grid DFS/BFS problem.
- **One line memory trick:** sink each island once, count the sinks.

---

# Practice in the code editor

## Problem

Given an m x n 2D binary grid grid which represents a map of '1's (land) and '0's (water), return the number of islands.

An island is surrounded by water and is formed by connecting adjacent lands horizontally or vertically. You may assume all four edges of the grid are all surrounded by water.

Two land cells belong to the same island when you can walk from one to the other through land cells, moving only up, down, left or right. Cells that touch only at a corner are not connected. A single land cell with water on all four sides is an island by itself. If the grid contains no land, the answer is 0.

Input format: The first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n space-separated values, each 0 or 1, giving the rows of the grid from top to bottom.

Output format: Print a single integer: the number of islands.

## Examples

**Example 1**

```
Input:  grid = [["1","1","1","1","0"],["1","1","0","1","0"],["1","1","0","0","0"],["0","0","0","0","0"]]
Output: 1
```

All the land cells are connected horizontally or vertically, so they form a single island.
**Example 2**

```
Input:  grid = [["1","1","0","0","0"],["1","1","0","0","0"],["0","0","1","0","0"],["0","0","0","1","1"]]
Output: 3
```

The 2 x 2 block in the top left is one island, the single cell in the middle is a second island, and the two cells in the bottom right are a third. The middle cell touches the others only at corners, so it is separate.

## Constraints

- `m == grid.length`
- `n == grid[i].length`
- `1 <= m, n <= 300`
- `grid[i][j] is '0' or '1'`

## Hints

<details><summary>Hint 1</summary>

For every unvisited land cell, run DFS/BFS.

</details>

<details><summary>Hint 2</summary>

Mark visited cells (sink them) so they are never recounted.

</details>

<details><summary>Hint 3</summary>

Count how many separate searches are started.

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
4 5
1 1 1 1 0
1 1 0 1 0
1 1 0 0 0
0 0 0 0 0
```

Expected output:

```
1
```

