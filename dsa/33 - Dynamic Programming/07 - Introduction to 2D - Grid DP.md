# Introduction to 2D / Grid DP

*Dynamic Programming › 2D / Grid DP*

Source: https://algorithmxlr8.io/dsa-topic/dp-2d-grid

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dp-2d-grid-b826c922a37132a3cc5e.mp4)

[![Video lesson](images/dp-2d-grid/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dp-2d-grid-b826c922a37132a3cc5e.mp4)

## Introduction

**2D DP** is dynamic programming where every small problem is described by two numbers instead of one. **Dynamic programming** (DP) means you solve small problems once, save their answers and build the big answer from them.

Think of a cinema hall. One number is not enough to find your seat. You need the row and the seat number. A 2D DP answer is stored the same way, in a table `dp[i][j]` with rows and columns.

Grid path questions, longest common subsequence, edit distance and 0/1 knapsack are all 2D DP. They are among the most asked DP questions in interviews.

By the end of this doc you will be able to set up and fill a 2D DP table for a grid problem. You will also make it use much less memory.

![A 3 by 3 grid of cells from (0,0) to (2,2). The start (0,0) is at the top left and the goal (2,2) is at the bottom right. Moves go only right or down.](images/dp-2d-grid/01-overview-ca4b8bf0.png)

*A 3 × 3 grid. Start at the top left and reach the bottom right.*

## 1. The Problem It Solves

We will use one problem through the whole doc. It is called **Unique Paths**.

You stand on a grid with `m` rows and `n` columns. You start at the top left cell and want to reach the bottom right cell. In one step you can move only **right** or **down**. How many different paths are there?

A cell is written as `(i, j)`. Here `i` is the row and `j` is the column, and both start from 0. So the start is `(0, 0)` and the goal is `(m − 1, n − 1)`.

Our example is a 3 × 3 grid, so m = 3 and n = 3. Every path makes 2 moves right and 2 moves down. In the table R means a move right and D means a move down.

| Path | Moves |
|---|---|
| 1 | R R D D |
| 2 | R D R D |
| 3 | R D D R |
| 4 | D R R D |
| 5 | D R D R |
| 6 | D D R R |

There are exactly six orders, so the answer is **6**.

### The Naive Way

Listing paths by hand does not work for big grids. The first program most people write is plain recursion.

Let `f(i, j)` be the number of paths from the start to cell `(i, j)`. A cell in row 0 or column 0 has only one path, so `f` returns 1 there. For any other cell it calls the cell above and the cell on the left and adds the two results.

![Recursion tree for f(2,2). It calls (1,2) and (2,1). Both of them call (1,1), which is shown twice in red. Grey leaves are row 0 or column 0 cells that return 1.](images/dp-2d-grid/02-recursion-tree-86ff22d2.png)

*Plain recursion solves (1,1) twice even on a tiny 3 × 3 grid.*

For the 3 × 3 grid this makes 11 calls. Cell `(1, 1)` is solved twice, shown in red.

### Why the Naive Way Is Slow

Every call splits into two more calls until it reaches row 0 or column 0. The same cells get solved again and again. The work grows like **O(2^(m + n))**.

A 20 × 20 grid has about 35 billion paths. Plain recursion makes about 70 billion calls to count them. Yet the grid has only 400 different cells.

## 2. The Core Idea

Look at the very last move of any path into cell `(i, j)`. It is either a move down from the cell above or a move right from the cell on the left. There is no third way in.

![Cell (1,1) is reached from (0,1) by moving down and from (1,0) by moving right. Each has 1 way, so (1,1) has 1 + 1 = 2 ways.](images/dp-2d-grid/03-core-idea-a42f4336.png)

*Every path into (1,1) arrives from above or from the left.*

So the paths into `(i, j)` are the paths into the cell above plus the paths into the cell on the left. For `(1, 1)` that is 1 + 1 = 2. The two paths are right then down, and down then right.

> 💡 **`dp[i][j] = dp[i − 1][j] + dp[i][j − 1]`**. Ways to reach a cell = ways to reach the cell above + ways to reach the cell on the left.

Why is the sum always correct? A path that ends with a move down can never be the same as a path that ends with a move right. So no path is counted twice. Every path ends with one of these two moves, so no path is missed.

Now the big win. We save each cell's answer in a table called `dp` the first time we work it out. The grid has m × n cells, so we do about m × n small additions instead of billions of calls.

## 3. From 1D to 2D

In **1D DP** one number describes each small problem, so the table is a single array `dp[i]`. For Fibonacci the rule is `dp[i] = dp[i − 1] + dp[i − 2]`. The array fills up as `[0, 1, 1, 2, 3, 5, 8]`.

In **2D DP** two numbers describe each small problem, so the table is a grid `dp[i][j]`. In Unique Paths the two numbers are the row and the column of a cell.

![Dynamic programming splits into two kinds. 1D DP has one changing value and a table dpi. 2D DP has two changing values and a table dpij. Fibonacci and climbing stairs are 1D. Grid paths, LCS and knapsack are 2D.](images/dp-2d-grid/04-one-vs-two-3274f6e0.png)

*1D DP has one changing value. 2D DP has two.*

The values that describe one small problem form its **state**. The rule that builds a state from earlier states is the **transition**.

### Where a Cell Gets Its Value

A cell can only use cells that are already filled. In most 2D problems those are the **top** cell, the **left** cell and sometimes the **diagonal** cell up and to the left.

![A 2 by 2 block. The current cell (i, j) is red. The top cell (i−1, j) and the left cell (i, j−1) are blue. The diagonal cell (i−1, j−1) is white.](images/dp-2d-grid/05-neighbours-f2b67e55.png)

*The three neighbours a 2D DP cell usually reads.*

Unique Paths reads only top and left. Problems on two strings, such as longest common subsequence, also read the diagonal.

### Another Small Example

Here `dp[i][j]` is the number of moves from `(0, 0)` to `(i, j)` on a 3 × 4 grid. Row 0 counts 0, 1, 2, 3 because each step right adds one move. Every other cell is the cell above plus 1, since one more move down reaches it.

| dp | col 0 | col 1 | col 2 | col 3 |
|---|---|---|---|---|
| row 0 | 0 | 1 | 2 | 3 |
| row 1 | 1 | 2 | 3 | 4 |
| row 2 | 2 | 3 | 4 | 5 |

Each value is built from a neighbour that was filled before it. That is the whole pattern of 2D DP.

## 4. How It Works

Every 2D DP problem is solved with the same five steps. Here they are for Unique Paths.

- **Define the state.** Say in words what `dp[i][j]` means. Here it is the number of paths from `(0, 0)` to `(i, j)`.
- **Find the transition.** Work out which earlier cells give the answer. Here it is `dp[i][j] = dp[i − 1][j] + dp[i][j − 1]`.
- **Set the base cases.** Fill the cells that the transition cannot compute. Here those are row 0 and column 0.
- **Pick the fill order.** Fill the cells so that each cell's inputs are ready first. Here we go row by row and left to right.
- **Read the answer.** Here it is the bottom right cell `dp[m − 1][n − 1]`.

### Base Cases

A **base case** is a cell whose answer we know without using the rule. The transition needs a cell above and a cell on the left. Cells in row 0 have nothing above them and cells in column 0 have nothing on their left.

In row 0 the only way to move is right. There is exactly one path to each cell, so every value is 1. Column 0 is the same with moves down only.

![A 3 by 3 grid. Row 0 and column 0 are blue and hold 1. The four inner cells are dashed and hold a question mark.](images/dp-2d-grid/06-base-cases-40a28eb3.png)

*Row 0 and column 0 start as 1. The other cells are still unknown.*

### Fill Order

Go row by row from the top. Inside a row go from left to right. When we reach `(i, j)` the row above is complete and the cell on the left was just filled. So both inputs are always ready.

> **Note:** In string problems the table often gets one extra row and one extra column for the empty string. Then the answer sits at `dp[m][n]` instead of `dp[m − 1][n − 1]`.

## 5. Step by Step Example

Let us fill the table for the 3 × 3 grid. The base cases are already in place. Four inner cells are left and we fill them in row order.

### First Inner Cell

Cell `(1, 1)` reads the top cell `(0, 1)`, which is 1. It also reads the left cell `(1, 0)`, which is 1. So `dp[1][1]` = 1 + 1 = 2.

![Grid with (1,1) in red showing 1 + 1 = 2. Its inputs (0,1) and (1,0) are blue. The other base cells are grey and three cells are still unknown.](images/dp-2d-grid/07-fill-1-1-94714a7e.png)

*dp[1][1] = 1 + 1 = 2.*

### End of Row 1

Cell `(1, 2)` reads the top cell `(0, 2)`, which is 1. Its left cell `(1, 1)` is 2. So `dp[1][2]` = 1 + 2 = 3. Row 1 is now 1, 2, 3.

![Grid with (1,2) in red showing 1 + 2 = 3. Its inputs (0,2) = 1 and (1,1) = 2 are blue. Row 2 is still unknown except (2,0).](images/dp-2d-grid/08-fill-1-2-b2173234.png)

*dp[1][2] = 1 + 2 = 3.*

### Start of Row 2

Cell `(2, 1)` reads the top cell `(1, 1)`, which is 2. Its left cell `(2, 0)` is 1. So `dp[2][1]` = 2 + 1 = 3.

![Grid with (2,1) in red showing 2 + 1 = 3. Its inputs (1,1) = 2 and (2,0) = 1 are blue. Only (2,2) is still unknown.](images/dp-2d-grid/09-fill-2-1-ef2fb617.png)

*dp[2][1] = 2 + 1 = 3.*

### The Goal Cell

Cell `(2, 2)` reads the top cell `(1, 2)`, which is 3. Its left cell `(2, 1)` is also 3. So `dp[2][2]` = 3 + 3 = 6.

![Full grid. (2,2) in red shows 3 + 3 = 6. Its inputs (1,2) = 3 and (2,1) = 3 are blue. All other cells are grey: row 0 is 1, 1, 1, row 1 is 1, 2, 3 and row 2 starts with 1.](images/dp-2d-grid/10-fill-2-2-10806579.png)

*dp[2][2] = 3 + 3 = 6, the answer.*

| Step | Cell | Top | Left | dp value |
|---|---|---|---|---|
| 1 | (1,1) | 1 | 1 | 1 + 1 = 2 |
| 2 | (1,2) | 1 | 2 | 1 + 2 = 3 |
| 3 | (2,1) | 2 | 1 | 2 + 1 = 3 |
| 4 | (2,2) | 3 | 3 | **3 + 3 = 6** |

The bottom right cell holds **6**. That matches the six paths we listed at the start.

We did 4 additions for the inner cells instead of 11 recursive calls. For a 20 × 20 grid the table needs 19 × 19 = 361 additions instead of about 70 billion calls.

## 6. Space Optimisation

Look at the transition again. A cell in row `i` reads only row `i` and row `i − 1`. Rows above that are never read again.

So we do not need the whole m × n table. We keep two arrays of length n. `prev` holds the row above and `curr` holds the row we are filling.

The rule becomes `curr[j] = prev[j] + curr[j − 1]`. Here `prev[j]` is the top cell and `curr[j − 1]` is the left cell.

### Rolling the Rows

Start with `prev = [1, 1, 1]`, which is row 0. Row 1 gives `curr = [1, 2, 3]`. Then we set `prev = curr` and build row 2 the same way.

![prev holds row 1 as 1, 2, 3. curr builds row 2: curr0 = 1, curr1 = 2 + 1 = 3 and curr2 = 3 + 3 = 6 in red.](images/dp-2d-grid/11-two-rows-f46c303b.png)

*Row 2 is built from row 1 only. Its last value is the answer 6.*

Row 2 starts with `curr[0] = 1` because column 0 is a base case. Then `curr[1]` = 2 + 1 = 3 and `curr[2]` = 3 + 3 = 6. After the last row `prev` holds row 2, so the answer is `prev[n − 1]` = 6.

| Row | prev (row above) | curr (new row) |
|---|---|---|
| 0 | none | [1, 1, 1] base case |
| 1 | [1, 1, 1] | [1, 2, 3] |
| 2 | [1, 2, 3] | [1, 3, 6] |

> 💡 Keep only the row above and the current row. Space drops from O(m × n) to **O(n)** while time stays O(m × n).

> **Note:** If m is much smaller than n, swap the two and keep rows of length m. Space then becomes O(min(m, n)).

## 7. Code Implementation

`uniquePaths` fills the full m × n table and returns the bottom right cell. `uniquePathsTwoRows` gives the same answer with only two rows. The `main` function runs both on the 3 × 3 grid and prints 6 twice.

C# uses PascalCase names and a rectangular array `int[,]`. Python uses snake_case names.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int uniquePaths(int m, int n) {
    vector<vector<int>> dp(m, vector<int>(n, 0));
    for (int i = 0; i < m; i++) {
        dp[i][0] = 1;
    }
    for (int j = 0; j < n; j++) {
        dp[0][j] = 1;
    }
    for (int i = 1; i < m; i++) {
        for (int j = 1; j < n; j++) {
            dp[i][j] = dp[i - 1][j] + dp[i][j - 1];
        }
    }
    return dp[m - 1][n - 1];
}

int uniquePathsTwoRows(int m, int n) {
    vector<int> prev(n, 1);
    for (int i = 1; i < m; i++) {
        vector<int> curr(n, 0);
        curr[0] = 1;
        for (int j = 1; j < n; j++) {
            curr[j] = prev[j] + curr[j - 1];
        }
        prev = curr;
    }
    return prev[n - 1];
}

int main() {
    cout << uniquePaths(3, 3) << endl;
    cout << uniquePathsTwoRows(3, 3) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static int uniquePaths(int m, int n) {
        int[][] dp = new int[m][n];
        for (int i = 0; i < m; i++) {
            dp[i][0] = 1;
        }
        for (int j = 0; j < n; j++) {
            dp[0][j] = 1;
        }
        for (int i = 1; i < m; i++) {
            for (int j = 1; j < n; j++) {
                dp[i][j] = dp[i - 1][j] + dp[i][j - 1];
            }
        }
        return dp[m - 1][n - 1];
    }

    static int uniquePathsTwoRows(int m, int n) {
        int[] prev = new int[n];
        for (int j = 0; j < n; j++) {
            prev[j] = 1;
        }
        for (int i = 1; i < m; i++) {
            int[] curr = new int[n];
            curr[0] = 1;
            for (int j = 1; j < n; j++) {
                curr[j] = prev[j] + curr[j - 1];
            }
            prev = curr;
        }
        return prev[n - 1];
    }

    public static void main(String[] args) {
        System.out.println(uniquePaths(3, 3));
        System.out.println(uniquePathsTwoRows(3, 3));
    }
}

```

**python**

```python
def unique_paths(m, n):
    dp = [[0] * n for _ in range(m)]
    for i in range(m):
        dp[i][0] = 1
    for j in range(n):
        dp[0][j] = 1
    for i in range(1, m):
        for j in range(1, n):
            dp[i][j] = dp[i - 1][j] + dp[i][j - 1]
    return dp[m - 1][n - 1]


def unique_paths_two_rows(m, n):
    prev = [1] * n
    for i in range(1, m):
        curr = [0] * n
        curr[0] = 1
        for j in range(1, n):
            curr[j] = prev[j] + curr[j - 1]
        prev = curr
    return prev[n - 1]


if __name__ == "__main__":
    print(unique_paths(3, 3))
    print(unique_paths_two_rows(3, 3))

```

**csharp**

```csharp
using System;

class Program
{
    static int UniquePaths(int m, int n)
    {
        int[,] dp = new int[m, n];
        for (int i = 0; i < m; i++)
        {
            dp[i, 0] = 1;
        }
        for (int j = 0; j < n; j++)
        {
            dp[0, j] = 1;
        }
        for (int i = 1; i < m; i++)
        {
            for (int j = 1; j < n; j++)
            {
                dp[i, j] = dp[i - 1, j] + dp[i, j - 1];
            }
        }
        return dp[m - 1, n - 1];
    }

    static int UniquePathsTwoRows(int m, int n)
    {
        int[] prev = new int[n];
        for (int j = 0; j < n; j++)
        {
            prev[j] = 1;
        }
        for (int i = 1; i < m; i++)
        {
            int[] curr = new int[n];
            curr[0] = 1;
            for (int j = 1; j < n; j++)
            {
                curr[j] = prev[j] + curr[j - 1];
            }
            prev = curr;
        }
        return prev[n - 1];
    }

    static void Main()
    {
        Console.WriteLine(UniquePaths(3, 3));
        Console.WriteLine(UniquePathsTwoRows(3, 3));
    }
}

```

**go**

```go
package main

import "fmt"

func uniquePaths(m int, n int) int {
	dp := make([][]int, m)
	for i := 0; i < m; i++ {
		dp[i] = make([]int, n)
	}
	for i := 0; i < m; i++ {
		dp[i][0] = 1
	}
	for j := 0; j < n; j++ {
		dp[0][j] = 1
	}
	for i := 1; i < m; i++ {
		for j := 1; j < n; j++ {
			dp[i][j] = dp[i-1][j] + dp[i][j-1]
		}
	}
	return dp[m-1][n-1]
}

func uniquePathsTwoRows(m int, n int) int {
	prev := make([]int, n)
	for j := 0; j < n; j++ {
		prev[j] = 1
	}
	for i := 1; i < m; i++ {
		curr := make([]int, n)
		curr[0] = 1
		for j := 1; j < n; j++ {
			curr[j] = prev[j] + curr[j-1]
		}
		prev = curr
	}
	return prev[n-1]
}

func main() {
	fmt.Println(uniquePaths(3, 3))
	fmt.Println(uniquePathsTwoRows(3, 3))
}

```

- The two loops before the main loops set the base cases. Column 0 and row 0 become 1.
- The main loops start at 1 and not at 0. That way `dp[i − 1][j]` and `dp[i][j − 1]` always point inside the table.
- The outer loop walks rows from top to bottom. The inner loop walks columns from left to right. This is the fill order from the five steps.
- The function returns `dp[m − 1][n − 1]` because indices start at 0.
- In `uniquePathsTwoRows` the array `prev` starts as row 0 with every value 1. Each new `curr` starts with `curr[0] = 1` because column 0 is a base case.
- `prev = curr` moves the finished row up. A fresh `curr` is made for the next row, so the two arrays never share memory.
- If m is 1 the outer loop never runs and the answer is `prev[n − 1]` = 1. That is correct because a single row has one path.

## 8. Time and Space Complexity

There are m × n cells and each one is filled with one addition. That sets the time for both table versions.

| Approach | Time | Space | Why |
|---|---|---|---|
| Plain recursion | O(2^(m + n)) | O(m + n) | Same cells solved again and again. The call stack is about m + n deep |
| Full table | O(m × n) | O(m × n) | Each cell filled once and every cell kept |
| Two rows | O(m × n) | O(n) | Each cell filled once. Only two rows kept |

Plain recursion is exponential because each call makes two more calls. The table versions do O(1) work per cell, so the total is O(m × n).

The full table stores every cell, which costs O(m × n) memory. The two row version keeps 2 × n numbers, which is O(n).

> **Note:** Unique Paths alone also has a maths formula. The answer is C(m + n − 2, m − 1), the number of ways to pick which moves go down. For 3 × 3 that is C(4, 2) = 6. DP still matters because the formula breaks as soon as some cells are blocked.

## 9. Common Mistakes

These are the bugs beginners hit most often in 2D DP.

- **Skipping the base cases.** If row 0 and column 0 stay 0, every sum is 0 and the answer comes out as 0. Fix: set them to 1 before the main loops.
- **Starting the main loops at 0.** Then `dp[i − 1][j]` asks for row −1, which does not exist. Most languages crash, while Python quietly reads the last row and gives a wrong answer. Fix: fill the base cases first and start both loops at 1.
- **Filling in the wrong order.** If a cell is computed before its top or left cell, it adds a 0 that was never filled. Fix: go row by row and left to right.
- **Mixing up rows and columns.** The table has m rows and n columns. The answer is `dp[m − 1][n − 1]` and not `dp[n − 1][m − 1]`. Fix: let `i` always be the row and `j` always be the column.
- **Sharing one array in the two row version.** In Java or Python `prev = curr` makes both names point to the same array. Changing `curr` in place then changes `prev` too. Fix: make a new `curr` for every row as the code does.
- **Integer overflow.** Path counts grow very fast. A 20 × 20 grid already has about 35 billion paths, which does not fit in a 32 bit int. Fix: use a 64 bit type such as `long` when the grid can be large.

## 10. When To Use It

Look for these signals in the problem statement.

- The input is a **grid** or **matrix** and you move in fixed directions, such as only right and down.
- The question asks you to **count paths** or to find the **minimum** or **maximum** cost to reach a cell.
- There are **two inputs** that shrink together, such as two strings or a list of items and a bag capacity.
- Plain recursion with two arguments keeps solving the same pair of arguments again.

![Decision chart. If the answer is not built from smaller answers, try another pattern. If it is and two values change in each state, use 2D DP. If only one value changes, use 1D DP.](images/dp-2d-grid/12-when-to-use-61925c15.png)

*Count the values that change to pick 1D or 2D DP.*

### Classic Problems

- Unique Paths, LeetCode 62 (the example above)
- Unique Paths II, LeetCode 63 (blocked cells hold 0)
- Minimum Path Sum, LeetCode 64 (take the smaller of top and left)
- Longest Common Subsequence, LeetCode 1143 (two strings, also reads the diagonal)
- Edit Distance, LeetCode 72 (two strings, reads top and left and diagonal)

## 11. Key Takeaways

- 2D DP stores answers in a table `dp[i][j]` because two values change from one small problem to the next.
- In Unique Paths every path into a cell comes from above or from the left. So `dp[i][j] = dp[i − 1][j] + dp[i][j − 1]`.
- Every 2D DP needs a state and a transition. It also needs base cases, a fill order and a cell that holds the answer.
- Base cases fill the cells the rule cannot reach, such as row 0 and column 0 in a grid.
- Fill row by row and left to right so every cell's inputs are ready before it.
- A table turns exponential recursion into O(m × n) time. Keeping only two rows cuts space to O(n).

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Unique Paths II](https://leetcode.com/problems/unique-paths-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/unique-paths-ii.md) |
| 2 | [Minimum Path Sum](https://leetcode.com/problems/minimum-path-sum/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/minimum-path-sum.md) |
| 3 | [Triangle](https://leetcode.com/problems/triangle/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/triangle.md) |
| 4 | [Burst Balloons](https://leetcode.com/problems/burst-balloons/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/burst-balloons.md) |
| 5 | [Cherry Pickup](https://leetcode.com/problems/cherry-pickup/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/cherry-pickup.md) |
