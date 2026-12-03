# Introduction to Dynamic Programming

> Understand overlapping subproblems, optimal substructure, and memoization

Source: https://algorithmxlr8.io/dsa-topic/dynamic-programming-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dynamic-programming-introduction-745c6be04a365b1b7150.mp4)

[![Video lesson](images/dynamic-programming-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dynamic-programming-introduction-745c6be04a365b1b7150.mp4)

## Introduction

**Dynamic programming** (DP) is a way to solve a problem by breaking it into smaller **subproblems**. A subproblem is a smaller version of the same question. DP solves each subproblem only once and saves its answer for later.

Think of a friend who writes 1 + 1 + 1 + 1 + 1 on paper and asks for the total. You count and say 5. Then they add one more + 1 at the end. You say 6 at once because you remember the 5. You did not count again. That memory is the whole idea of DP.

Many interview problems look like they need you to try every possibility. Plain recursion for them takes exponential time. DP brings many of them down to O(n) or O(n²). That is why it is one of the most asked topics in coding interviews.

By the end of this doc you will be able to spot a DP problem and solve it both top down and bottom up.

![fib(5) is broken into subproblems fib(4) and fib(3). Each is solved once and stored in the memo, then reused to get fib(5) = 5](images/dynamic-programming-introduction/01-overview-0a2afecd.png)

*DP breaks a problem down, solves each part once and reuses the stored answers.*

## 1. The Problem It Solves

We will use one problem through the whole doc. The **Fibonacci numbers** start with 0 and 1. Every next number is the sum of the two before it. So the sequence is 0, 1, 1, 2, 3, 5, 8, 13 and so on.

We write fib(n) for the number at position n. So fib(0) = 0 and fib(1) = 1. For n ≥ 2 the rule is fib(n) = fib(n − 1) + fib(n − 2).

### The Naive Way

The rule turns straight into a recursive function. `fib(5)` calls `fib(4)` and `fib(3)`. Then `fib(4)` calls `fib(3)` and `fib(2)`. This goes on until n is 0 or 1.

![Call tree of fib(5) with 15 calls. The second fib(3) and the second and third fib(2) are marked red as repeated work](images/dynamic-programming-introduction/02-naive-tree-1c3dafe3.png)

*fib(5) makes 15 calls. The red calls redo work that was already done.*

Look at the tree. `fib(3)` is solved twice and `fib(2)` is solved three times. Each red node starts its whole subtree of work again.

| Call | Times computed |
|---|---|
| fib(5) | 1 |
| fib(4) | 1 |
| fib(3) | **2** |
| fib(2) | **3** |
| fib(1) | 5 |
| fib(0) | 3 |
| Total | 15 calls |

The answer is fib(5) = 5. It is correct, but there are only 6 different questions here and the code asked them 15 times.

### Why the Naive Way Is Slow

Every call makes two more calls. So the number of calls almost doubles each time n grows by 1. This is **exponential time**, usually written O(2ⁿ). The exact growth is closer to 1.6ⁿ, but it is still exponential.

For fib(50) the naive code makes about **40.7 billion calls**. Yet there are only 51 different questions in there, fib(0) to fib(50). Almost all of the work is repeated.

## 2. The Core Idea

Each different subproblem only needs to be solved once. So the first time we solve `fib(3)` we write its answer down. The next time anyone asks for `fib(3)` we read the answer instead of solving it again.

The place where we keep these answers is called the **memo**, short for memory. It can be a hash map or an array. Entry n holds the answer for `fib(n)`.

![Decision flow: call fib(n). If it is already in memo, return memon. Otherwise compute fib(n − 1) + fib(n − 2), store it in memon and return it](images/dynamic-programming-introduction/03-core-idea-95a143dd.png)

*Check the memo before doing any work. Compute only when the answer is missing.*

> 💡 **Solve each subproblem once, store its answer and reuse it every time it comes back.**

Why is this correct? `fib(3)` always has the same answer no matter who asks for it or when. A stored answer never goes out of date. So reading it gives exactly what a fresh call would return.

Why is it fast? There are only n + 1 different subproblems, from fib(0) to fib(n). Each one is solved once with one addition. So the whole job takes O(n) time instead of O(2ⁿ).

## 3. Two Key Properties

DP works only on problems that have two properties. Check for both before you reach for it.

### Optimal Substructure

A problem has **optimal substructure** when the answer to the big problem can be built from the answers to its smaller subproblems.

For Fibonacci this is the rule fib(n) = fib(n − 1) + fib(n − 2). For a shortest path it means the best route from A to C through B uses the best route from A to B.

### Overlapping Subproblems

A problem has **overlapping subproblems** when the same smaller subproblem is needed again and again. In the fib(5) tree `fib(3)` was needed twice and `fib(2)` three times.

Storing answers only pays off when this happens. If every subproblem is new, a memo just costs memory and saves nothing.

### DP Compared With Other Techniques

Divide and conquer and greedy also break a problem into parts. The difference is how those parts behave.

![Decision flow: if one safe choice per step is enough use greedy. Otherwise if the same subproblems come back use dynamic programming, else divide and conquer](images/dynamic-programming-introduction/04-three-techniques-7ea3f685.png)

*Repeating subproblems point to DP. Independent ones point to divide and conquer.*

| Technique | Subproblems | What it does | Example |
|---|---|---|---|
| Divide and Conquer | Independent, never repeat | Solves each part and combines them | Merge sort |
| Dynamic Programming | Repeat many times | Solves each part once and stores it | Fibonacci, coin change |
| Greedy | One choice per step | Takes the best local choice and never looks back | Activity selection |

> **Note:** Greedy is only correct when the best local choice never hurts later. Coin change with coins 1, 3 and 4 is a case where it fails. For amount 6 greedy takes 4 + 1 + 1, which is 3 coins. DP finds 3 + 3, which is only 2 coins.

## 4. Top Down Memoization

There are two ways to write a DP solution. The first is **top down**, also called **memoization**. You keep the recursive function as it was and add the memo check from the core idea.

It is called top down because it starts from the big question `fib(5)`. It goes down to the smaller ones only when they are needed.

![Call tree of fib(5) with a memo. fib(5), fib(4), fib(3) and fib(2) are computed once. The second fib(3) and fib(2) are read from the memo, giving 9 calls](images/dynamic-programming-introduction/05-memo-tree-873f9afe.png)

*With a memo fib(5) makes 9 calls instead of 15. The grey calls are answered from the memo.*

### Follow the Calls

- `fib(5)` calls `fib(4)`, which calls `fib(3)`. That calls `fib(2)`.
- `fib(2)` calls `fib(1)` and `fib(0)`. These are **base cases**, the smallest inputs whose answer we know without any work. So `memo[2] = 1 + 0 = 1`.
- Back in `fib(3)` the second call is `fib(1) = 1`. So `memo[3] = 1 + 1 = 2`.
- Back in `fib(4)` the second call is `fib(2)`. It is already in the memo and returns 1 at once. So `memo[4] = 2 + 1 = 3`.
- Back in `fib(5)` the second call is `fib(3)`. It is also in the memo and returns 2. So `memo[5] = 3 + 2 = 5`.

Every value from fib(2) to fib(5) was computed only once. In general fib(n) with a memo makes 2n − 1 calls for n ≥ 1. That is O(n).

The price is space. The memo holds up to n values and the recursion goes about n calls deep. Both cost O(n).

## 5. Bottom Up Tabulation

The second way is **bottom up**, also called **tabulation**. There is no recursion at all. You start from the smallest answers and fill a table from left to right. The table is usually an array called `dp`.

By the time you need `dp[i]`, the two cells it depends on are already filled. So every value is ready when it is needed.

### The Four Parts of Every DP

Every bottom up solution is built from the same four parts. Write them down before you write any code.

![Four parts of a DP: state dpi = fib(i), recurrence dpi = dpi−1 + dpi−2, base cases dp0 = 0 and dp1 = 1, order fill i = 2 to n and return dpn](images/dynamic-programming-introduction/06-recipe-72808c40.png)

*State, recurrence, base cases and fill order describe any DP.*

- **State**: what one cell means in plain words. Here `dp[i]` is fib(i).
- **Recurrence**: the formula that builds a cell from smaller cells. Here it is `dp[i] = dp[i − 1] + dp[i − 2]`.
- **Base cases**: the cells the formula cannot fill, so you fill them by hand. Here `dp[0] = 0` and `dp[1] = 1`.
- **Order and answer**: fill the cells so that every cell you read is already done. Here i goes from 2 to n and the answer is `dp[n]`.

> 💡 **Define the state first.** Once you can say what `dp[i]` means in one sentence, the recurrence and base cases usually follow.

| Approach | Style | Which subproblems | Extra memory |
|---|---|---|---|
| Top down (memoization) | Recursion with a memo | Only the ones it needs | Memo and call stack |
| Bottom up (tabulation) | Loop over a table | Every cell in order | Table only |

## 6. Step by Step Example

Let us fill the table for `n = 6`. The table needs n + 1 = 7 cells, from `dp[0]` to `dp[6]`.

### Fill the Base Cases

Set `dp[0] = 0` and `dp[1] = 1`. The other cells are still empty.

![Array dp of 7 cells. dp0 = 0 and dp1 = 1 are filled as base cases and dp2 to dp6 are empty](images/dynamic-programming-introduction/07-tab-base-1f85f1af.png)

*Only the two base cases are known at the start.*

### Fill dp[2]

Now i = 2. Read the two cells to its left. `dp[2] = dp[1] + dp[0] = 1 + 0 = 1`.

![dp0 and dp1 are read and dp2 is filled with 1 + 0 = 1](images/dynamic-programming-introduction/08-tab-dp2-b6626de9.png)

*dp[2] is built from the two base cases.*

### Fill dp[3]

Now i = 3. `dp[3] = dp[2] + dp[1] = 1 + 1 = 2`. The cell `dp[2]` was filled one step ago, so it is ready.

![dp1 and dp2 are read and dp3 is filled with 1 + 1 = 2](images/dynamic-programming-introduction/09-tab-dp3-6373bc8b.png)

*Each new cell reads the two cells just before it.*

### Fill the Rest

The loop goes on the same way. `dp[4] = 2 + 1 = 3` and `dp[5] = 3 + 2 = 5`. Finally `dp[6] = dp[5] + dp[4] = 5 + 3 = 8`.

![Full table 0, 1, 1, 2, 3, 5, 8. dp4 and dp5 are read to fill dp6 = 5 + 3 = 8, the answer](images/dynamic-programming-introduction/10-tab-final-528d557a.png)

*The last cell dp[6] = 8 is the answer.*

| i | Reads | Formula | dp[i] |
|---|---|---|---|
| 0 | none | base case | 0 |
| 1 | none | base case | 1 |
| 2 | dp[1], dp[0] | 1 + 0 | 1 |
| 3 | dp[2], dp[1] | 1 + 1 | 2 |
| 4 | dp[3], dp[2] | 2 + 1 | 3 |
| 5 | dp[4], dp[3] | 3 + 2 | 5 |
| 6 | dp[5], dp[4] | 5 + 3 | **8** |

The answer is **dp[6] = 8**. The loop ran 5 times, once for each i from 2 to 6. That is n − 1 additions, so the time is O(n).

## 7. Space Optimisation

Look at the table again. To fill `dp[i]` we only read the two cells just before it. Every older cell is never read again.

So we do not need the whole array. Two variables are enough. `a` holds fib(i − 2) and `b` holds fib(i − 1).

### Roll the Two Variables

- Compute the next value with `temp = a + b`.
- Shift forward. First `a = b`, then `b = temp`.
- After the last step `b` holds fib(n).

![At i = 4, fib(0) and fib(1) are forgotten. a points to fib(2) = 1, b to fib(3) = 2 and temp is fib(4) = 3](images/dynamic-programming-introduction/11-space-window-b3967d86.png)

*At i = 4 only fib(2) and fib(3) are kept. Older values are forgotten.*

| i | a before | b before | temp = a + b | a after | b after |
|---|---|---|---|---|---|
| 2 | 0 | 1 | 1 | 1 | 1 |
| 3 | 1 | 1 | 2 | 1 | 2 |
| 4 | 1 | 2 | 3 | 2 | 3 |
| 5 | 2 | 3 | 5 | 3 | 5 |
| 6 | 3 | 5 | 8 | 5 | **8** |

`b` ends at **8**, the same answer as the table. Time stays O(n) but extra space drops to O(1).

> **Note:** The order of the shift matters. If you write `b = temp` before `a = b`, then `a` gets the new value and every later sum is wrong.

## 8. Code Implementation

The program below has all four versions side by side. `fibNaive` is the plain recursion and `fibMemo` is top down with a hash map called `memo`. `fibTab` is bottom up with the `dp` array. `fibSpace` keeps only `a` and `b`.

C# uses PascalCase names and Python uses snake_case names. Every version returns a 64 bit integer because fib(47) is already too big for a 32 bit int.

**cpp**

```cpp
#include <iostream>
#include <unordered_map>
#include <vector>
using namespace std;

long long fibNaive(int n) {
    if (n <= 1) {
        return n;
    }
    return fibNaive(n - 1) + fibNaive(n - 2);
}

long long fibMemo(int n, unordered_map<int, long long>& memo) {
    if (memo.count(n)) {
        return memo[n];
    }
    if (n <= 1) {
        return n;
    }
    long long result = fibMemo(n - 1, memo) + fibMemo(n - 2, memo);
    memo[n] = result;
    return result;
}

long long fibTab(int n) {
    if (n <= 1) {
        return n;
    }
    vector<long long> dp(n + 1, 0);
    dp[1] = 1;
    for (int i = 2; i <= n; i++) {
        dp[i] = dp[i - 1] + dp[i - 2];
    }
    return dp[n];
}

long long fibSpace(int n) {
    if (n <= 1) {
        return n;
    }
    long long a = 0, b = 1;
    for (int i = 2; i <= n; i++) {
        long long temp = a + b;
        a = b;
        b = temp;
    }
    return b;
}

int main() {
    unordered_map<int, long long> memo;
    cout << fibNaive(5) << endl;
    cout << fibMemo(5, memo) << endl;
    cout << fibTab(6) << endl;
    cout << fibSpace(6) << endl;
    cout << fibSpace(50) << endl;
    return 0;
}

```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    static long fibNaive(int n) {
        if (n <= 1) {
            return n;
        }
        return fibNaive(n - 1) + fibNaive(n - 2);
    }

    static long fibMemo(int n, Map<Integer, Long> memo) {
        if (memo.containsKey(n)) {
            return memo.get(n);
        }
        if (n <= 1) {
            return n;
        }
        long result = fibMemo(n - 1, memo) + fibMemo(n - 2, memo);
        memo.put(n, result);
        return result;
    }

    static long fibTab(int n) {
        if (n <= 1) {
            return n;
        }
        long[] dp = new long[n + 1];
        dp[1] = 1;
        for (int i = 2; i <= n; i++) {
            dp[i] = dp[i - 1] + dp[i - 2];
        }
        return dp[n];
    }

    static long fibSpace(int n) {
        if (n <= 1) {
            return n;
        }
        long a = 0, b = 1;
        for (int i = 2; i <= n; i++) {
            long temp = a + b;
            a = b;
            b = temp;
        }
        return b;
    }

    public static void main(String[] args) {
        Map<Integer, Long> memo = new HashMap<>();
        System.out.println(fibNaive(5));
        System.out.println(fibMemo(5, memo));
        System.out.println(fibTab(6));
        System.out.println(fibSpace(6));
        System.out.println(fibSpace(50));
    }
}

```

**python**

```python
def fib_naive(n):
    if n <= 1:
        return n
    return fib_naive(n - 1) + fib_naive(n - 2)


def fib_memo(n, memo):
    if n in memo:
        return memo[n]
    if n <= 1:
        return n
    result = fib_memo(n - 1, memo) + fib_memo(n - 2, memo)
    memo[n] = result
    return result


def fib_tab(n):
    if n <= 1:
        return n
    dp = [0] * (n + 1)
    dp[1] = 1
    for i in range(2, n + 1):
        dp[i] = dp[i - 1] + dp[i - 2]
    return dp[n]


def fib_space(n):
    if n <= 1:
        return n
    a, b = 0, 1
    for _ in range(2, n + 1):
        temp = a + b
        a = b
        b = temp
    return b


if __name__ == "__main__":
    memo = {}
    print(fib_naive(5))
    print(fib_memo(5, memo))
    print(fib_tab(6))
    print(fib_space(6))
    print(fib_space(50))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static long FibNaive(int n)
    {
        if (n <= 1)
        {
            return n;
        }
        return FibNaive(n - 1) + FibNaive(n - 2);
    }

    static long FibMemo(int n, Dictionary<int, long> memo)
    {
        if (memo.ContainsKey(n))
        {
            return memo[n];
        }
        if (n <= 1)
        {
            return n;
        }
        long result = FibMemo(n - 1, memo) + FibMemo(n - 2, memo);
        memo[n] = result;
        return result;
    }

    static long FibTab(int n)
    {
        if (n <= 1)
        {
            return n;
        }
        long[] dp = new long[n + 1];
        dp[1] = 1;
        for (int i = 2; i <= n; i++)
        {
            dp[i] = dp[i - 1] + dp[i - 2];
        }
        return dp[n];
    }

    static long FibSpace(int n)
    {
        if (n <= 1)
        {
            return n;
        }
        long a = 0, b = 1;
        for (int i = 2; i <= n; i++)
        {
            long temp = a + b;
            a = b;
            b = temp;
        }
        return b;
    }

    static void Main()
    {
        Dictionary<int, long> memo = new Dictionary<int, long>();
        Console.WriteLine(FibNaive(5));
        Console.WriteLine(FibMemo(5, memo));
        Console.WriteLine(FibTab(6));
        Console.WriteLine(FibSpace(6));
        Console.WriteLine(FibSpace(50));
    }
}

```

**go**

```go
package main

import "fmt"

func fibNaive(n int) int64 {
	if n <= 1 {
		return int64(n)
	}
	return fibNaive(n-1) + fibNaive(n-2)
}

func fibMemo(n int, memo map[int]int64) int64 {
	if value, ok := memo[n]; ok {
		return value
	}
	if n <= 1 {
		return int64(n)
	}
	result := fibMemo(n-1, memo) + fibMemo(n-2, memo)
	memo[n] = result
	return result
}

func fibTab(n int) int64 {
	if n <= 1 {
		return int64(n)
	}
	dp := make([]int64, n+1)
	dp[1] = 1
	for i := 2; i <= n; i++ {
		dp[i] = dp[i-1] + dp[i-2]
	}
	return dp[n]
}

func fibSpace(n int) int64 {
	if n <= 1 {
		return int64(n)
	}
	var a, b int64 = 0, 1
	for i := 2; i <= n; i++ {
		temp := a + b
		a = b
		b = temp
	}
	return b
}

func main() {
	memo := make(map[int]int64)
	fmt.Println(fibNaive(5))
	fmt.Println(fibMemo(5, memo))
	fmt.Println(fibTab(6))
	fmt.Println(fibSpace(6))
	fmt.Println(fibSpace(50))
}

```

- Every version starts with the base cases. When n ≤ 1 the answer is n itself, so fib(0) = 0 and fib(1) = 1.
- In `fibMemo` the memo check comes first. A hit returns the stored value with no new calls. A miss computes the sum, stores it in `memo[n]` and returns it.
- `fibTab` makes an array of n + 1 cells and sets `dp[1] = 1`. The cell `dp[0]` is already 0. The loop fills i = 2 to n with `dp[i] = dp[i − 1] + dp[i − 2]`.
- `fibSpace` starts with `a = 0` and `b = 1`. Each loop step computes `temp` and then shifts both variables one place forward.
- `main` prints 5 and 5 for fib(5) from the two recursive versions. It prints 8 and 8 for fib(6) from the two loop versions. These match the call trees and the dry run.
- The last line prints fib(50) = 12586269025 from `fibSpace` in 49 loop steps. The naive version would need about 40.7 billion calls for the same answer.

## 9. Time and Space Complexity

Any DP costs **number of states × work per state**. Fibonacci has n + 1 states and each needs one addition. So it is O(n).

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive recursion | O(2ⁿ) | O(n) | Two calls per call, stack n deep |
| Memoization | O(n) | O(n) | Each fib(i) computed once, memo plus stack |
| Tabulation | O(n) | O(n) | One loop over an array of n + 1 cells |
| Space optimised | O(n) | O(1) | One loop with two variables |

The naive version uses O(n) space even without a memo. The deepest chain of calls goes from fib(n) down to fib(1). Each waiting call sits on the stack until its children return.

Memoization and tabulation have the same Big O. Tabulation is usually a little faster in practice because it has no function call overhead. It also cannot hit a stack overflow for a large n.

## 10. Common Mistakes

These are the bugs beginners hit most often in DP.

- **Forgetting to store the answer.** Checking the memo but never writing to it gives back the slow O(2ⁿ) code. Fix: store the result right before you return it.
- **Checking the memo too late.** If the lookup comes after the recursive calls, the repeated work still happens. Fix: make the memo check the first thing the function does.
- **Wrong or missing base cases.** Without `n ≤ 1` the recursion never stops. If `dp[1]` is left at 0, every cell becomes 0. Fix: fill by hand every cell the formula cannot fill.
- **Integer overflow.** fib(47) is 2971215073, which is bigger than a 32 bit int can hold. Fix: use `long long` in C++, `long` in Java and C#, or `int64` in Go. Many problems instead ask for the answer modulo 10⁹ + 7.
- **Table of the wrong size.** The array needs n + 1 cells to hold `dp[n]`. Fix: allocate n + 1 cells and return early for n ≤ 1 before you write `dp[1]`.
- **Filling cells in the wrong order.** A cell that reads a neighbour which is not filled yet reads 0 and gives a wrong answer. Fix: pick an order where every cell you read is already done.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for the **number of ways** to do something. Or it asks for the **minimum** or **maximum** cost, length or value.
- Each step is a choice, and every choice leaves a smaller version of the same problem.
- A plain recursive solution works but is too slow because the same arguments keep coming back.
- It says **longest**, **shortest** or **can you reach** about a sequence, a grid or a string.

![Decision flow: if smaller answers can build the big answer and the same smaller inputs repeat, use dynamic programming. If they do not repeat use divide and conquer](images/dynamic-programming-introduction/12-when-to-use-ec92b1f0.png)

*First check for a recurrence, then check whether the subproblems repeat.*

### Classic Problems

- Fibonacci Number, LeetCode 509 (the example above)
- Climbing Stairs, LeetCode 70 (the same recurrence as Fibonacci)
- House Robber, LeetCode 198 (1D DP with a take or skip choice)
- Coin Change, LeetCode 322 (fewest coins for an amount)
- Longest Common Subsequence, LeetCode 1143 (2D DP on two strings)

### Common DP Patterns

The next docs cover the main families of DP one by one. They differ mostly in what the state looks like.

| Pattern | State looks like | Example problem |
|---|---|---|
| 1D DP | `dp[i]` over one index | House Robber |
| 2D or grid DP | `dp[r][c]` over a grid | Unique Paths |
| String DP | `dp[i][j]` over two prefixes | Edit Distance |
| Tree or graph DP | One value per node | House Robber III |
| Bitmask DP | A set of items stored as bits | Travelling Salesman |
| Digit DP | Digit position and a tight flag | Count numbers with a digit rule |
| State machine DP | Day and current state | Stock with cooldown |

## 12. Key Takeaways

- Dynamic programming solves each subproblem once, stores its answer and reuses it.
- It needs two properties. Optimal substructure means the answer is built from smaller answers. Overlapping subproblems means the same smaller answers are needed many times.
- Top down (memoization) is recursion plus a memo. Bottom up (tabulation) fills a table with a loop, starting from the base cases.
- Every DP has four parts: the state, the recurrence, the base cases and the fill order.
- Fibonacci drops from O(2ⁿ) to O(n) time with DP. Keeping only the last two values also drops the space to O(1).
- The cost of any DP is the number of states × the work per state.
