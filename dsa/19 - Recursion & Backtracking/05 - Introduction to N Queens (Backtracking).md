# Introduction to N Queens (Backtracking)

*Recursion & Backtracking › N Queens*

> Learn how to place queens row by row using O(1) column and diagonal conflict checks, and how backtracking recovers from dead ends

Source: https://algorithmxlr8.io/dsa-topic/recursion-backtracking-n-queens

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/recursion-backtracking-n-queens-46fb466e45c0550ba315.mp4)

[![Video lesson](images/recursion-backtracking-n-queens/video-poster.webp)](https://media.algorithmxlr8.io/dsa/recursion-backtracking-n-queens-46fb466e45c0550ba315.mp4)

## Introduction

The **N Queens** problem asks you to place N queens on an N × N chessboard so that no two queens attack each other. A queen attacks every cell in its row, its column and both of its diagonals.

Think of seating N students in an exam hall that has N rows and N columns of desks. No two students may share a row, a column or a diagonal. Otherwise they could copy. You seat them one row at a time. When a row has no safe desk left, you go back and move the student in the row before.

N Queens is the classic **backtracking** problem in interviews. Backtracking means you build an answer one choice at a time and undo the last choice as soon as it breaks a rule. The same idea solves Sudoku, word search and many puzzle questions.

By the end of this doc you will be able to solve N Queens with O(1) safety checks and trace the whole search by hand.

![A 4 × 4 board with queens at (0,1), (1,3), (2,0) and (3,2). No two queens attack each other](images/recursion-backtracking-n-queens/01-overview-829614e2.png)

*One valid answer for N = 4. Rows 0 to 3 use columns 1, 3, 0 and 2.*

## 1. The Problem It Solves

Given a number `n`, return every way to place n queens on an n × n board so that no two attack each other. We will use `n = 4` through the whole doc.

A cell is written as (row, col). Rows go from 0 at the top to 3 at the bottom. Columns go from 0 on the left to 3 on the right.

First see how much a single queen covers. A queen at (1,1) attacks 11 of the other 15 cells. Only 4 cells are left for the other three queens.

![A queen at (1,1) attacks its row, its column and both diagonals. Only (0,3), (2,3), (3,0) and (3,2) are safe](images/recursion-backtracking-n-queens/02-attack-bfce474d.png)

*One queen at (1,1) attacks 11 cells and leaves only 4 safe cells.*

### The Naive Way

The first idea is to try every way of putting 4 queens on the 16 cells and then check each board. That is 1,820 boards for n = 4.

A smarter naive way puts exactly one queen in each row. Each row has 4 choices, so there are 4 × 4 × 4 × 4 = 256 full boards. Each board is then checked pair by pair.

### Why the Naive Way Is Slow

The naive way builds the whole board before it checks anything. Suppose the first two queens already attack each other. It still fills the remaining rows in every possible way and throws all those boards away later.

| Approach | n = 4 | n = 8 |
|---|---|---|
| Any n cells, check at the end | 1,820 boards | 4,426,165,368 boards |
| One queen per row, check at the end | 256 boards | 16,777,216 boards |
| Backtracking (this doc) | 16 queens placed | 2,056 queens placed |

The growth is huge. Backtracking stays small because it throws away a bad board the moment the first clash appears.

## 2. The Core Idea

Two facts make the search small.

First, two queens in the same row always attack each other. So every row holds exactly one queen. We never ask which row a queen goes in. We only ask **which column** each row uses, going from row 0 down to row n − 1.

Second, we check each queen **the moment we place it**. If it clashes with a queen above it, we skip that column straight away. If no column in a row is safe, the choice in the row above was wrong. We remove that queen and try its next column. This going back is called **backtracking**.

![Decision loop for one row. If row equals N record the board. Otherwise try each column. Skip unsafe cells, place safe ones, solve the next row and remove the queen. With no column left, backtrack](images/recursion-backtracking-n-queens/03-core-idea-c68817d0.png)

*Each row tries its columns in order. A safe column gets a queen until the row below is done.*

> 💡 **One queen per row. Place it, solve the next row, then remove it.** Skip a column the moment it clashes with any queen above it.

Why does this find every answer? A valid board has exactly one queen in each row. So it is one of the column sequences we walk through. We only skip a column that already clashes, and a board with a clash can never become valid later. So no valid board is ever skipped.

Why is it fast? One early clash cuts off every board that would have been built below it. For n = 4 the search places only 16 queens in total instead of building 256 boards.

## 3. The Three Conflict Checks

When we try a cell (row, col) every earlier queen sits in a row above it. So the row itself is always free. Only three things can clash: the column and the two diagonals.

### Column Check

Keep a set `usedCols` with the columns that already hold a queen. The cell is blocked if `col` is in it. A **set** tells you whether a value is inside it in O(1) time on average.

### The Row Plus Col Diagonal

Look at a diagonal that runs from top right to bottom left. Each step along it goes one row down and one column left. The row grows by 1 and the column shrinks by 1. So `row + col` stays the same along the whole diagonal.

![A 4 × 4 grid where every cell shows row + col. Cells (0,3), (1,2), (2,1) and (3,0) all show 3](images/recursion-backtracking-n-queens/04-diag-sum-cfa9e7eb.png)

*Cells (0,3), (1,2), (2,1) and (3,0) all have row + col = 3.*

So one number names a whole diagonal. We keep these numbers in a set `usedDiag1`. A 4 × 4 board has 7 such diagonals with values 0 to 6.

### The Row Minus Col Diagonal

The other diagonal runs from top left to bottom right. Each step goes one row down and one column right. Both grow by 1, so `row - col` stays the same.

![A 4 × 4 grid where every cell shows row − col. Cells (0,0), (1,1), (2,2) and (3,3) all show 0](images/recursion-backtracking-n-queens/05-diag-diff-edff11f6.png)

*Cells (0,0), (1,1), (2,2) and (3,3) all have row − col = 0.*

We keep these numbers in a set `usedDiag2`. For n = 4 the values go from −3 to 3. They can be negative, and a set does not mind that.

| Check | Key | Set | Line it blocks |
|---|---|---|---|
| Column | col | `usedCols` | top to bottom |
| Diagonal 1 | row + col | `usedDiag1` | top right to bottom left |
| Diagonal 2 | row − col | `usedDiag2` | top left to bottom right |

A tiny example: queens sit at (0,0) and (1,2). Now try (2,1). Column 1 is free. But 2 + 1 = 3 and the queen at (1,2) also has 1 + 2 = 3. They share a diagonal, so (2,1) is blocked.

> 💡 A cell is safe only if **col**, **row + col** and **row − col** are all missing from their sets. Three O(1) lookups replace a scan of the whole board.

## 4. How Backtracking Works

Before the search we need one more name. `colForRow` is an array of size n and `colForRow[r]` is the column of the queen in row r. The board [1, 3, 0, 2] means row 0 uses column 1 and row 1 uses column 3. Row 2 uses column 0 and row 3 uses column 2.

For every safe cell the search does three moves. Every backtracking problem uses these same three moves.

- **Choose**: put the queen at (row, col). Set `colForRow[row] = col` and add the three keys to the three sets.
- **Explore**: call `solve(row + 1)` to fill the rows below.
- **Unchoose**: when that call returns, remove the same three keys and set `colForRow[row]` back to −1. The board is now exactly as it was before the choice.

The **base case** is `row == n`. It means rows 0 to n − 1 all hold a queen with no clash. That is a full answer, so we save a copy of `colForRow`.

Why a copy? `colForRow` keeps changing as the search goes on. A saved reference would change along with it.

### The Recursion Tree

Each call of `solve` is a node in a tree. Each queen placed is an edge to a child. The picture shows the first half of the search for n = 4, where row 0 tries columns 0 and 1.

![Recursion tree. Row 0 column 0 leads to row 1 column 2 which dead ends, and row 1 column 3 then row 2 column 1 which dead ends. Row 0 column 1 leads through row 1 column 3 and row 2 column 0 to the solution with row 3 column 2](images/recursion-backtracking-n-queens/06-tree-left-7d9ff6a0.png)

*Column 0 in row 0 hits two dead ends. Column 1 leads to the first solution.*

A **dead end** is a row where every column clashes. That call saves nothing and simply returns. Control goes back to the row above. That row unchooses its queen and tries its next column.

> **Note:** Unchoose must undo exactly what choose did. If one key stays in a set by mistake, it keeps blocking cells in branches where that queen no longer exists.

## 5. Step by Step Example

Let us run the search by hand for n = 4. Rows are tried from top to bottom and columns from left to right. The three sets start empty.

### Row 0 Picks Column 0

Row 0 tries column 0. Nothing is placed yet, so it is safe. Now `usedCols = {0}`, `usedDiag1 = {0}` and `usedDiag2 = {0}`.

### Row 1 Picks Column 2

Column 0 is used. Column 1 gives 1 − 1 = 0, which is already in `usedDiag2`. Column 2 gives 1 + 2 = 3 and 1 − 2 = −1. Both are free, so we place the queen.

Now `usedCols = {0, 2}`, `usedDiag1 = {0, 3}` and `usedDiag2 = {0, -1}`.

### First Dead End in Row 2

Columns 0 and 2 are used. Column 1 gives 2 + 1 = 3, which is in `usedDiag1`. Column 3 gives 2 − 3 = −1, which is in `usedDiag2`. No column is safe.

![Queens at (0,0) and (1,2). In row 2 columns 0 and 2 are used, (2,1) has row + col = 3 used and (2,3) has row − col = −1 used](images/recursion-backtracking-n-queens/07-dead-end-1-b861e677.png)

*Every cell in row 2 clashes, so row 2 returns with nothing.*

So we backtrack. Row 1 removes its queen at (1,2). The three sets go back to {0}, {0} and {0}.

### Row 1 Moves to Column 3

Row 1 tries column 3. It gives 1 + 3 = 4 and 1 − 3 = −2, and both are free. Place it. Row 2 then tries column 1. It gives 2 + 1 = 3 and 2 − 1 = 1, and both are free. Place it too.

Row 3 checks all four columns. Columns 0, 1 and 3 are used. Column 2 gives 3 − 2 = 1, which is in `usedDiag2` because of the queen at (2,1). Another dead end.

![Queens at (0,0), (1,3) and (2,1). In row 3 columns 0, 1 and 3 are used and (3,2) has row − col = 1 used](images/recursion-backtracking-n-queens/08-dead-end-2-7b6487b9.png)

*Row 3 is blocked. Rows 2 and 1 then run out of columns too.*

Back in row 2 the queen at (2,1) is removed. Column 2 gives 2 + 2 = 4, which clashes with the queen at (1,3). Column 3 is used. Row 2 has no columns left and row 1 has already tried its last column. So both calls return.

### Row 0 Moves to Column 1

Every board with a queen at (0,0) has failed. Row 0 removes it and tries column 1. Now `usedCols = {1}`, `usedDiag1 = {1}` and `usedDiag2 = {-1}`.

Row 1 checks its columns. Column 0 gives 1 + 0 = 1, which is used. Column 1 is used. Column 2 gives 1 − 2 = −1, which is used. Column 3 is safe, so place it.

![Queen at (0,1). In row 1, (1,0) has row + col = 1 used, column 1 is used and (1,2) has row − col = −1 used. Only (1,3) is safe](images/recursion-backtracking-n-queens/09-new-start-dde48c52.png)

*With row 0 on column 1, row 1 can only use column 3.*

### The First Solution

Row 2 tries column 0. It gives 2 + 0 = 2 and 2 − 0 = 2, and both are free. Place it. In row 3 columns 0 and 1 are used. Column 2 gives 3 + 2 = 5 and 3 − 2 = 1, and both are free. Place it.

Now `row = 4`, which equals n. The board **[1, 3, 0, 2]** is saved.

![Queens at (0,1), (1,3), (2,0) and (3,2). Row equals 4 so the solution 1, 3, 0, 2 is recorded](images/recursion-backtracking-n-queens/10-first-solution-2d9c853a.png)

*Row reaches 4, so the board [1, 3, 0, 2] is saved.*

| Step | Row | Columns tried | Result | colForRow so far |
|---|---|---|---|---|
| 1 | 0 | 0 | safe, place | 0 |
| 2 | 1 | 0 to 2 | 2 is safe, place | 0, 2 |
| 3 | 2 | 0 to 3 | all clash, back to row 1 | 0 |
| 4 | 1 | 3 | safe, place | 0, 3 |
| 5 | 2 | 0 to 1 | 1 is safe, place | 0, 3, 1 |
| 6 | 3 | 0 to 3 | all clash, back to row 2 | 0, 3 |
| 7 | 2 | 2 to 3 | all clash, back to row 1 | 0 |
| 8 | 1 | none left | back to row 0 | empty |
| 9 | 0 | 1 | safe, place | 1 |
| 10 | 1 | 0 to 3 | 3 is safe, place | 1, 3 |
| 11 | 2 | 0 | safe, place | 1, 3, 0 |
| 12 | 3 | 0 to 2 | 2 is safe, place | 1, 3, 0, 2 |
| 13 | 4 | none | row = n, save | **1, 3, 0, 2** |

### The Rest of the Search

The search does not stop at the first answer. It keeps going so that it finds every answer. Row 0 now tries columns 2 and 3.

![Recursion tree. Row 0 column 2 leads through row 1 column 0 and row 2 column 3 to the solution with row 3 column 1. Row 0 column 3 only reaches dead ends](images/recursion-backtracking-n-queens/11-tree-right-c726f814.png)

*Column 2 gives the second answer. Column 3 only hits dead ends.*

The second answer **[2, 0, 3, 1]** is the first one flipped left to right. So n = 4 has **2 solutions** and the search placed only 16 queens to find both.

## 6. Code Implementation

`solveNQueens(n)` returns every solution as a list of `colForRow` arrays. The helper `solve` handles one row and calls itself for the next row. `toBoard` turns one solution into strings like ".Q.." where Q marks the queen. The `main` function solves n = 4 and prints both boards.

C# uses PascalCase names and Python uses snake_case names. Go has no built-in set, so it uses a `map[int]bool` for each set.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_set>
#include <vector>
using namespace std;

void solve(int row, int n, vector<int>& colForRow,
           unordered_set<int>& usedCols,
           unordered_set<int>& usedDiag1,
           unordered_set<int>& usedDiag2,
           vector<vector<int>>& solutions) {
    if (row == n) {
        solutions.push_back(colForRow);
        return;
    }
    for (int col = 0; col < n; col++) {
        int d1 = row + col;
        int d2 = row - col;
        if (usedCols.count(col) || usedDiag1.count(d1) || usedDiag2.count(d2)) {
            continue;
        }
        colForRow[row] = col;
        usedCols.insert(col);
        usedDiag1.insert(d1);
        usedDiag2.insert(d2);
        solve(row + 1, n, colForRow, usedCols, usedDiag1, usedDiag2, solutions);
        usedCols.erase(col);
        usedDiag1.erase(d1);
        usedDiag2.erase(d2);
        colForRow[row] = -1;
    }
}

vector<vector<int>> solveNQueens(int n) {
    vector<vector<int>> solutions;
    vector<int> colForRow(n, -1);
    unordered_set<int> usedCols, usedDiag1, usedDiag2;
    solve(0, n, colForRow, usedCols, usedDiag1, usedDiag2, solutions);
    return solutions;
}

vector<string> toBoard(const vector<int>& colForRow) {
    int n = colForRow.size();
    vector<string> board;
    for (int row = 0; row < n; row++) {
        string line(n, '.');
        line[colForRow[row]] = 'Q';
        board.push_back(line);
    }
    return board;
}

int main() {
    vector<vector<int>> solutions = solveNQueens(4);
    cout << "solutions: " << solutions.size() << endl;
    for (const vector<int>& sol : solutions) {
        cout << "columns:";
        for (int col : sol) {
            cout << " " << col;
        }
        cout << endl;
        for (const string& line : toBoard(sol)) {
            cout << line << endl;
        }
    }
    return 0;
}

```

**java**

```java
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public class Main {
    static void solve(int row, int n, int[] colForRow,
            Set<Integer> usedCols,
            Set<Integer> usedDiag1,
            Set<Integer> usedDiag2,
            List<int[]> solutions) {
        if (row == n) {
            solutions.add(colForRow.clone());
            return;
        }
        for (int col = 0; col < n; col++) {
            int d1 = row + col;
            int d2 = row - col;
            if (usedCols.contains(col) || usedDiag1.contains(d1) || usedDiag2.contains(d2)) {
                continue;
            }
            colForRow[row] = col;
            usedCols.add(col);
            usedDiag1.add(d1);
            usedDiag2.add(d2);
            solve(row + 1, n, colForRow, usedCols, usedDiag1, usedDiag2, solutions);
            usedCols.remove(col);
            usedDiag1.remove(d1);
            usedDiag2.remove(d2);
            colForRow[row] = -1;
        }
    }

    static List<int[]> solveNQueens(int n) {
        List<int[]> solutions = new ArrayList<>();
        int[] colForRow = new int[n];
        Arrays.fill(colForRow, -1);
        Set<Integer> usedCols = new HashSet<>();
        Set<Integer> usedDiag1 = new HashSet<>();
        Set<Integer> usedDiag2 = new HashSet<>();
        solve(0, n, colForRow, usedCols, usedDiag1, usedDiag2, solutions);
        return solutions;
    }

    static List<String> toBoard(int[] colForRow) {
        int n = colForRow.length;
        List<String> board = new ArrayList<>();
        for (int row = 0; row < n; row++) {
            char[] line = new char[n];
            Arrays.fill(line, '.');
            line[colForRow[row]] = 'Q';
            board.add(new String(line));
        }
        return board;
    }

    public static void main(String[] args) {
        List<int[]> solutions = solveNQueens(4);
        System.out.println("solutions: " + solutions.size());
        for (int[] sol : solutions) {
            StringBuilder sb = new StringBuilder("columns:");
            for (int col : sol) {
                sb.append(" ").append(col);
            }
            System.out.println(sb);
            for (String line : toBoard(sol)) {
                System.out.println(line);
            }
        }
    }
}

```

**python**

```python
def solve(row, n, col_for_row, used_cols, used_diag1, used_diag2, solutions):
    if row == n:
        solutions.append(col_for_row[:])
        return
    for col in range(n):
        d1 = row + col
        d2 = row - col
        if col in used_cols or d1 in used_diag1 or d2 in used_diag2:
            continue
        col_for_row[row] = col
        used_cols.add(col)
        used_diag1.add(d1)
        used_diag2.add(d2)
        solve(row + 1, n, col_for_row, used_cols, used_diag1, used_diag2, solutions)
        used_cols.remove(col)
        used_diag1.remove(d1)
        used_diag2.remove(d2)
        col_for_row[row] = -1


def solve_n_queens(n):
    solutions = []
    col_for_row = [-1] * n
    used_cols, used_diag1, used_diag2 = set(), set(), set()
    solve(0, n, col_for_row, used_cols, used_diag1, used_diag2, solutions)
    return solutions


def to_board(col_for_row):
    n = len(col_for_row)
    board = []
    for row in range(n):
        line = ["."] * n
        line[col_for_row[row]] = "Q"
        board.append("".join(line))
    return board


if __name__ == "__main__":
    solutions = solve_n_queens(4)
    print("solutions:", len(solutions))
    for sol in solutions:
        print("columns:", " ".join(str(col) for col in sol))
        for line in to_board(sol):
            print(line)

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Solve(int row, int n, int[] colForRow,
        HashSet<int> usedCols,
        HashSet<int> usedDiag1,
        HashSet<int> usedDiag2,
        List<int[]> solutions)
    {
        if (row == n)
        {
            solutions.Add((int[])colForRow.Clone());
            return;
        }
        for (int col = 0; col < n; col++)
        {
            int d1 = row + col;
            int d2 = row - col;
            if (usedCols.Contains(col) || usedDiag1.Contains(d1) || usedDiag2.Contains(d2))
            {
                continue;
            }
            colForRow[row] = col;
            usedCols.Add(col);
            usedDiag1.Add(d1);
            usedDiag2.Add(d2);
            Solve(row + 1, n, colForRow, usedCols, usedDiag1, usedDiag2, solutions);
            usedCols.Remove(col);
            usedDiag1.Remove(d1);
            usedDiag2.Remove(d2);
            colForRow[row] = -1;
        }
    }

    static List<int[]> SolveNQueens(int n)
    {
        List<int[]> solutions = new List<int[]>();
        int[] colForRow = new int[n];
        Array.Fill(colForRow, -1);
        HashSet<int> usedCols = new HashSet<int>();
        HashSet<int> usedDiag1 = new HashSet<int>();
        HashSet<int> usedDiag2 = new HashSet<int>();
        Solve(0, n, colForRow, usedCols, usedDiag1, usedDiag2, solutions);
        return solutions;
    }

    static List<string> ToBoard(int[] colForRow)
    {
        int n = colForRow.Length;
        List<string> board = new List<string>();
        for (int row = 0; row < n; row++)
        {
            char[] line = new string('.', n).ToCharArray();
            line[colForRow[row]] = 'Q';
            board.Add(new string(line));
        }
        return board;
    }

    static void Main()
    {
        List<int[]> solutions = SolveNQueens(4);
        Console.WriteLine("solutions: " + solutions.Count);
        foreach (int[] sol in solutions)
        {
            Console.WriteLine("columns: " + string.Join(" ", sol));
            foreach (string line in ToBoard(sol))
            {
                Console.WriteLine(line);
            }
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func solve(row, n int, colForRow []int,
	usedCols, usedDiag1, usedDiag2 map[int]bool,
	solutions *[][]int) {
	if row == n {
		sol := make([]int, n)
		copy(sol, colForRow)
		*solutions = append(*solutions, sol)
		return
	}
	for col := 0; col < n; col++ {
		d1 := row + col
		d2 := row - col
		if usedCols[col] || usedDiag1[d1] || usedDiag2[d2] {
			continue
		}
		colForRow[row] = col
		usedCols[col] = true
		usedDiag1[d1] = true
		usedDiag2[d2] = true
		solve(row+1, n, colForRow, usedCols, usedDiag1, usedDiag2, solutions)
		delete(usedCols, col)
		delete(usedDiag1, d1)
		delete(usedDiag2, d2)
		colForRow[row] = -1
	}
}

func solveNQueens(n int) [][]int {
	solutions := [][]int{}
	colForRow := make([]int, n)
	for i := range colForRow {
		colForRow[i] = -1
	}
	usedCols := map[int]bool{}
	usedDiag1 := map[int]bool{}
	usedDiag2 := map[int]bool{}
	solve(0, n, colForRow, usedCols, usedDiag1, usedDiag2, &solutions)
	return solutions
}

func toBoard(colForRow []int) []string {
	n := len(colForRow)
	board := []string{}
	for row := 0; row < n; row++ {
		line := []byte(strings.Repeat(".", n))
		line[colForRow[row]] = 'Q'
		board = append(board, string(line))
	}
	return board
}

func main() {
	solutions := solveNQueens(4)
	fmt.Println("solutions:", len(solutions))
	for _, sol := range solutions {
		parts := []string{}
		for _, col := range sol {
			parts = append(parts, fmt.Sprint(col))
		}
		fmt.Println("columns:", strings.Join(parts, " "))
		for _, line := range toBoard(sol) {
			fmt.Println(line)
		}
	}
}

```

- `if (row == n)` is the base case. All n rows hold a safe queen, so a copy of `colForRow` is saved. Then the call returns and the loop in the row above carries on.
- `d1 = row + col` and `d2 = row - col` are the keys of the two diagonals through the cell.
- The `continue` line skips a column if any of the three sets already holds its key. This is the pruning that keeps the search small.
- The four lines after it are the choose step. The recursive call `solve(row + 1, ...)` is the explore step.
- The lines after the call are the unchoose step. They remove exactly the three keys that were added and set `colForRow[row]` back to −1.
- `toBoard` fills a row string with dots and puts a Q at `colForRow[row]`. The program prints `solutions: 2` and then the boards for columns 1 3 0 2 and 2 0 3 1.

## 7. Variations

Interviews ask N Queens in a few forms. The search stays the same and only the base case changes.

### Counting Only

N-Queens II on LeetCode asks only for the **number** of solutions. We no longer need `colForRow` or the board strings. The base case returns 1 and each row adds up what its child calls return.

This version swaps the sets for plain boolean arrays, which are faster in practice. `cols` has n cells. Each diagonal array has 2n − 1 cells, one per diagonal.

`row + col` runs from 0 to 2n − 2, so it is already a valid index. `row - col` runs from −(n − 1) to n − 1. Adding n − 1 shifts it into 0 to 2n − 2. So the code uses `d2 = row - col + n - 1`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int countFrom(int row, int n, vector<bool>& cols, vector<bool>& diag1, vector<bool>& diag2) {
    if (row == n) {
        return 1;
    }
    int count = 0;
    for (int col = 0; col < n; col++) {
        int d1 = row + col;
        int d2 = row - col + n - 1;
        if (cols[col] || diag1[d1] || diag2[d2]) {
            continue;
        }
        cols[col] = diag1[d1] = diag2[d2] = true;
        count += countFrom(row + 1, n, cols, diag1, diag2);
        cols[col] = diag1[d1] = diag2[d2] = false;
    }
    return count;
}

int totalNQueens(int n) {
    vector<bool> cols(n, false);
    vector<bool> diag1(2 * n - 1, false);
    vector<bool> diag2(2 * n - 1, false);
    return countFrom(0, n, cols, diag1, diag2);
}

int main() {
    for (int n = 1; n <= 8; n++) {
        cout << "n = " << n << ": " << totalNQueens(n) << endl;
    }
    return 0;
}

```

**java**

```java
public class Main {
    static int countFrom(int row, int n, boolean[] cols, boolean[] diag1, boolean[] diag2) {
        if (row == n) {
            return 1;
        }
        int count = 0;
        for (int col = 0; col < n; col++) {
            int d1 = row + col;
            int d2 = row - col + n - 1;
            if (cols[col] || diag1[d1] || diag2[d2]) {
                continue;
            }
            cols[col] = diag1[d1] = diag2[d2] = true;
            count += countFrom(row + 1, n, cols, diag1, diag2);
            cols[col] = diag1[d1] = diag2[d2] = false;
        }
        return count;
    }

    static int totalNQueens(int n) {
        boolean[] cols = new boolean[n];
        boolean[] diag1 = new boolean[2 * n - 1];
        boolean[] diag2 = new boolean[2 * n - 1];
        return countFrom(0, n, cols, diag1, diag2);
    }

    public static void main(String[] args) {
        for (int n = 1; n <= 8; n++) {
            System.out.println("n = " + n + ": " + totalNQueens(n));
        }
    }
}

```

**python**

```python
def count_from(row, n, cols, diag1, diag2):
    if row == n:
        return 1
    count = 0
    for col in range(n):
        d1 = row + col
        d2 = row - col + n - 1
        if cols[col] or diag1[d1] or diag2[d2]:
            continue
        cols[col] = diag1[d1] = diag2[d2] = True
        count += count_from(row + 1, n, cols, diag1, diag2)
        cols[col] = diag1[d1] = diag2[d2] = False
    return count


def total_n_queens(n):
    cols = [False] * n
    diag1 = [False] * (2 * n - 1)
    diag2 = [False] * (2 * n - 1)
    return count_from(0, n, cols, diag1, diag2)


if __name__ == "__main__":
    for n in range(1, 9):
        print(f"n = {n}: {total_n_queens(n)}")

```

**csharp**

```csharp
using System;

class Program
{
    static int CountFrom(int row, int n, bool[] cols, bool[] diag1, bool[] diag2)
    {
        if (row == n)
        {
            return 1;
        }
        int count = 0;
        for (int col = 0; col < n; col++)
        {
            int d1 = row + col;
            int d2 = row - col + n - 1;
            if (cols[col] || diag1[d1] || diag2[d2])
            {
                continue;
            }
            cols[col] = diag1[d1] = diag2[d2] = true;
            count += CountFrom(row + 1, n, cols, diag1, diag2);
            cols[col] = diag1[d1] = diag2[d2] = false;
        }
        return count;
    }

    static int TotalNQueens(int n)
    {
        bool[] cols = new bool[n];
        bool[] diag1 = new bool[2 * n - 1];
        bool[] diag2 = new bool[2 * n - 1];
        return CountFrom(0, n, cols, diag1, diag2);
    }

    static void Main()
    {
        for (int n = 1; n <= 8; n++)
        {
            Console.WriteLine("n = " + n + ": " + TotalNQueens(n));
        }
    }
}

```

**go**

```go
package main

import "fmt"

func countFrom(row, n int, cols, diag1, diag2 []bool) int {
	if row == n {
		return 1
	}
	count := 0
	for col := 0; col < n; col++ {
		d1 := row + col
		d2 := row - col + n - 1
		if cols[col] || diag1[d1] || diag2[d2] {
			continue
		}
		cols[col], diag1[d1], diag2[d2] = true, true, true
		count += countFrom(row+1, n, cols, diag1, diag2)
		cols[col], diag1[d1], diag2[d2] = false, false, false
	}
	return count
}

func totalNQueens(n int) int {
	cols := make([]bool, n)
	diag1 := make([]bool, 2*n-1)
	diag2 := make([]bool, 2*n-1)
	return countFrom(0, n, cols, diag1, diag2)
}

func main() {
	for n := 1; n <= 8; n++ {
		fmt.Printf("n = %d: %d\n", n, totalNQueens(n))
	}
}

```

It prints the counts for n = 1 to 8: 1, 0, 0, 2, 10, 4, 40 and 92. Boards of size 2 and 3 have no solution at all.

### Board Strings

N-Queens on LeetCode wants every board as a list of strings. That is exactly what `toBoard` builds from each saved `colForRow` in section 6.

### Mirror Symmetry

Flip any valid board left to right and you get another valid board. So for counting you can try only the left half of the columns in row 0 and double the result.

When n is odd the middle column of row 0 is its own mirror. Count those boards once and do not double them. This roughly halves the work but no interviewer expects it.

> **Note:** To stop at the first solution, make `solve` return a boolean. Return true at the base case and return true at once when a child call returns true. Just returning from the base case does not stop the search. The loop in the row above still tries its other columns.

## 8. Time and Space Complexity

The exact number of steps has no simple formula. A safe upper bound comes from counting the choices row by row.

Row 0 has at most n columns. Row 1 cannot reuse the column of row 0, so it has at most n − 1. Row 2 has at most n − 2 and so on. So there are at most about n! partial boards.

Each partial board loops over n columns. So the time is **O(n × n!)**. People often write it simply as O(n!).

| Approach | Time | Space | Why |
|---|---|---|---|
| One queen per row, check at the end | O(nⁿ × n²) | O(n) | nⁿ boards, each checked pair by pair |
| Backtracking with three sets | O(n × n!) | O(n) | at most n! partial boards, n columns each |
| Building the board strings | O(S × n²) extra | O(S × n²) | S solutions with n strings of length n |

The bound is loose because pruning cuts most branches. For n = 8 the value of n! is 40,320 but the search places only 2,056 queens. The one per row naive way would build 16,777,216 boards.

Space is O(n) apart from the output. `colForRow` has n cells and each set holds at most n keys. The recursion also goes n calls deep.

The output can be much bigger than that. With S solutions the saved boards take O(S × n²) space. For example n = 8 has S = 92.

## 9. Common Mistakes

These are the bugs beginners hit most often in N Queens.

- **Checking only one diagonal.** Queens can then attack along the other diagonal and wrong boards get printed. Fix: check both `row + col` and `row - col`.
- **Forgetting to unchoose.** A key left in a set keeps blocking cells after its queen is gone. Fix: after the recursive call remove the same three keys you added.
- **Saving a reference instead of a copy.** Later steps change `colForRow` and every saved answer ends up wrong. Fix: save a copy, such as `colForRow.clone()` in Java or `col_for_row[:]` in Python.
- **Thinking a return stops the search.** Returning from the base case ends only that one call. Fix: if you need one answer, return a boolean and stop as soon as a child call returns true.
- **Scanning the board for every check.** Looping over all earlier queens costs O(n) per check. Fix: keep the three sets or boolean arrays for O(1) checks.
- **Negative array index.** `row - col` can be negative, so `diag2[row - col]` crashes. Fix: use `row - col + n - 1` as the index.

## 10. When To Use It

Look for these signals in the problem statement.

- You must **place** or **pick** items one by one under rules that forbid some pairs.
- The question asks for **all** valid arrangements, their **count** or any one of them.
- A half built answer can already be judged as broken. That is what makes pruning possible.
- The input is small. LeetCode 51 allows n only up to 9, because the search grows like n!.

![Decision: if items must be placed under rules and a partial choice can already break a rule, use backtracking with O(1) conflict checks](images/recursion-backtracking-n-queens/12-when-to-use-11d6c4f0.png)

*If a half built answer can already break a rule, backtracking with fast checks fits.*

### Classic Problems

- N-Queens, LeetCode 51 (every board as strings, the example above)
- N-Queens II, LeetCode 52 (count only)
- Sudoku Solver, LeetCode 37 (row, column and box checks like the three sets)
- Word Search, LeetCode 79 (backtracking on a grid)
- Combination Sum, LeetCode 39 (choose, explore and unchoose on numbers)

## 11. Key Takeaways

- N Queens places n queens on an n × n board so that no two share a row, a column or a diagonal.
- Put exactly one queen in each row. Then the only choice left is the column for each row.
- Cells on one diagonal share `row + col` and cells on the other share `row - col`. Three sets make every safety check O(1).
- Backtracking is choose, explore and unchoose. Unchoose must remove exactly what choose added.
- One early clash cuts off a whole branch. For n = 8 the search places 2,056 queens instead of building 16,777,216 boards.
- Time is O(n × n!) at worst and space is O(n) apart from the output. n = 4 has 2 solutions and n = 8 has 92.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [N-Queens](https://leetcode.com/problems/n-queens/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/n-queens.md) |
| 2 | [N-Queens II](https://leetcode.com/problems/n-queens-ii/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/n-queens-ii.md) |
