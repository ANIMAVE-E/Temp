# Toeplitz Matrix

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: matrix · Category: Matrix

> Brute force to optimized: explicitly tracing every diagonal versus a single-pass local check against each cell's upper-left neighbor.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/toeplitz-matrix  
Code editor: https://algorithmxlr8.io/solve-dsa/toeplitz-matrix

## 1. Problem Statement

Given an m x n matrix **matrix**, return true if it is a TOEPLITZ MATRIX: every diagonal running from top-left to bottom-right has all the same elements.

![](../images/toeplitz-matrix/1785014878709-63243803.png)

*A single pass checks every cell against its immediate upper-left neighbor*

| Aspect | Detail |
|---|---|
| Input | An m x n integer matrix matrix |
| Output | true if every top-left-to-bottom-right diagonal is constant, false otherwise |
| Goal | Check this in a single pass, without explicitly tracing out every diagonal |
| Constraints | m == matrix.length; n == matrix[i].length; 1 <= m, n <= 20; 0 <= matrix[i][j] <= 99 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A whole DIAGONAL must be constant | This is equivalent to a purely LOCAL condition: every cell must equal the cell diagonally above-left of it |
| Checking a global property (whole diagonals) can be reduced to checking pairs of adjacent cells | A single pass comparing matrix[i][j] to matrix[i-1][j-1] for every valid cell suffices |
| No need to know which diagonal a cell belongs to, or trace it explicitly | The local pairwise check alone guarantees the global diagonal-constant property, by simple chaining |

---

## 3. Understand the Problem

Given a matrix, check whether every diagonal running from its top-left to its bottom-right direction consists of entirely identical values.

> **Analogy: Checking a Repeating Wallpaper Pattern for Consistency**
> 
> Like checking a grid of wallpaper tiles for a diagonally repeating pattern, where every tile should exactly match the tile diagonally above and to its left. Rather than tracing out each full diagonal stripe of tiles from one end to the other, simply checking every single tile against its one immediate upper-left neighbor is enough: if every such pair matches, the entire diagonal must be constant by simple chaining, since each tile links directly to the one before it.

![](../images/toeplitz-matrix/1785014883124-869309838.png)

*Checking only immediate upper-left neighbors is equivalent to checking whole diagonals, by chaining*

---

## 4. Understand with Examples

### Example: matrix = [[1,2,3,4],[5,1,2,3],[9,5,1,2]]

| Step | Result | Why |
|---|---|---|
| Every cell matches its upper-left neighbor: e.g., matrix[1][1]=1 matches matrix[0][0]=1; matrix[2][2]=1 matches matrix[1][1]=1 | Every diagonal is constant | Tracing any diagonal confirms all its values are identical |
| Answer | true | The matrix is Toeplitz |

### Example: matrix = [[1,2],[2,2]]

| Step | Result | Why |
|---|---|---|
| matrix[1][1]=2 should match matrix[0][0]=1, but it doesn't | A mismatch is found immediately | The diagonal starting at (0,0) is not constant, since it contains both 1 and 2 |
| Answer | false | The matrix is not Toeplitz |

---

## 5. How Should We Think?

Before explicitly tracing out every individual diagonal from its starting point to check that all its values match, notice that a purely local, pairwise check achieves the exact same result.

> 💡 **Building the Intuition**
> 
> Observation 1: A diagonal running top-left to bottom-right consists of cells (i, j), (i+1, j+1), (i+2, j+2), and so on, where every consecutive pair of cells along it differs by exactly (+1, +1) in position.  
>   
> Observation 2: If every cell matches the cell immediately diagonally above-left of it (matrix[i][j] == matrix[i-1][j-1]) for every valid (i, j), then by simple chaining, every cell along any given diagonal must equal every other cell on that same diagonal, since each one matches its immediate predecessor.  
>   
> Observation 3: This means the ENTIRE diagonal-constant property can be verified with a single, purely local check at every cell, without ever needing to know which diagonal a cell belongs to or trace it out explicitly.  
>   
> Observation 4: A single pass over all cells (i, j) with i >= 1 and j >= 1, checking matrix[i][j] against matrix[i-1][j-1], is both necessary and sufficient to confirm the whole matrix is Toeplitz.  
>   
> Recognizing that a GLOBAL structural property (whole diagonals being constant) reduces to a simple LOCAL pairwise check (adjacent diagonal neighbors matching) is what avoids ever needing to trace out and store entire diagonals.

This is a local-implies-global reduction: checking only immediate diagonal neighbors is provably equivalent to checking whole diagonals, thanks to the transitive chaining of equality.

---

## 6. Brute Force Solution

For every diagonal (identified by its starting cell along the top row or left column), explicitly walk it from start to end, checking that every value matches the first.

### Step by step algorithm

- For every possible diagonal starting point (every cell in the first column, and every cell in the first row except the corner, to avoid double-counting), walk that diagonal from start to end.
- While walking, compare every cell's value to the diagonal's very first value; if any mismatch is found, the matrix is not Toeplitz.

**python**

```python
def is_toeplitz_matrix(matrix):
    rows = len(matrix)
    cols = len(matrix[0])

    def check_diagonal(start_row, start_col):
        value = matrix[start_row][start_col]
        i, j = start_row, start_col
        while i < rows and j < cols:
            if matrix[i][j] != value:                                       # walk the whole diagonal, comparing every cell to its first value
                return False
            i += 1
            j += 1
        return True

    for start_row in range(rows):                                          # every diagonal starting somewhere in the first column
        if not check_diagonal(start_row, 0):
            return False
    for start_col in range(1, cols):                                       # every diagonal starting somewhere in the first row (excluding the corner, already covered)
        if not check_diagonal(0, start_col):
            return False
    return True


if __name__ == "__main__":
    print(is_toeplitz_matrix([[1, 2, 3, 4], [5, 1, 2, 3], [9, 5, 1, 2]]))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isToeplitzMatrix(int[][] matrix) {
        int rows = matrix.length, cols = matrix[0].length;
        for (int startRow = 0; startRow < rows; startRow++) {                     // every diagonal starting somewhere in the first column
            if (!checkDiagonal(matrix, startRow, 0, rows, cols)) return false;
        }
        for (int startCol = 1; startCol < cols; startCol++) {                     // every diagonal starting somewhere in the first row (excluding the corner)
            if (!checkDiagonal(matrix, 0, startCol, rows, cols)) return false;
        }
        return true;
    }

    boolean checkDiagonal(int[][] matrix, int startRow, int startCol, int rows, int cols) {
        int value = matrix[startRow][startCol];
        int i = startRow, j = startCol;
        while (i < rows && j < cols) {
            if (matrix[i][j] != value) return false;                                // walk the whole diagonal, comparing every cell to its first value
            i++;
            j++;
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.isToeplitzMatrix(new int[][]{{1, 2, 3, 4}, {5, 1, 2, 3}, {9, 5, 1, 2}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool checkDiagonal(vector<vector<int>>& matrix, int startRow, int startCol, int rows, int cols) {
    int value = matrix[startRow][startCol];
    int i = startRow, j = startCol;
    while (i < rows && j < cols) {
        if (matrix[i][j] != value) return false;                                  // walk the whole diagonal, comparing every cell to its first value
        i++;
        j++;
    }
    return true;
}

bool isToeplitzMatrix(vector<vector<int>>& matrix) {
    int rows = (int)matrix.size(), cols = (int)matrix[0].size();
    for (int startRow = 0; startRow < rows; startRow++) {                           // every diagonal starting somewhere in the first column
        if (!checkDiagonal(matrix, startRow, 0, rows, cols)) return false;
    }
    for (int startCol = 1; startCol < cols; startCol++) {                           // every diagonal starting somewhere in the first row (excluding the corner)
        if (!checkDiagonal(matrix, 0, startCol, rows, cols)) return false;
    }
    return true;
}

int main() {
    vector<vector<int>> matrix = {{1, 2, 3, 4}, {5, 1, 2, 3}, {9, 5, 1, 2}};
    cout << (isToeplitzMatrix(matrix) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- Diagonals are enumerated by their starting cell: every row in the first column, plus every column in the first row except the very corner (already covered by the first loop), covering every diagonal exactly once.
- checkDiagonal walks its diagonal fully from the given start, comparing every subsequent cell against the diagonal's own first value.
- The function returns false the instant any mismatch is found along any diagonal, short-circuiting further checking.

---

## 7. Analyze the Brute Force

Every diagonal is explicitly traced and validated in full, so the correct answer is always found.

> **Time and Space Complexity**
> 
> **Time:** O(rows * cols), since every cell is visited exactly once across all the diagonal walks combined (each cell belongs to exactly one diagonal).  
> **Space:** O(1) extra.

**Limitation:** explicitly identifying diagonal starting points and walking each one separately adds unnecessary bookkeeping, when a single direct pass comparing every cell to its immediate upper-left neighbor achieves the exact same validation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force explicitly enumerates and walks every diagonal from its starting point. Instead, recognize that checking every cell against its immediate upper-left neighbor (matrix[i][j] == matrix[i-1][j-1]) is exactly equivalent to the whole-diagonal-constant property, by simple transitive chaining. A single nested loop over all cells with i >= 1 and j >= 1 suffices, with no need to track which diagonal any given cell belongs to.

For every cell (i, j) with i from 1 to rows-1 and j from 1 to cols-1, check whether matrix[i][j] equals matrix[i-1][j-1]. If any pair doesn't match, return false immediately. If every pair matches, return true.

---

## 9. Optimized Solution

Check every cell against its immediate upper-left diagonal neighbor in a single, direct pass.

### Dry run for matrix = [[1,2,3,4],[5,1,2,3],[9,5,1,2]]

| (i, j) | matrix[i][j] | matrix[i-1][j-1] | Match? |
|---|---|---|---|
| (1,1) | 1 | 1 | Yes |
| (1,2) | 2 | 2 | Yes |
| (1,3) | 3 | 3 | Yes |
| (2,1) | 5 | 5 | Yes |
| (2,2) | 1 | 1 | Yes |
| (2,3) | 2 | 2 | Yes |

> **Final answer**
> 
> Every cell matches its upper-left neighbor, so the answer is true, matching the expected result.

**python**

```python
def is_toeplitz_matrix(matrix):
    rows = len(matrix)
    cols = len(matrix[0])
    for i in range(1, rows):
        for j in range(1, cols):
            if matrix[i][j] != matrix[i - 1][j - 1]:                        # every cell must match its immediate upper-left diagonal neighbor
                return False
    return True


if __name__ == "__main__":
    print(is_toeplitz_matrix([[1, 2, 3, 4], [5, 1, 2, 3], [9, 5, 1, 2]]))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isToeplitzMatrix(int[][] matrix) {
        int rows = matrix.length, cols = matrix[0].length;
        for (int i = 1; i < rows; i++) {
            for (int j = 1; j < cols; j++) {
                if (matrix[i][j] != matrix[i - 1][j - 1]) {                        // every cell must match its immediate upper-left diagonal neighbor
                    return false;
                }
            }
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.isToeplitzMatrix(new int[][]{{1, 2, 3, 4}, {5, 1, 2, 3}, {9, 5, 1, 2}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isToeplitzMatrix(vector<vector<int>>& matrix) {
    int rows = (int)matrix.size(), cols = (int)matrix[0].size();
    for (int i = 1; i < rows; i++) {
        for (int j = 1; j < cols; j++) {
            if (matrix[i][j] != matrix[i - 1][j - 1]) {                          // every cell must match its immediate upper-left diagonal neighbor
                return false;
            }
        }
    }
    return true;
}

int main() {
    vector<vector<int>> matrix = {{1, 2, 3, 4}, {5, 1, 2, 3}, {9, 5, 1, 2}};
    cout << (isToeplitzMatrix(matrix) ? "true" : "false") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(rows * cols), visiting every eligible cell exactly once, with early exit on the first mismatch found.  
> **Space:** O(1) extra.

### Why This Works

If matrix[i][j] equals matrix[i-1][j-1] for EVERY valid (i, j), then following any diagonal from its starting cell forward, each step confirms the next cell equals the previous one, and by simple transitivity, every cell along that diagonal must be equal to the diagonal's first value. Conversely, if the matrix truly is Toeplitz, every such local pair trivially matches, since they lie on the same constant diagonal. The local check and the global property are therefore exactly equivalent.

| Case | What happens |
|---|---|
| matrix[i][j] == matrix[i-1][j-1] for a given cell | This cell is consistent with its diagonal so far; continue checking |
| matrix[i][j] != matrix[i-1][j-1] for some cell | The diagonal through this cell is not constant; the matrix is not Toeplitz |

### Code walkthrough

- The loop bounds (i, j starting at 1) naturally skip the first row and first column, since those cells have no upper-left neighbor to compare against.
- The comparison is purely local, requiring no knowledge of which diagonal a given cell belongs to.
- The function returns false immediately upon the first mismatch, avoiding unnecessary further comparisons.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (explicitly walk every diagonal) | O(rows * cols) | O(1) extra | Same asymptotic complexity, but with extra bookkeeping to enumerate and walk diagonals explicitly |
| Optimized (local upper-left neighbor check) | O(rows * cols) | O(1) extra | A single direct pass, with no need to track diagonal membership at all |

---

## 11. Key Takeaways

Recognizing that a global structural property (every diagonal being constant) reduces to a simple local pairwise check (matching immediate diagonal neighbors) via transitive chaining is a broadly useful simplification technique.

### Common mistakes

- Explicitly tracing out and storing full diagonals when a much simpler local check suffices.
- Comparing a cell to the wrong neighbor (e.g., matrix[i-1][j] or matrix[i][j-1], which check row/column consistency, not diagonal consistency).
- Forgetting to skip the first row and first column, which have no valid upper-left neighbor to compare against.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| matrix has only 1 row or 1 column | The answer is trivially true, since there are no (i,j) pairs with both i>=1 and j>=1 to check |
| matrix is 1x1 | Trivially true, with no diagonal longer than a single cell to worry about |
| Every value in matrix is identical | The answer is true, since every cell trivially matches its upper-left neighbor |

### Interview tips

- Explicitly state and justify the local-implies-global reduction (why checking immediate upper-left neighbors alone is sufficient) before coding, since this insight is the entire crux of an efficient solution here.

> **If The Interviewer Says This, Think This**
> 
> "Every diagonal must satisfy some constant/consistent property" points toward reducing the check to comparing each cell against its immediate diagonal neighbor, relying on transitive chaining rather than tracing full diagonals explicitly.

### Interview Follow-up Questions

- How would you handle this if the matrix were given as a stream of rows (not all available in memory at once)? Only the immediately previous row ever needs to be kept in memory, since each cell only ever needs to compare against the row directly above it.
- How would you check anti-diagonals (top-right to bottom-left) instead? The same local-check idea applies, but comparing matrix[i][j] to matrix[i-1][j+1] instead.
- What if the matrix had missing (unknown) values that could be filled in to make it Toeplitz? This becomes a constraint-satisfaction problem: group cells by diagonal, and check that every diagonal's known values (if any) agree, then any unknowns could be filled with that diagonal's established value.

### Pattern Connections

- A local-implies-global structural check, conceptually related to Matrix Diagonal Sum's direct index-formula thinking, but here reducing a whole-diagonal-consistency check to a single adjacent-pair comparison instead of summing specific known positions.

> **Complexity Summary**
> 
> Brute force: O(rows * cols) time, O(1) space.  
> Optimized (local upper-left neighbor check): O(rows * cols) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Local-implies-global reduction: checking immediate diagonal neighbors instead of tracing whole diagonals
- **Core Idea:** Every diagonal is constant if and only if every cell equals the cell diagonally above-left of it, by transitive chaining
- **Time:** O(rows * cols)
- **Space:** O(1)
- **Most Important Observation:** A global "whole diagonal is constant" property reduces to a simple local pairwise check, with no need to trace or track diagonal membership
- **Interview Difficulty:** Easy
- **One-line memory trick:** matrix[i][j] == matrix[i-1][j-1] for every valid cell

---

# Practice in the code editor

## Problem

Given an m x n matrix, return true if the matrix is Toeplitz. Otherwise, return false.

A matrix is Toeplitz if every diagonal from top-left to bottom-right has the same elements. A diagonal starts at a cell in the first row or the first column and continues one row down and one column right at a time until it leaves the matrix. Equivalently, matrix[i][j] == matrix[i - 1][j - 1] must hold for every cell with i >= 1 and j >= 1.

A matrix with a single row or a single column is always Toeplitz, because each of its diagonals holds just one element.

Input format: the first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n integers separated by single spaces, one row of the matrix.

Output format: print true if the matrix is Toeplitz, otherwise print false.

Follow up:
- What if the matrix is stored on disk, and the memory is limited such that you can only load at most one row of the matrix into the memory at once?
- What if the matrix is so large that you can only load up a partial row into the memory at once?

## Examples

**Example 1**

```
Input:  matrix = [[1,2,3,4],[5,1,2,3],[9,5,1,2]]
Output: true
```

The diagonals are [9], [5, 5], [1, 1, 1], [2, 2, 2], [3, 3] and [4]. In each diagonal all elements are the same, so the answer is true.
**Example 2**

```
Input:  matrix = [[1,2],[2,2]]
Output: false
```

The diagonal [1, 2] has different elements.

## Constraints

- `m == matrix.length`
- `n == matrix[i].length`
- `1 <= m, n <= 20`
- `0 <= matrix[i][j] <= 99`

## Hints

<details><summary>Hint 1</summary>

A diagonal running top-left to bottom-right consists of cells related by (+1, +1) steps in position.

</details>

<details><summary>Hint 2</summary>

If every cell equals the cell diagonally above-left of it, then by transitive chaining, every cell on a diagonal equals every other cell on that same diagonal.

</details>

<details><summary>Hint 3</summary>

Check matrix[i][j] against matrix[i-1][j-1] for every cell with i >= 1 and j >= 1; this local check alone is equivalent to the whole-diagonal-constant property.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int rows, cols;
    cin >> rows >> cols;
    vector<vector<int>> matrix(rows, vector<int>(cols));
    for (int i = 0; i < rows; i++)
        for (int j = 0; j < cols; j++)
            cin >> matrix[i][j];

    // Write your solution here.
    // Print "true" if every top-left-to-bottom-right diagonal has
    // all the same elements, otherwise print "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int rows = sc.nextInt();
        int cols = sc.nextInt();
        int[][] matrix = new int[rows][cols];
        for (int i = 0; i < rows; i++)
            for (int j = 0; j < cols; j++)
                matrix[i][j] = sc.nextInt();

        // Write your solution here.
        // Print "true" if every top-left-to-bottom-right diagonal has
        // all the same elements, otherwise print "false".
    }
}

```

**python**

```python
def main():
    rows, cols = map(int, input().split())
    matrix = [list(map(int, input().split())) for _ in range(rows)]

    # Write your solution here.
    # Print "true" if every top-left-to-bottom-right diagonal has
    # all the same elements, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [rows, cols] = data[0].split(' ').map(Number);
const matrix = [];
for (let i = 0; i < rows; i++) matrix.push(data[i + 1].split(' ').map(Number));

// Write your solution here.
// Print "true" if every top-left-to-bottom-right diagonal has
// all the same elements, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
3 4
1 2 3 4
5 1 2 3
9 5 1 2
```

Expected output:

```
true
```
**Test 2**

Input:

```
2 2
1 2
2 2
```

Expected output:

```
false
```

