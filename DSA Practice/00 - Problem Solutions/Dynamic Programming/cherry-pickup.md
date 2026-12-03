# Cherry Pickup

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: dynamic programming, grid dp, matrix · Category: Dynamic Programming

> Brute force to optimized: trying every path there and planning the best way back versus a dynamic programming walk of two people that move together along the diagonals.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cherry-pickup  
Code editor: https://algorithmxlr8.io/solve-dsa/cherry-pickup

## 1. Problem Statement

**Problem Summary:** An n x n grid has empty cells, cherries and thorns. Walk from the top left corner to the bottom right corner moving right or down, then walk back moving left or up, never stepping on a thorn. Every cherry on the way is picked once. Return the most cherries the round trip can collect, or 0 if the bottom right corner cannot be reached.

| Aspect | Detail |
|---|---|
| Input | An n x n grid of -1, 0 and 1 with 1 <= n <= 50 |
| Output | The maximum number of cherries over both trips, or 0 if there is no path |
| Key Insight | The return trip is a second forward path, and two walkers that move in step can only meet at the same time, so the state is (step, row of walker 1, row of walker 2) |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Paths in a grid that move only right or down | Grid dynamic programming |
| Two trips that share a resource that can be used once | Walk both paths at the same time in one DP state |
| n up to 50 | An O(n^3) DP is about 250000 states, easily fast enough |

---

## 3. Understand the Problem

The trip back moves left or up, so reading it backwards gives a second trip from (0, 0) to (n - 1, n - 1) moving right or down. The question becomes: choose two such paths that avoid thorns and collect as many different cherry cells as possible, counting a cell that both paths use only once. Choosing them one after the other does not work, because the first path can grab cherries in a way that leaves the second path nothing good. Instead move both walkers one step at a time together. After t steps each of them is on the diagonal r + c = t, and two walkers can only stand on the same cell when they reach it at the same step.

> **Analogy: Two Friends Picking Fruit Together**
> 
> Instead of one person walking an orchard twice, send two friends in at the same moment. Every minute each friend takes one step right or down. Because they started together and step together, they are always the same number of steps from the gate. If they ever stand under the same tree, they are there at the same minute, so they only pick it once. Planning both friends together lets them split the good rows between them instead of one of them taking everything greedily.

---

## 4. Understand with Examples

### Example: grid = [[0,1,-1],[1,0,-1],[1,1,1]]

The first trip goes down, down, right, right and picks the 4 cherries at (1,0), (2,0), (2,1) and (2,2). The way back can go left, up, up, left and pick the remaining cherry at (0,1). Seen as two forward walkers: one takes the left column and the bottom row, the other goes right to (0,1), then down through (1,1) and meets the first at (2,1). Together they cover 5 cherries.

### Example: grid = [[1,1,-1],[1,-1,1],[-1,1,1]]

From (0, 0) the walker can reach (0, 1) and (1, 0), but every next step hits a thorn or leaves the grid. The bottom right corner is unreachable, so the answer is 0 even though the grid has cherries.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Reversing the way back gives a second path that also moves right or down, so the problem is two paths from (0, 0) to (n - 1, n - 1).  
>   
> Observation 2: If both walkers start together and take one step each per turn, after t steps both satisfy r + c = t, so the column of each follows from its row.  
>   
> Observation 3: A cell on diagonal t can only be visited at step t, so the two walkers share a cell only when r1 == r2 at the same step, which is the only overlap to correct for.

So the state is (t, r1, r2), there are four ways to arrive at it (each walker came from above or from the left), and the answer is the value of the state where both stand on (n - 1, n - 1).

---

## 6. Brute Force Solution

Follow the rules literally. Use backtracking to try every first trip from (0, 0) to (n - 1, n - 1) that avoids thorns, picking up the cherries on it and setting those cells to 0. When the first trip reaches the corner, compute the best way back on the changed grid with a simple single path DP (the best way back is the best right or down path read backwards). Keep the best total, and restore the cherries when backtracking.

**python**

```python
def cherry_pickup(grid):
    n = len(grid)
    neg = float("-inf")

    def best_single():
        dp = [[neg] * n for _ in range(n)]
        for r in range(n):
            for c in range(n):
                if grid[r][c] == -1:
                    continue
                if r == 0 and c == 0:
                    dp[r][c] = grid[r][c]
                    continue
                prev = max(dp[r - 1][c] if r > 0 else neg, dp[r][c - 1] if c > 0 else neg)
                if prev != neg:
                    dp[r][c] = prev + grid[r][c]
        return dp[n - 1][n - 1]

    best = [0]

    def walk(r, c, picked):
        if grid[r][c] == -1:
            return
        cherry = grid[r][c]
        grid[r][c] = 0
        picked += cherry
        if r == n - 1 and c == n - 1:
            best[0] = max(best[0], picked + best_single())
        else:
            if r + 1 < n:
                walk(r + 1, c, picked)
            if c + 1 < n:
                walk(r, c + 1, picked)
        grid[r][c] = cherry

    walk(0, 0, 0)
    return best[0]
```

**java**

```java
class Solution {
    private int n;
    private int best;
    private int[][] grid;

    private int bestSingle() {
        int neg = Integer.MIN_VALUE / 2;
        int[][] dp = new int[n][n];
        for (int r = 0; r < n; r++) {
            for (int c = 0; c < n; c++) {
                dp[r][c] = neg;
                if (grid[r][c] == -1) continue;
                if (r == 0 && c == 0) {
                    dp[r][c] = grid[r][c];
                    continue;
                }
                int prev = neg;
                if (r > 0) prev = Math.max(prev, dp[r - 1][c]);
                if (c > 0) prev = Math.max(prev, dp[r][c - 1]);
                if (prev >= 0) dp[r][c] = prev + grid[r][c];
            }
        }
        return dp[n - 1][n - 1];
    }

    private void walk(int r, int c, int picked) {
        if (grid[r][c] == -1) return;
        int cherry = grid[r][c];
        grid[r][c] = 0;
        picked += cherry;
        if (r == n - 1 && c == n - 1) {
            best = Math.max(best, picked + bestSingle());
        } else {
            if (r + 1 < n) walk(r + 1, c, picked);
            if (c + 1 < n) walk(r, c + 1, picked);
        }
        grid[r][c] = cherry;
    }

    public int cherryPickup(int[][] grid) {
        this.grid = grid;
        this.n = grid.length;
        this.best = 0;
        walk(0, 0, 0);
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int n = 0;
    int best = 0;

    int bestSingle(vector<vector<int>>& grid) {
        const int NEG = INT_MIN / 2;
        vector<vector<int>> dp(n, vector<int>(n, NEG));
        for (int r = 0; r < n; r++) {
            for (int c = 0; c < n; c++) {
                if (grid[r][c] == -1) continue;
                if (r == 0 && c == 0) {
                    dp[r][c] = grid[r][c];
                    continue;
                }
                int prev = NEG;
                if (r > 0) prev = max(prev, dp[r - 1][c]);
                if (c > 0) prev = max(prev, dp[r][c - 1]);
                if (prev >= 0) dp[r][c] = prev + grid[r][c];
            }
        }
        return dp[n - 1][n - 1];
    }

    void walk(vector<vector<int>>& grid, int r, int c, int picked) {
        if (grid[r][c] == -1) return;
        int cherry = grid[r][c];
        grid[r][c] = 0;
        picked += cherry;
        if (r == n - 1 && c == n - 1) {
            best = max(best, picked + bestSingle(grid));
        } else {
            if (r + 1 < n) walk(grid, r + 1, c, picked);
            if (c + 1 < n) walk(grid, r, c + 1, picked);
        }
        grid[r][c] = cherry;
    }
public:
    int cherryPickup(vector<vector<int>>& grid) {
        n = grid.size();
        best = 0;
        walk(grid, 0, 0, 0);
        return best;
    }
};
```

### Why the code is written this way

- Backtracking with one move down and one move right lists every first trip exactly once, and a thorn ends the branch at once.
- Setting the picked cells to 0 before planning the way back models the rule that a cherry can only be picked once.
- For a fixed first trip, the best way back is a single path problem, which a plain grid DP solves exactly. The first trip itself, read backwards, is always a valid way back, so the result is never negative.
- Restoring the cherry after each branch keeps the grid correct for the next first trip.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(C(2n - 2, n - 1) * n^2): there can be that many first trips, and each one runs an O(n^2) DP for the way back.  
> **Space:** O(n^2) for the DP table plus O(n) for the recursion.

**Limitation:** for n = 50 the number of right or down paths is C(98, 49), about 2.5 * 10^28, so trying them one by one is hopeless. It also repeats the same work: two first trips that end in the same way only differ in which cells they emptied, yet each is solved from scratch.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Stop planning the trips one after the other. Read the way back in reverse so both trips go from (0, 0) to (n - 1, n - 1), and move both walkers one step at a time. After t steps walker 1 is at (r1, t - r1) and walker 2 at (r2, t - r2), so dp[t][r1][r2] = the most cherries the two partial paths can hold. Each walker arrived either from above or from the left, which gives four previous states: dp[t - 1][r1][r2], dp[t - 1][r1 - 1][r2], dp[t - 1][r1][r2 - 1] and dp[t - 1][r1 - 1][r2 - 1]. Take the best of them, then add grid[r1][c1] plus grid[r2][c2], but only one of the two when r1 == r2, because then both walkers stand on the same cell. A state whose cell is a thorn, or that has no reachable previous state, stays at minus infinity. The answer is dp[2n - 2][n - 1][n - 1], or 0 if that state is unreachable. Each layer t only reads layer t - 1, so two n x n tables are enough.

Walking both trips at the same time turns an exponential search into an O(n^3) DP, because two walkers in step can only meet at the same moment and the overlap becomes a simple r1 == r2 check.

---

## 9. Optimized Solution

### Dry run for grid = [[0,1,-1],[1,0,-1],[1,1,1]]

| Step t | Cells on diagonal r + c = t | Reachable states (r1, r2): cherries | What happens |
|---|---|---|---|
| 0 | (0,0) = 0 | (0,0): 0 | Both walkers start on the empty corner. |
| 1 | (0,1) = 1, (1,0) = 1 | (0,0): 1, (0,1): 2, (1,1): 1 | Splitting up (r1 = 0, r2 = 1) collects both cherries. |
| 2 | (0,2) = thorn, (1,1) = 0, (2,0) = 1 | (1,1): 2, (1,2): 3, (2,2): 2 | Row 0 is blocked by the thorn. Best is one walker at (1,1) and one at (2,0). |
| 3 | (1,2) = thorn, (2,1) = 1 | (2,2): 4 | Only (2,1) is open, so both walkers meet there: best previous 3 plus the cherry once. |
| 4 | (2,2) = 1 | (2,2): 5 | Both reach the corner and pick its cherry once. Answer 5. |

**python**

```python
def cherry_pickup(grid):
    n = len(grid)
    neg = float("-inf")
    dp = [[neg] * n for _ in range(n)]
    dp[0][0] = grid[0][0]
    for t in range(1, 2 * n - 1):
        nxt = [[neg] * n for _ in range(n)]
        lo, hi = max(0, t - n + 1), min(n - 1, t)
        for r1 in range(lo, hi + 1):
            c1 = t - r1
            if grid[r1][c1] == -1:
                continue
            for r2 in range(lo, hi + 1):
                c2 = t - r2
                if grid[r2][c2] == -1:
                    continue
                best = dp[r1][r2]
                if r1 > 0:
                    best = max(best, dp[r1 - 1][r2])
                if r2 > 0:
                    best = max(best, dp[r1][r2 - 1])
                if r1 > 0 and r2 > 0:
                    best = max(best, dp[r1 - 1][r2 - 1])
                if best == neg:
                    continue
                gain = grid[r1][c1]
                if r1 != r2:
                    gain += grid[r2][c2]
                nxt[r1][r2] = best + gain
        dp = nxt
    return max(0, dp[n - 1][n - 1])
```

**java**

```java
import java.util.*;

class Solution {
    public int cherryPickup(int[][] grid) {
        int n = grid.length;
        int neg = Integer.MIN_VALUE / 2;
        int[][] dp = new int[n][n];
        for (int[] row : dp) Arrays.fill(row, neg);
        dp[0][0] = grid[0][0];
        for (int t = 1; t <= 2 * n - 2; t++) {
            int[][] next = new int[n][n];
            for (int[] row : next) Arrays.fill(row, neg);
            int lo = Math.max(0, t - n + 1);
            int hi = Math.min(n - 1, t);
            for (int r1 = lo; r1 <= hi; r1++) {
                int c1 = t - r1;
                if (grid[r1][c1] == -1) continue;
                for (int r2 = lo; r2 <= hi; r2++) {
                    int c2 = t - r2;
                    if (grid[r2][c2] == -1) continue;
                    int best = dp[r1][r2];
                    if (r1 > 0) best = Math.max(best, dp[r1 - 1][r2]);
                    if (r2 > 0) best = Math.max(best, dp[r1][r2 - 1]);
                    if (r1 > 0 && r2 > 0) best = Math.max(best, dp[r1 - 1][r2 - 1]);
                    if (best < 0) continue;
                    int gain = grid[r1][c1];
                    if (r1 != r2) gain += grid[r2][c2];
                    next[r1][r2] = best + gain;
                }
            }
            dp = next;
        }
        return Math.max(0, dp[n - 1][n - 1]);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int cherryPickup(vector<vector<int>>& grid) {
        int n = grid.size();
        const int NEG = INT_MIN / 2;
        vector<vector<int>> dp(n, vector<int>(n, NEG));
        dp[0][0] = grid[0][0];
        for (int t = 1; t <= 2 * n - 2; t++) {
            vector<vector<int>> next(n, vector<int>(n, NEG));
            int lo = max(0, t - n + 1);
            int hi = min(n - 1, t);
            for (int r1 = lo; r1 <= hi; r1++) {
                int c1 = t - r1;
                if (grid[r1][c1] == -1) continue;
                for (int r2 = lo; r2 <= hi; r2++) {
                    int c2 = t - r2;
                    if (grid[r2][c2] == -1) continue;
                    int best = dp[r1][r2];
                    if (r1 > 0) best = max(best, dp[r1 - 1][r2]);
                    if (r2 > 0) best = max(best, dp[r1][r2 - 1]);
                    if (r1 > 0 && r2 > 0) best = max(best, dp[r1 - 1][r2 - 1]);
                    if (best < 0) continue;
                    int gain = grid[r1][c1];
                    if (r1 != r2) gain += grid[r2][c2];
                    next[r1][r2] = best + gain;
                }
            }
            dp = move(next);
        }
        return max(0, dp[n - 1][n - 1]);
    }
};
```

### Why This Works

Any round trip is a pair of right or down paths from (0, 0) to (n - 1, n - 1), and the cherries collected are the cherry cells covered by at least one of them. Cell (r, c) can only be the (r + c)th step of a path, so the two paths can only share a cell at the same step t, where their rows are equal. Moving both walkers in step therefore visits every pair of paths, and adding grid[r1][c1] plus grid[r2][c2] only when r1 != r2 counts every covered cell exactly once. The value of a state only depends on the cells already behind both walkers, and each walker came from above or from the left, so the four previous states cover every way to arrive and the best of them is the best way to reach the state. Thorns and unreachable states stay at minus infinity, which is why the final answer is clamped to 0.

> **Time and Space Complexity**
> 
> **Time:** O(n^3): 2n - 1 steps, each with at most n * n pairs of rows.  
> **Space:** O(n^2) for the two layers of the table.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Every first trip plus best way back | O(C(2n - 2, n - 1) * n^2) | O(n^2) | Only to explain the rules, exponential. |
| Best trip, then best way back (greedy) | O(n^2) | O(n^2) | Wrong: the first trip can ruin the second one. |
| Two walkers in step DP | O(n^3) | O(n^2) | Recommended: the expected interview answer. |

---

## 11. Key Takeaways

When two paths through a grid share something that can only be used once, do not plan them one after the other. Walk them at the same time with a state that holds both positions, and use the step count to drop one coordinate of each walker.

### Common Mistakes

- Taking the best single path, removing its cherries and then taking the best path again. The greedy first trip can leave the second trip far less than a joint plan.
- Adding the cherry twice when both walkers stand on the same cell.
- Returning minus infinity, or a negative value, when the corner is unreachable instead of 0.
- Forgetting that a thorn cell must make the whole state invalid, not just add 0.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | The single cell is both start and end, so the answer is its value, 0 or 1. |
| No path to the corner | 0, even if the grid holds cherries. |
| The only open path is a single corridor | Both walkers must use it, so every cherry on it is counted once. |
| Grid full of cherries with n >= 2 | Two paths can cover at most 4n - 4 different cells, and they can reach that, so the answer is 4n - 4. |

### Interview Tips

Start by saying that the way back read in reverse is just another forward path, then explain why two walkers moving in step can only meet at the same moment. Once the interviewer accepts the state (t, r1, r2), the four transitions and the r1 == r2 check are short and easy to justify.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer asks for **"two robots that start at the two top corners and move down one row per step"**, think: that is Cherry Pickup II, where the step is the row and the state is (row, col1, col2) with nine transitions per state.

### Interview Follow-up Questions

- How would you solve Cherry Pickup II, where two robots start at the top left and top right corners and both move one row down per step?
- How would you recover the two actual paths, not just the count?
- What changes if three trips were allowed?

### Pattern Connections

- Cherry Pickup II (two walkers moving in step, one row at a time).
- Unique Paths II (single path grid DP with obstacles).
- Minimum Path Sum (the single trip version of choosing the best right or down path).

> **Complexity Summary**
> 
> Trying every first trip and then the best way back is exponential; walking both trips together over the diagonals is O(n^3) time and O(n^2) space.

---

## 12. Final Summary

- **Pattern:** two walkers in one DP state.
- **State:** step t and the rows r1, r2; columns are t - r1 and t - r2.
- **Rule:** best of four previous states, count a shared cell once.
- **Time:** O(n^3); **Space:** O(n^2).

---

# Practice in the code editor

## Problem

You are given an n x n grid representing a field of cherries, each cell is one of three possible integers.

- 0 means the cell is empty, so you can pass through,
- 1 means the cell contains a cherry that you can pick up and pass through, or
- -1 means the cell contains a thorn that blocks your way.

Return the maximum number of cherries you can collect by following the rules below:

- Starting at the position (0, 0) and reaching (n - 1, n - 1) by moving right or down through valid path cells (cells with value 0 or 1).
- After reaching (n - 1, n - 1), returning to (0, 0) by moving left or up through valid path cells.
- When passing through a path cell containing a cherry, you pick it up, and the cell becomes an empty cell 0.
- If there is no valid path between (0, 0) and (n - 1, n - 1), then no cherries can be collected.

A cherry is picked at most once: if the way back passes through a cell that the way there already emptied, nothing more is collected there. The two trips are chosen together, so the best answer is not always the best single trip followed by the best return trip.

Input format: the first line has the number of rows and the number of columns, both equal to n. Each of the next n lines holds one row of the grid as n values (-1, 0 or 1) separated by spaces.

Output format: a single integer, the maximum number of cherries that can be collected, or 0 when (n - 1, n - 1) cannot be reached.

## Examples

**Example 1**

```
Input:  grid = [[0,1,-1],[1,0,-1],[1,1,1]]
Output: 5
```

The player started at (0, 0) and went down, down, right right to reach (2, 2). 4 cherries were picked up during this single trip, and the matrix becomes [[0,1,-1],[0,0,-1],[0,0,0]]. Then, the player went left, up, up, left to return home, picking up one more cherry. The total number of cherries picked up is 5, and this is the maximum possible.
**Example 2**

```
Input:  grid = [[1,1,-1],[1,-1,1],[-1,1,1]]
Output: 0
```

There is no valid path from (0, 0) to (2, 2), so no cherries can be collected.

## Constraints

- `n == grid.length`
- `n == grid[i].length`
- `1 <= n <= 50`
- `grid[i][j] is -1, 0, or 1.`
- `grid[0][0] != -1`
- `grid[n - 1][n - 1] != -1`

## Hints

<details><summary>Hint 1</summary>

Taking the best path there and then the best path back on what is left can lose cherries. The two trips have to be planned together.

</details>

<details><summary>Hint 2</summary>

A trip back from (n - 1, n - 1) to (0, 0) moving left or up is a trip from (0, 0) to (n - 1, n - 1) moving right or down, read backwards. So imagine two people walking from (0, 0) at the same time.

</details>

<details><summary>Hint 3</summary>

After t steps both walkers stand on the diagonal r + c = t, so the state (t, r1, r2) describes both of them. They can only share a cell at the same step, which is exactly when r1 == r2, and then the cherry is counted once.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 3
0 1 -1
1 0 -1
1 1 1
```

Expected output:

```
5
```
**Test 2**

Input:

```
3 3
1 1 -1
1 -1 1
-1 1 1
```

Expected output:

```
0
```

