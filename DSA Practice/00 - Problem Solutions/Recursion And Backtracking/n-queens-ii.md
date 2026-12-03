# N-Queens II

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: backtracking, recursion · Category: Recursion And Backtracking

> Brute force to optimized: checking every permutation of columns versus backtracking that rejects a queen as soon as it is attacked.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/n-queens-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/n-queens-ii

## 1. Problem Statement

**Problem Summary:** Count the ways to place n queens on an n x n board so that no two queens share a row, a column or a diagonal.

| Aspect | Detail |
|---|---|
| Input | An integer n with 1 <= n <= 9 |
| Output | The number of valid boards |
| Key Insight | One queen per row; a column, a diagonal (r - c) and an anti diagonal (r + c) can each be used once |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Place pieces so none attack each other" | Constraint satisfaction: backtracking |
| "Return the number of solutions" | Count the leaves of the search tree |
| Tiny n (at most 9) | An exponential search with good pruning is expected |

---

## 3. Understand the Problem

Since a queen attacks its whole row, no row can hold two queens, and with n queens on n rows each row holds exactly one. So a board is described by choosing a column for every row. The choice is valid when no two rows use the same column and no two queens are on the same diagonal. Squares on one diagonal (going down and right) share the value r - c, and squares on one anti diagonal (going down and left) share the value r + c. We count how many column choices satisfy all three rules.

> **Analogy: Seating Guests in a Hall**
> 
> Picture n rows of n seats where each row must seat one guest, and no two guests may sit in the same column or along the same slanted line. You seat guests row by row. The moment a guest has no allowed seat, you go back and move the previous guest instead of finishing a seating chart that is already broken.

---

## 4. Understand with Examples

### Example: n = 4

Only two column choices work: rows take columns [1,3,0,2] or [2,0,3,1]. Every other choice puts two queens on a shared column or diagonal, so the answer is 2.

### Example: n = 1

One queen on one square is always safe, so the answer is 1.

### Example: n = 2 and n = 3

Every placement has two queens on a diagonal, so the answer is 0 for both.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Exactly one queen per row, so a board is a list cols where cols[r] is the column of the queen in row r.  
>   
> Observation 2: No two rows share a column, so cols is a permutation of 0 to n - 1.  
>   
> Observation 3: Two queens (r1, c1) and (r2, c2) share a diagonal exactly when |c1 - c2| == |r1 - r2|, which is the same as r1 - c1 == r2 - c2 or r1 + c1 == r2 + c2.  
>   
> Observation 4: If the first few rows already contain two attacking queens, no way of filling the remaining rows can fix that.

The second observation gives a brute force over permutations, and the last one tells us how to cut the search short.

---

## 6. Brute Force Solution

Try every permutation of the columns 0 to n - 1 as the queens' columns for rows 0 to n - 1. Rows and columns are then automatically distinct. For each permutation, check every pair of rows for a shared diagonal, and count the permutations that pass.

**python**

```python
from itertools import permutations

def total_n_queens(n):
    count = 0
    for cols in permutations(range(n)):
        ok = True
        for r1 in range(n):
            for r2 in range(r1 + 1, n):
                if abs(cols[r1] - cols[r2]) == r2 - r1:
                    ok = False
                    break
            if not ok:
                break
        if ok:
            count += 1
    return count
```

**java**

```java
class Solution {
    private int count;

    public int totalNQueens(int n) {
        count = 0;
        permute(new int[n], new boolean[n], 0, n);
        return count;
    }

    private void permute(int[] cols, boolean[] used, int row, int n) {
        if (row == n) {
            if (valid(cols, n)) count++;
            return;
        }
        for (int c = 0; c < n; c++) {
            if (used[c]) continue;
            used[c] = true;
            cols[row] = c;
            permute(cols, used, row + 1, n);
            used[c] = false;
        }
    }

    private boolean valid(int[] cols, int n) {
        for (int r1 = 0; r1 < n; r1++) {
            for (int r2 = r1 + 1; r2 < n; r2++) {
                if (Math.abs(cols[r1] - cols[r2]) == r2 - r1) return false;
            }
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int totalNQueens(int n) {
        vector<int> cols(n);
        iota(cols.begin(), cols.end(), 0);
        int count = 0;
        do {
            bool ok = true;
            for (int r1 = 0; r1 < n && ok; r1++) {
                for (int r2 = r1 + 1; r2 < n; r2++) {
                    if (abs(cols[r1] - cols[r2]) == r2 - r1) {
                        ok = false;
                        break;
                    }
                }
            }
            if (ok) count++;
        } while (next_permutation(cols.begin(), cols.end()));
        return count;
    }
};
```

### Why the code is written this way

- A permutation gives every row a different column, so rows and columns never clash.
- Only the diagonal rule is left, and |c1 - c2| == r2 - r1 is exactly the test for two queens on one diagonal.
- Each valid permutation is one distinct board, so counting permutations that pass counts solutions.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n! * n^2). For n = 9 that is 362880 permutations with up to 36 pair checks each.  
> **Space:** O(n).

**Limitation:** it always builds a full board before checking anything. If the queens in rows 0 and 1 already attack each other, all (n - 2)! ways of finishing that board are still generated and rejected one by one.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Check safety while placing, not after. Place queens row by row. Before putting a queen at (row, c), test three boolean arrays: cols[c], diag[row - c + n - 1] and anti[row + c]. If any is set, the square is attacked and the whole subtree is skipped. Otherwise mark the three arrays, recurse into row + 1, and unmark them when coming back. Reaching row == n means all n queens are placed safely, which is one solution. The shift n - 1 keeps row - c in the range 0 to 2n - 2, and each test is O(1).

Backtracking with column and diagonal markers prunes every attacked square immediately and counts the full boards.

---

## 9. Optimized Solution

### Dry run for n = 4

| Step | Queen in row 0 | Placements tried in later rows | Result |
|---|---|---|---|
| 1 | (0,0) | row 1 takes (1,2) | row 2 has no safe column, undo (1,2) |
| 2 | (0,0) | row 1 takes (1,3), row 2 takes (2,1) | row 3 has no safe column, undo back to row 0 |
| 3 | (0,1) | (1,3), (2,0), (3,2) | all 4 rows filled, count = 1 |
| 4 | (0,2) | (1,0), (2,3), (3,1) | all 4 rows filled, count = 2 |
| 5 | (0,3) | mirror image of (0,0), every branch dies | final count = 2 |

**python**

```python
def total_n_queens(n):
    cols = [False] * n
    diag = [False] * (2 * n - 1)
    anti = [False] * (2 * n - 1)

    def place(row):
        if row == n:
            return 1
        count = 0
        for c in range(n):
            d, a = row - c + n - 1, row + c
            if cols[c] or diag[d] or anti[a]:
                continue
            cols[c] = diag[d] = anti[a] = True
            count += place(row + 1)
            cols[c] = diag[d] = anti[a] = False
        return count

    return place(0)
```

**java**

```java
class Solution {
    private boolean[] cols, diag, anti;
    private int n;

    public int totalNQueens(int n) {
        this.n = n;
        cols = new boolean[n];
        diag = new boolean[2 * n - 1];
        anti = new boolean[2 * n - 1];
        return place(0);
    }

    private int place(int row) {
        if (row == n) return 1;
        int count = 0;
        for (int c = 0; c < n; c++) {
            int d = row - c + n - 1, a = row + c;
            if (cols[c] || diag[d] || anti[a]) continue;
            cols[c] = diag[d] = anti[a] = true;
            count += place(row + 1);
            cols[c] = diag[d] = anti[a] = false;
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int totalNQueens(int n) {
        this->n = n;
        cols.assign(n, false);
        diag.assign(2 * n - 1, false);
        anti.assign(2 * n - 1, false);
        return place(0);
    }

private:
    int n;
    vector<bool> cols, diag, anti;

    int place(int row) {
        if (row == n) return 1;
        int count = 0;
        for (int c = 0; c < n; c++) {
            int d = row - c + n - 1, a = row + c;
            if (cols[c] || diag[d] || anti[a]) continue;
            cols[c] = diag[d] = anti[a] = true;
            count += place(row + 1);
            cols[c] = diag[d] = anti[a] = false;
        }
        return count;
    }
};
```

### Why This Works

Each row gets exactly one queen and the three arrays record which columns, diagonals and anti diagonals are already taken, so a queen is only placed on a square no earlier queen attacks. Any full board found this way is valid, and every valid board is found because the search tries every safe column in every row. Distinct boards follow distinct paths in the recursion, so each one is counted once.

> **Time and Space Complexity**
> 
> **Time:** O(n!) in the worst case, and much less in practice because attacked squares are cut immediately. For n = 9 only a few thousand nodes are visited.  
> **Space:** O(n) for the three arrays and the recursion stack.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every permutation | O(n! * n^2) | O(n) | Correct, explains the structure, but checks too late. |
| Backtracking with boolean arrays | O(n!) worst case, heavily pruned | O(n) | Recommended. |
| Backtracking with bitmasks | Same search, faster constant | O(n) | Great follow up for speed. |

---

## 11. Key Takeaways

For placement puzzles, encode each constraint as something you can mark and unmark in O(1). Here a queen uses one column, one r - c diagonal and one r + c anti diagonal. Checking constraints while building the answer, instead of at the end, is what turns a permutation scan into a fast backtracking search.

### Common Mistakes

- Using row - c directly as an index; it can be negative, so shift it by n - 1.
- Forgetting to unmark the three arrays after the recursive call.
- Mixing up the two diagonals: one is constant in r - c, the other in r + c.
- Expecting symmetric boards to be merged; LeetCode counts mirror images as different solutions (n = 4 gives 2, not 1).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | 1 solution. |
| n = 2 and n = 3 | 0 solutions. |
| n = 4 | 2 solutions. |
| n = 8 | 92 solutions. |
| n = 9 | 352 solutions, the largest input. |

### Interview Tips

Start by saying "one queen per row", which reduces the problem to choosing columns. Then explain the r - c and r + c trick for diagonals. Interviewers mainly want to see clean marking and unmarking in the recursion.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"make it faster"**, think: bitmasks. Keep the taken columns and diagonals as integers, compute the free squares as ~(cols | d1 | d2) & full, take the lowest bit with free & -free, and shift the diagonal masks by one when moving to the next row.

### Interview Follow-up Questions

- How would you return the boards themselves (N-Queens)?
- How would you use the left right symmetry to do only half of the work?
- How would you write the bitmask version?

### Pattern Connections

- N-Queens (same search, but build and return the boards).
- Sudoku Solver (backtracking with row, column and box markers).
- Permutations (the search space behind the brute force).

> **Complexity Summary**
> 
> The permutation check is O(n! * n^2); backtracking with column and diagonal markers is O(n!) in the worst case but prunes most of the tree, using O(n) space.

---

## 12. Final Summary

- **Pattern:** backtracking, one queen per row.
- **Markers:** column c, diagonal r - c + n - 1, anti diagonal r + c.
- **Count:** add 1 when row == n.
- **Time:** O(n!) worst case; **Space:** O(n).

---

# Practice in the code editor

## Problem

The n-queens puzzle is the problem of placing n queens on an n x n chessboard such that no two queens attack each other.

Given an integer n, return the number of distinct solutions to the n-queens puzzle.

A queen attacks every square in its row, in its column and on both of its diagonals. So in a valid placement no two queens share a row, a column or a diagonal.

Two solutions are distinct when there is at least one square that holds a queen in one of them and is empty in the other. Mirror images and rotations of a board are counted as different solutions.

Input format: one line with the integer n.

Output format: a single integer, the number of distinct solutions.

## Examples

**Example 1**

```
Input:  n = 4
Output: 2
```

There are two distinct solutions to the 4-queens puzzle: [".Q..","...Q","Q...","..Q."] and ["..Q.","Q...","...Q",".Q.."], where Q is a queen and . is an empty square.
**Example 2**

```
Input:  n = 1
Output: 1
```

A single queen on a 1 x 1 board attacks nothing, so there is exactly one solution.

## Constraints

- `1 <= n <= 9`

## Hints

<details><summary>Hint 1</summary>

Every row must hold exactly one queen, so place the queens row by row and only choose a column for each row.

</details>

<details><summary>Hint 2</summary>

A square (r, c) is attacked through its column c, its diagonal r - c and its anti diagonal r + c. Keep three boolean arrays to test a square in O(1).

</details>

<details><summary>Hint 3</summary>

When all n rows hold a queen, count one solution, then undo the last queen and try the next column (backtracking).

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
4
```

Expected output:

```
2
```
**Test 2**

Input:

```
1
```

Expected output:

```
1
```

