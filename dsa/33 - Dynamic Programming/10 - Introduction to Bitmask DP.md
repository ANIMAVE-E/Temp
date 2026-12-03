# Introduction to Bitmask DP

*Dynamic Programming › Bitmask DP*

Source: https://algorithmxlr8.io/dsa-topic/dp-bitmask

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dp-bitmask-8a0b3da9fb6ec2d748f8.mp4)

[![Video lesson](images/dp-bitmask/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dp-bitmask-8a0b3da9fb6ec2d748f8.mp4)

## Introduction

**Bitmask DP** is dynamic programming where the state is a **set of items** stored inside one integer. Each bit of that integer says whether one item is in the set or not.

Think of a row of light switches on a wall. Each switch is either on or off. Write the row down as 1s and 0s and you get one number. That number tells anyone exactly which lights are on.

Many hard interview problems ask for the best order or matching of a few items. Visiting every city once and giving each worker one task are two examples. Trying every order takes O(n!) time. Bitmask DP brings the assignment problem down to O(2ⁿ × n), which is fast enough for n up to about 20.

By the end of this doc you will be able to store a set in one integer and use it as a DP state to solve a real problem.

![The set {1, 2} becomes the bits 110. Read as a number that is 6, and 6 is used as the index dp6](images/dp-bitmask/01-overview-bbac63f7.png)

*A set of items becomes one number and that number becomes a DP index.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. There are 3 workers and 3 tasks. `cost[w][t]` is what it costs when worker w does task t.

| Worker | Task 0 | Task 1 | Task 2 |
|---|---|---|---|
| 0 | 9 | 2 | 7 |
| 1 | 6 | 4 | 3 |
| 2 | 5 | 8 | 1 |

Every worker must get exactly one task and every task must go to exactly one worker. Find the **minimum total cost**. This is called the **assignment problem**.

### The Naive Way

The first idea is to try every way to hand out the tasks. Worker 0 picks any of 3 tasks. Worker 1 picks one of the 2 that are left and worker 2 takes the last one. That gives 3 × 2 × 1 = 6 ways.

| Worker 0 | Worker 1 | Worker 2 | Total cost |
|---|---|---|---|
| task 0 | task 1 | task 2 | 9 + 4 + 1 = 14 |
| task 0 | task 2 | task 1 | 9 + 3 + 8 = 20 |
| task 1 | task 0 | task 2 | 2 + 6 + 1 = **9** |
| task 1 | task 2 | task 0 | 2 + 3 + 5 = 10 |
| task 2 | task 0 | task 1 | 7 + 6 + 8 = 21 |
| task 2 | task 1 | task 0 | 7 + 4 + 5 = 16 |

The smallest total is **9**. Worker 0 does task 1, worker 1 does task 0 and worker 2 does task 2.

### Why the Naive Way Is Slow

With n workers there are n! orders, written **O(n!)**. This count explodes as n grows.

![3 workers give 6 orders. 10 workers give 3,628,800 orders and 20 workers give about 2.4 × 10¹⁸ orders](images/dp-bitmask/02-naive-a54d385a.png)

*n! grows so fast that trying every order fails long before n = 20.*

20! is about 2.4 × 10¹⁸. A computer doing a billion steps per second would need about 77 years to try them all.

Normal DP does not fix this straight away. The state must remember which tasks are already taken. A boolean array like `[true, false, true, true, false]` cannot be an index into a DP table. We need a way to turn that whole array into one small number.

## 2. The Core Idea

Look at the moment when workers 0 and 1 have their tasks and only worker 2 is left. Suppose tasks 0 and 1 are taken. There are two ways that can happen.

Worker 0 takes task 0 and worker 1 takes task 1. That costs 9 + 4 = 13. Or worker 0 takes task 1 and worker 1 takes task 0. That costs 2 + 6 = 8.

In both cases worker 2 faces the same situation. Only task 2 is free. Worker 2 does not care how we got here. It only cares **which tasks are already taken**.

![Two orders that use tasks 0 and 1 cost 13 and 8. Both lead to the same state mask 3, and it keeps only the best cost 8](images/dp-bitmask/03-core-idea-c39c2969.png)

*Different orders with the same set of used tasks merge into one state.*

So we keep only the cheaper cost of 8 and forget the 13. The future can never prefer the 13, because everything after this point is the same for both.

This is the main trick. The state is the **set of used tasks** and not the order. With n tasks there are only 2ⁿ sets. For n = 20 that is 1,048,576 states instead of 2.4 × 10¹⁸ orders.

To use a set as a DP index we store it in an integer called a **bitmask**. Bit t is 1 when task t is taken. Tasks 0 and 1 taken gives the bits `011`, which is the number 3. So `dp[3] = 8`.

> 💡 **When only the set of used items matters and not their order, store the set as a bitmask and use it as the DP state.** Different orders with the same set merge into one state.

How do we know which worker comes next? Workers take tasks in the order 0, 1, 2. If the mask has k bits set then k workers are done. So the next worker is worker k and the mask alone carries everything we need.

## 3. What Is a Bitmask

A **bitmask** is just an integer. Instead of reading it as a number we read each **bit** as a switch. A 1 means the item is in the set and a 0 means it is not.

Bits are counted from the right, starting at 0. Bit i is worth 2ⁱ. So bit 0 is worth 1, bit 1 is worth 2 and bit 2 is worth 4.

### Reading a Mask

Take the number 6. In binary it is `110`.

- bit 0 = 0, so item 0 is not in the set.
- bit 1 = 1, so item 1 is in the set.
- bit 2 = 1, so item 2 is in the set.

![The mask 110 has bits 2 and 1 set and bit 0 clear. It holds items 1 and 2 and equals 6](images/dp-bitmask/04-mask-six-425b7728.png)

*Mask 6 is 110 in binary and stands for the set {item 1, item 2}.*

So the integer 6 stands for the set **{item 1, item 2}**. One number tells us exactly which items are chosen.

### Turning a Visited Array Into a Mask

Now take the visited array `[true, false, true, true, false]` for items 0 to 4. Write 1 for true and 0 for false. Item 0 goes to the rightmost bit.

Reading from item 4 down to item 0 gives `01101`. Do not write it as `10110`. That would put item 0 on the wrong side.

![Items 4 to 0 hold the bits 0, 1, 1, 0, 1. Items 3, 2 and 0 are visited and the mask is 13](images/dp-bitmask/05-visited-13-434a63cd.png)

*The visited array becomes 01101 in binary, which is 13.*

`01101` is 8 + 4 + 1 = **13**. Now `dp[13]` can mean the best answer when items 0, 2 and 3 are visited. The whole array became one index.

### How Many Masks Exist

With n items each bit is 0 or 1 on its own. So there are 2ⁿ masks, from 0 to 2ⁿ − 1. Mask 0 is the **empty set**. Mask 2ⁿ − 1 has every bit set and is called the **full mask**.

For n = 3 the masks are 0 to 7. The full mask is 7, which is `111`.

> **Note:** Use bitmasks only when n is small. A table of 2ⁿ entries fits in memory up to about n = 20 to 25. For n = 20 it already has about one million entries.

## 4. Essential Bitmask Operations

Every bitmask DP uses the same few operations and each one costs O(1). Here `1 << i` means the number 1 shifted left by i places. It is a number with only bit i set.

For example `1 << 2` is `100` in binary, which is 4.

### Check if Bit i Is Set

Use `mask & (1 << i)`. The AND keeps only bit i of the mask. If the result is not 0 then item i is in the set.

![6 is 110. AND with 100 gives 100. That is not 0, so item 2 is in the set](images/dp-bitmask/06-check-bit-feca8e88.png)

*6 AND 4 is 4, so item 2 is in mask 6.*

Example: `6 & (1 << 2) = 110 & 100 = 100`. That is 4 and not 0, so item 2 is in the set.

### Set Bit i

Use `mask | (1 << i)` to add item i. The OR turns bit i on and leaves every other bit as it was.

![4 is 100. OR with 010 gives 110. That is 6 and item 1 is now in the set](images/dp-bitmask/07-set-bit-f24ced4b.png)

*Adding item 1 to mask 4 gives mask 6.*

Example: `100 | 010 = 110`. So mask 4 becomes 6.

### Unset Bit i

Use `mask & ~(1 << i)` to remove item i. The `~` flips every bit. So `~(1 << i)` has every bit set except bit i and the AND clears only bit i.

![7 is 111. AND with 011 gives 011. That is 3 and item 2 is removed](images/dp-bitmask/08-unset-bit-e8267a16.png)

*Removing item 2 from mask 7 gives mask 3.*

Example: `111 & 011 = 011`. So mask 7 becomes 3. Go writes the same thing as `mask &^ (1 << i)`.

### Full Mask and Counting Bits

`(1 << n) - 1` is the full mask. For n = 3 it is 8 − 1 = 7, which is `111`. When `mask == (1 << n) - 1` every item is used.

Counting the 1 bits of a mask is called **popcount**. Mask 6 is `110`, so its popcount is 2.

| Operation | Code | Example | Result |
|---|---|---|---|
| Check bit i | `mask & (1 << i)` | 6 and bit 2 | 4, not 0, so it is set |
| Set bit i | `mask \| (1 << i)` | 4 and bit 1 | 6 |
| Unset bit i | `mask & ~(1 << i)` | 7 and bit 2 | 3 |
| Full mask | `(1 << n) - 1` | n = 3 | 7 |
| Popcount | see the next table | 6 | 2 |

| Language | Popcount of mask |
|---|---|
| C++ | `__builtin_popcount(mask)` |
| Java | `Integer.bitCount(mask)` |
| Python | `bin(mask).count("1")` |
| C# | a small `CountBits(mask)` loop |
| Go | `bits.OnesCount(uint(mask))` |

## 5. Building a Bitmask DP

Every bitmask DP comes from the same few decisions. We make them for the assignment problem as we go.

### Pick the Set to Track

Ask what the future depends on. Here it is the set of tasks already taken. So bit t of `mask` is 1 when task t is taken.

### Define the State

`dp[mask]` is the minimum cost to give the tasks in `mask` to workers 0 to k − 1. Here k is the popcount of `mask`.

For example `dp[3]` is the cheapest way for workers 0 and 1 to take tasks 0 and 1. We already found that it is 8.

### Write the Base Case

`dp[0] = 0`. With no task taken and no worker busy the cost is 0. Every other entry starts at infinity, which means not computed yet.

### Write the Transition

Look at a mask with k bits set. The last worker to get a task is worker k − 1. That worker took one of the tasks in the mask. We do not know which one, so we try each task t in the mask.

If worker k − 1 took task t then the earlier workers covered the other tasks. That is the same mask with bit t removed.

> 💡 **dp[mask] = min over every task t in mask of dp[mask without t] + cost[k − 1][t]**, where k is the popcount of mask.

### Pick the Order and the Answer

Removing a bit always makes the number smaller. So we fill masks in increasing order from 1 up to 2ⁿ − 1. Every mask we read is then already final.

The answer is `dp[(1 << n) - 1]`. That is the full mask where every task has a worker.

### When the Mask Is Not Enough

Sometimes the set alone does not decide the future. In the **Travelling Salesman Problem** you visit every city once and return to the start at the lowest cost. The next step depends on the visited set and also on the city you stand in now.

So the state gets a second index: `dp[mask][last]`. It is the cheapest way to visit the cities in `mask` and end at city `last`. There are 2ⁿ × n states and each tries n next cities, so it costs O(2ⁿ × n²) time.

## 6. Step by Step Example

Let us fill the table for the cost matrix from section 1. The rows are `cost[0] = [9, 2, 7]`, `cost[1] = [6, 4, 3]` and `cost[2] = [5, 8, 1]`.

Masks are written in binary with task 2 on the left and task 0 on the right. So `dp[011]` is the same as `dp[3]`. We start with `dp[000] = 0`.

### Masks With One Task

Masks 001, 010 and 100 have one bit set. So worker 0 is the one who took that task. The mask before it is 000 with cost 0.

![From dp000 = 0 worker 0 takes task 0, 1 or 2. That gives dp001 = 9 and dp010 = 2 and dp100 = 7](images/dp-bitmask/09-one-task-50ce9531.png)

*With one task taken the cost is just worker 0's cost for that task.*

So `dp[001] = 9`, `dp[010] = 2` and `dp[100] = 7`.

### Masks With Two Tasks

Now worker 1 is the last to get a task. For each mask we try both of its tasks as the one worker 1 took.

- `dp[011]`: worker 1 takes task 0 gives `dp[010]` + 6 = 2 + 6 = 8. Worker 1 takes task 1 gives `dp[001]` + 4 = 9 + 4 = 13. The minimum is **8**.
- `dp[101]`: worker 1 takes task 0 gives `dp[100]` + 6 = 7 + 6 = 13. Worker 1 takes task 2 gives `dp[001]` + 3 = 9 + 3 = 12. The minimum is **12**.
- `dp[110]`: worker 1 takes task 1 gives `dp[100]` + 4 = 7 + 4 = 11. Worker 1 takes task 2 gives `dp[010]` + 3 = 2 + 3 = 5. The minimum is **5**.

Mask 011 is the merge from the core idea. The two orders cost 13 and 8 and only 8 is kept.

### The Full Mask

Mask 111 has 3 bits set, so worker 2 is last. We try each of the 3 tasks as the one worker 2 took.

![dp111 tries 5 + 5 = 10 from dp110 and 12 + 8 = 20 from dp101 and 8 + 1 = 9 from dp011. The minimum is 9](images/dp-bitmask/10-full-mask-02f417cd.png)

*The full mask takes the smallest of 10, 20 and 9, which is 9.*

| Mask | Tasks taken | Last worker | Options | dp |
|---|---|---|---|---|
| 000 (0) | none | none | base case | 0 |
| 001 (1) | 0 | 0 | 0 + 9 = 9 | 9 |
| 010 (2) | 1 | 0 | 0 + 2 = 2 | 2 |
| 011 (3) | 0, 1 | 1 | 2 + 6 = 8   9 + 4 = 13 | 8 |
| 100 (4) | 2 | 0 | 0 + 7 = 7 | 7 |
| 101 (5) | 0, 2 | 1 | 7 + 6 = 13   9 + 3 = 12 | 12 |
| 110 (6) | 1, 2 | 1 | 7 + 4 = 11   2 + 3 = 5 | 5 |
| 111 (7) | 0, 1, 2 | 2 | 5 + 5 = 10   12 + 8 = 20   8 + 1 = 9 | **9** |

The rows are filled in increasing order of the mask. Every row reads only rows above it, because removing a bit gives a smaller number.

### Recover the Assignment

To see who does what we walk back from the full mask. `dp[111]` gave task 2 to worker 2 and came from `dp[011]`. `dp[011]` gave task 0 to worker 1 and came from `dp[010]`. That mask means worker 0 did task 1.

![Best path: mask 000 with cost 0 to 010 with cost 2 to 011 with cost 8 to 111 with cost 9](images/dp-bitmask/11-best-path-e80a4257.png)

*The best path through the masks gives 2 + 6 + 1 = 9.*

The answer is **9**. It matches the naive way, but we needed only 8 states and 12 transitions instead of listing every order.

## 7. Code Implementation

`minCostAssignment` takes the cost matrix and returns the minimum total cost. It fills `dp` exactly like the table above. The `main` function runs the 3 × 3 example and prints 9.

C# uses PascalCase names and a small `CountBits` helper for popcount. Python uses snake_case names. Go removes a bit with `&^`, its AND NOT operator.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <climits>
#include <algorithm>
using namespace std;

int minCostAssignment(const vector<vector<int>>& cost) {
    int n = cost.size();
    int full = (1 << n) - 1;
    vector<int> dp(1 << n, INT_MAX);
    dp[0] = 0;
    for (int mask = 1; mask <= full; mask++) {
        int worker = __builtin_popcount(mask) - 1;
        for (int task = 0; task < n; task++) {
            if (mask & (1 << task)) {
                int prev = mask & ~(1 << task);
                dp[mask] = min(dp[mask], dp[prev] + cost[worker][task]);
            }
        }
    }
    return dp[full];
}

int main() {
    vector<vector<int>> cost = {
        {9, 2, 7},
        {6, 4, 3},
        {5, 8, 1}
    };
    cout << minCostAssignment(cost) << endl;
    return 0;
}

```

**java**

```java
import java.util.Arrays;

public class Main {
    static int minCostAssignment(int[][] cost) {
        int n = cost.length;
        int full = (1 << n) - 1;
        int[] dp = new int[1 << n];
        Arrays.fill(dp, Integer.MAX_VALUE);
        dp[0] = 0;
        for (int mask = 1; mask <= full; mask++) {
            int worker = Integer.bitCount(mask) - 1;
            for (int task = 0; task < n; task++) {
                if ((mask & (1 << task)) != 0) {
                    int prev = mask & ~(1 << task);
                    dp[mask] = Math.min(dp[mask], dp[prev] + cost[worker][task]);
                }
            }
        }
        return dp[full];
    }

    public static void main(String[] args) {
        int[][] cost = {
            {9, 2, 7},
            {6, 4, 3},
            {5, 8, 1}
        };
        System.out.println(minCostAssignment(cost));
    }
}

```

**python**

```python
def min_cost_assignment(cost):
    n = len(cost)
    full = (1 << n) - 1
    dp = [float("inf")] * (1 << n)
    dp[0] = 0
    for mask in range(1, full + 1):
        worker = bin(mask).count("1") - 1
        for task in range(n):
            if mask & (1 << task):
                prev = mask & ~(1 << task)
                dp[mask] = min(dp[mask], dp[prev] + cost[worker][task])
    return dp[full]


if __name__ == "__main__":
    cost = [
        [9, 2, 7],
        [6, 4, 3],
        [5, 8, 1],
    ]
    print(min_cost_assignment(cost))

```

**csharp**

```csharp
using System;

public class Program
{
    static int CountBits(int x)
    {
        int count = 0;
        while (x > 0)
        {
            count += x & 1;
            x >>= 1;
        }
        return count;
    }

    static int MinCostAssignment(int[][] cost)
    {
        int n = cost.Length;
        int full = (1 << n) - 1;
        int[] dp = new int[1 << n];
        for (int i = 0; i < dp.Length; i++)
        {
            dp[i] = int.MaxValue;
        }
        dp[0] = 0;
        for (int mask = 1; mask <= full; mask++)
        {
            int worker = CountBits(mask) - 1;
            for (int task = 0; task < n; task++)
            {
                if ((mask & (1 << task)) != 0)
                {
                    int prev = mask & ~(1 << task);
                    dp[mask] = Math.Min(dp[mask], dp[prev] + cost[worker][task]);
                }
            }
        }
        return dp[full];
    }

    static void Main()
    {
        int[][] cost = new int[][]
        {
            new int[] { 9, 2, 7 },
            new int[] { 6, 4, 3 },
            new int[] { 5, 8, 1 }
        };
        Console.WriteLine(MinCostAssignment(cost));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"math/bits"
)

func minCostAssignment(cost [][]int) int {
	n := len(cost)
	full := (1 << n) - 1
	dp := make([]int, 1<<n)
	for i := range dp {
		dp[i] = math.MaxInt32
	}
	dp[0] = 0
	for mask := 1; mask <= full; mask++ {
		worker := bits.OnesCount(uint(mask)) - 1
		for task := 0; task < n; task++ {
			if mask&(1<<task) != 0 {
				prev := mask &^ (1 << task)
				if dp[prev]+cost[worker][task] < dp[mask] {
					dp[mask] = dp[prev] + cost[worker][task]
				}
			}
		}
	}
	return dp[full]
}

func main() {
	cost := [][]int{
		{9, 2, 7},
		{6, 4, 3},
		{5, 8, 1},
	}
	fmt.Println(minCostAssignment(cost))
}

```

- `full = (1 << n) - 1` is the mask with every task taken. The `dp` array has 2ⁿ entries, one for each mask.
- Every entry starts at infinity and `dp[0] = 0` is the base case.
- The outer loop goes from mask 1 up to `full`. Any mask we read with a bit removed is smaller, so it is already final.
- `worker` is the popcount of the mask minus 1. It is the last worker to get a task in this mask.
- The inner loop tries every task. `mask & (1 << task)` checks that the task is in the mask. `prev` is the same mask with that task removed.
- `dp[prev] + cost[worker][task]` never overflows. Every smaller mask can be reached, so `dp[prev]` is always a real cost and never infinity.
- In `main` the matrix is the one from section 1. The program prints 9, the same as the dry run.

## 8. Time and Space Complexity

There are 2ⁿ masks. For each mask the inner loop checks all n tasks. So the work is 2ⁿ × n.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive, every order | O(n! × n) | O(n) | n! orders with n additions each |
| Bitmask DP | O(2ⁿ × n) | O(2ⁿ) | 2ⁿ masks and n tasks tried per mask |
| TSP with dp[mask][last] | O(2ⁿ × n²) | O(2ⁿ × n) | 2ⁿ × n states and n next cities each |

For n = 20 the DP does about 2²⁰ × 20 ≈ 21 million steps. That runs well within a second. The naive way would need about 2.4 × 10¹⁸ orders.

Space is O(2ⁿ) for the `dp` array. For n = 20 that is 1,048,576 integers or about 4 MB. At n = 30 it would be about a billion entries and that is too much. This is why bitmask DP stays at small n.

## 9. Common Mistakes

These are the bugs beginners hit most often with bitmask DP.

- **Missing brackets in the bit test.** In C++ `mask & 1 << i == 0` means `mask & ((1 << i) == 0)`, because `==` binds tighter than `&`. Fix: always write `(mask & (1 << i)) != 0`.
- **Writing the bits in the wrong direction.** Item 0 is the rightmost bit and not the leftmost. The array `[true, false, true, true, false]` is `01101` = 13 and not `10110` = 22. Fix: always count from bit 0 on the right.
- **Using bitmask DP when n is too big.** 2ⁿ doubles with every extra item. At n = 30 the table needs about a billion entries. Fix: check the limit first. Bitmask DP fits when n is at most about 20.
- **Filling masks in the wrong order.** If a mask is computed before the smaller masks it reads, it uses unfinished values. Fix: loop masks from 0 upward because removing a bit always gives a smaller mask.
- **Forgetting the base case.** If `dp[0]` stays at infinity then every other entry stays at infinity too. Fix: set `dp[0] = 0` before the loop.
- **Overflow in `1 << n`.** Shifting a 32 bit int by 31 or more places gives a wrong value. Fix: keep n small or use a 64 bit shift such as `1LL << i` in C++.

## 10. When To Use It

Look for these signals in the problem statement.

- n is small. Limits like n ≤ 16 or n ≤ 20 are a strong hint.
- You must remember **exactly which items** are used, visited or assigned. A count alone is not enough.
- The question asks for the best order or matching of all items. Typical wording is visit every city once or give each worker one task.
- Two different orders that use the same set of items lead to the same future.

![Decision: if you must remember which items are used and n is at most about 20, use bitmask DP. Otherwise try another pattern](images/dp-bitmask/12-when-to-use-c5978f5b.png)

*First ask if the set of used items matters. Then check that n is small.*

> **Note:** If you catch yourself thinking "I need to remember exactly which items I have used so far" then think of bitmask DP.

### Where It Shows Up

In TSP the mask holds the visited cities. In assignment problems it holds the tasks already given out. In set cover problems it holds the elements already covered.

It also appears in grid problems where a mask stores which cells of a row are filled. That grid version is called **broken profile DP**. In every case the mask holds a subset and each move adds or removes one item.

### Classic Problems

- Assignment problem with n workers and n tasks (the example above)
- Travelling Salesman Problem with `dp[mask][last]`
- Shortest Path Visiting All Nodes, LeetCode 847 (BFS over node and mask)
- Partition to K Equal Sum Subsets, LeetCode 698
- Minimum XOR Sum of Two Arrays, LeetCode 1879 (the same assignment DP)

## 11. Key Takeaways

- A bitmask is an integer where bit i says whether item i is in a set. Mask 6 = 110 holds items 1 and 2.
- Check a bit with `&` and set it with `|` on `1 << i`. Clear it with `& ~`. Each takes O(1).
- Bitmask DP uses the set of used items as the state. Different orders with the same set merge into one state.
- For the assignment problem `dp[mask]` is the minimum cost for the first k workers, where k is the popcount of mask. Fill masks in increasing order and read the answer at the full mask.
- It runs in O(2ⁿ × n) time and O(2ⁿ) space instead of O(n!). That works for n up to about 20.
- Add a second index like `dp[mask][last]` when the future also depends on where you stand, as in TSP.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Shortest Path Visiting All Nodes](https://leetcode.com/problems/shortest-path-visiting-all-nodes/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/shortest-path-visiting-all-nodes.md) |
| 2 | [Fair Distribution of Cookies](https://leetcode.com/problems/fair-distribution-of-cookies/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/fair-distribution-of-cookies.md) |
