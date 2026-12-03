# Maximum Students Taking Exam

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: dynamic programming, bitmask, matrix · Category: Graphs

> Brute force to optimized: trying every seat one by one versus a row by row DP over bitmasks.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-students-taking-exam  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-students-taking-exam

## 1. Problem Statement

**Problem Summary:** In an m x n classroom some seats are broken. Seat as many students as possible on good seats so that no student has another student directly to the left, right, upper left or upper right.

| Aspect | Detail |
|---|---|
| Input | An m x n grid seats of '.' (good) and '#' (broken), with m and n at most 8 |
| Output | The maximum number of students that can sit with no cheating possible |
| Key Insight | A row only interacts with the row above it, and a row of at most 8 seats fits in an 8 bit mask |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Grid width at most 8 | Encode a whole row as a bitmask |
| Conflicts only inside a row and with the previous row | DP row by row with the previous row's mask as the state |
| "Maximum number of cells with no conflicts" | Independent set on a narrow grid, solved by a row profile DP |

---

## 3. Understand the Problem

A student at (i, j) can see (i, j - 1), (i, j + 1), (i - 1, j - 1) and (i - 1, j + 1). Since no cheating may be possible, none of those seats may be used when (i, j) is used. Looking at pairs of students, two students may not sit side by side in one row, and may not sit on diagonal seats of two consecutive rows. Students directly in front or behind are fine. Every rule links a row only to itself and to the row above, so once we know which seats the previous row used, the choice for the current row does not depend on anything earlier.

> **Analogy: Seating Guests Row by Row**
> 
> A planner fills a hall one row at a time. For each new row she only has to look at who sits in the row just before it, never two rows back. So for every possible pattern of the previous row she remembers the best head count so far, and builds the next row on top of it.

---

## 4. Understand with Examples

### Example: seats = ["#.##.#", ".####.", "#.##.#"]

Rows 0 and 2 have good seats in columns 1 and 4, and row 1 in columns 0 and 5. Column 0 is diagonal to column 1 and column 5 is diagonal to column 4, so row 1 stays empty while rows 0 and 2 take two students each: 4.

### Example: seats = ["#...#", ".#.#.", "..#..", ".#.#.", "#...#"]

Columns 0, 2 and 4 hold 10 good seats in total. Students in the same column never see each other, and these columns are two apart, so all 10 seats can be used.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The choice for a row can be stored as a bitmask: bit j is 1 when a student sits in column j.  
>   
> Observation 2: A mask cur is allowed in row i if it only uses good seats (cur & ~good[i] == 0) and has no two adjacent bits (cur & (cur > 1) & prev is non zero; these are the upper right and upper left views.  
>   
> Observation 4: With n <= 8 there are at most 256 masks per row, so checking every pair of masks of two consecutive rows costs only 65,536 checks.

So we can carry, from one row to the next, the best total for each possible mask of the last row, which is a DP with at most 256 states per row.

---

## 6. Brute Force Solution

Visit the seats in row major order and, for every good seat, either seat a student there or leave it empty. A student may be seated only if the seats to the left, upper left and upper right, which are already decided, are empty. Every complete set of choices is a valid seating, and we keep the largest one.

**python**

```python
def max_students(seats):
    m, n = len(seats), len(seats[0])
    taken = [[False] * n for _ in range(m)]

    def free(i, j):
        return not (0 <= i < m and 0 <= j < n and taken[i][j])

    def place(cell):
        if cell == m * n:
            return 0
        i, j = divmod(cell, n)
        best = place(cell + 1)
        if seats[i][j] == "." and free(i, j - 1) and free(i - 1, j - 1) and free(i - 1, j + 1):
            taken[i][j] = True
            best = max(best, 1 + place(cell + 1))
            taken[i][j] = False
        return best

    return place(0)
```

**java**

```java
class Solution {
    private char[][] seats;
    private boolean[][] taken;
    private int m, n;

    private boolean free(int i, int j) {
        return i < 0 || j < 0 || j >= n || !taken[i][j];
    }

    private int place(int cell) {
        if (cell == m * n) return 0;
        int i = cell / n, j = cell % n;
        int best = place(cell + 1);
        if (seats[i][j] == '.' && free(i, j - 1) && free(i - 1, j - 1) && free(i - 1, j + 1)) {
            taken[i][j] = true;
            best = Math.max(best, 1 + place(cell + 1));
            taken[i][j] = false;
        }
        return best;
    }

    public int maxStudents(char[][] seats) {
        this.seats = seats;
        m = seats.length;
        n = seats[0].length;
        taken = new boolean[m][n];
        return place(0);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int m, n;
    vector<vector<bool>> taken;

    bool freeSeat(int i, int j) {
        return i < 0 || j < 0 || j >= n || !taken[i][j];
    }

    int place(vector<vector<char>>& seats, int cell) {
        if (cell == m * n) return 0;
        int i = cell / n, j = cell % n;
        int best = place(seats, cell + 1);
        if (seats[i][j] == '.' && freeSeat(i, j - 1) && freeSeat(i - 1, j - 1) && freeSeat(i - 1, j + 1)) {
            taken[i][j] = true;
            best = max(best, 1 + place(seats, cell + 1));
            taken[i][j] = false;
        }
        return best;
    }

public:
    int maxStudents(vector<vector<char>>& seats) {
        m = seats.size();
        n = seats[0].size();
        taken.assign(m, vector<bool>(n, false));
        return place(seats, 0);
    }
};
```

### Why the code is written this way

- Deciding seats in row major order means the left, upper left and upper right neighbours are already fixed when we reach a seat.
- The right and lower neighbours are checked later from their own point of view, so every conflicting pair of seats is checked once.
- Leaving a seat empty is always allowed, so the recursion explores every valid seating.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^(m * n)) in the worst case. The checks cut many branches, but an 8 x 8 grid of good seats still has an enormous number of valid seatings.  
> **Space:** O(m * n) for the taken grid and the recursion depth.

**Limitation:** the same subproblem is solved again and again. Once a row is finished, the best way to fill the remaining rows depends only on which seats that row used, yet the brute force recomputes it for every way the earlier rows were filled.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Store each row as a mask. Precompute good[i], the mask of good seats in row i. A mask cur is valid for row i when cur & ~good[i] == 0 and cur & (cur > 1) & prev == 0. The answer is the largest value in the last row. There are at most 2^n masks per row and we pair each with each, so the cost is O(m * 4^n), at most 524,288 pair checks for an 8 x 8 grid, and only two rows of the DP are kept at a time.

A row by row bitmask DP turns an exponential search over seats into m layers of at most 256 x 256 mask pairs.

---

## 9. Optimized Solution

### Dry run for seats = ["#.##.#", ".####.", "#.##.#"]

| Row | Mask (columns used) | Best total | Why |
|---|---|---|---|
| 0 | {} | 0 | nobody seated |
| 0 | {1} | 1 | one student |
| 0 | {4} | 1 | one student |
| 0 | {1, 4} | 2 | columns 1 and 4 are not adjacent |
| 1 | {} | 2 | best of row 0 is {1, 4} with 2 |
| 1 | {0} | 2 | column 0 clashes with column 1, so use row 0 mask {4}: 1 + 1 |
| 1 | {5} | 2 | column 5 clashes with column 4, so use row 0 mask {1}: 1 + 1 |
| 1 | {0, 5} | 2 | only row 0 mask {} fits: 0 + 2 |
| 2 | {} | 2 | best of row 1 |
| 2 | {1} | 3 | row 1 mask {} or {5} fits: 2 + 1 |
| 2 | {4} | 3 | row 1 mask {} or {0} fits: 2 + 1 |
| 2 | {1, 4} | 4 | row 1 mask {} fits: 2 + 2, the answer |

**python**

```python
def max_students(seats):
    m, n = len(seats), len(seats[0])
    size = 1 << n
    dp = [-1] * size
    dp[0] = 0
    for i in range(m):
        good = 0
        for j in range(n):
            if seats[i][j] == ".":
                good |= 1 << j
        nxt = [-1] * size
        for cur in range(size):
            if cur & ~good or cur & (cur << 1):
                continue
            students = bin(cur).count("1")
            for prev in range(size):
                if dp[prev] < 0 or (cur << 1) & prev or (cur >> 1) & prev:
                    continue
                nxt[cur] = max(nxt[cur], dp[prev] + students)
        dp = nxt
    return max(dp)
```

**java**

```java
import java.util.*;

class Solution {
    public int maxStudents(char[][] seats) {
        int m = seats.length, n = seats[0].length;
        int size = 1 << n;
        int[] dp = new int[size];
        Arrays.fill(dp, -1);
        dp[0] = 0;
        for (int i = 0; i < m; i++) {
            int good = 0;
            for (int j = 0; j < n; j++) if (seats[i][j] == '.') good |= 1 << j;
            int[] next = new int[size];
            Arrays.fill(next, -1);
            for (int cur = 0; cur < size; cur++) {
                if ((cur & ~good) != 0 || (cur & (cur << 1)) != 0) continue;
                int students = Integer.bitCount(cur);
                for (int prev = 0; prev < size; prev++) {
                    if (dp[prev] < 0 || ((cur << 1) & prev) != 0 || ((cur >> 1) & prev) != 0) continue;
                    next[cur] = Math.max(next[cur], dp[prev] + students);
                }
            }
            dp = next;
        }
        int answer = 0;
        for (int value : dp) answer = Math.max(answer, value);
        return answer;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int maxStudents(vector<vector<char>>& seats) {
        int m = seats.size(), n = seats[0].size();
        int size = 1 << n;
        vector<int> dp(size, -1);
        dp[0] = 0;
        for (int i = 0; i < m; i++) {
            int good = 0;
            for (int j = 0; j < n; j++) if (seats[i][j] == '.') good |= 1 << j;
            vector<int> next(size, -1);
            for (int cur = 0; cur < size; cur++) {
                if ((cur & ~good) != 0 || (cur & (cur << 1)) != 0) continue;
                int students = __builtin_popcount(cur);
                for (int prev = 0; prev < size; prev++) {
                    if (dp[prev] < 0 || ((cur << 1) & prev) != 0 || ((cur >> 1) & prev) != 0) continue;
                    next[cur] = max(next[cur], dp[prev] + students);
                }
            }
            dp = next;
        }
        return *max_element(dp.begin(), dp.end());
    }
};
```

### Why This Works

Every rule connects a seat only to seats in its own row or in the row directly above. A valid mask already rules out side by side students within its row, and the two shift tests rule out the upper left and upper right views between consecutive rows. Seats two or more rows apart never interact, so the best total for rows 0 to i with row i fixed to cur depends only on the best totals for rows 0 to i - 1 with a compatible mask in row i - 1. The empty mask is always valid and compatible, so every row has a reachable state, and taking the maximum over all compatible masks is exact.

> **Time and Space Complexity**
> 
> **Time:** O(m * 4^n), at most 8 * 256 * 256 = 524,288 mask pairs.  
> **Space:** O(2^n) for two DP rows.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every seat (backtracking) | O(2^(m * n)) | O(m * n) | Only to explain the rules. |
| Row bitmask DP | O(m * 4^n) | O(2^n) | Recommended: the expected answer. |
| Maximum independent set by bipartite matching | O(V * E) with V <= 64 seats | O(V + E) | Elegant: conflicts only join odd and even columns, so the answer is good seats minus a maximum matching. |

---

## 11. Key Takeaways

When a grid is narrow (width up to about 10) and each row only interacts with the next one, encode a row as a bitmask and run a DP from row to row. One bit shift expresses left, right and diagonal relations in a single AND.

### Common Mistakes

- Checking only one diagonal, for example only (cur << 1) & prev, and forgetting the other view.
- Treating the seats directly in front and behind as a conflict, which undercounts; vertical neighbours are allowed.
- Not removing broken seats from the mask, which seats students on '#'.
- Forgetting the empty mask, so a row that must stay empty has no state to continue from.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Every seat is broken | 0 |
| A single good seat | 1 |
| No broken seats at all | Use every other column: ceil(n / 2) * m students. |
| A single column | Every good seat can be used, since vertical neighbours never conflict. |

### Interview Tips

Write the three bit tests out loud before coding: cur & ~good == 0 (only good seats), cur & (cur > 1) & prev == 0 (no diagonal views). Interviewers mostly check that these are right.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the classroom can be 50 seats wide"**, think: 4^n masks blow up, but every conflict joins an odd column to an even column, so the conflict graph is bipartite and the answer is the number of good seats minus a maximum bipartite matching.

### Interview Follow-up Questions

- How would you also return one optimal seating plan?
- Can you speed up the DP by listing only the valid masks of each row in advance?
- How would you solve it with bipartite matching when the grid is wide?

### Pattern Connections

- Painting a Grid With Three Different Colors (row by row mask DP).
- Number of Ways to Wear Different Hats to Each Other (bitmask DP).
- House Robber (no two adjacent picks, the one dimensional version).

> **Complexity Summary**
> 
> The seat by seat search is exponential in m * n; the row bitmask DP runs in O(m * 4^n) time and O(2^n) space, under a million steps for an 8 x 8 grid.

---

## 12. Final Summary

- **Pattern:** row by row bitmask DP.
- **Valid row:** cur & ~good == 0 and cur & (cur << 1) == 0.
- **Compatible rows:** (cur > 1) & prev == 0.
- **Time:** O(m * 4^n); **Space:** O(2^n).

---

# Practice in the code editor

## Problem

Given a m * n matrix seats that represent seats distributions in a classroom. If a seat is broken, it is denoted by '#' character otherwise it is denoted by a '.' character.

Students can see the answers of those sitting next to the left, right, upper left and upper right, but he cannot see the answers of the student sitting directly in front or behind him. Return the maximum number of students that can take the exam together without any cheating being possible.

Students must be placed in seats in good condition.

In other words, no two students may sit in seats that are next to each other in the same row, and no two students may sit in diagonally neighbouring seats of two consecutive rows. Two students sitting one directly behind the other are allowed.

Input format: the first line has m and n, the number of rows and columns. Each of the next m lines is one row of seats written as a string of n characters with no spaces, where '.' is a good seat and '#' is a broken seat.

Output format: a single integer, the maximum number of students.

## Examples

**Example 1**

```
Input:  seats = [["#",".","#","#",".","#"],[".","#","#","#","#","."],["#",".","#","#",".","#"]]
Output: 4
```

Teacher can place 4 students in available seats so they don't cheat on the exam.
**Example 2**

```
Input:  seats = [[".","#"],["#","#"],["#","."],["#","#"],[".","#"]]
Output: 3
```

Place all students in available seats.
**Example 3**

```
Input:  seats = [["#",".",".",".","#"],[".","#",".","#","."],[".",".","#",".","."],[".","#",".","#","."],["#",".",".",".","#"]]
Output: 10
```

Place students in available seats in column 1, 3 and 5.

## Constraints

- `seats contains only characters '.' and '#'.`
- `m == seats.length`
- `n == seats[i].length`
- `1 <= m <= 8`
- `1 <= n <= 8`

## Hints

<details><summary>Hint 1</summary>

Students in a row are only affected by students in the same row and in the row directly above it.

</details>

<details><summary>Hint 2</summary>

Encode the students of a row as a bitmask of columns. A mask is valid when it uses only good seats and has no two adjacent bits.

</details>

<details><summary>Hint 3</summary>

Let dp[i][mask] be the most students in rows 0 to i when row i uses mask. Combine it with every mask prev of the previous row where (mask > 1) & prev are both 0.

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
3 6
#.##.#
.####.
#.##.#
```

Expected output:

```
4
```
**Test 2**

Input:

```
5 2
.#
##
#.
##
.#
```

Expected output:

```
3
```
**Test 3**

Input:

```
5 5
#...#
.#.#.
..#..
.#.#.
#...#
```

Expected output:

```
10
```

