# Introduction to Meet in the Middle

*Advanced Topics › Meet in the Middle*

> Halve an exponential search by solving two halves and combining them cleverly

Source: https://algorithmxlr8.io/dsa-topic/advanced-topics-meet-in-the-middle

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/advanced-topics-meet-in-the-middle-45baded9e2a186ea2ac4.mp4)

[![Video lesson](images/advanced-topics-meet-in-the-middle/video-poster.webp)](https://media.algorithmxlr8.io/dsa/advanced-topics-meet-in-the-middle-45baded9e2a186ea2ac4.mp4)

## Introduction

**Meet in the middle** is a technique for search problems that try every subset of a set. You split the items into two halves, solve each half on its own and then join the two partial answers.

Think of two friends who start walking towards each other from two ends of a long road. Each one covers only half the distance. They still meet, and the total time is far less than one person walking the whole road.

Plain brute force over n items checks 2^n subsets. Meet in the middle checks about 2 × 2^(n/2) half subsets plus some fast searching. At n = 40 that turns about 1.1 trillion subsets into about 2 million half sums. That is why it shows up in contests and interviews whenever n is around 40.

By the end of this doc you will be able to spot a meet in the middle problem and code it in O(2^(n/2) × n) time.

![The items 3, 34, 4, 12 split into a left half 3, 34 and a right half 4, 12. The left sums are 0, 3, 34, 37 and the right sums are 0, 4, 12, 16. The pair 0 and 16 meets the target 16](images/advanced-topics-meet-in-the-middle/01-overview-1d468f11.png)

*Split the items, list the sums of each half, then join one left sum with one right sum.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. It is called **subset sum**. Given `a = [3, 34, 4, 12]` and `target = 16`, is there a subset whose numbers add up to exactly 16?

A **subset** is any group of items picked from the set, in any number. Picking nothing is also a subset, called the **empty subset**, and its sum is 0.

### The Naive Way

Every item is either taken or skipped. That gives 2 choices per item, so n items have 2 × 2 × ... × 2 = 2^n subsets. For our 4 numbers that is 2^4 = 16 subsets.

The naive way adds up each of the 16 subsets and compares the sum with 16. Here are all 16 sums in sorted order: 0, 3, 4, 7, 12, 15, 16, 19, 34, 37, 38, 41, 46, 49, 50, 53. The sum 16 comes from 4 + 12, so the answer is yes.

### Why the Naive Way Is Slow

Each subset needs up to n additions, so the naive way costs **O(2^n × n)**. Every extra item doubles the number of subsets.

![4 items give 16 subsets, 20 items give about 1 million and 40 items give about 1.1 trillion](images/advanced-topics-meet-in-the-middle/02-growth-f9ae07ee.png)

*The number of subsets doubles with every new item.*

At n = 20 there are 2^20 = 1,048,576 subsets, which a computer handles in a blink. At n = 40 there are 2^40, about 1.1 trillion. With 40 additions each that is about 44 trillion steps. Brute force cannot finish that in a time limit.

## 2. The Core Idea

Every subset of the whole set can be cut into two pieces. One piece holds the chosen items from the left half and the other holds the chosen items from the right half.

So the sum of any subset is a **left sum** plus a **right sum**. We can list all left sums and all right sums separately. Then we only need to find one left sum s and one right sum that add up to the target.

![40 items with about 1.1 trillion subsets split into two halves of 20 items. Each half has about 1 million sums and the two lists are matched so that left sum plus right sum equals the target](images/advanced-topics-meet-in-the-middle/03-core-idea-aa312442.png)

*Two lists of about 1 million sums replace 1.1 trillion subsets.*

For a fixed left sum s the right sum must be exactly `target − s`. We call this value `need`. If we keep the right sums sorted, binary search tells us in about n/2 steps whether `need` is there.

> 💡 **Every subset = a left part + a right part.** List both halves, then for each left sum s look for target − s among the right sums.

Why is this always correct? Each left sum comes from a real subset of the left half. Each right sum comes from a real subset of the right half. Joining any two of them gives a real subset of the whole set, and every subset of the whole set is formed this way exactly once.

The win is in the exponent. Each half has only n/2 items, so each list has 2^(n/2) sums. Since 2^(n/2) × 2^(n/2) = 2^n, a list of 2^(n/2) is the square root of the full search.

## 3. Splitting the Problem in Half

Cut the array at `mid = n / 2` using integer division. The left half is `a[0]` to `a[mid − 1]` and the right half is `a[mid]` to `a[n − 1]`.

![The array 3, 34, 4, 12 with indices 0 and 1 in the left half and indices 2 and 3 in the right half. mid is 4 / 2 = 2](images/advanced-topics-meet-in-the-middle/04-split-dee77283.png)

*With n = 4 the cut is at mid = 2.*

For `a = [3, 34, 4, 12]` we get `mid = 2`. The left half is 3, 34 and the right half is 4, 12. If n is odd the right half simply gets one item more. Which item goes where does not change the answer.

### List Every Subset Sum of a Half

Inside one half, each item is again taken or skipped. The tree below shows all 4 choices for the left half 3, 34. Each leaf at the bottom is one subset sum.

![A take or skip tree for 3 and 34 starting from sum 0. The four leaves are 0, 34, 3 and 37](images/advanced-topics-meet-in-the-middle/05-take-skip-835f68e2.png)

*Two take or skip choices give 4 leaves: 0, 34, 3 and 37.*

### Use a Bitmask for the Choices

In code we do not draw a tree. We use a **bitmask**, which is a number whose binary bits say which items are taken. If bit i of the mask is 1 then item i is taken. With h items the masks run from 0 to 2^h − 1.

| mask | binary | items taken | left sum |
|---|---|---|---|
| 0 | 00 | none | 0 |
| 1 | 01 | 3 | 3 |
| 2 | 10 | 34 | 34 |
| 3 | 11 | 3 and 34 | 37 |

So the left half gives `A = [0, 3, 34, 37]`. The same steps on 4, 12 give `B = [0, 4, 12, 16]`. Each list has 2^2 = 4 sums. Note that mask 0 gives the empty subset with sum 0, and we must keep it.

> **Note:** A half with h items always gives exactly 2^h sums, even when some sums repeat. Two different subsets can have the same sum, so keep every copy if you need to count subsets later.

## 4. Combining the Two Halves

Now we join the two lists. For each left sum s we compute `need = target − s` and ask one question: is `need` in B?

![Take one left sum s and compute need as target minus s. Binary search need in the sorted right list. If it is found the two parts reach the target](images/advanced-topics-meet-in-the-middle/06-combine-bdaff63f.png)

*Each left sum turns into one search in the right list.*

### Sort Once and Binary Search

Sort B one time. Then use a **lower bound** search. `lowerBound(B, x)` returns the first index j where `B[j] ≥ x`. If no such index exists it returns the length of B.

After the search there are only two cases. If j is inside B and `B[j] == need`, the value is present. Otherwise need is not in B. Every value before j is smaller than need, and `B[j]` and everything after it are bigger.

| Way to search B | Cost per search | Total combine cost |
|---|---|---|
| Scan B from start to end | O(2^(n/2)) | O(2^n), no better than brute force |
| Sort B, then binary search | O(n) | O(2^(n/2) × n) |
| Put B in a hash set | O(1) on average | O(2^(n/2)) on average |

Binary search on 2^(n/2) values takes about log(2^(n/2)) = n/2 steps, which is O(n). A hash set is faster on average for an exact match. The sorted list is still worth learning first, because it also answers "closest sum" and "how many" questions that a hash set cannot.

> 💡 **The combine step decides the speed.** Never scan the second list for every left sum. Sort it once and binary search, or use a hash set.

## 5. Step by Step Example

Let us run the whole method on `a = [3, 34, 4, 12]` with `target = 16`. We already have `A = [0, 3, 34, 37]` and `B = [0, 4, 12, 16]`. B is already in sorted order.

### Search for 16

Take the first left sum s = 0. Then need = 16 − 0 = 16. The values 0, 4 and 12 are all smaller than 16, so `lowerBound` returns j = 3. `B[3]` is 16, which equals need.

![Sorted right sums 0, 4, 12, 16. Values at j = 0 to 2 are smaller than 16 and the pointer j = 3 lands on 16. With left sum 0, need is 16 and it is found](images/advanced-topics-meet-in-the-middle/07-found-8129fcb5.png)

*need = 16 is found at j = 3, so the answer is true.*

We found a match on the very first left sum, so the function returns **true**. The subset is nothing from the left half plus 4 and 12 from the right half: 0 + 4 + 12 = 16.

| Step | s | need | j | B[j] | Result |
|---|---|---|---|---|---|
| 1 | 0 | 16 − 0 = 16 | 3 | 16 | found, return true |

### A Target That Fails

Now try `target = 30` on the same lists. No subset of 3, 34, 4, 12 adds up to 30, so every search must fail.

For s = 0 the need is 30. Every value in B is smaller than 30, so j = 4. That is past the end of B, so 30 is not there. For s = 3 the need is 27 and the same thing happens.

![Sorted right sums 0, 4, 12, 16 are all smaller than 27, so j = 4 lands past the end. With target 30 and left sum 3, need is 27 and it is not found](images/advanced-topics-meet-in-the-middle/08-not-found-d7f6c6b5.png)

*need = 27 is bigger than every right sum, so j = 4 falls past the end.*

For s = 34 the need is 30 − 34 = −4. The first value ≥ −4 is `B[0] = 0`, so j = 0. But 0 ≠ −4, so it is not found. For s = 37 the need is −7, and again j = 0 holds 0, which is not −7.

| Step | s | need | j | B[j] | Result |
|---|---|---|---|---|---|
| 1 | 0 | 30 | 4 | past the end | not found |
| 2 | 3 | 27 | 4 | past the end | not found |
| 3 | 34 | −4 | 0 | 0 | not found, 0 ≠ −4 |
| 4 | 37 | −7 | 0 | 0 | not found, 0 ≠ −7 |

All 4 left sums failed, so the answer for 30 is **false**. In total we built 4 + 4 = 8 half sums and did 4 searches. Brute force would have built all 16 full subsets. The saving looks small here, but at n = 40 it is the difference between about 2 million sums and 1.1 trillion subsets.

## 6. Code Implementation

`subsetSums` returns all 2^h subset sums of one half. `lowerBound` returns the first index whose value is ≥ x. `subsetSumMITM` answers whether some subset adds up to `target`. `countSubsetsMITM` counts how many subsets do, which we explain in section 8.

C# uses PascalCase names and Python uses snake_case names. All sums use a 64 bit type, because the sum of 40 large numbers does not fit in a 32 bit int.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

vector<long long> subsetSums(const vector<int>& items) {
    int h = items.size();
    vector<long long> sums;
    for (int mask = 0; mask < (1 << h); mask++) {
        long long total = 0;
        for (int i = 0; i < h; i++) {
            if (mask & (1 << i)) {
                total += items[i];
            }
        }
        sums.push_back(total);
    }
    return sums;
}

int lowerBound(const vector<long long>& b, long long x) {
    int lo = 0;
    int hi = b.size();
    while (lo < hi) {
        int mid = lo + (hi - lo) / 2;
        if (b[mid] < x) {
            lo = mid + 1;
        } else {
            hi = mid;
        }
    }
    return lo;
}

bool subsetSumMITM(const vector<int>& a, long long target) {
    int mid = a.size() / 2;
    vector<int> leftHalf(a.begin(), a.begin() + mid);
    vector<int> rightHalf(a.begin() + mid, a.end());
    vector<long long> A = subsetSums(leftHalf);
    vector<long long> B = subsetSums(rightHalf);
    sort(B.begin(), B.end());
    for (long long s : A) {
        long long need = target - s;
        int j = lowerBound(B, need);
        if (j < (int)B.size() && B[j] == need) {
            return true;
        }
    }
    return false;
}

long long countSubsetsMITM(const vector<int>& a, long long target) {
    int mid = a.size() / 2;
    vector<int> leftHalf(a.begin(), a.begin() + mid);
    vector<int> rightHalf(a.begin() + mid, a.end());
    vector<long long> A = subsetSums(leftHalf);
    vector<long long> B = subsetSums(rightHalf);
    sort(B.begin(), B.end());
    long long count = 0;
    for (long long s : A) {
        long long need = target - s;
        count += lowerBound(B, need + 1) - lowerBound(B, need);
    }
    return count;
}

int main() {
    vector<int> a = {3, 34, 4, 12};
    cout << boolalpha;
    cout << subsetSumMITM(a, 16) << endl;
    cout << subsetSumMITM(a, 30) << endl;
    vector<int> b = {1, 2, 3, 4};
    cout << countSubsetsMITM(b, 5) << endl;
    return 0;
}

```

**java**

```java
import java.util.Arrays;

public class Main {
    static long[] subsetSums(int[] items) {
        int h = items.length;
        long[] sums = new long[1 << h];
        for (int mask = 0; mask < (1 << h); mask++) {
            long total = 0;
            for (int i = 0; i < h; i++) {
                if ((mask & (1 << i)) != 0) {
                    total += items[i];
                }
            }
            sums[mask] = total;
        }
        return sums;
    }

    static int lowerBound(long[] b, long x) {
        int lo = 0;
        int hi = b.length;
        while (lo < hi) {
            int mid = lo + (hi - lo) / 2;
            if (b[mid] < x) {
                lo = mid + 1;
            } else {
                hi = mid;
            }
        }
        return lo;
    }

    static boolean subsetSumMITM(int[] a, long target) {
        int mid = a.length / 2;
        long[] A = subsetSums(Arrays.copyOfRange(a, 0, mid));
        long[] B = subsetSums(Arrays.copyOfRange(a, mid, a.length));
        Arrays.sort(B);
        for (long s : A) {
            long need = target - s;
            int j = lowerBound(B, need);
            if (j < B.length && B[j] == need) {
                return true;
            }
        }
        return false;
    }

    static long countSubsetsMITM(int[] a, long target) {
        int mid = a.length / 2;
        long[] A = subsetSums(Arrays.copyOfRange(a, 0, mid));
        long[] B = subsetSums(Arrays.copyOfRange(a, mid, a.length));
        Arrays.sort(B);
        long count = 0;
        for (long s : A) {
            long need = target - s;
            count += lowerBound(B, need + 1) - lowerBound(B, need);
        }
        return count;
    }

    public static void main(String[] args) {
        int[] a = {3, 34, 4, 12};
        System.out.println(subsetSumMITM(a, 16));
        System.out.println(subsetSumMITM(a, 30));
        int[] b = {1, 2, 3, 4};
        System.out.println(countSubsetsMITM(b, 5));
    }
}

```

**python**

```python
def subset_sums(items):
    h = len(items)
    sums = []
    for mask in range(1 << h):
        total = 0
        for i in range(h):
            if mask & (1 << i):
                total += items[i]
        sums.append(total)
    return sums


def lower_bound(b, x):
    lo = 0
    hi = len(b)
    while lo < hi:
        mid = (lo + hi) // 2
        if b[mid] < x:
            lo = mid + 1
        else:
            hi = mid
    return lo


def subset_sum_mitm(a, target):
    mid = len(a) // 2
    A = subset_sums(a[:mid])
    B = sorted(subset_sums(a[mid:]))
    for s in A:
        need = target - s
        j = lower_bound(B, need)
        if j < len(B) and B[j] == need:
            return True
    return False


def count_subsets_mitm(a, target):
    mid = len(a) // 2
    A = subset_sums(a[:mid])
    B = sorted(subset_sums(a[mid:]))
    count = 0
    for s in A:
        need = target - s
        count += lower_bound(B, need + 1) - lower_bound(B, need)
    return count


if __name__ == "__main__":
    a = [3, 34, 4, 12]
    print(subset_sum_mitm(a, 16))
    print(subset_sum_mitm(a, 30))
    b = [1, 2, 3, 4]
    print(count_subsets_mitm(b, 5))

```

**csharp**

```csharp
using System;
using System.Linq;

public class Program
{
    static long[] SubsetSums(int[] items)
    {
        int h = items.Length;
        long[] sums = new long[1 << h];
        for (int mask = 0; mask < (1 << h); mask++)
        {
            long total = 0;
            for (int i = 0; i < h; i++)
            {
                if ((mask & (1 << i)) != 0)
                {
                    total += items[i];
                }
            }
            sums[mask] = total;
        }
        return sums;
    }

    static int LowerBound(long[] b, long x)
    {
        int lo = 0;
        int hi = b.Length;
        while (lo < hi)
        {
            int mid = lo + (hi - lo) / 2;
            if (b[mid] < x)
            {
                lo = mid + 1;
            }
            else
            {
                hi = mid;
            }
        }
        return lo;
    }

    static bool SubsetSumMITM(int[] a, long target)
    {
        int mid = a.Length / 2;
        long[] A = SubsetSums(a.Take(mid).ToArray());
        long[] B = SubsetSums(a.Skip(mid).ToArray());
        Array.Sort(B);
        foreach (long s in A)
        {
            long need = target - s;
            int j = LowerBound(B, need);
            if (j < B.Length && B[j] == need)
            {
                return true;
            }
        }
        return false;
    }

    static long CountSubsetsMITM(int[] a, long target)
    {
        int mid = a.Length / 2;
        long[] A = SubsetSums(a.Take(mid).ToArray());
        long[] B = SubsetSums(a.Skip(mid).ToArray());
        Array.Sort(B);
        long count = 0;
        foreach (long s in A)
        {
            long need = target - s;
            count += LowerBound(B, need + 1) - LowerBound(B, need);
        }
        return count;
    }

    static void Main()
    {
        int[] a = { 3, 34, 4, 12 };
        Console.WriteLine(SubsetSumMITM(a, 16));
        Console.WriteLine(SubsetSumMITM(a, 30));
        int[] b = { 1, 2, 3, 4 };
        Console.WriteLine(CountSubsetsMITM(b, 5));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

func subsetSums(items []int) []int64 {
	h := len(items)
	sums := make([]int64, 0, 1<<h)
	for mask := 0; mask < (1 << h); mask++ {
		var total int64
		for i := 0; i < h; i++ {
			if mask&(1<<i) != 0 {
				total += int64(items[i])
			}
		}
		sums = append(sums, total)
	}
	return sums
}

func lowerBound(b []int64, x int64) int {
	lo := 0
	hi := len(b)
	for lo < hi {
		mid := lo + (hi-lo)/2
		if b[mid] < x {
			lo = mid + 1
		} else {
			hi = mid
		}
	}
	return lo
}

func subsetSumMITM(a []int, target int64) bool {
	mid := len(a) / 2
	A := subsetSums(a[:mid])
	B := subsetSums(a[mid:])
	sort.Slice(B, func(i, j int) bool { return B[i] < B[j] })
	for _, s := range A {
		need := target - s
		j := lowerBound(B, need)
		if j < len(B) && B[j] == need {
			return true
		}
	}
	return false
}

func countSubsetsMITM(a []int, target int64) int64 {
	mid := len(a) / 2
	A := subsetSums(a[:mid])
	B := subsetSums(a[mid:])
	sort.Slice(B, func(i, j int) bool { return B[i] < B[j] })
	var count int64
	for _, s := range A {
		need := target - s
		count += int64(lowerBound(B, need+1) - lowerBound(B, need))
	}
	return count
}

func main() {
	a := []int{3, 34, 4, 12}
	fmt.Println(subsetSumMITM(a, 16))
	fmt.Println(subsetSumMITM(a, 30))
	b := []int{1, 2, 3, 4}
	fmt.Println(countSubsetsMITM(b, 5))
}

```

- The outer loop in `subsetSums` runs `mask` from 0 to 2^h − 1. Bit i of `mask` decides whether `items[i]` is added. Mask 0 gives the empty subset with sum 0.
- `mid = n / 2` cuts the array into two halves. The left half is `a[0..mid − 1]` and the right half is the rest.
- Only `B` is sorted. `A` is just scanned, so its order does not matter.
- For each left sum `s` we compute `need = target − s`. Then `j = lowerBound(B, need)`, and need is present only when j is inside B and `B[j] == need`.
- In `countSubsetsMITM`, `lowerBound(B, need + 1) − lowerBound(B, need)` is the number of copies of need in B. That works because all sums are whole numbers.
- In `main`, `subsetSumMITM([3, 34, 4, 12], 16)` prints true and the same call with 30 prints false. `countSubsetsMITM([1, 2, 3, 4], 5)` prints 2. Python and C# print True and False with a capital letter.

## 7. Reconstructing the Actual Subset

Often a question wants the chosen items, not only yes or no. For that, store each right sum together with the bitmask that made it. Sort these pairs by sum and search them the same way.

When a left sum matches, you know its left mask from the loop. The matching right pair gives the right mask. Each set bit in a mask names one chosen item of that half.

![Left mask 00 picks nothing with sum 0. Right mask 11 picks 4 and 12 with sum 16. Together they form the subset 4 and 12 with sum 16](images/advanced-topics-meet-in-the-middle/09-reconstruct-33a69c53.png)

*Two masks together name every chosen item.*

In our example the match was s = 0 with mask 00 on the left. On the right, 16 came from mask 11 in binary, which is 3. Bits 0 and 1 are set, so the right items 4 and 12 were taken. The subset is {4, 12}.

| Half | Mask | Items taken | Sum |
|---|---|---|---|
| Left: 3, 34 | 00 | none | 0 |
| Right: 4, 12 | 11 | 4 and 12 | 16 |
| Whole set | both masks | 4 and 12 | 16 |

## 8. Common Variations

The same split and join pattern solves many related questions. Only the combine step changes.

### Count the Subsets

To count how many subsets reach the target, do not stop at the first match. For each left sum, add the number of times `need` appears in B. With a sorted B that number is `lowerBound(B, need + 1) − lowerBound(B, need)`.

Take `a = [1, 2, 3, 4]` and `target = 5`. The left half 1, 2 gives `A = [0, 1, 2, 3]`. The right half 3, 4 gives `B = [0, 3, 4, 7]`.

![Sorted right sums 0, 3, 4, 7. lowerBound of 4 is 2 and lowerBound of 5 is 3. With left sum 1 and need 4 the count grows by 3 minus 2 = 1](images/advanced-topics-meet-in-the-middle/10-count-b4570002.png)

*For s = 1 the value 4 appears once, at j = 2.*

| s | need | lowerBound(need) | lowerBound(need + 1) | Copies | Subset |
|---|---|---|---|---|---|
| 0 | 5 | 3 | 3 | 0 | none |
| 1 | 4 | 2 | 3 | 1 | 1 + 4 |
| 2 | 3 | 1 | 2 | 1 | 2 + 3 |
| 3 | 2 | 1 | 1 | 0 | none |

The total is 0 + 1 + 1 + 0 = **2**. The two subsets are {1, 4} and {2, 3}. This is exactly what `countSubsetsMITM` prints.

### Closest Subset Sum

Some questions ask for the subset sum closest to a goal. For each left sum s, let j = `lowerBound(B, goal − s)`. The best right sum is either `B[j]` or `B[j − 1]`. The first is the smallest value at or above the need. The second is the largest value below it. Check both when they exist and keep the closer total.

### Four Arrays Adding to Zero

In **4Sum II** you get four arrays A, B, C and D of length n. You count the ways to pick one number from each so that they add to 0. Trying all choices costs O(n⁴).

![All pair sums of arrays A and B go into a hash map from sum to count. For each pair sum c + d of arrays C and D, look up minus c + d in the map and add its count to the answer](images/advanced-topics-meet-in-the-middle/11-four-sum-820f4c73.png)

*Two pair lists of size n² meet through a hash map.*

Split the four arrays into two pairs. Store every a + b in a hash map with its count. Then for every c + d look up −(c + d) and add its count. Both sides have n² pair sums, so the work drops to O(n²).

> **Note:** A hash set or map only answers exact matches. For closest or range questions keep the half sorted and use binary search.

## 9. Meet in the Middle vs Dynamic Programming

Subset sum also has a well known **dynamic programming** (DP) solution. It fills a table of reachable sums from 0 to the target. So why learn meet in the middle?

The DP costs O(n × target) time. That is fast when the target is a few thousand. With 40 values of up to 10^9 each the target can be about 4 × 10^10. A table that big is impossible.

Meet in the middle does not care how large the values are. Its cost depends only on n. So the two methods cover different cases.

| Method | Time | Best when |
|---|---|---|
| Brute force | O(2^n × n) | n is at most about 20 |
| DP on sums | O(n × target) | the target is small |
| Meet in the middle | O(2^(n/2) × n) | n is up to about 40 and values are huge |

> 💡 **Small n with huge values points to meet in the middle.** Small values with a larger n point to DP.

## 10. Time and Space Complexity

Let h = n/2 be the size of one half. Each half has 2^h subset sums and each sum takes up to h additions to build.

| Step | Time | Space | Why |
|---|---|---|---|
| Naive brute force | O(2^n × n) | O(1) | 2^n subsets, n additions each |
| Build both half lists | O(2^(n/2) × n) | O(2^(n/2)) | 2 × 2^h masks, h additions each |
| Sort B | O(2^(n/2) × n) | O(1) extra | 2^h log 2^h = 2^h × h |
| Search for every s | O(2^(n/2) × n) | O(1) | 2^h searches of about h steps each |
| Whole method | O(2^(n/2) × n) | O(2^(n/2)) | the steps above added together |

At n = 40 we get h = 20 and 2^20 = 1,048,576. Building, sorting and searching each take about 20 million steps. The total is under 100 million simple steps, which runs in well under a second.

Space is the price. Both lists hold about 1 million 64 bit numbers each, which is about 16 MB in total. Always check that the half lists fit in memory before you choose this method.

## 11. Common Mistakes

These are the bugs beginners hit most often with meet in the middle.

- **Dropping the empty subset.** Starting the mask loop at 1 loses the sum 0. Then a target reachable from one half alone, such as 4 + 12 = 16, is missed. Fix: start the mask at 0.
- **Scanning the second list for every left sum.** That costs 2^(n/2) × 2^(n/2) = 2^n, which is brute force again. Fix: sort B once and binary search, or use a hash set.
- **Forgetting to sort B.** Binary search on an unsorted list gives wrong answers without any error. Fix: sort B before the loop over A.
- **Counting with a plain search.** A plain binary search finds only one copy of need. If the right half is 2, 2 then the sum 2 appears twice. Fix: count with `lowerBound(need + 1) − lowerBound(need)`.
- **Overflow in the sums.** Forty numbers near 10^9 add up to about 4 × 10^10, which does not fit in a 32 bit int. Fix: store sums in a 64 bit type.
- **A lopsided split.** Putting 30 items on one side and 10 on the other gives a list of 2^30 sums. Fix: cut at `mid = n / 2` so both halves stay small.

## 12. When To Use It

Look for these signals in the problem statement.

- The obvious solution tries every **subset** or every take or skip choice.
- **n is around 30 to 45**. That is too big for 2^n but small enough for 2^(n/2).
- The **values or the target are huge**, such as up to 10^9 or 10^18, so a DP table over sums cannot fit.
- A full answer is a **left part plus a right part**, and you can tell what the right part must be once you fix the left part.

![Decision chart. If the problem searches over subsets, check whether the target is small enough for DP. If not and n is up to about 45, use meet in the middle](images/advanced-topics-meet-in-the-middle/12-when-to-use-d70f2400.png)

*First check for a subset search, then rule out DP, then check that n is about 45 or less.*

### Classic Problems

- Meet in the Middle, CSES 1628 (count subsets with sum x, n ≤ 40)
- Closest Subsequence Sum, LeetCode 1755 (n ≤ 40, closest sum with binary search)
- 4Sum II, LeetCode 454 (two pairs of arrays meet through a hash map)
- Partition Array Into Two Arrays to Minimize Sum Difference, LeetCode 2035
- Split Array With Same Average, LeetCode 805

## 13. Key Takeaways

- Meet in the middle splits n items into two halves and lists every subset sum of each half.
- Every subset is a left part plus a right part. So for each left sum s you look for target − s among the right sums.
- Sort the right list once and binary search it, or use a hash set. A linear scan brings back O(2^n).
- Time drops from O(2^n × n) to O(2^(n/2) × n), and space grows to O(2^(n/2)).
- Keep the empty subset and use 64 bit sums. Count matches with two lower bound searches.
- The signal is a subset search with n around 40 and values too large for DP.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Partition Array Into Two Arrays to Minimize Sum Difference](https://leetcode.com/problems/partition-array-into-two-arrays-to-minimize-sum-difference/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Advanced%20Topics/partition-array-into-two-arrays-to-minimize-sum-difference.md) |
| 2 | [Closest Subsequence Sum](https://leetcode.com/problems/closest-subsequence-sum/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Advanced%20Topics/closest-subsequence-sum.md) |
| 3 | [Split Array With Same Average](https://leetcode.com/problems/split-array-with-same-average/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Advanced%20Topics/split-array-with-same-average.md) |
