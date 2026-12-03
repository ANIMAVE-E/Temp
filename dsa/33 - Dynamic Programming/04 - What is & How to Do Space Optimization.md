# What is & How to Do Space Optimization

> Shrink a DP table to a few variables when transitions reach back only a little

Source: https://algorithmxlr8.io/dsa-topic/dp-space-optimization

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dp-space-optimization-b6a3681b572de1c6c35f.mp4)

[![Video lesson](images/dp-space-optimization/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dp-space-optimization-b6a3681b572de1c6c35f.mp4)

## Introduction

**Space optimisation** in dynamic programming means storing only the part of the DP table that later steps still read. You get the same answer with far less memory.

Think of climbing stairs while counting. To know your count on the next step you only need the last step or two. You do not carry a notebook of every step you have ever climbed.

A correct DP can still fail when its table is too big for the memory limit. Interviewers also like to ask "can you do it in less space?" right after you write a tabulated solution. The trick changes only the memory and never the answer or the running time.

By the end of this doc you will be able to look at any table based DP and shrink it to a few variables or a single row when that is safe.

![A full table from dp0 to dpn using O(n) space shrinks to two variables prev2 and prev1 using O(1) space](images/dp-space-optimization/01-overview-fb28adba.png)

*Keep only what the next step reads and the table becomes two variables.*

## 1. The Problem It Solves

A **DP table** is the array where a tabulated DP stores the answer to every smaller subproblem. Each cell is filled from cells that were filled earlier.

Take Fibonacci numbers. `fib(0) = 0` and `fib(1) = 1`. Every later number is the sum of the two before it. We want `fib(6)`.

### The Usual Table Way

The normal tabulated solution makes an array `dp` of size n + 1 and fills it from left to right with `dp[i] = dp[i − 1] + dp[i − 2]`.

| i | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|---|
| dp[i] | 0 | 1 | 1 | 2 | 3 | 5 | **8** |

The answer is `dp[6] = 8`. It took 7 cells of memory. That is O(n) space for a question whose answer is one number.

![Fibonacci table dp0 to dp6 with values 0, 1, 1, 2, 3, 5, 8. dp4 and dp5 are read by dp6 and the other cells are never read again](images/dp-space-optimization/02-full-table-cc784f47.png)

*To fill dp[6] we read only dp[5] and dp[4]. The other cells just sit there.*

### Why the Full Table Hurts

For one dimensional problems the waste is small. For a grid it becomes a real problem. A table with 10,000 rows and 10,000 columns of 4 byte integers holds 100 million cells. That is about 400 MB.

Most judges allow around 256 MB. So a solution with perfect logic and fine running time still gets Memory Limit Exceeded. One row of the same grid needs only 10,000 cells, which is about 40 KB.

## 2. The Core Idea

Look at which cells a new cell reads. In Fibonacci, `dp[4]` reads only `dp[3]` and `dp[2]`. Once `dp[4]` is filled, `dp[2]` will never be read again by anyone.

![dp4 is being filled from dp2 and dp3. dp0 and dp1 are never read again. dp5 and dp6 are not reached yet](images/dp-space-optimization/03-core-idea-d099b899.png)

*dp[4] = dp[3] + dp[2] = 2 + 1 = 3. Cells further back are dead.*

A cell that will never be read again is safe to forget. If every cell reads only a **small fixed number of recent cells**, we only ever need to hold that many values at a time.

> 💡 **Store only the cells that a future step will still read.** Everything older can be thrown away or overwritten.

Why is this always correct? The formula is the same and the order of filling is the same. We compute exactly the same numbers as the full table. We only stop keeping the ones nobody asks for again.

That is also why the running time does not change. We do the same additions in the same order. Only the memory goes down.

### Four Questions to Ask

- Write a correct tabulated solution first.
- For one cell, list the cells its formula reads.
- If it reads only the last one or two cells, replace the array with that many variables. If it reads only the previous row of a grid, keep one row.
- Check the order of updates so that no value is overwritten before it is read.

## 3. Rolling Variables

When a cell reads only the last two cells, we keep two variables and **roll** them forward. Rolling means that after each step the newest value moves into the "last" slot and the old "last" moves into the "second last" slot.

For Fibonacci we name them `prev2` for `dp[i − 2]` and `prev1` for `dp[i − 1]`. They start as 0 and 1, which are `fib(0)` and `fib(1)`.

### One Roll

At each `i` we compute `cur = prev1 + prev2`. Then `prev2` takes the value of `prev1` and `prev1` takes the value of `cur`.

![Before i = 4 prev2 is 1 and prev1 is 2. cur becomes 2 + 1 = 3. After the shift prev2 is 2 and prev1 is 3](images/dp-space-optimization/04-roll-step-60bcf4c4.png)

*At i = 4 the pair moves from (1, 2) to (2, 3).*

The order of the two copies matters. If you first set `prev1 = cur`, the old `prev1` is lost before `prev2` can take it.

### Dry Run for fib(6)

| i | prev2 before | prev1 before | cur | prev2 after | prev1 after |
|---|---|---|---|---|---|
| 2 | 0 | 1 | 1 | 1 | 1 |
| 3 | 1 | 1 | 2 | 1 | 2 |
| 4 | 1 | 2 | 3 | 2 | 3 |
| 5 | 2 | 3 | 5 | 3 | 5 |
| 6 | 3 | 5 | **8** | 5 | **8** |

After the loop `prev1` holds **8**, the same as `dp[6]` in the full table. We used three variables instead of 7 cells. For any n this is **O(1)** space.

> **Note:** Fibonacci numbers grow fast. `fib(47)` no longer fits in a 32 bit int, so the code uses a 64 bit type. It is exact up to `fib(92)`.

## 4. Rolling Array for 2D DP

The same idea works for grids. Here is the problem we will use. A robot stands at the top left cell of a grid with `m` rows and `n` columns. It can only move right or down. In how many ways can it reach the bottom right cell?

Let `dp[i][j]` be the number of paths to cell (i, j). A robot enters a cell either from the cell above or from the cell on the left. So `dp[i][j] = dp[i − 1][j] + dp[i][j − 1]`. Every cell in row 0 and column 0 has exactly 1 path.

### The Full Grid

For `m = 3` and `n = 4` the full table looks like this. Cell (2, 2) reads 3 from above and 3 from the left.

![A 3 by 4 grid. Row 0 is 1, 1, 1, 1. Row 1 is 1, 2, 3, 4. Row 2 so far is 1, 3, 6 with the last cell not filled. Cell (2,2) = 6 reads (1,2) = 3 and (2,1) = 3](images/dp-space-optimization/05-grid-full-b38b236b.png)

*dp[2][2] = 3 + 3 = 6. Row 2 reads only row 1 and never row 0.*

Row 2 never looks at row 0. In general row i reads only row i − 1 and itself. So we can keep **one row** of size n and overwrite it in place.

### One Row Does Both Jobs

We keep a single array `dp` of size n. When we are about to update `dp[j]`, it still holds the value from the row above. `dp[j − 1]` was already updated a moment ago, so it holds the left value of the current row.

![During row 2, j=0 and j=1 already hold row 2 values 1 and 3. j=2 still holds the old row 1 value 3 and j=3 holds 4. dp2 becomes 3 + 3 = 6](images/dp-space-optimization/06-one-row-2eea0d2f.png)

*Left of j is the new row and j itself is still the old row.*

So the whole update is one line: `dp[j] += dp[j − 1]`. The old `dp[j]` is "up" and `dp[j − 1]` is "left". The grid of m × n cells becomes a row of n cells.

> 💡 **If row i reads only row i − 1, keep one row.** Space drops from O(m × n) to O(n).

## 5. Step by Step Example

Let us run the one row version for `m = 3` and `n = 4`. The expected answer is 10.

### Start With Row 0

Every cell in the top row has exactly one path, which is going straight right. So `dp = [1, 1, 1, 1]`.

![Row 0 of the one row array: all four cells j=0 to j=3 hold 1](images/dp-space-optimization/07-row0-de33b615.png)

*Row 0 needs no work. Every cell starts at 1.*

### Fill Row 1

`dp[0]` stays 1 because column 0 has one path. Then we go left to right. At j = 1 we get 1 + 1 = 2. At j = 2 we get 1 + 2 = 3. At j = 3 we get 1 + 3 = 4.

![Row 1: j=0 stays 1, j=1 becomes 1 + 1 = 2, j=2 becomes 1 + 2 = 3, j=3 becomes 1 + 3 = 4](images/dp-space-optimization/08-row1-3a95e50e.png)

*After row 1 the array is [1, 2, 3, 4].*

### Fill Row 2

Again `dp[0]` stays 1. At j = 1 we get 2 + 1 = 3. At j = 2 we get 3 + 3 = 6. At j = 3 we get 4 + 6 = 10.

![Row 2: j=0 stays 1, j=1 becomes 2 + 1 = 3, j=2 becomes 3 + 3 = 6, j=3 becomes 4 + 6 = 10 which is the answer](images/dp-space-optimization/09-row2-159c8516.png)

*After row 2 the array is [1, 3, 6, 10] and the answer is 10.*

| Row | j | up (old dp[j]) | left (dp[j − 1]) | new dp[j] | dp after |
|---|---|---|---|---|---|
| 0 | all | none | none | 1 | [1, 1, 1, 1] |
| 1 | 1 | 1 | 1 | 2 | [1, 2, 1, 1] |
| 1 | 2 | 1 | 2 | 3 | [1, 2, 3, 1] |
| 1 | 3 | 1 | 3 | 4 | [1, 2, 3, 4] |
| 2 | 1 | 2 | 1 | 3 | [1, 3, 3, 4] |
| 2 | 2 | 3 | 3 | 6 | [1, 3, 6, 4] |
| 2 | 3 | 4 | 6 | 10 | [1, 3, 6, **10**] |

The last cell holds **10**. That matches `dp[2][3]` of the full grid, and we stored 4 numbers instead of 12.

## 6. Update Order

With one shared row, the direction of the inner loop decides which values you read. Left to right is correct for unique paths because "left" must already be the new row.

### What Goes Wrong Right to Left

Fill row 1 from right to left, starting from `[1, 1, 1, 1]`. At j = 3 we read `dp[2]`, but it is still the old value 1. So we get 1 + 1 = 2 instead of 4. The same happens at j = 2.

![Row 1 filled right to left: j=0 stays 1, j=1 = 2 is right, j=2 and j=3 = 2 are wrong. The row should be 1, 2, 3, 4](images/dp-space-optimization/10-wrong-direction-20eb4169.png)

*Right to left reads an old left value and gives [1, 2, 2, 2].*

The rule is simple. Before you write a cell, ask whether each value it reads should be from the old row or the new row. Then pick the loop direction that gives exactly that.

> **Note:** Some problems need the other direction. In 0/1 knapsack with one row, the capacity loop runs from high to low so that each item is used at most once. When a formula also reads the diagonal cell `dp[i − 1][j − 1]`, as in LCS, save it in a variable before you overwrite it.

## 7. When You Cannot Shrink the Table

Space optimisation is not always possible. Keep the full table in these cases.

- You must **rebuild the actual solution**, such as the path itself or the chosen items. Backtracking needs every cell, and the rolled values have been overwritten.
- A cell reads **far away** cells, not just recent ones. For example a cell that looks at every earlier cell needs all of them.
- You must answer many **later queries** about different subproblems after the table is built.

In these cases the table itself is the result you need. Shrinking it would throw away information you still want.

## 8. Code Implementation

`fib` returns the n th Fibonacci number with two rolling variables. `uniquePaths` returns the number of right and down paths in an m × n grid with one rolling row. `main` runs both examples from the doc and also prints `fib(50)` to show that the 64 bit type holds large values.

C# uses PascalCase names. Python uses snake_case names, so the grid function is `unique_paths`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

long long fib(int n) {
    if (n <= 1) {
        return n;
    }
    long long prev2 = 0;
    long long prev1 = 1;
    for (int i = 2; i <= n; i++) {
        long long cur = prev1 + prev2;
        prev2 = prev1;
        prev1 = cur;
    }
    return prev1;
}

int uniquePaths(int m, int n) {
    vector<int> dp(n, 1);
    for (int i = 1; i < m; i++) {
        for (int j = 1; j < n; j++) {
            dp[j] += dp[j - 1];
        }
    }
    return dp[n - 1];
}

int main() {
    cout << fib(6) << endl;
    cout << fib(50) << endl;
    cout << uniquePaths(3, 4) << endl;
    return 0;
}
```

**java**

```java
import java.util.Arrays;

public class Main {
    static long fib(int n) {
        if (n <= 1) {
            return n;
        }
        long prev2 = 0;
        long prev1 = 1;
        for (int i = 2; i <= n; i++) {
            long cur = prev1 + prev2;
            prev2 = prev1;
            prev1 = cur;
        }
        return prev1;
    }

    static int uniquePaths(int m, int n) {
        int[] dp = new int[n];
        Arrays.fill(dp, 1);
        for (int i = 1; i < m; i++) {
            for (int j = 1; j < n; j++) {
                dp[j] += dp[j - 1];
            }
        }
        return dp[n - 1];
    }

    public static void main(String[] args) {
        System.out.println(fib(6));
        System.out.println(fib(50));
        System.out.println(uniquePaths(3, 4));
    }
}
```

**python**

```python
def fib(n):
    if n <= 1:
        return n
    prev2, prev1 = 0, 1
    for i in range(2, n + 1):
        cur = prev1 + prev2
        prev2 = prev1
        prev1 = cur
    return prev1


def unique_paths(m, n):
    dp = [1] * n
    for i in range(1, m):
        for j in range(1, n):
            dp[j] += dp[j - 1]
    return dp[n - 1]


if __name__ == "__main__":
    print(fib(6))
    print(fib(50))
    print(unique_paths(3, 4))
```

**csharp**

```csharp
using System;

public class Program
{
    static long Fib(int n)
    {
        if (n <= 1)
        {
            return n;
        }
        long prev2 = 0;
        long prev1 = 1;
        for (int i = 2; i <= n; i++)
        {
            long cur = prev1 + prev2;
            prev2 = prev1;
            prev1 = cur;
        }
        return prev1;
    }

    static int UniquePaths(int m, int n)
    {
        int[] dp = new int[n];
        for (int j = 0; j < n; j++)
        {
            dp[j] = 1;
        }
        for (int i = 1; i < m; i++)
        {
            for (int j = 1; j < n; j++)
            {
                dp[j] += dp[j - 1];
            }
        }
        return dp[n - 1];
    }

    static void Main()
    {
        Console.WriteLine(Fib(6));
        Console.WriteLine(Fib(50));
        Console.WriteLine(UniquePaths(3, 4));
    }
}
```

**go**

```go
package main

import "fmt"

func fib(n int) int64 {
	if n <= 1 {
		return int64(n)
	}
	var prev2 int64 = 0
	var prev1 int64 = 1
	for i := 2; i <= n; i++ {
		cur := prev1 + prev2
		prev2 = prev1
		prev1 = cur
	}
	return prev1
}

func uniquePaths(m, n int) int {
	dp := make([]int, n)
	for j := 0; j < n; j++ {
		dp[j] = 1
	}
	for i := 1; i < m; i++ {
		for j := 1; j < n; j++ {
			dp[j] += dp[j-1]
		}
	}
	return dp[n-1]
}

func main() {
	fmt.Println(fib(6))
	fmt.Println(fib(50))
	fmt.Println(uniquePaths(3, 4))
}
```

- `fib` returns n directly for 0 and 1. These are the two base values.
- `prev2 = 0` and `prev1 = 1` stand for `dp[0]` and `dp[1]`.
- Inside the loop `cur` is the new value. `prev2 = prev1` runs before `prev1 = cur`, so no value is lost.
- `uniquePaths` starts the row as all 1s. That is row 0 of the grid.
- The outer loop goes over rows 1 to m − 1. The inner loop starts at j = 1 because column 0 always stays 1.
- `dp[j] += dp[j − 1]` adds the old value above and the new value on the left. The program prints 8, 12586269025 and 10.

## 9. Time and Space Complexity

Shrinking the table never changes how many cells we compute. It only changes how many we keep at one time.

| Approach | Time | Space | Why |
|---|---|---|---|
| Fibonacci with full table | O(n) | O(n) | n + 1 cells stored |
| Fibonacci with rolling variables | O(n) | O(1) | Only prev2, prev1 and cur |
| Unique paths with full grid | O(m × n) | O(m × n) | Every cell of the grid stored |
| Unique paths with one row | O(m × n) | O(n) | One row of n cells reused |

The time stays the same because the same additions happen in the same order. Fibonacci does one addition per i. Unique paths does one addition per grid cell.

For the grid you can also make the row as short as the smaller side. Swap m and n when n is bigger, since the answer is the same. Then space is O(min(m, n)).

## 10. Common Mistakes

These are the slips that beginners make most often when they shrink a DP.

- **Shrinking before the logic is right.** A rolled version is harder to debug. Fix: write and test the full table first, then shrink it.
- **Updating the variables in the wrong order.** Writing `prev1 = cur` before `prev2 = prev1` loses the old value. Fix: copy the oldest slot first or use a temporary `cur`.
- **Wrong loop direction on a shared row.** Unique paths right to left gives [1, 2, 2, 2] for row 1. Fix: decide for each read whether it needs the old or the new row.
- **Losing the diagonal value.** In LCS style formulas the upper left value is overwritten one step earlier. Fix: keep it in a variable before writing the cell.
- **Shrinking when you need the path.** After rolling you cannot backtrack to find which choices were made. Fix: keep the full table when the question asks for the actual solution.
- **Ignoring overflow.** Fibonacci passes the 32 bit limit at `fib(47)`. Fix: use a 64 bit type such as long long, long or int64.

## 11. When To Use It

Look for these signals once you have a working tabulated DP.

- Each cell reads only the last one or two cells, or only the previous row of a grid.
- The question asks only for a **value** such as a count, a minimum or a maximum. It does not ask for the path or the chosen items.
- The table is large, for example a grid with thousands of rows and columns, and memory is tight.
- An interviewer asks you to improve the space after you write the table version.

![Decision chart: if each cell does not read only recent cells keep the full table. If it does and you need to rebuild the choices keep the full table. Otherwise roll variables or rows](images/dp-space-optimization/11-when-to-use-57473a80.png)

*Check what each cell reads, then check whether you need the choices.*

### Classic Problems

- Fibonacci Number, LeetCode 509 (two rolling variables, the example above)
- Climbing Stairs, LeetCode 70 (two rolling variables)
- House Robber, LeetCode 198 (two rolling variables)
- Unique Paths, LeetCode 62 (one rolling row, the example above)
- Partition Equal Subset Sum, LeetCode 416 (one row with a high to low loop)

## 12. Key Takeaways

- Space optimisation keeps only the DP cells that a future step will still read.
- It gives the same answer with the same running time and uses less memory.
- If a cell reads only the last one or two cells, use rolling variables. Fibonacci drops from O(n) to O(1) space.
- If a row reads only the row above, keep one row. Unique paths drops from O(m × n) to O(n) space.
- With a shared row the loop direction decides whether you read old or new values. Trace one row by hand to check it.
- Keep the full table when you must rebuild the path or the chosen items.
