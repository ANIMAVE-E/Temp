# Transpose Matrix

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: matrix · Category: Matrix

> Brute force to optimized: building rows via repeated appends versus pre-allocating the known final shape and assigning directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/transpose-matrix  
Code editor: https://algorithmxlr8.io/solve-dsa/transpose-matrix

## 1. Problem Statement

Given a 2D integer array **matrix**, return its TRANSPOSE: the matrix formed by flipping matrix over its main diagonal, so that row and column indices of every element are swapped.

![](../images/transpose-matrix/1785012376238-184635663.png)

*Every element at [i][j] moves to [j][i] in the transposed result*

| Aspect | Detail |
|---|---|
| Input | A 2D integer array matrix with rows rows and cols columns |
| Output | The transposed matrix, with cols rows and rows columns |
| Goal | Produce the transposed matrix directly, without unnecessary intermediate rebuilding |
| Constraints | 1 <= rows, cols <= 1000; 1 <= rows * cols <= 10^5; -10^9 <= matrix[i][j] <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every element's row and column index need to be SWAPPED | A direct index mapping: result[j][i] = matrix[i][j] |
| The output shape (cols x rows) is known in advance | Pre-allocate the exact result shape upfront, rather than growing it dynamically |
| Matrix has rows rows and cols columns (not necessarily square) | The transpose always requires new storage, since rows and cols can differ, changing the physical shape |

---

## 3. Understand the Problem

Given a matrix with rows rows and cols columns, produce its transpose: a new matrix with cols rows and rows columns, where the element at row i, column j in the original becomes the element at row j, column i in the result.

> **Analogy: Flipping a Grid of Seats Over Its Diagonal**
> 
> Like relabeling a rectangular grid of theater seats by swapping "row number" and "seat number" for every seat, turning a grid of R rows and C seats-per-row into a grid of C rows and R seats-per-row, with each seat's occupant carried over to its new, swapped position.

![](../images/transpose-matrix/1785012377987-692202729.png)

*Swapping every element's row and column index also swaps the matrix's overall shape*

---

## 4. Understand with Examples

### Example: matrix = [[1,2,3],[4,5,6],[7,8,9]]

| Step | Result | Why |
|---|---|---|
| Row 0 [1,2,3] becomes column 0 of the result; row 1 [4,5,6] becomes column 1; row 2 [7,8,9] becomes column 2 | Result: [[1,4,7],[2,5,8],[3,6,9]] | Every element matrix[i][j] moves to result[j][i] |
| Answer | [[1,4,7],[2,5,8],[3,6,9]] | This is the transpose of the original 3x3 matrix |

### Example: matrix = [[1,2,3],[4,5,6]] (non-square, 2 rows by 3 columns)

| Step | Result | Why |
|---|---|---|
| The 2x3 input becomes a 3x2 output: row 0 [1,2,3] becomes column 0; row 1 [4,5,6] becomes column 1 | Result: [[1,4],[2,5],[3,6]] | The output shape is always the input's shape with rows and columns swapped |
| Answer | [[1,4],[2,5],[3,6]] | This is the transpose of the original 2x3 matrix, now shaped 3x2 |

---

## 5. How Should We Think?

Before building the result row by row with dynamic appends, notice that the exact final shape is already known upfront, letting the result be pre-allocated and filled directly.

> 💡 **Building the Intuition**
> 
> Observation 1: The transpose of a matrix with rows rows and cols columns always has exactly cols rows and rows columns, a shape known immediately from the input's dimensions.  
>   
> Observation 2: Every single element matrix[i][j] has one, and only one, destination in the result: position [j][i]. There's no ambiguity or need to search for where an element belongs.  
>   
> Observation 3: Since the destination for every element is known directly from its own indices, the result can be pre-allocated to its exact final size, and every element can be placed directly, with no dynamic resizing or intermediate rebuilding needed at all.  
>   
> Recognizing that the exact output shape and every element's destination are both known in advance (unlike problems requiring conditional logic to decide where something belongs) is what makes a single direct-assignment pass sufficient.

This is a direct index-mapping problem: every element's destination is a simple, known formula (swap the two indices), with no decision-making required at all.

---

## 6. Brute Force Solution

Build each new row of the result by appending elements one at a time, iterating column-major over the original matrix.

### Step by step algorithm

- For every column j of the original matrix, build a new row by appending matrix[i][j] for every row i, in order.
- Collect these new rows together to form the transposed matrix.

**python**

```python
def transpose(matrix):
    rows = len(matrix)
    cols = len(matrix[0])
    result = []
    for j in range(cols):
        new_row = []
        for i in range(rows):
            new_row.append(matrix[i][j])                                   # build each new row by appending one element at a time
        result.append(new_row)
    return result


if __name__ == "__main__":
    print(transpose([[1, 2, 3], [4, 5, 6], [7, 8, 9]]))
```

**java**

```java
import java.util.*;

public class Main {
    int[][] transpose(int[][] matrix) {
        int rows = matrix.length;
        int cols = matrix[0].length;
        List<List<Integer>> result = new ArrayList<>();
        for (int j = 0; j < cols; j++) {
            List<Integer> newRow = new ArrayList<>();
            for (int i = 0; i < rows; i++) {
                newRow.add(matrix[i][j]);                                        // build each new row by appending one element at a time
            }
            result.add(newRow);
        }
        int[][] output = new int[cols][rows];
        for (int j = 0; j < cols; j++)
            for (int i = 0; i < rows; i++)
                output[j][i] = result.get(j).get(i);
        return output;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] result = solution.transpose(new int[][]{{1, 2, 3}, {4, 5, 6}, {7, 8, 9}});
        for (int[] row : result) System.out.println(Arrays.toString(row));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> transpose(vector<vector<int>>& matrix) {
    int rows = (int)matrix.size();
    int cols = (int)matrix[0].size();
    vector<vector<int>> result;
    for (int j = 0; j < cols; j++) {
        vector<int> newRow;
        for (int i = 0; i < rows; i++) {
            newRow.push_back(matrix[i][j]);                                    // build each new row by appending one element at a time
        }
        result.push_back(newRow);
    }
    return result;
}

int main() {
    vector<vector<int>> matrix = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
    vector<vector<int>> result = transpose(matrix);
    for (auto& row : result) {
        for (int x : row) cout << x << " ";
        cout << endl;
    }
    return 0;
}
```

### Why the code is written this way

- Each new row is built by appending elements one at a time, which works correctly but repeatedly resizes the underlying row storage as it grows.
- The outer loop iterates over columns first, since each output row corresponds to one column of the original matrix.
- result naturally ends up with the correct final shape once every row has been fully built and collected.

---

## 7. Analyze the Brute Force

Every element is visited and placed correctly, so the transpose is always produced accurately.

> **Time and Space Complexity**
> 
> **Time:** O(rows * cols), visiting every element exactly once, though repeated appends can carry extra amortized overhead from dynamic array resizing.  
> **Space:** O(rows * cols) for the output matrix, which is unavoidable since the output has just as many elements as the input.

**Limitation:** building each row via repeated appends does unnecessary extra work managing dynamic resizing, when the exact final size of every row is already known in advance and could be allocated directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force repeatedly appends to grow each row of the result, incurring avoidable resizing overhead. Instead, since the final shape (cols rows, each of length rows) is known immediately from the input's dimensions, pre-allocate the result matrix to that exact size upfront. Then, in a single pass over every (i, j) position in the original matrix, directly assign result[j][i] = matrix[i][j], with no resizing or rebuilding needed at all.

Pre-allocate a result matrix of size cols by rows. For every position (i, j) in the original matrix, directly assign matrix[i][j] to result[j][i].

---

## 9. Optimized Solution

Pre-allocate the exact final shape, then directly assign every element to its transposed position.

### Dry run for matrix = [[1,2,3],[4,5,6],[7,8,9]]

| (i, j) | matrix[i][j] | Assigned to result[j][i] |
|---|---|---|
| (0,0) | 1 | result[0][0] = 1 |
| (0,1) | 2 | result[1][0] = 2 |
| (0,2) | 3 | result[2][0] = 3 |
| (1,0) | 4 | result[0][1] = 4 |
| (1,1) | 5 | result[1][1] = 5 |
| (1,2) | 6 | result[2][1] = 6 |
| (2,0) | 7 | result[0][2] = 7 |
| (2,1) | 8 | result[1][2] = 8 |
| (2,2) | 9 | result[2][2] = 9 |

> **Final result**
> 
> result = [[1,4,7],[2,5,8],[3,6,9]], matching the expected transpose exactly.

**python**

```python
def transpose(matrix):
    rows = len(matrix)
    cols = len(matrix[0])
    result = [[0] * rows for _ in range(cols)]                             # pre-allocate the exact final shape upfront, no resizing needed
    for i in range(rows):
        for j in range(cols):
            result[j][i] = matrix[i][j]                                    # directly place each element at its transposed position
    return result


if __name__ == "__main__":
    print(transpose([[1, 2, 3], [4, 5, 6], [7, 8, 9]]))
```

**java**

```java
import java.util.*;

public class Main {
    int[][] transpose(int[][] matrix) {
        int rows = matrix.length;
        int cols = matrix[0].length;
        int[][] result = new int[cols][rows];                                     // pre-allocate the exact final shape upfront, no resizing needed
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                result[j][i] = matrix[i][j];                                        // directly place each element at its transposed position
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] result = solution.transpose(new int[][]{{1, 2, 3}, {4, 5, 6}, {7, 8, 9}});
        for (int[] row : result) System.out.println(Arrays.toString(row));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> transpose(vector<vector<int>>& matrix) {
    int rows = (int)matrix.size();
    int cols = (int)matrix[0].size();
    vector<vector<int>> result(cols, vector<int>(rows));                          // pre-allocate the exact final shape upfront, no resizing needed
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            result[j][i] = matrix[i][j];                                            // directly place each element at its transposed position
        }
    }
    return result;
}

int main() {
    vector<vector<int>> matrix = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
    vector<vector<int>> result = transpose(matrix);
    for (auto& row : result) {
        for (int x : row) cout << x << " ";
        cout << endl;
    }
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(rows * cols), visiting every element exactly once with no resizing overhead.  
> **Space:** O(rows * cols) for the output matrix, which is unavoidable for a non-square matrix (since a differently-shaped result must always be produced).

### Why This Works

Every element's destination in the transpose is determined entirely by its own (i, j) position, via the simple formula (j, i), with no dependency on any other element or any decision-making. Pre-allocating the exact final shape and assigning directly avoids all the incidental overhead of building the result incrementally.

| Case | What happens |
|---|---|
| matrix is square (rows == cols) | The transpose can additionally be done in-place by swapping matrix[i][j] with matrix[j][i] for every i < j, needing no extra output matrix at all |
| matrix is non-square (rows != cols) | A separate output matrix of the swapped shape is unavoidable, since the input's own storage cannot hold a differently-shaped result |

### Code walkthrough

- result is allocated with dimensions cols by rows upfront, exactly matching the transpose's known final shape.
- The nested loop iterates i then j (matching the original matrix's natural row-major order), assigning directly into the pre-allocated result.
- No intermediate lists, dynamic appends, or resizing operations are needed anywhere in this version.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (build rows via repeated appends) | O(rows * cols) amortized | O(rows * cols) | Correct, but incurs avoidable dynamic-resizing overhead while building each row |
| Optimized (pre-allocate, direct assignment) | O(rows * cols) | O(rows * cols) | No resizing overhead; every element is placed directly into its final position |

---

## 11. Key Takeaways

When both the exact output shape and every element's exact destination are known upfront, pre-allocating the result and assigning directly avoids all incidental overhead from dynamic data structure growth.

### Common mistakes

- Confusing rows and columns when allocating the result's shape, producing a result with the wrong dimensions.
- Attempting an in-place transpose on a non-square matrix, which is fundamentally impossible since the physical shape itself changes (a rows-by-cols storage block cannot become cols-by-rows without reallocation when rows != cols).
- Off-by-one or swapped-index errors when writing matrix[i][j] to result[j][i] (writing to result[i][j] instead, for example).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| matrix has exactly 1 row | The result has exactly 1 column, with the same values in the same order |
| matrix has exactly 1 column | The result has exactly 1 row, with the same values in the same order |
| matrix is square | The result has the same dimensions as the input, though the actual element positions still swap according to the transpose rule |

### Interview tips

- Mention the in-place swap trick for SQUARE matrices as a space-saving follow-up, while being clear that it fundamentally cannot apply to non-square matrices, since interviewers often probe this exact distinction.

> **If The Interviewer Says This, Think This**
> 
> "Transpose a matrix" points toward a direct index-swap mapping (result[j][i] = matrix[i][j]), pre-allocating the known cols-by-rows output shape upfront.

### Interview Follow-up Questions

- How would you transpose a SQUARE matrix in-place, using no extra space? Swap matrix[i][j] with matrix[j][i] for every pair where i < j, leaving the diagonal (i == j) untouched.
- How would this extend to a 3D array (a "cube" of values)? Transposing higher-dimensional arrays generalizes to permuting axis indices, though the specific axes being swapped would need to be defined explicitly.
- What if the matrix were extremely wide or tall (very unbalanced dimensions)? The same technique applies unchanged; time and space remain O(rows * cols) regardless of the aspect ratio.

### Pattern Connections

- A foundational matrix-manipulation building block, whose direct index-swap idea reappears (often combined with additional constraints) in problems like Rotate Image, which builds on transpose-then-reverse as one common rotation technique.

> **Complexity Summary**
> 
> Brute force: O(rows * cols) amortized time, O(rows * cols) space.  
> Optimized (pre-allocate, direct assignment): O(rows * cols) time, O(rows * cols) space.

---

## 12. Final Summary

- **Pattern:** Direct index-swap mapping over a pre-allocated result matrix
- **Core Idea:** Every element matrix[i][j] has exactly one destination, result[j][i]; pre-allocating the known final shape avoids all incidental overhead
- **Time:** O(rows * cols)
- **Space:** O(rows * cols) (O(1) extra possible in-place, but only for square matrices)
- **Most Important Observation:** The transpose's exact output shape and every element's destination are both known immediately from the input's dimensions
- **Interview Difficulty:** Easy
- **One-line memory trick:** result[j][i] = matrix[i][j]

---

# Practice in the code editor

## Problem

Given a 2D integer array matrix, return the transpose of matrix.

The transpose of a matrix is the matrix flipped over its main diagonal, switching the matrix's row and column indices. If matrix has m rows and n columns, its transpose has n rows and m columns, and the element at row i, column j of the original becomes the element at row j, column i of the transpose.

The matrix does not have to be square. For example, the transpose of a 2 x 3 matrix is a 3 x 2 matrix.

Input format: the first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n integers separated by single spaces, one row of the matrix.

Output format: print the transposed matrix as n lines, each containing m integers separated by single spaces.

## Examples

**Example 1**

```
Input:  matrix = [[1,2,3],[4,5,6],[7,8,9]]
Output: [[1,4,7],[2,5,8],[3,6,9]]
```

Row 0 of the result is column 0 of the input (1, 4, 7), row 1 is column 1 (2, 5, 8) and row 2 is column 2 (3, 6, 9).
**Example 2**

```
Input:  matrix = [[1,2,3],[4,5,6]]
Output: [[1,4],[2,5],[3,6]]
```

The 2 x 3 input becomes a 3 x 2 matrix: each column of the input becomes one row of the output.

## Constraints

- `m == matrix.length`
- `n == matrix[i].length`
- `1 <= m, n <= 1000`
- `1 <= m * n <= 10^5`
- `-10^9 <= matrix[i][j] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

The transpose's shape is always cols rows by rows columns, known immediately from the input's dimensions.

</details>

<details><summary>Hint 2</summary>

Every element matrix[i][j] has exactly one destination: result[j][i].

</details>

<details><summary>Hint 3</summary>

Pre-allocate the result matrix to its exact final shape, then assign every element directly, with no need to search for its destination.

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
    // Print the transposed matrix: cols lines, each with rows
    // space-separated integers.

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
        // Print the transposed matrix: cols lines, each with rows
        // space-separated integers.
    }
}

```

**python**

```python
def main():
    rows, cols = map(int, input().split())
    matrix = [list(map(int, input().split())) for _ in range(rows)]

    # Write your solution here.
    # Print the transposed matrix: cols lines, each with rows
    # space-separated integers.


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
// Print the transposed matrix: cols lines, each with rows
// space-separated integers.

```

## Sample test cases

**Test 1**

Input:

```
3 3
1 2 3
4 5 6
7 8 9
```

Expected output:

```
1 4 7
2 5 8
3 6 9
```
**Test 2**

Input:

```
2 3
1 2 3
4 5 6
```

Expected output:

```
1 4
2 5
3 6
```

