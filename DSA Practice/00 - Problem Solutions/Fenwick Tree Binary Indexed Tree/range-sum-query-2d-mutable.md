# Range Sum Query 2D - Mutable

Difficulty: **Advanced** · Level 2 · 12 min read · Tags: fenwick-tree, design, matrix · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: re-summing an entire rectangle on every query versus a 2D Fenwick tree balancing update and sumRegion to O(log rows times log cols).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/range-sum-query-2d-mutable  
Code editor: https://algorithmxlr8.io/solve-dsa/range-sum-query-2d-mutable

## 1. Problem Statement

**Problem Summary:** Given a 2D matrix, design a class supporting update(row, col, val), which sets matrix[row][col] to val, and sumRegion(row1, col1, row2, col2), which returns the sum of the rectangle with top-left corner (row1, col1) and bottom-right corner (row2, col2). Both operations can be called repeatedly, in any order.

![](../images/range-sum-query-2d-mutable/1785405195120-584933769.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | An initial matrix, then a mix of update and sumRegion calls |
| Output | The result of every sumRegion call |
| Goal | Support both operations quickly, even when interleaved many times |
| Constraints | rows, cols <= 200; up to 10000 calls to update and sumRegion combined |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Both point UPDATES and RECTANGLE SUM queries need to be fast | The 2D generalization of a Fenwick tree, built for exactly this combination |
| This is Range Sum Query - Mutable, but in two dimensions | The same delta-update-plus-4-corner-query idea, extended with a second dimension |

---

## 3. Understand the Problem

This is the 2D version of Range Sum Query - Mutable: maintain a matrix that can be updated at a single cell at any time, while also answering "what is the sum of this rectangle" queries, both needing to stay efficient under repeated, interleaved calls.

> **Analogy: A Spreadsheet Supporting Fast Cell Edits and Fast Rectangular Totals**
> 
> Picture a large spreadsheet where a single cell can be edited at any time, and a rectangular block of cells needs its total computed on demand. A 2D Fenwick tree organizes the sheet into overlapping partial rectangle sums, so both an edit and a rectangle total only ever touch a small number of entries.

![](../images/range-sum-query-2d-mutable/1785405196897-125019239.png)

*A 2D Fenwick tree: every update or query touches only a small number of cells*

---

## 4. Understand with Examples

### Example: matrix as given, sumRegion(2,1,4,3)

Summing rows 2 to 4 and columns 1 to 3 gives 8.

### Example continued: update(3,2,2), sumRegion(2,1,4,3)

After changing the cell at (3,2) from 0 to 2, the same rectangle sum becomes 10.

---

## 5. How Should We Think?

Before choosing between a plain matrix (fast update, slow rectangle sum) or a plain 2D prefix sum matrix (fast sum, slow update), notice the 1D Fenwick tree idea from Range Sum Query - Mutable extends naturally into two dimensions.

> 💡 **Building the Intuition**
> 
> Observation 1: A plain matrix supports O(1) updates but O(rows times cols) rectangle sums.  
>   
> Observation 2: A plain 2D prefix sum matrix supports O(1) rectangle sums but O(rows times cols) updates, since a change shifts every later prefix sum.  
>   
> Observation 3: A 2D Fenwick tree splits each cell's contribution among O(log rows times log cols) partial-sum entries, so both an update and a prefix-sum query only touch that many entries.  
>   
> Observation 4: A rectangle sum, sumRegion(r1, c1, r2, c2), is then the standard 2D inclusion-exclusion: prefix(r2,c2) minus prefix(r1-1,c2) minus prefix(r2,c1-1) plus prefix(r1-1,c1-1), each an O(log rows times log cols) query.

This leads to maintaining a 2D Fenwick tree: update adjusts it by the change in a cell's value, and sumRegion combines four 2D prefix queries via inclusion-exclusion.

---

## 6. Brute Force Solution

Keep a plain matrix. On update, overwrite the cell directly. On sumRegion, add up every cell in the rectangle directly, from scratch.

### Step by step algorithm

- Store the matrix as a plain 2D array.
- update(row, col, val): set matrix[row][col] to val directly.
- sumRegion(r1, c1, r2, c2): loop over every cell in the rectangle, summing directly.

**python**

```python
class NumMatrix:
    def __init__(self, matrix):
        self.matrix = [row[:] for row in matrix]

    def update(self, row, col, val):
        self.matrix[row][col] = val               # O(1) update

    def sum_region(self, row1, col1, row2, col2):
        total = 0
        for r in range(row1, row2 + 1):              # re-sum the whole rectangle every time
            for c in range(col1, col2 + 1):
                total += self.matrix[r][c]
        return total
```

**java**

```java
public class NumMatrix {
    int[][] matrix;

    NumMatrix(int[][] matrix) {
        this.matrix = matrix;
    }

    void update(int row, int col, int val) {
        matrix[row][col] = val;                       // O(1) update
    }

    int sumRegion(int row1, int col1, int row2, int col2) {
        int total = 0;
        for (int r = row1; r <= row2; r++)               // re-sum the whole rectangle every time
            for (int c = col1; c <= col2; c++)
                total += matrix[r][c];
        return total;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class NumMatrix {
public:
    vector<vector<int>> matrix;

    NumMatrix(vector<vector<int>>& matrix) : matrix(matrix) {}

    void update(int row, int col, int val) {
        matrix[row][col] = val;                          // O(1) update
    }

    int sumRegion(int row1, int col1, int row2, int col2) {
        int total = 0;
        for (int r = row1; r <= row2; r++)                  // re-sum the whole rectangle every time
            for (int c = col1; c <= col2; c++)
                total += matrix[r][c];
        return total;
    }
};
```

### Why the code is written this way

- update is trivially fast, a single write.
- sumRegion recomputes the sum of the entire requested rectangle from scratch every single call.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(1) per update, O(rows times cols) per sumRegion in the worst case.  
> **Space:** O(rows times cols).

**Limitation:** if sumRegion is called often, or on large rectangles, repeatedly re-summing from scratch becomes the bottleneck.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why a plain matrix or a plain 2D prefix sum matrix is not enough: one makes updates fast at the cost of slow sums, the other flips the tradeoff entirely.  
>   
> What structure balances both: a 2D Fenwick tree, splitting each cell's contribution among a logarithmic number of overlapping partial-sum entries in both dimensions.  
>   
> The core idea: update by the DIFFERENCE between old and new cell values, and answer sumRegion with the standard 4-corner inclusion-exclusion over 2D prefix queries, each O(log rows times log cols).

Build a 2D Fenwick tree from the initial matrix. On update(row, col, val), compute the delta from the current value and add it into the tree at (row, col). On sumRegion(r1, c1, r2, c2), combine four 2D prefix queries via inclusion-exclusion: prefix(r2,c2) minus prefix(r1-1,c2) minus prefix(r2,c1-1) plus prefix(r1-1,c1-1).

---

## 9. Optimized Solution

![](../images/range-sum-query-2d-mutable/1785405200544-62782151.png)

*Optimized flow: 2D Fenwick tree, delta updates, 4-corner inclusion-exclusion queries*

**python**

```python
class NumMatrix:
    def __init__(self, matrix):
        self.rows = len(matrix)
        self.cols = len(matrix[0])
        self.matrix = [row[:] for row in matrix]
        self.bit = [[0] * (self.cols + 1) for _ in range(self.rows + 1)]
        for r in range(self.rows):
            for c in range(self.cols):
                self._add(r, c, matrix[r][c])

    def _add(self, r, c, delta):
        i = r + 1
        while i <= self.rows:
            j = c + 1
            while j <= self.cols:
                self.bit[i][j] += delta
                j += j & (-j)
            i += i & (-i)

    def _prefix(self, r, c):
        if r < 0 or c < 0:
            return 0
        s = 0
        i = r + 1
        while i > 0:
            j = c + 1
            while j > 0:
                s += self.bit[i][j]
                j -= j & (-j)
            i -= i & (-i)
        return s

    def update(self, row, col, val):
        delta = val - self.matrix[row][col]     # adjust by just the change
        self.matrix[row][col] = val
        self._add(row, col, delta)

    def sum_region(self, row1, col1, row2, col2):
        return (self._prefix(row2, col2) - self._prefix(row1 - 1, col2)
                - self._prefix(row2, col1 - 1) + self._prefix(row1 - 1, col1 - 1))   # 4-corner inclusion-exclusion
```

**java**

```java
public class NumMatrix {
    int rows, cols;
    int[][] matrix, bit;

    NumMatrix(int[][] matrix) {
        rows = matrix.length; cols = matrix[0].length;
        this.matrix = new int[rows][cols];
        bit = new int[rows + 1][cols + 1];
        for (int r = 0; r < rows; r++)
            for (int c = 0; c < cols; c++)
                update(r, c, matrix[r][c]);
    }

    void add(int r, int c, int delta) {
        for (int i = r + 1; i <= rows; i += i & (-i))
            for (int j = c + 1; j <= cols; j += j & (-j))
                bit[i][j] += delta;
    }

    int prefix(int r, int c) {
        if (r < 0 || c < 0) return 0;
        int s = 0;
        for (int i = r + 1; i > 0; i -= i & (-i))
            for (int j = c + 1; j > 0; j -= j & (-j))
                s += bit[i][j];
        return s;
    }

    void update(int row, int col, int val) {
        int delta = val - matrix[row][col];       // adjust by just the change
        matrix[row][col] = val;
        add(row, col, delta);
    }

    int sumRegion(int row1, int col1, int row2, int col2) {
        return prefix(row2, col2) - prefix(row1 - 1, col2)
             - prefix(row2, col1 - 1) + prefix(row1 - 1, col1 - 1);   // 4-corner inclusion-exclusion
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class NumMatrix {
public:
    int rows, cols;
    vector<vector<int>> matrix, bit;

    NumMatrix(vector<vector<int>>& matrix) : matrix(matrix) {
        rows = matrix.size(); cols = matrix[0].size();
        bit.assign(rows + 1, vector<int>(cols + 1, 0));
        for (int r = 0; r < rows; r++)
            for (int c = 0; c < cols; c++) {
                int val = matrix[r][c];
                this->matrix[r][c] = 0;
                update(r, c, val);
            }
    }

    void add(int r, int c, int delta) {
        for (int i = r + 1; i <= rows; i += i & (-i))
            for (int j = c + 1; j <= cols; j += j & (-j))
                bit[i][j] += delta;
    }

    int prefix(int r, int c) {
        if (r < 0 || c < 0) return 0;
        int s = 0;
        for (int i = r + 1; i > 0; i -= i & (-i))
            for (int j = c + 1; j > 0; j -= j & (-j))
                s += bit[i][j];
        return s;
    }

    void update(int row, int col, int val) {
        int delta = val - matrix[row][col];         // adjust by just the change
        matrix[row][col] = val;
        add(row, col, delta);
    }

    int sumRegion(int row1, int col1, int row2, int col2) {
        return prefix(row2, col2) - prefix(row1 - 1, col2)
             - prefix(row2, col1 - 1) + prefix(row1 - 1, col1 - 1);     // 4-corner inclusion-exclusion
    }
};
```

### Why This Works

The 2D Fenwick tree structure guarantees that both an update and a prefix-sum query only touch O(log rows times log cols) entries, since each cell's value is folded into a logarithmic number of overlapping partial-sum ranges in both directions. Updating by the DIFFERENCE keeps the tree consistent without a rebuild, and any rectangle sum reduces to the standard 4-corner inclusion-exclusion over 2D prefix queries.

> **Time and Space Complexity**
> 
> **Time:** O(log rows times log cols) per update and per sumRegion.  
> **Space:** O(rows times cols) for the 2D Fenwick tree.

---

## 10. Complexity Comparison

| Solution | update | sumRegion | Interview Recommendation |
|---|---|---|---|
| Brute force (plain matrix) | O(1) | O(rows times cols) | Fine only if sumRegion is rare or rectangles are small. |
| Optimized (2D Fenwick tree) | O(log rows times log cols) | O(log rows times log cols) | The expected answer, balances both operations. |

---

## 11. Key Takeaways

Range Sum Query 2D - Mutable is the direct 2D extension of Range Sum Query - Mutable: the same delta-update and inclusion-exclusion ideas, just applied across two dimensions instead of one.

### Common Mistakes

- Forgetting the standard 2D inclusion-exclusion formula (add back the doubly-subtracted corner) when computing a rectangle sum from prefix queries.
- Updating by the new value instead of the DELTA between old and new values.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| sumRegion over a single cell | Returns just that cell's value. |
| Repeated updates to the same cell | Each applied as a delta from whatever the current value was. |

### Interview Tips

Presenting this explicitly as "Range Sum Query - Mutable, extended to 2D" and reusing the same delta-update and inclusion-exclusion reasoning demonstrates the connection clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how does this differ from the 1D version"**, think: the same Fenwick tree idea, just indexed in two dimensions, with the standard 4-corner inclusion-exclusion for rectangle sums.

### Interview Follow-up Questions

- How would you extend this to 3 or more dimensions?
- How does a 2D segment tree compare to a 2D Fenwick tree for this same problem?

### Pattern Connections

- Range Sum Query - Mutable, the 1D version this problem directly extends.
- Any 2D range-update or range-query problem built on Fenwick trees or segment trees.

> **Complexity Summary**
> 
> The brute force runs update in O(1) and sumRegion in O(rows times cols). The optimized 2D Fenwick tree runs both in O(log rows times log cols). Both use O(rows times cols) space.

---

## 12. Final Summary

- **Pattern:** a 2D Fenwick tree, the direct extension of the 1D Range Sum Query - Mutable technique.
- **Core Idea:** update by the delta between old and new cell values; answer a rectangle sum with the standard 4-corner inclusion-exclusion over 2D prefix queries.
- **Time:** O(1) update / O(rows times cols) sumRegion for the brute force, O(log rows times log cols) for both in the optimized approach.
- **Space:** O(rows times cols) for both.
- **Most Important Observation:** this is exactly the 1D Fenwick tree technique, extended dimension by dimension.
- **Interview Difficulty:** a natural follow-up to the 1D version once that is understood.
- **One line memory trick:** 2D Fenwick tree; update by the delta, query with 4-corner inclusion-exclusion.

---

# Practice in the code editor

## Problem

Given a 2D matrix matrix, handle multiple queries of the following types:
- Update the value of a cell in matrix.
- Calculate the sum of the elements of matrix inside the rectangle defined by its upper left corner (row1, col1) and lower right corner (row2, col2).

Implement the NumMatrix class:
- NumMatrix(int[][] matrix) Initializes the object with the integer matrix matrix.
- void update(int row, int col, int val) Updates the value of matrix[row][col] to be val.
- int sumRegion(int row1, int col1, int row2, int col2) Returns the sum of the elements of matrix inside the rectangle defined by its upper left corner (row1, col1) and lower right corner (row2, col2).

Rows and columns are indexed from 0, and the rectangle includes both corners: it covers every cell in rows row1 through row2 and columns col1 through col2. update replaces the old value with val (it does not add to it), and every later sumRegion must see the new value. Updates and queries can come in any order, so a structure such as a 2D Fenwick tree (binary indexed tree) or a 2D segment tree keeps both operations fast.

Input format: the first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n integers, one row of matrix. The next line contains q, the number of operations. Each of the next q lines is either "update row col val" or "sumRegion row1 col1 row2 col2".

Output format: for each sumRegion operation, in the given order, print the sum of its rectangle on its own line. update operations print nothing.

## Examples

**Example 1**

```
Input:  matrix = [[3,0,1,4,2],[5,6,3,2,1],[1,2,0,1,5],[4,1,0,1,7],[1,0,3,0,5]], operations = [["sumRegion",2,1,4,3],["sumRegion",2,1,4,3]]
Output: [8,8]
```

sumRegion(2, 1, 4, 3) covers rows 2 to 4 and columns 1 to 3: (2 + 0 + 1) + (1 + 0 + 1) + (0 + 3 + 0) = 8. Nothing changes between the two calls, so the second call also returns 8.
**Example 2**

```
Input:  matrix = [[3,0,1,4,2],[5,6,3,2,1],[1,2,0,1,5],[4,1,0,1,7],[1,0,3,0,5]], operations = [["sumRegion",2,1,4,3],["update",3,2,2]]
Output: [8]
```

sumRegion(2, 1, 4, 3) returns 8 as before. update(3, 2, 2) then sets matrix[3][2] from 0 to 2, which prints nothing; a later sumRegion over that cell would see the new value.

## Constraints

- `m == matrix.length`
- `n == matrix[i].length`
- `1 <= m, n <= 200`
- `-1000 <= matrix[i][j] <= 1000`
- `0 <= row < m`
- `0 <= col < n`
- `-1000 <= val <= 1000`
- `0 <= row1 <= row2 < m`
- `0 <= col1 <= col2 < n`
- `At most 5000 calls will be made to sumRegion and update`

## Hints

<details><summary>Hint 1</summary>

This is the 2D extension of Range Sum Query - Mutable, using a 2D Fenwick tree.

</details>

<details><summary>Hint 2</summary>

On update, adjust the tree by the DELTA between the new and old cell value.

</details>

<details><summary>Hint 3</summary>

A rectangle sum is the standard 4-corner inclusion-exclusion over 2D prefix queries.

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
    int q;
    cin >> q;

    // Write your solution here.
    // Build a 2D Fenwick tree, then process q operations:
    // "update row col val" (no output) or "sumRegion row1 col1 row2 col2" (print the sum).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int rows = sc.nextInt(), cols = sc.nextInt();
        int[][] matrix = new int[rows][cols];
        for (int i = 0; i < rows; i++)
            for (int j = 0; j < cols; j++)
                matrix[i][j] = sc.nextInt();
        int q = sc.nextInt();

        // Write your solution here.
        // Build a 2D Fenwick tree, then process q operations:
        // "update row col val" (no output) or "sumRegion row1 col1 row2 col2" (print the sum).
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split('\n')
    idx = 0
    rows, cols = map(int, data[idx].split()); idx += 1
    matrix = []
    for _ in range(rows):
        matrix.append(list(map(int, data[idx].split()))); idx += 1
    q = int(data[idx]); idx += 1

    # Write your solution here.
    # Build a 2D Fenwick tree, then process q operations:
    # "update row col val" (no output) or "sumRegion row1 col1 row2 col2" (print the sum).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [rows, cols] = data[idx++].split(/\s+/).map(Number);
const matrix = [];
for (let i = 0; i < rows; i++) matrix.push(data[idx++].split(/\s+/).map(Number));
const q = parseInt(data[idx++]);

// Write your solution here.
// Build a 2D Fenwick tree, then process q operations:
// "update row col val" (no output) or "sumRegion row1 col1 row2 col2" (print the sum).

```

## Sample test cases

**Test 1**

Input:

```
5 5
3 0 1 4 2
5 6 3 2 1
1 2 0 1 5
4 1 0 1 7
1 0 3 0 5
2
sumRegion 2 1 4 3
sumRegion 2 1 4 3
```

Expected output:

```
8
8
```

