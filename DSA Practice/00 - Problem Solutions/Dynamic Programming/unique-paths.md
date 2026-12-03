# Unique Paths

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: dynamic programming · Category: Dynamic Programming

> Brute force to optimized: recursive exploration of both moves versus a 2D bottom-up DP grid.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/unique-paths  
Code editor: https://algorithmxlr8.io/solve-dsa/unique-paths

## 1. Problem Statement

**Problem Summary:** A robot starts at the top-left corner of an m x n grid and wants to reach the bottom-right corner, moving only right or down at each step. Return the number of distinct possible paths.

![](../images/unique-paths/1785432893911-215453029.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | grid dimensions m, n |
| Output | Number of distinct paths from top-left to bottom-right |
| Goal | dp[i][j] = number of ways to reach cell (i,j), built from the cell above and the cell to the left |
| Constraints | Up to 100 by 100 grid |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Count paths on a grid, moving only right or down" | A classic 2D DP: the number of ways to reach a cell equals the sum of ways to reach the cell above it and the cell to its left |

---

## 3. Understand the Problem

Since the robot can only move right or down, reaching any cell (i, j) must come from EITHER the cell directly above (i-1, j) OR the cell directly to the left (i, j-1). So the number of distinct paths to (i, j) is simply the SUM of the paths to reach each of those two cells. Cells in the very first row or first column have exactly 1 path (a straight line from the start).

> **Analogy: Counting Routes Through a City Grid Moving Only East or South**
> 
> Picture counting the number of distinct routes through a city grid, where you can only travel east or south at each intersection. The number of routes to reach any intersection is exactly the sum of the routes reaching the intersection just north of it and the one just west of it.

![](../images/unique-paths/1785432896030-281977309.png)

*Ways to reach a cell = ways to reach the cell above + ways to reach the cell to the left*

---

## 4. Understand with Examples

### Example: m = 3, n = 7

Result: 28.

### Example: m = 3, n = 2

Result: 3.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every cell in the first row can only be reached by moving right repeatedly from the start, so it has exactly 1 path; similarly for the first column (moving down repeatedly).  
>   
> Observation 2: For any other cell, since the robot can only arrive from above or from the left, the number of paths to it is the SUM of the paths to those two neighboring cells.  
>   
> Observation 3: Filling this grid row by row (or column by column) from the top-left, the bottom-right cell ends up holding the total answer.

This leads to a 2D bottom-up DP grid, with the first row and column initialized to 1, and every other cell summing its top and left neighbors.

---

## 6. Brute Force Solution

Recursively try both possible moves (right, down) from every cell, without memoization, counting how many recursive paths reach the destination.

**python**

```python
def unique_paths_brute(i, j, m, n):
    if i == m - 1 and j == n - 1:
        return 1
    if i >= m or j >= n:
        return 0
    return unique_paths_brute(i + 1, j, m, n) + unique_paths_brute(i, j + 1, m, n)   # try BOTH moves
```

**java**

```java
// Conceptually: recursively try moving right or down from every cell,
// without memoization, counting paths that reach the destination.
// Correct, but recomputes the same cells repeatedly across different
// paths, costing exponential time.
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

**Limitation:** a 2D DP grid computes each cell's path count exactly once, reusing the top and left neighbors directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build an m by n grid dp, with every cell in the first row and first column set to 1. For every other cell (i, j), set dp[i][j] = dp[i-1][j] + dp[i][j-1]. Return dp[m-1][n-1].

Use a 2D bottom-up DP grid, filling the first row and column with 1, and summing the top and left neighbors for every other cell.

---

## 9. Optimized Solution

### Dry run for m=3, n=2 (a 3 row by 2 column grid)

| Cell | Value |
|---|---|
| (0,0), (0,1) | 1, 1 (first row) |
| (1,0) | 1 (first column) |
| (1,1) | dp[0][1]+dp[1][0] = 1+1 = 2 |
| (2,0) | 1 (first column) |
| (2,1) (answer) | dp[1][1]+dp[2][0] = 2+1 = 3 |

**python**

```python
def unique_paths(m, n):
    dp = [[1] * n for _ in range(m)]                      # first row/col all 1
    for i in range(1, m):
        for j in range(1, n):
            dp[i][j] = dp[i - 1][j] + dp[i][j - 1]           # sum of top and left neighbors
    return dp[m - 1][n - 1]
```

**java**

```java
public class Main {
    static int uniquePaths(int m, int n) {
        int[][] dp = new int[m][n];
        for (int i = 0; i < m; i++) dp[i][0] = 1;                  // first column
        for (int j = 0; j < n; j++) dp[0][j] = 1;                  // first row
        for (int i = 1; i < m; i++) {
            for (int j = 1; j < n; j++) {
                dp[i][j] = dp[i - 1][j] + dp[i][j - 1];               // sum of top and left neighbors
            }
        }
        return dp[m - 1][n - 1];
    }
}
```

**cpp**

```cpp
int uniquePaths(int m, int n) {
    vector<vector<int>> dp(m, vector<int>(n, 1));            // first row/col all 1
    for (int i = 1; i < m; i++) {
        for (int j = 1; j < n; j++) {
            dp[i][j] = dp[i - 1][j] + dp[i][j - 1];                // sum of top and left neighbors
        }
    }
    return dp[m - 1][n - 1];
}
```

### Why This Works

Since the robot can only move right or down, every cell's path count is fully determined by exactly its top and left neighbors' already-computed path counts, and the first row and column have a trivially known count of 1 (a single straight-line path); building the grid in row-major order ensures both needed neighbors are always already computed by the time each cell is processed.

> **Time and Space Complexity**
> 
> **Time:** O(m times n).  
> **Space:** O(m times n), reducible to O(n) using a single rolling row.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive, try both moves, no memoization | O(2^(m+n)) | O(m+n) recursion depth | Correct, but exponential. |
| 2D bottom-up DP grid | O(m times n) | O(m times n), reducible to O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Unique Paths is the foundational 2D grid DP problem: every cell's answer combines exactly its top and left neighbors.

### Common Mistakes

- Forgetting to initialize the first row and column to 1, causing incorrect sums for edge cells.
- Confusing rows and columns (m and n) when indexing the grid.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A 1 by n or m by 1 grid | Exactly 1 path (a straight line). |
| A 1 by 1 grid | Exactly 1 path (already at the destination). |

### Interview Tips

Explicitly stating "a cell's path count is the sum of its top and left neighbors" is the core insight, directly connecting this to Pascal's triangle-style combinatorics.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"count paths on a grid moving only right or down"**, think: 2D DP summing the top and left neighbors.

### Interview Follow-up Questions

- How would you solve this with a direct combinatorial formula instead, using binomial coefficients (choosing which moves are "down" among all moves)?

### Pattern Connections

- Unique Paths II (with obstacles) and Minimum Path Sum, both build on this same grid DP structure.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs O(2^(m+n)); the 2D DP grid costs O(m times n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** 2D bottom-up dynamic programming on a grid.
- **Core Idea:** dp[i][j] = dp[i-1][j] + dp[i][j-1], since a cell can only be reached from above or from the left.
- **Time:** O(2^(m+n)) for the brute force, O(m times n) for the DP approach.
- **Space:** O(m+n) recursion depth for the brute force, O(m times n) (reducible to O(n)) for the DP approach.
- **Most Important Observation:** the first row and column always have exactly 1 path each.
- **Interview Difficulty:** a foundational, easy to medium 2D DP problem.
- **One line memory trick:** sum of the cell above and the cell to the left.

---

# Practice in the code editor

## Problem

There is a robot on an m x n grid. The robot is initially located at the top-left corner (i.e., grid[0][0]). The robot tries to move to the bottom-right corner (i.e., grid[m - 1][n - 1]). The robot can only move either down or right at any point in time.

Given the two integers m and n, return the number of possible unique paths that the robot can take to reach the bottom-right corner.

Two paths are different when their sequences of moves differ. Every path consists of exactly m - 1 moves down and n - 1 moves right in some order. On a 1 x 1 grid the robot already stands on the target, which counts as 1 path.

The test cases are generated so that the answer will be less than or equal to 2 * 10^9.

Input format: a single line containing two integers m and n separated by a space (m rows and n columns).

Output format: print a single integer, the number of unique paths.

## Examples

**Example 1**

```
Input:  m = 3, n = 7
Output: 28
```

The robot needs 2 moves down and 6 moves right, 8 moves in total. Choosing which 2 of the 8 moves go down gives C(8, 2) = 28 different paths.
**Example 2**

```
Input:  m = 3, n = 2
Output: 3
```

From the top-left corner, there are a total of 3 ways to reach the bottom-right corner: Right -> Down -> Down, Down -> Down -> Right and Down -> Right -> Down.

## Constraints

- `1 <= m, n <= 100`

## Hints

<details><summary>Hint 1</summary>

The first row and column each have exactly 1 path.

</details>

<details><summary>Hint 2</summary>

dp[i][j] = dp[i-1][j] + dp[i][j-1].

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
3 7
```

Expected output:

```
28
```

