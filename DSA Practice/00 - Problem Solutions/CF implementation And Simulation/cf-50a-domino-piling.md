# Domino Piling

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: math, implementation, simulation · Category: CF implementation And Simulation

> Replacing a board-filling simulation with a direct cell-count formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-50a-domino-piling  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-50a-domino-piling

## 1. Problem Statement

We have a board with n rows and m columns. We want to place as many 1 by 2 dominoes on it as possible. Each domino covers exactly two neighboring cells, either side by side or one above the other. Dominoes cannot overlap and cannot stick out past the edge of the board. We need to find the largest number of dominoes that fit.

![The board must be filled with non overlapping 1 by 2 dominoes, using as many as possible.](../images/cf-50a-domino-piling/1786228975059-723460963.png)

*The board must be filled with non overlapping 1 by 2 dominoes, using as many as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Given a board of size n by m, find the maximum number of non overlapping 1 by 2 dominoes that fit on it. |
| Input | Two integers, n and m, on one line. |
| Output | One integer, the maximum number of dominoes. |
| Constraints | n and m are each between 1 and 16. |
| Requirements | Dominoes may be placed horizontally or vertically, but must stay fully inside the board and cannot overlap each other. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Simple counting, area divided by the size of each piece. |
| Difficulty | Beginner |
| Tags | Math, Implementation, Simulation |
| Interview Focus | Recognizing that a full tiling is always possible, so the answer is a direct formula rather than something that needs to be searched for. |

---

## 3. Understand the Problem

Each domino always covers exactly two cells. So the total number of cells the board has limits how many dominoes can possibly fit, since dominoes are never allowed to overlap. The real question is whether we can always place enough dominoes to use up almost every cell, or whether the shape of the board sometimes wastes more than one cell.

> **A Simple Way to Picture This**
> 
> Think of covering a floor with 1 by 2 tiles. As long as the floor has at least two cells left next to each other, one more tile always fits somewhere. The only cell that can ever be left uncovered is a single, lonely cell with no free neighbor left once everything else is filled in.

---

## 4. Understand with Examples

### Example: n = 2, m = 4

This board has 8 cells. Since 8 is even, it can be completely covered, 4 dominoes side by side across each row, or 4 stacked in pairs down each column. The answer is 4.

![An 8 cell board can be completely covered by 4 dominoes, since 8 is even.](../images/cf-50a-domino-piling/1786228980940-448071195.png)

*An 8 cell board can be completely covered by 4 dominoes, since 8 is even.*

### Example: n = 3, m = 3

This board has 9 cells, an odd number. Since every domino covers 2 cells, we can never cover all 9 with whole dominoes, one cell always remains uncovered. 4 dominoes cover 8 of the 9 cells, which is the best possible. The answer is 4.

![A 9 cell board can fit 4 dominoes, covering 8 cells, with exactly 1 cell always left over.](../images/cf-50a-domino-piling/1786228988840-106356371.png)

*A 9 cell board can fit 4 dominoes, covering 8 cells, with exactly 1 cell always left over.*

### Example: n = 1, m = 1

A single cell cannot fit even one domino, since a domino needs two cells. The answer is 0.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Every domino covers exactly 2 cells, so the number of dominoes can never be more than the total number of cells divided by 2.  
>   
> Observation 2: If the total number of cells is even, a full tiling with no leftover cell is always possible, by pairing cells row by row or column by column.  
>   
> Observation 3: If the total number of cells is odd, exactly one cell is always left uncovered, no matter how the board is shaped, since dominoes only ever remove cells two at a time.  
>   
> Observation 4: So the maximum number of dominoes is always exactly the total number of cells divided by 2, rounding down.

![The maximum number of dominoes is always the total cell count divided by 2, rounded down.](../images/cf-50a-domino-piling/1786228994129-996448295.png)

*The maximum number of dominoes is always the total cell count divided by 2, rounded down.*

This means we never actually need to place a single domino to answer the question, the total cell count alone tells us the answer.

---

## 6. Brute Force Solution

A very direct way to solve this is to actually simulate placing dominoes, scanning the board cell by cell and placing a domino wherever there is room.

### Step by step algorithm

- Scan every cell of the board, left to right, top to bottom.
- If a cell is already covered, skip it.
- Otherwise, try to place a domino to the right, if that neighbor is free.
- If placing to the right is not possible, try placing downward instead, if that neighbor is free.
- Keep a running count of every domino placed, and print it at the end.

![The brute force method actually places dominoes one at a time by scanning the board.](../images/cf-50a-domino-piling/1786228998861-864629398.png)

*The brute force method actually places dominoes one at a time by scanning the board.*

**python**

```python
def main():
    n, m = map(int, input().split())
    board = [[False] * m for _ in range(n)]
    count = 0
    for i in range(n):
        for j in range(m):
            if board[i][j]:
                continue
            # try to place a domino to the right, otherwise try downward
            if j + 1 < m and not board[i][j + 1]:
                board[i][j] = board[i][j + 1] = True
                count += 1
            elif i + 1 < n and not board[i + 1][j]:
                board[i][j] = board[i + 1][j] = True
                count += 1
    print(count)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int m = sc.nextInt();
        boolean[][] board = new boolean[n][m];
        int count = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < m; j++) {
                if (board[i][j]) continue;
                if (j + 1 < m && !board[i][j + 1]) {
                    board[i][j] = board[i][j + 1] = true;
                    count++;
                } else if (i + 1 < n && !board[i + 1][j]) {
                    board[i][j] = board[i + 1][j] = true;
                    count++;
                }
            }
        }
        System.out.println(count);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<bool>> board(n, vector<bool>(m, false));
    int count = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) {
            if (board[i][j]) continue;
            if (j + 1 < m && !board[i][j + 1]) {
                board[i][j] = board[i][j + 1] = true;
                count++;
            } else if (i + 1 < n && !board[i + 1][j]) {
                board[i][j] = board[i + 1][j] = true;
                count++;
            }
        }
    }
    cout << count << "\n";
    return 0;
}
```

### Why the code is written this way

- Cells are scanned in a fixed order, so every cell is only ever considered once as a starting point.
- Trying the right neighbor before the downward neighbor is just one valid strategy, either order still fills the board completely for an even cell count.
- Already covered cells are skipped immediately, so no domino is ever placed twice over the same cell.

---

## 7. Analyze the Brute Force

This method works, since it actually fills the board, and a careful scan like this always manages to cover every cell except possibly one, when the total cell count is odd.

> **Time and Space Complexity**
> 
> Time: O(n times m), since every cell is visited once.  
> Space: O(n times m), for the board itself.

Since n and m are at most 16 here, this simulation is fast. But it does real placement work, tracking a full grid, just to answer a question that only depends on one number, the total cell count.

---

## 8. Optimize the Solution

Since a full tiling using almost every cell is always achievable, we never need to simulate placement at all. The answer is simply the total number of cells, divided by 2, dropping any remainder.

- Multiply n by m to get the total number of cells.
- Divide that total by 2, using integer division, which naturally drops the remainder.
- That result is the maximum number of dominoes.

---

## 9. Optimized Solution

### Dry run for n = 3, m = 3

Total cells is 3 times 3, which is 9. Dividing 9 by 2 using integer division gives 4, dropping the remainder of 1. This matches the answer we found by hand.

### Why This Works

Since dominoes only ever remove cells two at a time, and a full tiling using every possible pair is always achievable on any board shape, the total cell count alone decides the answer, no matter how n and m are split up.

![The answer is simply the total number of cells divided by 2, no placement needed.](../images/cf-50a-domino-piling/1786229003034-434669450.png)

*The answer is simply the total number of cells divided by 2, no placement needed.*

### Code walkthrough

**python**

```python
def main():
    n, m = map(int, input().split())
    print((n * m) // 2)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int m = sc.nextInt();
        System.out.println((n * m) / 2);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    cout << (n * m) / 2 << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already answers the question in a single step, so there is no algorithm work left to remove. There is also no risk of overflow here, since n and m are both small, so the total cell count never gets large.

> **Why There Is Only One Real Rule Here**
> 
> This problem reduces to one multiplication and one division. There is no second condition to combine it with, so further optimization would only be about writing style, not about doing less work.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate placement) | O(n times m) | O(n times m) | Correct, and fast enough here, but does far more work than the question actually needs. |
| Optimized (cell count divided by 2) | O(1) | O(1) | The expected answer, a direct formula with no simulation at all. |

---

## 12. Key Takeaways

The core idea is recognizing that a full, or nearly full, tiling is always achievable, so the answer only depends on the total area, not on the specific shape of the board.

### Common Mistakes

- Actually simulating domino placement when it is not needed, which works but wastes time on an easy problem.
- Using regular division instead of integer division, which would give a fractional answer instead of a whole number of dominoes.
- Assuming an odd shaped board, like 3 by 3, cannot be mostly tiled, when in fact only a single cell is ever left over.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1, m = 1 | Only one cell, no room for a domino, answer is 0. |
| n times m even | Every cell can be covered, answer is exactly n times m divided by 2. |
| n times m odd | Exactly one cell is always left uncovered, answer is n times m minus 1, divided by 2. |
| Largest board, 16 by 16 | 256 cells, answer is 128. |

### Interview Tips

This problem is a good check for whether you reach for simulation out of habit, or notice quickly that the answer only depends on total area. Stating the parity argument, why an odd cell count always leaves exactly one cell over, shows a clear understanding of why the formula works, not just that it works.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid simulating the board, think about the total cell count divided by 2.  
> If they say what if some cells were already blocked, think about how the simple formula would no longer be enough, and simulation or a matching algorithm might be needed instead.  
> If they say what if dominoes could be larger, like 1 by 3, think about how the parity argument changes, since remainders other than 0 or 1 become possible.

### Interview Follow up Questions

- What would change if some cells on the board were already blocked and unavailable?
- How would you actually output the positions of each domino, not just the count?
- What if dominoes had to be placed only horizontally, never vertically?
- How does the answer change if the pieces were 1 by 3 instead of 1 by 2?

### Pattern Connections

- Any tiling or packing problem where a full, or nearly full, covering is always possible, making the answer a direct formula based on area.
- Parity arguments in general, where whether a total is even or odd decides the entire answer.
- Problems that look like they need simulation at first glance, but actually reduce to simple arithmetic once the underlying pattern is seen.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time and O(1) space, a single multiplication and division regardless of how large the board is.

---

## 13. Final Summary

- Pattern: area based counting, no simulation needed.
- Core Idea: since a full or nearly full tiling is always achievable, the answer is simply the total number of cells divided by 2, rounded down.
- Time: O(1) for the optimized method. O(n times m) for the brute force simulation.
- Space: O(1) for the optimized method. O(n times m) for the brute force simulation.
- Most Important Observation: an odd total cell count always leaves exactly one cell uncovered, never more.
- Interview Difficulty: easy, a clean example of recognizing when a formula replaces simulation entirely.
- One line memory trick: total cells divided by 2, rounded down, is always the answer.

---

# Practice in the code editor

## Problem

You are given a rectangular board of M x N squares. You also have an unlimited number of standard domino pieces of 2 x 1 squares, and you may rotate the pieces.

Place as many dominoes as possible on the board so that the following conditions hold:
- Each domino completely covers two squares.
- No two dominoes overlap.
- Each domino lies entirely inside the board. It is allowed to touch the edges of the board.

Find the maximum number of dominoes that can be placed under these restrictions.

Every domino covers two squares, so at most floor(M * N / 2) dominoes fit, and this many can always be placed by tiling the board row by row (in a board with an odd number of squares exactly one square stays empty).

Input format: a single line with two integers M and N, the board size.

Output format: print one integer, the maximum number of dominoes that can be placed.

## Examples

**Example 1**

```
Input:  M = 2, N = 4
Output: 4
```

The board has 8 squares, so 4 dominoes cover it completely, for example two horizontal dominoes in each row.
**Example 2**

```
Input:  M = 3, N = 3
Output: 4
```

The board has 9 squares, an odd number, so one square stays uncovered and 4 dominoes fit.
**Example 3**

```
Input:  M = 1, N = 1
Output: 0
```

A single square cannot hold a domino.

## Constraints

- `1 <= M <= N <= 16`

## Hints

<details><summary>Hint 1</summary>

Every domino covers exactly 2 cells, so the answer can never be more than the total number of cells divided by 2.

</details>

<details><summary>Hint 2</summary>

Think about whether a board can always be almost completely covered, no matter its shape.

</details>

<details><summary>Hint 3</summary>

The answer is simply (n times m) divided by 2, using integer division to drop any remainder.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;

    // Write your solution here.
    // Find the maximum number of 1x2 dominoes that fit on an n x m board.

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
        int m = sc.nextInt();

        // Write your solution here.
        // Find the maximum number of 1x2 dominoes that fit on an n x m board.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())

    # Write your solution here.
    # Find the maximum number of 1x2 dominoes that fit on an n x m board.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [n, m] = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/).map(Number);

// Write your solution here.
// Find the maximum number of 1x2 dominoes that fit on an n x m board.

```

## Sample test cases

**Test 1**

Input:

```
2 4
```

Expected output:

```
4
```
**Test 2**

Input:

```
3 3
```

Expected output:

```
4
```

