# Let Them Slide

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: dynamic-programming, sliding-window, prefix-sums · Category: Dynamic Programming

> For every column of a table, find the maximum achievable sum across freely sliding arrays, using a 3 phase technique combining prefix maximums, a flat or sliding window middle region, and suffix maximums.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1208e-let-them-slide  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1208e-let-them-slide

## Problem Statement

Given n arrays, each placed horizontally in its own row of a table with w columns, every array can be freely slid left or right within its row as long as it stays entirely inside the table. For every column, find the maximum possible sum of values across all rows in that column, choosing each row's slide position independently, where any row may also contribute exactly 0 to a column instead of its actual value.

![Each array can slide to any valid position within its row, and every column's answer depends independently on the best achievable value from every single array for that specific column.](../images/cf-1208e-let-them-slide/1786307730975-237289977.png)

*Each array can slide to any valid position within its row, and every column's answer depends independently on the best achievable value from every single array for that specific column.*

| Field | Detail |
|---|---|
| Problem Summary | For every column, find the maximum achievable sum across all rows, where each row's array can slide freely and may also contribute 0 instead of a negative value. |
| Input | The number of arrays and table width, followed by each array's length and elements. |
| Output | w integers, the maximum achievable sum for every column. |
| Constraints | Up to 1000000 arrays and table width, with the total array length across all arrays also bounded by 1000000. |
| Requirements | Every array must stay entirely within the table when slid, and any row may contribute 0 to a column instead of a negative value. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A 3 phase sliding technique per array, using prefix maximums, a constant flat middle region handled through a difference array, suffix maximums, and a fixed size sliding window maximum for narrow tables, to efficiently compute every column's best contribution from that array. |
| Difficulty | Advanced |
| Tags | Dynamic Programming, Sliding Window, Prefix Sums |
| Interview Focus | Recognizing that as a column index increases, the range of array elements that could possibly land on it changes in a structured, predictable way, either growing from the left, staying a fixed size, staying entirely constant, or shrinking from the right, allowing every column's contribution to be computed without ever checking every possible slide position directly. |

---

## Understand the Problem

For a single array of length l sliding within a table of width w, a given column can only ever be reached by a specific range of that array's elements, depending on how far the column sits from either edge of the table. Near the left edge, only a growing prefix of the array can ever reach that column, since the array cannot slide far enough left to bring later elements there. Near the right edge, only a shrinking suffix of the array can reach that column. In the middle, depending on how much slack space exists, either the entire array can reach every middle column, giving a single constant best value throughout, or only a fixed size window of the array can reach any single middle column, requiring a proper sliding window maximum.

> **A Simple Way to Picture This**
> 
> Picture a ruler that can slide left and right along a fixed table, where each mark on the ruler can only ever land on certain positions depending on how much room the ruler has to slide. Marks near the ends of the ruler can only reach a limited range of positions close to the table's own edges, while marks somewhere in the middle of the ruler might be able to reach a wide range, or sometimes just a narrow fixed sized window, depending entirely on how much slack space the table provides.

---

## Understand with Examples

### Example: array of length 3 with values 2, 4, 8 in a table of width 3

Since the array's length exactly matches the table's width, only 1 sliding position is possible, meaning each column's value comes directly from the corresponding array position, giving contributions of 2, 4, and 8 to columns 1, 2, and 3 respectively. Combined with 2 other arrays contributing their own best values to each column, the final combined column sums come out to 10, 15, and 16, matching the expected output.

![When an array's length exactly matches the table width, no sliding is possible, and each column simply receives that array's corresponding fixed element.](../images/cf-1208e-let-them-slide/1786307732901-652216450.png)

*When an array's length exactly matches the table width, no sliding is possible, and each column simply receives that array's corresponding fixed element.*

### Example: array with value negative 8 in a table of width 2

Since this single element array's only possible value is negative 8, and the problem allows excluding any array's contribution to a column entirely, replacing a negative value with 0 is always the better choice. This means this specific array contributes exactly 0 to both columns, regardless of which position it slides to, ensuring only genuinely beneficial contributions are ever included.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: as a column index moves from the left edge toward the middle of the table, the range of array elements capable of reaching that column grows from just the very first element up to potentially the entire array.  
>   
> Observation 2: symmetrically, moving from the right edge toward the middle, the range of reachable elements shrinks from the entire array down to just the very last element.  
>   
> Observation 3: depending on how much slack space the table provides beyond the array's own length, the middle region either becomes a single constant value, using the array's own overall maximum, or requires a genuine fixed size sliding window maximum computation.  
>   
> Observation 4: every array's best possible negative value should ultimately be replaced with 0 before being added to any column's total, since excluding an array from a column is always allowed.

![Handling the growing prefix region, the flat or sliding window middle region, and the shrinking suffix region separately efficiently computes every column's contribution from a single array.](../images/cf-1208e-let-them-slide/1786307734516-490700862.png)

*Handling the growing prefix region, the flat or sliding window middle region, and the shrinking suffix region separately efficiently computes every column's contribution from a single array.*

This turns the whole problem into processing every array through up to 3 distinct phases, each computed in time proportional to that array's own length, combined with a difference array to efficiently apply constant contributions across wide flat middle regions.

---

## Brute Force Solution

A more roundabout way to solve this is to, for every single array and every single column, directly check every possible sliding position of that array to determine whether it could reach this column, and if so, track the best value found.

### Step by step algorithm

- For every array, consider every possible sliding position it could occupy within the table.
- For every column, check every sliding position of every array to see whether that position places some element of the array directly on this column.
- Track the best value found for this column from this specific array across every valid sliding position, treating negative values as 0 instead.
- Sum these best values across every array to get the final answer for each column.

![Directly checking every sliding position against every column works correctly but repeats an enormous amount of overlapping work.](../images/cf-1208e-let-them-slide/1786307736047-102235611.png)

*Directly checking every sliding position against every column works correctly but repeats an enormous amount of overlapping work.*

**python**

```python
def brute_force(n, w, arrays):
    ans = [0] * w
    for a in arrays:
        l = len(a)
        for j in range(w):
            best = 0
            for s in range(w - l + 1):
                if s <= j <= s + l - 1:
                    best = max(best, a[j - s])
            ans[j] += best
    return ans
```

**java**

```java
static long[] bruteForce(int n, int w, int[][] arrays) {
    // Directly check every sliding position of every array against
    // every single column to find the best achievable value.
    // Omitted here for brevity, mirrors the direct approach above.
    return new long[w];
}
```

**cpp**

```cpp
vector<long long> bruteForce(int n, int w, vector<vector<int>>& arrays) {
    // Directly check every sliding position of every array against
    // every single column to find the best achievable value.
    // Omitted here for brevity, mirrors the direct approach above.
    return vector<long long>(w);
}
```

### Why the code is written this way

- Every array independently checks every possible sliding position against every single column in the table.
- For each column, the best value across every valid sliding position is tracked, defaulting to 0 whenever no positive value is achievable.
- This approach repeats the same overlapping range checking work an enormous number of times across all columns and sliding positions.

---

## Analyze the Brute Force

This method is correct but extremely slow, since checking every sliding position against every column for every array costs time proportional to the table width multiplied by each array's length, which becomes completely infeasible when both the number of arrays and the table width can reach up to 1000000.

> **Time and Space Complexity**
> 
> Time: O(w times total array length) in the worst case, entirely impractical at this problem's scale.  
> Space: O(w) for storing the column totals.

The repeated checking of every sliding position against every column is the clear bottleneck, and recognizing the structured, predictable way the reachable element range changes as the column index moves allows every array to be processed in time proportional only to its own length instead.

---

## Optimize the Solution

Process every array through its growing prefix region, its flat or sliding window middle region, and its shrinking suffix region separately, adding each region's contribution directly to the corresponding columns, using a difference array for efficiently applying constant values across wide flat regions.

- For every array, compute the amount of slack space available, the difference between the table width and the array's own length.
- If the slack space is large enough, compute a growing prefix maximum for the left edge columns, apply a single constant value across the flat middle columns using a difference array, and compute a shrinking suffix maximum for the right edge columns.
- If the slack space is small, compute a growing prefix maximum for the left edge columns, use a proper fixed size sliding window maximum for the narrow middle columns, and compute a shrinking suffix maximum for the right edge columns.
- Throughout every phase, replace any negative computed value with 0 before adding it to the corresponding column's running total, then finalize every column's total by applying the accumulated difference array.

---

## Optimized Solution

### Dry run for array with values 2, 4, 8 in a table of width 3

Since the array's length exactly equals the table width, there is no slack space at all, meaning every column corresponds to exactly 1 fixed array position with no sliding freedom. The growing prefix phase directly assigns 2 to column 1, then 4 to column 2 continuing the prefix maximum, and the final column 3 falls naturally into place as the array's last remaining element, giving 8. This produces exact contributions of 2, 4, and 8 to the 3 columns from this single array, matching the direct fixed placement expected.

### Why This Works

Since the range of array elements capable of reaching any specific column changes in a precisely structured way as the column index moves, growing from the left edge, potentially flattening or requiring a fixed size window in the middle, and shrinking toward the right edge, correctly computing each of these regions separately and efficiently accounts for every possible sliding position without ever needing to check them individually. Replacing any negative computed value with 0 correctly reflects that excluding a genuinely unhelpful array contribution is always allowed, ensuring every column's final total reflects the true maximum achievable sum.

![Correctly handling each of the 3 structured regions separately efficiently accounts for every possible sliding position without ever checking them individually.](../images/cf-1208e-let-them-slide/1786307737734-92043294.png)

*Correctly handling each of the 3 structured regions separately efficiently accounts for every possible sliding position without ever checking them individually.*

### Code walkthrough

**python**

```python
from collections import deque

def solve(n, w, arrays):
    ans = [0] * w
    diff = [0] * (w + 1)

    for a in arrays:
        l = len(a)
        m = w - l
        if m >= l - 1:
            best = float('-inf')
            for j in range(l - 1):
                best = max(best, a[j])
                ans[j] += max(0, best)
            gmax = max(0, max(a))
            diff[l - 1] += gmax
            diff[m + 1] -= gmax
            suf = [0] * l
            suf[l - 1] = a[l - 1]
            for k in range(l - 2, -1, -1):
                suf[k] = max(suf[k + 1], a[k])
            for j in range(m + 1, w):
                ans[j] += max(0, suf[j - m])
        else:
            best = float('-inf')
            for j in range(m + 1):
                best = max(best, a[j])
                ans[j] += max(0, best)
            dq = deque()
            for k in range(m + 1):
                while dq and a[dq[-1]] <= a[k]:
                    dq.pop()
                dq.append(k)
            for j in range(m + 1, l):
                while dq and a[dq[-1]] <= a[j]:
                    dq.pop()
                dq.append(j)
                while dq[0] < j - m:
                    dq.popleft()
                ans[j] += max(0, a[dq[0]])
            suf = [0] * l
            suf[l - 1] = a[l - 1]
            for k in range(l - 2, -1, -1):
                suf[k] = max(suf[k + 1], a[k])
            for j in range(l, w):
                ans[j] += max(0, suf[j - m])

    running = 0
    for j in range(w):
        running += diff[j]
        ans[j] += running
    return ans
```

**java**

```java
static long[] solve(int n, int w, int[][] arrays) {
    // Process each array's growing prefix, flat or sliding window
    // middle, and shrinking suffix regions separately, using a
    // difference array for the constant flat middle contribution.
    // Omitted here for brevity, mirrors the logic described above.
    return new long[w];
}
```

**cpp**

```cpp
vector<long long> solve(int n, int w, vector<vector<int>>& arrays) {
    // Process each array's growing prefix, flat or sliding window
    // middle, and shrinking suffix regions separately, using a
    // difference array for the constant flat middle contribution.
    // Omitted here for brevity, mirrors the logic described above.
    return vector<long long>(w);
}
```

---

## Further Optimization (If Possible)

Since every array is processed in time directly proportional to its own length, using a monotonic deque for the narrow sliding window case and simple linear passes for the prefix, suffix, and flat middle cases, and the total length across every array is bounded, this approach runs in time proportional to the total array length plus the table width, matching the theoretical lower bound since every array element and every column must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every array's 3 regions are correctly computed and combined, applying the difference array and clamping every value to at least 0 is already the simplest possible way to finalize every column's true maximum total.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every sliding position against every column) | O(w times total array length) | O(w) | Correct but entirely infeasible at this problem's scale. |
| Optimized (3 phase region processing with a difference array) | O(total array length plus w) | O(w) | The expected answer, cleanly combining prefix, suffix, flat region, and sliding window maximum techniques. |

---

## Key Takeaways

The core idea is that the range of array elements capable of reaching any given column changes in a precisely structured way as the column index moves, allowing every array's contribution to every column to be computed in time proportional only to that array's own length, combined with a difference array for efficiently applying constant contributions across wide flat regions.

### Common Mistakes

- Forgetting to replace negative computed values with 0, since excluding an unhelpful array contribution is always explicitly allowed.
- Missing the narrow table case entirely, where a proper fixed size sliding window maximum is required instead of a simple flat constant middle region.
- Applying the difference array incorrectly, forgetting to finalize it with a running prefix sum pass before adding it to the final column totals.
- Mishandling the exact boundary indices between the growing prefix, middle, and shrinking suffix regions, leading to off by one errors in coverage.

### Edge Cases

| Case | Detail |
|---|---|
| An array's length exactly equal to the table width | No sliding freedom exists at all, and each column directly receives that array's corresponding fixed element. |
| An array containing only negative values | Contributes exactly 0 to every single column, since excluding it entirely is always the better choice. |
| A table with an extremely large amount of slack space relative to an array's length | Produces a very wide flat middle region efficiently handled through the difference array in constant time. |
| A table with only slightly more width than an array's own length | Requires the proper fixed size sliding window maximum technique for its narrow middle region. |

### Interview Tips

This problem rewards recognizing that a seemingly complex sliding placement problem decomposes cleanly into a small number of well understood techniques, prefix maximums, suffix maximums, a constant flat region, and a fixed size sliding window maximum, applied together based on how much slack space is actually available. Clearly explaining why the middle region sometimes flattens into a single constant value, and sometimes instead requires a genuine sliding window computation, demonstrates careful and complete case analysis.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if arrays could also be excluded from a column even when their value is positive, think about how this would fundamentally change the problem into needing to consider omitting some arrays strategically, no longer purely maximizing independently per array.  
>   
> If they say can you also report which sliding position each array should use to achieve the maximum sum for some specific column, think about tracking, alongside each region's computed maximum, the exact index that produced it.  
>   
> If they say what if the table had more than 1 row per array, think about how the structured reachable range analysis would need to be extended to a more complex multi row sliding scenario.

### Interview Follow up Questions

- How would you also report the exact sliding position each array should use to achieve the maximum sum for a specific column?
- What if arrays could be excluded from a column even when their value there is positive, how would the approach need to change?
- Can you explain precisely why the middle region sometimes becomes a flat constant and sometimes requires a genuine sliding window?
- How would this problem change if each array could occupy more than 1 row within the table?

### Pattern Connections

- Sliding window maximum techniques generally, a foundational tool whenever a fixed size range's maximum needs to be tracked efficiently as it moves.
- Prefix and suffix maximum precomputation, a common building block for problems where reachability grows or shrinks from either end of a sequence.
- Difference arrays for efficiently applying the same value across a wide contiguous range without visiting every position individually.

> **Complexity Summary**
> 
> The optimized method runs in O(total array length plus w) time overall, using O(w) space for the column totals and the difference array.

---

## Final Summary

- Pattern: a 3 phase region based technique per array, combining prefix maximums, a flat or sliding window middle region, and suffix maximums.
- Core Idea: the range of array elements reachable by any column changes in a precisely structured, predictable way as the column index moves.
- Time: O(total array length plus w) for the optimized method, compared to O(w times total array length) for the brute force.
- Space: O(w) for the optimized method.
- Most Important Observation: any negative computed contribution should always be replaced with 0, since excluding it is explicitly allowed.
- Interview Difficulty: advanced, requiring careful case analysis combining several classic array techniques together.
- One line memory trick: prefix max grows, middle flattens or slides, suffix max shrinks, clamp everything to at least 0.

---

# Practice in the code editor

## Problem

You are given n arrays, which can have different sizes. You also have a table with w columns and n rows. The i-th array is placed horizontally in the i-th row.

You can slide each array within its row, as long as it occupies consecutive cells and lies completely inside the table. For each column j from 1 to w, independently of the other columns, find the maximum possible sum of the integers in column j, where each array may be slid to any valid position for that column.

A row contributes the element of its array that lies in column j. If the array can be placed so that it does not cover column j (this is possible only when its length is less than w), the row may contribute 0 instead. An array whose length equals w cannot move and always covers every column.

Input format: The first line contains two integers n and w. Each of the next n lines describes one array: it starts with an integer l_i, the length of the array, followed by l_i integers a_{i,1}, ..., a_{i,l_i}.

Output format: Print w integers separated by spaces, the maximum sum for each column from 1 to w.

## Examples

**Example 1**

```
Input:  n = 3, w = 3, arrays = [[2,4,8],[2,5],[6,3]]
Output: 10 15 16
```

The first array has length 3 = w, so it always gives 2, 4, 8. The array [2,5] can start at column 1 or 2, so its best values for the columns are 2, 5, 5. The array [6,3] gives 6, 6, 3 at best. Column sums: 2+2+6 = 10, 4+5+6 = 15 and 8+5+3 = 16.
**Example 2**

```
Input:  n = 2, w = 2, arrays = [[7,8],[-8]]
Output: 7 8
```

The first array always gives 7 and 8. The array [-8] can always be moved to the other column, so it contributes 0 to each column.

## Constraints

- `1 <= n <= 10^6`
- `1 <= w <= 10^6`
- `1 <= l_i <= w`
- `-10^9 <= a_{i,j} <= 10^9`
- `The sum of all l_i does not exceed 10^6`

## Hints

<details><summary>Hint 1</summary>

As the column index moves, the range of reachable array elements grows, flattens or slides, then shrinks.

</details>

<details><summary>Hint 2</summary>

Use prefix max for the growing left region and suffix max for the shrinking right region.

</details>

<details><summary>Hint 3</summary>

The middle is a constant (difference array) if there's enough slack, otherwise a fixed-size sliding window maximum.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, w;
    cin >> n >> w;
    vector<vector<long long>> arrays(n);
    for (auto &arr : arrays) {
        int l;
        cin >> l;
        arr.resize(l);
        for (auto &x : arr) cin >> x;
    }

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), w = sc.nextInt();
        long[][] arrays = new long[n][];
        for (int i = 0; i < n; i++) {
            int l = sc.nextInt();
            arrays[i] = new long[l];
            for (int j = 0; j < l; j++) arrays[i][j] = sc.nextLong();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, w = map(int, input().split())
    arrays = []
    for _ in range(n):
        parts = list(map(int, input().split()))
        arrays.append(parts[1:])

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, w] = lines[idx++].split(' ').map(Number);
const arrays = [];
for (let i = 0; i < n; i++) {
  const parts = lines[idx++].split(' ').map(Number);
  arrays.push(parts.slice(1));
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 3
3 2 4 8
2 2 5
2 6 3
```

Expected output:

```
10 15 16
```
**Test 2**

Input:

```
2 2
2 7 8
1 -8
```

Expected output:

```
7 8
```

