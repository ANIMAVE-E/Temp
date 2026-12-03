# What is & How to Do Tabulation

> Build DP answers bottom-up by filling a table from the base cases

Source: https://algorithmxlr8.io/dsa-topic/dp-tabulation

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dp-tabulation-b6cdbb0a12063c789880.mp4)

[![Video lesson](images/dp-tabulation/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dp-tabulation-b6cdbb0a12063c789880.mp4)

## Introduction

**Tabulation** is a way to write dynamic programming with plain loops. You solve the smallest subproblems first and store each answer in a table. Then you use those stored answers to build bigger ones until you reach the answer to the whole problem.

Think of building a staircase of bricks. You cannot place the fifth step in the air. You lay the bottom step first and every new step rests on the steps already built.

Because it starts small and grows upward, tabulation is also called the **bottom up** approach. It has no recursion. That makes it fast and safe from stack overflow, and interviewers often ask you to turn a recursive DP into this form.

By the end of this doc you will be able to turn any recurrence into a filled table and pick the right order to fill it.

![A table dp0 to dp5 with values 0, 1, 1, 2, 3, 5. The first two cells are base cases, the next three are filled by the loop and dp5 = 5 is the answer](images/dp-tabulation/01-overview-87885288.png)

*The table for fib(5) is filled left to right and the last cell holds the answer.*

## 1. The Problem It Solves

We will use one problem through the whole doc. The **Fibonacci numbers** start with fib(0) = 0 and fib(1) = 1. Every later number is the sum of the two before it, so fib(n) = fib(n − 1) + fib(n − 2). Find `fib(5)`.

A rule like fib(n) = fib(n − 1) + fib(n − 2) that defines an answer through smaller answers is called a **recurrence**. The smallest inputs that are answered directly are the **base cases**. Here they are fib(0) and fib(1).

### The Naive Way

The first idea is to copy the recurrence straight into a recursive function. It is correct, but it solves the same small problems again and again.

![Recursion tree of fib(4). fib(4) calls fib(3) and fib(2). fib(3) calls fib(2) and fib(1). fib(2) appears twice and the red one is a repeat](images/dp-tabulation/02-naive-tree-0ad001a4.png)

*Even fib(4) computes fib(2) twice. The red branch is wasted work.*

For `fib(5)` the recursion makes 15 calls in total. It computes fib(3) twice and fib(2) three times.

| Subproblem | Times computed by recursion | Times needed |
|---|---|---|
| fib(5) | 1 | 1 |
| fib(4) | 1 | 1 |
| fib(3) | 2 | 1 |
| fib(2) | 3 | 1 |
| fib(1) | 5 | 1 |
| fib(0) | 3 | 1 |

### Why the Naive Way Is Slow

Each call makes two more calls. The number of calls grows roughly like 2ⁿ, written **O(2ⁿ)**. For n = 50 that is about 40 billion calls for only 51 different answers.

When the same subproblem shows up many times we say the problem has **overlapping subproblems**. That is the signal that dynamic programming will help.

## 2. The Core Idea

There are only six different subproblems for fib(5): fib(0) to fib(5). So solve each one exactly once and write its answer in an array called `dp`. The cell `dp[i]` holds fib(i).

Now choose the order. dp[i] needs dp[i − 1] and dp[i − 2]. Both have smaller indexes. So if we fill the array from index 0 upward, both of them are always ready when we reach dp[i].

![dpi − 2 and dpi − 1 are already filled and are added to fill dpi](images/dp-tabulation/03-core-idea-8658f5fb.png)

*Every cell reads only cells that were filled before it.*

> 💡 **Fill the table so that every cell is computed after all the cells it reads.** Then each cell is a simple lookup and one assignment.

Why is this always correct? The base cases are true by definition. Every later cell is built only from cells that are already correct. So each new cell is correct too, all the way to the last one.

Each of the n + 1 cells is filled once and each fill costs O(1). The O(2ⁿ) recursion becomes **O(n)**.

## 3. Top Down vs Bottom Up

There are two ways to write dynamic programming. Both compute the same subproblems. They only move in opposite directions.

**Memoization** is the **top down** way. You keep the recursive function and add a cache. The call starts at fib(5) and goes down to the base cases. **Tabulation** is the bottom up way. A loop starts at the base cases and climbs to fib(5).

![Both approaches solve fib(0) to fib(5). Top down starts at fib(5) and recurses down. Bottom up starts at dp0 and a loop climbs to dp5](images/dp-tabulation/04-top-down-bottom-up-905e646d.png)

*Same subproblems, opposite directions.*

| Point | Memoization (top down) | Tabulation (bottom up) |
|---|---|---|
| How it runs | Recursion plus a cache | Loops over a table |
| Order of work | Decided by the recursion | You choose it yourself |
| Cells computed | Only the ones it reaches | Every cell in the table |
| Stack overflow risk | Yes, for deep recursion | No |
| Saving space | Hard to do | Often easy |

Memoization is often easier to write first because it follows the recurrence word for word. Tabulation is usually a little faster since it has no function call overhead. It also never runs out of stack.

> **Note:** If the recursive idea is clear but the order is not, write memoization first. Once it is correct, turn it into tabulation for speed or to save space.

## 4. How to Build a Tabulation Solution

Turning a recurrence into a table follows the same five steps every time. Here they are with Fibonacci.

- **Define the cell.** Say in one sentence what `dp[i]` means. Here `dp[i]` is fib(i).
- **Size the table.** We need answers for 0 to n, so the array has n + 1 cells.
- **Fill the base cases.** Write `dp[0] = 0` and `dp[1] = 1` directly.
- **Pick the fill order and apply the recurrence.** Loop `i` from 2 to n and set `dp[i] = dp[i − 1] + dp[i − 2]`.
- **Read the answer.** Return the cell that stands for the whole problem. Here it is `dp[n]`.

The answer is often the last cell. It is not always. In some problems the answer is the largest cell in the table or a cell in a corner, so step 1 must say clearly which cell answers the question.

> 💡 **Define the cell and fill the base cases. Then pick the fill order, apply the recurrence and return the answer cell.** Get these five right and the code almost writes itself.

## 5. Step by Step Example

Let us fill the table for `fib(5)` by hand. The table has 6 cells, `dp[0]` to `dp[5]`.

### Fill the Base Cases

Write the two answers we already know. `dp[0] = 0` and `dp[1] = 1`. The other cells are still empty.

![dp0 = 0 and dp1 = 1 are filled as base cases. dp2 to dp5 are empty](images/dp-tabulation/05-base-cases-aeca8655.png)

*Only the base cases are known at the start.*

### Fill dp[2]

For `i = 2` we read dp[1] and dp[0]. Both are filled. dp[2] = 1 + 0 = 1.

![dp0 and dp1 are read and dp2 becomes 1 + 0 = 1. dp3 to dp5 are still empty](images/dp-tabulation/06-fill-i2-ee25308c.png)

*dp[2] is built from the two base cases.*

### Fill dp[3] and dp[4]

For `i = 3` we get dp[3] = dp[2] + dp[1] = 1 + 1 = 2. For `i = 4` we get dp[4] = dp[3] + dp[2] = 2 + 1 = 3.

![dp2 = 1 and dp3 = 2 are read and dp4 becomes 3. dp0 and dp1 are done and dp5 is still empty](images/dp-tabulation/07-fill-i4-8355f17a.png)

*At i = 4 the loop reads dp[3] and dp[2].*

### Fill the Last Cell

For `i = 5` we get dp[5] = dp[4] + dp[3] = 3 + 2 = 5. The loop ends because i has reached n.

![dp3 = 2 and dp4 = 3 are read and dp5 becomes 5, which is the answer](images/dp-tabulation/08-fill-i5-124f328b.png)

*dp[5] = 5 is the answer to fib(5).*

| Step | i | Cells read | Computation | dp after this step |
|---|---|---|---|---|
| 0 | none | none | base cases | 0, 1, ?, ?, ?, ? |
| 1 | 2 | dp[1], dp[0] | 1 + 0 = 1 | 0, 1, 1, ?, ?, ? |
| 2 | 3 | dp[2], dp[1] | 1 + 1 = 2 | 0, 1, 1, 2, ?, ? |
| 3 | 4 | dp[3], dp[2] | 2 + 1 = 3 | 0, 1, 1, 2, 3, ? |
| 4 | 5 | dp[4], dp[3] | 3 + 2 = **5** | 0, 1, 1, 2, 3, 5 |

The answer is **fib(5) = 5**. We did 4 additions in total. The naive recursion made 15 calls for the same answer.

## 6. Getting the Iteration Order Right

The fill order is the most important choice in tabulation. A cell can only be filled after every cell it reads. If the order is wrong the loop reads an empty cell and quietly gives a wrong answer.

To find the order, look at the recurrence and ask which cells `dp[...]` reads. Then pick loops that fill all of those first.

### A Two Dimensional Table

Here is a problem with two changing values. A robot stands at the top left of a grid with 3 rows and 3 columns. It can move only right or down. In how many different ways can it reach the bottom right cell?

Let `dp[r][c]` be the number of ways to reach row `r` and column `c`. The robot arrives there either from the cell above or from the cell on the left. So dp[r][c] = dp[r − 1][c] + dp[r][c − 1].

The base cases are the first row and the first column. The robot can reach each of those cells in exactly one way, by moving straight right or straight down. So they all hold 1.

![dp12 reads the cell above dp02 = 1 and the cell on the left dp11 = 2, so it becomes 3](images/dp-tabulation/10-grid-cell-0bcaa629.png)

*A grid cell reads the cell above it and the cell on its left.*

Each cell reads one cell from the row above and one from its own row on the left. So we fill **row by row from top to bottom**, and inside each row from left to right. Both cells it reads are then already filled.

| Cell | Above | Left | Value |
|---|---|---|---|
| dp[1][1] | 1 | 1 | 2 |
| dp[1][2] | 1 | 2 | 3 |
| dp[2][1] | 2 | 1 | 3 |
| dp[2][2] | 3 | 3 | **6** |

![A 3 by 3 grid. The first row and first column hold 1. The inner cells hold 2, 3, 3 and the bottom right cell holds 6](images/dp-tabulation/09-grid-7fe260c4.png)

*The filled grid. The bottom right cell says there are 6 paths.*

There are **6 paths**. You can check by listing them. Each path is some order of 2 right moves and 2 down moves, and there are 6 such orders.

### Common Fill Orders

| Table shape | dp reads | Fill order |
|---|---|---|
| 1D like Fibonacci | smaller indexes | i from small to large |
| 2D grid | above and left | row by row, left to right |
| Interval dp[i][j] | shorter intervals inside | by interval length, short to long |

An **interval** problem stores the answer for a part of the array from index i to index j. Such a cell reads shorter parts inside it, so the loop must go by length.

> **Note:** Before you write the loops, trace one cell. Write down which cells it reads and check that your loops fill all of them earlier.

## 7. Saving Space

Look at the Fibonacci loop again. To fill dp[i] it reads only dp[i − 1] and dp[i − 2]. Every older cell is never read again.

So we can drop the array and keep just two numbers. `prev1` holds the last value and `prev2` holds the one before it. Each step computes `cur = prev1 + prev2` and then moves both forward.

![At the last step prev2 = dp3 = 2 and prev1 = dp4 = 3, so cur = 5. dp0 to dp2 are not needed any more](images/dp-tabulation/11-two-variables-e888ddb2.png)

*Only the last two values are kept. The older cells can be thrown away.*

| i | prev2 before | prev1 before | cur | prev2 after | prev1 after |
|---|---|---|---|---|---|
| 2 | 0 | 1 | 1 | 1 | 1 |
| 3 | 1 | 1 | 2 | 1 | 2 |
| 4 | 1 | 2 | 3 | 2 | 3 |
| 5 | 2 | 3 | **5** | 3 | 5 |

When the loop ends `prev1` holds fib(5) = 5. Space falls from O(n) to O(1).

> 💡 **If a cell reads only the last few rows or cells, keep only those.** The fill order tells you exactly which values are still needed.

The same trick works for the grid. A row reads only the row above it, so one row of size `cols` is enough.

## 8. Code Implementation

`fib` fills the full table and returns `dp[n]`. `fibTwoVariables` gives the same answer with only two numbers. `uniquePaths` fills the grid row by row and returns the bottom right cell. The `main` function runs the examples from this doc and prints the answers.

C# uses PascalCase names and Python uses snake_case names. The values use 64 bit integers because Fibonacci numbers grow fast.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

long long fib(int n) {
    if (n <= 1) return n;
    vector<long long> dp(n + 1);
    dp[0] = 0;
    dp[1] = 1;
    for (int i = 2; i <= n; i++) {
        dp[i] = dp[i - 1] + dp[i - 2];
    }
    return dp[n];
}

long long fibTwoVariables(int n) {
    if (n <= 1) return n;
    long long prev2 = 0;
    long long prev1 = 1;
    for (int i = 2; i <= n; i++) {
        long long cur = prev1 + prev2;
        prev2 = prev1;
        prev1 = cur;
    }
    return prev1;
}

long long uniquePaths(int rows, int cols) {
    vector<vector<long long>> dp(rows, vector<long long>(cols, 0));
    for (int c = 0; c < cols; c++) dp[0][c] = 1;
    for (int r = 0; r < rows; r++) dp[r][0] = 1;
    for (int r = 1; r < rows; r++) {
        for (int c = 1; c < cols; c++) {
            dp[r][c] = dp[r - 1][c] + dp[r][c - 1];
        }
    }
    return dp[rows - 1][cols - 1];
}

int main() {
    cout << fib(5) << endl;
    cout << fibTwoVariables(5) << endl;
    cout << uniquePaths(3, 3) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static long fib(int n) {
        if (n <= 1) return n;
        long[] dp = new long[n + 1];
        dp[0] = 0;
        dp[1] = 1;
        for (int i = 2; i <= n; i++) {
            dp[i] = dp[i - 1] + dp[i - 2];
        }
        return dp[n];
    }

    static long fibTwoVariables(int n) {
        if (n <= 1) return n;
        long prev2 = 0;
        long prev1 = 1;
        for (int i = 2; i <= n; i++) {
            long cur = prev1 + prev2;
            prev2 = prev1;
            prev1 = cur;
        }
        return prev1;
    }

    static long uniquePaths(int rows, int cols) {
        long[][] dp = new long[rows][cols];
        for (int c = 0; c < cols; c++) dp[0][c] = 1;
        for (int r = 0; r < rows; r++) dp[r][0] = 1;
        for (int r = 1; r < rows; r++) {
            for (int c = 1; c < cols; c++) {
                dp[r][c] = dp[r - 1][c] + dp[r][c - 1];
            }
        }
        return dp[rows - 1][cols - 1];
    }

    public static void main(String[] args) {
        System.out.println(fib(5));
        System.out.println(fibTwoVariables(5));
        System.out.println(uniquePaths(3, 3));
    }
}

```

**python**

```python
def fib(n):
    if n <= 1:
        return n
    dp = [0] * (n + 1)
    dp[0] = 0
    dp[1] = 1
    for i in range(2, n + 1):
        dp[i] = dp[i - 1] + dp[i - 2]
    return dp[n]


def fib_two_variables(n):
    if n <= 1:
        return n
    prev2 = 0
    prev1 = 1
    for i in range(2, n + 1):
        cur = prev1 + prev2
        prev2 = prev1
        prev1 = cur
    return prev1


def unique_paths(rows, cols):
    dp = [[0] * cols for _ in range(rows)]
    for c in range(cols):
        dp[0][c] = 1
    for r in range(rows):
        dp[r][0] = 1
    for r in range(1, rows):
        for c in range(1, cols):
            dp[r][c] = dp[r - 1][c] + dp[r][c - 1]
    return dp[rows - 1][cols - 1]


if __name__ == "__main__":
    print(fib(5))
    print(fib_two_variables(5))
    print(unique_paths(3, 3))

```

**csharp**

```csharp
using System;

public class Program
{
    static long Fib(int n)
    {
        if (n <= 1) return n;
        long[] dp = new long[n + 1];
        dp[0] = 0;
        dp[1] = 1;
        for (int i = 2; i <= n; i++)
        {
            dp[i] = dp[i - 1] + dp[i - 2];
        }
        return dp[n];
    }

    static long FibTwoVariables(int n)
    {
        if (n <= 1) return n;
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

    static long UniquePaths(int rows, int cols)
    {
        long[,] dp = new long[rows, cols];
        for (int c = 0; c < cols; c++) dp[0, c] = 1;
        for (int r = 0; r < rows; r++) dp[r, 0] = 1;
        for (int r = 1; r < rows; r++)
        {
            for (int c = 1; c < cols; c++)
            {
                dp[r, c] = dp[r - 1, c] + dp[r, c - 1];
            }
        }
        return dp[rows - 1, cols - 1];
    }

    static void Main()
    {
        Console.WriteLine(Fib(5));
        Console.WriteLine(FibTwoVariables(5));
        Console.WriteLine(UniquePaths(3, 3));
    }
}

```

**go**

```go
package main

import "fmt"

func fib(n int) int {
	if n <= 1 {
		return n
	}
	dp := make([]int, n+1)
	dp[0] = 0
	dp[1] = 1
	for i := 2; i <= n; i++ {
		dp[i] = dp[i-1] + dp[i-2]
	}
	return dp[n]
}

func fibTwoVariables(n int) int {
	if n <= 1 {
		return n
	}
	prev2 := 0
	prev1 := 1
	for i := 2; i <= n; i++ {
		cur := prev1 + prev2
		prev2 = prev1
		prev1 = cur
	}
	return prev1
}

func uniquePaths(rows, cols int) int {
	dp := make([][]int, rows)
	for r := range dp {
		dp[r] = make([]int, cols)
	}
	for c := 0; c < cols; c++ {
		dp[0][c] = 1
	}
	for r := 0; r < rows; r++ {
		dp[r][0] = 1
	}
	for r := 1; r < rows; r++ {
		for c := 1; c < cols; c++ {
			dp[r][c] = dp[r-1][c] + dp[r][c-1]
		}
	}
	return dp[rows-1][cols-1]
}

func main() {
	fmt.Println(fib(5))
	fmt.Println(fibTwoVariables(5))
	fmt.Println(uniquePaths(3, 3))
}

```

- The early return for n ≤ 1 handles fib(0) and fib(1). It also keeps `dp[1]` from going out of bounds when n is 0.
- `dp` has `n + 1` cells so that `dp[n]` exists.
- The loop starts at 2 because cells 0 and 1 are base cases. It runs up to and including n.
- In `fibTwoVariables` the line `prev2 = prev1` must come before `prev1 = cur`. Otherwise the old `prev1` is lost.
- In `uniquePaths` the first row and first column are set to 1 before the main loops. The loops then start at row 1 and column 1.
- `main` prints 5, 5 and 6. These match the dry runs.

## 9. Time and Space Complexity

A tabulation solution does a fixed amount of work for each cell. So time is the number of cells times the work per cell.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive recursion | O(2ⁿ) | O(n) | Same calls repeat. Stack is n deep |
| Memoization | O(n) | O(n) | Each fib(i) once. Cache plus stack |
| Tabulation fib | O(n) | O(n) | n + 1 cells, one addition each |
| Two variables | O(n) | O(1) | Only prev1 and prev2 are kept |
| uniquePaths | O(rows × cols) | O(rows × cols) | One addition per grid cell |

The naive recursion uses O(n) space even without a table, because the call stack grows as deep as n.

Tabulation has no call stack at all. Its space is just the table. With the space saving trick the grid needs only O(cols) space.

## 10. Common Mistakes

These are the bugs beginners hit most often with tabulation.

- **Wrong fill order.** The loop reads a cell that is still empty and the answer is silently wrong. Fix: trace one cell and check that everything it reads is filled earlier.
- **Table one cell too small.** Making `dp` of size n and then reading `dp[n]` goes out of bounds. Fix: answers for 0 to n need n + 1 cells.
- **Missing or wrong base cases.** Forgetting the first row of the grid leaves zeros there and every later cell becomes 0. Fix: fill every base case before the main loop.
- **Not handling small inputs.** With n = 0 the line `dp[1] = 1` writes outside a table of size 1. Fix: return early when n ≤ 1.
- **Wrong update order when saving space.** Writing `prev1 = cur` before `prev2 = prev1` makes both equal. Fix: move `prev2` first, then `prev1`.
- **Overflow.** fib(47) is bigger than a 32 bit int can hold. Fix: use a 64 bit type. It is safe up to fib(92). If the problem asks for the answer modulo a number, take the modulo at every step.

## 11. When To Use It

Look for these signals in the problem statement.

- The problem asks for a count of ways, a minimum cost or a maximum value. It asks for the total, not for the list of choices.
- You can write a recurrence where the answer for a big input comes from answers for smaller inputs.
- The same smaller input would be solved many times by plain recursion. These are overlapping subproblems.
- You can see a clear order in which to fill the answers, such as small to large or row by row.
- The input can be large, so deep recursion might overflow the stack.

![Decision: if subproblems do not repeat use plain recursion or greedy. If they repeat and the fill order is easy to see use tabulation, otherwise use memoization](images/dp-tabulation/12-when-to-use-505815bc.png)

*First check for repeated subproblems, then check whether the fill order is clear.*

### Classic Problems

- Fibonacci Number, LeetCode 509 (the example above)
- Climbing Stairs, LeetCode 70 (the same recurrence as Fibonacci)
- Unique Paths, LeetCode 62 (the grid example above)
- House Robber, LeetCode 198 (1D table, can be cut to two variables)
- Coin Change, LeetCode 322 (1D table over amounts)

## 12. Key Takeaways

- Tabulation solves dynamic programming bottom up. It fills a table from the base cases to the full problem with loops and no recursion.
- First say what one cell means and fill the base cases. Then choose the fill order, apply the recurrence and return the answer cell.
- The fill order must compute every cell after all the cells it reads. For 1D go small to large and for a grid go row by row.
- fib(5) needs 4 additions with a table instead of 15 recursive calls. Time drops from O(2ⁿ) to O(n).
- Tabulation has no stack overflow risk but fills every cell, even ones the answer never needs.
- When a cell reads only the last few cells or rows, keep only those. Fibonacci then needs O(1) space.
