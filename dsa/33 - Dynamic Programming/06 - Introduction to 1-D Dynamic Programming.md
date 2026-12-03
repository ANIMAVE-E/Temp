# Introduction to 1-D Dynamic Programming

*Dynamic Programming › 1-D Dynamic Programming*

Source: https://algorithmxlr8.io/dsa-topic/dp-1d-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dp-1d-introduction-49b6e0f9aca991a332ba.mp4)

[![Video lesson](images/dp-1d-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dp-1d-introduction-49b6e0f9aca991a332ba.mp4)

## Introduction

**Dynamic programming** (DP) is a way to solve a big problem by solving its smaller versions once each and saving their answers. When the same smaller problem comes up again, you read the saved answer instead of solving it again.

Think of a student who writes the answer to every sum she solves in a notebook. When the same sum appears in the next exercise, she just looks it up. That notebook is the DP table.

DP is one of the most asked topics in coding interviews. Many problems that look like they need billions of steps become fast once you spot the repeated work. **1D DP** is the simplest kind, where all the saved answers fit in one array.

By the end of this doc you will be able to turn a slow recursive solution into a fast DP solution, both top down and bottom up.

![dp array for Fibonacci with values 0, 1, 1, 2, 3, 5. Cells 0 and 1 are base cases, cells 2 to 4 are each the sum of the two before, and cell 5 holds the answer 5](images/dp-1d-introduction/01-overview-a9417cd5.png)

*Two base cases, then each cell is the sum of the two cells before it.*

## 1. The Problem It Solves

We will use one problem through the whole doc. The **Fibonacci numbers** start with 0 and 1. Every next number is the sum of the two before it. So the list goes 0, 1, 1, 2, 3, 5, 8 and so on.

We write fib(n) for the number at position n, counting from 0. So fib(0) = 0, fib(1) = 1 and fib(5) = 5. The task is to find fib(n) for a given n.

### The Naive Way

The definition turns straight into recursion: `fib(n) = fib(n − 1) + fib(n − 2)`. The calls stop at fib(1) = 1 and fib(0) = 0. To find fib(5) we call fib(4) and fib(3) and add the two results.

Each call makes two more calls until it reaches fib(1) or fib(0). Here is every call made for fib(5). We write f(k) for short.

![Recursion tree of fib(5) with 15 calls. The second f(3) and two of the three f(2) calls are red because that work was already done on the left](images/dp-1d-introduction/02-naive-tree-4289e091.png)

*Red calls repeat work that the left side has already done.*

| Call | Times computed |
|---|---|
| fib(5) | 1 |
| fib(4) | 1 |
| fib(3) | **2** |
| fib(2) | **3** |
| fib(1) | 5 |
| fib(0) | 3 |
| Total | **15** |

Only 6 different values exist here, from fib(0) to fib(5). Yet the recursion made 15 calls. `fib(3)` is solved twice and `fib(2)` is solved three times.

### Why the Naive Way Is Slow

Every call splits into two more calls. So the number of calls nearly doubles each time n grows by 1. That is about **O(2ⁿ)** time.

For fib(50) the naive recursion makes about 40.7 billion calls. Yet only 51 different values exist, from fib(0) to fib(50). Almost all of that work is the same small problems solved again and again.

## 2. The Core Idea

Solve each subproblem once and save its answer. A **subproblem** is a smaller version of the same question, like fib(3) inside fib(5).

Before solving fib(k) we first check the saved answers. If fib(k) is there, we return it at once. If not, we compute it one time and save it for later.

![Decision: when fib(k) is needed, check if it is already stored. If yes return it in O(1). If no compute it once from smaller values, store it and return it](images/dp-1d-introduction/03-core-idea-937944b0.png)

*Look up first. Compute only when the answer is not saved yet.*

> 💡 **Never solve the same subproblem twice.** Solve it once, store it and reuse it.

Why is this safe? fib(3) is always 2, no matter who asks for it. The answer to a subproblem depends only on its input. So a saved answer is always the right answer.

With saving, fib(n) needs only n + 1 different values, from fib(0) to fib(n). Each one is computed once with one addition. So the time drops from O(2ⁿ) to **O(n)**.

That is all dynamic programming really is. It is recursion plus a memory of the answers already found.

## 3. Two Conditions for DP

DP does not fit every problem. It works only when two things are true about the problem.

### Overlapping Subproblems

**Overlapping subproblems** means the same smaller problem is needed by more than one bigger problem.

![fib(5) and fib(4) both point to fib(3). fib(4) and fib(3) both point to fib(2)](images/dp-1d-introduction/04-overlap-8148ac89.png)

*fib(3) and fib(2) are each needed by two different callers.*

fib(5) needs fib(3), and fib(4) also needs fib(3). In the same way fib(4) and fib(3) both need fib(2). Saving an answer pays off because someone asks for it again.

If every subproblem were different, there would be nothing to reuse. Merge sort is like that. Its two halves never share work, so it uses plain divide and conquer instead of DP.

### Optimal Substructure

**Optimal substructure** means the answer to the big problem can be built from the answers to its smaller problems.

![fib(4) = 3 and fib(3) = 2 combine into fib(5) = 3 + 2 = 5](images/dp-1d-introduction/05-substructure-3287b724.png)

*The big answer is built only from the smaller answers.*

fib(5) is just fib(4) + fib(3) = 3 + 2 = 5. Once the smaller answers are known, the bigger one needs no extra search.

The word optimal comes from problems that ask for the best value, such as the fewest coins. There the best answer for the whole problem must use the best answers of its parts. For counting problems like Fibonacci it simply means the big answer is a formula over smaller answers.

> **Note:** If both conditions hold, try DP. If the subproblems never repeat, plain recursion or divide and conquer is enough.

## 4. What 1D DP Means

In **1D DP** the saved answers live in a single array, usually called `dp`. One number, the index i, is enough to describe each subproblem.

Three words come up in every DP problem. Learn them here once.

- **State**: what `dp[i]` means. For Fibonacci, `dp[i]` is fib(i).
- **Transition**: the formula that builds `dp[i]` from earlier cells. Here it is `dp[i] = dp[i − 1] + dp[i − 2]`.
- **Base cases**: the smallest cells we fill directly without the formula. Here they are `dp[0] = 0` and `dp[1] = 1`.

![dp array where dp4 is being computed from dp3 = 2 and dp2 = 1 as 3. dp0 and dp1 are filled and dp5 is still empty](images/dp-1d-introduction/06-dp-array-79dc8e15.png)

*To fill dp[4] we look back at the two cells just before it.*

To fill a cell we only look back at cells that are already filled. For i = 4 that gives dp[4] = dp[3] + dp[2] = 2 + 1 = 3.

Some problems need two numbers to describe a subproblem, like a row and a column in a grid. Those use a 2D table and come later. 1D DP is the base for all of them.

## 5. Top Down Memoization

There are two ways to fill in the saved answers. The first one keeps the recursion and gives it a memory.

**Top down** starts from the big problem fib(5) and breaks it into smaller calls. Saving each answer inside a recursive function is called **memoization**. The array that holds the answers is called `memo`.

### How Memoization Works

- Fill `memo` with −1 at the start. The value −1 means not computed yet. It is safe because no Fibonacci number is negative.
- When fib(n) is called with n ≤ 1, return n. These are the base cases.
- If `memo[n]` is not −1, the answer is already saved. Return it at once.
- Otherwise compute `fib(n − 1) + fib(n − 2)`. Save it in `memo[n]` and return it.

![fib(5) with memoization. The left path computes f(4), f(3) and f(2) down to f(1) and f(0). The second f(3) and the second f(2) come straight from memo](images/dp-1d-introduction/07-memo-tree-89b6303e.png)

*With memo only 9 calls happen. The two right branches stop at once.*

The left side goes all the way down first. On the way back up it saves fib(2) = 1, then fib(3) = 2, then fib(4) = 3.

Later fib(4) asks for fib(2) and fib(5) asks for fib(3). Both answers are already in `memo`, so those calls return in O(1).

The call count drops from 15 to 9. For any n ≥ 1 it is 2n − 1 calls, which is O(n).

Top down is often the easiest version to write first. You take the plain recursion and add two lines. One checks `memo` and the other saves into it.

## 6. Bottom Up Tabulation

**Bottom up** drops recursion completely. It starts from the base cases and fills the `dp` array from left to right until it reaches n. Filling a table in a loop like this is called **tabulation**.

The order is the key. When the loop reaches i, the cells i − 1 and i − 2 are already filled. So every value the formula needs is ready.

- Create an array `dp` of size n + 1 so that index n exists.
- Set the base cases `dp[0] = 0` and `dp[1] = 1`.
- For i from 2 to n set `dp[i] = dp[i − 1] + dp[i − 2]`.
- Return `dp[n]`.

> 💡 **Fill the table in an order where every cell the formula reads is already filled.** For Fibonacci that order is left to right.

| Point | Top Down | Bottom Up |
|---|---|---|
| Direction | Big → small | Small → big |
| Style | Recursive | A simple loop |
| Storage | `memo` array | `dp` array |
| Solves | Only the subproblems needed | Every subproblem up to n |
| Extra cost | Recursion stack of depth n | None |
| Easier to | Write first | Optimise later |

Both give the same answers in O(n) time. Bottom up is usually preferred in final code because it has no recursion. A very deep recursion can crash with a stack overflow, and a loop never does.

## 7. Step by Step Example

Let us fill the table by hand for n = 5. The array has 6 cells, from index 0 to index 5.

### Set the Base Cases

Start with `dp[0] = 0` and `dp[1] = 1`. The other four cells are not filled yet.

![dp array of size 6 with dp0 = 0 and dp1 = 1. Cells 2 to 5 are empty](images/dp-1d-introduction/08-fill-base-1746d21a.png)

*Only the two base cases are known at the start.*

### Fill Cells 2 and 3

For i = 2 we get dp[2] = dp[1] + dp[0] = 1 + 0 = 1.

For i = 3 we get dp[3] = dp[2] + dp[1] = 1 + 1 = 2.

![dp3 is computed from dp2 = 1 and dp1 = 1 as 2. Cells 4 and 5 are still empty](images/dp-1d-introduction/09-fill-i3-c48678c7.png)

*dp[3] uses the two cells just before it.*

### Fill Cells 4 and 5

For i = 4 we get dp[4] = dp[3] + dp[2] = 2 + 1 = 3.

For i = 5 we get dp[5] = dp[4] + dp[3] = 3 + 2 = 5.

![Full dp array 0, 1, 1, 2, 3, 5. dp5 = 3 + 2 = 5 is the answer](images/dp-1d-introduction/10-fill-final-5a71f7a7.png)

*The last cell dp[5] = 5 is the answer.*

| i | Reads | Calculation | dp after this step |
|---|---|---|---|
| 0 and 1 | nothing | set directly | 0, 1, ?, ?, ?, ? |
| 2 | dp[1], dp[0] | 1 + 0 = 1 | 0, 1, 1, ?, ?, ? |
| 3 | dp[2], dp[1] | 1 + 1 = 2 | 0, 1, 1, 2, ?, ? |
| 4 | dp[3], dp[2] | 2 + 1 = 3 | 0, 1, 1, 2, 3, ? |
| 5 | dp[4], dp[3] | 3 + 2 = 5 | 0, 1, 1, 2, 3, **5** |

The answer is **fib(5) = 5**. We did 4 additions, one for each cell from 2 to 5. The naive recursion needed 15 calls for the same result.

## 8. Space Optimisation

Look at the dry run again. To fill `dp[i]` we only ever read the two cells just before it. Every older cell is never read again.

So we can drop the array and keep just two variables. `prev2` holds dp[i − 2] and `prev1` holds dp[i − 1].

- Start with `prev2 = 0` and `prev1 = 1`. These are the two base cases.
- At each i compute `curr = prev1 + prev2`.
- Shift forward with `prev2 = prev1` and then `prev1 = curr`. Keep this order. If prev1 changes first, its old value is lost.
- When the loop ends, `prev1` holds fib(n).

![At i = 5, prev2 = 2 and prev1 = 3 give curr = 5. Cells 0 to 2 are no longer needed](images/dp-1d-introduction/11-two-vars-323979c1.png)

*Only the last two values are kept, so space drops to O(1).*

| i | prev2 before | prev1 before | curr | prev2 after | prev1 after |
|---|---|---|---|---|---|
| 2 | 0 | 1 | 1 | 1 | 1 |
| 3 | 1 | 1 | 2 | 1 | 2 |
| 4 | 1 | 2 | 3 | 2 | 3 |
| 5 | 2 | 3 | 5 | 3 | **5** |

After i = 5 the loop ends with `prev1 = 5`. That matches `dp[5]` from the table. The extra space is now **O(1)** instead of O(n).

> **Note:** This trick works only when dp[i] looks back a fixed small number of cells. If the transition can read any older cell, keep the full array.

## 9. How To Approach Any 1D DP Problem

The same five questions crack almost every 1D DP problem. Here they are with the answers for Fibonacci.

| Step | Question | Fibonacci |
|---|---|---|
| Define the state | What does dp[i] mean? | dp[i] = fib(i) |
| Find the transition | How do earlier cells give dp[i]? | dp[i] = dp[i − 1] + dp[i − 2] |
| Set the base cases | Which cells are known directly? | dp[0] = 0 and dp[1] = 1 |
| Pick the fill order | Which cells must be ready first? | Left to right, i = 2 to n |
| Read the answer | Which cell holds the result? | dp[n] |

The state is the hardest step. A good test is to say it in one plain sentence, such as "dp[i] is the number of ways to reach step i". If you cannot say it clearly, the transition will not come out right.

Then write the plain recursion and add a memo. Turn it into a loop once it works. Shrink the space last, and only if the transition looks back a fixed number of cells.

> 💡 **First decide what dp[i] means.** The transition and the base cases follow from that one sentence.

## 10. Code Implementation

The program below writes the `fib` function three ways. `fibMemo` is top down with a `memo` array. `fibTable` is bottom up with a `dp` array. `fibTwoVars` keeps only `prev2` and `prev1`.

All three return a 64 bit integer. fib(47) is already bigger than the largest 32 bit int, so an `int` result would overflow. The `main` function prints all three answers for n = 5 and n = 50.

C# uses PascalCase names like `FibMemo`. Python uses snake_case names like `fib_memo`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

long long fibMemo(int n, vector<long long>& memo) {
    if (n <= 1) return n;
    if (memo[n] != -1) return memo[n];
    memo[n] = fibMemo(n - 1, memo) + fibMemo(n - 2, memo);
    return memo[n];
}

long long fibTable(int n) {
    if (n <= 1) return n;
    vector<long long> dp(n + 1);
    dp[0] = 0;
    dp[1] = 1;
    for (int i = 2; i <= n; i++) {
        dp[i] = dp[i - 1] + dp[i - 2];
    }
    return dp[n];
}

long long fibTwoVars(int n) {
    if (n <= 1) return n;
    long long prev2 = 0, prev1 = 1;
    for (int i = 2; i <= n; i++) {
        long long curr = prev1 + prev2;
        prev2 = prev1;
        prev1 = curr;
    }
    return prev1;
}

int main() {
    int tests[] = {5, 50};
    for (int n : tests) {
        vector<long long> memo(n + 1, -1);
        cout << fibMemo(n, memo) << " " << fibTable(n) << " " << fibTwoVars(n) << endl;
    }
    return 0;
}

```

**java**

```java
import java.util.Arrays;

public class Main {
    static long fibMemo(int n, long[] memo) {
        if (n <= 1) return n;
        if (memo[n] != -1) return memo[n];
        memo[n] = fibMemo(n - 1, memo) + fibMemo(n - 2, memo);
        return memo[n];
    }

    static long fibTable(int n) {
        if (n <= 1) return n;
        long[] dp = new long[n + 1];
        dp[0] = 0;
        dp[1] = 1;
        for (int i = 2; i <= n; i++) {
            dp[i] = dp[i - 1] + dp[i - 2];
        }
        return dp[n];
    }

    static long fibTwoVars(int n) {
        if (n <= 1) return n;
        long prev2 = 0, prev1 = 1;
        for (int i = 2; i <= n; i++) {
            long curr = prev1 + prev2;
            prev2 = prev1;
            prev1 = curr;
        }
        return prev1;
    }

    public static void main(String[] args) {
        int[] tests = {5, 50};
        for (int n : tests) {
            long[] memo = new long[n + 1];
            Arrays.fill(memo, -1);
            System.out.println(fibMemo(n, memo) + " " + fibTable(n) + " " + fibTwoVars(n));
        }
    }
}

```

**python**

```python
def fib_memo(n, memo):
    if n <= 1:
        return n
    if memo[n] != -1:
        return memo[n]
    memo[n] = fib_memo(n - 1, memo) + fib_memo(n - 2, memo)
    return memo[n]


def fib_table(n):
    if n <= 1:
        return n
    dp = [0] * (n + 1)
    dp[0] = 0
    dp[1] = 1
    for i in range(2, n + 1):
        dp[i] = dp[i - 1] + dp[i - 2]
    return dp[n]


def fib_two_vars(n):
    if n <= 1:
        return n
    prev2, prev1 = 0, 1
    for i in range(2, n + 1):
        curr = prev1 + prev2
        prev2 = prev1
        prev1 = curr
    return prev1


if __name__ == "__main__":
    for n in [5, 50]:
        memo = [-1] * (n + 1)
        print(fib_memo(n, memo), fib_table(n), fib_two_vars(n))

```

**csharp**

```csharp
using System;

public class Program
{
    static long FibMemo(int n, long[] memo)
    {
        if (n <= 1) return n;
        if (memo[n] != -1) return memo[n];
        memo[n] = FibMemo(n - 1, memo) + FibMemo(n - 2, memo);
        return memo[n];
    }

    static long FibTable(int n)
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

    static long FibTwoVars(int n)
    {
        if (n <= 1) return n;
        long prev2 = 0, prev1 = 1;
        for (int i = 2; i <= n; i++)
        {
            long curr = prev1 + prev2;
            prev2 = prev1;
            prev1 = curr;
        }
        return prev1;
    }

    static void Main()
    {
        int[] tests = { 5, 50 };
        foreach (int n in tests)
        {
            long[] memo = new long[n + 1];
            Array.Fill(memo, -1);
            Console.WriteLine(FibMemo(n, memo) + " " + FibTable(n) + " " + FibTwoVars(n));
        }
    }
}

```

**go**

```go
package main

import "fmt"

func fibMemo(n int, memo []int64) int64 {
	if n <= 1 {
		return int64(n)
	}
	if memo[n] != -1 {
		return memo[n]
	}
	memo[n] = fibMemo(n-1, memo) + fibMemo(n-2, memo)
	return memo[n]
}

func fibTable(n int) int64 {
	if n <= 1 {
		return int64(n)
	}
	dp := make([]int64, n+1)
	dp[0] = 0
	dp[1] = 1
	for i := 2; i <= n; i++ {
		dp[i] = dp[i-1] + dp[i-2]
	}
	return dp[n]
}

func fibTwoVars(n int) int64 {
	if n <= 1 {
		return int64(n)
	}
	var prev2, prev1 int64 = 0, 1
	for i := 2; i <= n; i++ {
		curr := prev1 + prev2
		prev2 = prev1
		prev1 = curr
	}
	return prev1
}

func main() {
	tests := []int{5, 50}
	for _, n := range tests {
		memo := make([]int64, n+1)
		for i := range memo {
			memo[i] = -1
		}
		fmt.Println(fibMemo(n, memo), fibTable(n), fibTwoVars(n))
	}
}

```

- The first check in every function returns n when n ≤ 1. That covers the base cases fib(0) = 0 and fib(1) = 1.
- In `fibMemo` the value −1 marks a cell that is not computed yet. The second check returns a saved answer at once. The line after it computes the answer once and stores it in `memo[n]`.
- `main` creates a fresh `memo` of n + 1 cells for each n and passes it in.
- In `fibTable` the loop runs i from 2 to n. When it reaches i, the cells i − 1 and i − 2 are already filled.
- In `fibTwoVars` the line `prev2 = prev1` comes before `prev1 = curr`. Otherwise the old prev1 would be lost.
- The output is 5 5 5 and then 12586269025 three times. The first line matches the dry run, and all three ways agree.

## 11. Time and Space Complexity

All four versions give the same answer. They differ a lot in how much work and memory they use.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive recursion | O(2ⁿ) | O(n) | Each call makes two more. The stack is n deep |
| Top down memo | O(n) | O(n) | Each value computed once. memo plus a stack n deep |
| Bottom up table | O(n) | O(n) | One addition per cell. dp has n + 1 cells |
| Two variables | O(n) | O(1) | Same loop. Only prev2, prev1 and curr are kept |

The naive time is really about 1.618ⁿ, but O(2ⁿ) is the usual upper bound. Either way it grows so fast that n = 50 is out of reach.

Top down and bottom up have the same big O. Top down also uses the call stack, which can hold up to n calls at once. Bottom up and the two variable version use no recursion at all.

## 12. Common Mistakes

These are the slips beginners make most often in their first DP problems.

- **Using 0 as the not computed mark.** fib(0) is 0, so a memo full of zeros cannot tell a real 0 from an empty cell. Fix: fill `memo` with −1 or keep a separate visited array.
- **Forgetting the base cases.** Without `dp[0]` and `dp[1]` the loop reads cells that were never set. The recursion may never stop. Fix: write the base cases first.
- **Making the array one cell too small.** An array of size n has no index n. Fix: create it with size n + 1 when the answer sits in `dp[n]`.
- **Filling cells in the wrong order.** If dp[i] is computed before dp[i − 1], it reads an empty cell. Fix: fill in the order the transition needs. For Fibonacci that is left to right.
- **Overflow with int.** fib(47) does not fit in a 32 bit int. Fix: use `long` in Java and C#, `long long` in C++ or `int64` in Go. Use modulo when the problem asks for it.
- **Shifting two variables in the wrong order.** Writing `prev1 = curr` before `prev2 = prev1` loses the old value. Fix: always move the older variable first.

## 13. When To Use It

Look for these signals in the problem statement.

- It asks for the **number of ways** to do something, the **minimum** or **maximum** cost, or whether something is possible.
- The answer at each position depends on the answers at earlier positions, such as the last one or two steps.
- A plain recursive solution works but is too slow. You can see the same call being made with the same input many times.
- One index is enough to describe each subproblem. It can be position i in an array, step i on a staircase or amount i of money.

![Decision: if the answer is built from smaller answers and the same subproblem repeats, use 1D DP when one index describes a subproblem and 2D DP otherwise](images/dp-1d-introduction/12-when-to-use-5357ef37.png)

*Check both DP conditions, then count the numbers that describe a subproblem.*

### Classic Problems

- Fibonacci Number, LeetCode 509 (the example above)
- Climbing Stairs, LeetCode 70 (count ways with the same transition as Fibonacci)
- Min Cost Climbing Stairs, LeetCode 746 (minimum cost)
- House Robber, LeetCode 198 (take or skip each house)
- Decode Ways, LeetCode 91 (count ways over a string of digits)

## 14. Key Takeaways

- Dynamic programming solves each subproblem once, stores the answer and reuses it.
- It works when subproblems overlap and the big answer can be built from smaller answers.
- In 1D DP one index describes a subproblem, so all answers fit in one array `dp`.
- Top down adds a `memo` array to recursion. Bottom up fills a `dp` table in a loop starting from the base cases.
- Before coding, define what dp[i] means. Then find the transition and the base cases.
- Fibonacci drops from O(2ⁿ) time to O(n). With two variables the space drops to O(1).

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Climbing Stairs](https://leetcode.com/problems/climbing-stairs/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dsa%20Foundation/climbing-stairs.md) |
| 2 | [Min Cost Climbing Stairs](https://leetcode.com/problems/min-cost-climbing-stairs/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/min-cost-climbing-stairs.md) |
| 3 | [House Robber](https://leetcode.com/problems/house-robber/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/house-robber.md) |
| 4 | [House Robber II](https://leetcode.com/problems/house-robber-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/house-robber-ii.md) |
| 5 | [Partition Equal Subset Sum](https://leetcode.com/problems/partition-equal-subset-sum/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/partition-equal-subset-sum.md) |
| 6 | [Target Sum](https://leetcode.com/problems/target-sum/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/target-sum.md) |
| 7 | [Coin Change](https://leetcode.com/problems/coin-change/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/coin-change.md) |
| 8 | [Perfect Squares](https://leetcode.com/problems/perfect-squares/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/perfect-squares.md) |
