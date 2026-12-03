# Minimum Path Sum

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: dynamic programming · Category: Dynamic Programming

> Brute force to optimized: recursive exploration of both moves versus a 2D bottom-up DP grid.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-path-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-path-sum

## 1. Problem Statement

**Problem Summary:** Given an m by n grid filled with non-negative numbers, find a path from the top-left to the bottom-right corner (moving only right or down) that minimizes the sum of numbers along the path.

![](../images/minimum-path-sum/1785433417126-577484847.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | grid of non-negative numbers |
| Output | The minimum sum along any valid path |
| Goal | dp[i][j] = grid value plus the cheaper of the cell above or the cell to the left |
| Constraints | Up to 200 by 200 grid |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimum sum path on a grid, moving only right or down" | A direct variant of the Unique Paths grid DP: instead of SUMMING ways from the top and left neighbors, take the MINIMUM sum from them |

---

## 3. Understand the Problem

Since only right or down moves are allowed, reaching any cell (i, j) must come from either directly above (i-1, j) or directly to the left (i, j-1). The minimum path sum to reach (i, j) is its own value plus whichever of those two neighbors offers the CHEAPER path sum so far.

> **Analogy: Finding the Cheapest Toll Route Through a City Grid, East or South Only**
> 
> Picture a city grid where every intersection charges a toll, and travel is restricted to moving east or south. The cheapest way to reach any intersection is its own toll plus the cheaper of the two possible ways to arrive there, from the north or from the west.

![](../images/minimum-path-sum/1785433419647-12964419.png)

*Cheapest path to a cell = its own value plus the cheaper of the cell above or the cell to the left*

---

## 4. Understand with Examples

### Example grid: [[1,3,1],[1,5,1],[4,2,1]]

Minimum path sum = 7 (path 1 to 3 to 1 to 1 to 1, going right, right, down, down).

### Example grid: [[1,2,3],[4,5,6]]

Minimum path sum = 12.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The top-left cell's minimum path sum is simply its own value, the starting point.  
>   
> Observation 2: Every cell in the first row can only be reached by moving right repeatedly, so its cost is the running total along that row; similarly for the first column moving down.  
>   
> Observation 3: For any other cell, since it can only be reached from above or from the left, its minimum path sum is its own value plus the SMALLER of those two neighbors' already-computed minimum path sums.

This leads to a 2D bottom-up DP grid, initializing the first row and column as running totals, and combining the minimum of the top and left neighbors for every other cell.

---

## 6. Brute Force Solution

Recursively try both possible moves (right, down) from every cell, without memoization, exploring every possible path to the destination.

**python**

```python
def min_path_sum_brute(grid, i, j):
    m, n = len(grid), len(grid[0])
    if i == m - 1 and j == n - 1:
        return grid[i][j]
    if i == m - 1:
        return grid[i][j] + min_path_sum_brute(grid, i, j + 1)      # only right possible
    if j == n - 1:
        return grid[i][j] + min_path_sum_brute(grid, i + 1, j)      # only down possible
    return grid[i][j] + min(min_path_sum_brute(grid, i + 1, j), min_path_sum_brute(grid, i, j + 1))
```

**java**

```java
// Conceptually: recursively try moving right or down from every cell,
// without memoization, exploring every possible path. Correct, but
// recomputes the same cells repeatedly across many different paths,
// costing exponential time.
```

### Why the code is written this way

- Trying both moves recursively directly implements the definition.
- This recomputes the same cells repeatedly across many different paths, costing exponential time; a 2D DP grid computes each cell exactly once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2 raised to (m+n)) without memoization.  
> **Space:** O(m+n) recursion depth.

**Limitation:** a 2D DP grid computes each cell's minimum path sum exactly once, reusing the top and left neighbors directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build an m by n DP grid. Set dp[0][0] = grid[0][0]. Fill the first row as a running total (dp[0][j] = dp[0][j-1] + grid[0][j]), and the first column similarly (dp[i][0] = dp[i-1][0] + grid[i][0]). For every other cell, dp[i][j] = grid[i][j] + min(dp[i-1][j], dp[i][j-1]). Return dp[m-1][n-1].

Use a 2D bottom-up DP grid, initializing the first row and column as running totals, and taking the minimum of the top and left neighbors elsewhere.

---

## 9. Optimized Solution

### Dry run for grid = [[1,3,1],[1,5,1],[4,2,1]]

| Cell | dp value |
|---|---|
| (0,0) | 1 |
| (0,1) | 1+3=4 |
| (0,2) | 4+1=5 |
| (1,0) | 1+1=2 |
| (1,1) | min(4,2)+5=7 |
| (1,2) | min(5,7)+1=6 |
| (2,0) | 2+4=6 |
| (2,1) | min(7,6)+2=8 |
| (2,2) (answer) | min(6,8)+1=7 |

**python**

```python
def min_path_sum(grid):
    m, n = len(grid), len(grid[0])
    dp = [[0] * n for _ in range(m)]
    for i in range(m):
        for j in range(n):
            if i == 0 and j == 0:
                dp[i][j] = grid[i][j]
            elif i == 0:
                dp[i][j] = dp[i][j - 1] + grid[i][j]                # first row: running total
            elif j == 0:
                dp[i][j] = dp[i - 1][j] + grid[i][j]                # first column: running total
            else:
                dp[i][j] = min(dp[i - 1][j], dp[i][j - 1]) + grid[i][j]  # cheaper of top or left
    return dp[m - 1][n - 1]
```

**java**

```java
public class Main {
    static int minPathSum(int[][] grid) {
        int m = grid.length, n = grid[0].length;
        int[][] dp = new int[m][n];
        for (int i = 0; i < m; i++) {
            for (int j = 0; j < n; j++) {
                if (i == 0 && j == 0) dp[i][j] = grid[i][j];
                else if (i == 0) dp[i][j] = dp[i][j - 1] + grid[i][j];        // first row
                else if (j == 0) dp[i][j] = dp[i - 1][j] + grid[i][j];        // first column
                else dp[i][j] = Math.min(dp[i - 1][j], dp[i][j - 1]) + grid[i][j];  // cheaper neighbor
            }
        }
        return dp[m - 1][n - 1];
    }
}
```

**cpp**

```cpp
int minPathSum(vector<vector<int>>& grid) {
    int m = grid.size(), n = grid[0].size();
    vector<vector<int>> dp(m, vector<int>(n, 0));
    for (int i = 0; i < m; i++) {
        for (int j = 0; j < n; j++) {
            if (i == 0 && j == 0) dp[i][j] = grid[i][j];
            else if (i == 0) dp[i][j] = dp[i][j - 1] + grid[i][j];              // first row
            else if (j == 0) dp[i][j] = dp[i - 1][j] + grid[i][j];              // first column
            else dp[i][j] = min(dp[i - 1][j], dp[i][j - 1]) + grid[i][j];         // cheaper neighbor
        }
    }
    return dp[m - 1][n - 1];
}
```

### Why This Works

Since movement is restricted to right or down, every cell's minimum path sum is fully determined by its top and left neighbors' already-computed minimum path sums (or a running total along the very first row or column, which have only one possible incoming direction); building the grid in row-major order guarantees both needed neighbors are always ready by the time each cell is processed.

> **Time and Space Complexity**
> 
> **Time:** O(m times n).  
> **Space:** O(m times n), reducible to O(n) using a rolling row.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive, try both moves, no memoization | O(2^(m+n)) | O(m+n) recursion depth | Correct, but exponential. |
| 2D bottom-up DP grid | O(m times n) | O(m times n), reducible to O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Minimum Path Sum is a direct variant of Unique Paths, swapping the "sum of ways" combination for a "minimum of costs" combination.

### Common Mistakes

- Forgetting to correctly initialize the first row and column as running totals (not just copying the grid values directly).
- Confusing this with Unique Paths and accidentally summing instead of taking the minimum.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A 1 by 1 grid | The answer is simply that single cell's value. |
| A 1 by n or m by 1 grid | The answer is the sum of the entire single row or column. |

### Interview Tips

Explicitly stating "this is Unique Paths, but combining with minimum instead of sum" connects this problem immediately to a very familiar structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimum cost path on a grid, moving only right or down"**, think: 2D DP taking the minimum of the top and left neighbors.

### Interview Follow-up Questions

- How would you also reconstruct the actual path achieving the minimum sum, not just the sum itself?

### Pattern Connections

- Unique Paths and Dungeon Game, both closely related grid DP problems with a similar structure.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs O(2^(m+n)); the 2D DP grid costs O(m times n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** 2D bottom-up dynamic programming on a grid.
- **Core Idea:** dp[i][j] = grid[i][j] + min(dp[i-1][j], dp[i][j-1]), since a cell can only be reached from above or from the left.
- **Time:** O(2^(m+n)) for the brute force, O(m times n) for the DP approach.
- **Space:** O(m+n) recursion depth for the brute force, O(m times n) (reducible to O(n)) for the DP approach.
- **Most Important Observation:** the first row and column each have only one possible incoming direction, forming a running total.
- **Interview Difficulty:** a foundational, easy to medium 2D DP problem.
- **One line memory trick:** own value plus the cheaper of top or left.

---

# Practice in the code editor

## Problem

Given an m x n grid filled with non-negative numbers, find a path from the top left cell to the bottom right cell which minimizes the sum of all numbers along its path.

Note: You can only move either down or right at any point in time.

The sum of a path includes every cell the path visits, including the starting cell grid[0][0] and the final cell grid[m - 1][n - 1]. Every valid path makes exactly m - 1 moves down and n - 1 moves right in some order, so it visits exactly m + n - 1 cells. Return the smallest possible sum over all such paths.

When m = 1 or n = 1 there is only one possible path, so the answer is the sum of all cells. When the grid is a single cell, the answer is that cell's value.

Input format: The first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n space-separated non-negative integers, giving the rows of the grid from top to bottom.

Output format: Print a single integer: the minimum path sum from the top left cell to the bottom right cell.

## Examples

**Example 1**

```
Input:  grid = [[1,3,1],[1,5,1],[4,2,1]]
Output: 7
```

The path 1 -> 3 -> 1 -> 1 -> 1 (right, right, down, down) has sum 7. Every other path from the top left to the bottom right has a sum of at least 7, for example 1 -> 1 -> 4 -> 2 -> 1 = 9.
**Example 2**

```
Input:  grid = [[1,2,3],[4,5,6]]
Output: 12
```

The path 1 -> 2 -> 3 -> 6 (right, right, down) has sum 12. The other paths are 1 -> 2 -> 5 -> 6 = 14 and 1 -> 4 -> 5 -> 6 = 16, so 12 is the minimum.

## Constraints

- `m == grid.length`
- `n == grid[i].length`
- `1 <= m, n <= 200`
- `0 <= grid[i][j] <= 200`

## Hints

<details><summary>Hint 1</summary>

The first row and column are running totals (only one incoming direction).

</details>

<details><summary>Hint 2</summary>

dp[i][j] = grid[i][j] + min(dp[i-1][j], dp[i][j-1]).

</details>

<details><summary>Hint 3</summary>

The answer is the bottom-right cell.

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
1 3 1
1 5 1
4 2 1
```

Expected output:

```
7
```

