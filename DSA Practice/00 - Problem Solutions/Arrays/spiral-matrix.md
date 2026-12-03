# Spiral Matrix

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: arrays, matrix · Category: Arrays

> Brute force to optimized: a visited matrix simulation versus four shrinking boundaries.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/spiral-matrix  
Code editor: https://algorithmxlr8.io/solve-dsa/spiral-matrix

## 1. Problem Statement

**Problem Summary:** Given an m by n matrix, return all of its elements visited in spiral order, starting from the top left corner, moving right across the top, down the right side, left across the bottom, and up the left side, spiraling inward until every element has been visited.

![](../images/spiral-matrix/1784798742397-89454737.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return every element of an m by n matrix in spiral order, from the outside in. |
| Input | matrix, an m by n grid of integers. |
| Output | A single flat list containing every element of matrix, ordered by the spiral walk. |
| Constraints | 1 <= m, n <= 10, the matrix always has at least one row and one column. |
| Requirements | Every cell must appear exactly once in the output, in the exact order the spiral visits it. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Four shrinking boundaries (top, bottom, left, right) walked in order, replacing an explicit visited matrix simulation. |
| Difficulty | Intermediate |
| Tags | Arrays, Matrix |
| Interview Focus | Recognizing that the four edges of the unvisited region shrink in a fixed, predictable pattern, and carefully guarding the last two sides so they are not walked when they no longer exist. |

---

## 3. Understand the Problem

Given an m by n matrix, return all of its elements visited in spiral order, starting from the top left corner, moving right across the top, down the right side, left across the bottom, and up the left side, spiraling inward until every element has been visited.

> **Analogy: Peeling an Onion Ring by Ring**
> 
> Like peeling a rectangular onion one full outer ring at a time: walk all the way around the outermost layer, then move one layer inward and repeat, until nothing is left in the center.

![](../images/spiral-matrix/1784664271589-722637655.png)

*Walk the outer ring first, then spiral inward one ring at a time*

---

## 4. Understand with Examples

### Example: 3 by 3 matrix [[1, 2, 3], [4, 5, 6], [7, 8, 9]]

| Step | Result | Why |
|---|---|---|
| Across the top row | 1, 2, 3 | the spiral always begins by walking the entire top edge left to right |
| Down the right column | 6, 9 | after the top edge, the walk turns and descends the remaining right edge |
| Across the bottom row, right to left | 8, 7 | the walk turns again, crossing the bottom edge in reverse |
| Up the remaining left column | 4 | the walk turns once more, climbing whatever remains of the left edge |
| Into the center | 5 | one full ring has been walked, so the spiral moves inward and repeats |
| Full answer | [1, 2, 3, 6, 9,8, 7, 4, 5] | combining every ring in walked order gives the final result |

### Example: 3 by 4 matrix [[1, 2, 3, 4], [5, 6, 7, 8], [9, 10, 11, 12]]

| Step | Result | Why |
|---|---|---|
| Across the top row | 1, 2, 3, 4 | the spiral always begins by walking the entire top edge left to right |
| Down the right column | 8, 12 | after the top edge, the walk turns and descends the remaining right edge |
| Across the bottom row, right to left | 11, 10, 9 | the walk turns again, crossing the bottom edge in reverse |
| Up the remaining left column | 5 | the walk turns once more, climbing whatever remains of the left edge |
| Across what remains of the middle row | 6, 7 | only a single row remains, so it is walked left to right as one last top edge |
| Full answer | [1, 2, 3, 4, 8, 12, 11, 10, 9, 5, 6, 7] | combining every ring in walked order gives the final result |

### Edge case: a single row [[1, 2, 3, 4]]

With only one row, the spiral is simply that row read left to right, since there is no room to turn downward at all: **[1, 2, 3, 4]**.

---

## 5. How Should We Think?

It helps to ask what information a direct simulation is really tracking, and whether all of it is actually necessary.

> 💡 **How Should We Think?**
> 
> Observation 1: A direct simulation, walk in the current direction and turn when blocked, works, but it needs a full visited matrix just to detect when a cell has already been used, duplicating information the shrinking shape of the walk already implies.  
>   
> Observation 2: Rotate Array and Find Minimum in Rotated Sorted Array already showed that a range which shrinks predictably from both ends can replace an explicit step by step simulation entirely.  
>   
> Observation 3: Here, the unvisited region is always a rectangle, described completely by four boundaries, top, bottom, left, and right, that shrink inward by exactly one after each side is walked, with no need to check individual cells for having been visited before.  
>   
> Observation 4: The one subtlety is that after walking the top row and right column, the bottom row or left column may no longer exist, for instance on a single remaining row, so a guard check before walking each of those last two sides is required, confirmed by tracing the 3 by 3 example through to its correct spiral order.

Recognizing that the unvisited region is always a shrinking rectangle, fully described by just four boundary values, is what replaces an entire visited matrix with a handful of integers.

---

## 6. Brute Force Solution

Simulate the walk directly using a visited matrix: move in the current direction, and whenever the next cell would go out of bounds or has already been visited, turn 90 degrees clockwise instead.

### Step by step algorithm

- Keep a visited matrix the same size as the input, all initially false.
- Start at the top left cell moving right, and mark each visited cell as true while recording its value.
- Whenever the next cell in the current direction is out of bounds or already visited, rotate the direction clockwise (right becomes down, down becomes left, left becomes up, up becomes right).
- Stop once every cell has been visited.

**python**

```python
def spiral_order(matrix):
    rows, cols = len(matrix), len(matrix[0])
    visited = [[False] * cols for _ in range(rows)]
    directions = [(0, 1), (1, 0), (0, -1), (-1, 0)]           # right, down, left, up
    result = []
    r, c, d = 0, 0, 0
    for _ in range(rows * cols):
        result.append(matrix[r][c])
        visited[r][c] = True
        nr, nc = r + directions[d][0], c + directions[d][1]
        if not (0 <= nr < rows and 0 <= nc < cols) or visited[nr][nc]:
            d = (d + 1) % 4                                        # turn clockwise when blocked
            nr, nc = r + directions[d][0], c + directions[d][1]
        r, c = nr, nc
    return result


if __name__ == "__main__":
    matrix = [[1, 2, 3], [4, 5, 6], [7, 8, 9]]
    print(spiral_order(matrix))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> spiralOrder(int[][] matrix) {
        int rows = matrix.length, cols = matrix[0].length;
        boolean[][] visited = new boolean[rows][cols];
        int[][] directions = {{0, 1}, {1, 0}, {0, -1}, {-1, 0}};    // right, down, left, up
        List<Integer> result = new ArrayList<>();
        int r = 0, c = 0, d = 0;
        for (int i = 0; i < rows * cols; i++) {
            result.add(matrix[r][c]);
            visited[r][c] = true;
            int nr = r + directions[d][0], nc = c + directions[d][1];
            if (nr < 0 || nr >= rows || nc < 0 || nc >= cols || visited[nr][nc]) {
                d = (d + 1) % 4;                                          // turn clockwise when blocked
                nr = r + directions[d][0];
                nc = c + directions[d][1];
            }
            r = nr; c = nc;
        }
        return result;
    }

    public static void main(String[] args) {
        int[][] matrix = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
        Main solution = new Main();
        System.out.println(solution.spiralOrder(matrix));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> spiralOrder(vector<vector<int>>& matrix) {
    int rows = (int)matrix.size(), cols = (int)matrix[0].size();
    vector<vector<bool>> visited(rows, vector<bool>(cols, false));
    int directions[4][2] = {{0, 1}, {1, 0}, {0, -1}, {-1, 0}};   // right, down, left, up
    vector<int> result;
    int r = 0, c = 0, d = 0;
    for (int i = 0; i < rows * cols; i++) {
        result.push_back(matrix[r][c]);
        visited[r][c] = true;
        int nr = r + directions[d][0], nc = c + directions[d][1];
        if (nr < 0 || nr >= rows || nc < 0 || nc >= cols || visited[nr][nc]) {
            d = (d + 1) % 4;                                           // turn clockwise when blocked
            nr = r + directions[d][0];
            nc = c + directions[d][1];
        }
        r = nr; c = nc;
    }
    return result;
}

int main() {
    vector<vector<int>> matrix = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
    vector<int> result = spiralOrder(matrix);
    for (int val : result) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The four possible directions are stored as row and column offsets in a fixed clockwise order, so turning is just advancing to the next entry in that list.
- The visited matrix is checked before every move to decide whether the current direction is still valid or whether a turn is needed.
- The loop runs for exactly rows times cols steps, guaranteeing every cell is visited exactly once regardless of the matrix's shape.

---

## 7. Analyze the Brute Force

The direction only turns when genuinely blocked, so this correctly traces the spiral and visits every cell exactly once.

> **Time and Space Complexity**
> 
> **Time:** O(m times n), visiting every cell once.  
> **Space:** O(m times n), for the visited matrix.

**Limitation:** a full visited matrix is unnecessary bookkeeping. The four edges of the current unvisited region shrink in a predictable pattern that can be tracked directly with just four boundary variables.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: an entire visited matrix is kept alive just to answer "has this cell already been used", when the shrinking rectangle shape of the walk already answers that question implicitly.  
>   
> What tracking four boundaries fixes directly: top, bottom, left, and right describe the entire unvisited region at any moment, and walking each of the four sides in order, then shrinking the boundary just used, replaces per-cell visited checks entirely.  
>   
> What has to be guarded carefully: after the top row and right column are walked, the bottom row or left column may no longer exist as a distinct side, so each of those last two sides needs an explicit check before being walked.  
>   
> The core idea: repeatedly walk the top row, right column, bottom row (if it still exists), and left column (if it still exists), shrinking each boundary inward by one after its side is walked, until the boundaries cross.

Track four boundaries: the topmost row, bottommost row, leftmost column, and rightmost column still unvisited. Walk across the top row, down the right column, across the bottom row (if it still exists), and up the left column (if it still exists), then shrink each boundary inward by one after its side is walked, repeating until the boundaries cross.

---

## 9. Optimized Solution

Walk the four sides of the current boundary rectangle in order, shrinking the boundaries after each side.

### Dry run for the 3 by 3 example

| Side walked | Values collected | Boundaries after |
|---|---|---|
| Top row, left to right | 1, 2, 3 | top moves down to row 1 |
| Right column, top to bottom | 6, 9 | right moves in to column 1 |
| Bottom row, right to left (still valid) | 8, 7 | bottom moves up to row 1 |
| Left column, bottom to top (still valid) | 4 | left moves in to column 1 |
| Only the center cell remains | 5 | boundaries now cross, stop |

![](../images/spiral-matrix/1784664274683-790118737.png)

*Optimized: walk the four current boundaries directly, shrinking them after each side*

**python**

```python
def spiral_order(matrix):
    result = []
    top, bottom = 0, len(matrix) - 1
    left, right = 0, len(matrix[0]) - 1
    while top <= bottom and left <= right:
        for c in range(left, right + 1):
            result.append(matrix[top][c])                          # across the top row
        top += 1
        for r in range(top, bottom + 1):
            result.append(matrix[r][right])                         # down the right column
        right -= 1
        if top <= bottom:
            for c in range(right, left - 1, -1):
                result.append(matrix[bottom][c])                       # across the bottom row
            bottom -= 1
        if left <= right:
            for r in range(bottom, top - 1, -1):
                result.append(matrix[r][left])                          # up the left column
            left += 1
    return result


if __name__ == "__main__":
    matrix = [[1, 2, 3], [4, 5, 6], [7, 8, 9]]
    print(spiral_order(matrix))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> spiralOrder(int[][] matrix) {
        List<Integer> result = new ArrayList<>();
        int top = 0, bottom = matrix.length - 1;
        int left = 0, right = matrix[0].length - 1;
        while (top <= bottom && left <= right) {
            for (int c = left; c <= right; c++) result.add(matrix[top][c]);   // across the top row
            top++;
            for (int r = top; r <= bottom; r++) result.add(matrix[r][right]);  // down the right column
            right--;
            if (top <= bottom) {
                for (int c = right; c >= left; c--) result.add(matrix[bottom][c]); // across the bottom row
                bottom--;
            }
            if (left <= right) {
                for (int r = bottom; r >= top; r--) result.add(matrix[r][left]);    // up the left column
                left++;
            }
        }
        return result;
    }

    public static void main(String[] args) {
        int[][] matrix = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
        Main solution = new Main();
        System.out.println(solution.spiralOrder(matrix));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> spiralOrder(vector<vector<int>>& matrix) {
    vector<int> result;
    int top = 0, bottom = (int)matrix.size() - 1;
    int left = 0, right = (int)matrix[0].size() - 1;
    while (top <= bottom && left <= right) {
        for (int c = left; c <= right; c++) result.push_back(matrix[top][c]);   // across the top row
        top++;
        for (int r = top; r <= bottom; r++) result.push_back(matrix[r][right]);  // down the right column
        right--;
        if (top <= bottom) {
            for (int c = right; c >= left; c--) result.push_back(matrix[bottom][c]); // across the bottom row
            bottom--;
        }
        if (left <= right) {
            for (int r = bottom; r >= top; r--) result.push_back(matrix[r][left]);     // up the left column
            left++;
        }
    }
    return result;
}

int main() {
    vector<vector<int>> matrix = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
    vector<int> result = spiralOrder(matrix);
    for (int val : result) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Why This Works

This works because at every point in the walk, the unvisited cells always form a perfect rectangle described exactly by the current top, bottom, left, and right boundaries, so walking each of its four sides once and then shrinking the corresponding boundary correctly peels off exactly one ring without ever revisiting or skipping a cell.

| Case | What Happens | Result |
|---|---|---|
| Only a single row or column remains between the boundaries | The guard checks before the bottom row and left column skip a side that no longer exists | No cell is revisited or double counted, even on the innermost ring |
| The boundaries eventually cross | The while loop condition, top less than or equal to bottom and left less than or equal to right, becomes false | The walk stops exactly when every cell has been collected |

> **Time and Space Complexity**
> 
> **Time:** O(m times n), matching the output size exactly, visiting every cell once.  
> **Space:** O(1) extra, not counting the output, since only four boundary variables are kept.

---

## 10. Complexity Comparison

| Solution | Time | Space | Bookkeeping | Interview Recommendation |
|---|---|---|---|---|
| Brute force (visited matrix simulation) | O(m times n) | O(m times n) | A full visited matrix and direction vector array | Correct, but carries unnecessary extra memory. |
| Optimized (four shrinking boundaries) | O(m times n) | O(1) extra | Four integer boundaries, no visited tracking needed | The expected answer, the standard spiral traversal pattern. |

---

## 11. Key Takeaways

Since the output itself must contain every one of the m times n cells, O(m times n) time is already optimal, and the four boundary variables replace an entire visited matrix with a handful of integers, the real improvement this problem offers over the brute force.

### Common Mistakes

- Forgetting the guard checks (top less than or equal to bottom, left less than or equal to right) before walking the bottom row and left column, which can otherwise re-visit or skip cells in matrices with only one remaining row or column.
- Mixing up which boundary shrinks after which side is walked.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single row or a single column matrix | Only two of the four sides ever actually get walked. |
| A single cell matrix | Returns just that one value with no turning at all. |

### Interview Tips

Draw the shrinking rectangle of boundaries on a small grid before writing any code. It makes the four guard conditions and the order of shrinking obvious rather than something to memorize.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid the extra visited matrix"**, think: four shrinking boundaries, top, bottom, left, right, describe the unvisited region directly.  
> If the interviewer says **"what about a single row or column"**, think: guard checks before the bottom row and left column prevent revisiting or skipping cells.  
> If the interviewer says **"can you fill a matrix in spiral order instead of reading one"**, think: the exact same four shrinking boundaries, but writing increasing values into each cell instead of reading them out.

### Interview Follow-up Questions

- Why do the bottom row and left column each need an extra guard check before being walked, but the top row and right column do not?
- How would you adapt this approach to generate a spiral matrix filled with 1 through n squared instead of reading an existing one?
- How would the boundaries change if the spiral needed to move counter-clockwise instead?
- What is the exact number of rings a matrix with m rows and n columns has?
- How would you return the spiral order of only a rectangular sub-region of a larger matrix?

### Pattern Connections

- Rotate Array, whose in place reversal trick replaces a step by step simulation with a fixed, predictable sequence of operations, the same instinct applied here to boundaries instead of reversals.
- Find Minimum in Rotated Sorted Array, whose shrinking left and right range is the one dimensional ancestor of the four shrinking boundaries used here in two dimensions.
- Any matrix traversal problem describing a specific visiting order (diagonal, zigzag, boustrophedon), where identifying the shrinking or shifting boundary of the unvisited region is usually the key insight.

> **Complexity Summary**
> 
> Brute force: O(m times n) time, O(m times n) space for the visited matrix. Optimized: O(m times n) time, O(1) extra space using four shrinking boundaries.

---

## 12. Final Summary

- **Pattern:** four shrinking boundaries (top, bottom, left, right) walked in order, replacing an explicit visited matrix simulation.
- **Core Idea:** the unvisited region is always a rectangle fully described by four boundary values, so walking each of its four sides in order and shrinking the boundary just used peels off exactly one ring at a time.
- **Time:** O(m times n) for both the brute force and the optimized approach.
- **Space:** O(m times n) for the brute force's visited matrix, O(1) extra for the optimized approach's four boundaries.
- **Most Important Observation:** the shape of the unvisited region shrinks predictably, so tracking that shape directly is far cheaper than tracking every individual visited cell.
- **Interview Difficulty:** the four boundary idea is standard; correctly guarding the bottom row and left column against matrices with few remaining rows or columns is where most bugs happen.
- **One line memory trick:** walk top, right, bottom, left, shrinking each boundary after its side, and guard the last two sides.

---

# Practice in the code editor

## Problem

Given an m x n matrix, return all elements of the matrix in spiral order.

Spiral order starts at the top-left element and moves right along the top row, then down the right column, then left along the bottom row, then up the left column, and repeats the same clockwise walk on the remaining inner matrix until every element has been visited exactly once. A matrix with a single row or a single column is read straight through.

Input format: The first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n integers separated by single spaces, one row of the matrix.

Output format: Print all m * n elements in spiral order on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  matrix = [[1,2,3],[4,5,6],[7,8,9]]
Output: [1,2,3,6,9,8,7,4,5]
```

Go right along the top row (1, 2, 3), down the right column (6, 9), left along the bottom row (8, 7), up the left column (4), and finally the centre (5).
**Example 2**

```
Input:  matrix = [[1,2,3,4],[5,6,7,8],[9,10,11,12]]
Output: [1,2,3,4,8,12,11,10,9,5,6,7]
```

The outer ring gives 1, 2, 3, 4, 8, 12, 11, 10, 9, 5, and the remaining inner row gives 6, 7.
**Example 3**

```
Input:  matrix = [[1,2,3]]
Output: [1,2,3]
```

A single row is read from left to right.

## Constraints

- `m == matrix.length`
- `n == matrix[i].length`
- `1 <= m, n <= 10`
- `-100 <= matrix[i][j] <= 100`

## Hints

<details><summary>Hint 1</summary>

Track four shrinking boundaries: the topmost row, bottommost row, leftmost column, and rightmost column not yet visited.

</details>

<details><summary>Hint 2</summary>

Walk each boundary in turn (left to right across the top, top to bottom down the right, right to left across the bottom, bottom to top up the left), moving the corresponding boundary inward immediately after finishing it.

</details>

<details><summary>Hint 3</summary>

Guard the bottom-row and left-column walks with a boundary check (top <= bottom, left <= right) before doing them, since a single remaining row or column in the middle should not be walked twice.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m, n;
    cin >> m >> n;
    vector<vector<long long>> matrix(m, vector<long long>(n));
    for (int i = 0; i < m; i++)
        for (int j = 0; j < n; j++)
            cin >> matrix[i][j];

    // Write your solution here.
    // Print every element of matrix in spiral order, space-separated on one line.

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
        long[][] matrix = new long[m][n];
        for (int i = 0; i < m; i++)
            for (int j = 0; j < n; j++)
                matrix[i][j] = sc.nextLong();

        // Write your solution here.
        // Print every element of matrix in spiral order, space-separated on one line.
    }
}

```

**python**

```python
def main():
    m, n = map(int, input().split())
    matrix = [list(map(int, input().split())) for _ in range(m)]

    # Write your solution here.
    # Print every element of matrix in spiral order, space-separated on one line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [m, n] = data[0].split(/\s+/).map(Number);
const matrix = [];
for (let i = 0; i < m; i++) {
  matrix.push(data[i + 1].split(/\s+/).map(Number));
}

// Write your solution here.
// Print every element of matrix in spiral order, space-separated on one line.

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
1 2 3 6 9 8 7 4 5
```
**Test 2**

Input:

```
3 4
1 2 3 4
5 6 7 8
9 10 11 12
```

Expected output:

```
1 2 3 4 8 12 11 10 9 5 6 7
```

