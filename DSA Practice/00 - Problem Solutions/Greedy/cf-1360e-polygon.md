# Polygon

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: greedy, implementation, constructive-algorithms · Category: Greedy

> Determine whether a grid could result from a sequence of row and column cannon shots, using a greedy local validity check comparing every non-border 1 against its immediate right and below neighbors.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1360e-polygon  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1360e-polygon

## Problem Statement

A square grid starts entirely filled with 0. Cannons are placed above every column and to the left of every row. A row cannon shoots a 1 that flies rightward from the very first column until it hits the border or an existing 1, then settles into the cell just before that collision. A column cannon behaves symmetrically, flying downward. Given a final grid of 0s and 1s, determine whether it could have resulted from some sequence of such shots.

![A 1 fired from a row or column cannon flies forward until blocked, settling into the last empty cell before the border or another 1.](../images/cf-1360e-polygon/1786361528917-464323454.png)

*A 1 fired from a row or column cannon flies forward until blocked, settling into the last empty cell before the border or another 1.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a given grid of 0s and 1s could result from some sequence of row and column cannon shots that stop at borders or existing 1s. |
| Input | The grid size and the final grid itself. |
| Output | Whether the given grid is achievable through some valid sequence of shots. |
| Constraints | The total grid area across all test cases stays bounded, allowing a direct per cell check. |
| Requirements | Every 1 in the grid must be explainable as either landing on a border, or being immediately blocked by another 1 at the moment it was placed. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy local validity checking, recognizing that a 1 not on the border must have been blocked by an already existing neighboring 1 at the exact moment it landed, meaning its immediate right or immediate below neighbor must also be 1 in the final grid. |
| Difficulty | Intermediate |
| Tags | Greedy, Implementation, Constructive Algorithms |
| Interview Focus | Recognizing that since 1s only accumulate and never disappear, a non border 1 could only have stopped mid flight if its immediate right neighbor, for a row shot, or immediate below neighbor, for a column shot, was already a 1, and this local per cell check alone determines full grid validity. |

---

## Understand the Problem

Since a shot travels forward until hitting the border or a 1, and settles into the cell immediately before whatever stopped it, a non border cell can only end up as 1 if, at that exact moment, the very next cell in its direction of travel already held a 1. Because cells never revert back to 0 once set, that blocking neighbor being 1 at shot time guarantees it remains 1 in the final grid as well. This means checking whether every non border 1 has an immediate right neighbor or immediate below neighbor that is also 1 in the final grid is both necessary and sufficient for the grid to be achievable.

> **A Simple Way to Picture This**
> 
> Picture every non border 1 needing a direct neighbor, immediately to its right or immediately below, that is also a 1, since that is the only way a flying shot could have been physically blocked right there.

---

## Understand with Examples

### Example: a 2 by 2 grid with only the top left cell set to 1

The top left cell is not on the border, since it is neither in the last row nor the last column. Checking its immediate right neighbor and immediate below neighbor, both are 0 in this grid. Since neither immediate neighbor is 1, no shot could have possibly stopped there, correctly identifying this grid as unachievable.

![A non border 1 lacking both an immediate right neighbor and an immediate below neighbor that are also 1 cannot have been physically produced by any valid shot.](../images/cf-1360e-polygon/1786361532081-608949678.png)

*A non border 1 lacking both an immediate right neighbor and an immediate below neighbor that are also 1 cannot have been physically produced by any valid shot.*

### Example: a 3 by 3 grid with 1s at the top left and bottom left, but 0 everywhere else in the first column

The top left cell has an immediate right neighbor and an immediate below neighbor, both 0, so it lacks any valid immediate support and is unachievable, even though there technically is a 1 further down the same column. This distinction matters, since only an immediate neighbor, not merely some 1 anywhere further along the row or column, could have physically blocked the shot at that exact cell.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a 1 landing exactly on the border, either the last row or the last column, is always trivially valid, since it could simply have flown all the way to the edge.  
>   
> Observation 2: a 1 landing elsewhere must have been blocked by an existing 1 immediately ahead in its direction of travel at that exact moment.  
>   
> Observation 3: since 1s never disappear, that immediate blocking neighbor being 1 at shot time guarantees it remains 1 in the final grid too.  
>   
> Observation 4: checking only the immediate right neighbor, for a potential row shot, and the immediate below neighbor, for a potential column shot, correctly captures every way a non border cell could have been validly placed.  
>   
> Observation 5: since each cell's validity depends only on its own immediate neighbors, checking every cell independently and requiring all of them to pass correctly determines whether the entire grid is achievable.

![Checking only the immediate right and immediate below neighbor for every non border 1 correctly and completely determines grid validity.](../images/cf-1360e-polygon/1786361533909-532752992.png)

*Checking only the immediate right and immediate below neighbor for every non border 1 correctly and completely determines grid validity.*

This turns the problem into a simple per cell check across the entire grid, comparing each non border 1 against its 2 immediate neighbors.

---

## Brute Force Solution

A brute force approach might try to actually simulate every possible sequence of cannon shots, exploring every reachable grid configuration through repeated shots, and checking whether the target grid ever appears among them.

### Step by step algorithm

- Starting from an entirely empty grid, try firing every possible row cannon and every possible column cannon.
- For each resulting new grid configuration, check whether it matches the target grid.
- If not, continue exploring further shots from this new configuration, avoiding revisiting any configuration already seen.
- Report success only if the target grid is ever reached through this exploration.

![Simulating every possible sequence of cannon shots explores far more configurations than necessary given the underlying local structure.](../images/cf-1360e-polygon/1786361535655-813198835.png)

*Simulating every possible sequence of cannon shots explores far more configurations than necessary given the underlying local structure.*

**python**

```python
def brute_force(n, target):
    from collections import deque

    def fire_row(grid, i):
        pos = -1
        for col in range(n):
            if grid[i][col] == 1:
                break
            pos = col
        if pos == -1:
            return None
        new_grid = [row[:] for row in grid]
        new_grid[i][pos] = 1
        return new_grid

    def fire_col(grid, j):
        pos = -1
        for row in range(n):
            if grid[row][j] == 1:
                break
            pos = row
        if pos == -1:
            return None
        new_grid = [row[:] for row in grid]
        new_grid[pos][j] = 1
        return new_grid

    start = tuple(tuple([0] * n) for _ in range(n))
    target_tuple = tuple(tuple(row) for row in target)
    seen = {start}
    queue = deque([start])

    while queue:
        current = queue.popleft()
        if current == target_tuple:
            return True
        grid = [list(row) for row in current]
        for i in range(n):
            ng = fire_row(grid, i)
            if ng:
                t = tuple(tuple(r) for r in ng)
                if t not in seen:
                    seen.add(t)
                    queue.append(t)
        for j in range(n):
            ng = fire_col(grid, j)
            if ng:
                t = tuple(tuple(r) for r in ng)
                if t not in seen:
                    seen.add(t)
                    queue.append(t)

    return False
```

**java**

```java
static boolean bruteForce(int n, int[][] target) {
    // Simulate every possible sequence of row and column shots,
    // exploring every reachable configuration via breadth first search.
    // Omitted here for brevity, explores far more than necessary.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(int n, vector<vector<int>>& target) {
    // Simulate every possible sequence of row and column shots,
    // exploring every reachable configuration via breadth first search.
    // Omitted here for brevity, explores far more than necessary.
    return false;
}
```

### Why the code is written this way

- Every possible shot from every reachable configuration is explored directly, guaranteeing the target is found if it is truly reachable.
- Tracking already seen configurations avoids redundant repeated exploration.
- This approach works correctly but explores an enormous number of intermediate configurations, growing far too slow for anything beyond tiny grids.

---

## Analyze the Brute Force

The number of distinct reachable grid configurations grows extremely quickly as the grid size increases, since every combination of accumulated shots represents a potentially distinct state, making this brute force approach impractical well before reaching even modestly sized grids.

> **Time and Space Complexity**
> 
> Time: grows explosively with grid size, from exploring an enormous number of reachable configurations.  
> Space: proportional to the number of distinct configurations discovered during the search.

This motivates the direct local validity check, which determines achievability using only immediate neighbor comparisons rather than simulating any actual sequence of shots.

---

## Optimize the Solution

Scan every cell in the grid. For every cell holding a 1 that is not in the last row or last column, verify that either its immediate right neighbor or its immediate below neighbor also holds a 1. If every such cell passes this check, the grid is achievable.

- Iterate over every cell in the grid.
- Skip any cell holding a 0, since only 1s need justification.
- Skip any cell in the last row or last column, since border cells are always trivially valid.
- For every remaining 1, check whether its immediate right neighbor or its immediate below neighbor is also a 1.
- If any such cell fails this check, immediately report the grid as unachievable. Otherwise, report it as achievable.

---

## Optimized Solution

### Dry run for a 2 by 2 grid with a 1 only at the top left cell

The top left cell holds a 1 and is not in the last row or last column. Checking its immediate right neighbor, it is 0. Checking its immediate below neighbor, it is also 0. Since neither immediate neighbor is 1, this cell fails the validity check, correctly identifying the entire grid as unachievable, matching the explanation given directly in the problem statement.

### Why This Works

Since a shot only stops mid flight because it was physically blocked by an existing 1 immediately ahead of it, and since 1s never disappear once placed, checking a non border 1's immediate right and immediate below neighbors in the FINAL grid exactly captures whether such a blocking 1 could have existed at shot time. If neither immediate neighbor is 1, no valid shot direction could ever have produced that cell, regardless of shot ordering, making the check both necessary and sufficient, and entirely independent for every individual cell.

![Every non border 1 requiring an immediate right or immediate below neighbor also being 1 correctly and completely determines whether the entire grid is achievable.](../images/cf-1360e-polygon/1786361537338-439533123.png)

*Every non border 1 requiring an immediate right or immediate below neighbor also being 1 correctly and completely determines whether the entire grid is achievable.*

### Code walkthrough

**python**

```python
def solve(n, grid):
    for i in range(n):
        for j in range(n):
            if grid[i][j] == 1 and i != n - 1 and j != n - 1:
                right_ok = grid[i][j + 1] == 1
                below_ok = grid[i + 1][j] == 1
                if not right_ok and not below_ok:
                    return False
    return True
```

**java**

```java
static boolean solve(int n, int[][] grid) {
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            if (grid[i][j] == 1 && i != n - 1 && j != n - 1) {
                boolean rightOk = grid[i][j + 1] == 1;
                boolean belowOk = grid[i + 1][j] == 1;
                if (!rightOk && !belowOk) return false;
            }
        }
    }
    return true;
}
```

**cpp**

```cpp
bool solve(int n, vector<vector<int>>& grid) {
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            if (grid[i][j] == 1 && i != n - 1 && j != n - 1) {
                bool rightOk = grid[i][j + 1] == 1;
                bool belowOk = grid[i + 1][j] == 1;
                if (!rightOk && !belowOk) return false;
            }
        }
    }
    return true;
}
```

---

## Further Optimization (If Possible)

Since every cell is examined exactly once, and each check only involves comparing against 2 fixed neighboring cells, this approach already runs in time directly proportional to the grid size, with no further meaningful optimization possible.

> **Why There Is Only One Real Rule Here**
> 
> Since every cell must be examined at least once to verify the grid, and this single pass already does exactly that with constant work per cell, no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every possible shot sequence) | Grows explosively with grid size | Proportional to the number of discovered configurations | Only useful for understanding the problem on tiny grids, never acceptable in an interview at real problem scale. |
| Greedy local immediate neighbor check | O(grid area) | O(1) additional space | The expected and correct approach, directly exploiting that only immediate neighbors matter for validity. |

---

## Key Takeaways

The core idea is that a non border 1 could only have been physically blocked by an already existing immediate neighbor, either directly to its right or directly below, making a simple per cell local check both necessary and sufficient for determining whether an entire grid is achievable.

### Common Mistakes

- Checking whether any 1 exists anywhere further along the row or column, instead of specifically the immediate neighboring cell.
- Forgetting to treat cells in the last row or last column as automatically valid, since they can always be reached by flying straight to the border.
- Attempting to simulate actual shot sequences instead of recognizing the simpler direct local validity check.
- Checking neighbors in the wrong direction, such as the immediate left or immediate above instead of immediate right and immediate below.

### Edge Cases

| Case | Detail |
|---|---|
| A grid consisting entirely of 0s | Correctly results in a valid determination, since no cell needs any justification. |
| A 1 by 1 grid | Correctly results in a valid determination automatically, since the single cell is always both the last row and last column. |
| A 1 located at the very last row or last column but not the corner | Correctly treated as automatically valid due to being a border cell. |
| A grid where every non border 1 has valid immediate support | Correctly results in a valid determination after checking every cell. |

### Interview Tips

This problem rewards recognizing that a seemingly complex simulation based question reduces to an extremely simple local check once the mechanics of the shooting process are carefully analyzed. Clearly explaining why only the immediate neighboring cell matters, not any cell further along, demonstrates precise reasoning about the exact physical blocking condition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if shots could also be fired from the bottom or the right side, think about how the immediate neighbor check would need to be extended to consider all 4 possible directions instead of just 2.  
>   
> If they say what if you also needed to reconstruct an actual valid sequence of shots, think about how processing cells in a specific order, such as from the border inward, could construct 1 explicitly.  
>   
> If they say can you prove why the immediate neighbor condition is both necessary and sufficient, think through why sufficiency follows from being able to always place blocking cells before the cells they support, working inward from the border.

### Interview Follow up Questions

- How would this approach need to change if shots could also be fired from the bottom or the right side of the grid?
- How would you reconstruct an actual valid sequence of shots that produces the given grid?
- Can you prove why the immediate neighbor condition is both necessary and sufficient for achievability?
- How would the approach change if cannons could fire in a diagonal direction instead of purely horizontal or vertical?

### Pattern Connections

- Greedy local validity checking, a broadly useful technique whenever a construction process implies a simple, purely local necessary and sufficient condition on the final configuration.
- Recognizing monotonic, irreversible state changes, a key insight for determining that only immediate blocking neighbors, not distant ones, matter for validity.
- Reducing a simulation based question to a direct structural check, a valuable skill for avoiding unnecessary computational complexity in grid based problems.

> **Complexity Summary**
> 
> The greedy local immediate neighbor check runs in O(grid area) time, examining each cell exactly once, using O(1) additional space beyond the input grid.

---

## Final Summary

- Pattern: greedy local validity checking using immediate neighbor comparisons.
- Core Idea: a non border 1 must have an immediate right or immediate below neighbor that is also 1, since that is the only way it could have been physically blocked.
- Time: O(grid area), from a single pass examining every cell exactly once.
- Space: O(1) additional space beyond the input grid itself.
- Most Important Observation: only the immediate neighboring cell matters for validity, not any cell further along the row or column.
- Interview Difficulty: intermediate, rewarding careful analysis of the exact physical blocking mechanism.
- One line memory trick: every non border 1 needs a 1 directly to its right or directly below it.

---

# Practice in the code editor

## Problem

A polygon is a square matrix with side n, initially filled with the character 0.

Cannons were placed above each cell of the first row and to the left of each cell of the first column, so exactly 2n cannons were placed. Cannons shoot the character 1. At any moment of time no more than one cannon is shooting.

When a 1 flies out of a cannon, it flies forward in the direction of the shot until it collides with the polygon border or with another 1. Then it takes the cell in which it was before the collision and stays there. More formally:
- if a cannon stands in row i, to the left of the first column, and shoots a 1, the 1 starts its flight from cell (i, 1) and ends in some cell (i, j);
- if a cannon stands in column j, above the first row, and shoots a 1, the 1 starts its flight from cell (1, j) and ends in some cell (i, j).

Each cannon can shoot any number of times, in any order. You are given a final matrix of 0s and 1s. Determine whether there is a sequence of shots that produces exactly this matrix.

Input format: the first line contains an integer t, the number of test cases. Each test case starts with a line containing n, followed by n lines, each a string of n characters 0 or 1.

Output format: for each test case print one line containing YES if the matrix can be obtained, and NO otherwise.

## Examples

**Example 1**

```
Input:  t = 3, matrices = [["10","00"], ["11","11"], ["0010","0011","0000","0000"]]
Output: NO
YES
YES
```

Test 1: the 1 in cell (1,1) is not on the right or bottom border and has 0 both to its right and below it, so no shot could have stopped there: NO. Test 2: fill the bottom row and the right column first, then the remaining cell: YES. Test 3: every 1 lies on the border or has a 1 to its right or below it, so the matrix can be built: YES.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 50`
- `Each matrix consists only of the characters 0 and 1`
- `The total area of all matrices does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

A 1 on the last row or last column is always automatically valid.

</details>

<details><summary>Hint 2</summary>

A non-border 1 needs its immediate right or immediate below neighbor to also be 1.

</details>

<details><summary>Hint 3</summary>

This is because 1s never disappear, so the blocking neighbor at shot-time is still 1 in the final grid.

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
        int n;
        cin >> n;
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
        n = int(input())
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
  const n = parseInt(lines[idx++]);
  const grid = lines.slice(idx, idx + n);
  idx += n;

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
3
2
10
00
2
11
11
4
0010
0011
0000
0000
```

Expected output:

```
NO
YES
YES
```

