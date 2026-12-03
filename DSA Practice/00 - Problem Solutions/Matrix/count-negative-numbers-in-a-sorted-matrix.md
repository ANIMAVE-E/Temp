# Count Negative Numbers in a Sorted Matrix

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: matrix · Category: Matrix

> Brute force to optimized: checking every cell versus a staircase two-pointer walk exploiting the doubly-sorted structure.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-negative-numbers-in-a-sorted-matrix  
Code editor: https://algorithmxlr8.io/solve-dsa/count-negative-numbers-in-a-sorted-matrix

## 1. Problem Statement

Given an m x n integer matrix **grid**, sorted in non-increasing order both row-wise (left to right) and column-wise (top to bottom), return the total count of negative numbers in grid.

![](../images/count-negative-numbers-in-a-sorted-matrix/1785012737126-478514043.png)

*Walk a staircase path from the bottom-left corner, exploiting the sorted structure*

| Aspect | Detail |
|---|---|
| Input | An m x n integer matrix grid, non-increasing along every row and every column |
| Output | The total count of negative numbers in grid |
| Goal | Find this count without checking every single cell individually, exploiting the sorted structure |
| Constraints | m == grid.length; n == grid[i].length; 1 <= m, n <= 100; -100 <= grid[i][j] <= 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The matrix is sorted in BOTH row and column directions simultaneously | A staircase-style walk that eliminates an entire row or column's worth of cells at each step, rather than checking every cell |
| Once a cell is found negative, everything further along its row (in the non-increasing direction) is also negative | Count the whole remaining stretch of that row at once, instead of checking each cell individually |
| Once a cell is found non-negative, cells above it in the same column could still be negative or not | Move in a direction that continues narrowing down the search, rather than restarting from scratch |

---

## 3. Understand the Problem

Given a matrix sorted in non-increasing order along both rows and columns, count how many of its entries are negative.

> **Analogy: Finding the Waterline on a Sloped, Sorted Terrain**
> 
> Like standing at the bottom-left corner of a terrain map where elevation only ever decreases moving right or moving up (equivalently, values only decrease moving right or down in the grid), and wanting to count every point below sea level (negative). Starting from the bottom-left and always stepping either up (when the current point is underwater, since everything further right on this row must be underwater too) or right (when the current point is above water, needing to search further right for where the water starts) traces out exactly the underwater/above-water boundary in one continuous walk.

![](../images/count-negative-numbers-in-a-sorted-matrix/1785012739022-580889825.png)

*Each step either counts an entire row-stretch at once, or narrows the search by one column*

---

## 4. Understand with Examples

### Example: grid = [[4,3,2,-1],[3,2,1,-1],[1,1,-1,-2],[-1,-1,-2,-3]]

| Step | Result | Why |
|---|---|---|
| Row 3 (bottom row): starts negative at column 0, so all 4 cells in this row are negative | Count so far: 4 | The entire bottom row is negative here |
| Row 2: negative starts at column 2, contributing 2 more negatives ([-1,-2]) | Count so far: 6 | Only the last 2 cells of this row are negative |
| Row 1: negative starts at column 3, contributing 1 more ([-1]) | Count so far: 7 | Only the last cell of this row is negative |
| Row 0: negative starts at column 3, contributing 1 more ([-1]) | Count so far: 8 | Only the last cell of this row is negative |
| Answer | 8 | Total of 8 negative numbers across the whole matrix |

### Example: grid = [[3,2],[1,0]]

| Step | Result | Why |
|---|---|---|
| No cell anywhere in the matrix is negative | Count: 0 | Every value in grid is non-negative |
| Answer | 0 | There are no negative numbers to count |

---

## 5. How Should We Think?

Before checking every cell individually, notice that the sorted structure guarantees an entire stretch of cells is negative once just one boundary cell is found to be negative.

> 💡 **Building the Intuition**
> 
> Observation 1: Since every row is sorted in non-increasing order (left to right), the moment a cell is found to be negative, every cell to its right in that same row must also be negative (or equally negative), since values can only decrease or stay the same moving right.  
>   
> Observation 2: Since every column is sorted in non-increasing order (top to bottom), a similar guarantee holds vertically.  
>   
> Observation 3: Starting at the bottom-left corner and using two pointers (one for row, one for column), a "staircase" walk can be used: if the current cell is negative, the ENTIRE remainder of this row (from the current column to the end) is negative, so add that count directly and move UP a row (checking the same column, since the row above could have its own, possibly later, negative boundary); if the current cell is NOT negative, move RIGHT one column, since this cell and everything to its left in this row are confirmed non-negative, but the boundary might still be further right.  
>   
> Observation 4: This walk terminates once either pointer runs off the matrix, having visited each row and column boundary at most once.  
>   
> Recognizing that the "doubly sorted" structure lets an entire stretch of cells be confirmed at once (rather than needing to check each individually) is the key insight that turns an O(m*n) full scan into an O(m+n) staircase walk.

This is a two-pointer "staircase" walk, exploiting a matrix sorted along two axes simultaneously, similar in spirit to the classic search technique used in Search a 2D Matrix II elsewhere in this category.

---

## 6. Brute Force Solution

Check every single cell in the matrix directly, counting how many are negative.

### Step by step algorithm

- Iterate over every row and every column of the matrix.
- For every cell, check whether it is negative, incrementing the count if so.

**python**

```python
def count_negatives(grid):
    count = 0
    for row in grid:
        for val in row:
            if val < 0:                                                    # check every single cell directly, ignoring the sorted structure
                count += 1
    return count


if __name__ == "__main__":
    grid = [[4, 3, 2, -1], [3, 2, 1, -1], [1, 1, -1, -2], [-1, -1, -2, -3]]
    print(count_negatives(grid))
```

**java**

```java
import java.util.*;

public class Main {
    int countNegatives(int[][] grid) {
        int count = 0;
        for (int[] row : grid) {
            for (int val : row) {
                if (val < 0) count++;                                            // check every single cell directly, ignoring the sorted structure
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] grid = {{4, 3, 2, -1}, {3, 2, 1, -1}, {1, 1, -1, -2}, {-1, -1, -2, -3}};
        System.out.println(solution.countNegatives(grid));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countNegatives(vector<vector<int>>& grid) {
    int count = 0;
    for (auto& row : grid) {
        for (int val : row) {
            if (val < 0) count++;                                              // check every single cell directly, ignoring the sorted structure
        }
    }
    return count;
}

int main() {
    vector<vector<int>> grid = {{4, 3, 2, -1}, {3, 2, 1, -1}, {1, 1, -1, -2}, {-1, -1, -2, -3}};
    cout << countNegatives(grid) << endl;
    return 0;
}
```

### Why the code is written this way

- Every cell is visited exactly once, using a straightforward nested loop, since this brute force does not yet exploit the sorted structure at all.
- The check val < 0 is applied identically to every cell, regardless of its position.
- count simply accumulates every negative cell found, in any order.

---

## 7. Analyze the Brute Force

Every cell is checked directly, so the correct total count is always found.

> **Time and Space Complexity**
> 
> **Time:** O(m * n), visiting every cell exactly once.  
> **Space:** O(1) extra.

**Limitation:** checking every cell individually ignores that the matrix being sorted along BOTH rows and columns guarantees entire stretches of cells can be confirmed negative (or non-negative) at once, without needing to check each one.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force checks every cell individually. Instead, start at the bottom-left corner and use two pointers (row, col). Whenever the current cell is negative, the entire rest of that row (from col to n-1) is guaranteed negative too, so add that count directly and move up a row. Whenever the current cell is non-negative, move right one column to continue searching for where negatives begin in this row. This walk visits at most m + n cells total, far fewer than the full m * n grid.

Start with row = m - 1 and col = 0. While both pointers remain in bounds: if grid[row][col] is negative, add (n - col) to the count and decrement row; otherwise, increment col. Return the accumulated count once either pointer exits the matrix.

---

## 9. Optimized Solution

Walk a staircase path from the bottom-left corner, counting entire row-stretches at once whenever a negative boundary is found.

### Dry run for grid = [[4,3,2,-1],[3,2,1,-1],[1,1,-1,-2],[-1,-1,-2,-3]]

| row | col | grid[row][col] | Action | count |
|---|---|---|---|---|
| 3 | 0 | -1 | Negative: count += (4-0)=4; move up | 4 |
| 2 | 0 | 1 | Non-negative: move right | 4 |
| 2 | 1 | 1 | Non-negative: move right | 4 |
| 2 | 2 | -1 | Negative: count += (4-2)=2; move up | 6 |
| 1 | 2 | 1 | Non-negative: move right | 6 |
| 1 | 3 | -1 | Negative: count += (4-3)=1; move up | 7 |
| 0 | 3 | -1 | Negative: count += (4-3)=1; move up | 8 |

> **Final answer**
> 
> The pointer exits the matrix (row becomes -1), giving a final count of 8, matching the expected answer.

**python**

```python
def count_negatives(grid):
    m, n = len(grid), len(grid[0])
    row, col = m - 1, 0                                                    # start at the bottom-left corner
    count = 0
    while row >= 0 and col < n:
        if grid[row][col] < 0:
            count += n - col                                                # every cell from col to n-1 in this row is also negative (row is non-increasing)
            row -= 1                                                       # move up to check the row above, at this same column
        else:
            col += 1                                                       # this cell isn't negative; search further right in this row
    return count


if __name__ == "__main__":
    grid = [[4, 3, 2, -1], [3, 2, 1, -1], [1, 1, -1, -2], [-1, -1, -2, -3]]
    print(count_negatives(grid))
```

**java**

```java
import java.util.*;

public class Main {
    int countNegatives(int[][] grid) {
        int m = grid.length, n = grid[0].length;
        int row = m - 1, col = 0;                                                  // start at the bottom-left corner
        int count = 0;
        while (row >= 0 && col < n) {
            if (grid[row][col] < 0) {
                count += n - col;                                                    // every cell from col to n-1 in this row is also negative (row is non-increasing)
                row--;                                                                // move up to check the row above, at this same column
            } else {
                col++;                                                               // this cell isn't negative; search further right in this row
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] grid = {{4, 3, 2, -1}, {3, 2, 1, -1}, {1, 1, -1, -2}, {-1, -1, -2, -3}};
        System.out.println(solution.countNegatives(grid));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countNegatives(vector<vector<int>>& grid) {
    int m = (int)grid.size(), n = (int)grid[0].size();
    int row = m - 1, col = 0;                                                    // start at the bottom-left corner
    int count = 0;
    while (row >= 0 && col < n) {
        if (grid[row][col] < 0) {
            count += n - col;                                                      // every cell from col to n-1 in this row is also negative (row is non-increasing)
            row--;                                                                  // move up to check the row above, at this same column
        } else {
            col++;                                                                 // this cell isn't negative; search further right in this row
        }
    }
    return count;
}

int main() {
    vector<vector<int>> grid = {{4, 3, 2, -1}, {3, 2, 1, -1}, {1, 1, -1, -2}, {-1, -1, -2, -3}};
    cout << countNegatives(grid) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(m + n), since row only ever decreases and col only ever increases, together moving at most m + n times total.  
> **Space:** O(1) extra.

### Why This Works

Because every row is non-increasing left to right, the moment grid[row][col] is negative, every cell from col to n-1 in that row must also be negative (or equal, but since it's already negative, still negative), so their count can be added directly without individually checking them. Moving up after counting a row's negative stretch is safe because the row above, being non-increasing top to bottom in every column, could have its own negative boundary at the same or a LATER column, never an earlier one, so nothing is missed by continuing from the same column pointer.

| Case | What happens |
|---|---|
| grid[row][col] < 0 | Every cell from col to n-1 in this row is negative; add (n - col) to the count and move up a row |
| grid[row][col] >= 0 | This cell (and everything to its left in this row) is confirmed non-negative; move right to continue searching |

### Code walkthrough

- Starting at the bottom-left corner ensures the walk begins where negatives are most likely (the smallest values in the matrix cluster toward the bottom-left, given the non-increasing row/column ordering).
- row only ever decreases and col only ever increases, so the total number of steps is bounded by m + n, never more.
- The count update (n - col) directly computes the size of the remaining negative stretch in a single arithmetic operation, without an inner loop.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (check every cell) | O(m * n) | O(1) extra | Every cell is individually checked, ignoring the sorted structure entirely |
| Optimized (staircase walk from bottom-left) | O(m + n) | O(1) extra | Exploits the doubly-sorted structure to count entire row-stretches at once |

---

## 11. Key Takeaways

When a grid is sorted along both axes simultaneously, a single "staircase" pointer walk from one corner can eliminate entire rows or columns' worth of cells at each step, turning an O(m*n) full scan into an O(m+n) walk.

### Common mistakes

- Starting from the wrong corner (e.g., top-left), which doesn't allow the same clean "count and move" logic given a non-increasing sort order in both directions.
- Moving in the wrong direction after a negative/non-negative check (e.g., moving right instead of up after finding a negative), which would recheck cells or skip valid ones.
- Forgetting that the count added on a negative cell is (n - col), the full remaining row-stretch, not just 1 for the current cell alone.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| grid has no negative numbers at all | The walk moves entirely rightward across every row without ever adding to count, correctly returning 0 |
| grid is entirely negative | The walk immediately adds full row counts moving straight up, correctly returning m * n |
| grid has only 1 row or 1 column | The staircase walk degenerates naturally to a simple linear scan along that single row or column |

### Interview tips

- Explicitly justify why starting at the bottom-left corner (rather than any other corner) is the natural starting point, given the specific non-increasing sort directions, since this choice (and its correctness) is exactly what an interviewer wants to see reasoned through.

> **If The Interviewer Says This, Think This**
> 
> "Matrix sorted along BOTH rows and columns, count/find something" points toward a staircase two-pointer walk from an appropriate corner, eliminating entire rows or columns at each step rather than scanning every cell.

### Interview Follow-up Questions

- How would you solve this using binary search instead? For each row, binary search for the first negative value (since each row alone is sorted), summing (n - foundIndex) per row, giving O(m log n) time, slower than the O(m+n) staircase for large matrices but sometimes clearer to reason about.
- How would this generalize to counting values ABOVE some arbitrary threshold, not just below 0? The exact same staircase technique applies directly, just replacing the "< 0" check with "< threshold" (or the appropriate comparison for the sort direction).
- What if the matrix were sorted in NON-DECREASING order instead? The starting corner and movement directions would need to mirror accordingly (e.g., starting from the top-right corner instead), but the same staircase principle still applies.

### Pattern Connections

- The staircase two-pointer walk technique, also used in Search a 2D Matrix II elsewhere in this category, exploiting a matrix sorted along two axes to eliminate entire rows or columns per step.

> **Complexity Summary**
> 
> Brute force: O(m * n) time, O(1) space.  
> Optimized (staircase walk): O(m + n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Staircase two-pointer walk from the bottom-left corner, exploiting a doubly-sorted matrix
- **Core Idea:** A negative cell confirms its entire row-stretch negative at once; a non-negative cell narrows the search rightward
- **Time:** O(m + n)
- **Space:** O(1)
- **Most Important Observation:** A matrix sorted along both rows and columns lets an entire row-stretch be confirmed negative in O(1), rather than checking each cell
- **Interview Difficulty:** Easy
- **One-line memory trick:** From the bottom-left, negative means count (n-col) and go up; non-negative means go right

---

# Practice in the code editor

## Problem

Given a m x n matrix grid which is sorted in non-increasing order both row-wise and column-wise, return the number of negative numbers in grid.

Non-increasing row-wise means every row reads from left to right without ever going up. Non-increasing column-wise means every column reads from top to bottom without ever going up. So in each row the negative numbers form a suffix, and that suffix can only get longer as you go down.

Zero is not negative.

Follow up: could you find an O(n + m) solution?

Input format: the first line contains two integers m and n. Each of the next m lines contains the n integers of one row separated by spaces.

Output format: print a single integer, the count of negative numbers in grid.

## Examples

**Example 1**

```
Input:  grid = [[4,3,2,-1],[3,2,1,-1],[1,1,-1,-2],[-1,-1,-2,-3]]
Output: 8
```

There are 8 negative numbers in the matrix: one in each of the first two rows, two in the third row and four in the last row.
**Example 2**

```
Input:  grid = [[3,2],[1,0]]
Output: 0
```

All values are 0 or positive, so there are no negative numbers.

## Constraints

- `m == grid.length`
- `n == grid[i].length`
- `1 <= m, n <= 100`
- `-100 <= grid[i][j] <= 100`
- `grid is sorted in non-increasing order both row-wise and column-wise.`

## Hints

<details><summary>Hint 1</summary>

Since each row is non-increasing, once a negative cell is found, everything to its right in that row is also negative.

</details>

<details><summary>Hint 2</summary>

Start at the bottom-left corner and walk with two pointers: move up whenever the current cell is negative (counting the rest of that row at once), or right whenever it isn't.

</details>

<details><summary>Hint 3</summary>

This staircase walk visits at most m + n cells total, far fewer than checking every cell individually.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m, n;
    cin >> m >> n;
    vector<vector<int>> grid(m, vector<int>(n));
    for (int i = 0; i < m; i++)
        for (int j = 0; j < n; j++)
            cin >> grid[i][j];

    // Write your solution here.
    // Print the total count of negative numbers in grid.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int m = sc.nextInt();
        int n = sc.nextInt();
        int[][] grid = new int[m][n];
        for (int i = 0; i < m; i++)
            for (int j = 0; j < n; j++)
                grid[i][j] = sc.nextInt();

        // Write your solution here.
        // Print the total count of negative numbers in grid.
    }
}

```

**python**

```python
def main():
    m, n = map(int, input().split())
    grid = [list(map(int, input().split())) for _ in range(m)]

    # Write your solution here.
    # Print the total count of negative numbers in grid.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [m, n] = data[0].split(' ').map(Number);
const grid = [];
for (let i = 0; i < m; i++) grid.push(data[i + 1].split(' ').map(Number));

// Write your solution here.
// Print the total count of negative numbers in grid.

```

## Sample test cases

**Test 1**

Input:

```
4 4
4 3 2 -1
3 2 1 -1
1 1 -1 -2
-1 -1 -2 -3
```

Expected output:

```
8
```
**Test 2**

Input:

```
2 2
3 2
1 0
```

Expected output:

```
0
```

