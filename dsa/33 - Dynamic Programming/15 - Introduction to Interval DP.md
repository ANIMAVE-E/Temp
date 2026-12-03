# Introduction to Interval DP

*Dynamic Programming › Interval DP*

Source: https://algorithmxlr8.io/dsa-topic/dynamic-programming-interval-dp

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dynamic-programming-interval-dp-aa3af3b1915d5346dad4.mp4)

[![Video lesson](images/dynamic-programming-interval-dp/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dynamic-programming-interval-dp-aa3af3b1915d5346dad4.mp4)

## Introduction

**Interval DP** is a kind of dynamic programming where every answer belongs to a range of the input. A range runs from index `i` to index `j`. You solve the small ranges first and build bigger ranges from them until the whole array is covered.

Think of joining a long train from single coaches. You can only couple two pieces that stand next to each other. Whatever order you pick, the very last coupling joins one left block with one right block. Each of those blocks was built the same way.

Many interview questions ask you to merge or burst things that sit in a row. The order you choose changes the total cost. Trying every order takes exponential time. Interval DP solves these questions in **O(n³)** time with a table of n × n answers.

By the end of this doc you will be able to spot an interval DP problem and fill its `dp[i][j]` table in the right order.

![The interval 0 to 3 holding 3, 1, 4, 2 splits into 0 to 1 and 2 to 3, which split into single piles](images/dynamic-programming-interval-dp/01-overview-5449a071.png)

*Every interval is built from smaller intervals inside it.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. There are piles of stones in a row: `a = [3, 1, 4, 2]`. In one move you merge **two neighbouring piles** into one pile. The move costs the size of the new pile.

Find the **minimum total cost** to end with a single pile. A neighbouring pile is the one directly to the left or right. You cannot merge the piles 3 and 4 while the pile 1 still sits between them.

### The Naive Way

The first idea is to merge from left to right. Merge 3 and 1 for a cost of 4. Then merge 4 and 4 for 8. Then merge 8 and 2 for 10. The total is 4 + 8 + 10 = 22.

![Row 3, 1, 4, 2 becomes 4, 4, 2 at cost 4, then 8, 2 at cost 8, then 10 at cost 10 for a total of 22](images/dynamic-programming-interval-dp/02-left-to-right-2fe1fd8b.png)

*Merging left to right costs 4 + 8 + 10 = 22.*

Is 22 the best? We cannot tell without trying the other orders. With 4 piles there are exactly 5 orders. The table lists all of them. Brackets show which piles join first.

| Order | Merge costs | Total |
|---|---|---|
| ((3 1) 4) 2 | 4, 8, 10 | 22 |
| (3 (1 4)) 2 | 5, 8, 10 | 23 |
| 3 ((1 4) 2) | 5, 7, 10 | 22 |
| 3 (1 (4 2)) | 6, 7, 10 | 23 |
| (3 1) (4 2) | 4, 6, 10 | **20** |

The best order costs **20**. Plain left to right merging costs 22. So the obvious order is not always the best one.

### Why the Naive Way Is Slow

The number of orders grows very fast. For n piles it is the **Catalan number** of n − 1, a count that grows close to 4 times with each extra pile once n gets large. That gives 5 orders for 4 piles and 4862 orders for 10 piles. For 20 piles it is about 1.77 billion.

Many orders also repeat the same work. Orders 1 and 5 in the table both begin by merging 3 and 1. We need a way to solve each part of the row only once.

## 2. The Core Idea

Look at the **last merge** of any order. Just before it there are exactly two piles left. The left pile holds piles `i` to `k` and the right pile holds piles `k + 1` to `j`.

The index `k` where the row is cut is called the **split point**. The last merge always costs the sum of every pile from i to j, whatever happened before. So the only freedom left is how cheaply we built the left pile and the right pile.

![Piles 3 and 1 form the left part and piles 4 and 2 the right part. The last merge joins 4 and 6 for 10, so the total is 20](images/dynamic-programming-interval-dp/03-core-idea-aca02f83.png)

*Cut at k = 1: best left part 4, best right part 6, plus the last merge 10.*

The left part and the right part never touch each other until that last merge. So the cheapest way to build the left part does not depend on the right part. Each part is a smaller copy of the same problem.

> 💡 **dp[i][j] = min over every k of dp[i][k] + dp[k + 1][j] + sum of piles i to j.** Try every split point and keep the cheapest.

Why is this always correct? Every order ends with some last merge at some split point k. We try every k. For each one we use the best possible left part and the best possible right part. So the best order of all is among the ones we try.

A row of n piles has only about n² / 2 intervals. Each one is solved once and stored in a table. That is how billions of orders shrink into a small table.

## 3. The State and the Split

The **state** is the small piece of information that names one subproblem. Here it is a pair of indices. `dp[i][j]` is the minimum cost to merge piles `i` to `j` into one pile. Both ends are included.

### Base Case

An interval with one pile needs no merge at all. So `dp[i][i] = 0` for every i. These are the smallest intervals and everything else is built on top of them.

### Try Every Split Point

For an interval from i to j the split point k runs from i to j − 1. The left part is i to k and the right part is k + 1 to j. Both parts always hold at least one pile.

![dp03 over 3, 1, 4, 2 with the three cuts k = 0, k = 1 and k = 2](images/dynamic-programming-interval-dp/04-split-points-0c56a2cf.png)

*An interval of 4 piles has 3 split points.*

An interval of length L has L − 1 split points. For the interval 0 to 3 that is k = 0, 1 and 2.

### The Merge Cost

We call the cost of the last merge `costToMerge(prefix, i, k, j)`. For stones it is the sum of piles i to j. Adding those piles in a loop every time would be slow.

So we build a **prefix sum** array once. `prefix[x]` is the sum of the first x piles. The sum of piles i to j is then `prefix[j + 1] − prefix[i]`, which takes O(1) time.

![Prefix array 0, 3, 4, 8, 10. The sum of piles 1 to 3 is prefix4 − prefix1 = 10 − 3 = 7](images/dynamic-programming-interval-dp/05-prefix-sum-b0edc4c7.png)

*One subtraction gives the sum of any interval.*

For `a = [3, 1, 4, 2]` the prefix array is 0, 3, 4, 8, 10. The sum of piles 1 to 3 is 10 − 3 = 7. That matches 1 + 4 + 2.

> **Note:** For stones the merge cost does not depend on k. In other problems it does. In matrix chain multiplication the cost uses the matrix size at the split. That is why the function still takes k.

## 4. Iterate by Interval Length

The order in which we fill the table matters. To compute `dp[i][j]` we read `dp[i][k]` and `dp[k + 1][j]`. Both are shorter intervals, so every shorter interval must be ready first.

The simplest way is to loop over the **length** of the interval, starting from 2. For each length we try every start `i`. The end is `j = i + len − 1`.

![Length 1 cells are all 0. Length 2 cells come next and then length 3 cells. The single length 4 cell 0,3 is the answer](images/dynamic-programming-interval-dp/06-fill-order-1aa43f0b.png)

*Fill all length 2 cells, then length 3, then length 4.*

With 4 piles there are 4 intervals of length 1 and 3 of length 2. There are 2 of length 3 and only 1 of length 4. That last one covers 0 to 3 and holds the answer.

> 💡 **Outer loop over length. Middle loop over the start i. Inner loop over the split point k.** Short intervals are always ready before long ones.

> **Note:** Running i upward from 0 with j upward from i is wrong. `dp[0][3]` would read `dp[1][3]` before it is filled. Running i downward from n − 1 with j upward from i + 1 also works, because every part it reads is already done.

## 5. Step by Step Example

Let us fill the table for `a = [3, 1, 4, 2]`. The prefix array is 0, 3, 4, 8, 10. Every `dp[i][i]` starts at 0.

### Length 2

An interval of two piles has only one split. Its cost is just the sum of the two piles. So `dp[0][1] = 4` and `dp[1][2] = 5`. The last one is `dp[2][3] = 6`.

![dp01 = 3 + 1 = 4, dp12 = 1 + 4 = 5 and dp23 = 4 + 2 = 6](images/dynamic-programming-interval-dp/07-length-two-fb48964d.png)

*Each pair of neighbours costs its own sum.*

### Length 3 From 0 to 2

Piles 3, 1, 4 have sum 8. With k = 0 the cost is dp[0][0] + dp[1][2] + 8 = 0 + 5 + 8 = 13. With k = 1 it is dp[0][1] + dp[2][2] + 8 = 4 + 0 + 8 = 12.

The smaller one wins. So `dp[0][2] = 12`.

![dp02 for 3, 1, 4 with sum 8. k = 0 gives 13 and k = 1 gives 12, so dp02 = 12](images/dynamic-programming-interval-dp/08-dp-0-2-a0a912c4.png)

*Merging 3 and 1 first is cheaper here.*

### Length 3 From 1 to 3

Piles 1, 4, 2 have sum 7. With k = 1 the cost is dp[1][1] + dp[2][3] + 7 = 0 + 6 + 7 = 13. With k = 2 it is dp[1][2] + dp[3][3] + 7 = 5 + 0 + 7 = 12. So `dp[1][3] = 12`.

![dp13 for 1, 4, 2 with sum 7. k = 1 gives 13 and k = 2 gives 12, so dp13 = 12](images/dynamic-programming-interval-dp/09-dp-1-3-e62103ed.png)

*Merging 1 and 4 first is cheaper here.*

### The Whole Row

Piles 3, 1, 4, 2 have sum 10. There are three split points to try.

- k = 0: dp[0][0] + dp[1][3] + 10 = 0 + 12 + 10 = 22
- k = 1: dp[0][1] + dp[2][3] + 10 = 4 + 6 + 10 = **20**
- k = 2: dp[0][2] + dp[3][3] + 10 = 12 + 0 + 10 = 22

![dp03 for 3, 1, 4, 2 with sum 10. k = 0 gives 22, k = 1 gives 20 and k = 2 gives 22](images/dynamic-programming-interval-dp/10-dp-0-3-65792fbf.png)

*The split at k = 1 gives the minimum 20.*

The minimum is 20 at k = 1. So `dp[0][3] = 20`.

| Step | Interval | Sum | Split totals | dp |
|---|---|---|---|---|
| 1 | 0 to 1: 3, 1 | 4 | k=0: 4 | 4 |
| 2 | 1 to 2: 1, 4 | 5 | k=1: 5 | 5 |
| 3 | 2 to 3: 4, 2 | 6 | k=2: 6 | 6 |
| 4 | 0 to 2: 3, 1, 4 | 8 | k=0: 13   k=1: 12 | 12 |
| 5 | 1 to 3: 1, 4, 2 | 7 | k=1: 13   k=2: 12 | 12 |
| 6 | 0 to 3: 3, 1, 4, 2 | 10 | k=0: 22   k=1: 20   k=2: 22 | **20** |

### Read Back the Best Order

The best split of the whole row was k = 1. So the last merge joins piles 0 to 1 with piles 2 to 3. Inside them we merge 3 with 1 for 4 and 4 with 2 for 6. The last merge costs 10.

![Merge 3 and 1 for 4, merge 4 and 2 for 6, then merge 4 and 6 for 10. The total is 20](images/dynamic-programming-interval-dp/11-best-order-769e2084.png)

*The best order is (3 1) (4 2) with total 4 + 6 + 10 = 20.*

The answer is **20**. It is the same as the best row in the naive table. We solved only 6 intervals instead of listing every order.

## 6. Code Implementation

`solve` takes the piles and returns the minimum total cost to merge them into one pile. It builds the prefix sums and fills `dp` by interval length. Then it returns `dp[0][n − 1]`. The `main` function runs the example and prints 20.

C# uses PascalCase names and Python uses snake_case names. Python and Go call the length `length`, because `len` is a built-in function there.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <climits>
#include <algorithm>
using namespace std;

int costToMerge(const vector<int>& prefix, int i, int k, int j) {
    return prefix[j + 1] - prefix[i];
}

int solve(const vector<int>& a) {
    int n = a.size();
    if (n <= 1) {
        return 0;
    }
    vector<int> prefix(n + 1, 0);
    for (int i = 0; i < n; i++) {
        prefix[i + 1] = prefix[i] + a[i];
    }
    vector<vector<int>> dp(n, vector<int>(n, 0));
    for (int len = 2; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            dp[i][j] = INT_MAX;
            for (int k = i; k < j; k++) {
                dp[i][j] = min(dp[i][j], dp[i][k] + dp[k + 1][j] + costToMerge(prefix, i, k, j));
            }
        }
    }
    return dp[0][n - 1];
}

int main() {
    vector<int> a = {3, 1, 4, 2};
    cout << solve(a) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static int costToMerge(int[] prefix, int i, int k, int j) {
        return prefix[j + 1] - prefix[i];
    }

    static int solve(int[] a) {
        int n = a.length;
        if (n <= 1) {
            return 0;
        }
        int[] prefix = new int[n + 1];
        for (int i = 0; i < n; i++) {
            prefix[i + 1] = prefix[i] + a[i];
        }
        int[][] dp = new int[n][n];
        for (int len = 2; len <= n; len++) {
            for (int i = 0; i + len - 1 < n; i++) {
                int j = i + len - 1;
                dp[i][j] = Integer.MAX_VALUE;
                for (int k = i; k < j; k++) {
                    dp[i][j] = Math.min(dp[i][j], dp[i][k] + dp[k + 1][j] + costToMerge(prefix, i, k, j));
                }
            }
        }
        return dp[0][n - 1];
    }

    public static void main(String[] args) {
        int[] a = {3, 1, 4, 2};
        System.out.println(solve(a));
    }
}

```

**python**

```python
def cost_to_merge(prefix, i, k, j):
    return prefix[j + 1] - prefix[i]


def solve(a):
    n = len(a)
    if n <= 1:
        return 0
    prefix = [0] * (n + 1)
    for i in range(n):
        prefix[i + 1] = prefix[i] + a[i]
    dp = [[0] * n for _ in range(n)]
    for length in range(2, n + 1):
        for i in range(n - length + 1):
            j = i + length - 1
            dp[i][j] = float("inf")
            for k in range(i, j):
                dp[i][j] = min(dp[i][j], dp[i][k] + dp[k + 1][j] + cost_to_merge(prefix, i, k, j))
    return dp[0][n - 1]


if __name__ == "__main__":
    a = [3, 1, 4, 2]
    print(solve(a))

```

**csharp**

```csharp
using System;

public class Program
{
    static int CostToMerge(int[] prefix, int i, int k, int j)
    {
        return prefix[j + 1] - prefix[i];
    }

    static int Solve(int[] a)
    {
        int n = a.Length;
        if (n <= 1)
        {
            return 0;
        }
        int[] prefix = new int[n + 1];
        for (int i = 0; i < n; i++)
        {
            prefix[i + 1] = prefix[i] + a[i];
        }
        int[,] dp = new int[n, n];
        for (int len = 2; len <= n; len++)
        {
            for (int i = 0; i + len - 1 < n; i++)
            {
                int j = i + len - 1;
                dp[i, j] = int.MaxValue;
                for (int k = i; k < j; k++)
                {
                    dp[i, j] = Math.Min(dp[i, j], dp[i, k] + dp[k + 1, j] + CostToMerge(prefix, i, k, j));
                }
            }
        }
        return dp[0, n - 1];
    }

    static void Main()
    {
        int[] a = { 3, 1, 4, 2 };
        Console.WriteLine(Solve(a));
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

func costToMerge(prefix []int, i, k, j int) int {
	return prefix[j+1] - prefix[i]
}

func solve(a []int) int {
	n := len(a)
	if n <= 1 {
		return 0
	}
	prefix := make([]int, n+1)
	for i := 0; i < n; i++ {
		prefix[i+1] = prefix[i] + a[i]
	}
	dp := make([][]int, n)
	for i := range dp {
		dp[i] = make([]int, n)
	}
	for length := 2; length <= n; length++ {
		for i := 0; i+length-1 < n; i++ {
			j := i + length - 1
			dp[i][j] = math.MaxInt64
			for k := i; k < j; k++ {
				dp[i][j] = min(dp[i][j], dp[i][k]+dp[k+1][j]+costToMerge(prefix, i, k, j))
			}
		}
	}
	return dp[0][n-1]
}

func main() {
	a := []int{3, 1, 4, 2}
	fmt.Println(solve(a))
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

```

- The first check returns 0 when there are fewer than 2 piles. Nothing needs merging, and it keeps `dp[0][n − 1]` from reading outside the table.
- `prefix[i + 1] = prefix[i] + a[i]` builds the prefix sums in one pass. `costToMerge` then returns the sum of piles i to j with one subtraction.
- The outer loop starts at length 2. Length 1 intervals are already 0 because the table starts full of zeros.
- `j = i + len − 1` is the last index of the interval. The start loop stops before j would pass the end of the row.
- `dp[i][j]` starts at the largest int, so the first split always replaces it. The `k` loop runs from i to j − 1 and keeps the cheapest total.
- In `main`, `solve([3, 1, 4, 2])` prints 20. This matches the dry run.

## 7. Classic Interval DP Problems

Many famous problems use the same shape. Only the meaning of `dp[i][j]` and the cost of the last move change.

| Problem | dp[i][j] means | Choice | Cost of the last move |
|---|---|---|---|
| Merging stones (this doc) | min cost to merge piles i to j | split point k | sum of piles i to j |
| Matrix Chain Multiplication | min multiplications for matrices i to j | split point k | rows of i × columns of k × columns of j |
| Burst Balloons, LeetCode 312 | max coins from balloons i to j | balloon k burst last | nums[i − 1] × nums[k] × nums[j + 1] |
| Longest Palindromic Subsequence, LeetCode 516 | longest palindrome inside s[i..j] | match or drop an end | +2 when s[i] = s[j] |

### Burst Balloons Thinks About the Last Move

In Burst Balloons you earn the product of a balloon and its two neighbours when you burst it. If you choose the first balloon to burst, the neighbours of other balloons change later. The two sides still depend on each other.

So pick the balloon `k` that is burst **last** inside i to j. While it is still there, it keeps the left side and the right side apart. When it finally bursts, its neighbours are the fixed borders `i − 1` and `j + 1`.

This is the same last move idea we used for stones. The last merge or the last burst cuts the interval into two parts that never affect each other.

### A Recipe for Any Interval DP

- Check that the answer for a range i to j can be built from answers for smaller ranges inside it.
- Decide what the last action in the range is. It can be the last merge or the last balloon burst.
- Write `dp[i][j]` as the best over every choice of k of the inner parts plus the cost of that last action.
- Set the base case for the smallest intervals.
- Loop by interval length, then by the start i, then by k. The answer is usually `dp[0][n − 1]`.

## 8. Time and Space Complexity

There are about n² / 2 intervals. Each one tries up to n split points. With prefix sums each try costs O(1).

| Approach | Time | Space | Why |
|---|---|---|---|
| Try every merge order | Exponential | O(n) | Catalan number of n − 1 orders |
| Interval DP with a sum loop | O(n⁴) | O(n²) | O(n³) split tries, each adds up to n piles |
| Interval DP with prefix sums | O(n³) | O(n²) | O(n³) split tries, each O(1) |

The exact count of split tries adds (len − 1) × (number of intervals of that length) over every length. For n = 4 that is 1 × 3 + 2 × 2 + 3 × 1 = 10 tries. The count grows like n³ / 6, so the time is O(n³).

Space is O(n²) for the table and O(n) for the prefix array. For n = 500 that is a quarter million cells and about 21 million split tries. That runs well within time limits.

A cubic DP is normal for interval problems. This is why such questions usually keep n to a few hundred.

## 9. Common Mistakes

These are the bugs beginners hit most often with interval DP.

- **Filling the table in the wrong order.** Running i and j both upward reads `dp[k + 1][j]` before it is filled. Fix: loop by length, or run i downward from n − 1.
- **Off by one in the split range.** Letting k reach j leaves the right part empty. Fix: run k from i to j − 1 so both parts hold at least one element.
- **Adding up the interval inside the k loop.** A loop for the sum makes the whole thing O(n⁴). Fix: build prefix sums once and use `prefix[j + 1] − prefix[i]`.
- **Using greedy instead of DP.** Merging the cheapest neighbouring pair first feels right but can fail. For 3, 2, 2, 3 greedy pays 4 + 7 + 10 = 21. The DP finds 5 + 5 + 10 = 20. Fix: try every split point.
- **Thinking about the first move instead of the last.** In Burst Balloons the first burst changes who is next to whom. Fix: choose the action that happens last in the interval.
- **Overflow.** Adding to a cell that still holds the largest int wraps around to a negative number. Fix: fill in the right order so every part you read is a real value. Use 64 bit numbers when totals can pass about 2 billion.

## 10. When To Use It

Look for these signals in the problem statement.

- The input is a row of items that must stay in order, such as an array or a string.
- You **merge**, **burst** or **remove** items, and the order of those moves changes the total.
- It asks for the minimum cost or the maximum score for the **whole range**.
- The answer for a range can be built from smaller ranges inside it.
- n is small. Usually it is a few hundred at most, so O(n³) fits.

![Decision: if the answer is for a range of a row and it is built from smaller inner ranges, use interval DP filled by length](images/dynamic-programming-interval-dp/12-when-to-use-b07fd0e6.png)

*First check for a range, then check that it is built from smaller ranges.*

### Classic Problems

- Merging neighbouring stone piles at minimum cost (the example above)
- Matrix Chain Multiplication
- Burst Balloons, LeetCode 312
- Minimum Cost to Merge Stones, LeetCode 1000 (merges K piles at a time, our example is K = 2)
- Longest Palindromic Subsequence, LeetCode 516

## 11. Key Takeaways

- Interval DP stores the best answer for every range in `dp[i][j]` and builds long ranges from short ones.
- Think about the last move in a range. It cuts the range at some k into a left part and a right part that do not affect each other.
- The rule is dp[i][j] = best over k of dp[i][k] + dp[k + 1][j] + the cost of the last move.
- Fill the table by increasing length so every inner range is ready when you need it.
- Prefix sums make range sums O(1). The usual cost is O(n³) time and O(n²) space.
- Spot it when items in a row are merged or burst and the order changes the total.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Burst Balloons](https://leetcode.com/problems/burst-balloons/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/burst-balloons.md) |
| 2 | [Minimum Cost to Cut a Stick](https://leetcode.com/problems/minimum-cost-to-cut-a-stick/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/minimum-cost-to-cut-a-stick.md) |
| 3 | [Strange Printer](https://leetcode.com/problems/strange-printer/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/strange-printer.md) |
