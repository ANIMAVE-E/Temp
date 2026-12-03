# Number of Distinct Islands

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: graphs, dfs, hash-table, matrix · Category: Graphs

> Manually normalizing coordinates versus recording the search's own move sequence as a shape signature.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-distinct-islands  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-distinct-islands

## 1. Problem Statement

**Problem Summary:** Given a binary grid, an island is a group of 1s connected horizontally or vertically. Return the number of distinct island shapes, where two islands are considered the same shape if one can be translated, shifted without rotating or flipping, to exactly match the other.

![](../images/number-of-distinct-islands/1786176719575-216096217.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | grid, a 2D array of 0 and 1. |
| Output | An integer, the count of distinct island shapes, ignoring their position in the grid. |
| Constraint | Only translation counts as the same shape, rotated or mirrored islands are considered different shapes. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Connected component search combined with a shape signature, recording the sequence of moves made while exploring each island. |
| Difficulty | Intermediate |
| Tags | Graphs, Depth First Search, Hash Table, Matrix |
| Interview Focus | Finding a way to represent an island's shape that is independent of its position in the grid, so identical shapes at different locations are recognised as the same. |

---

## 3. Understand the Problem

This extends the standard island counting problem by asking specifically for the count of distinct shapes, meaning islands that look identical when shifted to overlap must only be counted once.

> **Imagine collecting several cardboard cutouts of different sizes and shapes, found scattered at different spots in a room. Sorting them by exact shape, regardless of where each one was originally found, means picking a fixed way to describe each cutout's outline, so identical shapes are recognised together no matter their original position.**
> 
> Analogy: Sorting Cardboard Cutouts By Shape, Not By Where They Were Found

![](../images/number-of-distinct-islands/1786176720208-623645355.png)

*Two islands with the same shape count as only one distinct shape, even at different positions*

---

## 4. Understand with Examples

### Example: a grid with two separate islands that are both simple 2 by 1 vertical strips, at different positions

| Step | Result |
|---|---|
| Both islands have the exact same shape once shifted to overlap | counted as one distinct shape |
| Answer | 1 |

### Example: a grid with one straight island and one L shaped island

| Step | Result |
|---|---|
| The straight shape and the L shape are different | counted separately |
| Answer | 2 |

### Edge case: a grid with no 1 at all

With no land cells anywhere, there are no islands to compare, so the answer is 0.

---

## 5. How Should We Think?

Comparing raw coordinates directly requires manually shifting islands to check for a match, which becomes fiddly. Recording the search itself as a shape description avoids this entirely.

> 💡 **How Should We Think?**
> 
> Observation 1: Exploring an island using depth first search, always trying directions in the same fixed order, produces a sequence of moves that depends only on the island's shape, not on where in the grid the search started.  
>   
> Observation 2: Two islands with the exact same shape, just at different positions, will produce the exact same sequence of moves when explored this way, since the relative directions taken are identical.  
>   
> Observation 3: Recording this move sequence as a string or list, including markers for backtracking steps so the shape is captured unambiguously, gives a signature that can be directly compared or stored in a set.  
>   
> Observation 4: Counting the number of distinct signatures found across every island in the grid directly gives the number of distinct island shapes.

![](../images/number-of-distinct-islands/1786176720840-875441347.png)

*The sequence of moves during the search acts as a shape signature independent of position*

Turning the search itself into a shape signature removes any need to manually align or shift coordinates to compare islands.

---

## 6. Brute Force Solution

Measure the exact coordinates of every island, then try to match islands directly by manually shifting their coordinate sets to check for an exact overlap.

### Step by step algorithm

- Find every island and record the exact coordinates of all its cells.
- Normalize each island's coordinates by shifting them so its topmost, leftmost cell sits at the origin.
- Compare these normalized coordinate sets directly, counting how many are distinct.

![](../images/number-of-distinct-islands/1786176721474-706723308.png)

*Brute force, compare raw coordinate sets after manually shifting islands to align them*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void collectIsland(vector<vector<int>>& grid, int r, int c, vector<pair<int,int>>& cells, vector<vector<bool>>& visited) {
    int rows = (int)grid.size(), cols = (int)grid[0].size();
    if (r < 0 || r >= rows || c < 0 || c >= cols || grid[r][c] == 0 || visited[r][c]) return;
    visited[r][c] = true;
    cells.push_back({r, c});
    collectIsland(grid, r - 1, c, cells, visited);
    collectIsland(grid, r + 1, c, cells, visited);
    collectIsland(grid, r, c - 1, cells, visited);
    collectIsland(grid, r, c + 1, cells, visited);
}

set<vector<pair<int,int>>> normalizedShapes;

int numDistinctIslands(vector<vector<int>>& grid) {
    int rows = (int)grid.size(), cols = (int)grid[0].size();
    vector<vector<bool>> visited(rows, vector<bool>(cols, false));
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            if (grid[r][c] == 1 && !visited[r][c]) {
                vector<pair<int,int>> cells;
                collectIsland(grid, r, c, cells, visited);
                int minR = INT_MAX, minC = INT_MAX;
                for (auto& [rr, cc] : cells) { minR = min(minR, rr); minC = min(minC, cc); }
                for (auto& cell : cells) { cell.first -= minR; cell.second -= minC; }   // manually shift to align
                sort(cells.begin(), cells.end());
                normalizedShapes.insert(cells);
            }
        }
    }
    return (int)normalizedShapes.size();
}
```

**java**

```java
import java.util.*;

public class Main {
    void collectIsland(int[][] grid, int r, int c, List<int[]> cells, boolean[][] visited) {
        int rows = grid.length, cols = grid[0].length;
        if (r < 0 || r >= rows || c < 0 || c >= cols || grid[r][c] == 0 || visited[r][c]) return;
        visited[r][c] = true;
        cells.add(new int[]{r, c});
        collectIsland(grid, r - 1, c, cells, visited);
        collectIsland(grid, r + 1, c, cells, visited);
        collectIsland(grid, r, c - 1, cells, visited);
        collectIsland(grid, r, c + 1, cells, visited);
    }

    int numDistinctIslands(int[][] grid) {
        int rows = grid.length, cols = grid[0].length;
        boolean[][] visited = new boolean[rows][cols];
        Set<String> shapes = new HashSet<>();
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (grid[r][c] == 1 && !visited[r][c]) {
                    List<int[]> cells = new ArrayList<>();
                    collectIsland(grid, r, c, cells, visited);
                    int minR = Integer.MAX_VALUE, minC = Integer.MAX_VALUE;
                    for (int[] cell : cells) { minR = Math.min(minR, cell[0]); minC = Math.min(minC, cell[1]); }
                    StringBuilder sb = new StringBuilder();
                    for (int[] cell : cells) sb.append(cell[0] - minR).append(",").append(cell[1] - minC).append(";");   // manually shift to align
                    shapes.add(sb.toString());
                }
            }
        }
        return shapes.size();
    }
}
```

**python**

```python
def collect_island(grid, r, c, cells, visited):
    rows, cols = len(grid), len(grid[0])
    if r < 0 or r >= rows or c < 0 or c >= cols or grid[r][c] == 0 or visited[r][c]:
        return
    visited[r][c] = True
    cells.append((r, c))
    collect_island(grid, r - 1, c, cells, visited)
    collect_island(grid, r + 1, c, cells, visited)
    collect_island(grid, r, c - 1, cells, visited)
    collect_island(grid, r, c + 1, cells, visited)


def num_distinct_islands(grid):
    rows, cols = len(grid), len(grid[0])
    visited = [[False] * cols for _ in range(rows)]
    shapes = set()
    for r in range(rows):
        for c in range(cols):
            if grid[r][c] == 1 and not visited[r][c]:
                cells = []
                collect_island(grid, r, c, cells, visited)
                min_r = min(cell[0] for cell in cells)
                min_c = min(cell[1] for cell in cells)
                normalized = tuple(sorted((cr - min_r, cc - min_c) for cr, cc in cells))   # manually shift to align
                shapes.add(normalized)
    return len(shapes)
```

### Why the code is written this way

- Collecting every cell of an island first, then shifting all of them by the same amount, correctly normalizes the island's position while preserving its shape.
- Sorting the normalized coordinates before storing them ensures two islands with the same shape but discovered in a different cell order still produce identical representations.

---

## 7. Analyze the Brute Force

This correctly identifies matching shapes, since normalizing by the topmost, leftmost cell and sorting guarantees identical shapes always produce identical representations.

> **Note**
> 
> **Time:** O of rows times cols, plus a sorting cost proportional to island size for each island found.  
> **Space:** O of rows times cols, for storing every island's coordinates and the set of normalized shapes.

**Limitation:** this works correctly, but computing minimums and shifting coordinates manually for every island is a bit more bookkeeping than necessary, when the search itself can already capture shape directly.

---

## 8. Optimize the Solution

> 💡 **Why Recording Search Moves Directly Is Simpler**
> 
> Why manual coordinate shifting is more work than needed: the search process itself, if always exploring directions in the same fixed order, already produces a description of an island's shape without needing any separate normalization step.  
>   
> What changes: during the depth first search over each island, record the sequence of moves taken, including a marker when backtracking out of a dead end, and use this move sequence directly as the shape's signature.

For each unvisited land cell, start a depth first search, appending a character for each direction moved into, and a distinct marker character when backtracking out of a cell with no further unvisited neighbours. Use the resulting string as this island's shape signature, and store it in a set to count only distinct signatures.

---

## 9. Optimized Solution

Since the search always tries directions in the same fixed order, two islands with the exact same shape naturally produce the exact same move sequence, without any coordinate arithmetic needed.

### Dry run for two 2 by 1 vertical islands at different positions

| Island | Search Moves Recorded | Signature |
|---|---|---|
| first island | move down, backtrack, backtrack | D b b |
| second island | move down, backtrack, backtrack | D b b |

![](../images/number-of-distinct-islands/1786176722224-745007982.png)

*Identical sequences of search moves mean the islands share the exact same shape*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void dfsSignature(vector<vector<int>>& grid, int r, int c, char dir, string& signature) {
    int rows = (int)grid.size(), cols = (int)grid[0].size();
    if (r < 0 || r >= rows || c < 0 || c >= cols || grid[r][c] == 0) return;
    grid[r][c] = 0;                          // sink so it is never revisited
    signature += dir;                          // record the move that led here
    dfsSignature(grid, r - 1, c, 'U', signature);
    dfsSignature(grid, r + 1, c, 'D', signature);
    dfsSignature(grid, r, c - 1, 'L', signature);
    dfsSignature(grid, r, c + 1, 'R', signature);
    signature += 'b';                          // mark backtracking out of this cell
}

int numDistinctIslands(vector<vector<int>>& grid) {
    int rows = (int)grid.size(), cols = (int)grid[0].size();
    set<string> shapes;
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            if (grid[r][c] == 1) {
                string signature;
                dfsSignature(grid, r, c, 'S', signature);   // S marks the starting cell
                shapes.insert(signature);
            }
        }
    }
    return (int)shapes.size();
}
```

**java**

```java
import java.util.*;

public class Main {
    void dfsSignature(int[][] grid, int r, int c, char dir, StringBuilder signature) {
        int rows = grid.length, cols = grid[0].length;
        if (r < 0 || r >= rows || c < 0 || c >= cols || grid[r][c] == 0) return;
        grid[r][c] = 0;                            // sink so it is never revisited
        signature.append(dir);                        // record the move that led here
        dfsSignature(grid, r - 1, c, 'U', signature);
        dfsSignature(grid, r + 1, c, 'D', signature);
        dfsSignature(grid, r, c - 1, 'L', signature);
        dfsSignature(grid, r, c + 1, 'R', signature);
        signature.append('b');                        // mark backtracking out of this cell
    }

    int numDistinctIslands(int[][] grid) {
        int rows = grid.length, cols = grid[0].length;
        Set<String> shapes = new HashSet<>();
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (grid[r][c] == 1) {
                    StringBuilder signature = new StringBuilder();
                    dfsSignature(grid, r, c, 'S', signature);   // S marks the starting cell
                    shapes.add(signature.toString());
                }
            }
        }
        return shapes.size();
    }
}
```

**python**

```python
def dfs_signature(grid, r, c, direction, signature):
    rows, cols = len(grid), len(grid[0])
    if r < 0 or r >= rows or c < 0 or c >= cols or grid[r][c] == 0:
        return
    grid[r][c] = 0                        # sink so it is never revisited
    signature.append(direction)            # record the move that led here
    dfs_signature(grid, r - 1, c, 'U', signature)
    dfs_signature(grid, r + 1, c, 'D', signature)
    dfs_signature(grid, r, c - 1, 'L', signature)
    dfs_signature(grid, r, c + 1, 'R', signature)
    signature.append('b')                  # mark backtracking out of this cell


def num_distinct_islands(grid):
    rows, cols = len(grid), len(grid[0])
    shapes = set()
    for r in range(rows):
        for c in range(cols):
            if grid[r][c] == 1:
                signature = []
                dfs_signature(grid, r, c, 'S', signature)   # S marks the starting cell
                shapes.add("".join(signature))
    return len(shapes)
```

### Why This Works

Since the search always attempts directions in the same fixed order, up, down, left, right, two islands with identical shapes will always trigger the exact same sequence of successful moves and backtracks, regardless of their absolute position in the grid. Including a distinct backtrack marker is what prevents different shapes from accidentally producing the same signature by ambiguity in how the moves alone would otherwise be read.

> **Note**
> 
> **Time:** O of rows times cols, since every cell is visited and appended to a signature exactly once.  
> **Space:** O of rows times cols, for the signatures and the recursion stack in the worst case.

---

## 10. Complexity Comparison

![](../images/number-of-distinct-islands/1786176722856-58440330.png)

*A move sequence signature naturally ignores position, making shape comparison simple and fast*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Normalize coordinates manually | O of rows times cols, plus sorting per island | O of rows times cols | Correct, a bit more bookkeeping. |
| Record search move sequence as signature | O of rows times cols | O of rows times cols | This is the expected solution, simpler to implement directly. |

---

## 11. Key Takeaways

This problem is a strong example of turning a geometric shape comparison into a string comparison, by carefully designing what information a search records as it runs.

### Common Mistakes

- Forgetting the backtrack marker, which can make two genuinely different shapes accidentally produce the same move sequence.
- Not fixing a consistent order for trying directions, which would break the guarantee that identical shapes always produce identical signatures.
- Confusing this with island counting alone, forgetting the requirement to compare shapes, not just count separate islands.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Grid with no 1 at all | The answer is 0. |
| Every island the same shape but at different positions | All counted together as a single distinct shape. |
| Rotated or mirrored versions of the same shape | Counted as different shapes, since only translation counts as identical here. |

### Interview Tips

Explain clearly why a search order fixed in advance, combined with a backtrack marker, gives an unambiguous shape signature, since this specific design choice is the key insight interviewers want to see justified.

> **Note**
> 
> If the interviewer asks **"how would you also count shapes that match after rotation or reflection"**, think: generate all rotated and reflected versions of each island's normalized coordinates, and treat them as the same shape if any of those versions match, a related but more involved variation.

### Interview Follow-up Questions

- How would you also count islands that match under rotation or reflection, not just translation?
- How would you return one representative example of each distinct shape found?
- What changes if diagonal connections were also allowed?

### Pattern Connections

- Number of Islands and Max Area of Island, which use the same connected component search without any shape comparison.
- Any problem that needs to compare structures for equality regardless of position, where a carefully designed signature often works better than direct coordinate comparison.

> **Note**
> 
> Brute force: O of rows times cols time with extra sorting, O of rows times cols space. Optimized: O of rows times cols time, O of rows times cols space.

---

## 12. Final Summary

- **Pattern:** connected component search combined with a move sequence signature that captures shape independent of position.
- **Core Idea:** exploring each island in a fixed direction order, recording moves and backtracks, produces identical signatures for identical shapes.
- **Time:** O of rows times cols for both approaches.
- **Space:** O of rows times cols for both approaches.
- **Most Important Observation:** a fixed search order plus a backtrack marker gives an unambiguous, position independent description of a shape.
- **Interview Difficulty:** medium, the shape signature idea is the key leap once basic island counting is understood.
- **One line memory trick:** record the search's moves and backtracks as a string, identical shapes produce identical strings.

---

# Practice in the code editor

## Problem

You are given an m x n binary matrix grid. An island is a group of 1's (representing land) connected 4-directionally (horizontal or vertical). You may assume all four edges of the grid are surrounded by water.

An island is considered to be the same as another if and only if one island can be translated (and not rotated or reflected) to equal the other.

Return the number of distinct islands.

Two islands have the same shape when shifting one of them up, down, left or right by some amount makes it cover exactly the same set of cells as the other. Rotating or mirroring an island is not allowed, so an L shape and its mirror image count as two different islands. Cells that touch only at a corner are not connected. If the grid contains no land, the answer is 0.

Input format: The first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n space-separated values, each 0 or 1, giving the rows of the grid from top to bottom.

Output format: Print a single integer: the number of distinct island shapes.

## Examples

**Example 1**

```
Input:  grid = [[1,1,0,0,0],[1,1,0,0,0],[0,0,0,1,1],[0,0,0,1,1]]
Output: 1
```

There are two islands and both are 2 x 2 squares. Shifting the top left square down by 2 and right by 3 gives the bottom right square, so there is only 1 distinct shape.
**Example 2**

```
Input:  grid = [[1,1,0,1,1],[1,0,0,0,0],[0,0,0,0,1],[1,1,0,1,1]]
Output: 3
```

There are four islands: an L shape in the top left, a horizontal pair in the top right, a horizontal pair in the bottom left, and an L shape turned by 180 degrees in the bottom right. The two pairs have the same shape, but the two L shapes differ because rotation is not allowed, so there are 3 distinct islands.
**Example 3**

```
Input:  grid = [[1,0,1],[0,0,0],[1,0,1]]
Output: 1
```

The four corner cells are four separate islands, since corner cells do not touch. Each is a single cell, so they all have the same shape.

## Constraints

- `m == grid.length`
- `n == grid[i].length`
- `1 <= m, n <= 50`
- `grid[i][j] is either 0 or 1`

## Hints

<details><summary>Hint 1</summary>

Describe each island by its cells relative to its first cell.

</details>

<details><summary>Hint 2</summary>

Collect those shapes in a set.

</details>

<details><summary>Hint 3</summary>

The answer is the size of the set.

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
1 1 0 0 0
1 1 0 0 0
0 0 0 1 1
0 0 0 1 1
```

Expected output:

```
1
```

