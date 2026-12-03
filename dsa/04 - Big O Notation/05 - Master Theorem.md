# Master Theorem

> Apply the Master Theorem to solve divide-and-conquer recurrence relations efficiently

Source: https://algorithmxlr8.io/dsa-topic/master-theorem

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/master-theorem-ff94c25da6a6cbf73a53.mp4)

[![Video lesson](images/master-theorem/video-poster.webp)](https://media.algorithmxlr8.io/dsa/master-theorem-ff94c25da6a6cbf73a53.mp4)

## Introduction

The **Master Theorem** is a ready made formula for the running time of most divide and conquer algorithms. It gives the answer in a few lines without long algebra.

Think of a company where every manager splits a task among a few helpers. Each helper splits it again. To know the total effort you ask one question. Is most of the effort spent by the many workers at the bottom or by the few managers at the top? The Master Theorem answers exactly that question.

Merge Sort, Binary Search, Karatsuba multiplication and many interview solutions call themselves on smaller parts of the input. Their cost is written as a **recurrence**. Interviewers often ask you to solve one on the spot.

By the end you will be able to read any recurrence of this shape and write down its running time in under a minute.

![T(n) = 2T(n/2) + n for Merge Sort splits into a = 2, b = 2 and f(n) = n. Then n¹ is compared with n^(log_2 2) = n¹, which gives T(n) = Θ(n log n)](images/master-theorem/01-overview-8dc0aad6.png)

*Read a, b and f(n) from the recurrence. Then compare the two sides and read off the answer.*

## 1. The Problem It Solves

A **divide and conquer** algorithm splits a problem of size n into smaller parts of the same kind. It solves each part by calling itself and then combines the results.

Merge Sort splits an array of n numbers into two halves. It sorts each half by calling itself and then merges the two sorted halves. Merging touches every number once, so it costs about n steps.

If `T(n)` is the time to sort n numbers, the two calls cost `T(n/2)` each and the merge costs n. So **T(n) = 2T(n/2) + n**. An equation that defines T(n) using T on smaller inputs is called a **recurrence relation**.

Every such recurrence also needs a **base case**. This is the smallest input, and it is solved directly. Here an array of one number is already sorted. We count it as `T(1) = 1`.

### The Naive Way

Without a shortcut you solve it by **unrolling**. You replace each T on the right with its own formula again and again until only T(1) is left. Take n = 8.

![T(8) = 2·T(4) + 8 becomes 4·T(2) + 8 + 8 and then 8·T(1) + 8 + 8 + 8. With T(1) = 1 the total is 8 + 24 = 32](images/master-theorem/02-unrolling-73f49b92.png)

*Unrolling T(8) by hand takes three expansions. The total is 32.*

| Step | Expression | What changed |
|---|---|---|
| 0 | T(8) = 2·T(4) + 8 | Start |
| 1 | 4·T(2) + 8 + 8 | T(4) = 2·T(2) + 4, times 2 |
| 2 | 8·T(1) + 8 + 8 + 8 | T(2) = 2·T(1) + 2, times 4 |
| 3 | 8 + 24 = **32** | T(1) = 1 |

### Why the Naive Way Is Slow

For n = 8 it took three rounds. For a general n you must spot the pattern and count the rounds. Then you add up a long sum. That is slow, and one wrong term spoils the answer.

Interviews need the answer in seconds. The Master Theorem gives it for every recurrence of the shape **T(n) = a·T(n/b) + f(n)**. That shape covers almost every divide and conquer algorithm you will meet.

## 2. The Core Idea

Look at the general shape **T(n) = a·T(n/b) + f(n)**. It has three parts.

- **a** is the number of recursive calls each call makes (a ≥ 1). For Merge Sort a = 2.
- **b** is how much smaller each part is: every call gets size n/b (b > 1). For Merge Sort b = 2.
- **f(n)** is the work one call does outside its recursive calls, to split and combine. For Merge Sort f(n) = n.

Every call creates a calls. Each of those creates a calls again, so the next level has a² calls. Deep down there are many tiny calls. These are called the **leaves**. At the top there is one big call, the **root**.

The total time is the root work plus all the leaf work plus everything in between. The key insight is that you only need to compare two numbers. One is the work at the root, f(n). The other is the work at the leaves, which grows like **n^(log_b a)**. Section 3 shows where this number comes from.

Here `log_b a` means the power you raise b to in order to get a. For example, log_2 8 = 3 because 2³ = 8. In the same way log_2 2 = 1 because 2¹ = 2.

![Compare the root work f(n) with the leaf count n^(log_b a). Leaves bigger gives Θ(n^(log_b a)). Equal gives Θ(n^(log_b a) · log n). Root bigger gives Θ(f(n))](images/master-theorem/04-core-idea-b00b3ed3.png)

*One comparison between the leaves and the root decides the answer.*

The answers are written with **Θ** (theta), which means "grows exactly like this, up to a constant factor". Θ(n log n) means the time is between two constant multiples of n log n for large n.

> 💡 **Compare f(n) with n^(log_b a). The bigger one wins. If they are equal, multiply by log n.**

Why does the bigger side win? The work per level of the tree either grows, stays the same or shrinks by the same factor at every level. In such a sum the biggest term is never smaller than a constant fraction of the total. So it decides the growth. If all levels are equal, you pay the same amount once for every level. That is where the log n comes from.

## 3. The Recursion Tree

A **recursion tree** draws every call as a node. The root is the first call. Its children are the calls it makes, and so on down to the base cases. The number inside each node is the size of its input.

![Recursion tree for Merge Sort on n = 8. The root is 8. Below it are two nodes of 4, four nodes of 2 and 8 leaves of size 1. Every level costs 8, and 4 levels × 8 = 32](images/master-theorem/03-recursion-tree-59fa52e1.png)

*Merge Sort on n = 8. Every level does 8 work and there are 4 levels.*

In this tree each level does the same work. Level 0 has 1 call doing 8 work. Level 1 has 2 calls doing 4 each, so 8 in total. Level 2 has 4 calls doing 2 each. That is 8 again. The 8 leaves cost 1 each, which is also 8.

There are 4 levels, so the total is 4 × 8 = 32. That is the same 32 we got by unrolling, but now we can see why.

### What Every Level Looks Like

| Level | Number of calls | Size of each call | Work at this level |
|---|---|---|---|
| 0 (root) | 1 | n | f(n) |
| 1 | a | n/b | a · f(n/b) |
| 2 | a² | n/b² | a² · f(n/b²) |
| k | aᵏ | n/bᵏ | aᵏ · f(n/bᵏ) |
| log_b n (leaves) | a^(log_b n) | 1 | a^(log_b n) · T(1) |

The size reaches 1 when bᵏ = n. That happens at depth k = log_b n. Counting level 0, the tree has **log_b n + 1 levels**. For n = 8 and b = 2 that is 3 + 1 = 4 levels.

### Why the Leaf Count Is n^(log_b a)

The number of leaves is a^(log_b n). This is always equal to **n^(log_b a)**, because both are b raised to (log_b a × log_b n).

Check it with a = 3, b = 2 and n = 8. The leaf count is 3^(log_2 8) = 3³ = 27. The other form gives 8^(log_2 3) = (2³)^(log_2 3) = (2^(log_2 3))³ = 3³ = 27. Both are 27.

Each leaf costs a constant, so the leaf level alone costs Θ(n^(log_b a)). This is the number we compare with f(n).

### The Ratio Between Levels

Take f(n) = n^c, which is a power of n. Level k does aᵏ × (n/bᵏ)^c = n^c × (a / b^c)ᵏ work. So each level is the one above it multiplied by the same **ratio r = a / b^c**.

- If r > 1, the work grows on the way down and the leaves win.
- If r = 1, every level does n^c work and all levels tie.
- If r < 1, the work shrinks on the way down and the root wins.

r > 1 means a > b^c. That is the same as c < log_b a. So the ratio test and the comparison of c with log_b a are the same test. For Merge Sort r = 2 / 2¹ = 1. That is why every level costs 8.

> **Note:** Real code splits 7 numbers into 3 and 4, not 3.5 and 3.5. Rounding the sizes up or down does not change the Θ answer. So the examples use powers of b to keep the numbers clean.

## 4. The Three Cases

Here are the three cases for **T(n) = a·T(n/b) + n^c**. Each one has a tree picture with n = 8, b = 2 and T(1) = 1. You can check every number by hand.

### Case 1 (The Leaves Win)

Rule: if **c < log_b a**, then **T(n) = Θ(n^(log_b a))**. The calls multiply faster than the inputs shrink, so the bottom of the tree does most of the work.

Example: T(n) = 8T(n/2) + n². Here a = 8, b = 2, c = 2 and log_2 8 = 3. Since 2 < 3 this is Case 1, so T(n) = Θ(n³). The ratio is r = 8 / 2² = 2, so each level doubles.

![8T(n/2) + n² on n = 8. Level 0 costs 64, level 1 costs 128 and level 2 costs 256. The leaves cost 512 and the total is 960](images/master-theorem/05-case-1-acac268f.png)

*In Case 1 each level doubles. The 512 leaves are more than half of the total 960.*

The leaf level alone is 512 = 8³ of the total 960. The total stays below 2 × 512, so the answer grows like n³.

### Case 2 (Every Level Ties)

Rule: if **c = log_b a**, then **T(n) = Θ(n^c · log n)**. Every level does the same work, and there are about log n levels.

Example: Binary Search, T(n) = T(n/2) + 1. Here a = 1 and b = 2. The extra work is f(n) = 1 = n⁰, so c = 0. Also log_2 1 = 0. Since 0 = 0 this is Case 2, so T(n) = Θ(n⁰ · log n) = Θ(log n).

![T(n/2) + 1 on n = 8. There is one call per level with sizes 8, 4, 2 and 1. Each call does work 1, so the total is 4 levels × 1 = 4 = log_2 8 + 1](images/master-theorem/06-case-2-e3b67d60.png)

*In Case 2 each level costs 1. So the total is the number of levels, which is 4.*

Merge Sort is Case 2 as well: c = 1 = log_2 2, so T(n) = Θ(n log n).

### Case 3 (The Root Wins)

Rule: if **c > log_b a**, then **T(n) = Θ(n^c)**. That is the same as Θ(f(n)). The combine step is so expensive that the first call dominates.

Example: T(n) = 2T(n/2) + n². Here a = 2, b = 2, c = 2 and log_2 2 = 1. Since 2 > 1 this is Case 3, so T(n) = Θ(n²). The ratio is r = 2 / 2² = 1/2, so each level halves.

![2T(n/2) + n² on n = 8. Level 0 costs 64, level 1 costs 32 and level 2 costs 16. The leaves cost 8 and the total is 120](images/master-theorem/07-case-3-0b8ebfe2.png)

*In Case 3 each level halves. The root alone is 64 of the total 120.*

| Case | Condition | Answer | Who does most work |
|---|---|---|---|
| 1 | c < log_b a | Θ(n^(log_b a)) | the leaves |
| 2 | c = log_b a | Θ(n^c · log n) | all levels equally |
| 3 | c > log_b a | Θ(n^c) = Θ(f(n)) | the root |

> 💡 **Smaller c: leaves win. Equal: multiply by log n. Bigger c: f(n) wins.**

When f(n) is not a plain power of n, the formal theorem uses **O** (grows at most like) and **Ω** (grows at least like). Case 1 needs f(n) = O(n^(log_b a − ε)) and Case 3 needs f(n) = Ω(n^(log_b a + ε)) for some fixed ε > 0. Case 2 needs f(n) = Θ(n^(log_b a)).

> **Note:** Case 3 also needs the **regularity condition**: a · f(n/b) ≤ k · f(n) for some constant k  log_b a it always holds, because a · (n/b)^c = (a / b^c) · n^c and a / b^c < 1.

## 5. Step by Step Example

Every Master Theorem question follows the same four steps. We will run them on **Karatsuba multiplication**. It multiplies two n digit numbers using 3 multiplications of n/2 digit numbers plus about n extra additions. So **T(n) = 3T(n/2) + n**.

![Read a, b and c from a·T(n/b) + n^c. Then ask if c < log_b a. Yes gives Case 1 Θ(n^(log_b a)). Otherwise ask if c = log_b a. Yes gives Case 2 Θ(n^c · log n) and no gives Case 3 Θ(n^c)](images/master-theorem/08-pick-case-d5561b41.png)

*The four steps as a decision chart.*

### Read the Three Numbers

There are 3 recursive calls, so a = 3. Each works on n/2 digits, so b = 2. The extra work is n = n¹, so c = 1.

### Compute log_b a

log_2 3 is the power of 2 that gives 3. 2¹ = 2 is too small and 2² = 4 is too big, so it is between 1 and 2. A calculator gives log_2 3 ≈ 1.58.

### Compare c With log_b a

c = 1 and log_b a ≈ 1.58, so c < log_b a. This is **Case 1**. The same check without logs: a = 3 is bigger than b^c = 2¹ = 2.

### Write the Answer

Case 1 gives **T(n) = Θ(n^(log_2 3)) ≈ Θ(n^1.58)**. That beats the school method of multiplication, which is Θ(n²).

### Check It With the Tree

The ratio is r = 3 / 2 = 1.5, so each level does 1.5 times the work of the one above. For n = 8 the levels cost 8, 12, 18 and 27.

![3T(n/2) + n on n = 8. Level 0 costs 8, level 1 costs 12 and level 2 costs 18. The leaves cost 27 and the total is 65. Also 27 = 8^(log_2 3)](images/master-theorem/09-karatsuba-ba72ec74.png)

*Karatsuba on n = 8. The 27 leaves form the biggest level, and 27 = 8^(log_2 3).*

The total is 8 + 12 + 18 + 27 = 65. The biggest level is the leaves with 27 = 3³ = 8^(log_2 3). That is exactly the leaf count from section 3. The code in the next section prints T(8) = 65 too.

### More Recurrences With the Same Steps

The table runs the same four steps on seven recurrences. The last column is the exact T(8) with T(1) = 1. The code below prints the same values.

| Recurrence | a, b, c | log_b a | Case | Answer | T(8) |
|---|---|---|---|---|---|
| 2T(n/2) + n | 2, 2, 1 | 1.00 | 2 | Θ(n log n) | 32 |
| T(n/2) + 1 | 1, 2, 0 | 0.00 | 2 | Θ(log n) | 4 |
| 8T(n/2) + n² | 8, 2, 2 | 3.00 | 1 | Θ(n³) | 960 |
| 2T(n/2) + n² | 2, 2, 2 | 1.00 | 3 | Θ(n²) | 120 |
| 3T(n/2) + n | 3, 2, 1 | 1.58 | 1 | Θ(n^1.58) | 65 |
| 7T(n/2) + n² | 7, 2, 2 | 2.81 | 1 | Θ(n^2.81) | 715 |
| 4T(n/2) + n | 4, 2, 1 | 2.00 | 1 | Θ(n²) | 120 |

Notice the last row. 4T(n/2) + n and 2T(n/2) + n² both give T(8) = 120. Both are Θ(n²) but for opposite reasons. In the first the leaves win, and in the second the root wins.

## 6. Code Implementation

The code has two parts. `mergeSort` sorts `arr[lo..hi]` and is the algorithm behind T(n) = 2T(n/2) + n. `masterCase` returns which case (1, 2 or 3) applies to T(n) = a·T(n/b) + n^c. `countWork` computes the exact T(n) with T(1) = 1, so you can check an answer by brute force. The `main` function sorts the example array and then prints the case and T(8) for the seven recurrences of section 5.

C# uses PascalCase names and calls the base `baseValue` because `base` is a keyword there. Python uses snake_case names.

**cpp**

```cpp
#include <cmath>
#include <cstdio>
#include <iostream>
#include <vector>
using namespace std;

void merge(vector<int>& arr, int lo, int mid, int hi) {
    vector<int> temp;
    int i = lo;
    int j = mid + 1;
    while (i <= mid && j <= hi) {
        if (arr[i] <= arr[j]) {
            temp.push_back(arr[i++]);
        } else {
            temp.push_back(arr[j++]);
        }
    }
    while (i <= mid) {
        temp.push_back(arr[i++]);
    }
    while (j <= hi) {
        temp.push_back(arr[j++]);
    }
    for (int k = 0; k < (int)temp.size(); k++) {
        arr[lo + k] = temp[k];
    }
}

void mergeSort(vector<int>& arr, int lo, int hi) {
    if (lo >= hi) {
        return;
    }
    int mid = lo + (hi - lo) / 2;
    mergeSort(arr, lo, mid);
    mergeSort(arr, mid + 1, hi);
    merge(arr, lo, mid, hi);
}

long long power(long long base, int exp) {
    long long result = 1;
    for (int i = 0; i < exp; i++) {
        result *= base;
    }
    return result;
}

double criticalExponent(long long a, long long b) {
    return log((double)a) / log((double)b);
}

int masterCase(long long a, long long b, int c) {
    long long bc = power(b, c);
    if (a > bc) {
        return 1;
    }
    if (a == bc) {
        return 2;
    }
    return 3;
}

long long countWork(long long a, long long b, int c, long long n) {
    if (n <= 1) {
        return 1;
    }
    return a * countWork(a, b, c, n / b) + power(n, c);
}

int main() {
    vector<int> arr = {5, 2, 8, 1, 9, 3, 7, 4};
    mergeSort(arr, 0, (int)arr.size() - 1);
    cout << "Sorted:";
    for (int x : arr) {
        cout << " " << x;
    }
    cout << "\n";
    long long rows[7][3] = {{2, 2, 1}, {1, 2, 0}, {8, 2, 2}, {2, 2, 2}, {3, 2, 1}, {7, 2, 2}, {4, 2, 1}};
    for (auto& r : rows) {
        long long a = r[0];
        long long b = r[1];
        int c = (int)r[2];
        printf("a = %lld, b = %lld, c = %d: log_b a = %.2f, Case %d, T(8) = %lld\n", a, b, c, criticalExponent(a, b), masterCase(a, b, c), countWork(a, b, c, 8));
    }
    return 0;
}

```

**java**

```java
public class Main {
    static void merge(int[] arr, int lo, int mid, int hi) {
        int[] temp = new int[hi - lo + 1];
        int i = lo;
        int j = mid + 1;
        int k = 0;
        while (i <= mid && j <= hi) {
            if (arr[i] <= arr[j]) {
                temp[k++] = arr[i++];
            } else {
                temp[k++] = arr[j++];
            }
        }
        while (i <= mid) {
            temp[k++] = arr[i++];
        }
        while (j <= hi) {
            temp[k++] = arr[j++];
        }
        for (k = 0; k < temp.length; k++) {
            arr[lo + k] = temp[k];
        }
    }

    static void mergeSort(int[] arr, int lo, int hi) {
        if (lo >= hi) {
            return;
        }
        int mid = lo + (hi - lo) / 2;
        mergeSort(arr, lo, mid);
        mergeSort(arr, mid + 1, hi);
        merge(arr, lo, mid, hi);
    }

    static long power(long base, int exp) {
        long result = 1;
        for (int i = 0; i < exp; i++) {
            result *= base;
        }
        return result;
    }

    static double criticalExponent(long a, long b) {
        return Math.log(a) / Math.log(b);
    }

    static int masterCase(long a, long b, int c) {
        long bc = power(b, c);
        if (a > bc) {
            return 1;
        }
        if (a == bc) {
            return 2;
        }
        return 3;
    }

    static long countWork(long a, long b, int c, long n) {
        if (n <= 1) {
            return 1;
        }
        return a * countWork(a, b, c, n / b) + power(n, c);
    }

    public static void main(String[] args) {
        int[] arr = {5, 2, 8, 1, 9, 3, 7, 4};
        mergeSort(arr, 0, arr.length - 1);
        StringBuilder sb = new StringBuilder("Sorted:");
        for (int x : arr) {
            sb.append(" ").append(x);
        }
        System.out.println(sb);
        long[][] rows = {{2, 2, 1}, {1, 2, 0}, {8, 2, 2}, {2, 2, 2}, {3, 2, 1}, {7, 2, 2}, {4, 2, 1}};
        for (long[] r : rows) {
            long a = r[0];
            long b = r[1];
            int c = (int) r[2];
            System.out.println(String.format(java.util.Locale.ROOT, "a = %d, b = %d, c = %d: log_b a = %.2f, Case %d, T(8) = %d", a, b, c, criticalExponent(a, b), masterCase(a, b, c), countWork(a, b, c, 8)));
        }
    }
}

```

**python**

```python
import math


def merge(arr, lo, mid, hi):
    temp = []
    i = lo
    j = mid + 1
    while i <= mid and j <= hi:
        if arr[i] <= arr[j]:
            temp.append(arr[i])
            i += 1
        else:
            temp.append(arr[j])
            j += 1
    while i <= mid:
        temp.append(arr[i])
        i += 1
    while j <= hi:
        temp.append(arr[j])
        j += 1
    for k in range(len(temp)):
        arr[lo + k] = temp[k]


def merge_sort(arr, lo, hi):
    if lo >= hi:
        return
    mid = lo + (hi - lo) // 2
    merge_sort(arr, lo, mid)
    merge_sort(arr, mid + 1, hi)
    merge(arr, lo, mid, hi)


def power(base, exp):
    result = 1
    for _ in range(exp):
        result *= base
    return result


def critical_exponent(a, b):
    return math.log(a) / math.log(b)


def master_case(a, b, c):
    bc = power(b, c)
    if a > bc:
        return 1
    if a == bc:
        return 2
    return 3


def count_work(a, b, c, n):
    if n <= 1:
        return 1
    return a * count_work(a, b, c, n // b) + power(n, c)


def main():
    arr = [5, 2, 8, 1, 9, 3, 7, 4]
    merge_sort(arr, 0, len(arr) - 1)
    print("Sorted: " + " ".join(str(x) for x in arr))
    rows = [(2, 2, 1), (1, 2, 0), (8, 2, 2), (2, 2, 2), (3, 2, 1), (7, 2, 2), (4, 2, 1)]
    for a, b, c in rows:
        print(f"a = {a}, b = {b}, c = {c}: log_b a = {critical_exponent(a, b):.2f}, Case {master_case(a, b, c)}, T(8) = {count_work(a, b, c, 8)}")


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    static void Merge(int[] arr, int lo, int mid, int hi)
    {
        int[] temp = new int[hi - lo + 1];
        int i = lo;
        int j = mid + 1;
        int k = 0;
        while (i <= mid && j <= hi)
        {
            if (arr[i] <= arr[j])
            {
                temp[k++] = arr[i++];
            }
            else
            {
                temp[k++] = arr[j++];
            }
        }
        while (i <= mid)
        {
            temp[k++] = arr[i++];
        }
        while (j <= hi)
        {
            temp[k++] = arr[j++];
        }
        for (k = 0; k < temp.Length; k++)
        {
            arr[lo + k] = temp[k];
        }
    }

    static void MergeSort(int[] arr, int lo, int hi)
    {
        if (lo >= hi)
        {
            return;
        }
        int mid = lo + (hi - lo) / 2;
        MergeSort(arr, lo, mid);
        MergeSort(arr, mid + 1, hi);
        Merge(arr, lo, mid, hi);
    }

    static long Power(long baseValue, int exp)
    {
        long result = 1;
        for (int i = 0; i < exp; i++)
        {
            result *= baseValue;
        }
        return result;
    }

    static double CriticalExponent(long a, long b)
    {
        return Math.Log(a) / Math.Log(b);
    }

    static int MasterCase(long a, long b, int c)
    {
        long bc = Power(b, c);
        if (a > bc)
        {
            return 1;
        }
        if (a == bc)
        {
            return 2;
        }
        return 3;
    }

    static long CountWork(long a, long b, int c, long n)
    {
        if (n <= 1)
        {
            return 1;
        }
        return a * CountWork(a, b, c, n / b) + Power(n, c);
    }

    static void Main()
    {
        int[] arr = { 5, 2, 8, 1, 9, 3, 7, 4 };
        MergeSort(arr, 0, arr.Length - 1);
        Console.WriteLine("Sorted: " + string.Join(" ", arr));
        long[,] rows = { { 2, 2, 1 }, { 1, 2, 0 }, { 8, 2, 2 }, { 2, 2, 2 }, { 3, 2, 1 }, { 7, 2, 2 }, { 4, 2, 1 } };
        for (int r = 0; r < rows.GetLength(0); r++)
        {
            long a = rows[r, 0];
            long b = rows[r, 1];
            int c = (int)rows[r, 2];
            string exponent = CriticalExponent(a, b).ToString("F2", CultureInfo.InvariantCulture);
            Console.WriteLine("a = " + a + ", b = " + b + ", c = " + c + ": log_b a = " + exponent + ", Case " + MasterCase(a, b, c) + ", T(8) = " + CountWork(a, b, c, 8));
        }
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

func merge(arr []int, lo, mid, hi int) {
	temp := make([]int, 0, hi-lo+1)
	i := lo
	j := mid + 1
	for i <= mid && j <= hi {
		if arr[i] <= arr[j] {
			temp = append(temp, arr[i])
			i++
		} else {
			temp = append(temp, arr[j])
			j++
		}
	}
	for i <= mid {
		temp = append(temp, arr[i])
		i++
	}
	for j <= hi {
		temp = append(temp, arr[j])
		j++
	}
	for k := 0; k < len(temp); k++ {
		arr[lo+k] = temp[k]
	}
}

func mergeSort(arr []int, lo, hi int) {
	if lo >= hi {
		return
	}
	mid := lo + (hi-lo)/2
	mergeSort(arr, lo, mid)
	mergeSort(arr, mid+1, hi)
	merge(arr, lo, mid, hi)
}

func power(base int64, exp int) int64 {
	result := int64(1)
	for i := 0; i < exp; i++ {
		result *= base
	}
	return result
}

func criticalExponent(a, b int64) float64 {
	return math.Log(float64(a)) / math.Log(float64(b))
}

func masterCase(a, b int64, c int) int {
	bc := power(b, c)
	if a > bc {
		return 1
	}
	if a == bc {
		return 2
	}
	return 3
}

func countWork(a, b int64, c int, n int64) int64 {
	if n <= 1 {
		return 1
	}
	return a*countWork(a, b, c, n/b) + power(n, c)
}

func main() {
	arr := []int{5, 2, 8, 1, 9, 3, 7, 4}
	mergeSort(arr, 0, len(arr)-1)
	fmt.Print("Sorted:")
	for _, x := range arr {
		fmt.Print(" ", x)
	}
	fmt.Println()
	rows := [][3]int64{{2, 2, 1}, {1, 2, 0}, {8, 2, 2}, {2, 2, 2}, {3, 2, 1}, {7, 2, 2}, {4, 2, 1}}
	for _, r := range rows {
		a := r[0]
		b := r[1]
		c := int(r[2])
		fmt.Printf("a = %d, b = %d, c = %d: log_b a = %.2f, Case %d, T(8) = %d\n", a, b, c, criticalExponent(a, b), masterCase(a, b, c), countWork(a, b, c, 8))
	}
}

```

- In `mergeSort` there are two recursive calls, so a = 2. Each gets half of the range, so b = 2. `merge` moves each of the n cells into `temp` and back once. So f(n) = Θ(n), which we write as n.
- `mid = lo + (hi − lo) / 2` splits an odd range into sizes that differ by one. As section 3 says, this rounding does not change Θ(n log n).
- `masterCase` compares a with b^c instead of c with log_b a. It expects c to be a whole number. Both tests are the same, but whole numbers avoid rounding errors: log_2 8 may come out as 2.9999999 in floating point.
- `criticalExponent` returns log_b a as ln a / ln b. It is only used for printing, for example 1.58 for a = 3 and b = 2.
- `countWork` follows the recurrence directly. It returns 1 for n ≤ 1. Otherwise it returns a times the work for n/b plus n^c. It is exact when n is a power of b.
- Sorting [5, 2, 8, 1, 9, 3, 7, 4] gives [1, 2, 3, 4, 5, 7, 8, 9]. `masterCase(3, 2, 1)` returns 1 and `countWork(3, 2, 1, 8)` returns 65. That matches the dry run, and the output line for a = 3, b = 2, c = 1 shows Case 1 and T(8) = 65.

## 7. Quick Reference

These recurrences come up again and again. Learn to read a, b and c from each one.

| Algorithm | Recurrence | Case | Time |
|---|---|---|---|
| Binary Search | T(n/2) + 1 | 2 | Θ(log n) |
| Merge Sort | 2T(n/2) + n | 2 | Θ(n log n) |
| Quick Sort (perfect pivot) | 2T(n/2) + n | 2 | Θ(n log n) |
| Balanced tree traversal | 2T(n/2) + 1 | 1 | Θ(n) |
| Karatsuba multiplication | 3T(n/2) + n | 1 | Θ(n^1.58) |
| Strassen matrix multiply | 7T(n/2) + n² | 1 | Θ(n^2.81) |
| Recursive linear search | T(n − 1) + 1 | does not apply | Θ(n) by unrolling |

Quick Sort only fits 2T(n/2) + n when every pivot splits the array exactly in half. Its worst case is T(n − 1) + n = Θ(n²). Its average case Θ(n log n) is proven with a different recurrence that averages over all pivot positions.

Strassen runs in Θ(n^(log_2 7)) and log_2 7 ≈ 2.81. That is why it beats the simple 8T(n/2) + n² matrix method, which is Θ(n³).

## 8. Common Mistakes

These are the slips beginners make most often with the Master Theorem.

- **Using it when the size goes down by subtraction.** T(n) = T(n − 1) + 1 has no b. Fix: the theorem needs n/b. Unroll it instead: T(n − 1) + 1 is Θ(n) and 2T(n − 1) + 1 is Θ(2ⁿ).
- **Mixing up a and b.** Binary Search looks at two halves but calls itself only once, so a = 1, not 2. Fix: a counts the recursive calls that really run. b is how much the input shrinks.
- **Comparing f(n) with n instead of n^(log_b a).** In 4T(n/2) + n the f(n) = n looks like Merge Sort. But log_2 4 = 2, so it is Case 1 and Θ(n²). Fix: always compute log_b a first.
- **Forgetting the log n in Case 2.** Merge Sort is Θ(n log n), not Θ(n). Fix: when c = log_b a, multiply by log n.
- **Using it for unequal parts.** T(n) = T(n/3) + T(2n/3) + n has two sizes, so there is no single b. Fix: draw a recursion tree or use the Akra Bazzi method. Here every level costs at most n and there are about log n levels, so it is Θ(n log n).
- **Forcing a log factor into a case.** In 2T(n/2) + n log n the f(n) = n log n is bigger than n. But it is not bigger by a power of n, so it is not Case 3. Fix: use the extended Case 2 rule. f(n) = Θ(n^(log_b a) · logᵏ n) gives Θ(n^(log_b a) · logᵏ⁺¹ n). Here that is Θ(n log² n).

## 9. When To Use It

Look for these signals in the problem or in your own code.

- On each call the function calls itself a fixed number of times (a).
- Every call gets an input that is a fixed fraction n/b of the original, such as half or a third.
- Outside the recursive calls the work is a simple function of n, such as 1, n, n² or n log n.
- You are asked "what is the time complexity of this recursive solution" or "solve this recurrence".

![First ask if each call divides n by a constant b. If not, unroll it or draw a recursion tree. If it does but the a calls are not all of size n/b, use a recursion tree or Akra Bazzi. Otherwise use the Master Theorem](images/master-theorem/10-when-to-use-78445348.png)

*First check that n is divided by b. Then check that all calls have the same size.*

### Classic Problems

- Time complexity of Merge Sort, 2T(n/2) + n → Θ(n log n)
- Time complexity of Binary Search, T(n/2) + 1 → Θ(log n)
- Maximum subarray by divide and conquer, 2T(n/2) + n → Θ(n log n)
- Karatsuba multiplication, 3T(n/2) + n → Θ(n^1.58)
- Strassen matrix multiplication, 7T(n/2) + n² → Θ(n^2.81)

## 10. Key Takeaways

- The Master Theorem solves recurrences of the shape T(n) = a·T(n/b) + f(n). That means a calls on size n/b each, plus f(n) extra work.
- The recursion tree has log_b n + 1 levels and n^(log_b a) leaves.
- Compare f(n) = n^c with n^(log_b a). Leaves bigger: Θ(n^(log_b a)). Equal: Θ(n^c · log n). Root bigger: Θ(f(n)).
- For f(n) = n^c the test is simply a compared with b^c. If a is bigger it is Case 1. Equal means Case 2 and smaller means Case 3.
- Merge Sort and Binary Search are Case 2. Karatsuba and Strassen are Case 1. 2T(n/2) + n² is Case 3.
- It does not apply to T(n − 1) style recurrences or to parts of different sizes. Use unrolling, a recursion tree or Akra Bazzi there.
