# Introduction to Recursion

*Recursion & Backtracking › Recursion*

Source: https://algorithmxlr8.io/dsa-topic/recursion-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/recursion-introduction-c0a04539de1add6cc8e5.mp4)

[![Video lesson](images/recursion-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/recursion-introduction-c0a04539de1add6cc8e5.mp4)

## Introduction

**Recursion** is when a function solves a problem by calling itself on a smaller version of the same problem. It keeps doing this until the problem is so small that the answer is obvious.

Think of a long queue at a ticket counter. You want to know your position but you cannot see the front. So you ask the person ahead of you. They ask the person ahead of them, and this goes on until the first person says "I am number 1". Then each person adds one and passes the answer back.

Recursion is the base of tree and graph traversal (DFS) and backtracking. Divide and conquer and dynamic programming are built on it too. Interviewers use it everywhere, so a clear picture of how it runs is worth a lot.

By the end you will be able to write a recursive function, trace it by hand on the call stack and tell when it needs memoization.

![factorial(4) becomes 4 × factorial(3). That becomes 3 × factorial(2) and then 2 × factorial(1). factorial(1) = 1 is the base case](images/recursion-introduction/01-overview-b4db143e.png)

*Each call asks for a smaller copy of the same problem until the base case stops it.*

## 1. The Problem It Solves

Many problems are built from smaller copies of themselves. Take the **factorial** of a number. 4! means 4 × 3 × 2 × 1 = 24.

Look closely and you can see that 4! = 4 × 3!. The answer for 4 hides the answer for 3 inside it. The sum of `[1, 2, 3, 4, 5]` works the same way. It is 1 plus the sum of `[2, 3, 4, 5]`.

### The Naive Way

For factorial a simple loop is enough. Multiply 1 × 2 × 3 × 4 and you get 24. Loops are fine as long as the work goes in a straight line.

Now try a different task. Print every **binary string** of length n, which means every string made of 0s and 1s. For n = 2 that is 00, 01, 10 and 11. With loops you write one loop for the first digit and a nested loop inside it for the second digit.

![A tree that picks 0 or 1 for the first digit and then 0 or 1 for the second, giving 00, 01, 10 and 11](images/recursion-introduction/02-loops-break-aef0d3f0.png)

*Each new digit is one more level of choices. With loops it is one more nested loop.*

### Why the Naive Way Breaks

For n = 3 you need 3 nested loops. For n = 10 you need 10. But n is only known when the program runs. So you cannot write the right number of loops in advance.

The same thing happens with trees, nested folders and every "try all choices" problem. Each step branches into smaller copies of the same problem. A loop can still do it, but only if you manage a stack of pending work by hand. That code is long and easy to get wrong.

## 2. The Core Idea

Recursion lets a function hand the smaller copy back to itself. Every recursive function has two parts.

- **Base case**: the input is so small that the answer is known directly. For factorial it is `factorial(1) = 1`. Here the function stops calling itself.
- **Recursive case**: the function calls itself on a smaller input and uses that answer to build its own. For factorial it is `factorial(n) = n × factorial(n − 1)`.

The trick is to **trust the smaller call**. When you write `factorial(4)` you do not trace every step in your head. You assume `factorial(3)` already returns the right answer, which is 6. Then you only do one step of work: 4 × 6 = 24.

This trust is often called the **leap of faith**.

![To get factorial(4), trust that factorial(3) gives 6, then do one step of work: 4 × 6 = 24](images/recursion-introduction/03-core-idea-91980ce4.png)

*Trust the smaller call, then do one step of work on top of it.*

> 💡 **Solve the smallest case directly. For every other case, trust the call on a smaller input and do one step of work on top of it.**

### Why It Always Works

Each call works on a smaller input than the one before. So the calls must reach the base case after a limited number of steps.

The base case is correct on its own. Each level then builds a correct answer from a correct smaller answer. So the answer at the top is correct too. This is the same reasoning as proof by induction in maths.

It also gives three rules that every recursive function must follow.

- It has a base case that returns without calling itself.
- Every call moves the input closer to the base case.
- It calls itself on a smaller version of the same problem.

> **Note:** If the input does not shrink, the base case is never reached. The calls pile up until the program crashes. Always ask what guarantees that the base case is reached.

## 3. How It Works

To see what really happens we need the **call stack**. It is the area of memory where the computer keeps one record for every function call that has started but not finished.

That record is called a **stack frame**. It holds the input and local variables of the call. It also remembers the line to go back to when the call ends.

### The Two Phases

- **Winding**: each call pushes a new frame on top of the stack and waits. This goes on until a call reaches the base case.
- **Unwinding**: the base case returns. Its frame is removed and the frame below gets the value. That frame finishes its own work and returns too. This repeats down to the first call.

Only the frame on top runs. Every frame below it is paused at the line where it made the call.

### The Recursion Template

Almost every recursive function follows the same three steps. Find these three pieces before you write any code.

![Decision chart: if the input is a base case return the direct answer, otherwise call itself on a smaller input, combine that answer with this input and return it](images/recursion-introduction/04-template-e0ffd45a.png)

*The three steps of every recursive function.*

- **Base case**: if the input is small enough, return the direct answer.
- **Shrink and recurse**: call the same function on a smaller input.
- **Combine**: use the smaller answer to build the answer for the current input.

Here is `arraySum` written with this template. `arraySum(arr, i)` returns the sum from `arr[i]` to the end of the array.

The base case is when `i` reaches the end of the array. Nothing is left there, so the sum is 0. The recursive case is `arr[i] + arraySum(arr, i + 1)`.

With `arr = [1, 2, 3, 4, 5]` the calls go down from i = 0 to i = 5. The answers then come back up in this order.

| Call | arr[i] | Returns |
|---|---|---|
| arraySum(arr, 5) | none, end of array | 0 (base case) |
| arraySum(arr, 4) | 5 | 5 + 0 = 5 |
| arraySum(arr, 3) | 4 | 4 + 5 = 9 |
| arraySum(arr, 2) | 3 | 3 + 9 = 12 |
| arraySum(arr, 1) | 2 | 2 + 12 = 14 |
| arraySum(arr, 0) | 1 | **1 + 14 = 15** |

So `arraySum(arr, 0)` returns **15**.

## 4. Step by Step Example

Let us trace `factorial(4)` frame by frame. The function has two lines. If `n` is 1 or less it returns 1. Otherwise it returns `n * factorial(n - 1)`.

### Going Down

`factorial(4)` is not a base case. It needs `factorial(3)`, so it pauses and calls it. `factorial(3)` pauses and calls `factorial(2)`. Then `factorial(2)` pauses and calls `factorial(1)`.

`factorial(1)` is the base case. At this moment four factorial frames sit on the stack above `main`.

![Call stack at its deepest. factorial(1) runs on top. Below it factorial(2), factorial(3) and factorial(4) wait. main is at the bottom](images/recursion-introduction/05-call-stack-7744a847.png)

*At the deepest point four frames are on the stack and only the top one runs.*

### Coming Back Up

`factorial(1)` returns 1 and its frame is removed. `factorial(2)` wakes up and computes 2 × 1 = 2. Then `factorial(3)` computes 3 × 2 = 6. Finally `factorial(4)` computes 4 × 6 = 24.

![factorial(1) returns 1 and factorial(2) gives 2 × 1 = 2. factorial(3) gives 3 × 2 = 6. factorial(4) gives 4 × 6 = 24](images/recursion-introduction/06-unwinding-e4f3d346.png)

*On the way back up each frame does one multiplication.*

| Step | Running call | Stack (top first) | What happens | Returns |
|---|---|---|---|---|
| 1 | factorial(4) | f(4) | 4 is not a base case, calls factorial(3) | waits |
| 2 | factorial(3) | f(3), f(4) | calls factorial(2) | waits |
| 3 | factorial(2) | f(2), f(3), f(4) | calls factorial(1) | waits |
| 4 | factorial(1) | f(1), f(2), f(3), f(4) | base case | 1 |
| 5 | factorial(2) | f(2), f(3), f(4) | 2 × 1 | 2 |
| 6 | factorial(3) | f(3), f(4) | 3 × 2 | 6 |
| 7 | factorial(4) | f(4) | 4 × 6 | **24** |

The answer is **24**, which is 4 × 3 × 2 × 1. All the multiplying happens on the way back up, not on the way down.

The stack was 4 frames deep at most. For `factorial(n)` it is n frames deep, so the extra memory is O(n).

## 5. Recursion Tree

`factorial` calls itself once per call, so its calls form a straight line. Some functions call themselves more than once. Then the calls form a **recursion tree**. Each node is one call and its children are the calls it makes.

The classic example is the **Fibonacci** numbers 0, 1, 1, 2, 3, 5, 8 and so on. Each number is the sum of the two before it. So `fib(n) = fib(n − 1) + fib(n − 2)` with the base cases `fib(0) = 0` and `fib(1) = 1`.

![Recursion tree of fib(4): fib(4) calls fib(3) and fib(2). fib(3) calls fib(2) and fib(1). Both fib(2) nodes call fib(1) and fib(0). The two fib(2) nodes are red](images/recursion-introduction/07-fib-tree-67494edc.png)

*The tree for fib(4) has 9 calls. fib(2) is solved twice.*

### Walking Through the Calls

- `fib(4)` is not a base case. It calls `fib(3)` first and will call `fib(2)` later.
- `fib(3)` calls `fib(2)`. That `fib(2)` calls `fib(1)` and `fib(0)`, which return 1 and 0. So this `fib(2)` returns 1.
- `fib(3)` now calls `fib(1)`, which returns 1. So `fib(3)` = 1 + 1 = 2.
- Back in `fib(4)` the second call `fib(2)` starts. It repeats the same work from scratch and returns 1.
- `fib(4)` = 2 + 1 = **3**.

| Call | Times computed |
|---|---|
| fib(4) | 1 |
| fib(3) | 1 |
| fib(2) | 2 |
| fib(1) | 3 |
| fib(0) | 2 |
| **Total** | **9** |

That is 9 calls to find one small number. `fib(2)` was solved twice from scratch. When the same smaller problem is solved again and again we call them **overlapping subproblems**.

The repeats grow very fast. `fib(30)` makes 2,692,537 calls. Each level of the tree can double the number of calls, so the time is exponential.

We usually write it as O(2ⁿ). The real growth is about 1.6ⁿ, and O(2ⁿ) is the simple upper bound.

> 💡 **Repeated nodes in a recursion tree mean wasted work.** Memoization in section 7 removes them.

## 6. Types of Recursion

Recursive functions are grouped by how they call themselves.

![Four types of recursion. Linear makes one call, like factorial. Tree makes two or more calls, like fib. Tail makes the call as the last step, like factorialTail. Indirect means A calls B calls A, like isEven and isOdd](images/recursion-introduction/08-types-66311635.png)

*The four types and one example of each.*

- **Linear recursion**: each call makes at most one recursive call. `factorial`, `arraySum`, `binarySearch` and `power` are linear.
- **Tree recursion**: a call makes two or more recursive calls, so the calls branch like a tree. `fib` is the example here. Merge sort is another.
- **Tail recursion**: the recursive call is the very last thing the function does. Nothing is left to compute after it returns.
- **Indirect recursion**: function A calls B and B calls A. For example `isEven(n)` calls `isOdd(n − 1)` and that calls `isEven(n − 2)`.

### Halving the Input

A linear recursion does not have to shrink by one. `binarySearch` looks at the middle of a sorted range and drops the half that cannot hold the target.

Search for 8 in `[2, 4, 6, 8, 10, 12]`. The range starts as `lo = 0` and `hi = 5`.

| Call (lo, hi) | mid | arr[mid] | Action |
|---|---|---|---|
| (0, 5) | 2 | 6 | 6 < 8, search right half |
| (3, 5) | 4 | 10 | 10 > 8, search left half |
| (3, 3) | 3 | 8 | found, return 3 |

The answer is index **3** after only 3 calls.

`power(2, 10)` uses the same halving idea. If the exponent is even it finds half the power once and squares it. If the exponent is odd it takes one 2 out and makes the exponent even.

The exponent goes 10 → 5 → 4 → 2 → 1 → 0. That is only 6 calls. On the way back the values are 1, 2, 4, 16, 32 and finally **1024**.

### Tail Recursion

Look at `return n * factorial(n - 1)`. After the call returns there is still a multiplication left. So every frame must stay on the stack and wait. That makes `factorial` a **non tail** recursion.

`factorialTail` carries the answer forward instead. It takes an extra parameter `acc` called the **accumulator**. It holds the product so far and starts at 1.

![factorialTail(4, 1) calls factorialTail(3, 4) and then factorialTail(2, 12). That calls factorialTail(1, 24), which returns 24](images/recursion-introduction/09-tail-trace-bab94394.png)

*The product moves forward in acc, so nothing waits on the way back.*

| Call | n | acc | Next step |
|---|---|---|---|
| factorialTail(4, 1) | 4 | 1 | call factorialTail(3, 4 × 1 = 4) |
| factorialTail(3, 4) | 3 | 4 | call factorialTail(2, 3 × 4 = 12) |
| factorialTail(2, 12) | 2 | 12 | call factorialTail(1, 2 × 12 = 24) |
| factorialTail(1, 24) | 1 | 24 | base case, return **24** |

The last call returns 24 and every caller just passes it up. No frame has any work left. A compiler can notice this and reuse one frame instead of stacking new ones.

This is called **tail call optimisation**. It turns the recursion into a loop with O(1) stack space.

> **Note:** Only some languages do this. GCC and Clang often do it for C++ with the -O2 flag, but the C++ standard does not promise it. Java, Python, C# and Go do not promise it either. So count tail recursion as O(n) stack space unless you have checked.

## 7. Memoization

**Memoization** means saving the answer of each subproblem the first time you solve it. When the same call comes again you return the saved answer instead of solving it again.

Recursion with memoization is also called **top down dynamic programming**.

`fibMemo(n, dp)` uses an array `dp` of size n + 1 filled with −1. The value −1 means "not solved yet". Fibonacci numbers are never negative, so −1 is a safe marker.

- If `n` is 0 or 1, return `n`. This is the base case.
- If `dp[n]` is not −1, return `dp[n]`. It was solved before.
- Otherwise compute `fibMemo(n - 1, dp) + fibMemo(n - 2, dp)`. Store it in `dp[n]` and return it.

### Tracing fib(4) With Memoization

The left side runs as before. `fib(3)` solves `fib(2)` and stores `dp[2] = 1`. Then it stores `dp[3] = 2`.

Now `fib(4)` asks for `fib(2)` the second time. The answer is already in `dp[2]`. It is read in O(1) and that whole branch is skipped.

![fib(4) with memoization: the left side computes fib(3) and fib(2) as before, and the second fib(2) is read from dp without any further calls](images/recursion-introduction/10-memo-tree-2e46010f.png)

*The second fib(2) is read from dp, so its branch disappears.*

| n | Calls without memo | Calls with memo |
|---|---|---|
| 4 | 9 | 7 |
| 30 | 2,692,537 | 59 |

With memoization each value from 2 to n is computed once. That gives O(n) time instead of O(2ⁿ).

A hash map works too. In C++ that is `unordered_map`, in Java `HashMap` and in Python a `dict`. A map is handy when the inputs are large, negative or not numbers. An array is faster when the inputs are small whole numbers like here.

> 💡 **Memoization helps only when subproblems repeat.** `factorial` never repeats a call, so a memo would only add memory.

## 8. Code Implementation

The program below puts every function from this doc together. `factorial` and `factorialTail` both return n!. `arraySum` adds `arr[i]` up to the end of the array. `binarySearch` returns the index of the target or −1.

`power` returns `base` raised to `exp`. `fib` is the plain tree recursion and `fibMemo` is the memoized version. The `main` function runs every example from this doc and prints the results.

C# uses PascalCase names and calls the base `baseValue`, because `base` is a keyword in C#. Python uses snake_case names. It calls the sorted list `sorted_nums`, because `sorted` is a built in function there.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int factorial(int n) {
    if (n <= 1) return 1;
    return n * factorial(n - 1);
}

long long factorialTail(int n, long long acc) {
    if (n <= 1) return acc;
    return factorialTail(n - 1, n * acc);
}

int arraySum(vector<int>& arr, int i) {
    if (i == (int)arr.size()) return 0;
    int smallerAnswer = arraySum(arr, i + 1);
    return arr[i] + smallerAnswer;
}

int binarySearch(vector<int>& arr, int target, int lo, int hi) {
    if (lo > hi) return -1;
    int mid = lo + (hi - lo) / 2;
    if (arr[mid] == target) return mid;
    if (arr[mid] < target) return binarySearch(arr, target, mid + 1, hi);
    return binarySearch(arr, target, lo, mid - 1);
}

long long power(long long base, int exp) {
    if (exp == 0) return 1;
    if (exp % 2 == 0) {
        long long half = power(base, exp / 2);
        return half * half;
    }
    return base * power(base, exp - 1);
}

int fib(int n) {
    if (n <= 1) return n;
    int first = fib(n - 1);
    int second = fib(n - 2);
    return first + second;
}

int fibMemo(int n, vector<int>& dp) {
    if (n <= 1) return n;
    if (dp[n] != -1) return dp[n];
    dp[n] = fibMemo(n - 1, dp) + fibMemo(n - 2, dp);
    return dp[n];
}

int main() {
    vector<int> nums = {1, 2, 3, 4, 5};
    vector<int> sorted = {2, 4, 6, 8, 10, 12};
    cout << "factorial(4) = " << factorial(4) << endl;
    cout << "factorialTail(4, 1) = " << factorialTail(4, 1) << endl;
    cout << "arraySum = " << arraySum(nums, 0) << endl;
    cout << "binarySearch for 8 = " << binarySearch(sorted, 8, 0, (int)sorted.size() - 1) << endl;
    cout << "power(2, 10) = " << power(2, 10) << endl;
    cout << "fib(4) = " << fib(4) << endl;
    vector<int> dp(31, -1);
    cout << "fibMemo(30) = " << fibMemo(30, dp) << endl;
    return 0;
}

```

**java**

```java
import java.util.Arrays;

public class Main {
    static int factorial(int n) {
        if (n <= 1) return 1;
        return n * factorial(n - 1);
    }

    static long factorialTail(int n, long acc) {
        if (n <= 1) return acc;
        return factorialTail(n - 1, n * acc);
    }

    static int arraySum(int[] arr, int i) {
        if (i == arr.length) return 0;
        int smallerAnswer = arraySum(arr, i + 1);
        return arr[i] + smallerAnswer;
    }

    static int binarySearch(int[] arr, int target, int lo, int hi) {
        if (lo > hi) return -1;
        int mid = lo + (hi - lo) / 2;
        if (arr[mid] == target) return mid;
        if (arr[mid] < target) return binarySearch(arr, target, mid + 1, hi);
        return binarySearch(arr, target, lo, mid - 1);
    }

    static long power(long base, int exp) {
        if (exp == 0) return 1;
        if (exp % 2 == 0) {
            long half = power(base, exp / 2);
            return half * half;
        }
        return base * power(base, exp - 1);
    }

    static int fib(int n) {
        if (n <= 1) return n;
        int first = fib(n - 1);
        int second = fib(n - 2);
        return first + second;
    }

    static int fibMemo(int n, int[] dp) {
        if (n <= 1) return n;
        if (dp[n] != -1) return dp[n];
        dp[n] = fibMemo(n - 1, dp) + fibMemo(n - 2, dp);
        return dp[n];
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3, 4, 5};
        int[] sorted = {2, 4, 6, 8, 10, 12};
        System.out.println("factorial(4) = " + factorial(4));
        System.out.println("factorialTail(4, 1) = " + factorialTail(4, 1));
        System.out.println("arraySum = " + arraySum(nums, 0));
        System.out.println("binarySearch for 8 = " + binarySearch(sorted, 8, 0, sorted.length - 1));
        System.out.println("power(2, 10) = " + power(2, 10));
        System.out.println("fib(4) = " + fib(4));
        int[] dp = new int[31];
        Arrays.fill(dp, -1);
        System.out.println("fibMemo(30) = " + fibMemo(30, dp));
    }
}

```

**python**

```python
def factorial(n):
    if n <= 1:
        return 1
    return n * factorial(n - 1)


def factorial_tail(n, acc):
    if n <= 1:
        return acc
    return factorial_tail(n - 1, n * acc)


def array_sum(arr, i):
    if i == len(arr):
        return 0
    smaller_answer = array_sum(arr, i + 1)
    return arr[i] + smaller_answer


def binary_search(arr, target, lo, hi):
    if lo > hi:
        return -1
    mid = lo + (hi - lo) // 2
    if arr[mid] == target:
        return mid
    if arr[mid] < target:
        return binary_search(arr, target, mid + 1, hi)
    return binary_search(arr, target, lo, mid - 1)


def power(base, exp):
    if exp == 0:
        return 1
    if exp % 2 == 0:
        half = power(base, exp // 2)
        return half * half
    return base * power(base, exp - 1)


def fib(n):
    if n <= 1:
        return n
    first = fib(n - 1)
    second = fib(n - 2)
    return first + second


def fib_memo(n, dp):
    if n <= 1:
        return n
    if dp[n] != -1:
        return dp[n]
    dp[n] = fib_memo(n - 1, dp) + fib_memo(n - 2, dp)
    return dp[n]


if __name__ == "__main__":
    nums = [1, 2, 3, 4, 5]
    sorted_nums = [2, 4, 6, 8, 10, 12]
    print("factorial(4) =", factorial(4))
    print("factorialTail(4, 1) =", factorial_tail(4, 1))
    print("arraySum =", array_sum(nums, 0))
    print("binarySearch for 8 =", binary_search(sorted_nums, 8, 0, len(sorted_nums) - 1))
    print("power(2, 10) =", power(2, 10))
    print("fib(4) =", fib(4))
    dp = [-1] * 31
    print("fibMemo(30) =", fib_memo(30, dp))

```

**csharp**

```csharp
using System;

public class Program
{
    static int Factorial(int n)
    {
        if (n <= 1) return 1;
        return n * Factorial(n - 1);
    }

    static long FactorialTail(int n, long acc)
    {
        if (n <= 1) return acc;
        return FactorialTail(n - 1, n * acc);
    }

    static int ArraySum(int[] arr, int i)
    {
        if (i == arr.Length) return 0;
        int smallerAnswer = ArraySum(arr, i + 1);
        return arr[i] + smallerAnswer;
    }

    static int BinarySearch(int[] arr, int target, int lo, int hi)
    {
        if (lo > hi) return -1;
        int mid = lo + (hi - lo) / 2;
        if (arr[mid] == target) return mid;
        if (arr[mid] < target) return BinarySearch(arr, target, mid + 1, hi);
        return BinarySearch(arr, target, lo, mid - 1);
    }

    static long Power(long baseValue, int exp)
    {
        if (exp == 0) return 1;
        if (exp % 2 == 0)
        {
            long half = Power(baseValue, exp / 2);
            return half * half;
        }
        return baseValue * Power(baseValue, exp - 1);
    }

    static int Fib(int n)
    {
        if (n <= 1) return n;
        int first = Fib(n - 1);
        int second = Fib(n - 2);
        return first + second;
    }

    static int FibMemo(int n, int[] dp)
    {
        if (n <= 1) return n;
        if (dp[n] != -1) return dp[n];
        dp[n] = FibMemo(n - 1, dp) + FibMemo(n - 2, dp);
        return dp[n];
    }

    static void Main()
    {
        int[] nums = { 1, 2, 3, 4, 5 };
        int[] sorted = { 2, 4, 6, 8, 10, 12 };
        Console.WriteLine("factorial(4) = " + Factorial(4));
        Console.WriteLine("factorialTail(4, 1) = " + FactorialTail(4, 1));
        Console.WriteLine("arraySum = " + ArraySum(nums, 0));
        Console.WriteLine("binarySearch for 8 = " + BinarySearch(sorted, 8, 0, sorted.Length - 1));
        Console.WriteLine("power(2, 10) = " + Power(2, 10));
        Console.WriteLine("fib(4) = " + Fib(4));
        int[] dp = new int[31];
        for (int i = 0; i < dp.Length; i++) dp[i] = -1;
        Console.WriteLine("fibMemo(30) = " + FibMemo(30, dp));
    }
}

```

**go**

```go
package main

import "fmt"

func factorial(n int) int {
	if n <= 1 {
		return 1
	}
	return n * factorial(n-1)
}

func factorialTail(n int, acc int64) int64 {
	if n <= 1 {
		return acc
	}
	return factorialTail(n-1, int64(n)*acc)
}

func arraySum(arr []int, i int) int {
	if i == len(arr) {
		return 0
	}
	smallerAnswer := arraySum(arr, i+1)
	return arr[i] + smallerAnswer
}

func binarySearch(arr []int, target, lo, hi int) int {
	if lo > hi {
		return -1
	}
	mid := lo + (hi-lo)/2
	if arr[mid] == target {
		return mid
	}
	if arr[mid] < target {
		return binarySearch(arr, target, mid+1, hi)
	}
	return binarySearch(arr, target, lo, mid-1)
}

func power(base int64, exp int) int64 {
	if exp == 0 {
		return 1
	}
	if exp%2 == 0 {
		half := power(base, exp/2)
		return half * half
	}
	return base * power(base, exp-1)
}

func fib(n int) int {
	if n <= 1 {
		return n
	}
	first := fib(n - 1)
	second := fib(n - 2)
	return first + second
}

func fibMemo(n int, dp []int) int {
	if n <= 1 {
		return n
	}
	if dp[n] != -1 {
		return dp[n]
	}
	dp[n] = fibMemo(n-1, dp) + fibMemo(n-2, dp)
	return dp[n]
}

func main() {
	nums := []int{1, 2, 3, 4, 5}
	sorted := []int{2, 4, 6, 8, 10, 12}
	fmt.Println("factorial(4) =", factorial(4))
	fmt.Println("factorialTail(4, 1) =", factorialTail(4, 1))
	fmt.Println("arraySum =", arraySum(nums, 0))
	fmt.Println("binarySearch for 8 =", binarySearch(sorted, 8, 0, len(sorted)-1))
	fmt.Println("power(2, 10) =", power(2, 10))
	fmt.Println("fib(4) =", fib(4))
	dp := make([]int, 31)
	for i := range dp {
		dp[i] = -1
	}
	fmt.Println("fibMemo(30) =", fibMemo(30, dp))
}

```

| Call | Prints |
|---|---|
| factorial(4) | 24 |
| factorialTail(4, 1) | 24 |
| arraySum(nums, 0) | 15 |
| binarySearch for 8 | 3 |
| power(2, 10) | 1024 |
| fib(4) | 3 |
| fibMemo(30) | 832040 |

- Every function checks its base case first. Without that check the calls would never stop.
- `factorial` multiplies after the call returns. `factorialTail` multiplies before the call and passes the product in `acc`.
- `arraySum` moves the index `i` forward instead of copying the array. Copying a smaller array on every call would cost O(n) extra each time.
- `binarySearch` has two base cases. `lo > hi` means the range is empty and the target is missing. `arr[mid] == target` means it is found.
- `mid = lo + (hi - lo) / 2` gives the same middle as `(lo + hi) / 2`. It cannot overflow when `lo` and `hi` are large.
- `power` squares `half` instead of calling itself twice. Two calls on `exp / 2` would bring the work back to O(n).
- `fibMemo` checks `dp[n]` before doing any work. That one check removes every repeated branch.

## 9. Time and Space Complexity

For a recursive function the time is the number of calls × the work done in one call. The space is how deep the call stack gets, because every waiting frame takes memory.

| Function | Time | Space | Why |
|---|---|---|---|
| factorial | O(n) | O(n) | n calls in a line, O(1) work each |
| factorialTail | O(n) | O(n), O(1) with tail call optimisation | same calls, frames reused only if the compiler does it |
| arraySum | O(n) | O(n) | one call per element |
| binarySearch | O(log n) | O(log n) | the range halves on every call |
| power | O(log n) | O(log n) | the exponent halves at least every two calls |
| fib (plain) | O(2ⁿ) | O(n) | a tree of calls, but only n deep |
| fibMemo | O(n) | O(n) | each value solved once, dp array plus stack |

Plain `fib` takes exponential time but only O(n) space. The tree is huge, but at any moment the stack holds just one path from the root down. That path is at most n frames long.

Stack memory is limited. Python stops at a depth of about 1000 by default and raises `RecursionError`. So `factorial(10000)` fails in Python even though the code is correct.

In C++, Java and C# the limit depends on the stack size. Very deep recursion such as a million calls usually crashes them with a stack overflow. Go grows its stack as needed and goes much deeper, but it still has a limit.

## 10. Common Mistakes

These are the bugs beginners hit most often with recursion.

- **Missing base case.** The function calls itself forever and the stack overflows. Fix: write the base case first, before the recursive call.
- **Skipping over the base case.** If `fib` had only the base case `n == 1`, then `fib(2)` would call `fib(0)`. That goes on to −1 and −2 forever. Fix: make sure every call lands on a base case and cannot jump past it.
- **Forgetting to return the recursive result.** Writing `binarySearch(arr, target, mid + 1, hi);` without `return` throws its answer away. The function then gives a wrong value. Fix: put `return` in front of the recursive call.
- **No memoization when subproblems repeat.** Plain `fib(45)` makes more than 3 billion calls and gets Time Limit Exceeded. Fix: save each answer in a `dp` array or a map.
- **Recursing too deep.** Python stops near a depth of 1000 and other languages overflow the stack on very deep inputs. Fix: use a loop for long straight chains like summing a million numbers.

## 11. When To Use It

Look for these signals in the problem statement.

- The problem is defined through a smaller version of itself, such as n! = n × (n − 1)!.
- The data is nested or branching. Trees, graphs, nested lists and folders are the usual cases.
- You must try every choice, such as all subsets, permutations or binary strings.
- The input can be split into halves that are solved the same way, as in binary search and merge sort.
- The same smaller question keeps coming back while you count or optimise. That calls for recursion with memoization.

![Decision chart: if the problem is not built from smaller copies of itself use a loop or another pattern. If it is, use recursion with memoization when the smaller problems repeat and plain recursion when they do not](images/recursion-introduction/11-when-to-use-f8dd58a2.png)

*First check for smaller copies, then check whether they repeat.*

### Recursion or a Loop

| Point | Recursion | Loop |
|---|---|---|
| Code for trees and choices | short and clear | needs your own stack |
| Extra memory | O(depth) for the call stack | usually O(1) |
| Risk | stack overflow on deep input | none from depth |
| Best for | branching problems | straight line work like factorial |

Any recursion can be turned into a loop with an explicit stack. Pick recursion when it makes the code clearer and the depth is safe.

### Where Recursion Leads Next

- **Tree and graph DFS**: the call stack plays the role of the DFS stack.
- **Backtracking**: make a choice, recurse and then undo the choice. N-Queens and Sudoku work this way.
- **Divide and conquer**: split the input, solve each part and merge the answers. Merge sort and quick sort work this way.
- **Dynamic programming**: memoized recursion is top down DP. Most DP solutions start as a plain recursive solution.

### Classic Problems

- Fibonacci Number, LeetCode 509 (plain recursion, then memoization)
- Pow(x, n), LeetCode 50 (halving like power)
- Merge Two Sorted Lists, LeetCode 21 (linear recursion on a list)
- Maximum Depth of Binary Tree, LeetCode 104 (tree recursion)
- Subsets, LeetCode 78 (recursion that tries every choice)

## 12. Key Takeaways

- Recursion solves a problem by calling the same function on a smaller input until a base case answers directly.
- Every recursive function needs a base case and a recursive case that moves toward it. Trust the smaller call and do one step of work.
- Each call adds a frame to the call stack. The answer is built on the way back up, as in 4 × 6 = 24 for `factorial(4)`.
- Time is the number of calls × the work per call. Space is how deep the stack gets.
- A function that calls itself twice forms a recursion tree. Memoization saves each answer and turns plain `fib` from O(2ⁿ) into O(n).
- Tail recursion leaves no pending work. Only some compilers turn it into a loop, so do not count on O(1) stack space.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Merge Two Sorted Lists](https://leetcode.com/problems/merge-two-sorted-lists/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/merge-two-sorted-lists.md) |
| 2 | [Pow(x, n)](https://leetcode.com/problems/powx-n/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/powx-n.md) |
| 3 | [Decode String](https://leetcode.com/problems/decode-string/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/decode-string.md) |
