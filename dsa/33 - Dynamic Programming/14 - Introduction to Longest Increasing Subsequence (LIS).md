# Introduction to Longest Increasing Subsequence (LIS)

*Dynamic Programming › Longest Increasing Subsequence (LIS)*

Source: https://algorithmxlr8.io/dsa-topic/dynamic-programming-longest-increasing-subsequence-lis

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dynamic-programming-longest-increasing-subsequence-lis-40b5dabf8a35ff5147d9.mp4)

[![Video lesson](images/dynamic-programming-longest-increasing-subsequence-lis/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dynamic-programming-longest-increasing-subsequence-lis-40b5dabf8a35ff5147d9.mp4)

## Introduction

The **Longest Increasing Subsequence** (LIS) of an array is the longest list of its values you can pick from left to right where every value is bigger than the one before.

Think of people standing in a queue with different heights. You want to pick as many people as you can so that each picked person is taller than the last one you picked. You may skip people. You may not change their places in the queue.

LIS is one of the first problems taught in dynamic programming. It also hides inside many interview questions about nested envelopes and stacking boxes.

By the end of this doc you will be able to find the LIS length in O(n²) and in O(n log n), and rebuild the sequence itself.

![Array 10, 9, 2, 5, 3, 7 with 2, 5 and 7 picked and the other values skipped, giving an LIS of length 3](images/dynamic-programming-longest-increasing-subsequence-lis/01-overview-ea43ea76.png)

*Pick 2, 5 and 7 from left to right to get an increasing subsequence of length 3.*

## 1. The Problem It Solves

Here is the example we will use through the whole doc. Given `a = [10, 9, 2, 5, 3, 7]`, find the length of the longest **strictly increasing** subsequence. Strictly increasing means each value is bigger than the one before. Equal values do not count.

A **subsequence** is what is left after you delete zero or more elements without changing the order of the rest. A **subarray** is different. It must be one contiguous block with no gaps.

| Picked values | Gaps | Order kept | What it is |
|---|---|---|---|
| 2, 5, 3 | no | yes | subarray (and also a subsequence) |
| 2, 5, 7 | yes | yes | subsequence |
| 2, 3, 5 | yes | no | neither, 5 comes before 3 in the array |

For our array the answer is **3**. Both 2, 5, 7 and 2, 3, 7 work. No increasing subsequence of length 4 exists.

### The Naive Way

The simplest idea is to try every subsequence. Each element is either taken or skipped. So an array of n elements has 2ⁿ subsequences. For each one we check if it is increasing and keep the longest.

![Six numbers lead to 64 subsequences by taking or skipping each one, and checking them all makes the work double with every number](images/dynamic-programming-longest-increasing-subsequence-lis/02-brute-force-1aeb949e.png)

*Taking or skipping each of 6 numbers gives 64 subsequences to check.*

### Why the Naive Way Is Slow

Our 6 numbers already give 2⁶ = 64 subsequences. Checking one costs up to n steps, so the total is O(2ⁿ × n).

For n = 40 that is more than a trillion subsequences. Every extra number doubles the work.

Most of that work repeats. Many subsequences share the same start, and we check those starts again and again.

## 2. The Core Idea

Every increasing subsequence ends at some index. So instead of asking for the best subsequence anywhere, ask a smaller question for each index i.

Let **`dp[i]`** be the length of the longest increasing subsequence that **ends exactly at index i**. The value `a[i]` must be its last element.

Now think about `dp[5]`, the best subsequence that ends at 7. The element just before 7 must be an earlier value smaller than 7. Those are 2, 5 and 3. The values 10 and 9 are not smaller, so they cannot come before 7.

![dp of index 5 with value 7: 10 and 9 are not smaller, 2, 5 and 3 are smaller with dp 1, 2 and 2, so dp of index 5 is 1 plus 2 which is 3](images/dynamic-programming-longest-increasing-subsequence-lis/03-core-idea-d1fdcf8e.png)

*Only earlier smaller values can come just before 7.*

So we take the best of `dp[2]`, `dp[3]` and `dp[4]` and add 1 for the 7 itself. That gives 1 + max(1, 2, 2) = 3.

> 💡 **dp[i] = 1 + the largest dp[j] over all j < i with a[j] < a[i].** If there is no such j, dp[i] = 1.

### Why It Works

Take any increasing subsequence that ends at i. Either `a[i]` stands alone, or some element sits just before it. That element is at an earlier index j and holds a smaller value.

The part up to j is itself an increasing subsequence that ends at j. The best length for that part is already stored in `dp[j]`. So checking every valid j and keeping the largest gives the true best for i.

The final answer is the **largest value in the whole dp array**, not the last cell. The LIS can end at any index.

## 3. How the DP Works

Every DP needs a few fixed parts. Here they are for LIS.

- **State**: `dp[i]` is the length of the longest increasing subsequence that ends at index i.
- **Base case**: every `dp[i]` starts at 1. A single element is an increasing subsequence on its own.
- **Transition**: for every j < i with `a[j] < a[i]`, set `dp[i] = max(dp[i], dp[j] + 1)`.
- **Order**: fill i from left to right. When we reach i, every `dp[j]` with j < i is already final.
- **Answer**: the largest value in dp.

![Decision chart: dp of i starts at 1, then for each earlier j ask if a of j is less than a of i, if yes update dp of i with dp of j plus 1, if no skip j](images/dynamic-programming-longest-increasing-subsequence-lis/04-transition-339e96c9.png)

*For each earlier j, a smaller value means a[i] can extend it.*

For example, at i = 3 the value is 5. Only index 2 holds a smaller value. So `dp[3] = dp[2] + 1 = 2`.

> **Note:** Use `a[j] < a[i]` for strictly increasing. If the problem allows equal values next to each other, change it to `a[j] <= a[i]`.

## 4. Step by Step Example

Let us fill dp for `a = [10, 9, 2, 5, 3, 7]`. Every cell starts at 1.

### The First Three Values

At i = 0 there is nothing before 10, so `dp[0] = 1`. At i = 1 the only earlier value is 10. It is not smaller than 9, so `dp[1] = 1`.

At i = 2 the earlier values are 10 and 9. Neither is smaller than 2, so `dp[2] = 1`.

### Index 3 With Value 5

Check j = 0, 1 and 2. Only `a[2] = 2` is smaller than 5. So `dp[3] = dp[2] + 1 = 2`. The subsequence is 2, 5.

![At index 3 with value 5, 10 and 9 are not smaller, 2 is smaller with dp 1, so dp of index 3 is 2](images/dynamic-programming-longest-increasing-subsequence-lis/05-dp-i3-4896637a.png)

*Only 2 is smaller than 5, so dp[3] = 2.*

### Index 4 With Value 3

Only `a[2] = 2` is smaller than 3. The value 5 at index 3 is bigger, so it cannot come before 3. So `dp[4] = dp[2] + 1 = 2`. The subsequence is 2, 3.

![At index 4 with value 3, only 2 is smaller, 10, 9 and 5 are not, so dp of index 4 is 2](images/dynamic-programming-longest-increasing-subsequence-lis/06-dp-i4-d4c4a520.png)

*5 is bigger than 3 and is skipped. Only 2 helps, so dp[4] = 2.*

### Index 5 With Value 7

Three earlier values are smaller than 7. They are 2, 5 and 3 with dp values 1, 2 and 2. The best is 2. So `dp[5] = 2 + 1 = 3`.

![At index 5 with value 7, the smaller values 2, 5 and 3 have dp 1, 2 and 2, so dp of index 5 is 3](images/dynamic-programming-longest-increasing-subsequence-lis/03-core-idea-d1fdcf8e.png)

*7 extends the best of 2, 5 and 3, so dp[5] = 3.*

| i | a[i] | Smaller earlier values | dp[i] |
|---|---|---|---|
| 0 | 10 | none | 1 |
| 1 | 9 | none | 1 |
| 2 | 2 | none | 1 |
| 3 | 5 | 2 (dp 1) | 1 + 1 = 2 |
| 4 | 3 | 2 (dp 1) | 1 + 1 = 2 |
| 5 | 7 | 2, 5, 3 (dp 1, 2, 2) | 2 + 1 = **3** |

The dp array is 1, 1, 1, 2, 2, 3. Its largest value is **3**, so the LIS length is 3.

![Final dp array 1, 1, 1, 2, 2, 3 with the largest value 3 at index 5](images/dynamic-programming-longest-increasing-subsequence-lis/07-dp-final-78c2a3a1.png)

*The answer is the largest value in dp, which is 3.*

We did one check for every pair j < i. For 6 numbers that is 0 + 1 + 2 + 3 + 4 + 5 = 15 checks instead of 64 subsequences.

## 5. Faster Method With Binary Search

The DP checks every earlier index, so it costs O(n²). For n = 100,000 that is about 5 billion checks. A smarter idea brings it down to O(n log n).

### The Tails Array

Keep an array called **`tails`**. `tails[k]` holds the **smallest value that can end an increasing subsequence of length k + 1** among the values seen so far. So index 0 is about length 1 and index 1 is about length 2.

At the end the length of `tails` is the LIS length.

### Why a Smaller Tail Is Better

Say we have two increasing subsequences of length 2. One is 2, 5 and the other is 2, 3. If the next value is 4, only 2, 3 can grow. The value 4 is not bigger than 5.

![Next value 4 cannot follow 2, 5 because 4 is not bigger than 5, but it can follow 2, 3 to make 2, 3, 4 of length 3](images/dynamic-programming-longest-increasing-subsequence-lis/08-why-small-tail-12067167.png)

*The subsequence with the smaller last value can grow more.*

A smaller ending value leaves more room for the values still to come. So for each length we only need to remember the smallest possible tail.

### The Two Moves

- If x is bigger than every value in `tails`, **append** x. It extends the longest subsequence so far and the LIS grows by 1.
- Otherwise find the first tail that is ≥ x and **replace** it with x. A subsequence of that length can now end with a smaller value.

![Decision chart: take the next value x, if x is bigger than every tail append it, otherwise replace the first tail that is at least x](images/dynamic-programming-longest-increasing-subsequence-lis/09-tails-rule-65bbfdfe.png)

*Each value either grows tails or makes one tail smaller.*

Why is the replace move correct? Say the first tail ≥ x is at index k. Every tail before k is smaller than x. So x can follow the best subsequence of length k and make one of length k + 1 that ends at x.

Since x ≤ `tails[k]`, x is now the smallest known ending for length k + 1. Writing it there keeps the rule of the tails array true.

`tails` always stays sorted in increasing order. That is why we can find the first tail ≥ x with **binary search** in O(log n).

> 💡 **Append x if it beats every tail. Otherwise replace the first tail ≥ x.** The length of tails is the LIS length.

This method is also called **patience sorting**. The name comes from a card game where cards are dealt into piles in the same way.

## 6. Tails Method Example

Run the two moves on `a = [10, 9, 2, 5, 3, 7]`. `tails` starts empty.

### The First Three Values

10 goes into the empty array, so `tails = [10]`. Next comes 9. The first tail ≥ 9 is 10, so 9 replaces it and `tails = [9]`. Then 2 replaces 9 in the same way and `tails = [2]`.

Each replace means the same thing. The best subsequence of length 1 can now end with a smaller value.

### Append 5

5 is bigger than every tail, so we append it. Now `tails = [2, 5]`. An increasing subsequence of length 2 exists.

### Replace 5 With 3

3 is not bigger than 5. Binary search finds the first tail ≥ 3. That is 5 at index 1, so we replace it. Now `tails = [2, 3]`.

![tails holds 2 and 3 after 3 replaced 5 at index 1](images/dynamic-programming-longest-increasing-subsequence-lis/10-tails-replace-0f6f2e0a.png)

*3 replaces 5, so length 2 can now end at a smaller value.*

Length 2 now ends at 3 instead of 5. This is the 2, 3 case from the earlier picture, and it can only help later.

### Append 7

7 is bigger than every tail, so we append it. Now `tails = [2, 3, 7]` and its length is **3**.

![tails holds 2, 3 and 7 after 7 is appended, so the LIS length is 3](images/dynamic-programming-longest-increasing-subsequence-lis/11-tails-final-54c854f5.png)

*7 beats every tail and is appended. The length is 3.*

| Step | x | Action | tails |
|---|---|---|---|
| 1 | 10 | append | [10] |
| 2 | 9 | replace 10 | [9] |
| 3 | 2 | replace 9 | [2] |
| 4 | 5 | append | [2, 5] |
| 5 | 3 | replace 5 | [2, 3] |
| 6 | 7 | append | [2, 3, 7] |

The answer is **3**, the same as the DP.

> **Note:** `tails` gives the correct length but it is not always a real LIS. Add a 1 at the end of the array and tails becomes [1, 3, 7]. The length 3 is still right. But 1 comes after 7 in the array, so 1, 3, 7 is not a subsequence.

## 7. Rebuilding the Sequence

Often a problem asks for the subsequence itself and not only its length. We can rebuild it from the O(n²) DP with one extra array.

Keep **`parent[i]`**, the index of the element just before `a[i]` in its best subsequence. It is −1 when `a[i]` starts the subsequence. Update it every time `dp[i]` improves.

For our array the parents are −1, −1, −1, 2, 2, 3. `dp[5]` first became 3 at j = 3, where the value is 5. The value 3 at j = 4 also gives 3. That is not bigger, so `parent[5]` stays 3.

Start at the index with the largest dp, which is 5. Then follow the parents until you reach −1.

![Walk back from index 5 with value 7 to index 3 with value 5 to index 2 with value 2, then stop at parent minus 1](images/dynamic-programming-longest-increasing-subsequence-lis/12-rebuild-7d769651.png)

*Follow parent links back from the end of the LIS.*

We collect 7, 5, 2 on the way. Reverse it to get **2, 5, 7**.

Ties can give a different answer of the same length. Here 2, 3, 7 is also correct. The code keeps the first best it finds.

## 8. Code Implementation

`lengthOfLIS` returns the LIS length with the O(n²) DP. `lengthOfLISFast` returns the same length with the tails array and binary search in O(n log n). `buildLIS` returns one actual longest increasing subsequence using `dp` and `parent`. The `main` function runs all three on the example and prints 3, 3 and 2 5 7.

C# uses PascalCase names. Python uses snake_case names: `length_of_lis`, `length_of_lis_fast` and `build_lis`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int lengthOfLIS(const vector<int>& a) {
    int n = a.size();
    vector<int> dp(n, 1);
    int best = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < i; j++) {
            if (a[j] < a[i]) {
                dp[i] = max(dp[i], dp[j] + 1);
            }
        }
        best = max(best, dp[i]);
    }
    return best;
}

int lengthOfLISFast(const vector<int>& a) {
    vector<int> tails;
    for (int x : a) {
        int lo = 0;
        int hi = tails.size();
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (tails[mid] < x) {
                lo = mid + 1;
            } else {
                hi = mid;
            }
        }
        if (lo == (int)tails.size()) {
            tails.push_back(x);
        } else {
            tails[lo] = x;
        }
    }
    return tails.size();
}

vector<int> buildLIS(const vector<int>& a) {
    int n = a.size();
    if (n == 0) {
        return {};
    }
    vector<int> dp(n, 1);
    vector<int> parent(n, -1);
    int end = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < i; j++) {
            if (a[j] < a[i] && dp[j] + 1 > dp[i]) {
                dp[i] = dp[j] + 1;
                parent[i] = j;
            }
        }
        if (dp[i] > dp[end]) {
            end = i;
        }
    }
    vector<int> seq;
    for (int i = end; i != -1; i = parent[i]) {
        seq.push_back(a[i]);
    }
    reverse(seq.begin(), seq.end());
    return seq;
}

int main() {
    vector<int> a = {10, 9, 2, 5, 3, 7};
    cout << lengthOfLIS(a) << endl;
    cout << lengthOfLISFast(a) << endl;
    vector<int> seq = buildLIS(a);
    for (int i = 0; i < (int)seq.size(); i++) {
        cout << (i > 0 ? " " : "") << seq[i];
    }
    cout << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

public class Main {
    static int lengthOfLIS(int[] a) {
        int n = a.length;
        int[] dp = new int[n];
        Arrays.fill(dp, 1);
        int best = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < i; j++) {
                if (a[j] < a[i]) {
                    dp[i] = Math.max(dp[i], dp[j] + 1);
                }
            }
            best = Math.max(best, dp[i]);
        }
        return best;
    }

    static int lengthOfLISFast(int[] a) {
        List<Integer> tails = new ArrayList<>();
        for (int x : a) {
            int lo = 0;
            int hi = tails.size();
            while (lo < hi) {
                int mid = (lo + hi) / 2;
                if (tails.get(mid) < x) {
                    lo = mid + 1;
                } else {
                    hi = mid;
                }
            }
            if (lo == tails.size()) {
                tails.add(x);
            } else {
                tails.set(lo, x);
            }
        }
        return tails.size();
    }

    static List<Integer> buildLIS(int[] a) {
        int n = a.length;
        List<Integer> seq = new ArrayList<>();
        if (n == 0) {
            return seq;
        }
        int[] dp = new int[n];
        int[] parent = new int[n];
        Arrays.fill(dp, 1);
        Arrays.fill(parent, -1);
        int end = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < i; j++) {
                if (a[j] < a[i] && dp[j] + 1 > dp[i]) {
                    dp[i] = dp[j] + 1;
                    parent[i] = j;
                }
            }
            if (dp[i] > dp[end]) {
                end = i;
            }
        }
        for (int i = end; i != -1; i = parent[i]) {
            seq.add(a[i]);
        }
        Collections.reverse(seq);
        return seq;
    }

    public static void main(String[] args) {
        int[] a = {10, 9, 2, 5, 3, 7};
        System.out.println(lengthOfLIS(a));
        System.out.println(lengthOfLISFast(a));
        List<Integer> seq = buildLIS(a);
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < seq.size(); i++) {
            if (i > 0) {
                sb.append(" ");
            }
            sb.append(seq.get(i));
        }
        System.out.println(sb);
    }
}

```

**python**

```python
def length_of_lis(a):
    n = len(a)
    dp = [1] * n
    best = 0
    for i in range(n):
        for j in range(i):
            if a[j] < a[i]:
                dp[i] = max(dp[i], dp[j] + 1)
        best = max(best, dp[i])
    return best


def length_of_lis_fast(a):
    tails = []
    for x in a:
        lo = 0
        hi = len(tails)
        while lo < hi:
            mid = (lo + hi) // 2
            if tails[mid] < x:
                lo = mid + 1
            else:
                hi = mid
        if lo == len(tails):
            tails.append(x)
        else:
            tails[lo] = x
    return len(tails)


def build_lis(a):
    n = len(a)
    if n == 0:
        return []
    dp = [1] * n
    parent = [-1] * n
    end = 0
    for i in range(n):
        for j in range(i):
            if a[j] < a[i] and dp[j] + 1 > dp[i]:
                dp[i] = dp[j] + 1
                parent[i] = j
        if dp[i] > dp[end]:
            end = i
    seq = []
    i = end
    while i != -1:
        seq.append(a[i])
        i = parent[i]
    seq.reverse()
    return seq


if __name__ == "__main__":
    a = [10, 9, 2, 5, 3, 7]
    print(length_of_lis(a))
    print(length_of_lis_fast(a))
    print(" ".join(str(x) for x in build_lis(a)))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int LengthOfLIS(int[] a)
    {
        int n = a.Length;
        int[] dp = new int[n];
        Array.Fill(dp, 1);
        int best = 0;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < i; j++)
            {
                if (a[j] < a[i])
                {
                    dp[i] = Math.Max(dp[i], dp[j] + 1);
                }
            }
            best = Math.Max(best, dp[i]);
        }
        return best;
    }

    static int LengthOfLISFast(int[] a)
    {
        List<int> tails = new List<int>();
        foreach (int x in a)
        {
            int lo = 0;
            int hi = tails.Count;
            while (lo < hi)
            {
                int mid = (lo + hi) / 2;
                if (tails[mid] < x)
                {
                    lo = mid + 1;
                }
                else
                {
                    hi = mid;
                }
            }
            if (lo == tails.Count)
            {
                tails.Add(x);
            }
            else
            {
                tails[lo] = x;
            }
        }
        return tails.Count;
    }

    static List<int> BuildLIS(int[] a)
    {
        int n = a.Length;
        List<int> seq = new List<int>();
        if (n == 0)
        {
            return seq;
        }
        int[] dp = new int[n];
        int[] parent = new int[n];
        Array.Fill(dp, 1);
        Array.Fill(parent, -1);
        int end = 0;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < i; j++)
            {
                if (a[j] < a[i] && dp[j] + 1 > dp[i])
                {
                    dp[i] = dp[j] + 1;
                    parent[i] = j;
                }
            }
            if (dp[i] > dp[end])
            {
                end = i;
            }
        }
        for (int i = end; i != -1; i = parent[i])
        {
            seq.Add(a[i]);
        }
        seq.Reverse();
        return seq;
    }

    static void Main()
    {
        int[] a = { 10, 9, 2, 5, 3, 7 };
        Console.WriteLine(LengthOfLIS(a));
        Console.WriteLine(LengthOfLISFast(a));
        Console.WriteLine(string.Join(" ", BuildLIS(a)));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func lengthOfLIS(a []int) int {
	n := len(a)
	dp := make([]int, n)
	best := 0
	for i := 0; i < n; i++ {
		dp[i] = 1
		for j := 0; j < i; j++ {
			if a[j] < a[i] {
				dp[i] = max(dp[i], dp[j]+1)
			}
		}
		best = max(best, dp[i])
	}
	return best
}

func lengthOfLISFast(a []int) int {
	tails := []int{}
	for _, x := range a {
		lo := 0
		hi := len(tails)
		for lo < hi {
			mid := (lo + hi) / 2
			if tails[mid] < x {
				lo = mid + 1
			} else {
				hi = mid
			}
		}
		if lo == len(tails) {
			tails = append(tails, x)
		} else {
			tails[lo] = x
		}
	}
	return len(tails)
}

func buildLIS(a []int) []int {
	n := len(a)
	if n == 0 {
		return []int{}
	}
	dp := make([]int, n)
	parent := make([]int, n)
	end := 0
	for i := 0; i < n; i++ {
		dp[i] = 1
		parent[i] = -1
		for j := 0; j < i; j++ {
			if a[j] < a[i] && dp[j]+1 > dp[i] {
				dp[i] = dp[j] + 1
				parent[i] = j
			}
		}
		if dp[i] > dp[end] {
			end = i
		}
	}
	seq := []int{}
	for i := end; i != -1; i = parent[i] {
		seq = append(seq, a[i])
	}
	for l, r := 0, len(seq)-1; l < r; l, r = l+1, r-1 {
		seq[l], seq[r] = seq[r], seq[l]
	}
	return seq
}

func main() {
	a := []int{10, 9, 2, 5, 3, 7}
	fmt.Println(lengthOfLIS(a))
	fmt.Println(lengthOfLISFast(a))
	parts := []string{}
	for _, x := range buildLIS(a) {
		parts = append(parts, fmt.Sprint(x))
	}
	fmt.Println(strings.Join(parts, " "))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

- `dp` starts with every cell at 1. A single element is always an increasing subsequence.
- The inner loop looks at every j < i. When `a[j] < a[i]` the value `a[i]` can follow the subsequence that ends at j. So `dp[j] + 1` is a candidate.
- `best` keeps the largest dp value seen so far. That is the answer because the LIS can end at any index.
- In the fast version `lo` and `hi` binary search for the first tail ≥ x. If `tails[mid] < x` the answer lies to the right. Otherwise it is at `mid` or to its left.
- If `lo` reaches the end of `tails`, x beats every tail and is appended. Otherwise `tails[lo]` is replaced by x. This search does the same job as `lower_bound` in C++ and `bisect_left` in Python.
- `buildLIS` changes `parent[i]` only when `dp[j] + 1` is strictly bigger than `dp[i]`. `end` remembers the index with the largest dp. Walking back from `end` gives the values in reverse order, so we reverse them at the end.

## 9. Time and Space Complexity

Here n is the number of elements in the array.

| Approach | Time | Space | Why |
|---|---|---|---|
| Try every subsequence | O(2ⁿ × n) | O(n) | 2ⁿ subsequences, up to n steps to check each |
| DP with dp[i] | O(n²) | O(n) | About n²/2 pairs j < i, one dp array |
| Tails with binary search | O(n log n) | O(n) | One binary search per value, tails holds at most n values |
| Rebuild with parent | O(n²) | O(n) | Same loops as the DP plus one walk back |

The DP looks at 0 + 1 + 2 + ... + (n − 1) = n(n − 1)/2 pairs. That grows like n², so it is O(n²). It is fine up to a few thousand elements.

In the tails method each value does one binary search over at most n tails. That costs O(log n) per value and O(n log n) in total.

All the methods except brute force keep one array of size n. So the extra space is O(n).

## 10. Common Mistakes

These are the bugs beginners hit most often with LIS.

- **Returning the last dp cell instead of the maximum.** The LIS may end before the last element. In 1, 2, 3, 0 the last dp is 1 but the answer is 3. Fix: return the largest value in dp.
- **Using ≤ when the problem says strictly increasing.** With `a[j] <= a[i]` the array 2, 2, 2 gives 3 instead of 1. Fix: use `a[j] < a[i]` unless equal values are allowed.
- **Replacing the first tail > x instead of ≥ x.** Then equal values can sit side by side in tails. For 2, 2 that gives length 2 instead of 1. Fix: for strictly increasing, replace the first tail ≥ x.
- **Treating tails as the actual LIS.** tails only gives the length. For 10, 9, 2, 5, 3, 7, 1 it ends as 1, 3, 7 and that is not a subsequence. Fix: use a parent array to rebuild the sequence.
- **Confusing subsequence with subarray.** A subarray has no gaps but a subsequence can skip elements. Fix: if the picked elements must sit next to each other, one simple scan is enough and LIS is the wrong tool.
- **Forgetting the empty array.** Reading `dp[0]` or `a[0]` crashes when n = 0. Fix: return 0 or an empty list first when the array is empty.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for the **longest** chain or tower where each item must be bigger than the one before.
- The order of the items is fixed, but you may **skip** items.
- Items can be sorted by one value and must then increase in a second value. Envelopes and boxes are common examples.
- It asks for the fewest elements to delete so the rest is increasing. That is n minus the LIS length.

![Decision chart: if a longest increasing chain is asked and skips are allowed, use the O(n squared) dp for small n and the O(n log n) tails method for large n](images/dynamic-programming-longest-increasing-subsequence-lis/13-when-to-use-1e4277bc.png)

*Check for an increasing chain with skips, then pick the method by the size of n.*

### Classic Problems

- Longest Increasing Subsequence, LeetCode 300 (the example above)
- Russian Doll Envelopes, LeetCode 354 (sort by width ascending and by height descending for equal widths, then run LIS on heights)
- Number of Longest Increasing Subsequence, LeetCode 673 (the O(n²) DP plus a count array)
- Largest Divisible Subset, LeetCode 368 (sort, then the same DP with a divides check and a parent array)
- Minimum Number of Removals to Make Mountain Array, LeetCode 1671 (LIS from the left and from the right)

## 12. Key Takeaways

- LIS is the longest subsequence whose values strictly increase. Elements may be skipped but their order stays the same.
- `dp[i]` is the LIS length that ends exactly at index i. It is 1 plus the largest dp of an earlier smaller value, or 1 if there is none.
- The answer is the largest value in dp, not the last one.
- The tails method keeps the smallest possible ending value for each length. Append x when it beats every tail, otherwise replace the first tail ≥ x.
- The DP runs in O(n²) and the tails method in O(n log n). Both use O(n) extra space.
- tails gives only the length. Keep a parent array when you need the actual sequence.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Longest Increasing Subsequence](https://leetcode.com/problems/longest-increasing-subsequence/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/longest-increasing-subsequence.md) |
| 2 | [Russian Doll Envelopes](https://leetcode.com/problems/russian-doll-envelopes/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Divide%20And%20Conquer/russian-doll-envelopes.md) |
| 3 | [Number of Longest Increasing Subsequence](https://leetcode.com/problems/number-of-longest-increasing-subsequence/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/number-of-longest-increasing-subsequence.md) |
