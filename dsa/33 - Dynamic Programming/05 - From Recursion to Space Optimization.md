# From Recursion to Space Optimization

> The universal four-stage journey every DP problem can follow, on one example

Source: https://algorithmxlr8.io/dsa-topic/dp-recursion-to-space-optimization

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dp-recursion-to-space-optimization-53b53937934195b2c434.mp4)

[![Video lesson](images/dp-recursion-to-space-optimization/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dp-recursion-to-space-optimization-53b53937934195b2c434.mp4)

## Introduction

**Dynamic programming** (DP) means solving a big problem by reusing the answers of smaller problems that repeat. Almost every DP problem can be solved by walking the same four stages. You start from a slow recursion and end with fast code that uses almost no memory.

Think of doing sums for homework. The first time you work out 17 × 23 on paper. If the same sum comes again, you copy the answer from your rough sheet. Later you notice you only ever look at the last two lines of that sheet. So you tear off the rest.

DP questions are very common in interviews. Most students get stuck because they try to write the perfect table on the first try. This path lets you start with an easy recursion and improve it one small step at a time.

By the end of this doc you will be able to turn a recursive DP idea into an O(n) time and O(1) space solution. We use one example all the way through: **Climbing Stairs**.

![Four stages in a column: recursion with exponential time, memoization and tabulation with O(n) time and space, and two variables with O(n) time and O(1) space](images/dp-recursion-to-space-optimization/01-overview-c3fb4857.png)

*The same problem improves through four stages, from exponential recursion to O(1) space.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. You stand at the bottom of a staircase with `n` steps. In one move you climb either **1 step or 2 steps**. In how many different ways can you reach the top?

For `n = 4` there are 5 ways: 1+1+1+1, 1+1+2, 1+2+1, 2+1+1 and 2+2. Our main example is `n = 5`, where the answer is **8**.

### The Naive Way

The first idea is to write down every possible path and count them.

| n | Paths | Count |
|---|---|---|
| 1 | 1 | 1 |
| 2 | 1+1, 2 | 2 |
| 3 | 1+1+1, 1+2, 2+1 | 3 |
| 4 | 1+1+1+1, 1+1+2, 1+2+1, 2+1+1, 2+2 | 5 |
| 5 | 1+1+1+1+1, 1+1+1+2, 1+1+2+1, 1+2+1+1, 2+1+1+1, 1+2+2, 2+1+2, 2+2+1 | **8** |

It works for tiny n. But look at how the count keeps growing.

### Why the Naive Way Is Slow

For `n = 40` there are about 165 million paths. Listing them one by one is hopeless.

Plain recursion counts the paths without listing them. Even so it makes about 205 million calls for `n = 40`. Most of those calls repeat work that was already done. We need a way that does each piece of work only once.

## 2. The Core Idea

Look at the very last move. To stand on step 5 you must have come from step 4 with a 1 step move. The only other choice is step 3 with a 2 step move.

So every path to step 5 is a path to step 4 plus one small step, or a path to step 3 plus one big step. The two groups never overlap because their last move is different. So ways(5) = ways(4) + ways(3) = 5 + 3 = 8.

![Step 4 with 5 ways joins with 1 step and step 3 with 3 ways joins with 2 steps, giving step 5 with 5 + 3 = 8 ways](images/dp-recursion-to-space-optimization/02-last-step-53ea7908.png)

*Every path to step 5 ends with a 1 step move from step 4 or a 2 step move from step 3.*

This rule is called the **recurrence**. It is a formula that builds the answer for n from the answers for smaller values. Here it is `climb(n) = climb(n − 1) + climb(n − 2)`.

The four stages never change this formula. They only change **how the smaller answers are stored and reused**.

![The recurrence climb(n) = climb(n − 1) + climb(n − 2) at the top feeds four stages: recompute, cache, table and two variables](images/dp-recursion-to-space-optimization/03-core-idea-cbe534d4.png)

*One recurrence and four ways to store its answers.*

> 💡 **Write the recurrence once and keep it. Each stage only changes where the smaller answers are kept.**

Why is this safe? Every stage computes the same numbers with the same formula. A faster stage cannot change the answer. It can only skip repeated work or throw away values that are never read again.

## 3. Brute Force Recursion

Stage 1 writes the recurrence directly as a function. `climb(n)` returns the number of ways to reach step n.

Every recursion needs **base cases**. These are the smallest inputs we answer directly without another call. Step 1 has 1 way. Step 2 has 2 ways (1+1 or 2). So one line covers both: if `n ≤ 2` return n.

- If `n ≤ 2`, return n.
- Otherwise return `climb(n − 1) + climb(n − 2)`.

### The Recursion Tree

Each call makes two more calls until it reaches a base case. Drawing every call for `climb(5)` gives a tree.

![Recursion tree of climb(5). climb(4) and climb(3) on the left are computed, and the climb(3) on the right with its two children is repeated work in red](images/dp-recursion-to-space-optimization/04-recursion-tree-205ced0d.png)

*climb(3) is solved twice. The red part repeats work already done on the left.*

| Call | Times computed |
|---|---|
| climb(5) | 1 |
| climb(4) | 1 |
| climb(3) | 2 |
| climb(2) | 3 |
| climb(1) | 2 |
| Total | **9** |

That is 9 calls to get the answer 8. `climb(3)` is worked out twice and `climb(2)` three times. When the same subproblem is solved again and again we call them **overlapping subproblems**. They are the sign that DP will help.

### Why It Is Exponential

Each call splits into two, so the tree roughly doubles with every level. The number of calls grows like 2ⁿ. For n = 40 that is about 205 million calls.

Space is O(n). The deepest chain is climb(n) → climb(n − 1) → ... → climb(2). So at most about n calls wait on the **call stack** at the same time.

> **Note:** Stage 1 is still worth writing. It proves the recurrence and the base cases are right before you make anything faster.

## 4. Add Memoization

**Memoization** means saving the answer of each call the first time you compute it. When the same call comes again you return the saved answer straight away.

We keep an array `memo` of size n + 1 filled with −1. The value −1 means "not computed yet". This works because a real answer is never negative.

- If `n ≤ 2`, return n.
- If `memo[n]` is not −1, return it. This is called a **memo hit**.
- Otherwise compute `climb(n − 1) + climb(n − 2)`. Store it in `memo[n]` and return it.

The recursion is exactly the same as Stage 1. We only added one check before the work and one store after it.

### The Pruned Tree

Run `climb(5)` again. The left branch runs first, so `climb(4)` computes `climb(3)` = 3 and stores it. Later `climb(5)` asks for `climb(3)` and gets 3 from the memo with no further calls.

![Memoized tree of climb(5). The right child climb(3) is a memo hit returning 3, so its subtree is gone](images/dp-recursion-to-space-optimization/05-memo-tree-03878262.png)

*The second climb(3) is a memo hit, so its whole subtree disappears.*

Now there are 7 calls instead of 9. The saving looks small here but it grows very fast. For n = 40 memoization makes 77 calls while plain recursion makes about 205 million.

![memo array for indices 0 to 5. Indices 0, 1 and 2 stay −1 and indices 3, 4 and 5 hold 3, 5 and 8](images/dp-recursion-to-space-optimization/06-memo-array-2bce96df.png)

*After climb(5) the memo holds 3, 5 and 8 at indices 3 to 5.*

After the run `memo[3] = 3`, `memo[4] = 5` and `memo[5] = 8`. Cells 0 to 2 stay −1 because the base cases return before they touch the memo.

Each value from 3 to n is computed once, so time is **O(n)**. Space is O(n) for the memo plus O(n) for the call stack.

> **Note:** This style is called **top down**. You start from the big question `climb(5)` and the recursion goes down to the small ones.

## 5. Convert to Tabulation

**Tabulation** fills a table of answers with a plain loop. It starts from the base cases and moves up to n. This style is called **bottom up**.

Look at the recurrence again. `dp[i]` needs `dp[i − 1]` and `dp[i − 2]`, and both have smaller indices. So if we fill the table from left to right, the two values are always ready when we need them.

- The memo array becomes the table `dp`. `dp[i]` is the number of ways to reach step i.
- The base cases become the first cells: `dp[1] = 1` and `dp[2] = 2`.
- The recursive call becomes a loop from i = 3 to n with `dp[i] = dp[i − 1] + dp[i − 2]`.
- The answer is `dp[n]`.

![dp table for indices 0 to 5 holding 0, 1, 2, 3, 5 and 8. Index 0 is unused, 1 and 2 are base cases, 3 and 4 are filled by the loop and 5 is the answer](images/dp-recursion-to-space-optimization/07-tab-order-b4e17dd9.png)

*The table fills from left to right, and dp[5] = 8 is the answer.*

For n = 5 the loop runs three times. It sets dp[3] = 2 + 1 = 3, then dp[4] = 3 + 2 = 5 and finally dp[5] = 5 + 3 = 8.

Time is still O(n) and the table still uses O(n) space. But there is no recursion now. So there is no call stack and no risk of a **stack overflow**, which is the crash that happens when too many calls wait at once.

> **Note:** Keep the `if n ≤ 2` check at the top. Without it n = 1 builds a table of size 2, and `dp[2] = 2` writes past its end.

## 6. Space Optimisation

Look at what the loop reads. To compute `dp[4]` it reads only `dp[3]` and `dp[2]`. `dp[1]` is never read again.

![dp cells 1 to 5. Cell 1 is not needed again, cells 2 and 3 are read, cell 4 is computed now as 3 + 2 = 5 and cell 5 is not reached](images/dp-recursion-to-space-optimization/08-space-idea-5f298610.png)

*Computing dp[4] reads only the two cells just before it.*

So we do not need the whole table. We keep just two variables.

- `prev1` holds the ways to reach the step just before i. That is dp[i − 1].
- `prev2` holds the ways to reach two steps before i. That is dp[i − 2].

Each turn of the loop computes `cur = prev1 + prev2`. Then it **shifts** both values one step forward. prev2 takes the old prev1 and prev1 takes cur.

The order of the shift matters. Copy prev1 into prev2 first and then put cur into prev1. The other order would lose the old prev1.

We start with prev2 = 1 and prev1 = 2, the answers for steps 1 and 2. When the loop ends prev1 holds the answer for step n.

> 💡 **If dp[i] reads only the last k cells, keep only k variables.** Here k = 2, so space drops from O(n) to O(1).

This trick is called **rolling variables** because the two values roll forward along the stairs. The journey is now complete: the same recurrence with O(n) time and O(1) space.

## 7. Step by Step Example

Let us run Stage 3 and Stage 4 side by side for `n = 5`. The table gets the same numbers that the two variables carry.

### Start From the Base Cases

In Stage 3 we set dp[1] = 1 and dp[2] = 2. In Stage 4 the same values go into prev2 = 1 and prev1 = 2. The loop starts at i = 3.

### Compute Step 3

cur = prev1 + prev2 = 2 + 1 = 3. This is dp[3]. After the shift prev2 is 2 and prev1 is 3.

![Before: prev2 = 1 and prev1 = 2. cur = 2 + 1 = 3. After the shift: prev2 = 2 and prev1 = 3](images/dp-recursion-to-space-optimization/09-roll-i3-b69ce252.png)

*i = 3: cur is 3 and the pair moves to 2 and 3.*

### Compute Step 4

cur = 3 + 2 = 5, which is dp[4]. After the shift prev2 is 3 and prev1 is 5.

![Before: prev2 = 2 and prev1 = 3. cur = 3 + 2 = 5. After the shift: prev2 = 3 and prev1 = 5](images/dp-recursion-to-space-optimization/10-roll-i4-3fc9d966.png)

*i = 4: cur is 5 and the pair moves to 3 and 5.*

### Compute Step 5

cur = 5 + 3 = 8, which is dp[5]. After the shift prev2 is 5 and prev1 is 8. The loop ends because i has reached n.

![Before: prev2 = 3 and prev1 = 5. cur = 5 + 3 = 8. After the shift: prev2 = 5 and prev1 = 8](images/dp-recursion-to-space-optimization/11-roll-i5-86e84a7a.png)

*i = 5: cur is 8, and prev1 = 8 is the answer.*

| i | dp[i] (Stage 3) | cur (Stage 4) | prev2 after | prev1 after |
|---|---|---|---|---|
| start | dp[1] = 1, dp[2] = 2 | none | 1 | 2 |
| 3 | 2 + 1 = 3 | 3 | 2 | 3 |
| 4 | 3 + 2 = 5 | 5 | 3 | 5 |
| 5 | 5 + 3 = 8 | 8 | 5 | **8** |

Both stages return **8**. That matches the 8 paths we listed for n = 5. Stage 3 kept a table of 6 cells while Stage 4 kept only 2 numbers.

## 8. The Universal Recipe

Take away the stairs and the same five steps work for any DP problem.

![Five steps from top to bottom. Define the state and write the recurrence. Add base cases and make it fast with a memo or table. Then trim space](images/dp-recursion-to-space-optimization/12-recipe-cf8af206.png)

*The five step recipe, shown with the Climbing Stairs values.*

- **Define the state.** Decide what one subproblem means. Here climb(i) is the number of ways to reach step i.
- **Write the recurrence.** Build a state from smaller states. Thinking about the last choice usually gives it.
- **Add base cases.** Answer the smallest states directly.
- **Make it fast.** Add a memo for top down, or fill a table in the right order for bottom up.
- **Trim space.** Find which earlier cells a state reads and keep only those.

The right fill order is simple. Every cell must be filled after the cells it reads. In Climbing Stairs that means left to right.

> **Note:** The same trim works in two dimensional DP. In a grid with m rows and n columns a row often reads only the row above it. Then you keep one row instead of the whole grid, and space drops from O(m × n) to O(n).

## 9. Code Implementation

The program below has one function per stage. `climbRecursive` is Stage 1 and `climbMemo` is Stage 2. `climbTab` is Stage 3 and `climb` is the final Stage 4 version. The `main` function runs all four for n = 5 and prints 8 four times.

C# uses PascalCase names such as `ClimbMemo`. Python uses snake_case names such as `climb_memo`. All versions expect n ≥ 1.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int climbRecursive(int n) {
    if (n <= 2) return n;
    return climbRecursive(n - 1) + climbRecursive(n - 2);
}

int climbMemo(int n, vector<int>& memo) {
    if (n <= 2) return n;
    if (memo[n] != -1) return memo[n];
    memo[n] = climbMemo(n - 1, memo) + climbMemo(n - 2, memo);
    return memo[n];
}

int climbTab(int n) {
    if (n <= 2) return n;
    vector<int> dp(n + 1, 0);
    dp[1] = 1;
    dp[2] = 2;
    for (int i = 3; i <= n; i++) {
        dp[i] = dp[i - 1] + dp[i - 2];
    }
    return dp[n];
}

int climb(int n) {
    if (n <= 2) return n;
    int prev2 = 1;
    int prev1 = 2;
    for (int i = 3; i <= n; i++) {
        int cur = prev1 + prev2;
        prev2 = prev1;
        prev1 = cur;
    }
    return prev1;
}

int main() {
    int n = 5;
    vector<int> memo(n + 1, -1);
    cout << "Stage 1 recursion: " << climbRecursive(n) << endl;
    cout << "Stage 2 memoization: " << climbMemo(n, memo) << endl;
    cout << "Stage 3 tabulation: " << climbTab(n) << endl;
    cout << "Stage 4 two variables: " << climb(n) << endl;
    return 0;
}
```

**java**

```java
import java.util.Arrays;

public class Main {
    static int climbRecursive(int n) {
        if (n <= 2) return n;
        return climbRecursive(n - 1) + climbRecursive(n - 2);
    }

    static int climbMemo(int n, int[] memo) {
        if (n <= 2) return n;
        if (memo[n] != -1) return memo[n];
        memo[n] = climbMemo(n - 1, memo) + climbMemo(n - 2, memo);
        return memo[n];
    }

    static int climbTab(int n) {
        if (n <= 2) return n;
        int[] dp = new int[n + 1];
        dp[1] = 1;
        dp[2] = 2;
        for (int i = 3; i <= n; i++) {
            dp[i] = dp[i - 1] + dp[i - 2];
        }
        return dp[n];
    }

    static int climb(int n) {
        if (n <= 2) return n;
        int prev2 = 1;
        int prev1 = 2;
        for (int i = 3; i <= n; i++) {
            int cur = prev1 + prev2;
            prev2 = prev1;
            prev1 = cur;
        }
        return prev1;
    }

    public static void main(String[] args) {
        int n = 5;
        int[] memo = new int[n + 1];
        Arrays.fill(memo, -1);
        System.out.println("Stage 1 recursion: " + climbRecursive(n));
        System.out.println("Stage 2 memoization: " + climbMemo(n, memo));
        System.out.println("Stage 3 tabulation: " + climbTab(n));
        System.out.println("Stage 4 two variables: " + climb(n));
    }
}
```

**python**

```python
def climb_recursive(n):
    if n <= 2:
        return n
    return climb_recursive(n - 1) + climb_recursive(n - 2)


def climb_memo(n, memo):
    if n <= 2:
        return n
    if memo[n] != -1:
        return memo[n]
    memo[n] = climb_memo(n - 1, memo) + climb_memo(n - 2, memo)
    return memo[n]


def climb_tab(n):
    if n <= 2:
        return n
    dp = [0] * (n + 1)
    dp[1] = 1
    dp[2] = 2
    for i in range(3, n + 1):
        dp[i] = dp[i - 1] + dp[i - 2]
    return dp[n]


def climb(n):
    if n <= 2:
        return n
    prev2 = 1
    prev1 = 2
    for i in range(3, n + 1):
        cur = prev1 + prev2
        prev2 = prev1
        prev1 = cur
    return prev1


if __name__ == "__main__":
    n = 5
    memo = [-1] * (n + 1)
    print("Stage 1 recursion:", climb_recursive(n))
    print("Stage 2 memoization:", climb_memo(n, memo))
    print("Stage 3 tabulation:", climb_tab(n))
    print("Stage 4 two variables:", climb(n))
```

**csharp**

```csharp
using System;

class Program
{
    static int ClimbRecursive(int n)
    {
        if (n <= 2) return n;
        return ClimbRecursive(n - 1) + ClimbRecursive(n - 2);
    }

    static int ClimbMemo(int n, int[] memo)
    {
        if (n <= 2) return n;
        if (memo[n] != -1) return memo[n];
        memo[n] = ClimbMemo(n - 1, memo) + ClimbMemo(n - 2, memo);
        return memo[n];
    }

    static int ClimbTab(int n)
    {
        if (n <= 2) return n;
        int[] dp = new int[n + 1];
        dp[1] = 1;
        dp[2] = 2;
        for (int i = 3; i <= n; i++)
        {
            dp[i] = dp[i - 1] + dp[i - 2];
        }
        return dp[n];
    }

    static int Climb(int n)
    {
        if (n <= 2) return n;
        int prev2 = 1;
        int prev1 = 2;
        for (int i = 3; i <= n; i++)
        {
            int cur = prev1 + prev2;
            prev2 = prev1;
            prev1 = cur;
        }
        return prev1;
    }

    static void Main()
    {
        int n = 5;
        int[] memo = new int[n + 1];
        Array.Fill(memo, -1);
        Console.WriteLine("Stage 1 recursion: " + ClimbRecursive(n));
        Console.WriteLine("Stage 2 memoization: " + ClimbMemo(n, memo));
        Console.WriteLine("Stage 3 tabulation: " + ClimbTab(n));
        Console.WriteLine("Stage 4 two variables: " + Climb(n));
    }
}
```

**go**

```go
package main

import "fmt"

func climbRecursive(n int) int {
	if n <= 2 {
		return n
	}
	return climbRecursive(n-1) + climbRecursive(n-2)
}

func climbMemo(n int, memo []int) int {
	if n <= 2 {
		return n
	}
	if memo[n] != -1 {
		return memo[n]
	}
	memo[n] = climbMemo(n-1, memo) + climbMemo(n-2, memo)
	return memo[n]
}

func climbTab(n int) int {
	if n <= 2 {
		return n
	}
	dp := make([]int, n+1)
	dp[1] = 1
	dp[2] = 2
	for i := 3; i <= n; i++ {
		dp[i] = dp[i-1] + dp[i-2]
	}
	return dp[n]
}

func climb(n int) int {
	if n <= 2 {
		return n
	}
	prev2 := 1
	prev1 := 2
	for i := 3; i <= n; i++ {
		cur := prev1 + prev2
		prev2 = prev1
		prev1 = cur
	}
	return prev1
}

func main() {
	n := 5
	memo := make([]int, n+1)
	for i := range memo {
		memo[i] = -1
	}
	fmt.Println("Stage 1 recursion:", climbRecursive(n))
	fmt.Println("Stage 2 memoization:", climbMemo(n, memo))
	fmt.Println("Stage 3 tabulation:", climbTab(n))
	fmt.Println("Stage 4 two variables:", climb(n))
}
```

- Every function starts with the check `n ≤ 2` and returns n. This covers steps 1 and 2 and keeps the table code safe for small n.
- `climbMemo` checks `memo[n] != -1` before doing any work. It writes `memo[n]` once, right after computing it.
- In `main` the memo has size n + 1 and starts filled with −1. So `memo[n]` is a valid index.
- `climbTab` sets `dp[1]` and `dp[2]` first. The loop then fills index 3 up to n from left to right.
- `climb` keeps `prev2` and `prev1`. Inside the loop it computes `cur` first and then shifts the two values.
- All four print 8 for n = 5, which matches the dry run. With a 32 bit int the answer stays correct up to n = 45, where it is 1836311903. For bigger n use a 64 bit type.

## 10. Time and Space Complexity

The recurrence is the same in all four stages. What changes is how often each state is computed and how much we keep.

| Approach | Time | Space | Why |
|---|---|---|---|
| Stage 1 recursion | O(2ⁿ) | O(n) | Each call makes two calls. Stack depth is n |
| Stage 2 memoization | O(n) | O(n) | Each state computed once. Memo plus stack |
| Stage 3 tabulation | O(n) | O(n) | One loop. Table of n + 1 cells |
| Stage 4 two variables | O(n) | O(1) | One loop. Only prev1, prev2 and cur |

O(2ⁿ) is an upper bound for Stage 1. The call count actually grows like the Fibonacci numbers, which is about 1.618ⁿ. Either way it is exponential.

Stage 2 makes at most two calls per state, so about 2n calls in total. For n = 5 that is 7 calls. The memo and the call stack each take O(n) space.

Stage 3 and Stage 4 do the same n − 2 additions. Stage 4 only drops the table. So its time stays O(n) and only the space improves.

## 11. Common Mistakes

These are the slips beginners make most often on this path.

- **Jumping straight to the table.** Writing dp code before the recurrence is clear leads to wrong cells and a wrong fill order. Fix: write Stage 1 first and test it on small n.
- **Forgetting the memo check.** Storing into the memo but never reading it back leaves the code exponential. Fix: check `memo[n]` at the top before any recursive call.
- **Using 0 to mean not computed.** If a real answer can be 0, the code keeps computing it again. Fix: use −1 or a separate visited array.
- **A missing guard for small n.** For n = 1 a table of size n + 1 has no index 2. Fix: return early when `n ≤ 2` and always size the table n + 1.
- **Shifting in the wrong order.** Writing `prev1 = cur` before `prev2 = prev1` loses the old prev1. Fix: copy prev1 into prev2 first and then store cur in prev1.
- **Integer overflow.** The count passes the 32 bit limit at n = 46. Fix: use a 64 bit type such as long when n can be large.

## 12. When To Use It

Use this path whenever you have a recursive answer and the same calls repeat. Look for these signals in the problem statement.

- It asks for the **number of ways**, the **minimum cost** or the **maximum value** over many choices.
- Each answer can be built from answers to smaller versions of the same question.
- A recursion tree drawn by hand shows the same call more than once.
- Each state reads only a few nearby states, such as the last one or two. That is the signal to go all the way to Stage 4.

![Decision chart: if the answer is built from smaller answers and subproblems repeat, go to Stage 4 when each state reads only a few recent states, else stop at Stage 2 or 3](images/dp-recursion-to-space-optimization/13-when-to-use-863a3e74.png)

*First check for repeated subproblems, then check how many earlier states each one reads.*

### Classic Problems

- Climbing Stairs, LeetCode 70 (the example above)
- Fibonacci Number, LeetCode 509 (the same recurrence)
- Min Cost Climbing Stairs, LeetCode 746 (two variables)
- House Robber, LeetCode 198 (two variables)
- Unique Paths, LeetCode 62 (one row instead of the full grid)

### In an Interview

You do not have to write the perfect answer first. Say the recurrence and base cases out loud and code Stage 1. Then add the memo and state the new time.

Next offer to convert it to a table. Then point out that only two values are read and shrink the space. Saying the time and space after each stage shows clear progress.

## 13. Key Takeaways

- Most DP problems follow one path: recursion, memoization, tabulation and then space optimisation.
- The recurrence stays the same in all four stages. Only the way answers are stored changes.
- Repeated calls in the recursion tree mean overlapping subproblems. A memo turns O(2ⁿ) time into O(n).
- Tabulation fills the table from the base cases upward with a loop. It removes the call stack and the risk of stack overflow.
- If each state reads only the last k states, keep k variables. Climbing Stairs needs two, so space becomes O(1).
- State the time and space after each stage. It keeps you correct and shows the interviewer how you think.
