# Introduction to DP Optimization Techniques

*Dynamic Programming › DP Optimization Techniques*

Source: https://algorithmxlr8.io/dsa-topic/dynamic-programming-dp-optimization-techniques

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dynamic-programming-dp-optimization-techniques-4e611c526f941e2ebe62.mp4)

[![Video lesson](images/dynamic-programming-dp-optimization-techniques/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dynamic-programming-dp-optimization-techniques-4e611c526f941e2ebe62.mp4)

## Introduction

**DP optimisation** means taking a dynamic programming solution that already gives the right answer and making it use less memory or less time. The answer stays the same. Only the cost changes.

Think of a long sum done on paper. You do not keep every rough page. You keep only the last line you still need. And if you keep adding the same column again and again, you write its total once and reuse it.

Interview and contest limits are often set so that the plain DP fails. A table of 10,000 × 10,000 int values needs about 400 MB. A loop of n × k steps with n = k = 100,000 does 10 billion steps. A few standard tricks turn such a solution into one that passes.

By the end of this doc you will be able to read a DP transition and pick the right trick to cut its memory or its time.

![A correct DP splits into two problems: too much memory leads to a rolling array, too slow leads to prefix sums, a monotonic deque or binary search](images/dynamic-programming-dp-optimization-techniques/01-overview-d91b1343.png)

*The two things we fight and the tools for each*

## 1. The Problem It Solves

Our main example is a grid with `m = 3` rows and `n = 4` columns. A robot starts at the top left cell and can only move right or down. In how many different ways can it reach the bottom right cell?

The plain DP keeps a table `dp[i][j]`. It holds the number of ways to reach row i and column j. A cell is reached from the cell above or from the cell on its left. So `dp[i][j] = dp[i − 1][j] + dp[i][j − 1]`.

Every cell in the top row and the left column is 1. There is only one straight path to each of them.

### The Full Table

| Row | j=0 | j=1 | j=2 | j=3 |
|---|---|---|---|---|
| 0 | 1 | 1 | 1 | 1 |
| 1 | 1 | 2 | 3 | 4 |
| 2 | 1 | 3 | 6 | **10** |

The answer is **10**. Look at how `dp[2][2]` is filled. It reads only the cell above and the cell on its left.

![dp22 = 6 is built from the cell above dp12 = 3 and the cell on the left dp21 = 3](images/dynamic-programming-dp-optimization-techniques/02-dependency-f015a53e.png)

*Each cell reads only its up and left neighbours*

### Why the Plain Way Is Costly

The table has m × n cells, so it uses O(m × n) memory. For a 10,000 by 10,000 grid that is 100 million numbers. Yet while we fill row 2 we never look at row 0 again. Most of the table is stored for nothing.

Time can be wasted too. Take a second problem. You climb `n = 5` stairs and each move climbs 1, 2 or 3 stairs. So the biggest move is `k = 3`.

The number of ways to reach stair i is `dp[i] = dp[i − 1] + dp[i − 2] + ... + dp[i − k]`, skipping any index below 0. We set `dp[0] = 1` because there is one way to stand on the ground. A plain loop adds k values for every stair. That is O(n × k) time.

## 2. The Core Idea

Every DP has a **state** and a **transition**. The state is what one cell means. The transition is the formula that fills a cell from older cells.

Optimisation never changes the state or the transition. It only changes how we store old cells and how we read them. So look at one transition and ask two questions. Which old values does it read? How does it read them?

![Look at what one transition reads: if it reads only the last row keep that row to save space, if it loops over a range answer the range fast to save time](images/dynamic-programming-dp-optimization-techniques/03-core-idea-754acb01.png)

*Two questions decide the optimisation*

If it reads only the last row, every older row is dead weight. Keep that one row and memory drops from O(m × n) to O(n). This is the **rolling array**.

If it loops over a range of old values, we pay for that loop again for every state. Keep a helper that answers the range quickly instead. A prefix sum gives a range sum. A monotonic deque gives a window maximum. Binary search finds a boundary in a sorted list.

> 💡 **Same state, same transition, same answer.** Keep only what the transition still reads, and read it with a faster helper.

Why is this always safe? Each cell depends only on the values its transition reads. We still have every value that is read, and each one is exact. So every cell gets the same number as in the plain DP.

## 3. Rolling Arrays

A **rolling array** keeps only the rows that the transition still needs. When a new row is finished it takes the place of the old one. The stored row rolls down the table.

![Full table of m × n cells, then two rows prev and cur, then one row of n cells](images/dynamic-programming-dp-optimization-techniques/04-two-rows-to-one-0d06e7f3.png)

*From the full table to two rows to one row*

### Two Rows

The safe first step keeps two arrays. `prev` holds row i − 1 and `cur` holds row i. After each row we copy `cur` into `prev`. Memory is now 2 × n numbers, which is O(n).

### One Row Updated in Place

For unique paths we can use a single array `dp` of size n. Just before we update `dp[j]` it still holds the value from the row above. `dp[j − 1]` was already updated in this pass. So it holds the left value of the new row.

![One row while filling row 2: j=0 and j=1 already hold row 2, j=2 changes from 3 to 6, j=3 still holds row 1](images/dynamic-programming-dp-optimization-techniques/05-rolling-update-70c6c29b.png)

*dp[j] holds the old up value and dp[j − 1] holds the new left value*

So the 2D formula `dp[i][j] = dp[i − 1][j] + dp[i][j − 1]` becomes the one line `dp[j] += dp[j − 1]`. Index j = 0 is never updated because it is always 1.

> **Note:** The loop direction matters. Here j goes from left to right because we want the new left value. In a one row 0/1 knapsack the capacity loop goes from right to left. That keeps the old values the update still reads, so each item is used at most once.

## 4. Step by Step Example

Let us run the one row version for `m = 3` and `n = 4`. We start with `dp = [1, 1, 1, 1]`. That is row 0, because each cell of the top row has exactly one path.

### Row 1

`dp[0]` stays 1. Then `dp[1]` = 1 + 1 = 2. `dp[2]` = 1 + 2 = 3. `dp[3]` = 1 + 3 = 4. In each sum the first number is the old up value and the second is the new left value.

![After row 1 the single row is 1, 2, 3, 4](images/dynamic-programming-dp-optimization-techniques/06-row-1-1535c182.png)

*Row 1 is built in place from row 0*

### Row 2

`dp[1]` = 2 + 1 = 3. `dp[2]` = 3 + 3 = 6. `dp[3]` = 4 + 6 = 10. The last cell now holds the answer.

![After row 2 the single row is 1, 3, 6, 10 and the last cell 10 is the answer](images/dynamic-programming-dp-optimization-techniques/07-row-2-ffb3c0a1.png)

*Row 2 ends with the answer 10*

| Step | Cell | Up + left | dp after the step |
|---|---|---|---|
| 0 | row 0 | none | [1, 1, 1, 1] |
| 1 | row 1, j=1 | 1 + 1 = 2 | [1, 2, 1, 1] |
| 2 | row 1, j=2 | 1 + 2 = 3 | [1, 2, 3, 1] |
| 3 | row 1, j=3 | 1 + 3 = 4 | [1, 2, 3, 4] |
| 4 | row 2, j=1 | 2 + 1 = 3 | [1, 3, 3, 4] |
| 5 | row 2, j=2 | 3 + 3 = 6 | [1, 3, 6, 4] |
| 6 | row 2, j=3 | 4 + 6 = 10 | [1, 3, 6, 10] |

The answer is **10**, the same as the full table. We stored 4 numbers instead of 12.

> **Note:** A rolling row keeps only the final counts or best values. If the question also asks for the actual path or the chosen items, keep the full table or an extra array to trace it back.

## 5. Prefix Sums for Range Transitions

A **prefix sum** array `pre` stores running totals. `pre[i]` is the sum of the first i values, that is `dp[0] + dp[1] + ... + dp[i − 1]`. With it the sum of any block of neighbours is one subtraction.

The stairs transition adds `dp[i − k]` up to `dp[i − 1]`. That block sum is `pre[i] − pre[i − k]`. Near the start i − k can be below 0. So we use `pre[max(0, i − k)]`.

![To compute dp4 with k = 3 the window is dp1, dp2, dp3 = 1, 2, 4 and dp4 = pre4 − pre1 = 8 − 1 = 7](images/dynamic-programming-dp-optimization-techniques/08-prefix-sum-21b2ac34.png)

*One subtraction replaces a loop over the window*

### Fill the Stairs

Take `n = 5` and `k = 3`. We start with `dp[0] = 1`, `pre[0] = 0` and `pre[1] = 1`. After each new `dp[i]` we set `pre[i + 1] = pre[i] + dp[i]`.

| i | Window | dp[i] = pre[i] − pre[start] | pre[i + 1] |
|---|---|---|---|
| 1 | dp[0] | 1 − 0 = 1 | 2 |
| 2 | dp[0] to dp[1] | 2 − 0 = 2 | 4 |
| 3 | dp[0] to dp[2] | 4 − 0 = 4 | 8 |
| 4 | dp[1] to dp[3] | 8 − 1 = 7 | 15 |
| 5 | dp[2] to dp[4] | 15 − 2 = **13** | 28 |

Check one row by hand. For i = 4 the window is 1 + 2 + 4 = 7, which matches 8 − 1. There are **13** ways to climb 5 stairs.

Each stair now costs O(1) instead of k additions. So the whole DP is O(n).

## 6. Monotonic Deque for Window Transitions

Now the transition takes the **maximum** of a window of old values. Subtraction cannot undo a maximum, so prefix sums do not help here.

Our example is Jump Game VI. You stand at index 0 of `nums = [1, -1, -2, 4, -7, 3]`. Each jump moves forward by 1 or 2 steps, so `k = 2`. Your score is the sum of every number you land on. Find the best score at the last index.

`dp[i]` is the best score that ends at index i. So `dp[i] = nums[i] + max(dp[i − k] ... dp[i − 1])`. Scanning k values for every index costs O(n × k).

### What the Deque Keeps

A **deque** is a list where you can add or remove at both ends. We store indices in it. Their dp values always go down from front to back. That is why it is called **monotonic**. So the front always holds the best index of the window.

- **Expire**: pop from the front while the front index is less than i − k.
- **Read**: `dp[i] = nums[i] + dp[front]`.
- **Push**: pop from the back while its dp is ≤ `dp[i]`. Then push i at the back.

Why can we throw away a back index for good? It is older than i and its dp is not bigger. Index i stays in the window at least as long. So the older index can never be the best again.

### Index 3

At i = 3 the window is indices 1 to 2. Index 0 is older than 3 − 2 = 1, so it leaves from the front. The front is now index 1 with dp 0. So `dp[3]` = 4 + 0 = 4.

![At i = 3 index 0 is out of the window, the window holds dp 0 and dp −1, and dp3 = 4 + 0 = 4](images/dynamic-programming-dp-optimization-techniques/09-deque-window-a07d0ff5.png)

*The front of the deque gives the window maximum*

Next comes the push. dp 4 is bigger than dp 0 and dp −1 at the back. Both indices are popped and the deque holds only index 3.

![Deque with index 1 dp 0 and index 2 dp −1 becomes deque with only index 3 dp 4](images/dynamic-programming-dp-optimization-techniques/10-deque-pop-76202623.png)

*A bigger new value removes the smaller ones behind it*

### Index 5

At i = 5 the window is indices 3 to 4. The front is index 3 with dp 4. So `dp[5]` = 3 + 4 = **7**.

![At i = 5 the window holds dp 4 and dp −3, the front is index 3, and dp5 = 3 + 4 = 7](images/dynamic-programming-dp-optimization-techniques/11-jump-answer-eb88660e.png)

*The last index gives the best score 7*

| i | nums[i] | Expired | Front | dp[i] | Deque after (index:dp) |
|---|---|---|---|---|---|
| 0 | 1 | none | none | 1 | [0:1] |
| 1 | −1 | none | 0 | −1 + 1 = 0 | [0:1, 1:0] |
| 2 | −2 | none | 0 | −2 + 1 = −1 | [0:1, 1:0, 2:−1] |
| 3 | 4 | 0 | 1 | 4 + 0 = 4 | [3:4] |
| 4 | −7 | none | 3 | −7 + 4 = −3 | [3:4, 4:−3] |
| 5 | 3 | none | 3 | 3 + 4 = **7** | [5:7] |

The best score is **7**. It comes from the path 0 → 1 → 3 → 5, which is 1 − 1 + 4 + 3 = 7.

Every index is pushed once and popped at most once. So the whole DP is O(n). We say each step costs **amortised** O(1), which means O(1) on average over the whole run.

## 7. Binary Search and Advanced Techniques

Some transitions look for a **boundary** in a sorted list. Binary search finds it in O(log n) instead of a scan in O(n).

### Binary Search in LIS

The classic case is the Longest Increasing Subsequence, or LIS. We keep a sorted list `tails`. `tails[t]` is the smallest last value of any increasing subsequence of length t + 1.

For each number we binary search the first tail that is ≥ the number and replace it. If there is no such tail, we append the number. Here is the run for `[10, 9, 2, 5, 3, 7, 101, 18]`.

| Number | Action | tails |
|---|---|---|
| 10 | append | [10] |
| 9 | replace 10 | [9] |
| 2 | replace 9 | [2] |
| 5 | append | [2, 5] |
| 3 | replace 5 | [2, 3] |
| 7 | append | [2, 3, 7] |
| 101 | append | [2, 3, 7, 101] |
| 18 | replace 101 | [2, 3, 7, 18] |

The list ends with 4 values, so the LIS length is **4**. The DP drops from O(n²) to O(n log n).

### Named Advanced Techniques

Some hard problems need tricks that change the shape of the transition. You will rarely need them in interviews. Still, learn their names. A very tight limit then tells you what is expected.

| Technique | When it applies | Before | After |
|---|---|---|---|
| Divide and conquer optimisation | the best split point opt[i] never moves left as i grows | O(k × n²) | O(k × n log n) |
| Knuth optimisation | interval DP with opt[i][j − 1] ≤ opt[i][j] ≤ opt[i + 1][j] | O(n³) | O(n²) |
| Convex hull trick | dp[i] is the min or max of lines a × x + b, one line per old state | O(n²) | O(n) or O(n log n) |

Here `opt[i]` is the old index that gives the best value for state i. The letter k is the number of layers, such as the number of groups to split into.

The convex hull trick runs in O(n) when the slopes and the queries come in sorted order. Otherwise it needs O(n log n).

## 8. Code Implementation

The program has one function per technique. `uniquePaths` counts grid paths with one rolling row. `countWays` counts stair climbs with prefix sums. `maxResult` finds the best jump score with a monotonic deque. `main` runs the three examples from this doc and prints 10, 13 and 7.

C# uses PascalCase names and Python uses snake_case names. The logic is the same in every language.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <deque>
#include <algorithm>
using namespace std;

int uniquePaths(int m, int n) {
    vector<int> dp(n, 1);
    for (int i = 1; i < m; i++) {
        for (int j = 1; j < n; j++) {
            dp[j] += dp[j - 1];
        }
    }
    return dp[n - 1];
}

int countWays(int n, int k) {
    vector<int> dp(n + 1, 0);
    vector<int> pre(n + 2, 0);
    dp[0] = 1;
    pre[1] = 1;
    for (int i = 1; i <= n; i++) {
        dp[i] = pre[i] - pre[max(0, i - k)];
        pre[i + 1] = pre[i] + dp[i];
    }
    return dp[n];
}

int maxResult(const vector<int>& nums, int k) {
    int n = nums.size();
    vector<int> dp(n);
    deque<int> dq;
    dp[0] = nums[0];
    dq.push_back(0);
    for (int i = 1; i < n; i++) {
        while (dq.front() < i - k) {
            dq.pop_front();
        }
        dp[i] = nums[i] + dp[dq.front()];
        while (!dq.empty() && dp[dq.back()] <= dp[i]) {
            dq.pop_back();
        }
        dq.push_back(i);
    }
    return dp[n - 1];
}

int main() {
    cout << "uniquePaths(3, 4) = " << uniquePaths(3, 4) << endl;
    cout << "countWays(5, 3) = " << countWays(5, 3) << endl;
    vector<int> nums = {1, -1, -2, 4, -7, 3};
    cout << "maxResult = " << maxResult(nums, 2) << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayDeque;
import java.util.Arrays;
import java.util.Deque;

public class Main {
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

    static int countWays(int n, int k) {
        int[] dp = new int[n + 1];
        int[] pre = new int[n + 2];
        dp[0] = 1;
        pre[1] = 1;
        for (int i = 1; i <= n; i++) {
            dp[i] = pre[i] - pre[Math.max(0, i - k)];
            pre[i + 1] = pre[i] + dp[i];
        }
        return dp[n];
    }

    static int maxResult(int[] nums, int k) {
        int n = nums.length;
        int[] dp = new int[n];
        Deque<Integer> dq = new ArrayDeque<>();
        dp[0] = nums[0];
        dq.addLast(0);
        for (int i = 1; i < n; i++) {
            while (dq.peekFirst() < i - k) {
                dq.pollFirst();
            }
            dp[i] = nums[i] + dp[dq.peekFirst()];
            while (!dq.isEmpty() && dp[dq.peekLast()] <= dp[i]) {
                dq.pollLast();
            }
            dq.addLast(i);
        }
        return dp[n - 1];
    }

    public static void main(String[] args) {
        System.out.println("uniquePaths(3, 4) = " + uniquePaths(3, 4));
        System.out.println("countWays(5, 3) = " + countWays(5, 3));
        int[] nums = {1, -1, -2, 4, -7, 3};
        System.out.println("maxResult = " + maxResult(nums, 2));
    }
}

```

**python**

```python
from collections import deque


def unique_paths(m, n):
    dp = [1] * n
    for i in range(1, m):
        for j in range(1, n):
            dp[j] += dp[j - 1]
    return dp[n - 1]


def count_ways(n, k):
    dp = [0] * (n + 1)
    pre = [0] * (n + 2)
    dp[0] = 1
    pre[1] = 1
    for i in range(1, n + 1):
        dp[i] = pre[i] - pre[max(0, i - k)]
        pre[i + 1] = pre[i] + dp[i]
    return dp[n]


def max_result(nums, k):
    n = len(nums)
    dp = [0] * n
    dq = deque()
    dp[0] = nums[0]
    dq.append(0)
    for i in range(1, n):
        while dq[0] < i - k:
            dq.popleft()
        dp[i] = nums[i] + dp[dq[0]]
        while dq and dp[dq[-1]] <= dp[i]:
            dq.pop()
        dq.append(i)
    return dp[n - 1]


if __name__ == "__main__":
    print("unique_paths(3, 4) =", unique_paths(3, 4))
    print("count_ways(5, 3) =", count_ways(5, 3))
    nums = [1, -1, -2, 4, -7, 3]
    print("max_result =", max_result(nums, 2))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static int UniquePaths(int m, int n)
    {
        int[] dp = new int[n];
        Array.Fill(dp, 1);
        for (int i = 1; i < m; i++)
        {
            for (int j = 1; j < n; j++)
            {
                dp[j] += dp[j - 1];
            }
        }
        return dp[n - 1];
    }

    static int CountWays(int n, int k)
    {
        int[] dp = new int[n + 1];
        int[] pre = new int[n + 2];
        dp[0] = 1;
        pre[1] = 1;
        for (int i = 1; i <= n; i++)
        {
            dp[i] = pre[i] - pre[Math.Max(0, i - k)];
            pre[i + 1] = pre[i] + dp[i];
        }
        return dp[n];
    }

    static int MaxResult(int[] nums, int k)
    {
        int n = nums.Length;
        int[] dp = new int[n];
        LinkedList<int> dq = new LinkedList<int>();
        dp[0] = nums[0];
        dq.AddLast(0);
        for (int i = 1; i < n; i++)
        {
            while (dq.First.Value < i - k)
            {
                dq.RemoveFirst();
            }
            dp[i] = nums[i] + dp[dq.First.Value];
            while (dq.Count > 0 && dp[dq.Last.Value] <= dp[i])
            {
                dq.RemoveLast();
            }
            dq.AddLast(i);
        }
        return dp[n - 1];
    }

    static void Main()
    {
        Console.WriteLine("UniquePaths(3, 4) = " + UniquePaths(3, 4));
        Console.WriteLine("CountWays(5, 3) = " + CountWays(5, 3));
        int[] nums = { 1, -1, -2, 4, -7, 3 };
        Console.WriteLine("MaxResult = " + MaxResult(nums, 2));
    }
}

```

**go**

```go
package main

import "fmt"

func uniquePaths(m int, n int) int {
	dp := make([]int, n)
	for j := range dp {
		dp[j] = 1
	}
	for i := 1; i < m; i++ {
		for j := 1; j < n; j++ {
			dp[j] += dp[j-1]
		}
	}
	return dp[n-1]
}

func countWays(n int, k int) int {
	dp := make([]int, n+1)
	pre := make([]int, n+2)
	dp[0] = 1
	pre[1] = 1
	for i := 1; i <= n; i++ {
		dp[i] = pre[i] - pre[max(0, i-k)]
		pre[i+1] = pre[i] + dp[i]
	}
	return dp[n]
}

func maxResult(nums []int, k int) int {
	n := len(nums)
	dp := make([]int, n)
	dq := []int{}
	dp[0] = nums[0]
	dq = append(dq, 0)
	for i := 1; i < n; i++ {
		for dq[0] < i-k {
			dq = dq[1:]
		}
		dp[i] = nums[i] + dp[dq[0]]
		for len(dq) > 0 && dp[dq[len(dq)-1]] <= dp[i] {
			dq = dq[:len(dq)-1]
		}
		dq = append(dq, i)
	}
	return dp[n-1]
}

func main() {
	fmt.Println("uniquePaths(3, 4) =", uniquePaths(3, 4))
	fmt.Println("countWays(5, 3) =", countWays(5, 3))
	nums := []int{1, -1, -2, 4, -7, 3}
	fmt.Println("maxResult =", maxResult(nums, 2))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

- `uniquePaths` fills `dp` with 1 for row 0. For each later row `dp[j] += dp[j − 1]` adds the new left value to the old up value.
- `countWays` keeps `pre[i]` as the sum of `dp[0]` to `dp[i − 1]`. The line `pre[i] − pre[max(0, i − k)]` is the window sum in O(1).
- Right after `dp[i]` is known, `pre[i + 1] = pre[i] + dp[i]` extends the running total.
- In `maxResult` the first `while` drops indices older than `i − k` from the front.
- The front index then holds the best dp in the window. So `dp[i] = nums[i] + dp[front]`.
- The second `while` pops back indices whose dp is ≤ `dp[i]`. This keeps the dp values going down from front to back.
- Java uses `ArrayDeque` and C# uses `LinkedList`. Go uses a slice and cuts it at either end.

## 9. Time and Space Complexity

Each technique keeps the same number of states. It only makes each state cheaper to store or to compute.

| Approach | Time | Space | Why |
|---|---|---|---|
| Unique paths, full table | O(m × n) | O(m × n) | every cell is stored |
| Unique paths, rolling row | O(m × n) | O(n) | only one row is kept |
| Stairs, plain loop | O(n × k) | O(n) | k additions per stair |
| Stairs, prefix sums | O(n) | O(n) | one subtraction per stair |
| Jump game, plain scan | O(n × k) | O(n) | k old values scanned per index |
| Jump game, deque | O(n) | O(n) | each index pushed and popped once |
| LIS, binary search | O(n log n) | O(n) | one binary search per number |

The deque version has a `while` inside a `for`. That looks like O(n × k), but it is O(n). Each index enters the deque once and leaves it at most once. Across the whole run there are at most n pops.

The rolling row saves space but not time. Unique paths still visits all m × n cells.

## 10. Common Mistakes

These are the bugs beginners hit most often when they optimise a DP.

- **Optimising before the DP is correct.** A fast wrong answer is still wrong. Fix: write the plain table version first and test it. Then optimise it.
- **Wrong loop direction in a one row DP.** Unique paths needs the new left value, so j goes left to right. A one row 0/1 knapsack needs the old values, so capacity goes right to left. Fix: ask whether each value you read must be old or new.
- **Overwriting a value you still need.** In LCS a cell also reads the diagonal `dp[i − 1][j − 1]`. One row overwrites it before you read it. Fix: save it in a variable such as `diag` first.
- **Off by one in prefix sums.** `pre[i]` is the sum of the first i values. It does not include `dp[i]`. Fix: make `pre` one longer than `dp` and test the window sum on a tiny case.
- **Storing values instead of indices in the deque.** With values alone you cannot tell when an entry has left the window. Fix: store indices and read `dp[index]`.
- **Missing the modulo after a subtraction.** Counting problems often want the answer modulo 1,000,000,007. Then `pre[i] − pre[j]` can turn negative. Fix: use `(pre[i] − pre[j] + MOD) % MOD`.

## 11. When To Use It

Reach for these tricks after you have a correct DP. Look for these signals.

- The memory limit is tight, or the table has n × m cells with both sides near 10,000 or more.
- Each row of the table reads only the row above, or only the last few rows.
- The transition adds up a block of neighbouring old values. Use prefix sums.
- The transition takes the maximum or minimum of a sliding window of old values. Use a monotonic deque.
- The transition looks for a position in a sorted list. Use binary search.
- The plain DP is O(n²) or O(n³) but the limits need something faster. Check the named advanced techniques.

![Decision chart. Fix the plain DP first. Use a rolling array if memory is too big. Use prefix sums, a deque or binary search if a transition loops over a range. Otherwise try advanced tricks or a new state](images/dynamic-programming-dp-optimization-techniques/12-when-to-use-6d083fb8.png)

*Which optimisation to try first*

### Classic Problems

- Unique Paths, LeetCode 62 (rolling array, the example above)
- Number of Dice Rolls With Target Sum, LeetCode 1155 (prefix sums over a window)
- Jump Game VI, LeetCode 1696 (monotonic deque, the example above)
- Constrained Subsequence Sum, LeetCode 1425 (monotonic deque)
- Longest Increasing Subsequence, LeetCode 300 (binary search)

## 12. Key Takeaways

- DP optimisation keeps the same states and the same transition. It only cuts memory or time.
- First write a correct plain DP. Then look at what one transition reads and how it reads it.
- If a row reads only the row above, keep one rolling row. Unique paths drops from O(m × n) to O(n) space.
- If a transition sums a block of old values, prefix sums give that sum in O(1).
- If it takes a window maximum or minimum, a monotonic deque gives it in amortised O(1).
- If it searches a sorted list, binary search does it in O(log n).
- Divide and conquer, Knuth and the convex hull trick are for special hard cases. Know their names.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Constrained Subsequence Sum](https://leetcode.com/problems/constrained-subsequence-sum/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/constrained-subsequence-sum.md) |
| 2 | [Jump Game VI](https://leetcode.com/problems/jump-game-vi/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/jump-game-vi.md) |
