# Ticks

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: greedy, implementation, dynamic-programming · Category: Greedy

> Determine whether a grid's black cells can be produced by drawing overlapping tick shapes of at least a given minimum size, using a greedy maximal extension approach with diagonal run length dynamic programming.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1579c-ticks  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1579c-ticks

## Problem Statement

A rectangular grid of cells is given, each either black or white. A tick shape of a given size is defined by a center cell, with the center itself black, plus a matching number of cells extending diagonally up and to the left, and the same number extending diagonally up and to the right from the center. Given a grid and a minimum allowed tick size, determine whether the grid's black cells could have resulted from drawing some number of such ticks, each with size at least the given minimum, possibly overlapping.

![Determining whether every black cell in a grid can be explained by some combination of overlapping tick shapes, each with size at least a given minimum.](../images/cf-1579c-ticks/1786360464157-503315062.png)

*Determining whether every black cell in a grid can be explained by some combination of overlapping tick shapes, each with size at least a given minimum.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a grid's black cells can be produced by drawing some number of overlapping tick shapes, each of size at least a given minimum. |
| Input | The grid dimensions, the minimum tick size, and the grid itself showing black and white cells. |
| Output | Whether the given grid can be validly produced by drawing ticks of at least the given minimum size. |
| Constraints | The grid stays small enough for a direct diagonal scanning approach. |
| Requirements | Every drawn tick must have size at least the given minimum, and every cell painted by any tick must already be black in the target grid. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy maximal extension, always considering the largest possible tick achievable from every potential center position, since drawing the maximal tick from a center is always at least as good as drawing any smaller tick from that same center. |
| Difficulty | Intermediate |
| Tags | Greedy, Implementation, Dynamic Programming |
| Interview Focus | Recognizing that ticks are allowed to overlap freely, so the best strategy is to consider, for every possible center position, the maximum tick size achievable using only diagonal cells that are already black, and checking whether the union of every such maximal tick covers every black cell in the grid. |

---

## Understand the Problem

Since ticks can overlap without restriction, using a larger tick from a given center position never causes harm, as long as every cell it would paint is already black in the target grid, and it only ever increases the total coverage achieved. This means the best possible strategy is to compute, for every cell that could serve as a center, the maximum tick size achievable there using only diagonal runs of already black cells, and to use that maximal tick whenever its size meets the minimum requirement. The grid is valid exactly when the combined coverage of every such maximal tick accounts for every single black cell present.

> **A Simple Way to Picture This**
> 
> Picture checking, for every black cell, how far a tick centered there could stretch diagonally using only existing black cells. If that maximum stretch meets the minimum size requirement, draw it at full size. The grid is valid only if every black cell ends up covered by at least 1 such maximal tick.

---

## Understand with Examples

### Example: a 4 by 4 grid with a minimum tick size of 1

Certain cells in the middle rows can serve as valid centers, each reaching a maximum tick size limited by how far their diagonal runs of black cells extend before hitting a grid boundary or a white cell. Cells near the top of the grid, which cannot themselves reach the minimum size as centers, can still be explained if they fall within the diagonal reach of a valid maximal tick centered lower in the grid. Checking that every black cell is covered by at least 1 such maximal tick confirms the grid is valid.

![Computing the maximum achievable tick size for every potential center, then checking that every black cell falls within the reach of at least 1 sufficiently large tick, determines overall validity.](../images/cf-1579c-ticks/1786360466071-976465417.png)

*Computing the maximum achievable tick size for every potential center, then checking that every black cell falls within the reach of at least 1 sufficiently large tick, determines overall validity.*

### Example: a 2 by 3 grid with 2 isolated black cells and a minimum tick size of 1

Both black cells sit in the very top row, meaning neither has any cells above it to form diagonal arms, giving both a maximum achievable tick size of 0. Since a tick of size 0 does not exist and the minimum required size is 1, neither cell can be explained as a center, and since no other cells exist below them to potentially cover them as arms either, the grid is determined to be invalid.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since ticks may overlap freely, using the largest possible tick from any given center never causes harm and only ever increases coverage.  
>   
> Observation 2: for every cell, the maximum achievable tick size centered there can be computed directly from how far consecutive black cells extend diagonally up and to the left, and up and to the right.  
>   
> Observation 3: a cell only qualifies as a usable center if its maximum achievable size meets or exceeds the required minimum tick size.  
>   
> Observation 4: drawing the maximal tick from every qualifying center and combining their coverage produces the largest possible set of explainable black cells.  
>   
> Observation 5: the grid is valid exactly when this combined coverage from every qualifying maximal tick accounts for every single black cell present in the grid.

![Combining the coverage of every maximal tick from every qualifying center produces the largest possible explainable region, correctly determining overall validity.](../images/cf-1579c-ticks/1786360467667-490500589.png)

*Combining the coverage of every maximal tick from every qualifying center produces the largest possible explainable region, correctly determining overall validity.*

This turns the problem into computing maximal diagonal reach for every cell, then checking whether the union of every sufficiently sized maximal tick covers the entire black region.

---

## Brute Force Solution

A brute force approach might try every possible subset of valid candidate ticks, of every possible size at every possible center, checking whether any particular combination produces a union that exactly matches the given grid's black cells.

### Step by step algorithm

- Identify every possible candidate tick, meaning every center position and size combination where every required cell is already black in the target grid.
- Try every possible subset of these candidate ticks.
- For each subset, compute the union of cells covered by every tick in that subset.
- Check whether this union exactly matches the given grid's black cells, reporting success if any subset achieves this.

![Trying every possible subset of candidate ticks becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-1579c-ticks/1786360469232-490099197.png)

*Trying every possible subset of candidate ticks becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
def brute_force(grid, n, m, k):
    candidates = []
    for i in range(n):
        for j in range(m):
            if grid[i][j] != "*":
                continue
            d = 0
            while True:
                nd = d + 1
                ri, lj, rj = i - nd, j - nd, j + nd
                if ri < 0 or lj < 0 or rj >= m:
                    break
                if grid[ri][lj] != "*" or grid[ri][rj] != "*":
                    break
                d = nd
            if d >= k:
                candidates.append((i, j, d))

    from itertools import combinations
    for size in range(len(candidates) + 1):
        for combo in combinations(candidates, size):
            covered = set()
            for (ci, cj, cd) in combo:
                for h in range(cd + 1):
                    covered.add((ci - h, cj - h))
                    covered.add((ci - h, cj + h))
            black = {(i, j) for i in range(n) for j in range(m) if grid[i][j] == "*"}
            if covered == black:
                return True
    return False
```

**java**

```java
static boolean bruteForce(String[] grid, int n, int m, int k) {
    // Try every possible subset of candidate ticks, checking
    // whether any combination's union matches the grid exactly.
    // Omitted here for brevity, grows explosively for larger inputs.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(vector<string>& grid, int n, int m, int k) {
    // Try every possible subset of candidate ticks, checking
    // whether any combination's union matches the grid exactly.
    // Omitted here for brevity, grows explosively for larger inputs.
    return false;
}
```

### Why the code is written this way

- Every valid candidate tick, at every center and every possible size, is identified directly first.
- Every possible subset of these candidates is then tried, checking whether its union exactly matches the target grid.
- This approach works correctly but explores an exponential number of subsets, growing far too slow for anything beyond tiny grids.

---

## Analyze the Brute Force

The number of possible subsets of candidate ticks grows exponentially with the number of valid candidates, making this brute force approach impractical even for grids of only moderate size.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of candidate tick count), from trying every possible subset.  
> Space: proportional to the number of candidate ticks and the grid size.

This motivates the greedy maximal extension approach, which recognizes that using every valid maximal tick simultaneously, rather than searching over subsets, always produces the best possible coverage.

---

## Optimize the Solution

Compute, for every cell, how far consecutive black cells extend diagonally up and to the left, and up and to the right, using a simple dynamic programming pass. For every cell whose smaller of these 2 diagonal runs, minus 1, meets the required minimum size, mark every cell reachable by that maximal tick as covered. Finally, check that every black cell in the grid has been marked as covered.

- Compute, for every cell, the length of the consecutive black run extending diagonally up and to the left, ending at that cell.
- Compute, similarly, the length of the consecutive black run extending diagonally up and to the right, ending at that cell.
- For every black cell, compute its maximum achievable tick size as the smaller of these 2 diagonal run lengths, minus 1.
- If this maximum achievable size meets the required minimum, mark the center cell and every cell along both arms up to that size as covered.
- After processing every cell, confirm the grid is valid only if every black cell has been marked as covered by at least 1 maximal tick.

---

## Optimized Solution

### Dry run for a 4 by 4 grid with a minimum tick size of 1

Computing the diagonal run lengths for every cell reveals that certain cells in the 2nd row from the bottom achieve a maximum tick size of exactly 1, since their diagonal arms reach 1 step upward before hitting the grid boundary. Drawing these maximal ticks at size 1 covers their own center cells plus the corresponding diagonal cells 1 row above. Combining the coverage from multiple such maximal ticks, centered at different columns in that row, ends up covering every single black cell in the grid, including cells in the very top row that could not have served as centers themselves, confirming the grid is valid.

### Why This Works

Since ticks may overlap without any restriction, and every candidate tick's cells must already be black in the target grid, using the maximal tick from every qualifying center can never introduce an invalid cell, and can only ever increase the total coverage achieved. Any smaller tick centered at the same position would cover a strict subset of the maximal tick's cells, meaning using the maximal version is always at least as good as using any smaller alternative. Checking that the combined coverage from every maximal tick accounts for every black cell correctly and completely determines whether a valid explanation exists.

![Using the maximal tick from every qualifying center always achieves the best possible coverage, correctly determining whether the entire black region can be explained.](../images/cf-1579c-ticks/1786360470821-133639310.png)

*Using the maximal tick from every qualifying center always achieves the best possible coverage, correctly determining whether the entire black region can be explained.*

### Code walkthrough

**python**

```python
def solve(n, m, k, grid):
    is_black = [[grid[i][j] == "*" for j in range(m)] for i in range(n)]
    up_left = [[0] * m for _ in range(n)]
    up_right = [[0] * m for _ in range(n)]

    for i in range(n):
        for j in range(m):
            if is_black[i][j]:
                up_left[i][j] = 1 + (up_left[i - 1][j - 1] if i > 0 and j > 0 else 0)
                up_right[i][j] = 1 + (up_right[i - 1][j + 1] if i > 0 and j < m - 1 else 0)

    covered = [[False] * m for _ in range(n)]
    for i in range(n):
        for j in range(m):
            if is_black[i][j]:
                max_d = min(up_left[i][j], up_right[i][j]) - 1
                if max_d >= k:
                    for h in range(max_d + 1):
                        covered[i - h][j - h] = True
                        covered[i - h][j + h] = True

    for i in range(n):
        for j in range(m):
            if is_black[i][j] and not covered[i][j]:
                return False
    return True
```

**java**

```java
static boolean solve(int n, int m, int k, char[][] grid) {
    boolean[][] isBlack = new boolean[n][m];
    int[][] upLeft = new int[n][m];
    int[][] upRight = new int[n][m];

    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) {
            isBlack[i][j] = grid[i][j] == '*';
            if (isBlack[i][j]) {
                upLeft[i][j] = 1 + (i > 0 && j > 0 ? upLeft[i-1][j-1] : 0);
                upRight[i][j] = 1 + (i > 0 && j < m-1 ? upRight[i-1][j+1] : 0);
            }
        }
    }

    boolean[][] covered = new boolean[n][m];
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) {
            if (isBlack[i][j]) {
                int maxD = Math.min(upLeft[i][j], upRight[i][j]) - 1;
                if (maxD >= k) {
                    for (int h = 0; h <= maxD; h++) {
                        covered[i-h][j-h] = true;
                        covered[i-h][j+h] = true;
                    }
                }
            }
        }
    }

    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++)
            if (isBlack[i][j] && !covered[i][j]) return false;
    return true;
}
```

**cpp**

```cpp
bool solve(int n, int m, int k, vector<string>& grid) {
    vector<vector<bool>> isBlack(n, vector<bool>(m));
    vector<vector<int>> upLeft(n, vector<int>(m, 0)), upRight(n, vector<int>(m, 0));

    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) {
            isBlack[i][j] = grid[i][j] == '*';
            if (isBlack[i][j]) {
                upLeft[i][j] = 1 + (i > 0 && j > 0 ? upLeft[i-1][j-1] : 0);
                upRight[i][j] = 1 + (i > 0 && j < m-1 ? upRight[i-1][j+1] : 0);
            }
        }
    }

    vector<vector<bool>> covered(n, vector<bool>(m, false));
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) {
            if (isBlack[i][j]) {
                int maxD = min(upLeft[i][j], upRight[i][j]) - 1;
                if (maxD >= k) {
                    for (int h = 0; h <= maxD; h++) {
                        covered[i-h][j-h] = true;
                        covered[i-h][j+h] = true;
                    }
                }
            }
        }
    }

    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++)
            if (isBlack[i][j] && !covered[i][j]) return false;
    return true;
}
```

---

## Further Optimization (If Possible)

Since computing the diagonal run lengths takes time directly proportional to the grid size, and marking coverage for every maximal tick takes time proportional to the grid size at most, this approach is already efficient given the problem's small guaranteed grid dimensions.

> **Why There Is Only One Real Rule Here**
> 
> Since every cell needs to be examined at least once to determine its diagonal reach, and coverage marking is bounded by the grid size overall, this approach is already close to optimal.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset of candidate ticks) | O(2 to the power of candidate tick count) | Proportional to candidate count and grid size | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy maximal extension with diagonal run DP | O(grid size), roughly O(n times m) per test case | O(grid size) for the diagonal run and coverage tables | The expected and correct approach, directly exploiting that maximal ticks always dominate smaller alternatives. |

---

## Key Takeaways

The core idea is that since ticks may overlap freely, using the maximal achievable tick from every qualifying center always produces the best possible coverage, letting a simple diagonal run length computation followed by a coverage check correctly determine grid validity.

### Common Mistakes

- Forgetting that ticks can overlap, incorrectly attempting an exclusive, non overlapping assignment of cells to ticks.
- Computing the maximum achievable tick size incorrectly, forgetting to subtract 1 from the smaller of the 2 diagonal run lengths.
- Forgetting to check both diagonal directions, up and to the left as well as up and to the right, when computing a cell's maximum reach.
- Only checking whether some cells are covered instead of verifying that every single black cell in the grid has been covered.

### Edge Cases

| Case | Detail |
|---|---|
| Isolated black cells with no black cells above them | Correctly result in a maximum achievable tick size of 0, failing whenever the minimum required size is at least 1. |
| A grid entirely covered in black cells forming a large solid block | Correctly handled, since many valid maximal ticks can be found throughout the block. |
| A minimum tick size larger than the grid's dimensions allow | Correctly results in an invalid determination, since no tick can ever reach that size. |
| An entirely white grid | Correctly results in a valid determination, since there are no black cells that need to be explained. |

### Interview Tips

This problem rewards recognizing that allowing shapes to overlap freely simplifies the problem significantly, since the best strategy becomes using every possible maximal shape rather than searching over exclusive partitions. Clearly explaining why a maximal tick from a given center always dominates any smaller tick from that same center demonstrates strong greedy reasoning about redundant smaller choices.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if ticks were required to be non overlapping instead of freely overlapping, think about how this would turn the problem into a much harder exact cover style problem, no longer solvable by this simple greedy approach.  
>   
> If they say what if the tick shape extended in more than 2 diagonal directions, think about how the diagonal run length computation would need to be extended to cover every additional required direction.  
>   
> If they say can you also count how many distinct ticks are needed, think about how this would require a genuinely different, more careful accounting approach beyond just checking coverage.

### Interview Follow up Questions

- How would this problem change if ticks were required to be non overlapping instead of freely overlapping?
- How would the diagonal run length computation need to change if the tick shape extended in additional directions?
- How would you adapt this approach to also count the minimum number of distinct ticks needed?
- Why does using the maximal tick from a given center always dominate using any smaller tick from that same center?

### Pattern Connections

- Greedy maximal extension, a useful technique whenever overlapping shapes or intervals mean that using the largest valid option from any given position never causes harm.
- Diagonal run length dynamic programming, a foundational technique for efficiently computing how far a diagonal pattern of matching cells extends in grid based problems.
- Union based coverage checking, a broadly applicable technique whenever a problem asks whether a target region can be fully explained by combining multiple allowed shapes.

> **Complexity Summary**
> 
> The greedy maximal extension approach runs in time proportional to the grid size, using space proportional to the grid size for the diagonal run and coverage tables.

---

## Final Summary

- Pattern: greedy maximal extension combined with diagonal run length dynamic programming.
- Core Idea: since ticks may overlap freely, always using the maximal achievable tick from every qualifying center produces the best possible coverage.
- Time: O(grid size), from computing diagonal runs and marking coverage across the grid.
- Space: O(grid size) for the diagonal run and coverage tables.
- Most Important Observation: a maximal tick from a given center always covers a superset of what any smaller tick from that same center would cover.
- Interview Difficulty: intermediate, combining a diagonal dynamic programming computation with a greedy maximal usage insight.
- One line memory trick: for every cell, take the smaller diagonal run minus 1 as its max tick size, and cover everything reachable if it meets the minimum.

---

# Practice in the code editor

## Problem

Casimir has a rectangular piece of paper with a checkered field of size n x m. Initially, all cells of the field are white.

Let (i, j) denote the cell in row i (counted from the top) and column j (counted from the left). The upper left cell is (1, 1) and the lower right cell is (n, m).

Casimir draws ticks of different sizes on the field. A tick of size d (d > 0) with its center in cell (i, j) is drawn as follows:
1. First, the center cell (i, j) is painted black.
2. Then exactly d cells on the top-left diagonal from the center and exactly d cells on the top-right diagonal from the center are also painted black.
3. That is, all cells (i - h, j - h) and (i - h, j + h) for every h between 0 and d are painted. In particular, a tick consists of 2d + 1 black cells.

A tick must fit completely inside the field. An already painted cell remains black if it is painted again, so ticks may overlap.

You are given the final field. Casimir claims that it came about after he drew some (possibly zero) ticks on it, all of size at least k (that is, d >= k for every tick). Determine whether this field can indeed be obtained this way. In the field, '.' is a white cell and '*' is a black cell; every black cell must be covered by at least one tick and every white cell by none.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing n, m and k, followed by n lines, each with a string of m characters '.' or '*'.

Output format: For each test case print YES on its own line if the field can be obtained, otherwise print NO.

## Examples

**Example 1**

```
Input:  t = 8, eight fields as given in the input
Output: NO
YES
YES
YES
NO
NO
NO
NO
```

Case 1 (2 x 3, k = 1, rows "*.*" and "..."): the black cells are in the top row, so neither can be the center of a tick (nothing fits above it), and a cell below that could be a center, (2,2), is white. So NO. Case 2 can be drawn with two ticks of sizes 2 and 3, so YES. Cases 3 and 4 can also be drawn, so YES. Case 5 is the field of case 4 with k = 2; the black cells (4,5) and (5,4) can only be covered by a tick centered at (5,4), and that tick can only have size 1, which is too small, so NO. The remaining fields each contain a black cell that no allowed tick can cover, so NO.

## Constraints

- `1 <= t <= 100`
- `1 <= k <= n <= 10`
- `1 <= m <= 19`
- `Each row has exactly m characters, each . or *`

## Hints

<details><summary>Hint 1</summary>

Ticks can overlap, so consider using the maximal tick from every valid center.

</details>

<details><summary>Hint 2</summary>

Compute diagonal run lengths (up-left and up-right) with simple DP.

</details>

<details><summary>Hint 3</summary>

A cell's max tick size is min(up-left run, up-right run) - 1; mark coverage if it meets k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n, m, k;
        cin >> n >> m >> k;
        vector<string> grid(n);
        for (auto &row : grid) cin >> row;

        // Write your solution here.
    }

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            int m = sc.nextInt();
            int k = sc.nextInt();
            String[] grid = new String[n];
            for (int i = 0; i < n; i++) grid[i] = sc.next();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, m, k = map(int, input().split())
        grid = [input().strip() for _ in range(n)]

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
let idx = 1;
for (let i = 0; i < t; i++) {
  const [n, m, k] = lines[idx++].split(' ').map(Number);
  const grid = lines.slice(idx, idx + n);
  idx += n;

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
8
2 3 1
*.*
...
4 9 2
*.*.*...*
.*.*...*.
..*.*.*..
.....*...
4 4 1
*.*.
****
.**.
....
5 5 1
.....
*...*
.*.*.
..*.*
...*.
5 5 2
.....
*...*
.*.*.
..*.*
...*.
4 7 1
*.....*
.....*.
..*.*..
...*...
3 3 1
***
***
***
3 5 1
*...*
.***.
.**..
```

Expected output:

```
NO
YES
YES
YES
NO
NO
NO
NO
```

