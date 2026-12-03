# Weird Sum

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: geometry, math, sorting · Category: Geometry

> Sum the Manhattan distance between every pair of same colored cells in a grid, using coordinate decomposition and a sorted pairwise difference sum formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1648a-weird-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1648a-weird-sum

## Problem Statement

A grid of cells has a color assigned to every cell. The Manhattan distance between 2 cells is the length of a shortest path between them, moving 1 step at a time between side adjacent cells. Find the total sum of Manhattan distances across every pair of cells that share the exact same color.

![Every pair of same colored cells contributes its shortest grid path length to the running total sum.](../images/cf-1648a-weird-sum/1786312847595-578894780.png)

*Every pair of same colored cells contributes its shortest grid path length to the running total sum.*

| Field | Detail |
|---|---|
| Problem Summary | Sum the Manhattan distance between every pair of same colored cells in a grid. |
| Input | The grid's row and column counts, followed by the grid itself, listing each cell's color. |
| Output | A single integer, the total summed distance across every same colored pair. |
| Constraints | The product of rows and columns is at most 1e5, with colors given as integers up to 1e5. |
| Requirements | Every unordered pair of cells sharing the exact same color must be counted exactly once, summing their Manhattan distance. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Manhattan distance decomposition into independent row and column components, combined with a sorted array pairwise absolute difference sum formula computed separately per color group. |
| Difficulty | Intermediate |
| Tags | Geometry, Math, Sorting |
| Interview Focus | Recognizing that Manhattan distance splits into a row distance part and a column distance part, letting the total sum be computed independently for rows and for columns within each color group, and that a sorted array's total pairwise absolute difference sum can be computed in linear time after sorting using a running prefix sum trick. |

---

## Understand the Problem

Since Manhattan distance between 2 cells is the sum of their absolute row difference and their absolute column difference, the total sum across every same colored pair splits cleanly into a sum of row differences plus a completely independent sum of column differences, both restricted to pairs sharing the same color. For each individual color, collecting every cell's row index into 1 list and every cell's column index into another list lets the total pairwise absolute row difference and total pairwise absolute column difference be computed separately and then added together. Since a sorted array's total pairwise absolute difference sum can be computed in linear time using a running prefix sum after 1 initial sort, this gives an efficient way to handle every color group.

> **A Simple Way to Picture This**
> 
> Picture handling each color completely separately, and within each color, separately summing up how spread apart the cells are vertically and how spread apart they are horizontally, then adding these 2 independent totals together before moving on to the next color.

---

## Understand with Examples

### Example: a 2 by 3 grid with rows 1 2 3 and 3 2 1

Color 1 appears at row 1 column 1 and at row 2 column 3, contributing a row difference of 1 and a column difference of 2, for a total of 3. Color 2 appears at row 1 column 2 and row 2 column 2, contributing a row difference of 1 and a column difference of 0, for a total of 1. Color 3 appears at row 1 column 3 and row 2 column 1, contributing a row difference of 1 and a column difference of 2, for a total of 3. Adding these 3 color totals together gives 3 plus 1 plus 3, which equals 7, matching the expected answer.

![Each color's contribution is computed independently by summing its own pairwise row differences and pairwise column differences separately.](../images/cf-1648a-weird-sum/1786312850511-317560559.png)

*Each color's contribution is computed independently by summing its own pairwise row differences and pairwise column differences separately.*

### Example: a small grid where color 1 appears at several scattered positions

When a color appears at more than 2 cells, every pair among those cells must be counted, not just adjacent occurrences, which is exactly what the sorted array pairwise sum formula accounts for by considering each cell's contribution against every other cell that appears before it in sorted order.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Manhattan distance separates completely into a row component and a column component, letting these 2 parts be summed independently across every pair.  
>   
> Observation 2: since only same colored pairs matter, grouping every cell's row and column index by its color lets each color be processed entirely on its own.  
>   
> Observation 3: within 1 color group, the total pairwise absolute row difference can be computed by sorting the row indices and using a running prefix sum, avoiding any need to explicitly examine every pair.  
>   
> Observation 4: the exact same running prefix sum technique applies independently to that color's column indices.  
>   
> Observation 5: summing every color's row contribution and column contribution together across every color gives the final overall answer.

![Grouping cells by color and independently summing pairwise row and column differences within each group, using a sorted running prefix sum, avoids ever explicitly enumerating every pair.](../images/cf-1648a-weird-sum/1786312852170-284665528.png)

*Grouping cells by color and independently summing pairwise row and column differences within each group, using a sorted running prefix sum, avoids ever explicitly enumerating every pair.*

This turns the problem into grouping cells by color, then applying a fast sorted array pairwise difference sum formula twice per color, once for rows and once for columns.

---

## Brute Force Solution

A more roundabout way to solve this is to directly examine every possible pair of cells in the entire grid, checking whether they share the same color, and if so adding their exact Manhattan distance to a running total.

### Step by step algorithm

- List out every cell in the grid along with its row, column, and color.
- For every unordered pair of distinct cells, check whether their colors match.
- If the colors match, compute the Manhattan distance between the 2 cells and add it to a running total.
- After checking every possible pair, report the final running total.

![Directly examining every possible pair of cells and checking for matching colors works correctly but scales with the square of the total cell count, becoming far too slow for larger grids.](../images/cf-1648a-weird-sum/1786312855606-6219975.png)

*Directly examining every possible pair of cells and checking for matching colors works correctly but scales with the square of the total cell count, becoming far too slow for larger grids.*

**python**

```python
def brute_force(n, m, grid):
    cells = [(r, c, grid[r][c]) for r in range(n) for c in range(m)]
    total = 0
    for i in range(len(cells)):
        r1, c1, col1 = cells[i]
        for j in range(i + 1, len(cells)):
            r2, c2, col2 = cells[j]
            if col1 == col2:
                total += abs(r1 - r2) + abs(c1 - c2)
    return total
```

**java**

```java
static long bruteForce(int n, int m, int[][] grid) {
    // Examine every pair of cells directly, adding the Manhattan
    // distance whenever their colors match.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, int m, vector<vector<int>>& grid) {
    // Examine every pair of cells directly, adding the Manhattan
    // distance whenever their colors match.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- Every cell is first flattened into a single list along with its row, column, and color.
- Every distinct unordered pair of cells is examined exactly once using a nested loop structure.
- Only pairs sharing the exact same color contribute their Manhattan distance to the running total.

---

## Analyze the Brute Force

This method is correct, but it examines every possible pair of cells regardless of color, leading to a running time that scales with the square of the total cell count, which becomes far too slow given this problem's grid size limit of up to 1e5 total cells.

> **Time and Space Complexity**
> 
> Time: O(cell count squared), from examining every possible pair directly.  
> Space: O(cell count) for storing the flattened list of cells.

Since Manhattan distance decomposes cleanly by axis, and same colored cells can be grouped together first, there is no need to ever examine differently colored pairs at all.

---

## Optimize the Solution

Group every cell's row and column index by its color, then for each color independently compute the total pairwise absolute row difference and total pairwise absolute column difference using a sorted array running prefix sum formula, summing these contributions across every color.

- For every cell in the grid, record its row index and column index under its own color's group.
- For every color group, sort its row indices and compute the total pairwise absolute difference using a running prefix sum.
- Do the exact same computation independently for that color group's column indices.
- Sum the row contribution and column contribution for every color group together to get the final answer.

---

## Optimized Solution

### Dry run for color 1 appearing at rows 1 and 2, sorted as 1, 2

Processing the sorted row list 1, 2 with a running prefix sum, the first value 1 contributes nothing since no earlier values exist yet, so the running sum becomes 1. The second value 2 contributes 2 times its position, which is 1, minus the running sum so far, which is 1, giving a contribution of 1. This matches the expected pairwise absolute difference of exactly 1 between the 2 row values.

### Why This Works

Since Manhattan distance is exactly the sum of an absolute row difference and an absolute column difference, summing these 2 parts independently across every same colored pair produces the identical total as computing the full Manhattan distance directly for every pair. For a sorted array, the total pairwise absolute difference sum can be computed in a single linear pass, since at each position the current value's contribution against every earlier, smaller value equals the current value multiplied by its position in the sorted order, minus the running sum of every value seen so far, exploiting the fact that in sorted order every earlier value is guaranteed to be less than or equal to the current value.

![The sorted array running prefix sum trick computes the total pairwise absolute difference sum in a single linear pass after sorting, avoiding any need to examine every pair explicitly.](../images/cf-1648a-weird-sum/1786312857272-515287031.png)

*The sorted array running prefix sum trick computes the total pairwise absolute difference sum in a single linear pass after sorting, avoiding any need to examine every pair explicitly.*

### Code walkthrough

**python**

```python
from collections import defaultdict

def solve(n, m, grid):
    rows = defaultdict(list)
    cols = defaultdict(list)
    for r in range(n):
        for c in range(m):
            color = grid[r][c]
            rows[color].append(r)
            cols[color].append(c)

    def pairwise_sum(arr):
        arr.sort()
        total = 0
        running = 0
        for i, v in enumerate(arr):
            total += v * i - running
            running += v
        return total

    ans = 0
    for color in rows:
        ans += pairwise_sum(rows[color]) + pairwise_sum(cols[color])
    return ans
```

**java**

```java
static long solve(int n, int m, int[][] grid) {
    Map<Integer, List<Integer>> rows = new HashMap<>();
    Map<Integer, List<Integer>> cols = new HashMap<>();
    for (int r = 0; r < n; r++) {
        for (int c = 0; c < m; c++) {
            int color = grid[r][c];
            rows.computeIfAbsent(color, k -> new ArrayList<>()).add(r);
            cols.computeIfAbsent(color, k -> new ArrayList<>()).add(c);
        }
    }

    long ans = 0;
    for (int color : rows.keySet()) {
        ans += pairwiseSum(rows.get(color)) + pairwiseSum(cols.get(color));
    }
    return ans;
}

static long pairwiseSum(List<Integer> list) {
    Collections.sort(list);
    long total = 0, running = 0;
    for (int i = 0; i < list.size(); i++) {
        long v = list.get(i);
        total += v * i - running;
        running += v;
    }
    return total;
}
```

**cpp**

```cpp
long long pairwiseSum(vector<int> arr) {
    sort(arr.begin(), arr.end());
    long long total = 0, running = 0;
    for (int i = 0; i < (int)arr.size(); i++) {
        total += (long long)arr[i] * i - running;
        running += arr[i];
    }
    return total;
}

long long solve(int n, int m, vector<vector<int>>& grid) {
    unordered_map<int, vector<int>> rows, cols;
    for (int r = 0; r < n; r++) {
        for (int c = 0; c < m; c++) {
            int color = grid[r][c];
            rows[color].push_back(r);
            cols[color].push_back(c);
        }
    }

    long long ans = 0;
    for (auto& [color, list] : rows) {
        ans += pairwiseSum(list) + pairwiseSum(cols[color]);
    }
    return ans;
}
```

---

## Further Optimization (If Possible)

Since every cell is grouped by color in linear time, and each color group's row and column lists are sorted and processed in a single linear pass afterward, this approach already runs in time proportional to the total cell count times the logarithm of the total cell count, dominated entirely by the sorting step, which is essentially as fast as possible given that the row and column indices within each color group must be compared against each other at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every color group's row and column indices are correctly gathered, sorting them and applying the running prefix sum formula is already the simplest and fastest possible way to compute the exact answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (examine every pair of cells directly) | O(cell count squared) | O(cell count) | Correct but far too slow for larger grids given the problem's constraints. |
| Optimized (per color sorted pairwise sum) | O(cell count log cell count) | O(cell count) | The expected answer, exploiting Manhattan distance decomposition and the sorted pairwise sum trick. |

---

## Key Takeaways

The core idea is that Manhattan distance splits into independent row and column components, letting every same colored pair's contribution be computed by grouping cells by color and applying a fast sorted array pairwise absolute difference sum formula separately to the row indices and to the column indices within each group.

### Common Mistakes

- Examining every pair of cells directly regardless of color, leading to unnecessary quadratic behavior.
- Forgetting that Manhattan distance decomposes into independent row and column parts, and instead trying to handle both dimensions together within a single pass.
- Misapplying the running prefix sum formula, forgetting that the array must first be sorted for the trick to correctly compute the total pairwise absolute difference.
- Using 32 bit integer arithmetic for the running total, risking overflow given the potentially large number of contributing pairs.

### Edge Cases

| Case | Detail |
|---|---|
| A color appearing at only a single cell | Correctly contributes 0 to the total, since there is no pair to form. |
| Every cell in the grid sharing the exact same color | Correctly handled by the same grouping and sorted pairwise sum approach, treating the entire grid as 1 large color group. |
| A grid with only 1 row or only 1 column | Correctly handled, since the row or column component naturally contributes 0 in the degenerate dimension. |
| Many distinct colors each appearing only once | Correctly contributes 0 total, since no same colored pairs exist at all. |

### Interview Tips

This problem rewards recognizing that Manhattan distance's coordinate wise separability lets a seemingly complex pairwise distance sum be reduced to 2 much simpler 1 dimensional problems per color group. Clearly explaining the sorted array running prefix sum trick for computing a total pairwise absolute difference sum in linear time after sorting demonstrates a broadly reusable technique beyond just this specific problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if distance were measured using ordinary Euclidean distance instead, think about how the row and column independence would be lost, since Euclidean distance cannot be decomposed into 2 separate 1 dimensional sums.  
>   
> If they say can you compute the pairwise sum without any sorting at all, think about whether the input already comes in a useful order, or whether a counting based approach could work if the coordinate range were small enough.  
>   
> If they say what if colors could change dynamically over multiple queries, think about how each color group's sorted structure would need to support efficient insertion and removal while maintaining the running prefix sum property.

### Interview Follow up Questions

- How would you compute the total pairwise absolute difference sum for a sorted array without using a running prefix sum?
- What would change if distance were measured using ordinary Euclidean distance instead of Manhattan distance?
- How would you adapt this approach if the grid's colors could change dynamically across multiple queries?
- Can you explain why grouping cells by color before applying the pairwise sum formula is both correct and necessary here?

### Pattern Connections

- Sorted array pairwise absolute difference sum, a broadly reusable linear time technique whenever every pair's contribution needs to be summed without explicit enumeration.
- Manhattan distance decomposition into independent row and column components, a recurring simplification technique across many grid based geometry problems.
- Grouping by a shared attribute before applying a per group computation, a common pattern whenever only same category pairs matter in the final answer.

> **Complexity Summary**
> 
> The optimized method runs in O(cell count log cell count) time dominated by sorting, with O(cell count) additional space for the grouped row and column lists.

---

## Final Summary

- Pattern: Manhattan distance decomposition combined with a sorted array pairwise absolute difference sum formula, applied independently per color group.
- Core Idea: group cells by color, then sum pairwise row differences and pairwise column differences separately within each group using a running prefix sum after sorting.
- Time: O(cell count log cell count) for the optimized method, compared to O(cell count squared) for the brute force pairwise check.
- Space: O(cell count) for storing the grouped row and column index lists.
- Most Important Observation: Manhattan distance's row and column components never interact, letting each be summed completely independently.
- Interview Difficulty: intermediate, combining coordinate decomposition with the sorted array running prefix sum technique.
- One line memory trick: group by color, sort each group's rows and columns, then sum pairwise differences using a running prefix sum.

---

# Practice in the code editor

## Problem

Egor has a table of size n x m, with rows numbered from 1 to n and columns numbered from 1 to m. Each cell has a color that can be represented as an integer from 1 to 10^5.

Let (r, c) denote the cell in the r-th row and the c-th column. The Manhattan distance between two cells (r_1, c_1) and (r_2, c_2) is the length of a shortest path between them where each pair of consecutive cells in the path shares a side. The path can go through cells of any color. This equals |r_1 - r_2| + |c_1 - c_2|. For example, in a 3 x 4 table the Manhattan distance between (1, 2) and (3, 3) is 3, and one of the shortest paths is (1, 2) -> (2, 2) -> (2, 3) -> (3, 3).

Egor decided to calculate the sum of Manhattan distances over every pair of cells of the same color. Help him calculate this sum.

Each unordered pair of distinct cells is counted once. Pairs of cells with different colors do not count. The answer can exceed 2^31, so use 64-bit integers.

Input format: The first line contains two integers n and m. Each of the next n lines contains m integers c_{i1}, c_{i2}, ..., c_{im}, the colors of the cells in that row.

Output format: Print one integer, the sum of Manhattan distances between all pairs of cells of the same color.

## Examples

**Example 1**

```
Input:  n = 2, m = 3, grid = [[1,2,3],[3,2,1]]
Output: 7
```

Color 1 is at (1,1) and (2,3): distance 1 + 2 = 3. Color 2 is at (1,2) and (2,2): distance 1. Color 3 is at (1,3) and (2,1): distance 1 + 2 = 3. The total is 3 + 1 + 3 = 7.
**Example 2**

```
Input:  n = 3, m = 4, grid = [[1,1,2,2],[2,1,1,2],[2,2,1,1]]
Output: 76
```

Six cells have color 1 and six have color 2. Adding the distances of all 15 pairs of color 1 and all 15 pairs of color 2 gives 76.
**Example 3**

```
Input:  n = 4, m = 4, grid = [[1,1,2,3],[2,1,1,2],[3,1,2,1],[1,1,2,1]]
Output: 129
```

Summing the distances over all same colored pairs for colors 1, 2 and 3 gives 129.

## Constraints

- `1 <= n <= m`
- `n * m <= 10^5`
- `1 <= c_{ij} <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Manhattan distance splits into independent row and column differences.

</details>

<details><summary>Hint 2</summary>

Group cells by color, then handle rows and columns separately.

</details>

<details><summary>Hint 3</summary>

A sorted array's total pairwise absolute difference sum can be found in linear time using a running prefix sum.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<int>> grid(n, vector<int>(m));
    for (auto &row : grid) for (auto &v : row) cin >> v;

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
        int n = sc.nextInt(), m = sc.nextInt();
        int[][] grid = new int[n][m];
        for (int i = 0; i < n; i++) for (int j = 0; j < m; j++) grid[i][j] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    grid = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const grid = [];
for (let i = 1; i <= n; i++) grid.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 3
1 2 3
3 2 1
```

Expected output:

```
7
```
**Test 2**

Input:

```
3 4
1 1 2 2
2 1 1 2
2 2 1 1
```

Expected output:

```
76
```
**Test 3**

Input:

```
4 4
1 1 2 3
2 1 1 2
3 1 2 1
1 1 2 1
```

Expected output:

```
129
```

