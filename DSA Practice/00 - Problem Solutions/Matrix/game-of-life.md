# Game of Life

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: matrix · Category: Matrix

> Brute force to optimized: computing into a separate next-generation board versus in-place old+new state encoding decoded in a final pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/game-of-life  
Code editor: https://algorithmxlr8.io/solve-dsa/game-of-life

## 1. Problem Statement

Given an m x n grid **board** representing Conway's Game of Life (each cell is 1 for alive or 0 for dead), compute the next state of every cell SIMULTANEOUSLY, applying these rules based on each cell's current 8 neighbors: a live cell with fewer than 2 or more than 3 live neighbors dies; a live cell with 2 or 3 live neighbors survives; a dead cell with exactly 3 live neighbors becomes alive. Update the board in place.

![](../images/game-of-life/1785015681624-434510775.png)

*Encode both the old and new state in each cell at once, then decode in a final pass*

| Aspect | Detail |
|---|---|
| Input | An m x n binary grid board (1 = alive, 0 = dead) |
| Output | The same board, modified in place, representing the next generation |
| Goal | Update every cell SIMULTANEOUSLY (based on the original state), ideally without allocating a separate full-size board |
| Constraints | m == board.length; n == board[i].length; 1 <= m, n <= 25; board[i][j] is 0 or 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every cell's NEXT state depends on its neighbors' CURRENT (original) state, computed simultaneously | Naively overwriting cells in place would corrupt neighbor lookups for cells processed later, unless something preserves the original values |
| Only 2 pieces of information are ever needed per cell: its old state and its new state | A small set of encoded values (beyond just 0 and 1) can represent all 4 possible (old, new) combinations, packed into the same cell |
| An O(1) extra space in-place solution is explicitly desired (a well-known follow-up for this exact problem) | Encode both old and new state directly into each cell using extra distinguishable values, then decode in a final pass |

---

## 3. Understand the Problem

Given a binary grid, compute the next generation of Conway's Game of Life, where every cell's next state depends on how many of its (up to 8) neighbors are currently alive, with all cells updating simultaneously based on the current generation.

> **Analogy: A Room Full of People Deciding to Sit or Stand, All at Once**
> 
> Like a room full of people each deciding, based on how many of their immediate neighbors are currently STANDING, whether to stand or sit next, with everyone deciding based on the CURRENT arrangement, not on decisions others have already started making. To do this without a second room to track new positions, each person could hold up both a hand (their old status) and a foot position (their new status) simultaneously, only fully committing to standing or sitting once everyone has finished observing the original arrangement.

![](../images/game-of-life/1785015686087-635776230.png)

*Encoding old+new state together lets neighbor counts stay accurate throughout a single pass*

---

## 4. Understand with Examples

### Example: board = [[1,1],[1,0]]

| Step | Result | Why |
|---|---|---|
| Cell (0,0)=1 has 2 live neighbors ((0,1) and (1,0)): survives (stays 1) | Cell (0,0) -> 1 | 2 live neighbors keeps a live cell alive |
| Cell (0,1)=1 has 2 live neighbors: survives (stays 1) | Cell (0,1) -> 1 | 2 live neighbors keeps a live cell alive |
| Cell (1,0)=1 has 2 live neighbors: survives (stays 1) | Cell (1,0) -> 1 | 2 live neighbors keeps a live cell alive |
| Cell (1,1)=0 has 3 live neighbors ((0,0), (0,1), (1,0)): becomes alive | Cell (1,1) -> 1 | Exactly 3 live neighbors brings a dead cell to life |
| Answer | [[1,1],[1,1]] | Every cell in this small example ends up alive in the next generation |

---

## 5. How Should We Think?

Before allocating a full separate board to hold the next generation, notice that only 2 extra distinguishable states are needed per cell to safely encode both its old and new value at once.

> 💡 **Building the Intuition**
> 
> Observation 1: If cells were overwritten with their new 0/1 value directly during a single pass, later cells would incorrectly count some neighbors using their ALREADY-UPDATED (next-generation) values instead of their true original ones.  
>   
> Observation 2: There are only 4 possible (old state, new state) combinations for any cell: (0,0), (0,1), (1,0), (1,1); the two "unchanged" combinations already have clear representations (0 and 1), leaving only the two "changed" combinations needing new encodings.  
>   
> Observation 3: Encode "was alive (1), now dead" as -1, and "was dead (0), now alive" as 2; both values are clearly distinguishable from the plain 0/1 states, and crucially, checking whether the ORIGINAL state was alive can still be done correctly (abs(value) == 1 catches both a plain 1 and an encoded -1).  
>   
> Observation 4: After every cell has been visited once (using only original-state information via this trick), a final decoding pass converts any positive encoded value to 1, and everything else to 0, yielding the pure next-generation board.  
>   
> Recognizing that only a handful of extra encoded values are needed to safely preserve "old state" information while simultaneously recording "new state" in the very same cell is the key space-saving insight.

This is an in-place encoding technique: pack both the old and new state into the same cell using extra distinguishable values, avoiding the need for a full separate board.

---

## 6. Brute Force Solution

Compute the next generation into a completely separate board, using the original board only for neighbor lookups, then copy the result back.

### Step by step algorithm

- For every cell, count its live neighbors using ONLY the original board's values.
- Based on the cell's current state and its live-neighbor count, compute its next state and store it in a separate result board.
- Copy the fully computed result board back into the original board.

**python**

```python
def game_of_life(board):
    rows, cols = len(board), len(board[0])
    dirs = [(-1,-1),(-1,0),(-1,1),(0,-1),(0,1),(1,-1),(1,0),(1,1)]
    next_board = [[0] * cols for _ in range(rows)]                          # a full separate board holds the next generation
    for i in range(rows):
        for j in range(cols):
            live_neighbors = 0
            for di, dj in dirs:
                ni, nj = i + di, j + dj
                if 0 <= ni < rows and 0 <= nj < cols and board[ni][nj] == 1:  # count neighbors using the ORIGINAL board only
                    live_neighbors += 1
            if board[i][j] == 1:
                next_board[i][j] = 1 if live_neighbors in (2, 3) else 0
            else:
                next_board[i][j] = 1 if live_neighbors == 3 else 0
    for i in range(rows):
        for j in range(cols):
            board[i][j] = next_board[i][j]                                 # copy the computed next generation back into board
    return board


if __name__ == "__main__":
    board = [[1, 1], [1, 0]]
    print(game_of_life(board))
```

**java**

```java
import java.util.*;

public class Main {
    void gameOfLife(int[][] board) {
        int rows = board.length, cols = board[0].length;
        int[][] dirs = {{-1,-1},{-1,0},{-1,1},{0,-1},{0,1},{1,-1},{1,0},{1,1}};
        int[][] nextBoard = new int[rows][cols];                                  // a full separate board holds the next generation
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                int liveNeighbors = 0;
                for (int[] d : dirs) {
                    int ni = i + d[0], nj = j + d[1];
                    if (ni >= 0 && ni < rows && nj >= 0 && nj < cols && board[ni][nj] == 1) {   // count neighbors using the ORIGINAL board only
                        liveNeighbors++;
                    }
                }
                if (board[i][j] == 1) {
                    nextBoard[i][j] = (liveNeighbors == 2 || liveNeighbors == 3) ? 1 : 0;
                } else {
                    nextBoard[i][j] = (liveNeighbors == 3) ? 1 : 0;
                }
            }
        }
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                board[i][j] = nextBoard[i][j];                                     // copy the computed next generation back into board
            }
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] board = {{1, 1}, {1, 0}};
        solution.gameOfLife(board);
        for (int[] row : board) System.out.println(Arrays.toString(row));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void gameOfLife(vector<vector<int>>& board) {
    int rows = (int)board.size(), cols = (int)board[0].size();
    int dirs[8][2] = {{-1,-1},{-1,0},{-1,1},{0,-1},{0,1},{1,-1},{1,0},{1,1}};
    vector<vector<int>> nextBoard(rows, vector<int>(cols, 0));                    // a full separate board holds the next generation
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            int liveNeighbors = 0;
            for (auto& d : dirs) {
                int ni = i + d[0], nj = j + d[1];
                if (ni >= 0 && ni < rows && nj >= 0 && nj < cols && board[ni][nj] == 1) {     // count neighbors using the ORIGINAL board only
                    liveNeighbors++;
                }
            }
            if (board[i][j] == 1) {
                nextBoard[i][j] = (liveNeighbors == 2 || liveNeighbors == 3) ? 1 : 0;
            } else {
                nextBoard[i][j] = (liveNeighbors == 3) ? 1 : 0;
            }
        }
    }
    board = nextBoard;                                                             // copy the computed next generation back into board
}

int main() {
    vector<vector<int>> board = {{1, 1}, {1, 0}};
    gameOfLife(board);
    for (auto& row : board) {
        for (int x : row) cout << x << " ";
        cout << endl;
    }
    return 0;
}
```

### Why the code is written this way

- Neighbor counting reads only from the original board, since nextBoard hasn't been touched yet at the time each cell is processed.
- The two Game of Life rules (live cell survival, dead cell birth) are applied directly based on the counted live neighbors.
- The final copy-back step is what nominally achieves "in place", though a full O(rows*cols) auxiliary board is used internally.

---

## 7. Analyze the Brute Force

Every cell's next state is computed correctly using only original neighbor values, so the result is always accurate.

> **Time and Space Complexity**
> 
> **Time:** O(rows * cols), visiting every cell and each of its up to 8 neighbors once.  
> **Space:** O(rows * cols) for the separate next-generation board.

**Limitation:** allocating a full separate board to safely preserve original values, even though it's copied back at the end, uses O(rows*cols) extra space, when a clever encoding can preserve exactly the needed information directly within the original board's own cells.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force uses a full separate board. Instead, encode both a cell's original state and its new state directly into the cell itself, using values beyond the usual 0 and 1: -1 for "was alive, now dead", and 2 for "was dead, now alive" (cells that don't change stay as plain 0 or 1). When counting a neighbor's live status, check abs(value) == 1, which correctly identifies the neighbor's ORIGINAL state regardless of whether it has since been encoded with a "changed" marker. After a single pass computes and encodes every cell's next state this way, a final decoding pass converts every positive value to 1 and everything else to 0.

In a single pass, for each cell, count live neighbors using abs(board[ni][nj]) == 1 (correctly reading original states even if already encoded). Apply the Game of Life rules: if a live cell should die, set it to -1; if a dead cell should become alive, set it to 2; otherwise leave it unchanged. After the full pass, do a final pass converting every cell to 1 if its value is positive, or 0 otherwise.

---

## 9. Optimized Solution

Encode both old and new state directly into each cell using extra distinguishable values, then decode in a final pass.

### Dry run for board = [[1,1],[1,0]]

| Cell | Original value | Live neighbors (using abs(value)==1) | Rule applied | Encoded value |
|---|---|---|---|---|
| (0,0) | 1 | 2 ((0,1) and (1,0)) | Live with 2 neighbors: survives | 1 (unchanged) |
| (0,1) | 1 | 2 ((0,0) and (1,0)) | Live with 2 neighbors: survives | 1 (unchanged) |
| (1,0) | 1 | 2 ((0,0) and (0,1)) | Live with 2 neighbors: survives | 1 (unchanged) |
| (1,1) | 0 | 3 ((0,0), (0,1), (1,0)) | Dead with 3 neighbors: becomes alive | 2 (encoded: was dead, now alive) |

> **Decoding**
> 
> Converting every positive value to 1 (and everything else to 0) gives the final board [[1,1],[1,1]], matching the expected next generation.

**python**

```python
def game_of_life(board):
    rows, cols = len(board), len(board[0])
    dirs = [(-1,-1),(-1,0),(-1,1),(0,-1),(0,1),(1,-1),(1,0),(1,1)]
    for i in range(rows):
        for j in range(cols):
            live_neighbors = 0
            for di, dj in dirs:
                ni, nj = i + di, j + dj
                if 0 <= ni < rows and 0 <= nj < cols and abs(board[ni][nj]) == 1:  # abs() reads only the OLD state, ignoring any new-state encoding
                    live_neighbors += 1
            if board[i][j] == 1 and (live_neighbors < 2 or live_neighbors > 3):
                board[i][j] = -1                                            # encode: was alive (1), now dead
            elif board[i][j] == 0 and live_neighbors == 3:
                board[i][j] = 2                                             # encode: was dead (0), now alive
    for i in range(rows):
        for j in range(cols):
            board[i][j] = 1 if board[i][j] > 0 else 0                      # decode: any positive encoded value means "now alive"
    return board


if __name__ == "__main__":
    board = [[1, 1], [1, 0]]
    print(game_of_life(board))
```

**java**

```java
import java.util.*;

public class Main {
    void gameOfLife(int[][] board) {
        int rows = board.length, cols = board[0].length;
        int[][] dirs = {{-1,-1},{-1,0},{-1,1},{0,-1},{0,1},{1,-1},{1,0},{1,1}};
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                int liveNeighbors = 0;
                for (int[] d : dirs) {
                    int ni = i + d[0], nj = j + d[1];
                    if (ni >= 0 && ni < rows && nj >= 0 && nj < cols && Math.abs(board[ni][nj]) == 1) {   // abs() reads only the OLD state, ignoring any new-state encoding
                        liveNeighbors++;
                    }
                }
                if (board[i][j] == 1 && (liveNeighbors < 2 || liveNeighbors > 3)) {
                    board[i][j] = -1;                                              // encode: was alive (1), now dead
                } else if (board[i][j] == 0 && liveNeighbors == 3) {
                    board[i][j] = 2;                                               // encode: was dead (0), now alive
                }
            }
        }
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                board[i][j] = board[i][j] > 0 ? 1 : 0;                              // decode: any positive encoded value means "now alive"
            }
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] board = {{1, 1}, {1, 0}};
        solution.gameOfLife(board);
        for (int[] row : board) System.out.println(Arrays.toString(row));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void gameOfLife(vector<vector<int>>& board) {
    int rows = (int)board.size(), cols = (int)board[0].size();
    int dirs[8][2] = {{-1,-1},{-1,0},{-1,1},{0,-1},{0,1},{1,-1},{1,0},{1,1}};
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            int liveNeighbors = 0;
            for (auto& d : dirs) {
                int ni = i + d[0], nj = j + d[1];
                if (ni >= 0 && ni < rows && nj >= 0 && nj < cols && abs(board[ni][nj]) == 1) {          // abs() reads only the OLD state, ignoring any new-state encoding
                    liveNeighbors++;
                }
            }
            if (board[i][j] == 1 && (liveNeighbors < 2 || liveNeighbors > 3)) {
                board[i][j] = -1;                                                // encode: was alive (1), now dead
            } else if (board[i][j] == 0 && liveNeighbors == 3) {
                board[i][j] = 2;                                                 // encode: was dead (0), now alive
            }
        }
    }
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            board[i][j] = board[i][j] > 0 ? 1 : 0;                                // decode: any positive encoded value means "now alive"
        }
    }
}

int main() {
    vector<vector<int>> board = {{1, 1}, {1, 0}};
    gameOfLife(board);
    for (auto& row : board) {
        for (int x : row) cout << x << " ";
        cout << endl;
    }
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(rows * cols), across the encoding pass and the decoding pass combined.  
> **Space:** O(1) extra, using only the existing board's own cells for all needed information.

### Why This Works

The key trick is that abs(value) == 1 correctly identifies a cell whose ORIGINAL state was alive, whether or not it has since been re-encoded to reflect a change (since -1 is used specifically for "was alive"). This means neighbor-counting remains accurate throughout the entire encoding pass, regardless of the order cells are processed in or whether some neighbors have already been updated. The final decoding pass then simply reads off the "new state" component of each encoded value (positive means alive, non-positive means dead).

| Case | What happens |
|---|---|
| A live cell (1) has  3 live neighbors | Encode as -1 (was alive, now dead) |
| A dead cell (0) has exactly 3 live neighbors | Encode as 2 (was dead, now alive) |
| A cell's state doesn't change | Left as its plain original value (0 or 1), needing no special encoding at all |

### Code walkthrough

- Neighbor counting uses abs(board[ni][nj]) == 1 specifically so that a neighbor already re-encoded as -1 (originally alive) still correctly counts as having been alive.
- The two encoded values (-1 and 2) are chosen to be clearly distinguishable from both each other and from the plain 0/1 states.
- The decoding pass (board[i][j] > 0 ? 1 : 0) correctly resolves 1 and 2 (both positive) to "alive", and 0 and -1 (non-positive) to "dead".

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (separate next-generation board) | O(rows * cols) | O(rows * cols) | Uses a full auxiliary board to safely compute the next generation |
| Optimized (in-place old+new state encoding) | O(rows * cols) | O(1) extra | Encodes both states directly into each cell, decoding in a final pass |

---

## 11. Key Takeaways

When a "simultaneous update" problem requires reading original values while writing new ones into the same storage, encoding both the old and new state into a small set of extra distinguishable values is a powerful technique for achieving true O(1) extra space.

### Common mistakes

- Overwriting cells with their final 0/1 next-state value directly during the main pass, causing later cells to incorrectly count some neighbors using already-updated values.
- Using abs(value) == 1 incorrectly, or forgetting it entirely and instead checking value == 1, which would fail to recognize a neighbor that has already been re-encoded to -1 as having originally been alive.
- Forgetting the final decoding pass, leaving the board in its intermediate encoded state (containing -1s and 2s) instead of pure 0s and 1s.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| board has only 1 cell | That single cell has 0 possible neighbors, so it always dies next generation (0 live neighbors never satisfies the survival or birth rules) |
| board is entirely dead (all zeros) | The next generation is also entirely dead, since no dead cell can ever have exactly 3 live neighbors if there are no live cells at all |
| A stable ("still life") pattern like a 2x2 block of live cells | The next generation is identical to the current one, since every cell already has exactly the right neighbor count to remain unchanged |

### Interview tips

- Explicitly explain why abs(value) == 1 is needed (to correctly read a neighbor's ORIGINAL state even after it has been re-encoded), since this exact detail is the crux of why the in-place encoding trick is correct.

> **If The Interviewer Says This, Think This**
> 
> "Update every cell of a grid SIMULTANEOUSLY based on neighbor rules, in place with O(1) space" points toward encoding both the old and new state into each cell using a small set of extra distinguishable values, decoded in a final pass.

### Interview Follow-up Questions

- How would you handle an infinite board (the classic, unbounded version of Conway's Game of Life)? Only the live cells and their immediate neighbors ever need consideration; a sparse set-based representation (tracking only live cell coordinates) replaces the fixed-size grid entirely.
- What if the grid needed several generations computed in sequence? Repeat the encode-then-decode process once per generation, since each full pass produces exactly the next generation's pure 0/1 board.
- How would you handle boundary cells (at the grid's edges) differently, e.g., if the grid were meant to wrap around (toroidal)? Adjust the neighbor-index bounds checks to wrap using modulo arithmetic instead of simply discarding out-of-bounds neighbors.

### Pattern Connections

- An in-place state-encoding technique, conceptually related to Set Matrix Zeroes's repurposing of existing storage (there, the first row/column; here, extra encoded values within each cell) to avoid auxiliary space.

> **Complexity Summary**
> 
> Brute force: O(rows * cols) time, O(rows * cols) space.  
> Optimized (in-place old+new state encoding): O(rows * cols) time, O(1) extra space.

---

## 12. Final Summary

- **Pattern:** In-place encoding of both old and new state per cell, using extra distinguishable values, decoded in a final pass
- **Core Idea:** Encode "was alive, now dead" as -1 and "was dead, now alive" as 2, checking abs(value)==1 for original-state neighbor counting, and decoding positive values to 1 at the end
- **Time:** O(rows * cols)
- **Space:** O(1) extra
- **Most Important Observation:** Only 2 extra encoded values are needed to safely track both a cell's old and new state within its own storage, avoiding a full auxiliary board
- **Interview Difficulty:** Medium
- **One-line memory trick:** Encode -1 (was alive) / 2 (was dead, now alive); check abs(value)==1 for neighbors; decode positive to 1

---

# Practice in the code editor

## Problem

According to Wikipedia's article: "The Game of Life, also known simply as Life, is a cellular automaton devised by the British mathematician John Horton Conway in 1970."

The board is made up of an m x n grid of cells, where each cell has an initial state: live (represented by a 1) or dead (represented by a 0). Each cell interacts with its eight neighbors (horizontal, vertical, diagonal) using the following four rules:

- Any live cell with fewer than two live neighbors dies as if caused by under-population.
- Any live cell with two or three live neighbors lives on to the next generation.
- Any live cell with more than three live neighbors dies, as if by over-population.
- Any dead cell with exactly three live neighbors becomes a live cell, as if by reproduction.

The next state of the board is determined by applying the above rules simultaneously to every cell in the current state of the m x n grid board. In this process, births and deaths occur simultaneously. Given the current state of the board, compute its next state (on LeetCode the board is updated in place).

Cells outside the board count as dead; the board does not wrap around at the edges.

Input format: the first line contains two integers m and n (rows and columns). Each of the next m lines contains n values (each 0 or 1) separated by spaces.

Output format: print the next state as m lines, each with n values separated by single spaces.

## Examples

**Example 1**

```
Input:  board = [[0,1,0],[0,0,1],[1,1,1],[0,0,0]]
Output: [[0,0,0],[1,0,1],[0,1,1],[0,1,0]]
```

For example, cell (1,0) is dead and has exactly 3 live neighbors, (0,1), (2,0) and (2,1), so it becomes alive. Cell (0,1) is live with only 1 live neighbor, (1,2), so it dies. Cell (2,2) is live with 2 live neighbors, (1,2) and (2,1), so it survives. Applying the rules to every cell at once gives the output.
**Example 2**

```
Input:  board = [[1,1],[1,0]]
Output: [[1,1],[1,1]]
```

Each of the three live cells has 2 live neighbors and survives. The dead cell (1,1) has exactly 3 live neighbors, so it becomes alive.

## Constraints

- `m == board.length`
- `n == board[i].length`
- `1 <= m, n <= 25`
- `board[i][j] is 0 or 1`

## Hints

<details><summary>Hint 1</summary>

Overwriting cells with their final 0/1 next-state directly would corrupt neighbor counts for cells processed later in the same pass.

</details>

<details><summary>Hint 2</summary>

Encode 'was alive, now dead' as -1 and 'was dead, now alive' as 2, leaving unchanged cells as plain 0 or 1.

</details>

<details><summary>Hint 3</summary>

When counting a neighbor's live status, check abs(value) == 1, which correctly reads the neighbor's ORIGINAL state even if it has already been re-encoded; decode with a final pass converting any positive value to 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int rows, cols;
    cin >> rows >> cols;
    vector<vector<int>> board(rows, vector<int>(cols));
    for (int i = 0; i < rows; i++)
        for (int j = 0; j < cols; j++)
            cin >> board[i][j];

    // Write your solution here.
    // Print the next generation of the board (Conway's Game of Life
    // rules applied simultaneously): rows lines, each with cols
    // space-separated 0/1 values.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int rows = sc.nextInt();
        int cols = sc.nextInt();
        int[][] board = new int[rows][cols];
        for (int i = 0; i < rows; i++)
            for (int j = 0; j < cols; j++)
                board[i][j] = sc.nextInt();

        // Write your solution here.
        // Print the next generation of the board (Conway's Game of Life
        // rules applied simultaneously): rows lines, each with cols
        // space-separated 0/1 values.
    }
}

```

**python**

```python
def main():
    rows, cols = map(int, input().split())
    board = [list(map(int, input().split())) for _ in range(rows)]

    # Write your solution here.
    # Print the next generation of the board (Conway's Game of Life
    # rules applied simultaneously): rows lines, each with cols
    # space-separated 0/1 values.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [rows, cols] = data[0].split(' ').map(Number);
const board = [];
for (let i = 0; i < rows; i++) board.push(data[i + 1].split(' ').map(Number));

// Write your solution here.
// Print the next generation of the board (Conway's Game of Life
// rules applied simultaneously): rows lines, each with cols
// space-separated 0/1 values.

```

## Sample test cases

**Test 1**

Input:

```
4 3
0 1 0
0 0 1
1 1 1
0 0 0
```

Expected output:

```
0 0 0
1 0 1
0 1 1
0 1 0
```
**Test 2**

Input:

```
2 2
1 1
1 0
```

Expected output:

```
1 1
1 1
```

