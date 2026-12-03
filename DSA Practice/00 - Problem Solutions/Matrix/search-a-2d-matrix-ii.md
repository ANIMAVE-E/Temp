# Search a 2D Matrix II

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: matrix · Category: Matrix

> Brute force to optimized: checking every cell versus a staircase two-pointer walk from the top-right corner exploiting the doubly-sorted structure.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/search-a-2d-matrix-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/search-a-2d-matrix-ii

## 1. Problem Statement

Write an efficient algorithm that searches for a value **target** in an m x n integer **matrix**, where every row is sorted in ascending order (left to right), and every column is sorted in ascending order (top to bottom). Return true if target exists in the matrix, false otherwise.

![](../images/search-a-2d-matrix-ii/1785015849400-77468771.png)

*Walk a staircase path from the top-right corner, eliminating a row or column at each step*

| Aspect | Detail |
|---|---|
| Input | An m x n integer matrix, ascending along every row and every column, and an integer target |
| Output | true if target exists anywhere in the matrix, false otherwise |
| Goal | Search efficiently, exploiting the doubly-sorted structure rather than checking every cell |
| Constraints | m == matrix.length; n == matrix[i].length; 1 <= m, n <= 300; -10^9 <= matrix[i][j] <= 10^9; -10^9 <= target <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The matrix is sorted in BOTH row and column directions simultaneously | A staircase-style two-pointer walk that eliminates an entire row or column at each step, the same family of technique as Count Negative Numbers in a Sorted Matrix |
| Starting from a corner where one direction increases and the other also increases | The top-right (or bottom-left) corner is the ideal starting point, since moving in either direction gives a clean, predictable value change |
| A single comparison at each step definitively rules out an entire row or column | No need for backtracking; every step makes irreversible, guaranteed progress toward the target or its absence |

---

## 3. Understand the Problem

Given a matrix sorted in ascending order along both rows and columns, determine whether a given target value exists anywhere in it.

> **Analogy: Navigating a City Grid Where Addresses Increase Both East and South**
> 
> Like searching for a specific address in a city grid where street numbers increase both heading east and heading south. Starting from the northeast corner (the highest-numbered street heading east, lowest heading south), if the current address is too high, moving west (west addresses are lower) makes sense; if too low, moving south (south addresses are higher) makes sense. Either way, one entire direction of unnecessary searching is eliminated with each single comparison.

![](../images/search-a-2d-matrix-ii/1785015851337-978525837.png)

*Too big means move left, eliminating a column; too small means move down, eliminating a row*

---

## 4. Understand with Examples

### Example: matrix = [[1,4,7,11,15],[2,5,8,12,19],[3,6,9,16,22],[10,13,14,17,24],[18,21,23,26,30]], target = 5

| Step | Result | Why |
|---|---|---|
| Starting at top-right (0,4)=15: too big, move left; (0,3)=11: too big, move left; (0,2)=7: too big, move left; (0,1)=4: too small, move down; (1,1)=5: match! | Found at (1,1) | Each comparison correctly eliminates an entire row or column of candidates |
| Answer | true | target 5 exists in the matrix |

### Example: matrix = same as above, target = 20

| Step | Result | Why |
|---|---|---|
| Following the same staircase logic, the walk eventually exits the matrix bounds without ever finding a match | No match found | target 20 never appears anywhere in this matrix |
| Answer | false | The search correctly concludes target does not exist |

---

## 5. How Should We Think?

Before checking every single cell, notice that starting from the right corner, a single comparison can definitively rule out an entire row or column at once, thanks to the matrix being sorted in two directions.

> 💡 **Building the Intuition**
> 
> Observation 1: Starting at the top-right corner, moving LEFT along a row only ever decreases values, and moving DOWN along a column only ever increases values.  
>   
> Observation 2: If the current cell's value is greater than target, then every cell BELOW it in the same column is even larger (column is ascending top to bottom), so none of them can possibly equal target either; it's safe to move left, abandoning this entire column.  
>   
> Observation 3: If the current cell's value is less than target, then every cell to its LEFT in the same row is even smaller (row is ascending left to right), so none of them can possibly equal target either; it's safe to move down, abandoning this entire row.  
>   
> Observation 4: This process continues until either target is found (a match), or the pointers walk off the matrix entirely (target doesn't exist).  
>   
> Recognizing that a single comparison, from the right starting corner, can always rule out an entire row OR column definitively (never both are ambiguous at once) is what makes this staircase technique correct and efficient.

This is the classic staircase two-pointer search, the same family of technique used in Count Negative Numbers in a Sorted Matrix, adapted here for finding a specific target rather than counting negatives.

---

## 6. Brute Force Solution

Check every single cell in the matrix directly, comparing it against target.

### Step by step algorithm

- Iterate over every row and every column of the matrix.
- For every cell, check whether it equals target, returning true immediately if a match is found.

**python**

```python
def search_matrix(matrix, target):
    for row in matrix:
        for val in row:
            if val == target:                                              # check every single cell directly, ignoring the sorted structure
                return True
    return False


if __name__ == "__main__":
    matrix = [[1, 4, 7, 11, 15], [2, 5, 8, 12, 19], [3, 6, 9, 16, 22], [10, 13, 14, 17, 24], [18, 21, 23, 26, 30]]
    print(search_matrix(matrix, 5))
```

**java**

```java
import java.util.*;

public class Main {
    boolean searchMatrix(int[][] matrix, int target) {
        for (int[] row : matrix) {
            for (int val : row) {
                if (val == target) return true;                                   // check every single cell directly, ignoring the sorted structure
            }
        }
        return false;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] matrix = {{1, 4, 7, 11, 15}, {2, 5, 8, 12, 19}, {3, 6, 9, 16, 22}, {10, 13, 14, 17, 24}, {18, 21, 23, 26, 30}};
        System.out.println(solution.searchMatrix(matrix, 5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool searchMatrix(vector<vector<int>>& matrix, int target) {
    for (auto& row : matrix) {
        for (int val : row) {
            if (val == target) return true;                                     // check every single cell directly, ignoring the sorted structure
        }
    }
    return false;
}

int main() {
    vector<vector<int>> matrix = {{1, 4, 7, 11, 15}, {2, 5, 8, 12, 19}, {3, 6, 9, 16, 22}, {10, 13, 14, 17, 24}, {18, 21, 23, 26, 30}};
    cout << (searchMatrix(matrix, 5) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- Every cell is visited using a straightforward nested loop, since this brute force does not yet exploit the sorted structure at all.
- The function returns true immediately upon finding a match, avoiding unnecessary further checking.
- If the loops complete without any match, false is correctly returned.

---

## 7. Analyze the Brute Force

Every cell is checked directly, so the correct true/false result is always found.

> **Time and Space Complexity**
> 
> **Time:** O(m * n), potentially visiting every cell.  
> **Space:** O(1) extra.

**Limitation:** checking every cell individually ignores that the matrix being sorted along BOTH rows and columns guarantees an entire row or column can be eliminated from consideration with just a single comparison.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force checks every cell. Instead, start at the top-right corner and use two pointers (row, col). At each step, compare the current cell to target: if it matches, return true immediately; if it's too big, move left (eliminating the current column, since everything below is even bigger); if it's too small, move down (eliminating the current row, since everything to the left is even smaller). This walk visits at most m + n cells total.

Start with row = 0 and col = n - 1. While both pointers remain in bounds: if matrix[row][col] equals target, return true; if it's greater than target, decrement col; otherwise, increment row. Return false if the pointers exit the matrix without finding a match.

---

## 9. Optimized Solution

Walk a staircase path from the top-right corner, eliminating an entire row or column at each step.

### Dry run for matrix = [[1,4,7,11,15],[2,5,8,12,19],[3,6,9,16,22],[10,13,14,17,24],[18,21,23,26,30]], target = 5

| row | col | matrix[row][col] | Comparison | Action |
|---|---|---|---|---|
| 0 | 4 | 15 | 15 > 5 | Move left |
| 0 | 3 | 11 | 11 > 5 | Move left |
| 0 | 2 | 7 | 7 > 5 | Move left |
| 0 | 1 | 4 | 4 < 5 | Move down |
| 1 | 1 | 5 | 5 == 5 | Match found, return true |

> **Final answer**
> 
> The target 5 is found at (1,1), matching the expected result.

**python**

```python
def search_matrix(matrix, target):
    rows, cols = len(matrix), len(matrix[0])
    row, col = 0, cols - 1                                                  # start at the top-right corner
    while row < rows and col >= 0:
        if matrix[row][col] == target:
            return True
        elif matrix[row][col] > target:
            col -= 1                                                       # too big: everything below in this column is even bigger, eliminate the column
        else:
            row += 1                                                       # too small: everything left in this row is even smaller, eliminate the row
    return False


if __name__ == "__main__":
    matrix = [[1, 4, 7, 11, 15], [2, 5, 8, 12, 19], [3, 6, 9, 16, 22], [10, 13, 14, 17, 24], [18, 21, 23, 26, 30]]
    print(search_matrix(matrix, 5))
```

**java**

```java
import java.util.*;

public class Main {
    boolean searchMatrix(int[][] matrix, int target) {
        int rows = matrix.length, cols = matrix[0].length;
        int row = 0, col = cols - 1;                                              // start at the top-right corner
        while (row < rows && col >= 0) {
            if (matrix[row][col] == target) {
                return true;
            } else if (matrix[row][col] > target) {
                col--;                                                             // too big: everything below in this column is even bigger, eliminate the column
            } else {
                row++;                                                             // too small: everything left in this row is even smaller, eliminate the row
            }
        }
        return false;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] matrix = {{1, 4, 7, 11, 15}, {2, 5, 8, 12, 19}, {3, 6, 9, 16, 22}, {10, 13, 14, 17, 24}, {18, 21, 23, 26, 30}};
        System.out.println(solution.searchMatrix(matrix, 5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool searchMatrix(vector<vector<int>>& matrix, int target) {
    int rows = (int)matrix.size(), cols = (int)matrix[0].size();
    int row = 0, col = cols - 1;                                                // start at the top-right corner
    while (row < rows && col >= 0) {
        if (matrix[row][col] == target) {
            return true;
        } else if (matrix[row][col] > target) {
            col--;                                                               // too big: everything below in this column is even bigger, eliminate the column
        } else {
            row++;                                                               // too small: everything left in this row is even smaller, eliminate the row
        }
    }
    return false;
}

int main() {
    vector<vector<int>> matrix = {{1, 4, 7, 11, 15}, {2, 5, 8, 12, 19}, {3, 6, 9, 16, 22}, {10, 13, 14, 17, 24}, {18, 21, 23, 26, 30}};
    cout << (searchMatrix(matrix, 5) ? "true" : "false") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(m + n), since row only ever increases and col only ever decreases, together moving at most m + n times total.  
> **Space:** O(1) extra.

### Why This Works

Starting at the top-right corner, moving left always decreases value (row is ascending left to right) and moving down always increases value (column is ascending top to bottom). This means from any current position, a value greater than target guarantees every cell below the current one in this column is also greater (safe to eliminate the whole column by moving left), and a value less than target guarantees every cell to the left in this row is also smaller (safe to eliminate the whole row by moving down). Every comparison therefore makes guaranteed, irreversible progress.

| Case | What happens |
|---|---|
| matrix[row][col] == target | Target found; return true immediately |
| matrix[row][col] > target | Move left, eliminating the current column (everything below is even bigger) |
| matrix[row][col] < target | Move down, eliminating the current row (everything to the left is even smaller) |

### Code walkthrough

- Starting at the TOP-RIGHT corner (not top-left or any other corner) is essential, since it's the only corner where moving in each of the two directions produces a clean, single-direction value change.
- row only ever increases and col only ever decreases, so the total number of steps is bounded by m + n, never more.
- The loop condition (row = 0) correctly terminates the search once either pointer exits the matrix.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (check every cell) | O(m * n) | O(1) extra | Every cell is individually checked, ignoring the sorted structure entirely |
| Optimized (staircase walk from top-right) | O(m + n) | O(1) extra | Exploits the doubly-sorted structure to eliminate an entire row or column per step |

---

## 11. Key Takeaways

When a grid is sorted along both axes simultaneously, a single "staircase" pointer walk from the appropriate corner can eliminate entire rows or columns per step, turning an O(m*n) full scan into an O(m+n) search, the same underlying idea as Count Negative Numbers in a Sorted Matrix.

### Common mistakes

- Starting from the wrong corner (e.g., top-left), where BOTH directions increase, making it impossible to cleanly eliminate a row or column with a single comparison.
- Confusing this problem with the simpler "Search a 2D Matrix I" (where each row's last element is less than the next row's first, allowing a single binary search over the whole matrix treated as one sorted array); this problem's weaker sorting guarantee requires the staircase technique instead.
- Moving in the wrong direction after a comparison (e.g., moving down instead of left when the value is too big), which would fail to correctly eliminate the intended row or column.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| target is smaller than every element, or larger than every element | The staircase walk correctly exits the matrix bounds without finding a match, returning false |
| matrix has only 1 row or 1 column | The staircase walk degenerates naturally to a simple linear scan along that single row or column |
| target appears multiple times in the matrix | The walk returns true the moment it encounters any one occurrence, without needing to find every occurrence |

### Interview tips

- Explicitly justify why the top-right (or equivalently, bottom-left) corner is the only valid starting point for this staircase technique, since interviewers often specifically probe why the top-left corner would NOT work here.

> **If The Interviewer Says This, Think This**
> 
> "Matrix sorted along BOTH rows and columns (but NOT necessarily as one single fully sorted sequence), search for a target" points toward a staircase two-pointer walk from the top-right (or bottom-left) corner, eliminating an entire row or column per step.

### Interview Follow-up Questions

- How does this differ from "Search a 2D Matrix I"? That problem's stronger guarantee (each row's last element is less than the next row's first) means the whole matrix can be treated as one single sorted sequence, searchable via standard binary search in O(log(m*n)); this problem's weaker guarantee requires the O(m+n) staircase technique instead.
- How would you find the COUNT of occurrences of target, not just whether it exists? The staircase technique alone doesn't directly give a count; a different approach (e.g., counting elements less than or equal to target using a similar staircase idea) would be needed.
- Could this be solved with binary search on each row independently? Yes, giving O(m log n) time, slower than the O(m+n) staircase for large, roughly square matrices, but sometimes simpler to reason about.

### Pattern Connections

- The same staircase two-pointer technique used in Count Negative Numbers in a Sorted Matrix elsewhere in this category, here adapted for target search instead of counting negatives.

> **Complexity Summary**
> 
> Brute force: O(m * n) time, O(1) space.  
> Optimized (staircase walk): O(m + n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Staircase two-pointer walk from the top-right corner, exploiting a doubly-sorted matrix
- **Core Idea:** A value too big eliminates the current column (move left); a value too small eliminates the current row (move down)
- **Time:** O(m + n)
- **Space:** O(1)
- **Most Important Observation:** Starting at the top-right corner, every single comparison definitively rules out an entire row or column, since moving left only decreases and moving down only increases
- **Interview Difficulty:** Medium
- **One-line memory trick:** From the top-right, too big means go left, too small means go down

---

# Practice in the code editor

## Problem

Write an efficient algorithm that searches for a value target in an m x n integer matrix matrix. This matrix has the following properties:
- Integers in each row are sorted in ascending from left to right.
- Integers in each column are sorted in ascending from top to bottom.

Return true if target appears anywhere in the matrix, otherwise return false.

Unlike Search a 2D Matrix, a row does not have to start after the previous row ends, so the matrix cannot be treated as one sorted list. A classic O(m + n) method starts at the top right corner: if the value there equals target you are done; if it is greater than target, move one column left; if it is smaller, move one row down; stop when you leave the matrix.

Input format: the first line contains three integers m, n and target. Each of the next m lines contains n integers separated by spaces, one row of the matrix per line.

Output format: print true if target is found, otherwise print false.

## Examples

**Example 1**

```
Input:  matrix = [[1,4,7,11,15],[2,5,8,12,19],[3,6,9,16,22],[10,13,14,17,24],[18,21,23,26,30]], target = 5
Output: true
```

Starting at 15 (top right): 15 > 5 go left to 11, 11 > 5 go left to 7, 7 > 5 go left to 4, 4 < 5 go down to 5, which equals target.
**Example 2**

```
Input:  matrix = [[1,4,7,11,15],[2,5,8,12,19],[3,6,9,16,22],[10,13,14,17,24],[18,21,23,26,30]], target = 20
Output: false
```

The search moves from 15 down to 19 and 22, left to 16, down to 17 and 26, then left through 23 and 21 to 18. Since 18 < 20 the search moves down and leaves the matrix without finding 20.

## Constraints

- `m == matrix.length`
- `n == matrix[i].length`
- `1 <= n, m <= 300`
- `-10^9 <= matrix[i][j] <= 10^9`
- `All the integers in each row are sorted in ascending order`
- `All the integers in each column are sorted in ascending order`
- `-10^9 <= target <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Start at the top-right corner, where moving left only decreases values and moving down only increases values.

</details>

<details><summary>Hint 2</summary>

If the current cell is greater than target, move left (eliminating the entire column below, since it's even bigger).

</details>

<details><summary>Hint 3</summary>

If the current cell is less than target, move down (eliminating the entire row to the left, since it's even smaller).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m, n, target;
    cin >> m >> n >> target;
    vector<vector<int>> matrix(m, vector<int>(n));
    for (int i = 0; i < m; i++)
        for (int j = 0; j < n; j++)
            cin >> matrix[i][j];

    // Write your solution here.
    // Print "true" if target exists anywhere in matrix, otherwise
    // print "false".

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
        int target = sc.nextInt();
        int[][] matrix = new int[m][n];
        for (int i = 0; i < m; i++)
            for (int j = 0; j < n; j++)
                matrix[i][j] = sc.nextInt();

        // Write your solution here.
        // Print "true" if target exists anywhere in matrix, otherwise
        // print "false".
    }
}

```

**python**

```python
def main():
    m, n, target = map(int, input().split())
    matrix = [list(map(int, input().split())) for _ in range(m)]

    # Write your solution here.
    # Print "true" if target exists anywhere in matrix, otherwise
    # print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [m, n, target] = data[0].split(' ').map(Number);
const matrix = [];
for (let i = 0; i < m; i++) matrix.push(data[i + 1].split(' ').map(Number));

// Write your solution here.
// Print "true" if target exists anywhere in matrix, otherwise
// print "false".

```

## Sample test cases

**Test 1**

Input:

```
5 5 5
1 4 7 11 15
2 5 8 12 19
3 6 9 16 22
10 13 14 17 24
18 21 23 26 30
```

Expected output:

```
true
```
**Test 2**

Input:

```
5 5 20
1 4 7 11 15
2 5 8 12 19
3 6 9 16 22
10 13 14 17 24
18 21 23 26 30
```

Expected output:

```
false
```

