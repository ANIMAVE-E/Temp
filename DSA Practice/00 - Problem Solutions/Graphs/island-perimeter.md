# Island Perimeter

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: graph, matrix · Category: Graphs

> Brute force to optimized: checking all four neighbor directions versus checking only top and left to avoid double-counting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/island-perimeter  
Code editor: https://algorithmxlr8.io/solve-dsa/island-perimeter

## 1. Problem Statement

**Problem Summary:** Given a grid where 1 represents land and 0 represents water, forming exactly one island (a connected group of land cells, with no lakes, no diagonal connections), return the perimeter of that island.

![](../images/island-perimeter/1785434680927-725206066.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | grid of 0s and 1s, exactly one island |
| Output | The perimeter of the island |
| Key Insight | Every land cell contributes 4 sides by default; every shared edge between two adjacent land cells removes 2 from the total (1 from each cell's count) |
| Constraints | Up to 100 by 100 grid |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Perimeter of a shape on a grid" | Counting exposed edges: every land cell contributes 4 sides, minus 2 for every pair of directly adjacent land cells (their shared internal edge) |

---

## 3. Understand the Problem

Think of each land cell as independently contributing 4 unit sides to the total perimeter. Whenever two land cells are directly adjacent (sharing an edge), that shared edge is INTERNAL to the island, not part of the perimeter, so it must be subtracted. Since each shared edge is counted twice if checking all 4 neighbors of every cell (once from each side), checking only 2 directions per cell (say, top and left) and subtracting 2 per match avoids double-counting entirely.

> **Analogy: Measuring the Outer Fence Needed Around a Cluster of Adjacent Plots**
> 
> Picture measuring how much outer fencing is needed around a cluster of adjacent land plots. Each individual plot would need fencing on all 4 sides alone, but wherever two plots sit directly next to each other, the fence between them is unnecessary (both plots already border each other), so that shared side is removed from the total needed.

![](../images/island-perimeter/1785434682842-897068526.png)

*Every land cell contributes 4 sides; subtract 2 for every direct land-land neighbor pair*

---

## 4. Understand with Examples

### Example grid: [[0,1,0,0],[1,1,1,0],[0,1,0,0],[1,1,0,0]]

Result: 16.

### Example grid: [[1]]

Result: 4 (a single land cell contributes all 4 of its sides).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Start a running perimeter total at 0.  
>   
> Observation 2: For every land cell encountered, add 4 (its default contribution as an isolated square).  
>   
> Observation 3: Check ONLY the cell directly ABOVE and the cell directly to the LEFT (not all 4 directions, to avoid double-counting the SAME shared edge from both sides); if either neighbor is also land, subtract 2 from the total (removing that shared internal edge's contribution from BOTH cells involved).  
>   
> Observation 4: After processing every cell in the grid this way, the running total is exactly the island's perimeter.

This leads to a single scan over the grid, adding 4 per land cell and subtracting 2 per direct land-land neighbor found (checking only top and left).

---

## 6. Brute Force Solution

For each land cell, check all FOUR neighboring directions individually, adding 1 to the perimeter for each neighbor that is water or out of bounds.

**python**

```python
def island_perimeter_brute(grid):
    rows, cols = len(grid), len(grid[0])
    perimeter = 0
    for r in range(rows):
        for c in range(cols):
            if grid[r][c] == 1:
                for dr, dc in [(1,0),(-1,0),(0,1),(0,-1)]:            # check ALL FOUR directions
                    nr, nc = r + dr, c + dc
                    if nr < 0 or nr >= rows or nc < 0 or nc >= cols or grid[nr][nc] == 0:
                        perimeter += 1                                     # exposed edge
    return perimeter
```

**java**

```java
// Conceptually: for each land cell, check all four neighboring
// directions individually, adding 1 to the perimeter for each neighbor
// that is water or out of bounds. Correct, and actually already quite
// efficient, but checks twice as many neighbor pairs as strictly needed
// compared to the top-and-left-only approach.
```

### Why the code is written this way

- Checking all four directions per cell directly counts every exposed edge.
- This checks each internal shared edge from BOTH sides (redundant but still correct); checking only top and left per cell, subtracting 2 per match, achieves the same result with half the neighbor checks.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(rows times cols), checking 4 neighbors per land cell.  
> **Space:** O(1) extra.

**Limitation:** checking only 2 directions per cell (top and left), and subtracting 2 for each land-land match, achieves the identical result with fewer checks per cell.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Initialize perimeter to 0. For each cell in the grid: if it is land, add 4 to the perimeter. Then check the cell directly ABOVE; if it exists and is also land, subtract 2 (removing that shared edge's double-counted contribution). Similarly check the cell directly to the LEFT; if it exists and is also land, subtract 2. After scanning the entire grid this way, the running total is the final perimeter.

Scan the grid once, adding 4 per land cell and subtracting 2 per direct land-land neighbor found, checking only top and left.

---

## 9. Optimized Solution

### Dry run for a small 1x2 grid [[1,1]]

| Cell | Action |
|---|---|
| (0,0) | add 4, no top or left neighbor, perimeter=4 |
| (0,1) | add 4 (perimeter=8), left neighbor (0,0) is land, subtract 2, perimeter=6 |

**python**

```python
def island_perimeter(grid):
    rows, cols = len(grid), len(grid[0])
    perimeter = 0
    for r in range(rows):
        for c in range(cols):
            if grid[r][c] == 1:
                perimeter += 4                                        # default contribution
                if r > 0 and grid[r - 1][c] == 1:
                    perimeter -= 2                                        # shared edge with the cell above
                if c > 0 and grid[r][c - 1] == 1:
                    perimeter -= 2                                        # shared edge with the cell to the left
    return perimeter
```

**java**

```java
public class Main {
    static int islandPerimeter(int[][] grid) {
        int rows = grid.length, cols = grid[0].length;
        int perimeter = 0;
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (grid[r][c] == 1) {
                    perimeter += 4;                                          // default contribution
                    if (r > 0 && grid[r - 1][c] == 1) perimeter -= 2;           // shared edge above
                    if (c > 0 && grid[r][c - 1] == 1) perimeter -= 2;           // shared edge to the left
                }
            }
        }
        return perimeter;
    }
}
```

**cpp**

```cpp
int islandPerimeter(vector<vector<int>>& grid) {
    int rows = grid.size(), cols = grid[0].size();
    int perimeter = 0;
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            if (grid[r][c] == 1) {
                perimeter += 4;                                              // default contribution
                if (r > 0 && grid[r - 1][c] == 1) perimeter -= 2;               // shared edge above
                if (c > 0 && grid[r][c - 1] == 1) perimeter -= 2;               // shared edge to the left
            }
        }
    }
    return perimeter;
}
```

### Why This Works

Every land cell independently contributing 4 sides correctly counts the perimeter of a completely isolated single cell; checking only the top and left neighbors (never right or bottom) and subtracting 2 for each land-land match correctly removes exactly ONE shared internal edge's double contribution per adjacent pair, without ever needing to check the same pair of cells from both directions.

> **Time and Space Complexity**
> 
> **Time:** O(rows times cols).  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check all 4 directions per land cell | O(rows times cols) | O(1) extra | Correct and already efficient. |
| Check only top and left per land cell | O(rows times cols) | O(1) extra | Slightly more elegant, same asymptotic cost. |

---

## 11. Key Takeaways

Island Perimeter is a clean introduction to the "count exposed edges by subtracting shared edges" technique on a grid, foundational for more advanced grid connectivity problems.

### Common Mistakes

- Checking all 4 directions AND subtracting for every match, which double-subtracts each shared edge instead of just once.
- Forgetting the boundary checks (r > 0, c > 0) before looking at the top and left neighbors.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single isolated land cell | Its perimeter is exactly 4. |
| A large solid rectangular block of land | Only the outer boundary cells contribute to the final perimeter, all internal shared edges cancel out. |

### Interview Tips

Explicitly stating "every land cell contributes 4, minus 2 per shared edge, checked only once per pair" clarifies both the core idea and the double-counting avoidance clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"perimeter of a connected shape on a grid"**, think: every cell contributes 4 sides, minus 2 per shared internal edge.

### Interview Follow-up Questions

- How would you solve this using DFS instead, walking the island's boundary and counting exposed edges directly during the traversal?

### Pattern Connections

- Number of Islands and Max Area of Island, other classic grid-based island problems.

> **Complexity Summary**
> 
> Both approaches cost O(rows times cols); checking only top and left per cell is a slightly more elegant way to avoid double-counting shared edges.

---

## 12. Final Summary

- **Pattern:** counting exposed edges on a grid by subtracting shared internal edges.
- **Core Idea:** every land cell contributes 4 sides; subtract 2 for every direct land-land neighbor pair found (checking only top and left avoids double-counting).
- **Time:** O(rows times cols) for both approaches.
- **Space:** O(1) extra for both.
- **Most Important Observation:** checking only 2 directions per cell (not 4) avoids double-subtracting the same shared edge.
- **Interview Difficulty:** a foundational, easy grid-counting problem.
- **One line memory trick:** 4 per land cell, minus 2 per shared edge.

---

# Practice in the code editor

## Problem

You are given row x col grid representing a map where grid[i][j] = 1 represents land and grid[i][j] = 0 represents water.

Grid cells are connected horizontally/vertically (not diagonally). The grid is completely surrounded by water, and there is exactly one island (i.e., one or more connected land cells).

The island doesn't have "lakes", meaning the water inside isn't connected to the water around the island. One cell is a square with side length 1. The grid is rectangular, width and height don't exceed 100. Determine the perimeter of the island.

The perimeter is the number of unit edges of land cells that touch water or the outside of the grid. Each land cell has 4 edges, and every edge shared by two neighbouring land cells is not part of the perimeter.

Input format: the first line contains two integers row and col. Each of the next row lines contains col space separated integers, each 0 or 1.

Output format: print a single integer, the perimeter of the island.

## Examples

**Example 1**

```
Input:  grid = [[0,1,0,0],[1,1,1,0],[0,1,0,0],[1,1,0,0]]
Output: 16
```

There are 7 land cells, giving 7 x 4 = 28 edges. There are 6 pairs of neighbouring land cells, and each pair hides 2 edges, so the perimeter is 28 - 12 = 16.
**Example 2**

```
Input:  grid = [[1]]
Output: 4
```

A single land cell has all 4 of its edges on the perimeter.

## Constraints

- `row == grid.length`
- `col == grid[i].length`
- `1 <= row, col <= 100`
- `grid[i][j] is 0 or 1`
- `There is exactly one island in grid`

## Hints

<details><summary>Hint 1</summary>

Every land cell contributes 4 sides by default.

</details>

<details><summary>Hint 2</summary>

Check only the top and left neighbor per cell, to avoid double-counting.

</details>

<details><summary>Hint 3</summary>

Subtract 2 for every direct land-land neighbor pair found.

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
0 1 0 0
1 1 1 0
0 1 0 0
1 1 0 0
```

Expected output:

```
16
```

