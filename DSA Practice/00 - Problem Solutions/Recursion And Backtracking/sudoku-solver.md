# Sudoku Solver

Difficulty: **Advanced** · Level 2 · 11 min read · Tags: backtracking, recursion, matrix · Category: Recursion And Backtracking

> Brute force to optimized: validating a full board only at the end versus backtracking with row/column/box checks before every placement.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sudoku-solver  
Code editor: https://algorithmxlr8.io/solve-dsa/sudoku-solver

## 1. Problem Statement

**Problem Summary:** Given a partially filled 9 by 9 Sudoku board, with empty cells marked ".", fill in the empty cells so that each row, each column, and each of the nine 3 by 3 sub-boxes contains every digit from 1 to 9 exactly once. It is guaranteed the puzzle has exactly one solution.

![](../images/sudoku-solver/1785416058838-627135274.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A 9x9 grid of characters, digits 1-9 or "." for empty cells |
| Output | The same grid with every "." replaced by the unique valid digit |
| Goal | Fill the board so every row, column, and 3x3 box has each digit 1-9 exactly once |
| Constraints | Board is always 9x9, exactly one solution exists |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Fill empty cells satisfying row/column/box constraints, exactly one valid solution" | Constraint-satisfaction backtracking, filling cell by cell with immediate validity checks |
| Multiple simultaneous constraint types (row, column, box) | Check all three constraint types together before placing each digit |

---

## 3. Understand the Problem

Every empty cell must be filled with a digit from 1 to 9 such that no row, column, or 3x3 box ends up with a repeated digit. Since the puzzle is guaranteed to have exactly one solution, a systematic search that tries digits and backtracks on failure will always find it.

> **Analogy: Filling in a Seating Chart with Three Overlapping Rules**
> 
> Picture assigning people to seats in a 9x9 grid where no two people in the same row, same column, or same 3x3 section of the room can share the same assigned role. This problem is exactly that: fill every empty seat so all three overlapping constraints hold everywhere.

![](../images/sudoku-solver/1785416060625-704118935.png)

*A digit is valid at a cell only if it is absent from that row, that column, AND that 3x3 box*

---

## 4. Understand with Examples

### Example: a classic Sudoku puzzle

Given the well-known example puzzle, the unique solution fills every "." with the digit that satisfies all three constraints simultaneously, ultimately producing a fully valid, completed board.

---

## 5. How Should We Think?

Before trying every possible full-board digit assignment, notice that filling cells one at a time, left to right, top to bottom, and checking a digit's validity against its row/column/box BEFORE placing it, prunes invalid branches the moment they arise, the same backtracking-with-pruning idea used in N-Queens.

> 💡 **Building the Intuition**
> 
> Observation 1: Scanning the board in a fixed order (row by row, left to right) and finding the next empty cell gives a deterministic order to attempt placements in.  
>   
> Observation 2: For the current empty cell, trying digits 1 through 9 and checking each against the cell's row, column, and 3x3 box BEFORE placing it means only genuinely valid placements are ever attempted, avoiding wasted exploration.  
>   
> Observation 3: After placing a valid digit, recursing to solve the rest of the board (starting the search for the next empty cell) either succeeds (in which case the whole board is done) or fails, in which case the digit must be removed (backtracked) and the next candidate digit tried.  
>   
> Observation 4: The base case is finding no more empty cells, meaning the board is completely and validly filled.

This leads to scanning for the next empty cell, trying digits 1-9 with a row/column/box validity check before placing each, recursing on success, and backtracking (removing the digit) on failure to try the next candidate.

---

## 6. Brute Force Solution

A more literal brute force would try every possible digit assignment for every empty cell independently, only validating the ENTIRE board once every cell has some digit, rather than checking validity as each digit is placed.

### Step by step algorithm

- Enumerate every combination of digit assignments to the empty cells.
- For each complete assignment, check every row, column, and 3x3 box for validity.
- Keep the first (and, by the problem's guarantee, only) fully valid assignment.

**python**

```python
def is_board_valid(board):
    for i in range(9):
        row = [board[i][j] for j in range(9) if board[i][j] != '.']
        col = [board[j][i] for j in range(9) if board[j][i] != '.']
        if len(row) != len(set(row)) or len(col) != len(set(col)):   # check whole board at once
            return False
    for br in range(0, 9, 3):
        for bc in range(0, 9, 3):
            box = [board[br+i][bc+j] for i in range(3) for j in range(3) if board[br+i][bc+j] != '.']
            if len(box) != len(set(box)):
                return False
    return True

# Conceptually: try every digit for every empty cell, then call is_board_valid()
# only once the entire board has been filled. Extremely wasteful in practice.
```

**java**

```java
// Conceptually: enumerate every digit assignment for every empty cell,
// then validate ALL rows, columns, and boxes only once the entire board
// is filled. Correct, but explores an enormous number of invalid full boards
// before finding the one valid completion.
```

### Why the code is written this way

- Validating only after the whole board is filled means countless invalid partial assignments are fully completed before being discarded.
- This is correct in principle but computationally infeasible for anything beyond a near-empty board.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** up to O(9^m) where m is the number of empty cells, with no pruning until a full board is built.  
> **Space:** O(1) extra beyond the board itself.

**Limitation:** validating only at the very end wastes enormous effort on partial assignments that are already invalid; checking row/column/box validity BEFORE placing each digit prunes these branches immediately.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking validity only at the end is wasteful: most partial digit placements will conflict with an earlier placement in the same row, column, or box; discovering this only after the whole board is filled means countless invalid combinations get fully explored.  
>   
> The fix, exactly as in N-Queens: check a candidate digit's validity against its row, column, and box IMMEDIATELY, before placing it, so invalid digits are never even tried further.  
>   
> How recursion proceeds: find the next empty cell (scanning row by row); for each digit 1-9 valid at that cell, place it, recurse to solve the rest of the board, and if the recursive call succeeds, the whole board is done; otherwise, remove the digit (backtrack) and try the next candidate.  
>   
> The core idea: place digits one empty cell at a time, checking all three constraint types before each placement, and backtrack on failure.

Scan for the next empty cell. Try digits 1-9, checking row/column/box validity before placing. Recurse into the rest of the board; if the recursive attempt fails, undo the placement and try the next digit.

---

## 9. Optimized Solution

### Result on the classic example puzzle

The unique solved board:
534678912 / 672195348 / 198342567 / 859761423 / 426853791 / 713924856 / 961537284 / 287419635 / 345286179

![](../images/sudoku-solver/1785416063671-411302191.png)

*Find the next empty cell, try valid digits, recurse, backtrack (undo) on failure*

**python**

```python
def solve_sudoku(board):
    def is_valid(r, c, ch):
        for i in range(9):
            if board[r][i] == ch or board[i][c] == ch:
                return False
            if board[3*(r//3)+i//3][3*(c//3)+i%3] == ch:
                return False
        return True

    def solve():
        for r in range(9):
            for c in range(9):
                if board[r][c] == '.':
                    for d in '123456789':
                        if is_valid(r, c, d):                 # check BEFORE placing
                            board[r][c] = d
                            if solve():
                                return True
                            board[r][c] = '.'                  # undo (backtrack)
                    return False
        return True

    solve()
    return board
```

**java**

```java
public class Main {
    static char[][] board;

    static boolean isValid(int r, int c, char ch) {
        for (int i = 0; i < 9; i++) {
            if (board[r][i] == ch || board[i][c] == ch) return false;
            if (board[3 * (r / 3) + i / 3][3 * (c / 3) + i % 3] == ch) return false;
        }
        return true;
    }

    static boolean solve() {
        for (int r = 0; r < 9; r++) {
            for (int c = 0; c < 9; c++) {
                if (board[r][c] == '.') {
                    for (char d = '1'; d <= '9'; d++) {
                        if (isValid(r, c, d)) {                  // check BEFORE placing
                            board[r][c] = d;
                            if (solve()) return true;
                            board[r][c] = '.';                    // undo (backtrack)
                        }
                    }
                    return false;
                }
            }
        }
        return true;
    }

    static void solveSudoku(char[][] b) {
        board = b;
        solve();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<char>>* boardPtr;

bool isValid(int r, int c, char ch) {
    auto& board = *boardPtr;
    for (int i = 0; i < 9; i++) {
        if (board[r][i] == ch || board[i][c] == ch) return false;
        if (board[3 * (r / 3) + i / 3][3 * (c / 3) + i % 3] == ch) return false;
    }
    return true;
}

bool solve() {
    auto& board = *boardPtr;
    for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
            if (board[r][c] == '.') {
                for (char d = '1'; d <= '9'; d++) {
                    if (isValid(r, c, d)) {                       // check BEFORE placing
                        board[r][c] = d;
                        if (solve()) return true;
                        board[r][c] = '.';                         // undo (backtrack)
                    }
                }
                return false;
            }
        }
    }
    return true;
}

void solveSudoku(vector<vector<char>>& b) {
    boardPtr = &b;
    solve();
}
```

### Why This Works

Checking row, column, and box validity BEFORE placing each digit guarantees every partial board explored during the search is always valid so far. This means the recursion never wastes effort completing an assignment doomed to fail; any conflict is caught the instant it would occur, and the search backtracks immediately to try the next digit or the previous cell.

> **Time and Space Complexity**
> 
> **Time:** bounded by O(9^m) in the worst theoretical case (m empty cells), but heavily pruned in practice, solving typical puzzles almost instantly.  
> **Space:** O(1) extra beyond the board (recursion depth bounded by the number of empty cells).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Validate only after filling the whole board | Up to O(9^m), unpruned | O(1) extra | Correct, but computationally infeasible in practice. |
| Backtrack with row/column/box checks before each placement | Heavily pruned, fast in practice | O(1) extra (plus recursion depth) | The expected, standard, and only practical solution. |

---

## 11. Key Takeaways

Sudoku Solver is a classic constraint-satisfaction backtracking problem: fill cells one at a time, validate against ALL applicable constraints before each placement, and backtrack immediately on failure.

### Common Mistakes

- Forgetting to check the 3x3 box constraint, only checking row and column.
- Getting the box-index arithmetic wrong: box row start is 3*(r/3), box column start is 3*(c/3), using integer division.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A puzzle very close to fully solved (few empty cells) | The search resolves almost immediately with minimal backtracking. |
| A puzzle with many empty cells | More backtracking is needed, but the pruning keeps it practically fast for valid, well-posed puzzles. |

### Interview Tips

Explicitly stating "this generalizes N-Queens's row-by-row, immediate-pruning backtracking to three overlapping constraint types (row, column, box)" ties the technique to a well-known pattern the interviewer will recognize.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"fill cells satisfying multiple overlapping constraints"**, think: backtrack cell by cell, validate all constraint types BEFORE placing, undo on failure.

### Interview Follow-up Questions

- How would you speed this up using bitmasks to track used digits per row/column/box instead of scanning?
- How would you validate an already-filled Sudoku board efficiently (Valid Sudoku, a related but simpler problem)?

### Pattern Connections

- N-Queens, the same row-by-row backtracking-with-pruning technique applied to a different constraint set.
- Valid Sudoku, the validation-only counterpart of this problem.

> **Complexity Summary**
> 
> The unpruned brute force is computationally infeasible for non-trivial puzzles; the backtracking approach with immediate constraint checks is fast in practice due to heavy pruning, despite a theoretical worst case.

---

## 12. Final Summary

- **Pattern:** constraint-satisfaction backtracking, filling cells one at a time with validity checks before each placement.
- **Core Idea:** find the next empty cell, try each digit 1-9 valid against its row/column/box, recurse, and undo on failure.
- **Time:** up to O(9^m) unpruned, heavily pruned and fast in practice for the optimized approach.
- **Space:** O(1) extra beyond the board, plus recursion depth.
- **Most Important Observation:** validating BEFORE placing (not after filling the whole board) is what makes the search practically feasible.
- **Interview Difficulty:** a well-known, moderately hard backtracking problem generalizing N-Queens to three constraint types.
- **One line memory trick:** fill the next empty cell, check row/column/box first, recurse, undo on failure.

---

# Practice in the code editor

## Problem

Write a program to solve a Sudoku puzzle by filling the empty cells.

A sudoku solution must satisfy all of the following rules:
- Each of the digits 1-9 must occur exactly once in each row.
- Each of the digits 1-9 must occur exactly once in each column.
- Each of the digits 1-9 must occur exactly once in each of the 9 3x3 sub-boxes of the grid.

The '.' character indicates empty cells. The given digits must stay where they are; only the empty cells are filled. The input board is guaranteed to have exactly one solution, so there is only one correct output.

Input format: Nine lines, each containing exactly 9 characters with no spaces. Each character is a digit from 1 to 9 or '.' for an empty cell.

Output format: Print the solved board as nine lines of 9 digits each, with no spaces.

## Examples

**Example 1**

```
Input:  board = ["53..7....","6..195...",".98....6.","8...6...3","4..8.3..1","7...2...6",".6....28.","...419..5","....8..79"]
Output: ["534678912","672195348","198342567","859761423","426853791","713924856","961537284","287419635","345286179"]
```

Every empty cell is filled so that each row, each column and each 3x3 box contains the digits 1 to 9 exactly once. For example, the first row 53..7.... becomes 534678912. This is the only valid completion.

## Constraints

- `board.length == 9`
- `board[i].length == 9`
- `board[i][j] is a digit 1-9 or '.'`
- `It is guaranteed that the input board has only one solution`

## Hints

<details><summary>Hint 1</summary>

Scan for the next empty cell, row by row.

</details>

<details><summary>Hint 2</summary>

Try digits 1-9, checking row, column, and 3x3 box validity before placing.

</details>

<details><summary>Hint 3</summary>

Recurse into the rest of the board; if it fails, undo the placement and try the next digit.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    vector<string> board(9);
    for (int i = 0; i < 9; i++) cin >> board[i];

    // Write your solution here.
    // Print the solved 9x9 board, 9 lines of 9 characters.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String[] board = new String[9];
        for (int i = 0; i < 9; i++) board[i] = sc.next();

        // Write your solution here.
        // Print the solved 9x9 board, 9 lines of 9 characters.
    }
}

```

**python**

```python
def main():
    board = [input().strip() for _ in range(9)]

    # Write your solution here.
    # Print the solved 9x9 board, 9 lines of 9 characters.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const board = data.slice(0, 9);

// Write your solution here.
// Print the solved 9x9 board, 9 lines of 9 characters.

```

## Sample test cases

**Test 1**

Input:

```
53..7....
6..195...
.98....6.
8...6...3
4..8.3..1
7...2...6
.6....28.
...419..5
....8..79
```

Expected output:

```
534678912
672195348
198342567
859761423
426853791
713924856
961537284
287419635
345286179
```

