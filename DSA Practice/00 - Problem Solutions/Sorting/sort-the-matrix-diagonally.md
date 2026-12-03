# Sort the Matrix Diagonally

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: Sorting, Matrix, Hash Map · Category: Sorting

> Sort every diagonal of a matrix independently, using row-minus-column as a grouping key.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sort-the-matrix-diagonally  
Code editor: https://algorithmxlr8.io/solve-dsa/sort-the-matrix-diagonally

## 1. Problem Statement

A matrix diagonal is a diagonal line of cells starting from a cell in the topmost row or leftmost column and extending down-right until the matrix boundary. Given an m x n grid mat, sort each matrix diagonal in ascending order and return the resulting matrix.

![](../images/sort-the-matrix-diagonally/1785062772798-998282587.png)

*Every diagonal shares the same value of row minus column; grouping by that key isolates each diagonal.*

| Field | Details |
|---|---|
| Input | mat[][] (m x n grid) |
| Diagonal | A set of cells (r, c), (r+1, c+1), (r+2, c+2), ... all sharing r - c |
| Output | Same-shaped matrix, each diagonal individually sorted ascending, top-left to bottom-right |

---

## 2. Pattern Detection

Every cell on the SAME diagonal (moving down-right) shares the identical value of row minus column. This turns "identify which cells belong to the same diagonal" into a simple grouping-by-key problem, exactly like bucketing values by a computed property.

> 💡 **Connection**
> 
> The "group by row minus column" identity is a standard matrix trick, the diagonal analog of "group by row" or "group by column."

---

## 3. Understand the Problem

Picture a grid where cells along each downward-right diagonal form a family, all sharing the same row-minus-column value. Sorting the matrix diagonally means sorting each family's values independently, then writing them back in the same top-left-to-bottom-right order along that diagonal.

![](../images/sort-the-matrix-diagonally/1785062774817-498293743.png)

*Each diagonal family is sorted independently, then written back in order.*

- For a cell at (r, c), r - c uniquely identifies its diagonal.
- Collect all values sharing the same r - c into one group, sort that group, and write the sorted values back along the same diagonal path.
- Diagonals starting from the top row (r - c >= 0) and from the left column (r - c < 0) are both covered by this same grouping.

---

## 4. Understand with Examples

mat = [[3,3,1,1],[2,2,1,2],[1,1,1,2]].

| Diagonal (r - c) | Cells (r,c) | Values before | Values sorted |
|---|---|---|---|
| -3 | (0,3) | [1] | [1] |
| -2 | (0,2),(1,3) | [1, 2] | [1, 2] |
| -1 | (0,1),(1,2) | [3, 1] | [1, 3] |
| 0 | (0,0),(1,1),(2,2) | [3, 2, 1] | [1, 2, 3] |
| 1 | (1,0),(2,1) | [2, 1] | [1, 2] |
| 2 | (2,0) | [1] | [1] |

> **Answer**
> 
> Writing each sorted diagonal back gives [[1,1,1,1],[1,2,2,2],[1,2,3,3]], matching the expected output exactly.

---

## 5. How Should We Think?

A direct approach walks each diagonal starting from the top row and separately from the left column, extracting its values, sorting them, and writing them back, one diagonal at a time. This is correct and clear but requires two separate loops (rows and columns).

Grouping by the single key r - c unifies both cases into one pass: every diagonal, whether it starts on the top row or the left column, has its own unique r - c value, so one grouping structure (a hash map) naturally separates all diagonals at once.

---

## 6. Brute Force Solution

Walk each diagonal starting from the top row, then each diagonal starting from the left column (excluding the corner already covered), sorting and writing back each one individually.

**python**

```python
def diagonal_sort(mat):
    m, n = len(mat), len(mat[0])
    result = [row[:] for row in mat]

    for start_row in range(m):
        r, c = start_row, 0
        values = []
        rr, cc = r, c
        while rr < m and cc < n:
            values.append(mat[rr][cc])
            rr += 1
            cc += 1
        values.sort()
        rr, cc = r, c
        for v in values:
            result[rr][cc] = v
            rr += 1
            cc += 1

    for start_col in range(1, n):
        r, c = 0, start_col
        values = []
        rr, cc = r, c
        while rr < m and cc < n:
            values.append(mat[rr][cc])
            rr += 1
            cc += 1
        values.sort()
        rr, cc = r, c
        for v in values:
            result[rr][cc] = v
            rr += 1
            cc += 1

    return result


if __name__ == "__main__":
    print(diagonal_sort([[3, 3, 1, 1], [2, 2, 1, 2], [1, 1, 1, 2]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] diagonalSort(int[][] mat) {
        int m = mat.length, n = mat[0].length;
        int[][] result = new int[m][n];
        for (int i = 0; i < m; i++) result[i] = mat[i].clone();

        for (int startRow = 0; startRow < m; startRow++) {
            List<Integer> values = new ArrayList<>();
            int rr = startRow, cc = 0;
            while (rr < m && cc < n) { values.add(mat[rr][cc]); rr++; cc++; }
            Collections.sort(values);
            rr = startRow; cc = 0;
            for (int v : values) { result[rr][cc] = v; rr++; cc++; }
        }
        for (int startCol = 1; startCol < n; startCol++) {
            List<Integer> values = new ArrayList<>();
            int rr = 0, cc = startCol;
            while (rr < m && cc < n) { values.add(mat[rr][cc]); rr++; cc++; }
            Collections.sort(values);
            rr = 0; cc = startCol;
            for (int v : values) { result[rr][cc] = v; rr++; cc++; }
        }
        return result;
    }

    public static void main(String[] args) {
        int[][] mat = {{3, 3, 1, 1}, {2, 2, 1, 2}, {1, 1, 1, 2}};
        for (int[] row : diagonalSort(mat)) System.out.println(Arrays.toString(row));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> diagonalSort(vector<vector<int>>& mat) {
    int m = mat.size(), n = mat[0].size();
    vector<vector<int>> result = mat;

    for (int startRow = 0; startRow < m; startRow++) {
        vector<int> values;
        int rr = startRow, cc = 0;
        while (rr < m && cc < n) { values.push_back(mat[rr][cc]); rr++; cc++; }
        sort(values.begin(), values.end());
        rr = startRow; cc = 0;
        for (int v : values) { result[rr][cc] = v; rr++; cc++; }
    }
    for (int startCol = 1; startCol < n; startCol++) {
        vector<int> values;
        int rr = 0, cc = startCol;
        while (rr < m && cc < n) { values.push_back(mat[rr][cc]); rr++; cc++; }
        sort(values.begin(), values.end());
        rr = 0; cc = startCol;
        for (int v : values) { result[rr][cc] = v; rr++; cc++; }
    }
    return result;
}

int main() {
    vector<vector<int>> mat = {{3, 3, 1, 1}, {2, 2, 1, 2}, {1, 1, 1, 2}};
    for (auto& row : diagonalSort(mat)) {
        for (int x : row) cout << x << " ";
        cout << endl;
    }
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(m * n * log(min(m,n))) | Every cell is visited once total across all diagonal walks, each diagonal sorted individually |
| Space | O(min(m,n)) | Temporary storage for one diagonal's values at a time |

> **Note**
> 
> This approach is already correct and reasonably efficient; the grouping version below is mainly a cleaner, single-pass way to express the same idea.

---

## 8. Optimize the Solution

Group every cell's value by r - c into a hash map in one pass. Sort each group (here sorted descending, to allow a cheap pop from the end when refilling). Walk the matrix once more in the same row-major order, popping the next value from the appropriate diagonal's group and writing it into place.

- Group all values by r - c, O(m * n).
- Sort each group descending, so popping from the end yields ascending order.
- Refill the matrix in row-major order, popping the correct diagonal group at each cell.

---

## 9. Optimized Solution

**python**

```python
from collections import defaultdict


def diagonal_sort(mat):
    m, n = len(mat), len(mat[0])
    groups = defaultdict(list)

    for r in range(m):
        for c in range(n):
            groups[r - c].append(mat[r][c])

    for key in groups:
        groups[key].sort(reverse=True)

    result = [row[:] for row in mat]
    for r in range(m):
        for c in range(n):
            result[r][c] = groups[r - c].pop()

    return result


if __name__ == "__main__":
    print(diagonal_sort([[3, 3, 1, 1], [2, 2, 1, 2], [1, 1, 1, 2]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] diagonalSort(int[][] mat) {
        int m = mat.length, n = mat[0].length;
        Map<Integer, List<Integer>> groups = new HashMap<>();

        for (int r = 0; r < m; r++) {
            for (int c = 0; c < n; c++) {
                groups.computeIfAbsent(r - c, k -> new ArrayList<>()).add(mat[r][c]);
            }
        }
        for (List<Integer> list : groups.values()) Collections.sort(list, Collections.reverseOrder());

        int[][] result = new int[m][n];
        for (int r = 0; r < m; r++) {
            for (int c = 0; c < n; c++) {
                List<Integer> list = groups.get(r - c);
                result[r][c] = list.remove(list.size() - 1);
            }
        }
        return result;
    }

    public static void main(String[] args) {
        int[][] mat = {{3, 3, 1, 1}, {2, 2, 1, 2}, {1, 1, 1, 2}};
        for (int[] row : diagonalSort(mat)) System.out.println(Arrays.toString(row));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> diagonalSort(vector<vector<int>>& mat) {
    int m = mat.size(), n = mat[0].size();
    unordered_map<int, vector<int>> groups;

    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            groups[r - c].push_back(mat[r][c]);
        }
    }
    for (auto& [key, vals] : groups) {
        sort(vals.begin(), vals.end(), greater<int>());
    }

    vector<vector<int>> result(m, vector<int>(n));
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            result[r][c] = groups[r - c].back();
            groups[r - c].pop_back();
        }
    }
    return result;
}

int main() {
    vector<vector<int>> mat = {{3, 3, 1, 1}, {2, 2, 1, 2}, {1, 1, 1, 2}};
    for (auto& row : diagonalSort(mat)) {
        for (int x : row) cout << x << " ";
        cout << endl;
    }
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, walk each diagonal separately | O(m * n * log(min(m,n))) | O(min(m,n)) |
| Optimized, group by r - c then refill | O(m * n * log(min(m,n))) | O(m * n) |

> **Note**
> 
> Both approaches share the same asymptotic time complexity; the grouped version trades a bit more memory for a cleaner, single unified pass instead of separate row-start and column-start loops.

---

## 11. Key Takeaways

- r - c is a constant along every downward-right diagonal, making it a natural grouping key.
- Grouping cells by a computed identity, then sorting and refilling each group, is a reusable pattern for any "sort along a structural line" matrix problem.
- Sorting each group descending and popping from the back is a small trick to get cheap O(1) access when refilling in ascending order.

---

## 12. Final Summary

Sort the Matrix Diagonally is solved by recognizing that r - c is constant along every diagonal, grouping all cell values by that key, sorting each group, and refilling the matrix in row-major order by popping from the correct diagonal's sorted group at each cell.

---

# Practice in the code editor

## Problem

A matrix diagonal is a diagonal line of cells starting from some cell in either the topmost row or leftmost column and going in the bottom-right direction until reaching the matrix's end. For example, the matrix diagonal starting from mat[2][0], where mat is a 6 x 3 matrix, includes cells mat[2][0], mat[3][1], and mat[4][2].

Given an m x n matrix mat of integers, sort each matrix diagonal in ascending order and return the resulting matrix.

All cells on one diagonal have the same value of i - j. Sorting a diagonal means its smallest value goes to its top-left cell and its largest value to its bottom-right cell. Values only move along their own diagonal, so different diagonals never mix.

Input format: The first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n integers separated by single spaces, one row of mat.

Output format: Print the resulting matrix: m lines, each containing the n values of one row separated by single spaces.

## Examples

**Example 1**

```
Input:  mat = [[3,3,1,1],[2,2,1,2],[1,1,1,2]]
Output: [[1,1,1,1],[1,2,2,2],[1,2,3,3]]
```

The main diagonal 3, 2, 1 becomes 1, 2, 3. The diagonal starting at mat[0][1] holds 3, 1, 2 and becomes 1, 2, 3. The diagonal starting at mat[1][0] holds 2, 1 and becomes 1, 2. The others are already sorted.
**Example 2**

```
Input:  mat = [[11,25,66,1,69,7],[23,55,17,45,15,52],[75,31,36,44,58,8],[22,27,33,25,68,4],[84,28,14,11,5,50]]
Output: [[5,17,4,1,52,7],[11,11,25,45,8,69],[14,23,25,44,58,15],[22,27,31,36,50,66],[84,28,75,33,55,68]]
```

Each diagonal is sorted on its own. For example the main diagonal 11, 55, 36, 25, 5 becomes 5, 11, 25, 36, 55.

## Constraints

- `m == mat.length`
- `n == mat[i].length`
- `1 <= m, n <= 100`
- `1 <= mat[i][j] <= 100`

## Hints

<details><summary>Hint 1</summary>

Every cell (r, c) on the same diagonal shares the same value of r - c.

</details>

<details><summary>Hint 2</summary>

Group all cell values by r - c into a hash map, then sort each group.

</details>

<details><summary>Hint 3</summary>

Refill the matrix in row-major order, taking the next unused value from the group matching each cell's r - c.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m, n;
    cin >> m >> n;
    vector<vector<int>> mat(m, vector<int>(n));
    for (int i = 0; i < m; i++)
        for (int j = 0; j < n; j++)
            cin >> mat[i][j];

    // Write your solution here.
    // Group every cell's value by (row - col), since that key is
    // constant along each diagonal. Sort each group, then refill the
    // matrix in row-major order, taking the next value from the
    // correct diagonal's group each time. Print the resulting matrix.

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
        int[][] mat = new int[m][n];
        for (int i = 0; i < m; i++)
            for (int j = 0; j < n; j++)
                mat[i][j] = sc.nextInt();

        // Write your solution here.
        // Group every cell's value by (row - col), since that key is
        // constant along each diagonal. Sort each group, then refill the
        // matrix in row-major order, taking the next value from the
        // correct diagonal's group each time. Print the resulting matrix.
    }
}

```

**python**

```python
def main():
    m, n = map(int, input().split())
    mat = [list(map(int, input().split())) for _ in range(m)]

    # Write your solution here.
    # Group every cell's value by (row - col), since that key is
    # constant along each diagonal. Sort each group, then refill the
    # matrix in row-major order, taking the next value from the
    # correct diagonal's group each time. Print the resulting matrix.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [m, n] = data[0].split(' ').map(Number);
const mat = [];
for (let i = 0; i < m; i++) mat.push(data[1 + i].split(' ').map(Number));

// Write your solution here.
// Group every cell's value by (row - col), since that key is
// constant along each diagonal. Sort each group, then refill the
// matrix in row-major order, taking the next value from the
// correct diagonal's group each time. Print the resulting matrix.

```

## Sample test cases

**Test 1**

Input:

```
3 4
3 3 1 1
2 2 1 2
1 1 1 2
```

Expected output:

```
1 1 1 1
1 2 2 2
1 2 3 3
```
**Test 2**

Input:

```
5 6
11 25 66 1 69 7
23 55 17 45 15 52
75 31 36 44 58 8
22 27 33 25 68 4
84 28 14 11 5 50
```

Expected output:

```
5 17 4 1 52 7
11 11 25 45 8 69
14 23 25 44 58 15
22 27 31 36 50 66
84 28 75 33 55 68
```

