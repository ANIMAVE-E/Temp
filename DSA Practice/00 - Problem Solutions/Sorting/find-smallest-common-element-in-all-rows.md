# Find Smallest Common Element in All Rows

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: Sorting, Hash Table, Matrix · Category: Sorting

> Find the smallest value common to every row of a matrix with strictly increasing rows, using a single-pass frequency count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-smallest-common-element-in-all-rows  
Code editor: https://algorithmxlr8.io/solve-dsa/find-smallest-common-element-in-all-rows

## 1. Problem Statement

Given an m x n matrix mat where every row is sorted in strictly increasing order, return the smallest value that appears in every row. Return -1 if no such value exists.

![](../images/find-smallest-common-element-in-all-rows/1785096077846-227989961.png)

*Counting occurrences across all rows, a value present in every row will have a count equal to the number of rows.*

| Field | Details |
|---|---|
| Input | mat[][] (each row strictly increasing, so no duplicates within a row) |
| Output | The smallest value common to all m rows, or -1 if none exists |

---

## 2. Pattern Detection

Since each row is strictly increasing, every value appears AT MOST ONCE per row. This means a value's total count across all rows directly tells how many DISTINCT rows contain it. A value common to every row must have a count exactly equal to the number of rows, turning "find the common element" into a simple frequency-counting problem.

> 💡 **Connection**
> 
> The "strictly increasing rows guarantee no duplicates per row" observation is what makes a raw frequency count (rather than a full intersection of sets) sufficient here.

---

## 3. Understand the Problem

Picture several sorted attendance lists (no repeated names within a single list, since each is strictly increasing). Tallying how many lists each name appears on, a name appearing on every list has a tally exactly equal to the number of lists. The answer is the smallest such name.

![](../images/find-smallest-common-element-in-all-rows/1785096080030-309124985.png)

*A name with a tally equal to the row count appears on every list.*

- Count occurrences of every value across all rows in a hash map.
- A value is common to all rows if and only if its count equals m, the number of rows.
- Among all values with count equal to m, return the smallest.

---

## 4. Understand with Examples

mat = [[1,2,3,4,5],[2,4,5,8,10],[3,5,7,9,11],[1,3,5,7,9]]. m = 4 rows.

| Value | Count across rows |
|---|---|
| 1 | 2 (rows 0 and 3) |
| 2 | 2 (rows 0 and 1) |
| 3 | 3 (rows 0, 2, 3) |
| 5 | 4 (rows 0, 1, 2, 3) |

> **Answer**
> 
> Only the value 5 has a count of exactly 4 (equal to the number of rows), so it is common to all rows. It is also the only such value, matching the expected output of 5.

---

## 5. How Should We Think?

A direct approach checks each value in the first row against every other row (via a linear scan or nested loop), returning the first (smallest, since the first row is sorted) value found in all rows. This is correct but can be O(m * n) per candidate in the worst case.

Counting occurrences across the whole matrix in one pass answers "is this value in every row" directly via its count, without needing per-row membership checks. Since each row guarantees no duplicates, the count is exactly the number of distinct rows containing that value.

---

## 6. Brute Force Solution

For each value in the first (sorted) row, check whether it appears in every other row via a linear scan, returning the first one found (since the first row is already sorted ascending, this is also the smallest).

**python**

```python
def smallest_common_element(mat):
    first_row = mat[0]
    for val in first_row:
        if all(val in row for row in mat[1:]):
            return val
    return -1


if __name__ == "__main__":
    print(smallest_common_element([[1, 2, 3, 4, 5], [2, 4, 5, 8, 10], [3, 5, 7, 9, 11], [1, 3, 5, 7, 9]]))
    print(smallest_common_element([[1, 2, 3], [2, 3, 4], [2, 3, 5]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int smallestCommonElement(int[][] mat) {
        int m = mat.length;
        for (int val : mat[0]) {
            boolean inAll = true;
            for (int r = 1; r < m; r++) {
                boolean found = false;
                for (int v : mat[r]) {
                    if (v == val) { found = true; break; }
                }
                if (!found) { inAll = false; break; }
            }
            if (inAll) return val;
        }
        return -1;
    }

    public static void main(String[] args) {
        System.out.println(smallestCommonElement(new int[][]{{1, 2, 3, 4, 5}, {2, 4, 5, 8, 10}, {3, 5, 7, 9, 11}, {1, 3, 5, 7, 9}}));
        System.out.println(smallestCommonElement(new int[][]{{1, 2, 3}, {2, 3, 4}, {2, 3, 5}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int smallestCommonElement(vector<vector<int>>& mat) {
    int m = mat.size();
    for (int val : mat[0]) {
        bool inAll = true;
        for (int r = 1; r < m; r++) {
            bool found = false;
            for (int v : mat[r]) {
                if (v == val) { found = true; break; }
            }
            if (!found) { inAll = false; break; }
        }
        if (inAll) return val;
    }
    return -1;
}

int main() {
    vector<vector<int>> mat1 = {{1, 2, 3, 4, 5}, {2, 4, 5, 8, 10}, {3, 5, 7, 9, 11}, {1, 3, 5, 7, 9}};
    cout << smallestCommonElement(mat1) << endl;
    vector<vector<int>> mat2 = {{1, 2, 3}, {2, 3, 4}, {2, 3, 5}};
    cout << smallestCommonElement(mat2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(m^2 * n) | Each of up to n candidates checks up to m rows, each row scanned in O(n) |
| Space | O(1) | No extra storage beyond loop variables |

> **Bottleneck**
> 
> Repeatedly rescanning rows for membership is unnecessary once a single counting pass can answer the question for every value at once.

---

## 8. Optimize the Solution

Count occurrences of every value across the entire matrix in a single pass, O(m * n). Then scan the count map once, O(distinct values), finding the smallest value whose count equals m, the number of rows.

- Build a frequency map over all values in the matrix, O(m * n).
- Scan the map for values with count exactly m, tracking the smallest.
- Return that smallest value, or -1 if none qualifies.

---

## 9. Optimized Solution

**python**

```python
def smallest_common_element(mat):
    m = len(mat)
    counts = {}

    for row in mat:
        for val in row:
            counts[val] = counts.get(val, 0) + 1

    best = -1
    for val, c in counts.items():
        if c == m and (best == -1 or val < best):
            best = val

    return best


if __name__ == "__main__":
    print(smallest_common_element([[1, 2, 3, 4, 5], [2, 4, 5, 8, 10], [3, 5, 7, 9, 11], [1, 3, 5, 7, 9]]))
    print(smallest_common_element([[1, 2, 3], [2, 3, 4], [2, 3, 5]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int smallestCommonElement(int[][] mat) {
        int m = mat.length;
        Map<Integer, Integer> counts = new HashMap<>();

        for (int[] row : mat) {
            for (int val : row) {
                counts.merge(val, 1, Integer::sum);
            }
        }

        int best = -1;
        for (Map.Entry<Integer, Integer> entry : counts.entrySet()) {
            if (entry.getValue() == m && (best == -1 || entry.getKey() < best)) {
                best = entry.getKey();
            }
        }
        return best;
    }

    public static void main(String[] args) {
        System.out.println(smallestCommonElement(new int[][]{{1, 2, 3, 4, 5}, {2, 4, 5, 8, 10}, {3, 5, 7, 9, 11}, {1, 3, 5, 7, 9}}));
        System.out.println(smallestCommonElement(new int[][]{{1, 2, 3}, {2, 3, 4}, {2, 3, 5}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int smallestCommonElement(vector<vector<int>>& mat) {
    int m = mat.size();
    unordered_map<int, int> counts;

    for (auto& row : mat) {
        for (int val : row) {
            counts[val]++;
        }
    }

    int best = -1;
    for (auto& [val, c] : counts) {
        if (c == m && (best == -1 || val < best)) {
            best = val;
        }
    }
    return best;
}

int main() {
    vector<vector<int>> mat1 = {{1, 2, 3, 4, 5}, {2, 4, 5, 8, 10}, {3, 5, 7, 9, 11}, {1, 3, 5, 7, 9}};
    cout << smallestCommonElement(mat1) << endl;
    vector<vector<int>> mat2 = {{1, 2, 3}, {2, 3, 4}, {2, 3, 5}};
    cout << smallestCommonElement(mat2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, per-candidate row scan | O(m^2 * n) | O(1) |
| Optimized, single-pass frequency count | O(m * n) | O(m * n) |

---

## 11. Key Takeaways

- When rows are guaranteed to have no internal duplicates (here, strictly increasing), a raw frequency count across all rows correctly identifies "which rows contain this value" without needing set intersections.
- A value common to every row has a count exactly equal to the number of rows, a simple and efficient membership test.
- This frequency-counting shortcut only works because of the strictly-increasing guarantee; without it, a proper set-based intersection would be needed instead.

---

## 12. Final Summary

Find Smallest Common Element in All Rows is solved by counting every value's occurrences across the whole matrix in one pass, since strictly increasing rows guarantee no duplicates within a row. A value common to all rows has a count exactly equal to the row count, and scanning for the smallest such value gives the answer in O(m * n) time.

---

# Practice in the code editor

## Problem

Given an m x n matrix mat where every row is sorted in strictly increasing order, return the smallest common element in all rows.

A common element is a value that appears in every row of the matrix. Because each row is strictly increasing, a value appears at most once inside any single row, so a value is common exactly when it can be found once in each of the m rows.

If there is no common element, return -1.

Input format: the first line contains two integers m and n separated by a space. Each of the next m lines contains n integers separated by spaces, one row of mat.

Output format: print a single integer, the smallest value that is present in every row, or -1 if no such value exists.

## Examples

**Example 1**

```
Input:  mat = [[1,2,3,4,5],[2,4,5,8,10],[3,5,7,9,11],[1,3,5,7,9]]
Output: 5
```

Smaller candidates fail: 1 and 3 are missing from the second row [2,4,5,8,10], while 2 and 4 are missing from the third row [3,5,7,9,11]. The value 5 appears in all four rows, so it is the smallest common element.
**Example 2**

```
Input:  mat = [[1,2,3],[2,3,4],[2,3,5]]
Output: 2
```

1 is missing from the second and third rows. 2 appears in all three rows. 3 is also common, but 2 is smaller.

## Constraints

- `m == mat.length`
- `n == mat[i].length`
- `1 <= m, n <= 500`
- `1 <= mat[i][j] <= 10^4`
- `mat[i] is sorted in strictly increasing order`

## Hints

<details><summary>Hint 1</summary>

Since each row is strictly increasing, a value appears at most once per row.

</details>

<details><summary>Hint 2</summary>

Count every value's occurrences across the entire matrix in one pass.

</details>

<details><summary>Hint 3</summary>

A value common to all rows has a count exactly equal to the number of rows; scan for the smallest such value.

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
    // Count every value's occurrences across the whole matrix (rows
    // are strictly increasing, so no duplicates within a row). A
    // value common to all rows has count exactly m. Print the
    // smallest such value, or -1 if none exists.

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
        // Count every value's occurrences across the whole matrix (rows
        // are strictly increasing, so no duplicates within a row). A
        // value common to all rows has count exactly m. Print the
        // smallest such value, or -1 if none exists.
    }
}

```

**python**

```python
def main():
    m, n = map(int, input().split())
    mat = [list(map(int, input().split())) for _ in range(m)]

    # Write your solution here.
    # Count every value's occurrences across the whole matrix (rows
    # are strictly increasing, so no duplicates within a row). A
    # value common to all rows has count exactly m. Print the
    # smallest such value, or -1 if none exists.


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
// Count every value's occurrences across the whole matrix (rows
// are strictly increasing, so no duplicates within a row). A
// value common to all rows has count exactly m. Print the
// smallest such value, or -1 if none exists.

```

## Sample test cases

**Test 1**

Input:

```
4 5
1 2 3 4 5
2 4 5 8 10
3 5 7 9 11
1 3 5 7 9
```

Expected output:

```
5
```
**Test 2**

Input:

```
3 3
1 2 3
2 3 4
2 3 5
```

Expected output:

```
2
```

