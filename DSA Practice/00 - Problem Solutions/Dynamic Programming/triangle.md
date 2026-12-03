# Triangle

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: dynamic programming, arrays · Category: Dynamic Programming

> Brute force to optimized: trying every path from the top with plain recursion versus a bottom up DP that keeps a single row of best sums.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/triangle  
Code editor: https://algorithmxlr8.io/solve-dsa/triangle

## 1. Problem Statement

**Problem Summary:** A triangle of numbers has one number in the first row, two in the second and so on. Starting at the top and moving each step to index i or i + 1 of the next row, find the smallest possible sum of a path that reaches the bottom row.

| Aspect | Detail |
|---|---|
| Input | A triangle with up to 200 rows, values between -10^4 and 10^4 |
| Output | The minimum path sum from the top to the bottom row |
| Key Insight | The best path from a cell only depends on the best paths from the two cells below it |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimum path sum" with moves to neighbouring cells | Dynamic programming on a grid like structure |
| Each step has exactly two choices | Overlapping subproblems: different paths reach the same cell |
| "Use only O(n) extra space" | Keep one row of DP values and overwrite it |

---

## 3. Understand the Problem

From index i of a row we may go to index i or i + 1 of the row below. So every cell has two children, and two neighbouring cells share a child. A path picks one number per row. Instead of listing paths, ask a smaller question: what is the cheapest way to finish the walk if I am standing on cell (row, col)? On the bottom row the answer is the number itself. On any other row it is the number plus the cheaper of the answers of its two children. The answer for the top cell is the answer to the problem.

> **Analogy: Walking Down a Mountain**
> 
> Imagine walking down a mountain on stepping stones, where each stone has a toll and from every stone you can step to one of two stones just below it. A guide who wants the cheapest route asks people at the bottom first: from each stone on the second last row, which of the two stones below is cheaper? That answer is written on the stone, and the guide keeps moving up, row by row, until the top stone holds the cheapest total.

---

## 4. Understand with Examples

### Example: triangle = [[2],[3,4],[6,5,7],[4,1,8,3]]

The best route is 2, then 3, then 5, then 1 for a total of 11. Note that 5 is not the smallest number in its row from the start's point of view, but it leads to the 1 on the last row.

### Example: triangle = [[1],[2,3],[9,9,1]]

Always taking the smaller child gives 1 + 2 + 9 = 12, but the best path is 1 + 3 + 1 = 5. A greedy choice row by row is wrong, so we need to compare complete sub paths.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Two neighbouring cells share a child, so many different paths pass through the same cell and the same subproblem appears again and again.  
>   
> Observation 2: The cheapest finish from a cell depends only on the cheapest finishes of its two children, which is optimal substructure.  
>   
> Observation 3: Row i only needs the values of row i + 1, so one array of length n is enough when we go from the bottom to the top.

So the plan is to define best(row, col) as the cheapest way to finish from that cell, compute it from the bottom row upward, and reuse a single array.

---

## 6. Brute Force Solution

Write a recursive function best(row, col) that returns the minimum path sum from cell (row, col) down to the bottom. On the last row it returns the value itself. Otherwise it returns the value plus the minimum of best(row + 1, col) and best(row + 1, col + 1). The answer is best(0, 0). Nothing is remembered, so the same cells are solved many times.

**python**

```python
def minimum_total(triangle):
    n = len(triangle)

    def best(row, col):
        if row == n - 1:
            return triangle[row][col]
        return triangle[row][col] + min(best(row + 1, col), best(row + 1, col + 1))

    return best(0, 0)
```

**java**

```java
import java.util.*;

class Solution {
    private int best(List<List<Integer>> triangle, int row, int col) {
        int value = triangle.get(row).get(col);
        if (row == triangle.size() - 1) return value;
        return value + Math.min(best(triangle, row + 1, col), best(triangle, row + 1, col + 1));
    }

    public int minimumTotal(List<List<Integer>> triangle) {
        return best(triangle, 0, 0);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int best(vector<vector<int>>& triangle, int row, int col) {
        int value = triangle[row][col];
        if (row == (int)triangle.size() - 1) return value;
        return value + min(best(triangle, row + 1, col), best(triangle, row + 1, col + 1));
    }
public:
    int minimumTotal(vector<vector<int>>& triangle) {
        return best(triangle, 0, 0);
    }
};
```

### Why the code is written this way

- The base case is the bottom row, where the path ends at the cell itself.
- Each call tries both allowed moves, so every possible path is explored.
- Taking the minimum of the two recursive answers keeps the cheapest finish from each cell.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^n), because every path of n rows is walked and there are 2^(n - 1) of them.  
> **Space:** O(n) for the recursion stack.

**Limitation:** the same cell is solved again for every path that reaches it. With 200 rows that is about 2^199 calls, far too many. Adding a memo table fixes the repeated work, and going bottom up also removes the recursion.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> First, notice that best(row, col) never changes, so we can store it in a memo table and compute each cell once, which gives O(n^2) time and O(n^2) space. Next, notice that the values of a row only depend on the row below. So we fill the table from the bottom row upward and keep only one array dp of length n + 1, which starts as all zeros. For each row from the bottom to the top, and for each col from left to right, dp[col] becomes triangle[row][col] + min(dp[col], dp[col + 1]). Going left to right is safe because dp[col + 1] is still the value from the row below when we read it. After the top row, dp[0] is the answer.

Memoization removes the repeated work, and a bottom up pass with one reused array brings the extra space down to O(n), which answers the follow up.

---

## 9. Optimized Solution

### Dry run for triangle = [[2],[3,4],[6,5,7],[4,1,8,3]]

| Row | Values | dp after the row | How |
|---|---|---|---|
| 3 (bottom) | 4 1 8 3 | [4, 1, 8, 3] | each value plus min(0, 0), so the values themselves |
| 2 | 6 5 7 | [7, 6, 10] | 6 + min(4, 1), 5 + min(1, 8), 7 + min(8, 3) |
| 1 | 3 4 | [9, 10] | 3 + min(7, 6), 4 + min(6, 10) |
| 0 (top) | 2 | [11] | 2 + min(9, 10) = 11, the answer |

**python**

```python
def minimum_total(triangle):
    n = len(triangle)
    dp = [0] * (n + 1)
    for row in range(n - 1, -1, -1):
        for col in range(row + 1):
            dp[col] = triangle[row][col] + min(dp[col], dp[col + 1])
    return dp[0]
```

**java**

```java
import java.util.*;

class Solution {
    public int minimumTotal(List<List<Integer>> triangle) {
        int n = triangle.size();
        int[] dp = new int[n + 1];
        for (int row = n - 1; row >= 0; row--) {
            List<Integer> values = triangle.get(row);
            for (int col = 0; col <= row; col++) {
                dp[col] = values.get(col) + Math.min(dp[col], dp[col + 1]);
            }
        }
        return dp[0];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minimumTotal(vector<vector<int>>& triangle) {
        int n = triangle.size();
        vector<int> dp(n + 1, 0);
        for (int row = n - 1; row >= 0; row--) {
            for (int col = 0; col <= row; col++) {
                dp[col] = triangle[row][col] + min(dp[col], dp[col + 1]);
            }
        }
        return dp[0];
    }
};
```

### Why This Works

Before a row is processed, dp[0..row + 1] holds the cheapest finish from every cell of the row below. The cheapest finish from (row, col) must step to (row + 1, col) or (row + 1, col + 1), so it equals triangle[row][col] plus the smaller of those two finishes. We write dp[col] only after reading dp[col] and dp[col + 1], and dp[col + 1] is overwritten later in the same row, so no value from the row below is lost too early. The extra zero at index n makes the bottom row work with the same formula. After the top row, dp[0] is the cheapest finish from the top, which is the answer.

> **Time and Space Complexity**
> 
> **Time:** O(n^2), one constant time step for each of the n(n + 1) / 2 numbers.  
> **Space:** O(n) for the dp array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Plain recursion over all paths | O(2^n) | O(n) | Explain it first to show the recurrence. |
| Recursion with memo table | O(n^2) | O(n^2) | Correct and acceptable, but uses more memory. |
| Bottom up with one array | O(n^2) | O(n) | Recommended: answers the O(n) space follow up. |

---

## 11. Key Takeaways

When each cell's best answer depends only on a few cells in the next row, solve the rows in reverse order and keep one array. Going bottom up also removes the special handling of the left and right edges that a top down DP needs.

### Common Mistakes

- Choosing the smaller child greedily at each row, which can miss a cheaper path further down.
- Going top down and forgetting that the first and last cells of a row have only one parent.
- Updating dp from right to left in the bottom up version, which overwrites dp[col + 1] before it is read for this row... actually right to left reads an already updated dp[col + 1], so keep the left to right order.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single row, [[-10]] | -10, the only number. |
| All values negative | No special handling: the formula still picks the smallest sum. |
| A small number hidden behind a large one | The DP compares full finishes, so it is found even when greedy misses it. |

### Interview Tips

Say out loud that bottom up avoids edge cases: every cell in a row has exactly two children, while in a top down pass the edge cells have only one parent. Then mention the O(n) space version without being asked, since it is the stated follow up.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"use only O(n) extra space"**, think: go from the bottom row to the top and overwrite one array, because row i only needs row i + 1.

### Interview Follow-up Questions

- How would you return the path itself and not only its sum?
- Can you solve it with O(1) extra space if you are allowed to modify the input?
- What changes if you may move to index i - 1, i or i + 1 on the next row?

### Pattern Connections

- Minimum Path Sum (grid DP with two moves).
- Minimum Falling Path Sum (same idea with three moves per step).
- Unique Paths (counting paths instead of minimising them).

> **Complexity Summary**
> 
> Plain recursion is exponential. A memo table makes it O(n^2) time and space, and the bottom up version keeps O(n^2) time with only O(n) extra space.

---

## 12. Final Summary

- **Pattern:** bottom up dynamic programming.
- **State:** dp[col] = cheapest finish from that cell of the current row.
- **Transition:** dp[col] = triangle[row][col] + min(dp[col], dp[col + 1]).
- **Time:** O(n^2); **Space:** O(n).

---

# Practice in the code editor

## Problem

Given a triangle array, return the minimum path sum from top to bottom.

For each step, you may move to an adjacent number of the row below. More formally, if you are on index i on the current row, you may move to either index i or index i + 1 on the next row.

The first row has exactly one number and every following row has one more number than the row above it. A path starts at the single number on the top row, takes exactly one number from every row, and ends somewhere on the bottom row. The path sum is the sum of all the numbers on the path, and numbers can be negative.

Input format: the first line is n, the number of rows. Each of the next n lines holds one row of the triangle from top to bottom, with the numbers separated by spaces: the first of these lines has 1 number, the second has 2 numbers, and so on.

Output format: a single integer, the minimum path sum from top to bottom.

Follow up: Could you do this using only O(n) extra space, where n is the total number of rows in the triangle?

## Examples

**Example 1**

```
Input:  triangle = [[2],[3,4],[6,5,7],[4,1,8,3]]
Output: 11
```

The triangle has the rows 2, then 3 4, then 6 5 7, then 4 1 8 3. The minimum path sum from top to bottom is 2 + 3 + 5 + 1 = 11.
**Example 2**

```
Input:  triangle = [[-10]]
Output: -10
```

There is only one number, so the only path is [-10].

## Constraints

- `1 <= triangle.length <= 200`
- `triangle[0].length == 1`
- `triangle[i].length == triangle[i - 1].length + 1`
- `-10^4 <= triangle[i][j] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Think about the best path sum that starts at a cell and goes down to the bottom row.

</details>

<details><summary>Hint 2</summary>

The best sum from cell (i, j) is triangle[i][j] plus the smaller of the best sums from (i + 1, j) and (i + 1, j + 1).

</details>

<details><summary>Hint 3</summary>

Work from the bottom row up and keep a single array of length n, overwriting it one row at a time.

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
4
2
3 4
6 5 7
4 1 8 3
```

Expected output:

```
11
```
**Test 2**

Input:

```
1
-10
```

Expected output:

```
-10
```

