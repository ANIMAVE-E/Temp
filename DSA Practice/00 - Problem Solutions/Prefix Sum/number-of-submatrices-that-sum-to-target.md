# Number of Submatrices That Sum to Target

Difficulty: **Advanced** · Level 3 · 12 min read · Tags: matrix, prefix-sum, hash-table · Category: Prefix Sum

> Brute force to optimized: enumerating every rectangle via 2D prefix sums versus fixing row pairs, collapsing to 1D, and applying the Subarray Sum Equals K hashmap technique.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-submatrices-that-sum-to-target  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-submatrices-that-sum-to-target

## 1. Problem Statement

**Problem Summary:** Given a rows by cols matrix and an integer target, return the number of non-empty submatrices (rectangles) whose sum is exactly equal to target.

![](../images/number-of-submatrices-that-sum-to-target/1785400955750-427303765.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | matrix, target |
| Output | The count of rectangles whose sum exactly equals target |
| Goal | Count without enumerating every rectangle's sum independently from scratch |
| Constraints | rows, cols <= 100; matrix[i][j] and target fit in a signed 32-bit range |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A rectangle sum, once row boundaries are fixed, collapses to a 1D range sum | 2D-to-1D reduction, fixing a pair of row boundaries and collapsing columns |
| Counting subarrays with an EXACT target sum on a 1D array | The Subarray Sum Equals K prefix-sum-plus-hashmap technique |

---

## 3. Understand the Problem

Given matrix and target, count every rectangular block of cells whose sum equals target exactly, over every possible position and size.

> **Analogy: Counting Every Rectangular Region That Exactly Hits a Budget**
> 
> Picture a grid of values, and needing to count every possible rectangular region whose total exactly matches a specific target number, not just gets close to it.

![](../images/number-of-submatrices-that-sum-to-target/1785400957468-199262727.png)

*Fixing row boundaries collapses the 2D search into a familiar 1D one*

---

## 4. Understand with Examples

### Example: matrix = [[0,1,0], [1,1,1], [0,1,0]], target = 0

There are 4 submatrices summing to exactly 0, including single 0-valued cells and larger balanced regions.

### Example: matrix = [[1,-1], [-1,1]], target = 0

There are 5 submatrices summing to exactly 0.

---

## 5. How Should We Think?

Before checking every rectangle's sum independently, notice that fixing a pair of row boundaries collapses the entire problem down to a 1D subarray-sum-counting problem, one already solved efficiently elsewhere.

> 💡 **Building the Intuition**
> 
> Observation 1: For any fixed pair of top and bottom row boundaries, summing each column across just those rows produces a single 1D array, one value per column.  
>   
> Observation 2: Counting rectangles within that fixed row range that sum to target is now exactly "count subarrays of this 1D array summing to target," the Subarray Sum Equals K problem.  
>   
> Observation 3: That 1D problem is solved with a running prefix sum and a hashmap of how many times each prefix sum value has occurred, in linear time.  
>   
> Observation 4: Repeating this for every pair of row boundaries, and summing the counts, covers every possible rectangle exactly once.

This leads to fixing every pair of row boundaries, collapsing to a 1D column-sum array, and applying the prefix-sum-plus-hashmap technique to count exact-target subarrays within it.

---

## 6. Brute Force Solution

Build a 2D prefix sum grid so any rectangle's sum is a handful of lookups, then check every possible rectangle directly against target.

### Step by step algorithm

- Build a 2D prefix sum grid, where prefix[i][j] holds the sum of the rectangle from the top-left corner to (i minus 1, j minus 1).
- For every pair of a top-left corner and a bottom-right corner, compute that rectangle's sum using 4 lookups.
- If the sum equals target, increment the count.

![](../images/number-of-submatrices-that-sum-to-target/1785400958964-996558384.png)

*Brute force flow: every rectangle, checked directly against target*

**python**

```python
def num_submatrix_sum_target(matrix, target):
    rows, cols = len(matrix), len(matrix[0])
    prefix = [[0] * (cols + 1) for _ in range(rows + 1)]
    for i in range(rows):
        for j in range(cols):
            prefix[i + 1][j + 1] = (prefix[i][j + 1] + prefix[i + 1][j]
                                     - prefix[i][j] + matrix[i][j])

    count = 0
    for top in range(rows):
        for left in range(cols):
            for bottom in range(top, rows):
                for right in range(left, cols):
                    total = (prefix[bottom + 1][right + 1] - prefix[top][right + 1]
                             - prefix[bottom + 1][left] + prefix[top][left])
                    if total == target:
                        count += 1
    return count
```

**java**

```java
public class Main {
    static int numSubmatrixSumTarget(int[][] matrix, int target) {
        int rows = matrix.length, cols = matrix[0].length;
        int[][] prefix = new int[rows + 1][cols + 1];
        for (int i = 0; i < rows; i++)
            for (int j = 0; j < cols; j++)
                prefix[i + 1][j + 1] = prefix[i][j + 1] + prefix[i + 1][j] - prefix[i][j] + matrix[i][j];

        int count = 0;
        for (int top = 0; top < rows; top++)
            for (int left = 0; left < cols; left++)
                for (int bottom = top; bottom < rows; bottom++)
                    for (int right = left; right < cols; right++) {
                        int total = prefix[bottom + 1][right + 1] - prefix[top][right + 1]
                                  - prefix[bottom + 1][left] + prefix[top][left];
                        if (total == target) count++;
                    }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numSubmatrixSumTarget(vector<vector<int>>& matrix, int target) {
    int rows = matrix.size(), cols = matrix[0].size();
    vector<vector<long long>> prefix(rows + 1, vector<long long>(cols + 1, 0));
    for (int i = 0; i < rows; i++)
        for (int j = 0; j < cols; j++)
            prefix[i + 1][j + 1] = prefix[i][j + 1] + prefix[i + 1][j] - prefix[i][j] + matrix[i][j];

    int count = 0;
    for (int top = 0; top < rows; top++)
        for (int left = 0; left < cols; left++)
            for (int bottom = top; bottom < rows; bottom++)
                for (int right = left; right < cols; right++) {
                    long long total = prefix[bottom + 1][right + 1] - prefix[top][right + 1]
                                     - prefix[bottom + 1][left] + prefix[top][left];
                    if (total == target) count++;
                }
    return count;
}
```

### Why the code is written this way

- The 2D prefix grid makes every rectangle sum a constant-time lookup, but all roughly (rows times cols) squared rectangles are still enumerated explicitly.
- Each of the 4 corner boundaries is looped independently, covering every possible rectangle exactly once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(rows squared times cols squared), every rectangle is enumerated explicitly.  
> **Space:** O(rows times cols) for the 2D prefix grid.

**Limitation:** once a pair of row boundaries is fixed, the remaining search is really a 1D "count subarrays summing to target" problem, which has its own efficient O(n) solution, but the brute force still checks every column pair explicitly instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every column pair per row pair is wasteful: for a fixed row range, the column search is exactly Subarray Sum Equals K on the collapsed 1D column-sum array, and that problem has a linear-time solution using prefix sums and a hashmap.  
>   
> What replaces the inner double loop over columns: collapse each row range into one sum per column, producing a single 1D array, then count its subarrays summing to target using a running prefix sum and a hashmap of how many times each prefix sum has occurred.  
>   
> The core idea: fix every pair of row boundaries, collapse to a 1D column-sum array, and apply the Subarray Sum Equals K technique to count exact-target subarrays in it, summing the counts across every row pair.

For each pair of top and bottom row boundaries, build a 1D array of column sums restricted to that row range. Walk that array with a running prefix sum and a hashmap counting how many times each prefix sum value has occurred; at each column, add the hashmap's entry for (current prefix minus target) to the total count.

---

## 9. Optimized Solution

![](../images/number-of-submatrices-that-sum-to-target/1785400960427-734676890.png)

*Optimized flow: fix rows, collapse to 1D, count exact-target subarrays with a hashmap*

**python**

```python
def num_submatrix_sum_target(matrix, target):
    rows, cols = len(matrix), len(matrix[0])
    count = 0
    for top in range(rows):
        col_sum = [0] * cols
        for bottom in range(top, rows):
            for c in range(cols):
                col_sum[c] += matrix[bottom][c]        # collapse this row range into one sum per column

            prefix_count = {0: 1}
            s = 0
            for v in col_sum:
                s += v
                count += prefix_count.get(s - target, 0)   # Subarray Sum Equals K, applied here
                prefix_count[s] = prefix_count.get(s, 0) + 1
    return count
```

**java**

```java
import java.util.*;

public class Main {
    static int numSubmatrixSumTarget(int[][] matrix, int target) {
        int rows = matrix.length, cols = matrix[0].length;
        int count = 0;
        for (int top = 0; top < rows; top++) {
            int[] colSum = new int[cols];
            for (int bottom = top; bottom < rows; bottom++) {
                for (int c = 0; c < cols; c++) colSum[c] += matrix[bottom][c];  // collapse into one sum per column

                Map<Integer, Integer> prefixCount = new HashMap<>();
                prefixCount.put(0, 1);
                int s = 0;
                for (int v : colSum) {
                    s += v;
                    count += prefixCount.getOrDefault(s - target, 0);   // Subarray Sum Equals K, applied here
                    prefixCount.merge(s, 1, Integer::sum);
                }
            }
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numSubmatrixSumTarget(vector<vector<int>>& matrix, int target) {
    int rows = matrix.size(), cols = matrix[0].size();
    int count = 0;
    for (int top = 0; top < rows; top++) {
        vector<int> colSum(cols, 0);
        for (int bottom = top; bottom < rows; bottom++) {
            for (int c = 0; c < cols; c++) colSum[c] += matrix[bottom][c];   // collapse into one sum per column

            unordered_map<int,int> prefixCount;
            prefixCount[0] = 1;
            int s = 0;
            for (int v : colSum) {
                s += v;
                auto it = prefixCount.find(s - target);
                if (it != prefixCount.end()) count += it->second;     // Subarray Sum Equals K, applied here
                prefixCount[s]++;
            }
        }
    }
    return count;
}
```

### Why This Works

Fixing a row range and collapsing it to one sum per column reduces the problem exactly to counting 1D subarrays summing to target, which the prefix-sum-plus-hashmap technique solves in one pass. Repeating this for every one of the (rows choose 2)-ish row boundary pairs, and summing the counts, covers every rectangle in the matrix exactly once.

> **Time and Space Complexity**
> 
> **Time:** O(rows squared times cols), one row-collapsing and hashmap pass per pair of row boundaries.  
> **Space:** O(cols) for the column-sum array and the hashmap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every rectangle via 2D prefix sums) | O(rows squared times cols squared) | O(rows times cols) | Correct, but explores far more rectangles than necessary. |
| Optimized (fix rows, collapse to 1D, hashmap) | O(rows squared times cols) | O(cols) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

This problem combines two techniques already used elsewhere on this sheet: fixing one pair of boundaries to collapse a 2D search into 1D, and the Subarray Sum Equals K prefix-sum-plus-hashmap technique to count exact-target subarrays efficiently in that reduced 1D array.

### Common Mistakes

- Iterating over every rectangle directly instead of collapsing a fixed row range into a 1D column-sum array first.
- Forgetting to seed the hashmap with prefix sum 0 occurring once, which represents an empty prefix.
- Resetting the column-sum array for every row pair instead of accumulating it as the bottom boundary grows.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| target = 0 with many zero-valued cells | Every individual zero cell counts as its own qualifying submatrix. |
| A single row or single column matrix | Reduces directly to the 1D Subarray Sum Equals K problem. |

### Interview Tips

Explicitly naming the reduction, fix row boundaries, collapse to 1D, apply Subarray Sum Equals K, shows the full chain of reasoning rather than jumping straight to a memorized formula.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every rectangle"**, think: fix a row range, collapse to 1D, and reuse Subarray Sum Equals K.

### Interview Follow-up Questions

- How does this differ from Max Sum of Rectangle No Larger Than K, and why does that problem need a sorted structure instead of a hashmap?
- How would you adapt this to count submatrices whose sum falls within a range instead of exactly matching one value?

### Pattern Connections

- Subarray Sum Equals K, the direct 1D pattern this problem is built on.
- Max Sum of Rectangle No Larger Than K, the same 2D-to-1D reduction, but with a capped-maximum instead of an exact-match target.

> **Complexity Summary**
> 
> The brute force runs in O(rows squared times cols squared) time and O(rows times cols) space. The optimized approach runs in O(rows squared times cols) time and O(cols) space.

---

## 12. Final Summary

- **Pattern:** a 2D-to-1D reduction (fix row boundaries) combined with the Subarray Sum Equals K prefix-sum-plus-hashmap technique.
- **Core Idea:** fix every pair of row boundaries, collapse each row range into one sum per column, then count 1D subarrays summing to target using a hashmap.
- **Time:** O(rows squared times cols squared) for the brute force, O(rows squared times cols) for the optimized approach.
- **Space:** O(rows times cols) for the brute force, O(cols) for the optimized approach.
- **Most Important Observation:** fixing row boundaries turns a 2D rectangle-counting search into a familiar 1D exact-sum counting problem.
- **Interview Difficulty:** the 2D prefix sum brute force is straightforward; recognizing the Subarray Sum Equals K reduction is the higher-value insight.
- **One line memory trick:** fix the rows, collapse to one column-sum array, then count with Subarray Sum Equals K.

---

# Practice in the code editor

## Problem

Given a matrix and a target, return the number of non-empty submatrices that sum to target.

A submatrix x1, y1, x2, y2 is the set of all cells matrix[x][y] with x1 <= x <= x2 and y1 <= y <= y2. In other words, a submatrix is any rectangle of cells inside the matrix with sides parallel to the matrix edges, from a single cell up to the whole matrix. Its sum is the sum of the values of all the cells it contains.

Two submatrices (x1, y1, x2, y2) and (x1', y1', x2', y2') are different if they have some coordinate that is different: for example, if x1 != x1'. So rectangles with the same shape and the same sum but at different positions are counted separately. Cell values and target may be negative or zero.

Input format: The first line contains three integers rows, cols and target. Each of the next rows lines contains cols space-separated integers, one row of the matrix.

Output format: Print a single integer, the number of submatrices whose sum equals target.

## Examples

**Example 1**

```
Input:  matrix = [[0,1,0],[1,1,1],[0,1,0]], target = 0
Output: 4
```

The four 1x1 submatrices that only contain 0 sum to 0. Every larger rectangle contains at least one 1, so its sum is positive.
**Example 2**

```
Input:  matrix = [[1,-1],[-1,1]], target = 0
Output: 5
```

The two 1x2 submatrices (each row: 1 + -1 = 0), plus the two 2x1 submatrices (each column), plus the 2x2 submatrix (1 - 1 - 1 + 1 = 0).
**Example 3**

```
Input:  matrix = [[1]], target = 1
Output: 1
```

The only submatrix is the single cell, and its sum 1 equals target.

## Constraints

- `1 <= matrix.length <= 100`
- `1 <= matrix[0].length <= 100`
- `-1000 <= matrix[i][j] <= 1000`
- `-10^8 <= target <= 10^8`

## Hints

<details><summary>Hint 1</summary>

Fix a pair of top and bottom row boundaries, and collapse each column into a single sum across that row range.

</details>

<details><summary>Hint 2</summary>

On that 1D array of column sums, count subarrays summing to target using a running prefix sum and a hashmap.

</details>

<details><summary>Hint 3</summary>

Sum the counts across every pair of row boundaries.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int rows, cols, target;
    cin >> rows >> cols >> target;
    vector<vector<int>> matrix(rows, vector<int>(cols));
    for (int i = 0; i < rows; i++)
        for (int j = 0; j < cols; j++)
            cin >> matrix[i][j];

    // Write your solution here.
    // Print the number of submatrices summing to exactly target.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int rows = sc.nextInt(), cols = sc.nextInt(), target = sc.nextInt();
        int[][] matrix = new int[rows][cols];
        for (int i = 0; i < rows; i++)
            for (int j = 0; j < cols; j++)
                matrix[i][j] = sc.nextInt();

        // Write your solution here.
        // Print the number of submatrices summing to exactly target.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    rows, cols, target = int(data[idx]), int(data[idx+1]), int(data[idx+2]); idx += 3
    matrix = []
    for _ in range(rows):
        matrix.append([int(x) for x in data[idx:idx+cols]]); idx += cols

    # Write your solution here.
    # Print the number of submatrices summing to exactly target.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/).map(Number);
let idx = 0;
const rows = data[idx++], cols = data[idx++], target = data[idx++];
const matrix = [];
for (let i = 0; i < rows; i++) {
  matrix.push(data.slice(idx, idx + cols));
  idx += cols;
}

// Write your solution here.
// Print the number of submatrices summing to exactly target.

```

## Sample test cases

**Test 1**

Input:

```
3 3 0
0 1 0
1 1 1
0 1 0
```

Expected output:

```
4
```
**Test 2**

Input:

```
2 2 0
1 -1
-1 1
```

Expected output:

```
5
```

