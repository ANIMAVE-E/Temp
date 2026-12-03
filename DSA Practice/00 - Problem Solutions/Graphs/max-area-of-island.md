# Max Area of Island

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: graphs, dfs, matrix · Category: Graphs

> A visited grid versus sinking counted cells in place, both measuring every island exactly once.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/max-area-of-island  
Code editor: https://algorithmxlr8.io/solve-dsa/max-area-of-island

## 1. Problem Statement

**Problem Summary:** Given an m by n binary grid, an island is a group of 1s connected horizontally or vertically, and each cell outside the grid is considered surrounded by 0. Return the maximum area of an island in the grid, or 0 if there is no island at all.

![](../images/max-area-of-island/1786176314446-245453162.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | grid, a 2D array containing only 0 and 1. |
| Output | An integer, the area of the largest connected island, counted in number of cells. |
| Constraint | Connections are only up, down, left, or right, never diagonal. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Connected component search on a grid, using depth first or breadth first search, measuring each island's size exactly once. |
| Difficulty | Intermediate |
| Tags | Graphs, Depth First Search, Matrix |
| Interview Focus | Marking cells visited as they are counted, so no island is measured more than once and no infinite loop occurs on cyclic connections. |

---

## 3. Understand the Problem

This problem asks for the size of the largest connected group of 1s in the grid, treating the grid as a graph where each land cell is connected to its land neighbours.

> **Imagine a map made up of square land and water tiles, where islands are groups of land tiles touching edge to edge, not just at corners. Measuring the largest island means picking a land tile, spreading outward across every connected land tile, counting them, and doing this once for every separate island on the map.**
> 
> Analogy: Measuring The Largest Island On A Map Made Of Land And Water Tiles

![](../images/max-area-of-island/1786176315410-826045384.png)

*Cells connected up, down, left, or right belong to the same island*

---

## 4. Understand with Examples

### Example: a grid containing one large connected island of 1s and a few isolated single 1 cells

| Step | Result |
|---|---|
| The large connected island has area 6 | measured through one search |
| Each isolated 1 has area 1 | measured separately |
| Answer | 6, the largest island found |

### Example: a grid entirely made of 0

| Step | Result |
|---|---|
| No 1 exists anywhere | no island exists |
| Answer | 0 |

### Edge case: a grid that is a single cell containing 1

This single cell forms its own island with area exactly 1, since there are no neighbours to connect to.

---

## 5. How Should We Think?

Measuring every island correctly, exactly once, is the central challenge, since without care the same island could be counted multiple times, or the search could loop forever on already visited cells.

> 💡 **How Should We Think?**
> 
> Observation 1: Every island is a connected group of 1 cells, so starting from any one of its cells and expanding outward through connected 1 neighbours will eventually reach every cell in that island.  
>   
> Observation 2: Once a cell has been counted as part of an island, it must never be counted again, either for that same island or, mistakenly, for a different search later, which is why marking visited cells matters.  
>   
> Observation 3: Scanning the whole grid once, and starting a fresh search only from cells that are both a 1 and not yet visited, guarantees every island is found and measured exactly one time.  
>   
> Observation 4: The area of an island is simply the count of cells visited during the single search that started from any one of its cells.

![](../images/max-area-of-island/1786176316143-530026843.png)

*One search per island, marking cells visited so each island is measured exactly once*

Marking cells visited as soon as they are counted is what turns a simple search into a correct, single pass measurement of every island.

---

## 6. Brute Force Solution

For every single cell that is a 1, search outward from it to measure the full island it belongs to, and track the largest area found.

### Step by step algorithm

- Scan every cell in the grid.
- For every cell that is a 1, search outward through connected 1 neighbours, counting the total size of that island.
- Keep the largest island size found across all these searches.

![](../images/max-area-of-island/1786176316812-688390481.png)

*Brute force, a fresh search from every unvisited 1 in the grid*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int areaOfIsland(vector<vector<int>>& grid, int r, int c, vector<vector<bool>>& visited) {
    int rows = (int)grid.size(), cols = (int)grid[0].size();
    if (r < 0 || r >= rows || c < 0 || c >= cols || grid[r][c] == 0 || visited[r][c]) return 0;
    visited[r][c] = true;
    return 1 + areaOfIsland(grid, r - 1, c, visited) + areaOfIsland(grid, r + 1, c, visited)
             + areaOfIsland(grid, r, c - 1, visited) + areaOfIsland(grid, r, c + 1, visited);
}

int maxAreaOfIsland(vector<vector<int>>& grid) {
    int rows = (int)grid.size(), cols = (int)grid[0].size();
    vector<vector<bool>> visited(rows, vector<bool>(cols, false));
    int best = 0;
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            if (grid[r][c] == 1 && !visited[r][c]) {
                best = max(best, areaOfIsland(grid, r, c, visited));   // a fresh measured search per island
            }
        }
    }
    return best;
}
```

**java**

```java
public class Main {
    int areaOfIsland(int[][] grid, int r, int c, boolean[][] visited) {
        int rows = grid.length, cols = grid[0].length;
        if (r < 0 || r >= rows || c < 0 || c >= cols || grid[r][c] == 0 || visited[r][c]) return 0;
        visited[r][c] = true;
        return 1 + areaOfIsland(grid, r - 1, c, visited) + areaOfIsland(grid, r + 1, c, visited)
                 + areaOfIsland(grid, r, c - 1, visited) + areaOfIsland(grid, r, c + 1, visited);
    }

    int maxAreaOfIsland(int[][] grid) {
        int rows = grid.length, cols = grid[0].length;
        boolean[][] visited = new boolean[rows][cols];
        int best = 0;
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (grid[r][c] == 1 && !visited[r][c]) {
                    best = Math.max(best, areaOfIsland(grid, r, c, visited));   // a fresh measured search per island
                }
            }
        }
        return best;
    }
}
```

**python**

```python
def area_of_island(grid, r, c, visited):
    rows, cols = len(grid), len(grid[0])
    if r < 0 or r >= rows or c < 0 or c >= cols or grid[r][c] == 0 or visited[r][c]:
        return 0
    visited[r][c] = True
    return (1 + area_of_island(grid, r - 1, c, visited) + area_of_island(grid, r + 1, c, visited)
              + area_of_island(grid, r, c - 1, visited) + area_of_island(grid, r, c + 1, visited))


def max_area_of_island(grid):
    rows, cols = len(grid), len(grid[0])
    visited = [[False] * cols for _ in range(rows)]
    best = 0
    for r in range(rows):
        for c in range(cols):
            if grid[r][c] == 1 and not visited[r][c]:
                best = max(best, area_of_island(grid, r, c, visited))   # a fresh measured search per island
    return best
```

### Why the code is written this way

- The recursive search naturally counts one for the current cell plus the areas returned from all four neighbouring directions.
- Checking visited before starting a new search from the outer loop guarantees no island is measured a second time.

---

## 7. Analyze the Brute Force

This is already essentially the efficient solution, since each cell is visited and counted exactly once thanks to the visited marking.

> **Note**
> 
> **Time:** O of rows times cols, since every cell is visited exactly once across all searches combined.  
> **Space:** O of rows times cols, for the visited grid and the recursion stack in the worst case.

**Limitation:** this solution is actually already close to optimal, the main thing worth double checking is that visited marking happens immediately, not after some delay, which could otherwise allow a cell to be explored more than once.

---

## 8. Optimize the Solution

> 💡 **A Small Simplification, Sinking Counted Islands**
> 
> What is already efficient here: since every cell is marked visited the moment it is counted, no cell is ever explored twice across the entire grid scan, making this approach already linear in the grid size.  
>   
> What can still be simplified: the visited grid can be avoided entirely by directly overwriting counted 1 cells to 0 in the input grid itself, since a cell that has already been counted should never be treated as land again.

Instead of a separate visited grid, overwrite each 1 cell to 0 the moment it is counted during the search. This means a counted cell naturally looks like water to any future search, without needing a second grid to track this information.

---

## 9. Optimized Solution

Reusing the input grid itself to mark visited cells removes the need for a separate visited structure, while keeping the exact same linear time behaviour.

### Dry run for a grid with one island of three connected 1 cells

| Step | What Happens |
|---|---|
| Search starts at the first 1 found | cell is counted and immediately turned to 0 |
| Search expands to its connected neighbours | each one is counted and turned to 0 as it is visited |
| No more connected 1 cells remain | search for this island ends, total area returned |

![](../images/max-area-of-island/1786176318043-495508228.png)

*The search naturally stops once the whole connected island has been counted*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int areaOfIsland(vector<vector<int>>& grid, int r, int c) {
    int rows = (int)grid.size(), cols = (int)grid[0].size();
    if (r < 0 || r >= rows || c < 0 || c >= cols || grid[r][c] == 0) return 0;
    grid[r][c] = 0;                     // sink this cell so it is never counted again
    return 1 + areaOfIsland(grid, r - 1, c) + areaOfIsland(grid, r + 1, c)
             + areaOfIsland(grid, r, c - 1) + areaOfIsland(grid, r, c + 1);
}

int maxAreaOfIsland(vector<vector<int>>& grid) {
    int rows = (int)grid.size(), cols = (int)grid[0].size();
    int best = 0;
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            if (grid[r][c] == 1) {
                best = max(best, areaOfIsland(grid, r, c));
            }
        }
    }
    return best;
}
```

**java**

```java
public class Main {
    int areaOfIsland(int[][] grid, int r, int c) {
        int rows = grid.length, cols = grid[0].length;
        if (r < 0 || r >= rows || c < 0 || c >= cols || grid[r][c] == 0) return 0;
        grid[r][c] = 0;                       // sink this cell so it is never counted again
        return 1 + areaOfIsland(grid, r - 1, c) + areaOfIsland(grid, r + 1, c)
                 + areaOfIsland(grid, r, c - 1) + areaOfIsland(grid, r, c + 1);
    }

    int maxAreaOfIsland(int[][] grid) {
        int rows = grid.length, cols = grid[0].length;
        int best = 0;
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (grid[r][c] == 1) {
                    best = Math.max(best, areaOfIsland(grid, r, c));
                }
            }
        }
        return best;
    }
}
```

**python**

```python
def area_of_island(grid, r, c):
    rows, cols = len(grid), len(grid[0])
    if r < 0 or r >= rows or c < 0 or c >= cols or grid[r][c] == 0:
        return 0
    grid[r][c] = 0                    # sink this cell so it is never counted again
    return (1 + area_of_island(grid, r - 1, c) + area_of_island(grid, r + 1, c)
              + area_of_island(grid, r, c - 1) + area_of_island(grid, r, c + 1))


def max_area_of_island(grid):
    rows, cols = len(grid), len(grid[0])
    best = 0
    for r in range(rows):
        for c in range(cols):
            if grid[r][c] == 1:
                best = max(best, area_of_island(grid, r, c))
    return best
```

### Why This Works

Turning a counted 1 cell into a 0 immediately means the search can never mistake it for unexplored land again, whether from the current search continuing or a completely different search starting later. Since every cell is sunk exactly once, the total work across the whole grid remains proportional to its size, and no separate visited structure is needed at all.

> **Note**
> 
> **Time:** O of rows times cols, each cell is visited and sunk exactly once.  
> **Space:** O of rows times cols, for the recursion stack in the worst case of one enormous island.

---

## 10. Complexity Comparison

![](../images/max-area-of-island/1786176319109-50739379.png)

*Marking cells as visited is what keeps this a single efficient pass over the grid*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Separate visited grid | O of rows times cols | O of rows times cols, two grids | Correct and clear, a fine first answer. |
| Sink counted cells in place | O of rows times cols | O of rows times cols, one grid plus recursion | Slightly leaner, avoids a second grid. |

---

## 11. Key Takeaways

This problem is the standard template for measuring connected components on a grid, a pattern reused constantly across island counting and area style questions.

### Common Mistakes

- Forgetting to mark a cell visited or sunk immediately, which can cause infinite recursion on cyclic connections.
- Starting a new search from a cell that has already been counted as part of an earlier island, inflating the measured area.
- Allowing diagonal neighbours to count as connected, when only up, down, left, and right connections are valid here.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Grid with no 1 at all | The answer is 0, there is no island to measure. |
| Entire grid is one connected island | The area equals the total number of cells in the grid. |
| Many small isolated islands of size 1 | The answer is simply 1, the largest of these tiny islands. |

### Interview Tips

Mention early that this is essentially Number of Islands with a size measurement added, since interviewers appreciate seeing that connection made explicitly rather than treating it as an unrelated problem.

> **Note**
> 
> If the interviewer asks **"how would you avoid modifying the input grid"**, think: use a separate visited grid instead of sinking cells in place, trading a little extra memory for leaving the original input untouched.

### Interview Follow-up Questions

- How would you return the actual shape or coordinates of the largest island, not just its area?
- How would you solve this iteratively using a stack or queue instead of recursion, to avoid deep recursion on large grids?
- What changes if diagonal connections were also allowed?

### Pattern Connections

- Number of Islands, the closely related problem that counts islands rather than measuring their sizes.
- Number of Distinct Islands, which extends this same connected component search to also compare island shapes.

> **Note**
> 
> Both solutions: O of rows times cols time, O of rows times cols space.

---

## 12. Final Summary

- **Pattern:** connected component search on a grid, measuring each island's size through a single marked search.
- **Core Idea:** starting from any unvisited land cell and expanding through connected land neighbours measures that entire island exactly once.
- **Time:** O of rows times cols for both approaches.
- **Space:** O of rows times cols for both, whether using a separate visited grid or sinking cells in place.
- **Most Important Observation:** marking a cell as visited the instant it is counted is what guarantees each island is measured exactly once.
- **Interview Difficulty:** easy to medium, a natural extension of Number of Islands.
- **One line memory trick:** search outward from each unvisited land cell, counting and sinking as you go.

---

# Practice in the code editor

## Problem

You are given an m x n binary matrix grid. An island is a group of 1's (representing land) connected 4-directionally (horizontal or vertical). You may assume all four edges of the grid are surrounded by water.

The area of an island is the number of cells with a value 1 in the island.

Return the maximum area of an island in grid. If there is no island, return 0.

Two land cells belong to the same island only if you can walk from one to the other through land cells, moving up, down, left or right one step at a time. Cells that touch only at a corner (diagonally) are not connected, so they form separate islands.

Input format: The first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n values (0 or 1) separated by spaces.

Output format: Print a single integer, the largest island area.

## Examples

**Example 1**

```
Input:  grid = [[0,0,1,0,0,0,0,1,0,0,0,0,0],[0,0,0,0,0,0,0,1,1,1,0,0,0],[0,1,1,0,1,0,0,0,0,0,0,0,0],[0,1,0,0,1,1,0,0,1,0,1,0,0],[0,1,0,0,1,1,0,0,1,1,1,0,0],[0,0,0,0,0,0,0,0,0,0,1,0,0],[0,0,0,0,0,0,0,1,1,1,0,0,0],[0,0,0,0,0,0,0,1,1,0,0,0,0]]
Output: 6
```

The island in rows 3 to 5 around columns 8 to 10 has 6 cells: (3,8), (4,8), (4,9), (4,10), (3,10) and (5,10). The answer is not 11, because the island must be connected 4-directionally.
**Example 2**

```
Input:  grid = [[0,0,0,0,0,0,0,0]]
Output: 0
```

There is no land at all, so there is no island and the answer is 0.
**Example 3**

```
Input:  grid = [[1,0,1],[0,1,0],[1,0,1]]
Output: 1
```

The five land cells only touch each other diagonally, so each one is its own island of area 1.

## Constraints

- `m == grid.length`
- `n == grid[i].length`
- `1 <= m, n <= 50`
- `grid[i][j] is either 0 or 1`

## Hints

<details><summary>Hint 1</summary>

Run DFS or BFS from every unvisited land cell.

</details>

<details><summary>Hint 2</summary>

Count the cells reached in each search.

</details>

<details><summary>Hint 3</summary>

Keep the largest count.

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
8 13
0 0 1 0 0 0 0 1 0 0 0 0 0
0 0 0 0 0 0 0 1 1 1 0 0 0
0 1 1 0 1 0 0 0 0 0 0 0 0
0 1 0 0 1 1 0 0 1 0 1 0 0
0 1 0 0 1 1 0 0 1 1 1 0 0
0 0 0 0 0 0 0 0 0 0 1 0 0
0 0 0 0 0 0 0 1 1 1 0 0 0
0 0 0 0 0 0 0 1 1 0 0 0 0
```

Expected output:

```
6
```

