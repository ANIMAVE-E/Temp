# Search a 2D Matrix

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: binary-search, matrix · Category: Binary Search

> Brute force to optimized: scanning every cell versus binary search over a virtual flattened 1D index.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/search-a-2d-matrix  
Code editor: https://algorithmxlr8.io/solve-dsa/search-a-2d-matrix

## 1. Problem Statement

**Problem Summary:** Given an m x n matrix where each row is sorted in ascending order, and the first integer of each row is greater than the last integer of the previous row, return true if target exists in the matrix, or false otherwise, in O(log(m times n)) time.

![](../images/search-a-2d-matrix/1785419776121-448189833.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | matrix (m rows, n columns, sorted as described), target |
| Output | true if target exists anywhere in the matrix, false otherwise |
| Goal | Achieve O(log(m*n)) by treating the matrix as one virtual sorted 1D array |
| Constraints | 1 <= m, n <= 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Each row sorted, and rows themselves in increasing order relative to each other" | The entire matrix, read row by row, is equivalent to one single sorted 1D array |
| "O(log(m*n)) required" | Standard binary search over a virtual index space spanning the whole matrix |

---

## 3. Understand the Problem

Because every row is individually sorted, and each row's first element exceeds the previous row's last element, reading the matrix left-to-right, top-to-bottom produces one single, fully sorted sequence of m times n values. This means the entire 2D search problem can be treated as a standard 1D binary search.

> **Analogy: A Sorted List Wrapped Onto Multiple Shelves**
> 
> Picture a single long sorted list of books, but physically arranged across several shelves, filling each shelf left to right before moving to the next. Even though the books are split across shelves, the overall order is still perfectly sorted, so the same binary search strategy used for a single shelf still works, just with a small conversion from "position in the list" to "which shelf and which spot."

![](../images/search-a-2d-matrix/1785419778257-720401557.png)

*Reading the matrix row by row produces one single sorted 1D array, enabling standard binary search*

---

## 4. Understand with Examples

### Example: matrix = [[1,3,5,7],[10,11,16,20],[23,30,34,60]], target = 3

Result: true. Flattened, the matrix reads [1,3,5,7,10,11,16,20,23,30,34,60], and 3 is present.

---

## 5. How Should We Think?

Before searching row by row (which would still need a per-row binary search, O(m log n)), notice that the matrix's described sorted structure means it behaves EXACTLY like one flat sorted array of size m*n, and standard binary search applies directly once each virtual 1D index is converted to a (row, column) pair.

> 💡 **Building the Intuition**
> 
> Observation 1: If the matrix were physically flattened row by row into one array, that array would be fully sorted, given the problem's guarantees about row order and row-to-row ordering.  
>   
> Observation 2: Binary search over a virtual index range [0, m*n - 1] works exactly as it would over a real 1D array, just needing a way to map a virtual index back to its actual (row, column) position.  
>   
> Observation 3: For a 0-indexed virtual index i in a matrix with n columns, the row is i divided by n (integer division), and the column is i modulo n.  
>   
> Observation 4: This mapping lets a single binary search over the virtual index directly answer whether target exists, in O(log(m*n)) total.

This leads to binary searching over a virtual index range [0, m*n-1], converting each candidate index to its (row, column) via integer division and modulo, and comparing that cell's value to target.

---

## 6. Brute Force Solution

Scan every cell of the matrix directly, comparing each to target.

### Step by step algorithm

- Iterate over every row and every column.
- If matrix[row][col] equals target, return true.
- If the scan completes without a match, return false.

**python**

```python
def search_matrix_brute(matrix, target):
    for row in matrix:
        for val in row:                          # scan every cell
            if val == target:
                return True
    return False
```

**java**

```java
public class Main {
    static boolean searchMatrixBrute(int[][] matrix, int target) {
        for (int[] row : matrix) {
            for (int val : row) {                       // scan every cell
                if (val == target) return true;
            }
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool searchMatrixBrute(vector<vector<int>>& matrix, int target) {
    for (auto& row : matrix) {
        for (int val : row) {                            // scan every cell
            if (val == target) return true;
        }
    }
    return false;
}
```

### Why the code is written this way

- A direct nested scan checks every cell, correct regardless of any sorted structure.
- This costs O(m times n), ignoring the sorted structure entirely, which allows O(log(m*n)) instead.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(m times n).  
> **Space:** O(1).

**Limitation:** the described sorted structure means the matrix is equivalent to one flat sorted array; binary search over a virtual 1D index achieves O(log(m*n)) instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why row-by-row scanning is unnecessary: given the matrix's sorted guarantees, it behaves identically to a single flat sorted array, just physically laid out in rows.  
>   
> The virtual-index trick: binary search over indices 0 to m*n-1 exactly as if this were a real 1D array; the only extra step is converting a virtual index i to its actual (row, column) via row = i // n, column = i % n.  
>   
> Applying the comparison: fetch matrix[row][column] for the candidate virtual index, compare it to target, and narrow the binary search range exactly as in standard 1D binary search.  
>   
> The core idea: standard binary search over a virtual flattened index space, with a simple row/column conversion at each step.

Binary search over virtual index range [0, m*n-1]. At each step, convert the midpoint to (row, column), compare matrix[row][column] to target, and narrow the range accordingly.

---

## 9. Optimized Solution

### Dry run for matrix = [[1,3,5,7],[10,11,16,20],[23,30,34,60]], target = 3

| lo | hi | mid (virtual index) | (row,col) | value | Action |
|---|---|---|---|---|---|
| 0 | 11 | 5 | (1,1) | 11 | 11 > 3, hi = 4 |
| 0 | 4 | 2 | (0,2) | 5 | 5 > 3, hi = 1 |
| 0 | 1 | 0 | (0,0) | 1 | 1 < 3, lo = 1 |
| 1 | 1 | 1 | (0,1) | 3 | found, return true |

![](../images/search-a-2d-matrix/1785419781587-111051475.png)

*Binary search a virtual flattened index, converting to (row, column) at each step*

**python**

```python
def search_matrix(matrix, target):
    m, n = len(matrix), len(matrix[0])
    lo, hi = 0, m * n - 1
    while lo <= hi:
        mid = (lo + hi) // 2
        row, col = divmod(mid, n)                  # convert virtual index to (row, col)
        val = matrix[row][col]
        if val == target:
            return True
        if val < target:
            lo = mid + 1
        else:
            hi = mid - 1
    return False
```

**java**

```java
public class Main {
    static boolean searchMatrix(int[][] matrix, int target) {
        int m = matrix.length, n = matrix[0].length;
        int lo = 0, hi = m * n - 1;
        while (lo <= hi) {
            int mid = (lo + hi) / 2;
            int row = mid / n, col = mid % n;             // convert virtual index to (row, col)
            int val = matrix[row][col];
            if (val == target) return true;
            if (val < target) lo = mid + 1;
            else hi = mid - 1;
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool searchMatrix(vector<vector<int>>& matrix, int target) {
    int m = matrix.size(), n = matrix[0].size();
    int lo = 0, hi = m * n - 1;
    while (lo <= hi) {
        int mid = (lo + hi) / 2;
        int row = mid / n, col = mid % n;                  // convert virtual index to (row, col)
        int val = matrix[row][col];
        if (val == target) return true;
        if (val < target) lo = mid + 1;
        else hi = mid - 1;
    }
    return false;
}
```

### Why This Works

Since the matrix's rows are individually sorted and ordered relative to each other exactly as the problem guarantees, reading it row by row produces one single, fully sorted sequence. Mapping a virtual 1D index i to (i // n, i % n) correctly recovers the value at that position in this equivalent flattened sequence, so standard binary search applies unchanged, just with this small index-conversion step at each comparison.

> **Time and Space Complexity**
> 
> **Time:** O(log(m times n)).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Scan every cell | O(m times n) | O(1) | Correct, but ignores the sorted structure entirely. |
| Binary search over a virtual flattened index | O(log(m times n)) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Search a 2D Matrix demonstrates that a matrix with strong enough sorted guarantees is really just a 1D sorted array in disguise, and standard binary search applies directly with a simple index-to-coordinate conversion.

### Common Mistakes

- Using row/column division and modulo in the wrong order (row = mid // n, col = mid % n, not the reverse).
- Confusing this problem with Search a 2D Matrix II (where rows and columns are each sorted independently but NOT globally ordered), which requires a different technique (staircase search).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single-row or single-column matrix | Still works correctly, since it reduces to standard 1D binary search. |
| target smaller than every element or larger than every element | Returns false correctly. |

### Interview Tips

Explicitly stating "given these sorted guarantees, this matrix behaves exactly like one 1D sorted array" clarifies why a single binary search (not a per-row search) suffices.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"each row sorted, and rows collectively ordered too"**, think: treat the whole matrix as one flattened 1D sorted array, binary search directly.

### Interview Follow-up Questions

- How would this differ if only rows AND columns were independently sorted, without the global row-ordering guarantee (Search a 2D Matrix II)?
- How would you find the position of the FIRST or LAST occurrence if duplicates were allowed?

### Pattern Connections

- Search a 2D Matrix II, a related but structurally different problem requiring a staircase search instead.
- Any problem where a multi-dimensional structure secretly behaves as a 1D sorted sequence.

> **Complexity Summary**
> 
> The full cell scan runs in O(m times n) time; the virtual-index binary search runs in O(log(m times n)) time, both using O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search over a virtual flattened 1D index, converting to (row, column) at each step.
- **Core Idea:** treat the matrix as one sorted 1D array of size m*n; binary search it directly, mapping each virtual index via integer division and modulo.
- **Time:** O(m times n) for the full scan, O(log(m times n)) for the optimized binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** the matrix's sorted guarantees mean it is functionally identical to a single flat sorted array.
- **Interview Difficulty:** an accessible extension of standard binary search to a 2D structure.
- **One line memory trick:** binary search a virtual index; row = index/n, col = index%n.

---

# Practice in the code editor

## Problem

You are given an m x n integer matrix matrix with the following two properties:
- Each row is sorted in non-decreasing order.
- The first integer of each row is greater than the last integer of the previous row.

Given an integer target, return true if target is in matrix or false otherwise.

You must write a solution in O(log(m * n)) time complexity.

Because of the two properties, reading the matrix row by row gives one sorted list of m * n values. A single binary search over the indices 0 to m * n - 1 works, where index k corresponds to the cell at row k / n and column k mod n.

Input format: the first line contains two integers m and n. Each of the next m lines contains n integers separated by spaces, one row of the matrix per line. The last line contains the integer target.

Output format: print true if target is in the matrix, otherwise print false.

## Examples

**Example 1**

```
Input:  matrix = [[1,3,5,7],[10,11,16,20],[23,30,34,60]], target = 3
Output: true
```

3 is in the first row at column 1.
**Example 2**

```
Input:  matrix = [[1,3,5,7],[10,11,16,20],[23,30,34,60]], target = 13
Output: false
```

13 would have to be in the second row between 11 and 16, but it is not there.

## Constraints

- `m == matrix.length`
- `n == matrix[i].length`
- `1 <= m, n <= 100`
- `-10^4 <= matrix[i][j], target <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Treat the matrix as one flattened sorted 1D array of size m*n.

</details>

<details><summary>Hint 2</summary>

Binary search virtual index i in [0, m*n-1].

</details>

<details><summary>Hint 3</summary>

Convert i to (row, col) via row=i/n, col=i%n; compare matrix[row][col] to target.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m, n;
    cin >> m >> n;
    vector<vector<int>> matrix(m, vector<int>(n));
    for (int i = 0; i < m; i++) for (int j = 0; j < n; j++) cin >> matrix[i][j];
    int target;
    cin >> target;

    // Write your solution here.
    // Print "true" or "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int m = sc.nextInt(), n = sc.nextInt();
        int[][] matrix = new int[m][n];
        for (int i = 0; i < m; i++) for (int j = 0; j < n; j++) matrix[i][j] = sc.nextInt();
        int target = sc.nextInt();

        // Write your solution here.
        // Print "true" or "false".
    }
}

```

**python**

```python
def main():
    m, n = map(int, input().split())
    matrix = [list(map(int, input().split())) for _ in range(m)]
    target = int(input())

    # Write your solution here.
    # Print "true" or "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [m, n] = data[0].split(' ').map(Number);
const matrix = [];
for (let i = 0; i < m; i++) matrix.push(data[1 + i].split(/\s+/).map(Number));
const target = parseInt(data[1 + m]);

// Write your solution here.
// Print "true" or "false".

```

## Sample test cases

**Test 1**

Input:

```
3 4
1 3 5 7
10 11 16 20
23 30 34 60
3
```

Expected output:

```
true
```

