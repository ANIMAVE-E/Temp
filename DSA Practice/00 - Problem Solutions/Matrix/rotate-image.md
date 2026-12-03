# Rotate Image

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: matrix · Category: Matrix

> Brute force to optimized: computing directly into a separate matrix versus decomposing the rotation into an in-place transpose followed by row-reversal.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/rotate-image  
Code editor: https://algorithmxlr8.io/solve-dsa/rotate-image

## 1. Problem Statement

Given an n x n 2D **matrix** representing an image, rotate the image by 90 degrees clockwise, IN PLACE (you must modify the input matrix directly, without allocating another full-size matrix).

![](../images/rotate-image/1785015068776-251313902.png)

*Transpose the matrix, then reverse each row, achieving the rotation in place*

| Aspect | Detail |
|---|---|
| Input | An n x n integer matrix matrix |
| Output | The same matrix, modified in place, rotated 90 degrees clockwise |
| Goal | Rotate without allocating a second full-size matrix for the result |
| Constraints | n == matrix.length == matrix[i].length; 1 <= n <= 20; -1000 <= matrix[i][j] <= 1000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A 90-degree rotation must be done IN PLACE (no extra full matrix) | Decompose the rotation into simpler, in-place-friendly transformations |
| Rotating 90 degrees clockwise moves matrix[i][j] to position [j][n-1-i] | This exact transformation can be achieved by combining two already-familiar, simpler operations: transpose, then row-reversal |
| Both a transpose (swap across the diagonal) and a row-reversal (two-pointer swap) can be done in place | Chaining two in-place operations together achieves an in-place rotation overall |

---

## 3. Understand the Problem

Given a square matrix, rotate it 90 degrees clockwise, modifying it directly without allocating a second full-size matrix to hold the result.

> **Analogy: Rotating a Photograph by Flipping It Twice**
> 
> Like rotating a printed photograph 90 degrees clockwise using only two simpler physical motions: first, flip it over its top-left-to-bottom-right diagonal (as if folding along that line), then flip each row of the result left-to-right. Doing both motions in sequence, directly on the same physical photograph, achieves the full rotation without ever needing a second sheet of paper.

![](../images/rotate-image/1785015073444-206635462.png)

*A 90-degree clockwise rotation decomposes into transpose followed by row-reversal, both achievable in place*

---

## 4. Understand with Examples

### Example: matrix = [[1,2,3],[4,5,6],[7,8,9]]

| Step | Result | Why |
|---|---|---|
| Transpose: swap across the main diagonal, giving [[1,4,7],[2,5,8],[3,6,9]] | After transpose: [[1,4,7],[2,5,8],[3,6,9]] | Every matrix[i][j] and matrix[j][i] have been swapped |
| Reverse each row: [[7,4,1],[8,5,2],[9,6,3]] | After row-reversal: [[7,4,1],[8,5,2],[9,6,3]] | Reversing every row completes the 90-degree clockwise rotation |
| Answer | [[7,4,1],[8,5,2],[9,6,3]] | This matches rotating the original matrix 90 degrees clockwise |

### Edge case: matrix has size 1x1

A single-element matrix is already its own rotation in every direction, so no transformation is actually needed, though the transpose-then-reverse steps trivially leave it unchanged anyway.

---

## 5. How Should We Think?

Before trying to directly compute each element's final rotated position and juggle in-place swaps for an unfamiliar transformation, notice that the rotation can be broken down into two much simpler, already-familiar operations.

> 💡 **Building the Intuition**
> 
> Observation 1: Rotating 90 degrees clockwise moves the element at matrix[i][j] to position [j][n-1-i] in the final result.  
>   
> Observation 2: This exact transformation can be achieved in two simpler steps: first TRANSPOSE the matrix (swap matrix[i][j] with matrix[j][i] for every i  (j,i) via transpose -> (j, n-1-i) via row reversal, which is exactly the target rotated position.  
>   
> Observation 4: Both the transpose and the row-reversal can each be performed in place, using simple swaps, so their combination achieves the full 90-degree rotation without ever needing a second full-size matrix.  
>   
> Recognizing that a seemingly novel transformation (90-degree rotation) decomposes into two already-familiar, simpler in-place operations (transpose, then reverse) avoids needing to derive new in-place swap logic from scratch.

This is a decomposition technique: breaking an unfamiliar in-place transformation into a sequence of simpler, already-known in-place operations (here, Transpose Matrix followed by a row reversal).

---

## 6. Brute Force Solution

Directly compute each element's final rotated position and place it into a separate result matrix, then copy the result back.

### Step by step algorithm

- For every cell (i, j) in the original matrix, compute its final rotated position, (j, n-1-i), and place the value there in a separate result matrix.
- Copy the fully computed result back into the original matrix, satisfying the in-place requirement only at this final step.

**python**

```python
def rotate(matrix):
    n = len(matrix)
    result = [[0] * n for _ in range(n)]
    for i in range(n):
        for j in range(n):
            result[j][n - 1 - i] = matrix[i][j]                            # place each element directly into its final rotated position
    for i in range(n):
        matrix[i] = result[i]                                               # copy the rotated result back, since the problem requires in-place modification
    return matrix


if __name__ == "__main__":
    matrix = [[1, 2, 3], [4, 5, 6], [7, 8, 9]]
    print(rotate(matrix))
```

**java**

```java
import java.util.*;

public class Main {
    void rotate(int[][] matrix) {
        int n = matrix.length;
        int[][] result = new int[n][n];
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                result[j][n - 1 - i] = matrix[i][j];                              // place each element directly into its final rotated position
            }
        }
        for (int i = 0; i < n; i++) {
            matrix[i] = result[i];                                                // copy the rotated result back, since the problem requires in-place modification
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] matrix = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
        solution.rotate(matrix);
        for (int[] row : matrix) System.out.println(Arrays.toString(row));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void rotate(vector<vector<int>>& matrix) {
    int n = (int)matrix.size();
    vector<vector<int>> result(n, vector<int>(n));
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            result[j][n - 1 - i] = matrix[i][j];                                // place each element directly into its final rotated position
        }
    }
    matrix = result;                                                             // copy the rotated result back, since the problem requires in-place modification
}

int main() {
    vector<vector<int>> matrix = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
    rotate(matrix);
    for (auto& row : matrix) {
        for (int x : row) cout << x << " ";
        cout << endl;
    }
    return 0;
}
```

### Why the code is written this way

- The rotated position formula (j, n-1-i) is applied directly to every cell, computed once per cell with no decomposition needed.
- A full separate result matrix is used to avoid overwriting values that are still needed for later placements.
- The final copy-back step is what nominally satisfies "in place", though the algorithm still uses O(n squared) auxiliary space internally.

---

## 7. Analyze the Brute Force

Every element is placed directly into its correctly computed rotated position, so the result is always accurate.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), visiting every cell exactly once.  
> **Space:** O(n squared) for the separate result matrix, which defeats the spirit of an in-place solution even though the final matrix ends up correct.

**Limitation:** using a full separate result matrix, even if copied back at the end, uses O(n squared) extra space, when the rotation can instead be decomposed into two operations that are each genuinely in-place.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force uses a full separate matrix internally. Instead, decompose the rotation into two truly in-place steps: first transpose the matrix by swapping matrix[i][j] with matrix[j][i] for every i < j (touching only the upper triangle, to avoid swapping each pair twice), then reverse every row using a simple two-pointer swap. Both operations modify the matrix directly, using no auxiliary storage beyond a few temporary variables.

First, transpose the matrix in place: for every i from 0 to n-1 and every j from i+1 to n-1, swap matrix[i][j] with matrix[j][i]. Then, reverse every row in place, using a two-pointer swap from both ends moving inward.

---

## 9. Optimized Solution

Transpose the matrix in place, then reverse every row in place, achieving the full rotation with no extra full-size storage.

### Dry run for matrix = [[1,2,3],[4,5,6],[7,8,9]]

| Step | Action | Matrix state |
|---|---|---|
| 1 | Transpose: swap (0,1)(1,0), (0,2)(2,0), (1,2)(2,1) | [[1,4,7],[2,5,8],[3,6,9]] |
| 2 | Reverse row 0: [1,4,7] -> [7,4,1] | [[7,4,1],[2,5,8],[3,6,9]] |
| 3 | Reverse row 1: [2,5,8] -> [8,5,2] | [[7,4,1],[8,5,2],[3,6,9]] |
| 4 | Reverse row 2: [3,6,9] -> [9,6,3] | [[7,4,1],[8,5,2],[9,6,3]] |

> **Final result**
> 
> The matrix [[7,4,1],[8,5,2],[9,6,3]] matches the expected 90-degree clockwise rotation.

**python**

```python
def rotate(matrix):
    n = len(matrix)
    for i in range(n):
        for j in range(i + 1, n):
            matrix[i][j], matrix[j][i] = matrix[j][i], matrix[i][j]        # transpose: swap across the main diagonal, in place
    for row in matrix:
        row.reverse()                                                      # reverse each row, completing the 90-degree clockwise rotation
    return matrix


if __name__ == "__main__":
    matrix = [[1, 2, 3], [4, 5, 6], [7, 8, 9]]
    print(rotate(matrix))
```

**java**

```java
import java.util.*;

public class Main {
    void rotate(int[][] matrix) {
        int n = matrix.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                int temp = matrix[i][j];
                matrix[i][j] = matrix[j][i];                                      // transpose: swap across the main diagonal, in place
                matrix[j][i] = temp;
            }
        }
        for (int[] row : matrix) {
            int left = 0, right = n - 1;
            while (left < right) {
                int temp = row[left];
                row[left] = row[right];                                            // reverse each row, completing the 90-degree clockwise rotation
                row[right] = temp;
                left++;
                right--;
            }
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] matrix = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
        solution.rotate(matrix);
        for (int[] row : matrix) System.out.println(Arrays.toString(row));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void rotate(vector<vector<int>>& matrix) {
    int n = (int)matrix.size();
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            swap(matrix[i][j], matrix[j][i]);                                    // transpose: swap across the main diagonal, in place
        }
    }
    for (auto& row : matrix) {
        reverse(row.begin(), row.end());                                          // reverse each row, completing the 90-degree clockwise rotation
    }
}

int main() {
    vector<vector<int>> matrix = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
    rotate(matrix);
    for (auto& row : matrix) {
        for (int x : row) cout << x << " ";
        cout << endl;
    }
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n squared), visiting each cell a constant number of times across both the transpose and reversal steps.  
> **Space:** O(1) extra, since both operations swap values directly within the existing matrix.

### Why This Works

Transposing moves the element originally at (i, j) to position (j, i). Reversing each row afterward moves whatever sits at (row, col) to (row, n-1-col); applied to the transposed element now at (j, i), this moves it to (j, n-1-i), which is exactly the target position for a 90-degree clockwise rotation. Chaining these two independently-correct, independently-in-place operations therefore correctly achieves the full in-place rotation.

| Case | What happens |
|---|---|
| Transpose step (i < j) | Swap matrix[i][j] and matrix[j][i], touching each off-diagonal pair exactly once |
| Row-reversal step | Each row is reversed independently using a standard two-pointer swap |

### Code walkthrough

- The transpose loop only considers j > i, ensuring each pair of symmetric positions is swapped exactly once (not swapped back by a later iteration).
- The diagonal (i == j) is never touched during transpose, since a cell always stays in place relative to itself.
- Row reversal is applied to every row independently after the transpose is fully complete, ensuring no partial state interference between the two steps.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (compute directly into a separate matrix) | O(n squared) | O(n squared) | Correct, but defeats the purpose of an in-place solution by using a full auxiliary matrix |
| Optimized (transpose, then reverse rows, both in place) | O(n squared) | O(1) extra | Decomposes the rotation into two genuinely in-place, already-familiar operations |

---

## 11. Key Takeaways

Decomposing an unfamiliar in-place transformation into a sequence of simpler, already-known in-place operations (here, transpose then row-reversal) is a broadly reusable strategy whenever a direct in-place approach isn't immediately obvious.

### Common mistakes

- Swapping the full matrix during transpose (including j < i), which would swap every pair back to its original position, undoing the transpose entirely.
- Reversing rows BEFORE transposing instead of after, which produces a counter-clockwise rotation instead of clockwise (or requires transposing along the opposite diagonal to compensate).
- Allocating a full separate matrix "just to be safe", missing the actual in-place requirement the problem explicitly asks for.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| matrix has size 1x1 | No visible change occurs, since transposing and reversing a single-cell matrix both leave it identical |
| matrix has size 2x2 | Only a single diagonal swap and two very short row reversals are needed |
| All elements in matrix are identical | The matrix appears visually unchanged, though the algorithm still performs every swap correctly underneath |

### Interview tips

- State the transpose-then-reverse decomposition explicitly and verify it algebraically ((i,j) -> (j,i) -> (j, n-1-i)) before coding, since deriving and confirming this exact position mapping is what an interviewer is specifically checking for.

> **If The Interviewer Says This, Think This**
> 
> "Rotate a matrix 90 degrees IN PLACE" points toward decomposing the rotation into transpose (swap across the diagonal) followed by reversing every row, both individually in-place operations.

### Interview Follow-up Questions

- How would you rotate 90 degrees COUNTER-clockwise instead? Either transpose then reverse every COLUMN (instead of every row), or reverse every row first and then transpose, achieving the mirrored decomposition.
- How would you rotate 180 degrees? Reverse every row AND reverse the overall row order (or equivalently, apply the 90-degree rotation twice), achieving a full half-turn.
- What if the matrix were very large and stored on disk (not fully in memory)? The transpose step would need careful block-wise or tiled processing to minimize disk I/O, since naive element-by-element transposition could be prohibitively slow for out-of-memory data.

### Pattern Connections

- Directly builds on Transpose Matrix (an earlier problem in this same category), decomposing this more complex in-place rotation into that already-solved sub-problem plus a simple row-reversal step.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(n squared) space.  
> Optimized (transpose + reverse rows, in place): O(n squared) time, O(1) extra space.

---

## 12. Final Summary

- **Pattern:** Decomposing an in-place transformation into simpler, already-known in-place operations (transpose, then row-reversal)
- **Core Idea:** A 90-degree clockwise rotation is exactly equivalent to transposing the matrix, then reversing every row
- **Time:** O(n squared)
- **Space:** O(1) extra
- **Most Important Observation:** An unfamiliar in-place transformation can often be decomposed into a sequence of simpler, already-solved in-place operations
- **Interview Difficulty:** Medium
- **One-line memory trick:** Rotate 90 degrees clockwise = transpose, then reverse every row

---

# Practice in the code editor

## Problem

You are given an n x n 2D matrix representing an image, rotate the image by 90 degrees (clockwise).

You have to rotate the image in-place, which means you have to modify the input 2D matrix directly. DO NOT allocate another 2D matrix and do the rotation.

After a clockwise rotation, the first row becomes the last column, the second row becomes the second to last column, and so on. In index terms, the value at row i, column j moves to row j, column n - 1 - i. A common in-place method is to transpose the matrix (swap matrix[i][j] with matrix[j][i]) and then reverse every row. A 1 x 1 matrix stays the same.

Input format: the first line contains an integer n. Each of the next n lines contains n integers separated by spaces, one row of the matrix per line.

Output format: print the rotated matrix as n lines, each with n integers separated by single spaces.

## Examples

**Example 1**

```
Input:  matrix = [[1,2,3],[4,5,6],[7,8,9]]
Output: [[7,4,1],[8,5,2],[9,6,3]]
```

The first row 1 2 3 becomes the last column read top to bottom, the second row 4 5 6 becomes the middle column, and the last row 7 8 9 becomes the first column.
**Example 2**

```
Input:  matrix = [[5,1,9,11],[2,4,8,10],[13,3,6,7],[15,14,12,16]]
Output: [[15,13,2,5],[14,3,4,1],[12,6,8,9],[16,7,10,11]]
```

Each row of the output is a column of the input read from bottom to top. The first column 5, 2, 13, 15 read upward gives the first row 15 13 2 5, the second column 1, 4, 3, 14 read upward gives 14 3 4 1, and so on.

## Constraints

- `n == matrix.length == matrix[i].length`
- `1 <= n <= 20`
- `-1000 <= matrix[i][j] <= 1000`

## Hints

<details><summary>Hint 1</summary>

A 90-degree clockwise rotation moves matrix[i][j] to position [j][n-1-i].

</details>

<details><summary>Hint 2</summary>

This decomposes into two simpler steps: transpose the matrix (swap matrix[i][j] with matrix[j][i] for i < j), then reverse every row.

</details>

<details><summary>Hint 3</summary>

Both steps can be done in place using simple swaps, with no auxiliary full-size matrix needed.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<vector<int>> matrix(n, vector<int>(n));
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++)
            cin >> matrix[i][j];

    // Write your solution here.
    // Print the matrix rotated 90 degrees clockwise: n lines, each with
    // n space-separated integers.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[][] matrix = new int[n][n];
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                matrix[i][j] = sc.nextInt();

        // Write your solution here.
        // Print the matrix rotated 90 degrees clockwise: n lines, each with
        // n space-separated integers.
    }
}

```

**python**

```python
def main():
    n = int(input())
    matrix = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the matrix rotated 90 degrees clockwise: n lines, each with
    # n space-separated integers.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const matrix = [];
for (let i = 0; i < n; i++) matrix.push(data[i + 1].split(' ').map(Number));

// Write your solution here.
// Print the matrix rotated 90 degrees clockwise: n lines, each with
// n space-separated integers.

```

## Sample test cases

**Test 1**

Input:

```
3
1 2 3
4 5 6
7 8 9
```

Expected output:

```
7 4 1
8 5 2
9 6 3
```
**Test 2**

Input:

```
4
5 1 9 11
2 4 8 10
13 3 6 7
15 14 12 16
```

Expected output:

```
15 13 2 5
14 3 4 1
12 6 8 9
16 7 10 11
```

