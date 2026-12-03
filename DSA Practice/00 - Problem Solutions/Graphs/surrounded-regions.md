# Surrounded Regions

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: graphs, dfs, bfs, matrix · Category: Graphs

> Searching outward from every O individually versus a single combined search inward from the border.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/surrounded-regions  
Code editor: https://algorithmxlr8.io/solve-dsa/surrounded-regions

## 1. Problem Statement

**Problem Summary:** Given an m by n grid containing the characters X and O, capture every region of O that is completely surrounded by X, by flipping every O in such a region into an X. A region is surrounded only if none of its cells touch the border of the grid.

![](../images/surrounded-regions/1786175211149-942784458.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | board, a 2D grid of characters X and O. |
| Output | The same grid, modified in place, with every fully surrounded O region flipped to X. |
| Constraint | Any O connected, directly or indirectly, to a border cell must be left unchanged, no matter how far it extends into the grid. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Search from the border inward, marking safe cells first, the reverse direction of what seems natural at first glance. |
| Difficulty | Intermediate |
| Tags | Graphs, Depth First Search, Breadth First Search, Matrix |
| Interview Focus | Realising that instead of checking every O to see if it is trapped, it is far easier to find every O that is definitely safe, connected to the border, and flip everything else. |

---

## 3. Understand the Problem

An O region only survives if some part of it touches the border of the grid, since that connection to the border is what makes it not fully surrounded. Every other O region gets flipped.

> **Imagine a field with puddles of water, where water can only drain away if a puddle is connected, directly or through neighbouring puddles, to a drain sitting somewhere along the outer edge of the field. Any puddle with no path at all to an edge drain stays trapped and gets removed, while any puddle connected to an edge drain remains exactly as it is.**
> 
> Analogy: Water Draining Only From The Edges Of A Field

![](../images/surrounded-regions/1786175211815-846259408.png)

*Only O regions with no connection at all to the border get flipped*

---

## 4. Understand with Examples

### Example: a grid with an O region fully enclosed by X in the middle, and a separate O region touching the border

| Step | Result |
|---|---|
| The enclosed region has no connection to the border | flipped to X |
| The border touching region stays connected | remains O |

### Example: a grid that is entirely X, with no O at all

| Step | Result |
|---|---|
| No O exists anywhere | the grid stays exactly the same |

### Edge case: an O sitting directly on a corner of the grid

A corner cell is still considered part of the border, so any O region touching it is automatically safe and never gets flipped.

---

## 5. How Should We Think?

Checking every O individually to see if it can escape to the border works, but it repeats a lot of searching across overlapping regions. Flipping the direction of the search removes this repetition.

> 💡 **How Should We Think?**
> 
> Observation 1: An O region is safe from flipping if and only if it is connected, through neighbouring O cells, to at least one O sitting on the border of the grid.  
>   
> Observation 2: Instead of asking each O individually whether it can reach the border, a single combined search can start from every border O at once and mark every O reachable from them as safe.  
>   
> Observation 3: Once this marking search finishes, any O that was never marked safe must be completely disconnected from the border, meaning it is exactly the kind of region the problem asks to flip.  
>   
> Observation 4: A final single pass over the grid can then flip every unmarked O to X, and restore every marked safe cell back to O if a temporary marker was used to track safety.

![](../images/surrounded-regions/1786175212467-118663575.png)

*Search outward from the border first, everything reached is safe, everything else gets flipped*

Searching outward from the border once, instead of searching outward from every individual O, is what avoids repeating the same connectivity checks many times over.

---

## 6. Brute Force Solution

For every single O in the grid, run a fresh search outward, checking whether that search ever reaches the border, and flip the O only if it does not.

### Step by step algorithm

- For every cell that is an O, start a fresh depth first or breadth first search from it.
- During that search, check if any cell reached is on the border of the grid.
- If the border is never reached, flip the entire O region visited during that search to X.

![](../images/surrounded-regions/1786175213631-841232189.png)

*Brute force, a separate search from every single O checking whether it can reach the border*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool canReachBorder(vector<vector<char>>& board, int r, int c, vector<vector<bool>>& visited) {
    int rows = (int)board.size(), cols = (int)board[0].size();
    if (r < 0 || r >= rows || c < 0 || c >= cols || board[r][c] != 'O' || visited[r][c]) return false;
    visited[r][c] = true;
    bool reachesBorder = (r == 0 || r == rows - 1 || c == 0 || c == cols - 1);
    reachesBorder |= canReachBorder(board, r - 1, c, visited);
    reachesBorder |= canReachBorder(board, r + 1, c, visited);
    reachesBorder |= canReachBorder(board, r, c - 1, visited);
    reachesBorder |= canReachBorder(board, r, c + 1, visited);
    return reachesBorder;
}

void collectRegion(vector<vector<char>>& board, int r, int c, vector<vector<bool>>& visited, vector<pair<int,int>>& region) {
    int rows = (int)board.size(), cols = (int)board[0].size();
    if (r < 0 || r >= rows || c < 0 || c >= cols || board[r][c] != 'O' || visited[r][c]) return;
    visited[r][c] = true;
    region.push_back({r, c});
    collectRegion(board, r - 1, c, visited, region);
    collectRegion(board, r + 1, c, visited, region);
    collectRegion(board, r, c - 1, visited, region);
    collectRegion(board, r, c + 1, visited, region);
}

void solve(vector<vector<char>>& board) {
    int rows = (int)board.size(), cols = (int)board[0].size();
    vector<vector<bool>> globallyChecked(rows, vector<bool>(cols, false));
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            if (board[r][c] == 'O' && !globallyChecked[r][c]) {
                vector<vector<bool>> visited(rows, vector<bool>(cols, false));
                bool safe = canReachBorder(board, r, c, visited);   // a fresh search for every unvisited O
                vector<pair<int,int>> region;
                vector<vector<bool>> visited2(rows, vector<bool>(cols, false));
                collectRegion(board, r, c, visited2, region);
                for (auto& [rr, cc] : region) {
                    globallyChecked[rr][cc] = true;
                    if (!safe) board[rr][cc] = 'X';
                }
            }
        }
    }
}
```

**java**

```java
import java.util.*;

public class Main {
    boolean canReachBorder(char[][] board, int r, int c, boolean[][] visited) {
        int rows = board.length, cols = board[0].length;
        if (r < 0 || r >= rows || c < 0 || c >= cols || board[r][c] != 'O' || visited[r][c]) return false;
        visited[r][c] = true;
        boolean reachesBorder = (r == 0 || r == rows - 1 || c == 0 || c == cols - 1);
        reachesBorder |= canReachBorder(board, r - 1, c, visited);
        reachesBorder |= canReachBorder(board, r + 1, c, visited);
        reachesBorder |= canReachBorder(board, r, c - 1, visited);
        reachesBorder |= canReachBorder(board, r, c + 1, visited);
        return reachesBorder;
    }

    void collectRegion(char[][] board, int r, int c, boolean[][] visited, List<int[]> region) {
        int rows = board.length, cols = board[0].length;
        if (r < 0 || r >= rows || c < 0 || c >= cols || board[r][c] != 'O' || visited[r][c]) return;
        visited[r][c] = true;
        region.add(new int[]{r, c});
        collectRegion(board, r - 1, c, visited, region);
        collectRegion(board, r + 1, c, visited, region);
        collectRegion(board, r, c - 1, visited, region);
        collectRegion(board, r, c + 1, visited, region);
    }

    void solve(char[][] board) {
        int rows = board.length, cols = board[0].length;
        boolean[][] globallyChecked = new boolean[rows][cols];
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (board[r][c] == 'O' && !globallyChecked[r][c]) {
                    boolean safe = canReachBorder(board, r, c, new boolean[rows][cols]);   // a fresh search for every unvisited O
                    List<int[]> region = new ArrayList<>();
                    collectRegion(board, r, c, new boolean[rows][cols], region);
                    for (int[] cell : region) {
                        globallyChecked[cell[0]][cell[1]] = true;
                        if (!safe) board[cell[0]][cell[1]] = 'X';
                    }
                }
            }
        }
    }
}
```

**python**

```python
def can_reach_border(board, r, c, visited):
    rows, cols = len(board), len(board[0])
    if r < 0 or r >= rows or c < 0 or c >= cols or board[r][c] != 'O' or visited[r][c]:
        return False
    visited[r][c] = True
    reaches_border = (r == 0 or r == rows - 1 or c == 0 or c == cols - 1)
    reaches_border |= can_reach_border(board, r - 1, c, visited)
    reaches_border |= can_reach_border(board, r + 1, c, visited)
    reaches_border |= can_reach_border(board, r, c - 1, visited)
    reaches_border |= can_reach_border(board, r, c + 1, visited)
    return reaches_border


def collect_region(board, r, c, visited, region):
    rows, cols = len(board), len(board[0])
    if r < 0 or r >= rows or c < 0 or c >= cols or board[r][c] != 'O' or visited[r][c]:
        return
    visited[r][c] = True
    region.append((r, c))
    collect_region(board, r - 1, c, visited, region)
    collect_region(board, r + 1, c, visited, region)
    collect_region(board, r, c - 1, visited, region)
    collect_region(board, r, c + 1, visited, region)


def solve(board):
    rows, cols = len(board), len(board[0])
    globally_checked = [[False] * cols for _ in range(rows)]
    for r in range(rows):
        for c in range(cols):
            if board[r][c] == 'O' and not globally_checked[r][c]:
                safe = can_reach_border(board, r, c, [[False] * cols for _ in range(rows)])   # a fresh search for every unvisited O
                region = []
                collect_region(board, r, c, [[False] * cols for _ in range(rows)], region)
                for rr, cc in region:
                    globally_checked[rr][cc] = True
                    if not safe:
                        board[rr][cc] = 'X'
```

### Why the code is written this way

- Every unvisited O triggers two separate searches, one to check for a border connection, one to collect the region for flipping, which is repeated work.
- Marking cells as globally checked avoids reprocessing the same region more than once, though the search itself is still done fully from scratch each time.

---

## 7. Analyze the Brute Force

This correctly identifies whether each O region touches the border, since the search fully explores every connected O.

> **Note**
> 
> **Time:** O of rows times cols, though in practice constant factors are higher due to running two separate searches per region.  
> **Space:** O of rows times cols, for the visited grids used during each search.

**Limitation:** checking safety and collecting the region are done as two separate full searches over the same cells, duplicating work that could be done in a single pass.

---

## 8. Optimize the Solution

> 💡 **Why Searching From The Border Just Once Is Enough**
> 
> Why checking every O individually is wasteful: many O cells belong to the exact same connected region, so checking each one separately repeats the same connectivity information many times over.  
>   
> What changes: instead of asking each O whether it can reach the border, start a single combined search from every border O at once, marking every O reachable from the border as safe in one pass. Anything left unmarked afterward must be flipped.

Scan the border of the grid, and for every O found there, start a depth first or breadth first search, marking every connected O with a temporary safe marker. After this single combined search finishes, scan the whole grid once more, flipping every O that was not marked safe to X, and restoring every marked cell back to O.

---

## 9. Optimized Solution

Only one combined search from the border, plus one final cleanup pass over the grid, is needed to correctly classify every O.

### Dry run for a grid with one O region touching the border and one fully enclosed O region

| Step | What Happens |
|---|---|
| Search starts from every border O | marks that entire connected region as safe |
| The fully enclosed region is never reached by this search | remains unmarked |
| Final pass over the grid | unmarked O cells become X, marked safe cells are restored to O |

![](../images/surrounded-regions/1786175214369-221376174.png)

*Safety spreads outward from the border in one combined search, then everything else is flipped*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void markSafe(vector<vector<char>>& board, int r, int c) {
    int rows = (int)board.size(), cols = (int)board[0].size();
    if (r < 0 || r >= rows || c < 0 || c >= cols || board[r][c] != 'O') return;
    board[r][c] = 'S';                 // temporary marker for safe cells
    markSafe(board, r - 1, c);
    markSafe(board, r + 1, c);
    markSafe(board, r, c - 1);
    markSafe(board, r, c + 1);
}

void solve(vector<vector<char>>& board) {
    int rows = (int)board.size(), cols = (int)board[0].size();
    for (int r = 0; r < rows; r++) {
        markSafe(board, r, 0);
        markSafe(board, r, cols - 1);
    }
    for (int c = 0; c < cols; c++) {
        markSafe(board, 0, c);
        markSafe(board, rows - 1, c);
    }
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            if (board[r][c] == 'O') board[r][c] = 'X';        // never marked safe, fully surrounded
            else if (board[r][c] == 'S') board[r][c] = 'O';    // restore the safe cells
        }
    }
}
```

**java**

```java
public class Main {
    void markSafe(char[][] board, int r, int c) {
        int rows = board.length, cols = board[0].length;
        if (r < 0 || r >= rows || c < 0 || c >= cols || board[r][c] != 'O') return;
        board[r][c] = 'S';                 // temporary marker for safe cells
        markSafe(board, r - 1, c);
        markSafe(board, r + 1, c);
        markSafe(board, r, c - 1);
        markSafe(board, r, c + 1);
    }

    void solve(char[][] board) {
        int rows = board.length, cols = board[0].length;
        for (int r = 0; r < rows; r++) {
            markSafe(board, r, 0);
            markSafe(board, r, cols - 1);
        }
        for (int c = 0; c < cols; c++) {
            markSafe(board, 0, c);
            markSafe(board, rows - 1, c);
        }
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (board[r][c] == 'O') board[r][c] = 'X';          // never marked safe, fully surrounded
                else if (board[r][c] == 'S') board[r][c] = 'O';      // restore the safe cells
            }
        }
    }
}
```

**python**

```python
import sys
sys.setrecursionlimit(100000)


def mark_safe(board, r, c):
    rows, cols = len(board), len(board[0])
    if r < 0 or r >= rows or c < 0 or c >= cols or board[r][c] != 'O':
        return
    board[r][c] = 'S'                 # temporary marker for safe cells
    mark_safe(board, r - 1, c)
    mark_safe(board, r + 1, c)
    mark_safe(board, r, c - 1)
    mark_safe(board, r, c + 1)


def solve(board):
    rows, cols = len(board), len(board[0])
    for r in range(rows):
        mark_safe(board, r, 0)
        mark_safe(board, r, cols - 1)
    for c in range(cols):
        mark_safe(board, 0, c)
        mark_safe(board, rows - 1, c)
    for r in range(rows):
        for c in range(cols):
            if board[r][c] == 'O':
                board[r][c] = 'X'           # never marked safe, fully surrounded
            elif board[r][c] == 'S':
                board[r][c] = 'O'           # restore the safe cells
```

### Why This Works

Every O reachable from the border, directly or through a chain of neighbouring O cells, is exactly the definition of not being fully surrounded, so marking all of them safe in one combined search correctly captures every cell that must stay unchanged. Everything left as a plain O afterward, by definition, has no path at all back to the border, and is exactly what the problem wants flipped.

> **Note**
> 
> **Time:** O of rows times cols, since the marking search visits each cell at most once overall, and the cleanup pass visits every cell once more.  
> **Space:** O of rows times cols, for the recursion stack in the worst case of a grid that is almost entirely O.

---

## 10. Complexity Comparison

![](../images/surrounded-regions/1786175214998-512740424.png)

*Starting from the border avoids repeating the same connectivity search from every O*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Search from every individual O | O of rows times cols, with higher constant factors | O of rows times cols | Correct but repeats work across overlapping regions. |
| Search inward from the border once | O of rows times cols | O of rows times cols | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a well known example of flipping the direction of a search, starting from what is known to be safe rather than checking every candidate individually for danger.

### Common Mistakes

- Searching outward from every O instead of inward from the border, missing the key optimization entirely.
- Forgetting to restore the temporary safe marker back to O in the final cleanup pass.
- Not covering all four sides of the border when starting the initial search, missing corner cells or an entire edge.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Grid with no O at all | Nothing changes, since there is nothing to flip. |
| Every O touches the border directly or indirectly | The grid remains completely unchanged. |
| A single row or single column grid | Every O in it automatically touches the border, so none get flipped. |

### Interview Tips

Explain the reversal of direction clearly, searching from the border inward instead of from every O outward, since recognising this flip is the entire insight being tested.

> **Note**
> 
> If the interviewer asks **"why not just check if each region touches the border directly, without a separate marking pass"**, think: many O cells belong to the same connected region, so marking them all as a byproduct of one border driven search avoids checking the same region's border connection over and over.

### Interview Follow-up Questions

- How would you solve this using breadth first search instead of depth first search, to avoid deep recursion on large grids?
- How would you count the number of fully surrounded regions, not just flip them?
- What changes if diagonal connections were also allowed, not just up, down, left, right?

### Pattern Connections

- Number of Islands, which uses the same connected region search technique, just without the border safety twist.
- Pacific Atlantic Water Flow, which also searches inward from known safe edges rather than checking every cell individually.

> **Note**
> 
> Brute force: O of rows times cols time with higher constants, O of rows times cols space. Optimized: O of rows times cols time, O of rows times cols space.

---

## 12. Final Summary

- **Pattern:** search inward from the border, marking safe regions first, then flipping everything unmarked.
- **Core Idea:** any O connected to the border cannot be fully surrounded, so finding those safe cells first is easier than checking every O individually.
- **Time:** O of rows times cols for both, though the optimized version avoids duplicated work across overlapping regions.
- **Space:** O of rows times cols for both solutions, mainly for the recursion stack in the worst case.
- **Most Important Observation:** reversing the search direction, starting from the border instead of from every candidate cell, avoids massive repeated work.
- **Interview Difficulty:** medium, the border first insight is the main leap from brute force to optimal.
- **One line memory trick:** mark everything reachable from the border as safe first, then flip whatever is left.

---

# Practice in the code editor

## Problem

You are given an m x n matrix board containing letters 'X' and 'O'. Capture regions that are surrounded:
- Connect: A cell is connected to adjacent cells horizontally or vertically.
- Region: To form a region, connect every 'O' cell.
- Surround: The region is surrounded with 'X' cells if you can connect the region with 'X' cells and none of the region cells are on the edge of the board.

To capture a surrounded region, replace all 'O's with 'X's in-place within the original board. You do not need to return anything.

A region that has at least one cell on the border of the board is never captured, and neither is any 'O' connected to such a cell through a chain of 'O' cells. Diagonal neighbours do not connect cells.

Input format: The first line contains two integers m and n, the number of rows and columns. Each of the next m lines contains n characters, each 'X' or 'O', separated by spaces.

Output format: Print the board after capturing, one row per line, with the cells of a row separated by single spaces.

## Examples

**Example 1**

```
Input:  board = [["X","X","X","X"],["X","O","O","X"],["X","X","O","X"],["X","O","X","X"]]
Output: [["X","X","X","X"],["X","X","X","X"],["X","X","X","X"],["X","O","X","X"]]
```

The region made of the three 'O' cells in the middle touches no border, so it is captured. The 'O' in the bottom row is on the edge of the board, so it is not captured.
**Example 2**

```
Input:  board = [["X"]]
Output: [["X"]]
```

There is no 'O' cell, so the board stays the same.
**Example 3**

```
Input:  board = [["X","X","X","X","X"],["X","O","X","O","X"],["X","O","O","O","X"],["X","X","X","O","X"]]
Output: [["X","X","X","X","X"],["X","O","X","O","X"],["X","O","O","O","X"],["X","X","X","O","X"]]
```

All 'O' cells form one connected region, and that region reaches the bottom edge at row 3, column 3. A region touching the edge is not surrounded, so nothing changes.

## Constraints

- `m == board.length`
- `n == board[i].length`
- `1 <= m, n <= 200`
- `board[i][j] is 'X' or 'O'`

## Hints

<details><summary>Hint 1</summary>

Only 'O's connected to the border survive.

</details>

<details><summary>Hint 2</summary>

Mark every 'O' reachable from the border first.

</details>

<details><summary>Hint 3</summary>

Then flip all unmarked 'O's to 'X'.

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
4 4
X X X X
X O O X
X X O X
X O X X
```

Expected output:

```
X X X X
X X X X
X X X X
X O X X
```

