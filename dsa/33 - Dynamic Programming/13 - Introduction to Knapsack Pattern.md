# Introduction to Knapsack Pattern

*Dynamic Programming › Knapsack Pattern*

Source: https://algorithmxlr8.io/dsa-topic/dynamic-programming-knapsack-pattern

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dynamic-programming-knapsack-pattern-eb0154d292d4042d346e.mp4)

[![Video lesson](images/dynamic-programming-knapsack-pattern/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dynamic-programming-knapsack-pattern-eb0154d292d4042d346e.mp4)

## Introduction

The **knapsack pattern** is a family of dynamic programming problems where you pick some items under a limit. Each item uses up part of the limit and gives some value. You want the best total without going over the limit.

Think of packing a bag for a flight with a 15 kg limit. You cannot take everything. So for each thing you ask one question: is it worth the space it takes?

Many interview problems are knapsack in disguise. Subset Sum, Partition Equal Subset Sum, Target Sum and Coin Change all fill the same kind of table. Once you see the pattern, they all feel like one problem.

By the end of this doc you will be able to spot a knapsack problem and solve it with a DP table in O(n × W) time.

![Three items with weights 1, 3 and 4 and values 15, 20 and 30. Items 1 and 2 are taken for a total weight of 4 and a value of 35](images/dynamic-programming-knapsack-pattern/01-overview-22f783ed.png)

*Items 1 and 2 fit together in a bag of capacity 4 and give the best value 35.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. A bag can carry a total weight of **W = 4**. There are three items.

| Item | Weight (wt) | Value (val) |
|---|---|---|
| 1 | 1 | 15 |
| 2 | 3 | 20 |
| 3 | 4 | 30 |

The **capacity** is the most weight the bag can hold. Each item can be taken **at most once**. Find the **maximum total value** whose total weight is at most 4.

### Greedy Does Not Work

The first idea is to grab the most valuable item first. Item 3 is worth 30 and weighs 4. Now the bag is full and the value is 30.

But items 1 and 2 weigh 1 + 3 = 4. They fit together and give 15 + 20 = **35**. That beats 30, so the greedy choice was wrong.

![Greedy takes item 3 for weight 4 and value 30. Taking items 1 and 2 instead gives weight 4 and value 35](images/dynamic-programming-knapsack-pattern/02-greedy-fails-80cfbda5.png)

*Greedy stops at 30 but items 1 and 2 together give 35.*

Picking by value per unit of weight fails too. Take a bag of capacity 4 with item A (weight 3, value 30) and items B and C (weight 2, value 18 each). A has the best ratio of 10 per unit, so greedy takes A and gets 30. But B and C fit together and give 36.

### The Naive Way

The safe way is to try every **subset**. A subset is any group of the items, including the empty group. With 3 items there are 2 × 2 × 2 = 8 subsets.

| Subset | Total weight | Total value | Fits in 4? |
|---|---|---|---|
| none | 0 | 0 | yes |
| 1 | 1 | 15 | yes |
| 2 | 3 | 20 | yes |
| 3 | 4 | 30 | yes |
| 1 + 2 | 4 | **35** | yes |
| 1 + 3 | 5 | 45 | no |
| 2 + 3 | 7 | 50 | no |
| 1 + 2 + 3 | 8 | 65 | no |

The best subset that fits is items 1 and 2 with value **35**.

### Why the Naive Way Is Slow

With n items there are 2ⁿ subsets. For n = 40 that is more than a trillion groups to check. The time is O(2ⁿ), which is far too slow.

## 2. The Core Idea

Look at one item at a time. For that item you have only two choices. You **skip** it or you **take** it. That is why this is called **0/1 knapsack**. The 0 means skip and the 1 means take.

If you skip the item, the capacity stays the same. If you take it, you gain its value and the capacity left drops by its weight. You can take it only when its weight fits in the capacity left.

![Item i with capacity w left has two choices. Skip gives dpi−1w. Take gives val plus dpi−1w − wt. dpiw is the bigger one](images/dynamic-programming-knapsack-pattern/03-take-or-skip-4e677213.png)

*Every item is a choice between skip and take. We keep the bigger result.*

Now the key insight. After some choices only two things matter: how many items we have decided on and how much capacity is left. Many different paths of choices end at the same pair. So we solve each pair once and store its answer.

Solving each smaller problem once and storing its answer for reuse is called **dynamic programming** (DP). The stored answers live in a **DP table**.

Let **`dp[i][w]`** be the best value using only the first `i` items with a capacity of at most `w`. Item i has weight `wt[i − 1]` and value `val[i − 1]`, because arrays start at index 0.

> 💡 **dp[i][w] = max(dp[i − 1][w], val[i − 1] + dp[i − 1][w − wt[i − 1]])**. The take part is allowed only when `wt[i − 1] ≤ w`.

Why is this always correct? The best packing of the first i items either uses item i or it does not. If it does not, it is the best packing of the first i − 1 items with capacity w. If it does, the rest of the bag is the best packing of the first i − 1 items with capacity w − wt[i − 1]. The max of the two covers both cases.

There are only (n + 1) × (W + 1) pairs and each one needs O(1) work. So the whole job is O(n × W) instead of O(2ⁿ).

## 3. The Two Flavours

Knapsack comes in two flavours. They differ in one thing: how many times one item can be used.

![Knapsack has two flavours. In 0/1 knapsack each item is used once. In unbounded knapsack each item can be used many times](images/dynamic-programming-knapsack-pattern/04-two-flavours-4f3ea6cf.png)

*0/1 problems use each item once. Unbounded problems can reuse an item.*

### 0/1 Knapsack

Each item exists once. You take it or leave it. Subset Sum, Partition Equal Subset Sum and Target Sum are all 0/1 knapsack.

### Unbounded Knapsack

Each item can be used as many times as you like. Coin Change and Rod Cutting are unbounded. You can use the same coin again or cut the same length again.

| Flavour | Item use | Take reads | One row loop over w |
|---|---|---|---|
| 0/1 | once | row above: `dp[i − 1][w − wt]` | high to low |
| Unbounded | any number of times | same row: `dp[i][w − wt]` | low to high |

In the 2D table the take step of unbounded knapsack reads the current row. After taking the item once you may still take it again. In the one row version from section 7 this whole difference becomes the direction of a single loop.

## 4. Building the DP Table

Before filling anything we fix three things. These are the table size, the base case and the fill order.

### The Table

The table has n + 1 rows and W + 1 columns. Row i means only the first i items are allowed. Column w means the capacity is w.

For our example that is 4 rows (i = 0 to 3) and 5 columns (w = 0 to 4). The extra row and column are for zero items and zero capacity.

### The Base Case

A **base case** is a cell whose answer we know without any choice. With zero items you can carry nothing, so `dp[0][w] = 0` for every w. With zero capacity nothing fits, so `dp[i][0] = 0` for every i.

![Row 0 of the table has the value 0 in every column from w = 0 to w = 4](images/dynamic-programming-knapsack-pattern/05-base-case-add139c8.png)

*Row 0 is all zeros because no items are allowed yet.*

Filling the whole table with 0 at the start sets both base cases at once.

### The Fill Order

Each cell reads only from the row above it. So we fill row 1, then row 2 and so on. The answer sits in the bottom right cell `dp[n][W]`.

> **Note:** `dp[i][w]` means capacity **at most** w, not exactly w. That holds because every cell starts at 0. A load that fits in a small bag also fits in a bigger one.

## 5. Step by Step Example

Let us fill the table for `wt = [1, 3, 4]`, `val = [15, 20, 30]` and `W = 4`. Row 0 is all zeros from the base case.

### Row 1 With Item 1

Item 1 has weight 1 and value 15. At w = 0 it does not fit, so the cell copies 0 from above.

From w = 1 to 4 it fits. Take gives 15 + `dp[0][w − 1]` = 15 + 0 = 15. Skip gives 0. So every cell from w = 1 onwards is 15.

![Row 1 has 0 at w = 0 and 15 at w = 1, 2, 3 and 4 because item 1 fits from capacity 1](images/dynamic-programming-knapsack-pattern/06-row-1-bebfbc62.png)

*Row 1: item 1 fits from capacity 1, so those cells become 15.*

### Row 2 With Item 2

Item 2 has weight 3 and value 20. At w = 0, 1 and 2 it does not fit. Those cells copy row 1 and become 0, 15 and 15.

At w = 3 skip gives `dp[1][3]` = 15. Take gives 20 + `dp[1][0]` = 20 + 0 = 20. So `dp[2][3]` = 20.

At w = 4 skip gives `dp[1][4]` = 15. Take gives 20 + `dp[1][1]` = 20 + 15 = 35. So `dp[2][4]` = 35. This cell holds items 1 and 2 together.

![Row 2 copies 0, 15 and 15 for w = 0 to 2. Taking item 2 gives 20 at w = 3 and 35 at w = 4](images/dynamic-programming-knapsack-pattern/07-row-2-a9826f66.png)

*Row 2: item 2 fits from capacity 3. At w = 4 taking it still leaves room for item 1.*

![dp24 = 35 comes from dp14 = 15 for skip and from dp11 = 15 plus 20 for take](images/dynamic-programming-knapsack-pattern/08-cell-2-4-92ffe849.png)

*dp[2][4] reads the cell above it for skip and dp[1][1] for take.*

### Row 3 With Item 3

Item 3 has weight 4 and value 30. At w = 0 to 3 it does not fit. So the row copies 0, 15, 15 and 20.

At w = 4 skip gives `dp[2][4]` = 35. Take gives 30 + `dp[2][0]` = 30 + 0 = 30. 35 is bigger, so `dp[3][4]` = 35 and item 3 is skipped.

![Row 3 copies 0, 15, 15 and 20 for w = 0 to 3. At w = 4 skip keeps 35 because taking item 3 gives only 30](images/dynamic-programming-knapsack-pattern/09-row-3-3ef5cf79.png)

*Row 3: item 3 fits only at w = 4, and skipping it keeps 35.*

| Row (items allowed) | w=0 | w=1 | w=2 | w=3 | w=4 |
|---|---|---|---|---|---|
| 0 (none) | 0 | 0 | 0 | 0 | 0 |
| 1 (item 1) | 0 | 15 | 15 | 15 | 15 |
| 2 (items 1 and 2) | 0 | 15 | 15 | 20 | 35 |
| 3 (all items) | 0 | 15 | 15 | 20 | **35** |

The answer is **dp[3][4] = 35**. It matches the best subset we found by hand in section 1.

### Find the Chosen Items

To list the items, start at `dp[3][4]` and walk up. If a cell equals the cell above it, that item was skipped. If not, the item was taken and we move left by its weight.

`dp[3][4]` = 35 equals `dp[2][4]` = 35, so item 3 was skipped. `dp[2][4]` = 35 is not `dp[1][4]` = 15, so item 2 was taken. Move to w = 4 − 3 = 1.

`dp[1][1]` = 15 is not `dp[0][1]` = 0, so item 1 was taken. The chosen items are 1 and 2.

## 6. Code Implementation

`knapsack` takes the capacity `W`, the weights `wt` and the values `val`. It fills the full 2D table and returns the best value. The `main` function runs the example from the dry run and prints 35.

C# uses the name `Knapsack` and a 2D array `int[,]`. The other languages use an array of rows.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int knapsack(int W, const vector<int>& wt, const vector<int>& val) {
    int n = wt.size();
    vector<vector<int>> dp(n + 1, vector<int>(W + 1, 0));
    for (int i = 1; i <= n; i++) {
        for (int w = 0; w <= W; w++) {
            dp[i][w] = dp[i - 1][w];
            if (wt[i - 1] <= w) {
                dp[i][w] = max(dp[i][w], dp[i - 1][w - wt[i - 1]] + val[i - 1]);
            }
        }
    }
    return dp[n][W];
}

int main() {
    vector<int> wt = {1, 3, 4};
    vector<int> val = {15, 20, 30};
    cout << knapsack(4, wt, val) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static int knapsack(int W, int[] wt, int[] val) {
        int n = wt.length;
        int[][] dp = new int[n + 1][W + 1];
        for (int i = 1; i <= n; i++) {
            for (int w = 0; w <= W; w++) {
                dp[i][w] = dp[i - 1][w];
                if (wt[i - 1] <= w) {
                    dp[i][w] = Math.max(dp[i][w], dp[i - 1][w - wt[i - 1]] + val[i - 1]);
                }
            }
        }
        return dp[n][W];
    }

    public static void main(String[] args) {
        int[] wt = {1, 3, 4};
        int[] val = {15, 20, 30};
        System.out.println(knapsack(4, wt, val));
    }
}

```

**python**

```python
def knapsack(W, wt, val):
    n = len(wt)
    dp = [[0] * (W + 1) for _ in range(n + 1)]
    for i in range(1, n + 1):
        for w in range(W + 1):
            dp[i][w] = dp[i - 1][w]
            if wt[i - 1] <= w:
                dp[i][w] = max(dp[i][w], dp[i - 1][w - wt[i - 1]] + val[i - 1])
    return dp[n][W]


if __name__ == "__main__":
    print(knapsack(4, [1, 3, 4], [15, 20, 30]))

```

**csharp**

```csharp
using System;

class Program
{
    static int Knapsack(int W, int[] wt, int[] val)
    {
        int n = wt.Length;
        int[,] dp = new int[n + 1, W + 1];
        for (int i = 1; i <= n; i++)
        {
            for (int w = 0; w <= W; w++)
            {
                dp[i, w] = dp[i - 1, w];
                if (wt[i - 1] <= w)
                {
                    dp[i, w] = Math.Max(dp[i, w], dp[i - 1, w - wt[i - 1]] + val[i - 1]);
                }
            }
        }
        return dp[n, W];
    }

    static void Main()
    {
        int[] wt = { 1, 3, 4 };
        int[] val = { 15, 20, 30 };
        Console.WriteLine(Knapsack(4, wt, val));
    }
}

```

**go**

```go
package main

import "fmt"

func knapsack(W int, wt []int, val []int) int {
	n := len(wt)
	dp := make([][]int, n+1)
	for i := range dp {
		dp[i] = make([]int, W+1)
	}
	for i := 1; i <= n; i++ {
		for w := 0; w <= W; w++ {
			dp[i][w] = dp[i-1][w]
			if wt[i-1] <= w {
				dp[i][w] = max(dp[i][w], dp[i-1][w-wt[i-1]]+val[i-1])
			}
		}
	}
	return dp[n][W]
}

func main() {
	wt := []int{1, 3, 4}
	val := []int{15, 20, 30}
	fmt.Println(knapsack(4, wt, val))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

- The table has `n + 1` rows and `W + 1` columns, all 0. This sets row 0 and column 0 as the base case.
- The outer loop goes over the items from 1 to n. The inner loop goes over every capacity from 0 to W.
- `dp[i][w] = dp[i - 1][w]` is the skip choice. It copies the cell above.
- Item i lives at index `i - 1` in `wt` and `val`. The check `wt[i - 1] <= w` makes sure the item fits before we try to take it.
- The take choice adds `val[i - 1]` to the best value of the row above at capacity `w - wt[i - 1]`. We keep the bigger of skip and take.
- `knapsack(4, [1, 3, 4], [15, 20, 30])` prints 35. This matches the dry run.

## 7. Space Optimisation

Each row reads only the row just above it. So we do not need the whole table. One array `dp` of size W + 1 is enough, and we update it in place for each item.

Here `dp[w]` is the best value with capacity at most w using the items seen so far. Before an item is processed, the array still holds the old row.

### Loop the Capacity Backwards

For 0/1 knapsack the inner loop goes from `W` down to `wt[i]`. To update `dp[w]` we read `dp[w − wt[i]]`. That cell is to the left, so it is not updated yet. It still holds the old row without the current item.

Take item 2 after item 1 is done. The array is [0, 15, 15, 15, 15]. At w = 4 we read the old `dp[1]` = 15 and get max(15, 20 + 15) = 35. At w = 3 we read `dp[0]` = 0 and get max(15, 20 + 0) = 20.

![Processing item 2 from w = 4 down to w = 3 turns the array into 0, 15, 15, 20, 35. w = 0 to 2 are not touched](images/dynamic-programming-knapsack-pattern/10-backward-pass-c35ed635.png)

*Going from w = 4 down to 3, each update reads a cell that still holds the old value.*

The array becomes [0, 15, 15, 20, 35]. Item 2 was used only once. After item 3 the last cell stays 35, just like the 2D table.

### What Goes Wrong Going Forwards

Now loop forwards with item 1 on a fresh array [0, 0, 0, 0, 0]. At w = 1 we get 15. At w = 2 we read `dp[1]`, which is already the new 15. So we get 15 + 15 = 30. Going on gives 45 and 60.

![Looping forwards with item 1 gives 0, 15, 30, 45, 60 because each cell reads a cell already updated for item 1](images/dynamic-programming-knapsack-pattern/11-forward-bug-0a2e61e5.png)

*A forward loop reads cells already updated for this item, so item 1 is reused.*

The value 60 means item 1 was taken four times. That is wrong for 0/1 knapsack. It is exactly right for **unbounded** knapsack, where an item may be reused.

> 💡 **0/1 knapsack: loop w from W down to wt[i]. Unbounded knapsack: loop w from wt[i] up to W.** The direction decides whether an item can be reused.

### The Code

`knapsack1D` is the 0/1 version with one array. `unboundedKnapsack` is the same code with the loop turned forwards. With our items and W = 4 the first prints 35. The second prints 60 because item 1 can be taken four times.

Python uses the names `knapsack_1d` and `unbounded_knapsack`. C# uses `Knapsack1D` and `UnboundedKnapsack`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int knapsack1D(int W, const vector<int>& wt, const vector<int>& val) {
    vector<int> dp(W + 1, 0);
    for (int i = 0; i < (int)wt.size(); i++) {
        for (int w = W; w >= wt[i]; w--) {
            dp[w] = max(dp[w], dp[w - wt[i]] + val[i]);
        }
    }
    return dp[W];
}

int unboundedKnapsack(int W, const vector<int>& wt, const vector<int>& val) {
    vector<int> dp(W + 1, 0);
    for (int i = 0; i < (int)wt.size(); i++) {
        for (int w = wt[i]; w <= W; w++) {
            dp[w] = max(dp[w], dp[w - wt[i]] + val[i]);
        }
    }
    return dp[W];
}

int main() {
    vector<int> wt = {1, 3, 4};
    vector<int> val = {15, 20, 30};
    cout << knapsack1D(4, wt, val) << endl;
    cout << unboundedKnapsack(4, wt, val) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static int knapsack1D(int W, int[] wt, int[] val) {
        int[] dp = new int[W + 1];
        for (int i = 0; i < wt.length; i++) {
            for (int w = W; w >= wt[i]; w--) {
                dp[w] = Math.max(dp[w], dp[w - wt[i]] + val[i]);
            }
        }
        return dp[W];
    }

    static int unboundedKnapsack(int W, int[] wt, int[] val) {
        int[] dp = new int[W + 1];
        for (int i = 0; i < wt.length; i++) {
            for (int w = wt[i]; w <= W; w++) {
                dp[w] = Math.max(dp[w], dp[w - wt[i]] + val[i]);
            }
        }
        return dp[W];
    }

    public static void main(String[] args) {
        int[] wt = {1, 3, 4};
        int[] val = {15, 20, 30};
        System.out.println(knapsack1D(4, wt, val));
        System.out.println(unboundedKnapsack(4, wt, val));
    }
}

```

**python**

```python
def knapsack_1d(W, wt, val):
    dp = [0] * (W + 1)
    for i in range(len(wt)):
        for w in range(W, wt[i] - 1, -1):
            dp[w] = max(dp[w], dp[w - wt[i]] + val[i])
    return dp[W]


def unbounded_knapsack(W, wt, val):
    dp = [0] * (W + 1)
    for i in range(len(wt)):
        for w in range(wt[i], W + 1):
            dp[w] = max(dp[w], dp[w - wt[i]] + val[i])
    return dp[W]


if __name__ == "__main__":
    print(knapsack_1d(4, [1, 3, 4], [15, 20, 30]))
    print(unbounded_knapsack(4, [1, 3, 4], [15, 20, 30]))

```

**csharp**

```csharp
using System;

class Program
{
    static int Knapsack1D(int W, int[] wt, int[] val)
    {
        int[] dp = new int[W + 1];
        for (int i = 0; i < wt.Length; i++)
        {
            for (int w = W; w >= wt[i]; w--)
            {
                dp[w] = Math.Max(dp[w], dp[w - wt[i]] + val[i]);
            }
        }
        return dp[W];
    }

    static int UnboundedKnapsack(int W, int[] wt, int[] val)
    {
        int[] dp = new int[W + 1];
        for (int i = 0; i < wt.Length; i++)
        {
            for (int w = wt[i]; w <= W; w++)
            {
                dp[w] = Math.Max(dp[w], dp[w - wt[i]] + val[i]);
            }
        }
        return dp[W];
    }

    static void Main()
    {
        int[] wt = { 1, 3, 4 };
        int[] val = { 15, 20, 30 };
        Console.WriteLine(Knapsack1D(4, wt, val));
        Console.WriteLine(UnboundedKnapsack(4, wt, val));
    }
}

```

**go**

```go
package main

import "fmt"

func knapsack1D(W int, wt []int, val []int) int {
	dp := make([]int, W+1)
	for i := 0; i < len(wt); i++ {
		for w := W; w >= wt[i]; w-- {
			dp[w] = max(dp[w], dp[w-wt[i]]+val[i])
		}
	}
	return dp[W]
}

func unboundedKnapsack(W int, wt []int, val []int) int {
	dp := make([]int, W+1)
	for i := 0; i < len(wt); i++ {
		for w := wt[i]; w <= W; w++ {
			dp[w] = max(dp[w], dp[w-wt[i]]+val[i])
		}
	}
	return dp[W]
}

func main() {
	wt := []int{1, 3, 4}
	val := []int{15, 20, 30}
	fmt.Println(knapsack1D(4, wt, val))
	fmt.Println(unboundedKnapsack(4, wt, val))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

- `dp` starts as W + 1 zeros. This is row 0 of the 2D table.
- In `knapsack1D` the inner loop stops at `wt[i]`. Smaller capacities cannot hold the item, so they keep their old value. That is the same as copying from the row above.
- `dp[w - wt[i]]` still holds the old row because we move from right to left.
- In `unboundedKnapsack` the loop starts at `wt[i]` and goes up. `dp[w - wt[i]]` may already include item i, so the item can be used again.
- Space drops from O(n × W) to O(W). The time stays O(n × W).

> **Note:** The one row version gives only the best value. To list the chosen items you need the full 2D table and the walk back from section 5.

## 8. Common Variations

Most knapsack problems never mention a bag. The real skill is to see what plays the role of the capacity and the item cost.

| Problem | Flavour | Capacity | Item cost | Goal |
|---|---|---|---|---|
| Subset Sum | 0/1 | target sum | the number | can the sum be reached |
| Partition Equal Subset Sum | 0/1 | total / 2 | the number | can half the total be reached |
| Target Sum | 0/1 | (total + target) / 2 | the number | count the ways |
| Coin Change | unbounded | amount | coin value | fewest coins |
| Coin Change II | unbounded | amount | coin value | count the ways |
| Rod Cutting | unbounded | rod length | piece length | most money |

The loops stay the same. Only the meaning of a cell and the way two choices combine change.

- For a yes or no question `dp[w]` is true or false. Skip and take are combined with OR.
- For counting ways the skip count and the take count are added.
- For the fewest coins every `dp[w]` starts as infinity except `dp[0] = 0`. Skip and take are combined with min.

### Partition Equal Subset Sum

This asks if the array can be split into two groups with equal sums. Each group must then sum to total / 2. If the total is odd the answer is false straight away.

### Target Sum

Here every number gets a plus or a minus sign. Call the plus group P and the minus group N. Then P − N = target and P + N = total.

Adding the two equations gives P = (total + target) / 2. So we count subsets with that sum. If total + target is odd or negative there is no way.

## 9. Time and Space Complexity

Here n is the number of items and W is the capacity.

| Approach | Time | Space | Why |
|---|---|---|---|
| Try every subset | O(2ⁿ) | O(n) | 2 choices per item, recursion depth n |
| 2D DP table | O(n × W) | O(n × W) | (n + 1) × (W + 1) cells, O(1) each |
| 1D DP (0/1) | O(n × W) | O(W) | one row reused for every item |
| 1D DP (unbounded) | O(n × W) | O(W) | same loops in the forward direction |

Each cell needs one compare and at most one add. So the time equals the number of cells. The one row version visits the same cells but keeps only one row in memory.

O(n × W) grows with the value of W and not with the number of inputs. This is called **pseudo polynomial** time. With W = 10⁹ the table is far too big, so knapsack DP needs a capacity small enough for a table.

## 10. Common Mistakes

These are the bugs beginners hit most often with knapsack.

- **Using greedy.** Taking the most valuable item first gives 30 in our example instead of 35. Fix: try both choices for every item with DP.
- **Looping forwards in 0/1 knapsack.** The one row version then reuses items and returns 60 instead of 35. Fix: loop w from W down to `wt[i]`.
- **Looping backwards in unbounded knapsack.** Each item is then used at most once and the answer is too small. Fix: loop w from `wt[i]` up to W.
- **Off by one with item indexes.** Row i is item i, but its weight is `wt[i − 1]`. Fix: keep the table rows 1 based and the arrays 0 based. Then check row 1 by hand.
- **Making the table too small.** With only W columns there is no cell for capacity W itself. Fix: use W + 1 columns and n + 1 rows.
- **Wrong start values for min problems.** In Coin Change a dp filled with 0 makes every amount look free. Fix: start with infinity and set `dp[0] = 0`.

## 11. When To Use It

Look for these signals in the problem statement.

- There is a set of items and each one is **picked or not picked**.
- There is a **limit or a target** such as a capacity, a budget or a sum to reach.
- The question asks for a **maximum** or a **minimum**. It may also ask for a **count of ways** or whether a target is **possible**.
- The limit is small enough to use as a table size, usually up to a few tens of thousands.
- A greedy pick fails on a small example. That hints that you must try both choices.

![Decision: if the problem picks items under a limit or a target, use 0/1 knapsack when each item is used once and unbounded knapsack when it can be reused](images/dynamic-programming-knapsack-pattern/12-when-to-use-d2742d32.png)

*Check for a limit first. Then check whether an item can be reused.*

### Classic Problems

- 0/1 Knapsack (the example above)
- Partition Equal Subset Sum, LeetCode 416 (0/1)
- Target Sum, LeetCode 494 (0/1, counting ways)
- Coin Change, LeetCode 322 (unbounded, fewest coins)
- Coin Change II, LeetCode 518 (unbounded, counting ways)

## 12. Key Takeaways

- Knapsack means picking items under a limit to get the best total. Each item uses up part of the limit.
- Every item has two choices, skip or take. Greedy picks can fail, so DP tries both.
- `dp[i][w]` is the best value from the first i items with capacity at most w. It is max(`dp[i − 1][w]`, `val[i − 1] + dp[i − 1][w − wt[i − 1]]`).
- Row 0 and column 0 are zeros and the answer is `dp[n][W]`. For our example it is 35.
- One row is enough. Loop w backwards for 0/1 knapsack and forwards for unbounded knapsack.
- Time is O(n × W). Space is O(n × W) for the table or O(W) with one row.
- Subset Sum, Partition and Target Sum are 0/1 knapsack. Coin Change and Rod Cutting are unbounded. Each one only changes the capacity and the goal.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Partition Equal Subset Sum](https://leetcode.com/problems/partition-equal-subset-sum/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/partition-equal-subset-sum.md) |
| 2 | [Target Sum](https://leetcode.com/problems/target-sum/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/target-sum.md) |
| 3 | [Coin Change](https://leetcode.com/problems/coin-change/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/coin-change.md) |
| 4 | [Ones and Zeroes](https://leetcode.com/problems/ones-and-zeroes/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/ones-and-zeroes.md) |
