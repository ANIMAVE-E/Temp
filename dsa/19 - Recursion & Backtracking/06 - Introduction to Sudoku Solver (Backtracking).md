# Introduction to Sudoku Solver (Backtracking)

*Recursion & Backtracking › Sudoku Solver*

> Learn how to solve Sudoku with backtracking by trying each valid digit in an empty cell and undoing on a dead end, plus the most constrained cell pruning heuristic

Source: https://algorithmxlr8.io/dsa-topic/recursion-backtracking-sudoku-solver

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/recursion-backtracking-sudoku-solver-5523a95158866ed672ff.mp4)

[![Video lesson](images/recursion-backtracking-sudoku-solver/video-poster.webp)](https://media.algorithmxlr8.io/dsa/recursion-backtracking-sudoku-solver-5523a95158866ed672ff.mp4)

## Introduction

A **Sudoku solver** fills the empty cells of a Sudoku grid. When it is done every row, every column and every box holds each digit exactly once.

Think of solving a crossword in pencil. You write a word that fits and move on. When a later word refuses to fit, you rub out the earlier word and try another one.

Sudoku is the classic example of **backtracking**. You place a choice, go deeper and undo the choice when it leads nowhere. Interviewers ask it as LeetCode 37 because it shows whether you can write this choose, explore and unchoose pattern cleanly.

By the end of this doc you will be able to write a Sudoku solver from scratch and trace it by hand on a small grid.

![A 4 by 4 Sudoku grid. Row 0 is empty, empty, 4, empty. Row 1 is 2, 4, 1, 3. Row 2 is empty, 3, 2, empty. Row 3 is 4, 2, empty, 1](images/recursion-backtracking-sudoku-solver/01-puzzle-c38368fd.png)

*A small 4 × 4 Sudoku with 6 empty cells. We solve it by hand in section 5.*

## 1. The Problem It Solves

You get a 9 × 9 grid. Some cells already hold digits. The rest are empty and the code shows them as `'.'`. Fill every empty cell with a digit from 1 to 9 so that these three rules hold.

- Every **row** has each digit from 1 to 9 exactly once.
- Every **column** has each digit from 1 to 9 exactly once.
- Every **box** has each digit from 1 to 9 exactly once. A box is one of the nine 3 × 3 blocks the grid is cut into.

The puzzle is promised to have exactly one solution. The standard test board of LeetCode 37 has 30 given digits and 51 empty cells.

### A Smaller Grid for Learning

A 9 × 9 board is too big to trace by hand. So we also use a **4 × 4 Sudoku**. It has the same three rules with the digits 1 to 4 and four boxes of size 2 × 2.

We name a cell by its position (row, col), counting from 0. So (0,0) is the top left cell and (3,3) is the bottom right one.

| Box | Rows | Columns |
|---|---|---|
| Top left | 0 and 1 | 0 and 1 |
| Top right | 0 and 1 | 2 and 3 |
| Bottom left | 2 and 3 | 0 and 1 |
| Bottom right | 2 and 3 | 2 and 3 |

### The Naive Way

The first idea is to try every digit in every empty cell. Only when the whole grid is full do we check the three rules.

Our 4 × 4 puzzle has 6 empty cells with 4 choices each. That is 4⁶ = 4,096 full grids to build and check.

![Two chains. A 4 by 4 puzzle with 6 empty cells and 4 choices each gives 4 to the power 6, which is 4,096 grids. A 9 by 9 puzzle with 51 empty cells and 9 choices each gives 9 to the power 51, about 4.6 times 10 to the power 48 grids](images/recursion-backtracking-sudoku-solver/02-brute-force-eaf7ed24.png)

*Filling everything first and checking later explodes fast.*

### Why the Naive Way Is Slow

The 9 × 9 test board has 51 empty cells. That gives 9⁵¹ grids, which is about 4.6 × 10⁴⁸. No computer can check that many.

Most of that work is wasted. If the first two digits already clash, every grid built on top of them is wrong. The naive way still builds and checks each one.

## 2. The Core Idea

Check the rules while you fill, not after. Fill one empty cell at a time. Only place a digit that does not clash with anything already in its row, its column or its box.

Sometimes an empty cell has no digit that fits. That means an earlier choice was wrong. So go back to the last cell you filled, rub out its digit and try its next digit. This going back is called **backtracking**.

![Flow chart. Find the first empty cell. If no digit is left to try, return false and the caller backtracks. Otherwise check if the digit fits the row, column and box. If it fits, place it and recurse. If solved, return true. On a dead end, undo the digit and try the next one](images/recursion-backtracking-sudoku-solver/03-core-idea-5ba1d238.png)

*Place a digit that fits and go deeper. Undo it if the rest cannot be solved.*

> 💡 **Place a digit that fits, solve the rest, and undo it if the rest cannot be solved.** Never build on a board that already breaks a rule.

Why is this correct? A digit is skipped only when it clashes with a digit already on the board. Any grid built on that clash breaks a rule anyway, so no real solution is lost. Every digit that fits is tried in turn, so nothing is missed.

Why is it fast? One clash cuts away every grid that would have been built on top of it. This cutting is called **pruning**. On the 9 × 9 test board the solver makes only 4,209 calls instead of looking at 9⁵¹ grids.

## 3. The Validity Check

The helper `isValid(board, row, col, digit)` answers one question. Can `digit` go at (row, col) right now? It can only if the digit is not already in that row, that column or that box.

### Row and Column

Let n be the size of the grid. It is 9 for normal Sudoku and 4 for our small grid. The row check reads `board[row][i]` for every i from 0 to n − 1. The column check reads `board[i][col]` in the same loop.

![The 4 by 4 puzzle with cell (0,0) in blue. Row 0, column 0 and the top left box are grey. Row 0 has 4, column 0 has 2 and 4, the box has 2 and 4, so 1 or 3 can go](images/recursion-backtracking-sudoku-solver/04-zones-ddc251ef.png)

*Cell (0,0) must avoid the digits in its row, its column and its box.*

Take cell (0,0) in our puzzle. Row 0 holds 4. Column 0 holds 2 and 4. The top left box also holds 2 and 4. So 1 and 3 may go there while 2 and 4 may not.

### Finding the Box

The box needs a little arithmetic. Let `box` be the side of one box. It is 3 for a 9 × 9 grid and 2 for a 4 × 4 grid.

The box that holds (row, col) starts at row `box × (row / box)` and column `box × (col / box)`. The division is integer division, so the fraction is dropped. Dividing finds which box it is and multiplying finds where that box starts.

![Cell (5, 7) divided by 3 with the fraction dropped gives (1, 2). Times 3 gives the box start (3, 6). So the box covers rows 3 to 5 and columns 6 to 8](images/recursion-backtracking-sudoku-solver/05-box-math-65b4be19.png)

*For cell (5, 7) the box starts at (3, 6).*

Inside the box we reuse the same counter i from 0 to n − 1. Cell number i of the box sits `i / box` rows down and `i % box` columns across from the start. Here is that walk for cell (5, 7) in a 9 × 9 grid.

| i | i / 3 | i % 3 | Cell checked |
|---|---|---|---|
| 0 | 0 | 0 | (3, 6) |
| 1 | 0 | 1 | (3, 7) |
| 2 | 0 | 2 | (3, 8) |
| 3 | 1 | 0 | (4, 6) |
| 4 | 1 | 1 | (4, 7) |
| 5 | 1 | 2 | (4, 8) |
| 6 | 2 | 0 | (5, 6) |
| 7 | 2 | 1 | (5, 7) |
| 8 | 2 | 2 | (5, 8) |

So one loop of n steps checks the row, the column and the box together. On a 9 × 9 grid that is 27 cell reads.

> **Note:** Faster solvers keep a set of used digits for each row, each column and each box. Then the check is a lookup in O(1). You add the digit to three sets when you place it and remove it when you undo.

## 4. How the Search Works

`solve(board)` changes the board in place. It scans the cells row by row from left to right and stops at the first empty one.

- If no cell is empty, every cell is filled and every digit passed the check. The board is solved, so return true.
- Otherwise try the digits 1 to n in order and skip any digit that fails `isValid`.
- For a digit that fits, write it into the cell. This is the **choose** step. Then call `solve` again on the board. This is the **explore** step.
- If that call returns true, return true at once. The board now holds the answer.
- If it returns false, write `'.'` back into the cell. This is the **unchoose** step. Then try the next digit.
- If no digit works, return false. The caller will then undo its own digit.

### Why Return True at Once

The early `return true` carries the good news up through every call. Without it the loop would keep going. The unchoose line would then wipe the solved cells back to `'.'` and the answer would be lost.

### What a False Really Means

A false from a deeper call does not mean the puzzle has no answer. It only means the board as it is now cannot be finished. It tells the caller to change its own digit.

> **Note:** Every call starts its scan again from (0,0). That is simple and correct because filled cells are skipped. Each call fills exactly one cell, so the calls go at most m + 1 deep for m empty cells.

## 5. Step by Step Example

Let us run `solve` on the 4 × 4 puzzle. Its rows from the top are `..4.`, `2413`, `.32.` and `42.1`. In scan order the empty cells are (0,0), (0,1), (0,3), (2,0), (2,3) and (3,2).

### Fill Cell (0,0)

Call 1 finds (0,0). Digit 1 is not in row 0, not in column 0 and not in the top left box. So call 1 places 1 and starts call 2.

![The 4 by 4 puzzle with 1 placed at (0,0) in blue](images/recursion-backtracking-sudoku-solver/06-place-1-ce5ad82c.png)

*Call 1 places 1 at (0,0) and goes deeper.*

### A Dead End at (0,1)

Call 2 finds (0,1). Digit 1 is now in row 0 because we just placed it. Column 1 holds 4, 3 and 2. So no digit from 1 to 4 fits and call 2 returns false.

![The grid with 1 at (0,0) in blue and (0,1) in red. 1 is in row 0 and 2, 3, 4 are in column 1, so nothing fits and the call returns false](images/recursion-backtracking-sudoku-solver/07-dead-end-47b2c3ab.png)

*No digit fits at (0,1). The 1 at (0,0) was a wrong guess.*

### Backtrack and Try 3

Back in call 1 the 1 at (0,0) is undone. Digit 2 fails because column 0 already holds 2. Digit 3 fits. So call 1 places 3 and starts call 3.

![The grid with 3 at (0,0) in blue. The 1 was undone, 2 is in column 0 and 3 fits](images/recursion-backtracking-sudoku-solver/08-backtrack-67820a1f.png)

*Call 1 undoes 1, skips 2 and places 3.*

### Fill the Rest

From here each empty cell has exactly one digit that fits. The solver still tries the digits in order and skips the ones that clash.

- Call 3 at (0,1): row 0 now holds 3 and 4. Column 1 holds 4, 3 and 2. Digit 1 fits.
- Call 4 at (0,3): 1 is in row 0. Digit 2 fits.
- Call 5 at (2,0): digit 1 fits straight away.
- Call 6 at (2,3): row 2 now holds 1, 3 and 2. Digit 4 fits.
- Call 7 at (3,2): row 3 holds 1 and 2. Digit 3 fits.

Call 8 scans the whole grid and finds no empty cell. It returns true. Every call above it sees true and returns true at once.

![The solved 4 by 4 grid. Rows are 3 1 4 2, 2 4 1 3, 1 3 2 4 and 4 2 3 1, with the six filled cells in blue](images/recursion-backtracking-sudoku-solver/09-solved-f1861944.png)

*No empty cell is left, so solve returns true.*

| Step | Call | Cell | Digits tried | Result |
|---|---|---|---|---|
| 1 | 1 | (0,0) | 1 | place 1 |
| 2 | 2 | (0,1) | 1, 2, 3, 4 | none fit, return false |
| 3 | 1 | (0,0) | undo 1, then 2, 3 | place 3 |
| 4 | 3 | (0,1) | 1 | place 1 |
| 5 | 4 | (0,3) | 1, 2 | place 2 |
| 6 | 5 | (2,0) | 1 | place 1 |
| 7 | 6 | (2,3) | 1, 2, 3, 4 | place 4 |
| 8 | 7 | (3,2) | 1, 2, 3 | place 3 |
| 9 | 8 | none empty | none | return true |

### The Recursion Tree

The same run drawn as a tree of calls. The left branch is the wrong guess. The right branch goes all the way down to the answer.

![Call 1 at cell (0,0) has two children. Place 1 leads to call 2 where nothing fits. Undo 1 and place 3 leads to call 3, then calls 4 to 7 place 1, 2, 1, 4 and 3, and call 8 finds no empty cell and returns true](images/recursion-backtracking-sudoku-solver/10-recursion-tree-fd804812.png)

*8 calls with one wrong branch on the left.*

The whole run makes **8 calls with one backtrack**. The final rows are **3142, 2413, 1324 and 4231**. This is exactly what the program prints for the small board.

## 6. Code Implementation

`isValid` checks the row, the column and the box of one cell. `solve` fills the board in place and returns true once it is solved. Both work for any n × n grid where n is a perfect square, so the same code solves the 4 × 4 dry run and the 9 × 9 test board.

`main` solves both boards and prints them. C# uses PascalCase names and Python uses snake_case names.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <cmath>
using namespace std;

bool isValid(vector<vector<char>>& board, int row, int col, char digit) {
    int n = board.size();
    int box = (int)sqrt(n);
    for (int i = 0; i < n; i++) {
        if (board[row][i] == digit) return false;
        if (board[i][col] == digit) return false;
        int boxRow = box * (row / box) + i / box;
        int boxCol = box * (col / box) + i % box;
        if (board[boxRow][boxCol] == digit) return false;
    }
    return true;
}

bool solve(vector<vector<char>>& board) {
    int n = board.size();
    for (int row = 0; row < n; row++) {
        for (int col = 0; col < n; col++) {
            if (board[row][col] != '.') continue;
            for (char digit = '1'; digit < '1' + n; digit++) {
                if (!isValid(board, row, col, digit)) continue;
                board[row][col] = digit;
                if (solve(board)) return true;
                board[row][col] = '.';
            }
            return false;
        }
    }
    return true;
}

vector<vector<char>> makeBoard(const vector<string>& rows) {
    vector<vector<char>> board;
    for (const string& r : rows) {
        board.push_back(vector<char>(r.begin(), r.end()));
    }
    return board;
}

void printBoard(const vector<vector<char>>& board) {
    for (const auto& r : board) {
        cout << string(r.begin(), r.end()) << "\n";
    }
}

int main() {
    vector<vector<char>> small = makeBoard({"..4.", "2413", ".32.", "42.1"});
    if (solve(small)) printBoard(small);
    cout << "\n";
    vector<vector<char>> board = makeBoard({
        "53..7....", "6..195...", ".98....6.",
        "8...6...3", "4..8.3..1", "7...2...6",
        ".6....28.", "...419..5", "....8..79"});
    if (solve(board)) printBoard(board);
    return 0;
}

```

**java**

```java
public class Main {
    static boolean isValid(char[][] board, int row, int col, char digit) {
        int n = board.length;
        int box = (int) Math.sqrt(n);
        for (int i = 0; i < n; i++) {
            if (board[row][i] == digit) return false;
            if (board[i][col] == digit) return false;
            int boxRow = box * (row / box) + i / box;
            int boxCol = box * (col / box) + i % box;
            if (board[boxRow][boxCol] == digit) return false;
        }
        return true;
    }

    static boolean solve(char[][] board) {
        int n = board.length;
        for (int row = 0; row < n; row++) {
            for (int col = 0; col < n; col++) {
                if (board[row][col] != '.') continue;
                for (char digit = '1'; digit < '1' + n; digit++) {
                    if (!isValid(board, row, col, digit)) continue;
                    board[row][col] = digit;
                    if (solve(board)) return true;
                    board[row][col] = '.';
                }
                return false;
            }
        }
        return true;
    }

    static char[][] makeBoard(String[] rows) {
        char[][] board = new char[rows.length][];
        for (int i = 0; i < rows.length; i++) {
            board[i] = rows[i].toCharArray();
        }
        return board;
    }

    static void printBoard(char[][] board) {
        for (char[] r : board) {
            System.out.println(new String(r));
        }
    }

    public static void main(String[] args) {
        char[][] small = makeBoard(new String[] {"..4.", "2413", ".32.", "42.1"});
        if (solve(small)) printBoard(small);
        System.out.println();
        char[][] board = makeBoard(new String[] {
            "53..7....", "6..195...", ".98....6.",
            "8...6...3", "4..8.3..1", "7...2...6",
            ".6....28.", "...419..5", "....8..79"});
        if (solve(board)) printBoard(board);
    }
}

```

**python**

```python
import math


def is_valid(board, row, col, digit):
    n = len(board)
    box = math.isqrt(n)
    for i in range(n):
        if board[row][i] == digit:
            return False
        if board[i][col] == digit:
            return False
        box_row = box * (row // box) + i // box
        box_col = box * (col // box) + i % box
        if board[box_row][box_col] == digit:
            return False
    return True


def solve(board):
    n = len(board)
    for row in range(n):
        for col in range(n):
            if board[row][col] != '.':
                continue
            for d in range(1, n + 1):
                digit = str(d)
                if not is_valid(board, row, col, digit):
                    continue
                board[row][col] = digit
                if solve(board):
                    return True
                board[row][col] = '.'
            return False
    return True


def make_board(rows):
    return [list(r) for r in rows]


def print_board(board):
    for r in board:
        print("".join(r))


if __name__ == "__main__":
    small = make_board(["..4.", "2413", ".32.", "42.1"])
    if solve(small):
        print_board(small)
    print()
    board = make_board([
        "53..7....", "6..195...", ".98....6.",
        "8...6...3", "4..8.3..1", "7...2...6",
        ".6....28.", "...419..5", "....8..79"])
    if solve(board):
        print_board(board)

```

**csharp**

```csharp
using System;

class Program
{
    static bool IsValid(char[][] board, int row, int col, char digit)
    {
        int n = board.Length;
        int box = (int)Math.Sqrt(n);
        for (int i = 0; i < n; i++)
        {
            if (board[row][i] == digit) return false;
            if (board[i][col] == digit) return false;
            int boxRow = box * (row / box) + i / box;
            int boxCol = box * (col / box) + i % box;
            if (board[boxRow][boxCol] == digit) return false;
        }
        return true;
    }

    static bool Solve(char[][] board)
    {
        int n = board.Length;
        for (int row = 0; row < n; row++)
        {
            for (int col = 0; col < n; col++)
            {
                if (board[row][col] != '.') continue;
                for (char digit = '1'; digit < '1' + n; digit++)
                {
                    if (!IsValid(board, row, col, digit)) continue;
                    board[row][col] = digit;
                    if (Solve(board)) return true;
                    board[row][col] = '.';
                }
                return false;
            }
        }
        return true;
    }

    static char[][] MakeBoard(string[] rows)
    {
        char[][] board = new char[rows.Length][];
        for (int i = 0; i < rows.Length; i++)
        {
            board[i] = rows[i].ToCharArray();
        }
        return board;
    }

    static void PrintBoard(char[][] board)
    {
        foreach (char[] r in board)
        {
            Console.WriteLine(new string(r));
        }
    }

    static void Main()
    {
        char[][] small = MakeBoard(new string[] { "..4.", "2413", ".32.", "42.1" });
        if (Solve(small)) PrintBoard(small);
        Console.WriteLine();
        char[][] board = MakeBoard(new string[] {
            "53..7....", "6..195...", ".98....6.",
            "8...6...3", "4..8.3..1", "7...2...6",
            ".6....28.", "...419..5", "....8..79" });
        if (Solve(board)) PrintBoard(board);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
)

func isValid(board [][]byte, row, col int, digit byte) bool {
	n := len(board)
	box := int(math.Sqrt(float64(n)))
	for i := 0; i < n; i++ {
		if board[row][i] == digit {
			return false
		}
		if board[i][col] == digit {
			return false
		}
		boxRow := box*(row/box) + i/box
		boxCol := box*(col/box) + i%box
		if board[boxRow][boxCol] == digit {
			return false
		}
	}
	return true
}

func solve(board [][]byte) bool {
	n := len(board)
	for row := 0; row < n; row++ {
		for col := 0; col < n; col++ {
			if board[row][col] != '.' {
				continue
			}
			for d := 1; d <= n; d++ {
				digit := byte('0' + d)
				if !isValid(board, row, col, digit) {
					continue
				}
				board[row][col] = digit
				if solve(board) {
					return true
				}
				board[row][col] = '.'
			}
			return false
		}
	}
	return true
}

func makeBoard(rows []string) [][]byte {
	board := make([][]byte, len(rows))
	for i, r := range rows {
		board[i] = []byte(r)
	}
	return board
}

func printBoard(board [][]byte) {
	for _, r := range board {
		fmt.Println(string(r))
	}
}

func main() {
	small := makeBoard([]string{"..4.", "2413", ".32.", "42.1"})
	if solve(small) {
		printBoard(small)
	}
	fmt.Println()
	board := makeBoard([]string{
		"53..7....", "6..195...", ".98....6.",
		"8...6...3", "4..8.3..1", "7...2...6",
		".6....28.", "...419..5", "....8..79"})
	if solve(board) {
		printBoard(board)
	}
}

```

- `box` is the square root of n. It is 2 when n = 4 and 3 when n = 9. In LeetCode 37 the grid is always 9 × 9, so you can simply write 3.
- `boxRow` and `boxCol` turn the counter i into one cell of the box. As i goes from 0 to n − 1 they visit every cell of that box once.
- The digit loop runs from `'1'` up to the digit n. It works on characters because the digit characters are stored in order.
- `if (solve(board)) return true;` stops the whole search the moment the board is full. The board keeps the answer.
- `board[row][col] = '.'` is the undo. It runs only after a deeper call has failed.
- The `return false` right after the digit loop is the dead end. Because of it a call never moves past the first empty cell it cannot fill.
- The `return true` at the very end runs only when no cell is empty.
- For the small board `main` prints 3142, 2413, 1324 and 4231, which matches the dry run. For the 9 × 9 board it prints nine rows starting with 534678912.

## 7. Most Constrained Cell First

Our solver always takes the first empty cell in scan order. A smarter choice is the empty cell with the **fewest digits that fit**. This is the **most constrained cell** rule. In search problems it is often called MRV, short for minimum remaining values.

Count the digits that fit in each empty cell of our puzzle. (0,0) can take 1 or 3. Every other empty cell has only one option.

![The 4 by 4 puzzle with the options of each empty cell. (0,0) has 1 or 3. (0,1) has only 1 and is blue. (0,3) only 2, (2,0) only 1, (2,3) only 4 and (3,2) only 3](images/recursion-backtracking-sudoku-solver/11-mrv-fb646825.png)

*(0,1) has a single option, so it is filled first.*

So the rule picks (0,1) first and places 1. Now (0,0) has only 3 left and every other cell is forced too. The puzzle is solved with no wrong guess. The plain scan order made one wrong guess at (0,0).

Why does it help? A cell with one option can never be a wrong guess. A cell with zero options shows a dead end at once, before more digits are piled on top of a bad choice.

| Strategy | Which cell | When dead ends show up | Extra cost per call |
|---|---|---|---|
| Scan order | First empty cell | Late, after more cells are filled | None |
| Most constrained first | Empty cell with fewest options | Early, a cell with 0 options shows at once | Count options for every empty cell |

> **Note:** Counting options for every empty cell adds work to each call. On hard 9 × 9 puzzles it usually still pays off, because far fewer calls are made.

## 8. Time and Space Complexity

Let m be the number of empty cells. The table is for a normal 9 × 9 board.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive (fill all, then check) | O(9ᵐ × 81) | O(m) | 9 digits for each of m cells, then 81 cells checked per grid |
| One `isValid` call | O(n) | O(1) | n cells each of row, column and box |
| Backtracking, worst case | O(9ᵐ) | O(m) | At most 9 tries per empty cell |
| Backtracking, test board | 4,209 calls | O(m) | Pruning cuts almost every branch early |

Each call does a fixed amount of work on a 9 × 9 board. It reads at most 81 cells to find an empty one and makes 9 checks of 27 reads each. That is why the worst case is written as just O(9ᵐ).

That bound is very loose. A digit is placed only if it fits, so most wrong branches die within a few cells. The 51 empty cells of the test board need only 4,209 calls.

Space is O(m). Each call fills one cell, so the recursion is at most m + 1 calls deep. The board is changed in place and never copied.

Sudoku on a general n² × n² grid is NP complete. So no known method is fast on every possible puzzle. Real 9 × 9 puzzles are still small enough for backtracking.

## 9. Common Mistakes

These are the bugs beginners hit most often with a Sudoku solver.

- **No early return true.** The loop keeps going and the undo line wipes the answer. The board ends up the way it started. Fix: return true the moment the recursive call returns true.
- **Wrong box start.** Writing `row % 3` instead of `row / 3` or forgetting to multiply back by 3. Fix: start at `3 × (row / 3)`. Test it by hand with (5, 7), which must give (3, 6).
- **No return false after the digit loop.** The call then moves on to the next empty cell and leaves a hole behind. It may even return true with empty cells. Fix: return false right after the last digit fails.
- **Forgetting the undo.** A wrong digit stays on the board and blocks the right digits in later branches. Fix: write `'.'` back right after a failed recursive call.
- **Mixing characters and numbers.** The board holds the characters `'1'` to `'9'`. Comparing a cell with the number 1 never matches, so every digit looks valid. Fix: compare characters with characters.
- **Copying the board in every call.** It works but costs O(81) extra time and memory per call. Fix: change one board in place and undo.

## 10. When To Use It

Look for these signals in the problem statement.

- You must **fill slots or cells** one by one from a small set of choices.
- There are **rules between the slots**, such as no repeats in a row or no two queens attacking each other.
- A **half filled** board can already break a rule, so a bad branch can be stopped early.
- The question asks for **one solution** or **all solutions**, not just a count that a formula could give.

![Decision chart. If the task fills cells or slots under fixed rules and a half filled board can break a rule, use backtracking. If not, try another pattern or plain brute force](images/recursion-backtracking-sudoku-solver/12-when-to-use-058462de.png)

*Backtracking fits when a partial answer can already be checked.*

### Classic Problems

- Sudoku Solver, LeetCode 37 (the example above)
- Valid Sudoku, LeetCode 36 (only the three rule check, no search)
- N Queens, LeetCode 51 (place a queen per row and undo on a clash)
- Word Search, LeetCode 79 (walk the grid and unmark a cell on the way back)
- Combination Sum, LeetCode 39 (add a number, recurse and remove it)

## 11. Key Takeaways

- A Sudoku solver fills one empty cell at a time and checks the row, the column and the box before placing a digit.
- The box of (row, col) starts at `(3 × (row / 3), 3 × (col / 3))` with integer division.
- Choose a digit that fits, explore the rest, and unchoose it when the rest fails. A cell with no fitting digit returns false.
- Return true at once when a deeper call succeeds, or the undo line wipes out the answer.
- The worst case is O(9ᵐ) time and O(m) space for m empty cells. Pruning makes real puzzles fast, with 4,209 calls on the test board.
- Filling the most constrained cell first finds dead ends earlier and often removes wrong guesses completely.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Sudoku Solver](https://leetcode.com/problems/sudoku-solver/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/sudoku-solver.md) |
| 2 | [Valid Sudoku](https://leetcode.com/problems/valid-sudoku/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Matrix/valid-sudoku.md) |
