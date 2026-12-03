# Unique Paths II

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: dynamic programming, matrix · Category: Dynamic Programming

> Brute force to optimized: recursively walking every right and down path versus counting paths cell by cell with one row of DP values.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/unique-paths-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/unique-paths-ii

## 1. Problem Statement

**Problem Summary:** A robot starts at the top left cell of an m x n grid and may only move right or down. Some cells are obstacles (value 1) that the robot cannot enter. Count how many different paths reach the bottom right cell.

| Aspect | Detail |
|---|---|
| Input | An m x n grid of 0 (free) and 1 (obstacle), with 1 <= m, n <= 100 |
| Output | The number of paths from the top left to the bottom right cell |
| Key Insight | Paths into a free cell = paths into the cell above + paths into the cell on the left; an obstacle has 0 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Count the number of unique paths" with right and down moves | Grid DP that adds counts from the top and the left |
| Some cells are blocked | Force the count of a blocked cell to 0 |
| The answer fits in 2 * 10^9 but paths are far too many to list | Count with DP, never enumerate |

---

## 3. Understand the Problem

Every path into a cell must arrive either from the cell directly above it or from the cell directly to its left, and these two groups of paths never overlap because their last step differs. So the number of paths into a free cell is the sum of the counts of those two neighbours. An obstacle cannot be part of any path, so its count is 0, which also stops it from contributing to its right and lower neighbours. The start cell has count 1 unless it is an obstacle.

> **Analogy: Water Flowing Through Pipes**
> 
> Pour one litre of water into the top left pipe. At every junction the water can only flow right or down, and a blocked pipe lets nothing through. The amount arriving at a junction is the sum of what flows in from above and from the left. If each path carries one unit, the amount at the bottom right corner is the number of paths.

---

## 4. Understand with Examples

### Example: obstacleGrid = [[0,0,0],[0,1,0],[0,0,0]]

The centre is blocked, so the only ways are around the edge: along the top row and down the right column, or down the left column and along the bottom row. The answer is 2.

### Example: obstacleGrid = [[1,0]]

The robot starts on an obstacle, so there is no valid path at all. The answer is 0. Forgetting this case is a very common bug.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The last step into a cell is either down or right, so the two groups of paths are disjoint and their counts simply add.  
>   
> Observation 2: An obstacle must have count 0, otherwise paths would pass through it.  
>   
> Observation 3: Each row only needs the counts of the row above and the cell just to the left, so one array is enough.

So we sweep the grid row by row, keep dp[c] as the number of paths into column c of the current row, and add the left neighbour on every free cell.

---

## 6. Brute Force Solution

Write a recursive function count(r, c) that returns the number of paths from cell (r, c) to the bottom right corner. It returns 0 if the cell is outside the grid or is an obstacle, 1 if it is the corner, and otherwise count(r + 1, c) + count(r, c + 1). The answer is count(0, 0). It effectively walks every path one by one.

**python**

```python
def unique_paths_with_obstacles(obstacleGrid):
    m, n = len(obstacleGrid), len(obstacleGrid[0])

    def count(r, c):
        if r >= m or c >= n or obstacleGrid[r][c] == 1:
            return 0
        if r == m - 1 and c == n - 1:
            return 1
        return count(r + 1, c) + count(r, c + 1)

    return count(0, 0)
```

**java**

```java
class Solution {
    private int count(int[][] grid, int r, int c) {
        int m = grid.length, n = grid[0].length;
        if (r >= m || c >= n || grid[r][c] == 1) return 0;
        if (r == m - 1 && c == n - 1) return 1;
        return count(grid, r + 1, c) + count(grid, r, c + 1);
    }

    public int uniquePathsWithObstacles(int[][] obstacleGrid) {
        return count(obstacleGrid, 0, 0);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int count(vector<vector<int>>& grid, int r, int c) {
        int m = grid.size(), n = grid[0].size();
        if (r >= m || c >= n || grid[r][c] == 1) return 0;
        if (r == m - 1 && c == n - 1) return 1;
        return count(grid, r + 1, c) + count(grid, r, c + 1);
    }
public:
    int uniquePathsWithObstacles(vector<vector<int>>& obstacleGrid) {
        return count(obstacleGrid, 0, 0);
    }
};
```

### Why the code is written this way

- Leaving the grid or stepping on an obstacle ends that branch with 0 paths.
- Checking the obstacle before the corner makes a blocked corner return 0.
- Each call branches into the two allowed moves, so every path is counted exactly once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^(m + n)) in the worst case, since every path is explored separately.  
> **Space:** O(m + n) for the recursion stack.

**Limitation:** the same cell is reached by many different paths and its count is recomputed every time. On a free 100 x 100 grid the number of calls is astronomically large, while there are only 10^4 distinct cells.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The count from a cell never changes, so a memo table already brings the work down to one computation per cell. Turning it around into a forward table is even simpler: dp[r][c] is the number of paths from the start into (r, c). It is 0 on an obstacle and dp[r - 1][c] + dp[r][c - 1] otherwise, with dp[0][0] = 1 when the start is free. Row r only uses row r - 1, so we keep one array dp of length n. Before row r is processed, dp[c] still holds the count for the cell above, and dp[c - 1] already holds the count for the cell on the left in the same row, so the update is just dp[c] += dp[c - 1], or dp[c] = 0 on an obstacle.

A one dimensional DP that adds the left neighbour to the value from above counts all paths in O(m * n) time and O(n) space.

---

## 9. Optimized Solution

### Dry run for obstacleGrid = [[0,0,0],[0,1,0],[0,0,0]]

| Row | Cells | dp after the row | What happened |
|---|---|---|---|
| start |  | [1, 0, 0] | dp[0] = 1 for the start cell |
| 0 | 0 0 0 | [1, 1, 1] | each cell adds its left neighbour |
| 1 | 0 1 0 | [1, 0, 1] | the obstacle resets dp[1] to 0, so dp[2] = 1 + 0 |
| 2 | 0 0 0 | [1, 1, 2] | dp[1] = 0 + 1, dp[2] = 1 + 1 = 2, the answer |

**python**

```python
def unique_paths_with_obstacles(obstacleGrid):
    n = len(obstacleGrid[0])
    dp = [0] * n
    dp[0] = 1
    for row in obstacleGrid:
        for c in range(n):
            if row[c] == 1:
                dp[c] = 0
            elif c > 0:
                dp[c] += dp[c - 1]
    return dp[-1]
```

**java**

```java
class Solution {
    public int uniquePathsWithObstacles(int[][] obstacleGrid) {
        int n = obstacleGrid[0].length;
        int[] dp = new int[n];
        dp[0] = 1;
        for (int[] row : obstacleGrid) {
            for (int c = 0; c < n; c++) {
                if (row[c] == 1) dp[c] = 0;
                else if (c > 0) dp[c] += dp[c - 1];
            }
        }
        return dp[n - 1];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int uniquePathsWithObstacles(vector<vector<int>>& obstacleGrid) {
        int n = obstacleGrid[0].size();
        vector<unsigned long long> dp(n, 0);
        dp[0] = 1;
        for (auto& row : obstacleGrid) {
            for (int c = 0; c < n; c++) {
                if (row[c] == 1) dp[c] = 0;
                else if (c > 0) dp[c] += dp[c - 1];
            }
        }
        return (int)dp[n - 1];
    }
};
```

### Why This Works

Every path into a free cell (r, c) ends with a step from (r - 1, c) or from (r, c - 1), and these two groups are disjoint, so the counts add. An obstacle gets 0, which removes every path through it. In the array, dp[c] still holds the count of the cell above when we reach column c, and dp[c - 1] has just been updated to the count of the cell on the left, so dp[c] += dp[c - 1] is exactly the recurrence. Setting dp[0] = 1 before the first row and resetting it to 0 on an obstacle also handles a blocked start and a blocked first column. Counts of cells that cannot reach the corner may grow very large; in Java int arithmetic wraps around, yet the final answer, which is at most 2 * 10^9, still comes out exact because only additions are used. C++ uses unsigned long long so that this growth is never undefined signed overflow.

> **Time and Space Complexity**
> 
> **Time:** O(m * n), one constant time update per cell.  
> **Space:** O(n) for the dp array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursion over every path | O(2^(m + n)) | O(m + n) | Only to explain the recurrence. |
| 2D DP table | O(m * n) | O(m * n) | Clear and fully acceptable. |
| 1D DP row | O(m * n) | O(n) | Recommended: same logic with less memory. |

---

## 11. Key Takeaways

Path counting on a grid with right and down moves is always "top plus left". Obstacles simply force a cell's count to 0, and since each row only needs the previous one, a single array is enough.

### Common Mistakes

- Setting the whole first row and first column to 1, which ignores obstacles that cut off the rest of that row or column.
- Forgetting that the start cell or the target cell can be an obstacle, where the answer must be 0.
- Using a signed 32 bit type in C++ for intermediate counts, which can overflow in cells that never reach the corner.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Start cell is an obstacle | 0 |
| Target cell is an obstacle | 0 |
| Single row or single column | 1 if it has no obstacle, otherwise 0. |
| 1 x 1 grid with 0 | 1, the robot is already at the target. |

### Interview Tips

Start by stating the recurrence top plus left with obstacles as 0, then show the 2D table, and finally squeeze it to one row. Walking the interviewer through the blocked start and blocked first column cases shows you thought about the edges.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the robot can also move diagonally"**, think: add the count of the upper left cell to the recurrence; keep a copy of the previous row's value because the 1D array overwrites it.

### Interview Follow-up Questions

- How would you find the path with the minimum sum instead of counting paths (Minimum Path Sum)?
- How would you solve it with O(1) extra space by reusing the input grid?
- What if the robot must also pass through one given cell?

### Pattern Connections

- Unique Paths (the same problem without obstacles).
- Minimum Path Sum (the same grid walk, minimising instead of counting).
- Dungeon Game (grid DP that has to be filled from the bottom right).

> **Complexity Summary**
> 
> Recursion over every path is exponential. The DP visits each cell once for O(m * n) time, and keeping one row brings the space down to O(n).

---

## 12. Final Summary

- **Pattern:** grid path counting DP.
- **Recurrence:** paths(r, c) = paths(r - 1, c) + paths(r, c - 1), and 0 on an obstacle.
- **Space trick:** one row, dp[c] += dp[c - 1].
- **Time:** O(m * n); **Space:** O(n).

---

# Practice in the code editor

## Problem

You are given an m x n integer array grid. There is a robot initially located at the top-left corner (i.e., grid[0][0]). The robot tries to move to the bottom-right corner (i.e., grid[m - 1][n - 1]). The robot can only move either down or right at any point in time.

An obstacle and space are marked as 1 or 0 respectively in grid. A path that the robot takes cannot include any square that is an obstacle.

Return the number of possible unique paths that the robot can take to reach the bottom-right corner.

The testcases are generated so that the answer will be less than or equal to 2 * 10^9.

In the examples the grid is called obstacleGrid. If the start or the bottom-right corner is itself an obstacle, no path exists and the answer is 0.

Input format: the first line has m and n, the number of rows and columns. Each of the next m lines holds one row of the grid as n values (0 or 1) separated by spaces.

Output format: a single integer, the number of unique paths.

## Examples

**Example 1**

```
Input:  obstacleGrid = [[0,0,0],[0,1,0],[0,0,0]]
Output: 2
```

There is one obstacle in the middle of the 3x3 grid. There are two ways to reach the bottom-right corner: 1. Right -> Right -> Down -> Down. 2. Down -> Down -> Right -> Right.
**Example 2**

```
Input:  obstacleGrid = [[0,1],[0,0]]
Output: 1
```

The only path is Down -> Right, because the cell to the right of the start is an obstacle.

## Constraints

- `m == obstacleGrid.length`
- `n == obstacleGrid[i].length`
- `1 <= m, n <= 100`
- `obstacleGrid[i][j] is 0 or 1.`

## Hints

<details><summary>Hint 1</summary>

The number of ways to reach a free cell is the number of ways to reach the cell above it plus the number of ways to reach the cell to its left.

</details>

<details><summary>Hint 2</summary>

A cell with an obstacle can be reached in 0 ways, and this includes the start cell.

</details>

<details><summary>Hint 3</summary>

You only need the previous row, so one array of length n is enough: on a free cell do dp[j] += dp[j - 1], and on an obstacle set dp[j] = 0.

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
0 0 0
0 1 0
0 0 0
```

Expected output:

```
2
```
**Test 2**

Input:

```
2 2
0 1
0 0
```

Expected output:

```
1
```

