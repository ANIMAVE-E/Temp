# What is & How to Do Memoization

> Turn slow recursion into fast top-down DP by caching subproblem results

Source: https://algorithmxlr8.io/dsa-topic/dp-memoization

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dp-memoization-690477e41e1fae68aa8f.mp4)

[![Video lesson](images/dp-memoization/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dp-memoization-690477e41e1fae68aa8f.mp4)

## Introduction

**Memoization** means saving the answer of a function call so that the same call is never worked out twice. You write the normal recursive solution and add a small table that remembers answers.

Think of a maths teacher who is asked 17 × 23 in every class. The first time she works it out on paper and writes 391 in her notebook. After that she just reads it from the notebook.

Plain recursion often solves the same small problem again and again. A memo table stops that, and an exponential solution becomes linear. Memoization is the easiest way into **dynamic programming** (DP). In interviews it is usually the quickest route to a correct DP answer.

By the end of this doc you will be able to take a slow recursive solution and make it fast with memoization.

![fib(5) takes 15 calls with plain recursion and 9 calls with recursion plus a memo](images/dp-memoization/01-overview-fd34d673.png)

*The same recursion with a memo solves each subproblem only once.*

## 1. The Problem It Solves

We will use the **Fibonacci numbers** through the whole doc. They start 0, 1, 1, 2, 3, 5, 8. Each number is the sum of the two before it.

So `fib(0) = 0`, `fib(1) = 1` and `fib(n) = fib(n − 1) + fib(n − 2)` for n ≥ 2. Our job is to find **fib(5)**, which is 5.

### The Naive Way

The definition already calls itself. So the first idea is to copy it straight into code. A function that calls itself is called **recursive**. The program below also counts how many times `fib` is called.

**cpp**

```cpp
#include <iostream>
using namespace std;

int calls = 0;

long long fib(int n) {
    calls++;
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}

int main() {
    cout << "fib(5) = " << fib(5) << endl;
    cout << "calls = " << calls << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static int calls = 0;

    static long fib(int n) {
        calls++;
        if (n <= 1) return n;
        return fib(n - 1) + fib(n - 2);
    }

    public static void main(String[] args) {
        System.out.println("fib(5) = " + fib(5));
        System.out.println("calls = " + calls);
    }
}

```

**python**

```python
calls = 0


def fib(n):
    global calls
    calls += 1
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)


if __name__ == "__main__":
    print("fib(5) =", fib(5))
    print("calls =", calls)

```

**csharp**

```csharp
using System;

class Program
{
    static int calls = 0;

    static long Fib(int n)
    {
        calls++;
        if (n <= 1) return n;
        return Fib(n - 1) + Fib(n - 2);
    }

    static void Main()
    {
        Console.WriteLine("fib(5) = " + Fib(5));
        Console.WriteLine("calls = " + calls);
    }
}

```

**go**

```go
package main

import "fmt"

var calls = 0

func fib(n int) int64 {
	calls++
	if n <= 1 {
		return int64(n)
	}
	return fib(n-1) + fib(n-2)
}

func main() {
	fmt.Println("fib(5) =", fib(5))
	fmt.Println("calls =", calls)
}

```

It prints `fib(5) = 5` and `calls = 15`. The answer is right. But 15 calls is a lot for a number as small as 5.

### Where the Time Goes

Draw every call as a node. Each call to `fib(n)` makes two more calls until it reaches `fib(1)` or `fib(0)`. These two are the **base cases**. They return an answer straight away without calling anything.

![Full call tree of fib(5) with 15 nodes. fib(3) appears twice and fib(2) three times](images/dp-memoization/02-plain-tree-6c329cbf.png)

*Plain recursion for fib(5) makes 15 calls. Red nodes redo work that a blue node already did.*

Now count how often each smaller problem is solved.

| Call | Times computed | Times really needed |
|---|---|---|
| fib(5) | 1 | 1 |
| fib(4) | 1 | 1 |
| fib(3) | 2 | 1 |
| fib(2) | 3 | 1 |
| fib(1) | 5 | 1 |
| fib(0) | 3 | 1 |
| **Total** | **15** | **6** |

### Why the Naive Way Is Slow

A smaller piece of the big problem is called a **subproblem**. For example `fib(3)` is a subproblem of `fib(5)`. When the same subproblem shows up many times we say the problem has **overlapping subproblems**.

The repeats grow very fast. The exact number of calls is 2 × fib(n + 1) − 1. fib(30) needs 2,692,537 calls and fib(40) needs 331,160,281. Each step up in n multiplies the work by about 1.6. This is exponential growth, usually written **O(2ⁿ)**.

## 2. The Core Idea

Look at the table again. Only 6 different calls exist: fib(5) down to fib(0). Everything else is a repeat.

So the fix is simple. The first time we work out a subproblem we write the answer down. Every later call for the same subproblem just reads it back.

The place where answers are written is called the **memo**, like a memo pad. It is a kind of **cache**. A cache is storage that keeps results so they can be reused.

![fib(n) checks if memon is filled. If yes it returns memon. If no it computes fib(n−1) + fib(n−2) and saves it in memon](images/dp-memoization/03-core-idea-251c0e37.png)

*Every call looks in the memo first. It does real work only when the answer is missing.*

Finding the answer already in the memo is a **cache hit**. Not finding it is a **cache miss**. Only a miss does real work.

> 💡 **Before you compute, look it up. After you compute, write it down.** Then each subproblem is solved only once.

### Why It Is Always Correct

`fib(3)` is 2 every single time. Its answer depends only on its input n and nothing else. So a saved answer can never go out of date.

A function like this is called **pure**. The same input always gives the same output. Memoization is safe only for pure functions.

With 6 different subproblems and a little work for each, the time drops from exponential to linear. For fib(40) the memo version makes just 79 calls instead of 331,160,281.

## 3. How It Works

Memoization adds three small things to the plain recursion. We add them one at a time.

### The Memo Table

For Fibonacci the input is a whole number from 0 to n. So the memo can be an array named `memo` with n + 1 cells. Cell `memo[i]` holds the answer for `fib(i)`.

At the start we fill every cell with `-1`. A Fibonacci number is never negative. So `-1` safely means "not computed yet". A special value that marks an empty slot like this is called a **sentinel**.

![memo array for n = 5 with six cells from index 0 to 5, all set to -1](images/dp-memoization/04-memo-empty-2d4c88bb.png)

*Before any call every memo cell holds -1.*

### Check Before You Compute

At the top of `fib(n)`, after the base cases, look at `memo[n]`. If it is not `-1` this is a cache hit. Return it at once.

### Store Before You Return

On a miss, work the answer out as usual with `fib(n − 1) + fib(n − 2)`. Save it in `memo[n]` and then return it. The next call for the same n will find it.

### The Full Recipe

- Write the plain recursion with its base cases.
- Make the memo and fill it with the sentinel.
- After the base cases, return `memo[n]` if it is filled.
- Save the answer in `memo[n]` before you return it.

This style is called **top-down** dynamic programming. You start from the big problem and recursion breaks it into smaller ones.

> **Note:** The base cases come before the memo check. So `fib(1)` and `fib(0)` return straight away. `memo[0]` and `memo[1]` stay `-1` and that is fine, because nobody ever reads them.

## 4. Step by Step Example

Let us run the memo version for `fib(5)`. The memo has 6 cells and all of them start at `-1`. A call always works out its first part `fib(n − 1)` before its second part `fib(n − 2)`.

### Going Down

`fib(5)` finds `memo[5] = -1`. That is a miss, so it calls `fib(4)`. The same happens in `fib(4)` and `fib(3)`. Then `fib(2)` misses and calls the two base cases.

![Chain of calls fib(5) to fib(4) to fib(3) to fib(2), all misses. fib(2) calls the base cases fib(1) and fib(0)](images/dp-memoization/05-going-down-5b2e48fa.png)

*The first branch goes all the way down. Every call is a miss until the base cases.*

### Store fib(2)

`fib(1)` returns 1 and `fib(0)` returns 0. So `fib(2)` = 1 + 0 = 1. We save it in `memo[2]`.

![memo after fib(2): index 2 holds 1. Indices 0 and 1 stay -1 and indices 3 to 5 are still -1](images/dp-memoization/06-store-2-05720094.png)

*fib(2) = 1 is the first answer saved in the memo.*

### Store fib(3)

We are back in `fib(3)`. Its first part `fib(2)` gave 1. Its second part is `fib(1)`, a base case that returns 1. So `fib(3)` = 1 + 1 = 2 and we save it in `memo[3]`.

![memo after fib(3): index 2 holds 1 and index 3 holds 2. Indices 4 and 5 are still -1](images/dp-memoization/07-store-3-1ef861cc.png)

*fib(3) = 2 is saved next.*

### The First Cache Hit

We are back in `fib(4)`. Its first part `fib(3)` gave 2. Now it calls `fib(2)`. This time `memo[2]` is 1 and not -1. That is a cache hit, so it returns 1 without calling anything.

In plain recursion this call would have cost 3 calls. Here it costs 1. So `fib(4)` = 2 + 1 = 3 and we save it in `memo[4]`.

![memo after fib(4): index 2 is read as a cache hit, index 3 holds 2 and index 4 now holds 3](images/dp-memoization/08-store-4-162cb245.png)

*fib(4) reads fib(2) from the memo and saves 3.*

### The Second Cache Hit

We are back in `fib(5)`. Its first part `fib(4)` gave 3. Now it calls `fib(3)`, and `memo[3]` already holds 2. Another hit. In plain recursion this call would have cost 5 calls. Here it costs 1. So `fib(5)` = 3 + 2 = 5 and we save it in `memo[5]`.

![Final memo: index 2 holds 1, index 3 holds 2 and is read as a hit, index 4 holds 3, index 5 holds the answer 5](images/dp-memoization/09-store-5-35d06076.png)

*fib(5) reads fib(3) from the memo. The answer is 5.*

Here is every call in the order it starts.

| Call no. | Call | What happens | Returns |
|---|---|---|---|
| 1 | fib(5) | miss. Calls fib(4) then fib(3). Saves memo[5] = 5 | 5 |
| 2 | fib(4) | miss. Calls fib(3) then fib(2). Saves memo[4] = 3 | 3 |
| 3 | fib(3) | miss. Calls fib(2) then fib(1). Saves memo[3] = 2 | 2 |
| 4 | fib(2) | miss. Calls fib(1) then fib(0). Saves memo[2] = 1 | 1 |
| 5 | fib(1) | base case | 1 |
| 6 | fib(0) | base case | 0 |
| 7 | fib(1) | base case, asked by fib(3) | 1 |
| 8 | fib(2) | cache hit, asked by fib(4) | 1 |
| 9 | fib(3) | cache hit, asked by fib(5) | 2 |

![Call tree of fib(5) with a memo. 9 nodes in total and the calls fib(3) and fib(2) on the right are cache hits](images/dp-memoization/10-memo-tree-041bc274.png)

*With the memo fib(5) makes 9 calls. The two red calls are hits with nothing below them.*

The answer is **fib(5) = 5**, the same as before. This time it took 9 calls instead of 15.

We can count this for any n ≥ 1. The misses are fib(n) down to fib(2), which is n − 1 calls. Each miss makes exactly 2 calls. Add the very first call and you get 2(n − 1) + 1 = **2n − 1** calls. For n = 5 that is 9.

## 5. Code Implementation

`fib(n, memo)` returns the n-th Fibonacci number. The caller creates `memo` once with n + 1 cells set to `-1`. Then the same table is passed to every call. The `main` function runs it for n = 5 and n = 50 and prints both answers.

The answers are stored as 64 bit integers. fib(50) is 12,586,269,025 and that is too big for a 32 bit `int`. C# uses the PascalCase name `Fib`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

long long fib(int n, vector<long long>& memo) {
    if (n <= 1) return n;
    if (memo[n] != -1) return memo[n];
    memo[n] = fib(n - 1, memo) + fib(n - 2, memo);
    return memo[n];
}

int main() {
    int tests[] = {5, 50};
    for (int n : tests) {
        vector<long long> memo(n + 1, -1);
        cout << "fib(" << n << ") = " << fib(n, memo) << endl;
    }
    return 0;
}

```

**java**

```java
import java.util.Arrays;

public class Main {
    static long fib(int n, long[] memo) {
        if (n <= 1) return n;
        if (memo[n] != -1) return memo[n];
        memo[n] = fib(n - 1, memo) + fib(n - 2, memo);
        return memo[n];
    }

    public static void main(String[] args) {
        int[] tests = {5, 50};
        for (int n : tests) {
            long[] memo = new long[n + 1];
            Arrays.fill(memo, -1);
            System.out.println("fib(" + n + ") = " + fib(n, memo));
        }
    }
}

```

**python**

```python
def fib(n, memo):
    if n <= 1:
        return n
    if memo[n] != -1:
        return memo[n]
    memo[n] = fib(n - 1, memo) + fib(n - 2, memo)
    return memo[n]


if __name__ == "__main__":
    for n in [5, 50]:
        memo = [-1] * (n + 1)
        print(f"fib({n}) = {fib(n, memo)}")

```

**csharp**

```csharp
using System;

class Program
{
    static long Fib(int n, long[] memo)
    {
        if (n <= 1) return n;
        if (memo[n] != -1) return memo[n];
        memo[n] = Fib(n - 1, memo) + Fib(n - 2, memo);
        return memo[n];
    }

    static void Main()
    {
        int[] tests = { 5, 50 };
        foreach (int n in tests)
        {
            long[] memo = new long[n + 1];
            Array.Fill(memo, -1);
            Console.WriteLine($"fib({n}) = {Fib(n, memo)}");
        }
    }
}

```

**go**

```go
package main

import "fmt"

func fib(n int, memo []int64) int64 {
	if n <= 1 {
		return int64(n)
	}
	if memo[n] != -1 {
		return memo[n]
	}
	memo[n] = fib(n-1, memo) + fib(n-2, memo)
	return memo[n]
}

func main() {
	tests := []int{5, 50}
	for _, n := range tests {
		memo := make([]int64, n+1)
		for i := range memo {
			memo[i] = -1
		}
		fmt.Printf("fib(%d) = %d\n", n, fib(n, memo))
	}
}

```

It prints `fib(5) = 5` and `fib(50) = 12586269025`.

- The first `if` is the base case. When n is 0 or 1 the answer is n itself.
- The second `if` is the cache check. Any value other than `-1` means this n was solved before, so it is returned at once.
- The line `memo[n] = fib(n - 1, memo) + fib(n - 2, memo)` runs only on a miss. It works out the answer once and saves it.
- The last line returns the saved value. The next call for this n will be a hit.
- In C++ the `&` in `vector<long long>& memo` passes the table by reference. Without it each call would get its own copy and the saved answers would be lost.
- In `main` each test gets a fresh memo of size n + 1 filled with `-1`.

## 6. Choosing the Cache

The memo does not have to be a plain array. The parameters that change from call to call decide its shape. Together they are called the **state**. The state is everything the answer depends on.

![Decision chart: one parameter from 0 to n uses a 1D array, one large parameter uses a hash map, two parameters use a 2D array](images/dp-memoization/11-choose-cache-61a5a4c7.png)

*Pick the memo from the number and the size of the changing parameters.*

| State | Memo | Example |
|---|---|---|
| One number from 0 to n | 1D array `memo[n]` | fib(n), Climbing Stairs |
| Two numbers | 2D array `memo[i][j]` | Unique Paths, Longest Common Subsequence |
| Huge values or few reached states | Hash map from state to answer | Frog Jump with (stone, jump) pairs |

### Two Changing Parameters

In **Unique Paths** you count the ways to walk from the top left to the bottom right of a grid. You may only move right or down. The call `paths(r, c)` depends on both the row and the column. So the memo is a 2D array and `memo[r][c]` holds the answer for that cell.

If you used only `r` as the key, every cell in a row would share one answer. The result would be wrong.

> **Note:** Python can memoize for you. Put `@functools.lru_cache(maxsize=None)` above the function and Python keeps a hash map from arguments to answers. It is still recursion underneath. So very deep calls still hit Python's recursion limit.

## 7. Time and Space Complexity

A memoized solution is easy to measure. Its time is the number of different states × the work done in one state, not counting the recursive calls inside it.

| Approach | Time | Space | Why |
|---|---|---|---|
| Plain recursion | O(2ⁿ) | O(n) | 2 × fib(n + 1) − 1 calls. The call stack is n deep |
| Memoization | O(n) | O(n) | n − 1 misses with O(1) work each. Memo of n + 1 cells and a stack n deep |
| Any memoized DP | states × work per state | states + stack depth | Each state is solved once |

Plain recursion: each call makes two more calls, so the tree has at most about 2ⁿ nodes. The exact count 2 × fib(n + 1) − 1 grows like 1.618ⁿ. Both are exponential.

Memoization: every value from fib(2) to fib(n) is worked out once. All other calls are base cases or hits and cost O(1). That is 2n − 1 calls in total, which is O(n).

Space: the memo array takes n + 1 cells. The **call stack** holds the calls that are still waiting for an answer. It is at most n calls deep, so the total is O(n) + O(n) = O(n).

## 8. Common Mistakes

These are the bugs beginners hit most often with memoization.

- **Checking the memo but never storing.** The code returns `memo[n]` when it is filled, but nothing ever fills it. The run stays exponential. Fix: save the answer in `memo[n]` before every return.
- **A sentinel that can be a real answer.** In a counting problem 0 ways is a real answer. If 0 also means "not computed" then that state is solved again on every visit. Fix: use `-1` or a separate boolean array that marks solved states.
- **A key that misses part of the state.** In a grid problem keyed only by the row, different cells share one answer. Fix: the key must include every parameter that changes between calls.
- **A fresh memo in every call.** Creating the table inside the recursive function throws the saved answers away. Passing a C++ vector by value does the same. Fix: create the memo once outside and pass it by reference.
- **Overflow.** fib(47) is 2,971,215,073 and that does not fit in a 32 bit `int`. Fix: use `long long` in C++ and `long` in Java and C#.
- **Very deep recursion.** For n = 100,000 the call stack can overflow. Python stops at about 1,000 nested calls by default. Fix: raise the limit with `sys.setrecursionlimit` or turn the solution into a bottom-up loop.

## 9. When To Use It

Look for these signals in the problem.

- You can write a recursive solution but it is too slow.
- A small recursion tree drawn by hand shows the same arguments again and again.
- The answer for a state depends only on its parameters. Nothing outside the function changes it.
- The question asks for a count of ways, a minimum or maximum cost, or whether something is possible.
- The number of different states is small enough to keep in memory.

### Memoization or Tabulation

**Tabulation** is the other way to do DP. It fills the same table with loops, starting from the smallest subproblem. It is also called **bottom-up**.

| Point | Memoization (top-down) | Tabulation (bottom-up) |
|---|---|---|
| How it runs | Recursion plus a memo | Loops that fill a table |
| Order of work | Recursion finds it for you | You choose the fill order |
| States solved | Only the ones the answer needs | Every cell in the table |
| Risk | Deep recursion can overflow the stack | No recursion, no stack limit |

Start with memoization when the recursion is easy to see. Switch to tabulation if the recursion gets too deep.

### Classic Problems

- Fibonacci Number, LeetCode 509 (the example above)
- Climbing Stairs, LeetCode 70
- Unique Paths, LeetCode 62 (2D memo)
- Coin Change, LeetCode 322
- Longest Common Subsequence, LeetCode 1143 (2D memo)

## 10. Key Takeaways

- Memoization saves the answer of each call in a memo, so the same subproblem is never solved twice.
- It works when subproblems overlap and the function is pure. The same input must always give the same answer.
- Two small changes turn plain recursion into memoization. Check the memo after the base cases and save the answer before you return.
- For fib(5) the calls drop from 15 to 9. For fib(40) they drop from 331,160,281 to 79. Time goes from exponential to O(n).
- Time is the number of states × the work per state. Space is the memo plus the recursion depth.
- The key must hold every changing parameter, and the sentinel must never be a real answer.
- If the recursion gets too deep, write the same idea as bottom-up tabulation.
