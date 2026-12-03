# Valid Sudoku

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: matrix · Category: Matrix

> Brute force to optimized: separately re-scanning rows, columns, and boxes versus a single pass tracking all three overlapping groupings simultaneously.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/valid-sudoku  
Code editor: https://algorithmxlr8.io/solve-dsa/valid-sudoku

## 1. Problem Statement

Given a 9x9 Sudoku board (partially filled), determine if it is valid according to Sudoku rules: only the FILLED cells (digits '1'-'9') need to be validated, and each row, each column, and each of the nine 3x3 sub-boxes must contain no repeated digit. Empty cells are represented by '.' and can be ignored.

![](../images/valid-sudoku/1785012550955-435326648.png)

*Track seen digits per row, per column, and per 3x3 box, all in a single pass*

| Aspect | Detail |
|---|---|
| Input | A 9x9 grid of characters, each either a digit '1'-'9' or '.' (empty) |
| Output | true if the filled cells satisfy Sudoku's row/column/box uniqueness rules, false otherwise |
| Goal | Validate the board in a single pass, without re-scanning any row, column, or box from scratch multiple times |
| Constraints | board.length == 9; board[i].length == 9; board[i][j] is a digit '1'-'9' or '.' |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A cell participates in THREE overlapping groups: its row, its column, and its 3x3 box | Track seen digits for all three groups simultaneously, checked together for every cell |
| Only need to detect a DUPLICATE, not validate a complete solution | A hash set per group, checked before insertion, catches a duplicate the instant it appears |
| A cell's (row, column) position determines its box deterministically | A simple index formula, (row // 3) * 3 + (column // 3), maps any cell to its box number 0-8 |

---

## 3. Understand the Problem

Given a 9x9 grid with some cells filled with digits and others empty, check whether every row, column, and 3x3 box contains no repeated digit among its filled cells.

> **Analogy: Checking Three Overlapping Attendance Sheets at Once**
> 
> Like checking that no person's name appears twice on any of three overlapping attendance sheets they could belong to (their row's sheet, their column's sheet, and their local group's sheet), all while walking through the room just once. For each person encountered, checking all three of their relevant sheets and marking their name off on all three simultaneously catches any duplicate the moment it happens, without ever needing to re-check any sheet from scratch.

![](../images/valid-sudoku/1785012552612-633833372.png)

*Every cell is checked against and marked into its row, column, and box sets together*

---

## 4. Understand with Examples

### Example: a validly filled board

| Step | Result | Why |
|---|---|---|
| Every row, column, and 3x3 box among the filled cells has no repeated digit | No duplicate ever detected | Every group of cells satisfies Sudoku's uniqueness rule |
| Answer | true | The board is valid |

### Example: the same board, but with an extra '8' placed where an '8' already exists in that column

| Step | Result | Why |
|---|---|---|
| When processing the new '8', it's found to already exist in its column's tracking set | Duplicate detected immediately | The column-uniqueness rule is violated by this repeated digit |
| Answer | false | The board is invalid due to this single duplicate |

---

## 5. How Should We Think?

Before separately re-scanning every row, then every column, then every box (each from scratch), notice that a single pass over every cell can check and update all three relevant groups at once.

> 💡 **Building the Intuition**
> 
> Observation 1: Every filled cell belongs to exactly 3 groups that must each avoid duplicates: its row, its column, and its 3x3 box.  
>   
> Observation 2: A cell at (i, j) belongs to box number (i // 3) * 3 + (j // 3), a simple, direct formula requiring no lookup or search.  
>   
> Observation 3: Maintaining a hash set per row, per column, and per box (27 sets total, for a 9x9 board), a single pass over every cell can check whether its digit already exists in any of its 3 relevant sets; if so, a duplicate has been found and the board is invalid immediately.  
>   
> Observation 4: If the digit doesn't already exist in any of its 3 relevant sets, add it to all 3, then continue to the next cell.  
>   
> Recognizing that checking and updating all 3 overlapping groups together, in one single pass, avoids ever needing separate re-scans of the whole board for rows, then columns, then boxes.

This is a direct hash-set tracking pattern, generalized to three simultaneous, overlapping groupings (row, column, box) instead of just one, with a simple index formula determining box membership.

---

## 6. Brute Force Solution

Separately re-scan every row, then every column, then every 3x3 box, checking each for duplicates independently.

### Step by step algorithm

- Check every row for duplicate digits among its filled cells.
- Check every column for duplicate digits among its filled cells.
- Check every 3x3 box for duplicate digits among its filled cells.

**python**

```python
def is_valid_sudoku(board):
    def has_duplicates(group):
        digits = [c for c in group if c != '.']
        return len(digits) != len(set(digits))

    for i in range(9):
        if has_duplicates(board[i]):                                       # re-scan this entire row from scratch
            return False
    for j in range(9):
        column = [board[i][j] for i in range(9)]                           # re-scan this entire column from scratch
        if has_duplicates(column):
            return False
    for box_row in range(3):
        for box_col in range(3):
            box = [board[box_row * 3 + r][box_col * 3 + c] for r in range(3) for c in range(3)]   # re-scan this entire 3x3 box from scratch
            if has_duplicates(box):
                return False
    return True


if __name__ == "__main__":
    board = [
        list('53..7....'),
        list('6..195...'),
        list('.98....6.'),
        list('8...6...3'),
        list('4..8.3..1'),
        list('7...2...6'),
        list('.6....28.'),
        list('...419..5'),
        list('....8..79'),
    ]
    print(is_valid_sudoku(board))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isValidSudoku(char[][] board) {
        for (int i = 0; i < 9; i++) {
            if (hasDuplicates(board[i])) return false;                            // re-scan this entire row from scratch
        }
        for (int j = 0; j < 9; j++) {
            char[] column = new char[9];
            for (int i = 0; i < 9; i++) column[i] = board[i][j];                    // re-scan this entire column from scratch
            if (hasDuplicates(column)) return false;
        }
        for (int boxRow = 0; boxRow < 3; boxRow++) {
            for (int boxCol = 0; boxCol < 3; boxCol++) {
                char[] box = new char[9];
                int idx = 0;
                for (int r = 0; r < 3; r++)
                    for (int c = 0; c < 3; c++)
                        box[idx++] = board[boxRow * 3 + r][boxCol * 3 + c];           // re-scan this entire 3x3 box from scratch
                if (hasDuplicates(box)) return false;
            }
        }
        return true;
    }

    boolean hasDuplicates(char[] group) {
        Set<Character> seen = new HashSet<>();
        for (char c : group) {
            if (c == '.') continue;
            if (!seen.add(c)) return true;
        }
        return false;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        char[][] board = {
            {'5','3','.','.','7','.','.','.','.'},
            {'6','.','.','1','9','5','.','.','.'},
            {'.','9','8','.','.','.','.','6','.'},
            {'8','.','.','.','6','.','.','.','3'},
            {'4','.','.','8','.','3','.','.','1'},
            {'7','.','.','.','2','.','.','.','6'},
            {'.','6','.','.','.','.','2','8','.'},
            {'.','.','.','4','1','9','.','.','5'},
            {'.','.','.','.','8','.','.','7','9'}
        };
        System.out.println(solution.isValidSudoku(board));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool hasDuplicates(vector<char>& group) {
    unordered_set<char> seen;
    for (char c : group) {
        if (c == '.') continue;
        if (!seen.insert(c).second) return true;
    }
    return false;
}

bool isValidSudoku(vector<vector<char>>& board) {
    for (int i = 0; i < 9; i++) {
        if (hasDuplicates(board[i])) return false;                              // re-scan this entire row from scratch
    }
    for (int j = 0; j < 9; j++) {
        vector<char> column(9);
        for (int i = 0; i < 9; i++) column[i] = board[i][j];                       // re-scan this entire column from scratch
        if (hasDuplicates(column)) return false;
    }
    for (int boxRow = 0; boxRow < 3; boxRow++) {
        for (int boxCol = 0; boxCol < 3; boxCol++) {
            vector<char> box;
            for (int r = 0; r < 3; r++)
                for (int c = 0; c < 3; c++)
                    box.push_back(board[boxRow * 3 + r][boxCol * 3 + c]);           // re-scan this entire 3x3 box from scratch
            if (hasDuplicates(box)) return false;
        }
    }
    return true;
}

int main() {
    vector<vector<char>> board = {
        {'5','3','.','.','7','.','.','.','.'},
        {'6','.','.','1','9','5','.','.','.'},
        {'.','9','8','.','.','.','.','6','.'},
        {'8','.','.','.','6','.','.','.','3'},
        {'4','.','.','8','.','3','.','.','1'},
        {'7','.','.','.','2','.','.','.','6'},
        {'.','6','.','.','.','.','2','8','.'},
        {'.','.','.','4','1','9','.','.','5'},
        {'.','.','.','.','8','.','.','7','9'}
    };
    cout << (isValidSudoku(board) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- Each grouping (rows, then columns, then boxes) is checked completely independently, since this brute force does not yet combine the three checks into a single pass.
- A helper function checks a single group for duplicates by counting non-empty digits against the size of their deduplicated set.
- The board is scanned three separate times overall (once per grouping type), fully re-reading every cell each time.

---

## 7. Analyze the Brute Force

Every row, column, and box is checked independently and completely, so any duplicate is always correctly detected.

> **Time and Space Complexity**
> 
> **Time:** O(1), since a 9x9 board has a fixed size, though conceptually this scans the board 3 times (once per grouping type) rather than once; for a general N x N board this would be O(N squared).  
> **Space:** O(1) for a fixed 9x9 board (O(N) generally, for the temporary group arrays).

**Limitation:** scanning the board three separate times (once per grouping type) does more work than necessary, when a single pass could check and update all three relevant groupings for each cell simultaneously.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force scans the board three separate times. Instead, maintain 27 hash sets total: one per row, one per column, and one per 3x3 box. In a single pass over every cell, compute its box index directly via (row // 3) * 3 + (column // 3), then check its digit against all three relevant sets at once; if found in any, the board is invalid. Otherwise, add the digit to all three sets and continue.

Initialize 9 row sets, 9 column sets, and 9 box sets, all empty. In a single pass over every (i, j) cell, skip empty cells; for filled cells, compute the box index, check the digit against rows[i], cols[j], and boxes[boxIdx]; if a match is found in any, return false immediately. Otherwise add the digit to all three, and continue. Return true if the entire board is processed with no duplicates found.

---

## 9. Optimized Solution

Track seen digits per row, column, and box simultaneously, checking and updating all three for every filled cell in a single pass.

### Dry run for a small illustrative excerpt (top-left 3x3 corner: [[5,3,.],[6,.,.],[.,9,8]])

| (i, j) | Digit | Box index | Check against rows[i], cols[j], boxes[boxIdx] | Result |
|---|---|---|---|---|
| (0,0) | 5 | 0 | None seen yet | OK; mark 5 in rows[0], cols[0], boxes[0] |
| (0,1) | 3 | 0 | None seen yet in rows[0]/cols[1]/boxes[0] | OK; mark 3 in rows[0], cols[1], boxes[0] |
| (1,0) | 6 | 0 | None seen yet in rows[1]/cols[0]/boxes[0] | OK; mark 6 in rows[1], cols[0], boxes[0] |
| (2,1) | 9 | 0 | None seen yet in rows[2]/cols[1]/boxes[0] | OK; mark 9 in rows[2], cols[1], boxes[0] |
| (2,2) | 8 | 0 | None seen yet in rows[2]/cols[2]/boxes[0] | OK; mark 8 in rows[2], cols[2], boxes[0] |

> **Continuing across the full board**
> 
> The same check-and-mark process continues for every remaining cell; since the full example board has no duplicates in any row, column, or box, the final result is true.

**python**

```python
def is_valid_sudoku(board):
    rows = [set() for _ in range(9)]
    cols = [set() for _ in range(9)]
    boxes = [set() for _ in range(9)]                                       # one set per 3x3 box, indexed 0-8 in row-major box order
    for i in range(9):
        for j in range(9):
            c = board[i][j]
            if c == '.':
                continue
            box_idx = (i // 3) * 3 + (j // 3)                               # maps any (i,j) to its containing box's index, 0-8
            if c in rows[i] or c in cols[j] or c in boxes[box_idx]:
                return False                                                # this digit already appeared in its row, column, or box
            rows[i].add(c)
            cols[j].add(c)
            boxes[box_idx].add(c)
    return True


if __name__ == "__main__":
    board = [
        list('53..7....'),
        list('6..195...'),
        list('.98....6.'),
        list('8...6...3'),
        list('4..8.3..1'),
        list('7...2...6'),
        list('.6....28.'),
        list('...419..5'),
        list('....8..79'),
    ]
    print(is_valid_sudoku(board))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isValidSudoku(char[][] board) {
        Set<Character>[] rows = new HashSet[9];
        Set<Character>[] cols = new HashSet[9];
        Set<Character>[] boxes = new HashSet[9];                                   // one set per 3x3 box, indexed 0-8 in row-major box order
        for (int k = 0; k < 9; k++) { rows[k] = new HashSet<>(); cols[k] = new HashSet<>(); boxes[k] = new HashSet<>(); }
        for (int i = 0; i < 9; i++) {
            for (int j = 0; j < 9; j++) {
                char c = board[i][j];
                if (c == '.') continue;
                int boxIdx = (i / 3) * 3 + (j / 3);                                  // maps any (i,j) to its containing box's index, 0-8
                if (rows[i].contains(c) || cols[j].contains(c) || boxes[boxIdx].contains(c)) {
                    return false;                                                      // this digit already appeared in its row, column, or box
                }
                rows[i].add(c);
                cols[j].add(c);
                boxes[boxIdx].add(c);
            }
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        char[][] board = {
            {'5','3','.','.','7','.','.','.','.'},
            {'6','.','.','1','9','5','.','.','.'},
            {'.','9','8','.','.','.','.','6','.'},
            {'8','.','.','.','6','.','.','.','3'},
            {'4','.','.','8','.','3','.','.','1'},
            {'7','.','.','.','2','.','.','.','6'},
            {'.','6','.','.','.','.','2','8','.'},
            {'.','.','.','4','1','9','.','.','5'},
            {'.','.','.','.','8','.','.','7','9'}
        };
        System.out.println(solution.isValidSudoku(board));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isValidSudoku(vector<vector<char>>& board) {
    vector<unordered_set<char>> rows(9), cols(9), boxes(9);                       // one set per 3x3 box, indexed 0-8 in row-major box order
    for (int i = 0; i < 9; i++) {
        for (int j = 0; j < 9; j++) {
            char c = board[i][j];
            if (c == '.') continue;
            int boxIdx = (i / 3) * 3 + (j / 3);                                     // maps any (i,j) to its containing box's index, 0-8
            if (rows[i].count(c) || cols[j].count(c) || boxes[boxIdx].count(c)) {
                return false;                                                         // this digit already appeared in its row, column, or box
            }
            rows[i].insert(c);
            cols[j].insert(c);
            boxes[boxIdx].insert(c);
        }
    }
    return true;
}

int main() {
    vector<vector<char>> board = {
        {'5','3','.','.','7','.','.','.','.'},
        {'6','.','.','1','9','5','.','.','.'},
        {'.','9','8','.','.','.','.','6','.'},
        {'8','.','.','.','6','.','.','.','3'},
        {'4','.','.','8','.','3','.','.','1'},
        {'7','.','.','.','2','.','.','.','6'},
        {'.','6','.','.','.','.','2','8','.'},
        {'.','.','.','4','1','9','.','.','5'},
        {'.','.','.','.','8','.','.','7','9'}
    };
    cout << (isValidSudoku(board) ? "true" : "false") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) for a fixed 9x9 board (a single pass over all 81 cells; generally O(N squared) for an N x N board).  
> **Space:** O(1) for a fixed board size (27 sets of at most 9 digits each; generally O(N) per set).

### Why This Works

Every filled cell belongs to exactly one row, one column, and one box, and the box index formula (i // 3) * 3 + (j // 3) computes that membership directly with no search needed. Checking a digit against all three relevant sets before inserting it catches a duplicate the instant it would occur in ANY of the three groupings, and inserting into all three keeps every set correctly up to date for future cells.

| Case | What happens |
|---|---|
| Cell is empty ('.') | Skipped entirely; empty cells never need validating |
| Digit already exists in its row, column, or box | The board is immediately invalid; return false |
| Digit is new to all three of its groupings | Mark it as seen in all three, and continue |

### Code walkthrough

- The box index formula (i / 3) * 3 + (j / 3) relies on integer division, correctly grouping the 9x9 board into nine 3x3 blocks numbered 0-8 in row-major order.
- The three-way check (rows[i], cols[j], boxes[boxIdx]) happens BEFORE any insertion, ensuring a cell is never counted as a duplicate of itself.
- A single nested loop over all 81 cells replaces the brute force's three separate full-board scans.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (separately re-scan rows, columns, boxes) | O(1) for fixed 9x9 (3 full scans) | O(1) for fixed 9x9 | Scans the board three separate times, once per grouping type |
| Optimized (single pass, 3 simultaneous group checks) | O(1) for fixed 9x9 (1 full scan) | O(1) for fixed 9x9 | Checks and updates all three relevant groupings for every cell in one combined pass |

---

## 11. Key Takeaways

When a single element belongs to multiple overlapping validation groups (here, row, column, and box), tracking all of them simultaneously in one pass avoids redundant full re-scans of the same data structure for each grouping type separately.

### Common mistakes

- Getting the box index formula wrong (e.g., using i * 3 + j instead of (i // 3) * 3 + (j // 3)), which would incorrectly group cells that aren't actually in the same 3x3 block.
- Forgetting to skip empty ('.') cells, which would incorrectly try to validate non-digit placeholders.
- Checking for duplicates AFTER inserting instead of before, which would incorrectly always report a duplicate (since the digit would already have just been added to its own set).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| The board is entirely empty (all '.') | The answer is true, since there are no filled cells to violate any rule |
| A duplicate appears in a box but not directly in any row or column together | The box-tracking set alone catches this, since rows and columns don't fully capture box membership |
| Multiple duplicates exist across different groupings | The very first duplicate encountered during the single pass triggers an immediate false result |

### Interview tips

- State the box index formula explicitly and explain why it works (integer division groups any (i,j) into one of 9 non-overlapping 3x3 regions), since this specific piece of arithmetic is often the part interviewers watch most closely for correctness.

> **If The Interviewer Says This, Think This**
> 
> "Validate a grid where cells belong to multiple overlapping groups (rows, columns, sub-regions)" points toward tracking a hash set per group for every group type, checked and updated together in a single pass.

### Interview Follow-up Questions

- How would you use bitmasks instead of hash sets for a small, fixed digit range like 1-9? A 9-bit integer per row/column/box, with bitwise checks and OR-updates, replaces hash sets with faster, more memory-efficient bit manipulation.
- How would this generalize to a different sub-grid size (e.g., a 16x16 Sudoku variant with 4x4 boxes)? The box index formula generalizes directly: (i // boxSize) * numBoxesPerRow + (j // boxSize), with numBoxesPerRow being the grid width divided by boxSize.
- How would you extend this to also SOLVE a Sudoku puzzle, not just validate one? That becomes a substantially different backtracking search problem, though the same row/column/box tracking sets remain useful for quickly checking candidate placements during the search.

### Pattern Connections

- A hash-set-based duplicate detection pattern, generalized to multiple simultaneous overlapping groupings, distinct from Toeplitz Matrix's single-diagonal-grouping check elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(1) time (3 scans) for fixed 9x9, O(1) space.  
> Optimized (single pass, 3 simultaneous checks): O(1) time (1 scan) for fixed 9x9, O(1) space.

---

## 12. Final Summary

- **Pattern:** Hash-set duplicate tracking across multiple simultaneous, overlapping groupings (row, column, and box)
- **Core Idea:** Every cell belongs to exactly one row, column, and box; checking and marking all three together in a single pass avoids redundant re-scans
- **Time:** O(1) for a fixed 9x9 board (a single full pass)
- **Space:** O(1) for a fixed 9x9 board
- **Most Important Observation:** A cell's box membership is computed directly via (row // 3) * 3 + (column // 3), requiring no search
- **Interview Difficulty:** Medium
- **One-line memory trick:** Check rows[i], cols[j], boxes[(i/3)*3+(j/3)] together before marking each digit as seen

---

# Practice in the code editor

## Problem

Determine if a 9 x 9 Sudoku board is valid. Only the filled cells need to be validated according to the following rules:
- Each row must contain the digits 1-9 without repetition.
- Each column must contain the digits 1-9 without repetition.
- Each of the nine 3 x 3 sub-boxes of the grid must contain the digits 1-9 without repetition.

Note:
- A Sudoku board (partially filled) could be valid but is not necessarily solvable.
- Only the filled cells need to be validated according to the mentioned rules.

Empty cells are written as '.', and they never cause a conflict. The nine sub-boxes are the blocks formed by rows 0-2, 3-5 and 6-8 crossed with columns 0-2, 3-5 and 6-8.

Input format: nine lines, each a string of exactly 9 characters, one row of the board from top to bottom. Every character is a digit 1-9 or '.'.

Output format: print true if the board is valid, otherwise print false.

## Examples

**Example 1**

```
Input:  board = ["53..7....","6..195...",".98....6.","8...6...3","4..8.3..1","7...2...6",".6....28.","...419..5","....8..79"]
Output: true
```

No row, column or 3 x 3 sub-box contains the same digit twice.
**Example 2**

```
Input:  board = ["83..7....","6..195...",".98....6.","8...6...3","4..8.3..1","7...2...6",".6....28.","...419..5","....8..79"]
Output: false
```

Same as Example 1, except with the 5 in the top left corner being modified to 8. Since there are two 8's in the top left 3 x 3 sub-box, it is invalid.

## Constraints

- `board.length == 9`
- `board[i].length == 9`
- `board[i][j] is a digit 1-9 or '.'`

## Hints

<details><summary>Hint 1</summary>

Every filled cell belongs to exactly one row, one column, and one 3x3 box.

</details>

<details><summary>Hint 2</summary>

A cell at (i, j) belongs to box number (i / 3) * 3 + (j / 3), computed directly with integer division.

</details>

<details><summary>Hint 3</summary>

Track a set of seen digits per row, per column, and per box; check a digit against all three before marking it as seen in all three.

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
    // Print "true" if the board satisfies Sudoku's row/column/box
    // uniqueness rules among filled cells, otherwise print "false".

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
        // Print "true" if the board satisfies Sudoku's row/column/box
        // uniqueness rules among filled cells, otherwise print "false".
    }
}

```

**python**

```python
def main():
    board = [input().strip() for _ in range(9)]

    # Write your solution here.
    # Print "true" if the board satisfies Sudoku's row/column/box
    # uniqueness rules among filled cells, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const board = data.slice(0, 9);

// Write your solution here.
// Print "true" if the board satisfies Sudoku's row/column/box
// uniqueness rules among filled cells, otherwise print "false".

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
true
```
**Test 2**

Input:

```
83..7....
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
false
```

