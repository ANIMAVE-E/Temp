# N-Queens

Difficulty: **Advanced** · Level 2 · 11 min read · Tags: backtracking, recursion, array · Category: Recursion And Backtracking

> Brute force to optimized: validating complete assignments at the end versus row-by-row backtracking with immediate O(1) conflict pruning.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/n-queens  
Code editor: https://algorithmxlr8.io/solve-dsa/n-queens

## 1. Problem Statement

**Problem Summary:** Given an integer n, return all distinct ways to place n queens on an n by n chessboard so that no two queens attack each other (no two share a row, column, or diagonal). Each solution is represented as a list of strings, where "Q" marks a queen and "." marks an empty space.

![](../images/n-queens/1785415953901-717689605.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, the board size (and number of queens to place) |
| Output | Every distinct valid board configuration, as lists of row strings |
| Goal | Place one queen per row, avoiding column and diagonal conflicts |
| Constraints | 1 <= n <= 9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Place items one per row, satisfying constraints against previously placed items" | Backtracking, placing one queen per row and pruning branches that violate constraints immediately |
| Board/grid constraint satisfaction with row, column, diagonal rules | Track used columns and diagonals with sets for O(1) conflict checks |

---

## 3. Understand the Problem

Since no two queens can share a row, exactly one queen must be placed in each of the n rows. The task reduces to choosing, for each row in turn, a column that does not conflict with any queen already placed in an earlier row, via a shared column or a shared diagonal.

> **Analogy: Seating Guests Who Cannot See Each Other**
> 
> Picture seating one guest per row of a theater, where guests seated along the same column, or along a diagonal line of sight, would be uncomfortable. This problem asks for every way to seat one guest per row so no two share a column or diagonal line of sight.

![](../images/n-queens/1785415955715-534533260.png)

*One queen per row is forced; only column and diagonal conflicts need checking against earlier rows*

---

## 4. Understand with Examples

### Example: n = 4

There are 2 distinct solutions: [".Q..","...Q","Q...","..Q."] and ["..Q.","Q...","...Q",".Q.."].

---

## 5. How Should We Think?

Before considering full-board placements, notice that placing queens row by row, and immediately rejecting any column that conflicts with an already-placed queen, avoids ever exploring a branch that is already invalid, the essence of backtracking with pruning.

> 💡 **Building the Intuition**
> 
> Observation 1: Since one queen must occupy each row, the recursion can proceed row by row: at row r, try every column, and recurse to row r+1 only for columns that do not conflict with previously placed queens.  
>   
> Observation 2: A column conflict is simply "has this column index already been used by an earlier row." A same-diagonal conflict (top-left to bottom-right) occurs when (row - col) is the same for two queens; a same-anti-diagonal conflict (top-right to bottom-left) occurs when (row + col) is the same for two queens.  
>   
> Observation 3: Maintaining three sets, used columns, used (row-col) diagonal identifiers, and used (row+col) anti-diagonal identifiers, lets each conflict check happen in O(1), avoiding the need to scan previously placed queens explicitly.  
>   
> Observation 4: The base case is reaching row n, meaning n queens have been successfully placed with no conflicts, at which point the current board configuration is a valid solution to record.

This leads to backtracking row by row, tracking used columns, used (row-col) diagonals, and used (row+col) anti-diagonals in three sets, skipping any column that conflicts, and recording the board once all n rows are filled.

---

## 6. Brute Force Solution

A more literal brute force would try every combination of n column choices (one per row) and check all pairwise attacks at the end, rather than pruning as soon as a conflict is found.

### Step by step algorithm

- Try every combination of column choices for each row (n^n combinations in the most naive framing).
- For each complete assignment, check every pair of queens for row, column, or diagonal conflicts.
- Keep only assignments with no conflicts at all.

**python**

```python
def solve_n_queens_brute(n):
    def is_valid(cols):
        for i in range(len(cols)):
            for j in range(i + 1, len(cols)):
                if cols[i] == cols[j] or abs(cols[i] - cols[j]) == j - i:  # check all pairs
                    return False
        return True

    def generate(cols):
        if len(cols) == n:
            if is_valid(cols):
                yield cols[:]
            return
        for c in range(n):
            cols.append(c)
            yield from generate(cols)
            cols.pop()

    result = []
    for cols in generate([]):
        board = ['.' * c + 'Q' + '.' * (n - c - 1) for c in cols]
        result.append(board)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static boolean isValid(List<Integer> cols) {
        for (int i = 0; i < cols.size(); i++)
            for (int j = i + 1; j < cols.size(); j++)
                if (cols.get(i).equals(cols.get(j)) || Math.abs(cols.get(i) - cols.get(j)) == j - i)  // check all pairs
                    return false;
        return true;
    }
    // Full combination generation omitted for brevity; conceptually generates all n^n
    // column assignments (one per row) and filters using isValid at the end.
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isValid(vector<int>& cols) {
    for (int i = 0; i < (int)cols.size(); i++)
        for (int j = i + 1; j < (int)cols.size(); j++)
            if (cols[i] == cols[j] || abs(cols[i] - cols[j]) == j - i)  // check all pairs
                return false;
    return true;
}
// Full combination generation omitted for brevity; conceptually generates all n^n
// column assignments (one per row) and filters using isValid at the end.
```

### Why the code is written this way

- Generating every combination of column assignments first, then validating only at the end, wastes enormous effort exploring branches that are already invalid partway through.
- Checking all pairs for conflicts, rather than checking a new queen only against already-placed ones during construction, repeats work.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^n times n squared) in the worst framing, generating all combinations and checking all pairs.  
> **Space:** O(n) recursion depth, plus O(n squared) for storing combinations before filtering.

**Limitation:** exploring full assignments before checking validity wastes enormous effort on invalid partial placements; pruning immediately upon detecting a conflict (during row-by-row placement) avoids ever completing an invalid branch.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why immediate pruning matters: as soon as placing a queen in a given row/column conflicts with any earlier queen, every possible completion of that branch is guaranteed invalid, so there is no reason to place any further queens down that path.  
>   
> What to track for O(1) conflict checks: a set of used columns; a set of used (row - col) values (identifying which diagonal each queen occupies); a set of used (row + col) values (identifying which anti-diagonal each queen occupies).  
>   
> How the recursion proceeds: at row r, for each column c not in any of the three used sets, place the queen (add to all three sets), recurse to row r+1, then remove it from all three sets (undo) before trying the next column.  
>   
> The core idea: prune illegal branches the moment a conflict is detected, using O(1) set membership checks, instead of validating a complete assignment only at the very end.

Backtrack row by row, using three sets (columns, diagonals via row-col, anti-diagonals via row+col) to check conflicts in O(1) per column tried, recording the board once all n rows are successfully filled.

---

## 9. Optimized Solution

### Dry run for n = 4 (first solution found)

| Row | Column chosen | Sets updated |
|---|---|---|
| 0 | 1 | cols={1}, diag1(row-col)={-1}, diag2(row+col)={1} |
| 1 | 3 | cols={1,3}, diag1={-1,-2}, diag2={1,4} |
| 2 | 0 | cols={1,3,0}, diag1={-1,-2,2}, diag2={1,4,2} |
| 3 | 2 | cols={1,3,0,2}, diag1={-1,-2,2,1}, diag2={1,4,2,5} -> solution ".Q..","...Q","Q...","..Q." |

![](../images/n-queens/1785415958753-584608353.png)

*Backtrack row by row; use sets for columns and both diagonal directions to skip conflicting columns instantly*

**python**

```python
def solve_n_queens(n):
    result = []
    cols, diag1, diag2 = set(), set(), set()   # diag1: row-col, diag2: row+col
    board = [['.'] * n for _ in range(n)]

    def backtrack(row):
        if row == n:
            result.append([''.join(r) for r in board])
            return
        for col in range(n):
            if col in cols or (row - col) in diag1 or (row + col) in diag2:
                continue                                  # pruned: conflict detected immediately
            cols.add(col); diag1.add(row - col); diag2.add(row + col)
            board[row][col] = 'Q'
            backtrack(row + 1)
            board[row][col] = '.'
            cols.remove(col); diag1.remove(row - col); diag2.remove(row + col)   # undo

    backtrack(0)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<List<String>> result = new ArrayList<>();
    static Set<Integer> cols = new HashSet<>(), diag1 = new HashSet<>(), diag2 = new HashSet<>();
    static char[][] board;

    static List<List<String>> solveNQueens(int n) {
        board = new char[n][n];
        for (char[] row : board) Arrays.fill(row, '.');
        backtrack(0, n);
        return result;
    }

    static void backtrack(int row, int n) {
        if (row == n) {
            List<String> snapshot = new ArrayList<>();
            for (char[] r : board) snapshot.add(new String(r));
            result.add(snapshot);
            return;
        }
        for (int col = 0; col < n; col++) {
            if (cols.contains(col) || diag1.contains(row - col) || diag2.contains(row + col)) continue;  // pruned
            cols.add(col); diag1.add(row - col); diag2.add(row + col);
            board[row][col] = 'Q';
            backtrack(row + 1, n);
            board[row][col] = '.';
            cols.remove(col); diag1.remove(row - col); diag2.remove(row + col);  // undo
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<string>> result;
set<int> cols, diag1, diag2;
vector<string> board;

void backtrack(int row, int n) {
    if (row == n) { result.push_back(board); return; }
    for (int col = 0; col < n; col++) {
        if (cols.count(col) || diag1.count(row - col) || diag2.count(row + col)) continue;  // pruned
        cols.insert(col); diag1.insert(row - col); diag2.insert(row + col);
        board[row][col] = 'Q';
        backtrack(row + 1, n);
        board[row][col] = '.';
        cols.erase(col); diag1.erase(row - col); diag2.erase(row + col);   // undo
    }
}

vector<vector<string>> solveNQueens(int n) {
    board.assign(n, string(n, '.'));
    backtrack(0, n);
    return result;
}
```

### Why This Works

Because exactly one queen occupies each row, the search only needs to choose a column per row, and the three sets (columns, row-col diagonals, row+col anti-diagonals) fully capture every possible conflict a new queen could have with any previously placed queen, in O(1) per check. Pruning invalid columns immediately, rather than after completing a full assignment, means the search never wastes time exploring a branch that is already doomed.

> **Time and Space Complexity**
> 
> **Time:** O(n!) in the worst case (bounded further by pruning in practice), since each row narrows the valid columns.  
> **Space:** O(n) for the three sets and the board, plus recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate all assignments, validate at the end | O(n^n times n squared) | O(n squared) | Correct, but explores vastly more invalid branches than necessary. |
| Row-by-row backtracking with O(1) conflict sets | O(n!) worst case, pruned in practice | O(n) | The expected, efficient, and standard solution. |

---

## 11. Key Takeaways

N-Queens is the canonical example of constraint-satisfaction backtracking with immediate pruning: placing one queen per row and rejecting conflicting columns instantly, rather than validating only complete assignments.

### Common Mistakes

- Forgetting one of the three conflict types (column, or either diagonal direction), leading to invalid boards being accepted.
- Mixing up (row - col) and (row + col) for the two diagonal directions.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | A single trivial solution: one queen on the only square. |
| n = 2 or n = 3 | No solutions exist; the result is an empty list. |

### Interview Tips

Explicitly identifying the three distinct conflict types up front (column, main diagonal via row-col, anti-diagonal via row+col) before writing code shows a clear, structured understanding of the constraint model.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"place items with row/column/diagonal constraints"**, think: backtrack row by row, track conflicts with O(1) sets, prune immediately.

### Interview Follow-up Questions

- How would you solve N-Queens II (just count the number of solutions, without constructing the boards)?
- How would you use bitmasking instead of sets to represent used columns and diagonals for extra speed?

### Pattern Connections

- Sudoku Solver, a related constraint-satisfaction backtracking problem with row, column, and box constraints.
- Any grid-placement problem with row/column/diagonal exclusivity rules.

> **Complexity Summary**
> 
> The unpruned brute force is astronomically slower; the row-by-row backtracking approach with O(1) conflict sets runs in O(n!) worst-case time (heavily pruned in practice) and O(n) space.

---

## 12. Final Summary

- **Pattern:** row-by-row backtracking with immediate pruning via O(1) conflict-tracking sets.
- **Core Idea:** track used columns, row-col diagonals, and row+col anti-diagonals; skip any column already conflicting; recurse row by row; record a solution when all n rows are filled.
- **Time:** O(n^n times n squared) for the unpruned brute force, O(n!) worst case (pruned in practice) for the optimized approach.
- **Space:** O(n squared) versus O(n).
- **Most Important Observation:** pruning a conflicting branch the instant it is detected avoids wasting time on any doomed continuation.
- **Interview Difficulty:** a classic, canonical backtracking-with-pruning problem.
- **One line memory trick:** one queen per row; track columns and both diagonals; skip conflicts instantly.

---

# Practice in the code editor

## Problem

The n-queens puzzle is the problem of placing n queens on an n x n chessboard such that no two queens attack each other.

Given an integer n, return all distinct solutions to the n-queens puzzle.

Each solution contains a distinct board configuration of the n-queens' placement, where 'Q' and '.' both indicate a queen and an empty space, respectively.

Two queens attack each other when they share a row, a column, or a diagonal in either direction. So in every solution each row and each column holds exactly one queen, and no two queens lie on the same diagonal.

LeetCode accepts the solutions in any order, but on this site the order is fixed. Print the solutions sorted by the column of the queen in the first row, then by the column of the queen in the second row, and so on. This is exactly the order in which a backtracking search finds them when it places one queen per row from top to bottom and tries the columns of each row from left to right. If there is no solution (n = 2 or n = 3), print nothing.

Input format: A single line containing the integer n.

Output format: Print every solution as n lines of n characters each, using Q for a queen and . for an empty square, rows from top to bottom. Separate consecutive solutions with one blank line.

## Examples

**Example 1**

```
Input:  n = 4
Output: [[".Q..","...Q","Q...","..Q."],["..Q.","Q...","...Q",".Q.."]]
```

There exist two distinct solutions to the 4-queens puzzle. Counting columns from 0, the first solution has its queens in columns 1, 3, 0, 2 from the top row down, and the second has them in columns 2, 0, 3, 1. The first is printed first because its top row queen is further left. Each board is printed as 4 lines, with a blank line between the two boards.
**Example 2**

```
Input:  n = 1
Output: [["Q"]]
```

A 1 x 1 board has exactly one solution: a single queen on the only square.

## Constraints

- `1 <= n <= 9`

## Hints

<details><summary>Hint 1</summary>

Place exactly one queen per row.

</details>

<details><summary>Hint 2</summary>

Track used columns, row-col diagonals, and row+col anti-diagonals with sets for O(1) conflict checks.

</details>

<details><summary>Hint 3</summary>

Prune a column immediately if it conflicts with any of the three tracked sets.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // Print each solution as n lines, blank line between solutions.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();

        // Write your solution here.
        // Print each solution as n lines, blank line between solutions.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print each solution as n lines, blank line between solutions.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print each solution as n lines, blank line between solutions.

```

## Sample test cases

**Test 1**

Input:

```
4
```

Expected output:

```
.Q..
...Q
Q...
..Q.

..Q.
Q...
...Q
.Q..
```

