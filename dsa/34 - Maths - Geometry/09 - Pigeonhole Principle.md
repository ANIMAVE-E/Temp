# Pigeonhole Principle

*Maths / Geometry › Pigeonhole Principle*

> A deceptively simple counting idea that proves surprising guarantees

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-pigeonhole-principle

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-pigeonhole-principle-2a46c0c7b02c8ea5041d.mp4)

[![Video lesson](images/maths-geometry-pigeonhole-principle/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-pigeonhole-principle-2a46c0c7b02c8ea5041d.mp4)

## Introduction

The **pigeonhole principle** says that if you put more items into fewer boxes, at least one box must get two or more items.

Think of 13 students in a class. A year has only 12 months, so at least two of them were born in the same month. You do not need to ask anyone. The counting alone proves it.

In DSA this simple idea proves that a duplicate, a repeated remainder or a divisible subarray must exist. Once you know it exists, a single pass with an array finds it in O(n). Interviewers like it because the trick is in the thinking and the code stays short.

By the end of this doc you will be able to pick the right pigeons and holes for a problem and turn the guarantee into working code.

![Three pigeons go into two holes. Hole 1 gets pigeons 1 and 2 and hole 2 gets pigeon 3](images/maths-geometry-pigeonhole-principle/01-overview-2112aed3.png)

*3 pigeons and 2 holes force one hole to hold at least 2 pigeons.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `a = [7, 12, 9, 22, 17]` and `n = 4`, find **two numbers whose difference is divisible by 4**.

A number is **divisible by 4** when 4 goes into it with nothing left over. So 8 is divisible by 4 and 10 is not.

### The Naive Way

The first idea is to try every pair. For each pair we subtract the two numbers and check whether the difference is divisible by 4.

| Pair | Difference | Divisible by 4 |
|---|---|---|
| 7 and 12 | 5 | no |
| 7 and 9 | 2 | no |
| 7 and 22 | 15 | no |
| 7 and 17 | 10 | no |
| 12 and 9 | 3 | no |
| 12 and 22 | 10 | no |
| 12 and 17 | 5 | no |
| 9 and 22 | 13 | no |
| **9 and 17** | **8** | **yes** |
| 22 and 17 | 5 | no |

Only one pair works: **9 and 17**. We needed all 10 checks to be sure.

![Five numbers give 10 pairs. Each difference is tested for divisibility by 4, which costs O(n²) checks](images/maths-geometry-pigeonhole-principle/02-brute-force-9b5346e1.png)

*The naive way tests all 10 pairs and still proves nothing in advance.*

### Why the Naive Way Falls Short

With k numbers there are k × (k − 1) / 2 pairs. That is **O(k²)** work. For 100,000 numbers it is about 5 billion checks.

There is a second problem. Before checking, we cannot even say whether such a pair exists. The pigeonhole principle answers that question at once. Then a single pass finds the pair.

## 2. The Core Idea

Here is the whole principle. Put **n items** into **m boxes**. If n > m, then at least one box holds two or more items.

The items are called **pigeons** and the boxes are called **holes**. The names come from pigeons sitting in the small holes of a pigeon house.

Why is it always true? Try to give every box at most one item. Then m boxes hold at most m items in total. But we have n items and n is bigger than m. So some item has to go into a box that is already taken.

![Suppose every box holds at most 1 item. Then the total is at most m items. But n items were placed and n is greater than m. So some box holds 2 or more](images/maths-geometry-pigeonhole-principle/03-core-idea-3d5802d0.png)

*Assuming no box is shared leads to a contradiction.*

> 💡 **More pigeons than holes means some hole gets at least two pigeons.** Count the items, count the boxes and compare.

Notice what the principle does not tell you. It proves that a crowded box **must exist**. It does not tell you which box it is. So code still has to search, but it searches knowing the answer is there.

Back to our problem. The 5 numbers are the pigeons. The holes are the 4 possible remainders when you divide by 4: 0, 1, 2 and 3. Five pigeons and four holes means two numbers must share a remainder.

## 3. Choosing Pigeons and Holes

The principle itself is easy. The real skill is deciding what the pigeons are and what the holes are. Once you choose well, the answer often appears straight away.

Good holes are a **small fixed set of possible values**. Months, colours and remainders are typical holes. The pigeons are the things the problem gives you, such as people, socks or numbers.

| Problem | Pigeons | Holes | Guarantee |
|---|---|---|---|
| Birth months | 13 people | 12 months | Two share a month |
| Socks in 2 colours | 3 socks | 2 colours | A matching pair |
| Numbers from 1 to n | n + 1 numbers | n values | A repeated value |
| Remainders | n + 1 integers | n remainders | Difference divisible by n |

### Why Equal Remainders Help

The **remainder** of x divided by n is written `x % n`. This is also called x **modulo** n. It is always one of 0 to n − 1. So there are exactly n holes.

Two numbers with the same remainder differ by a multiple of n. Take 9 = 2 × 4 + 1 and 17 = 4 × 4 + 1. Both leave remainder 1. Subtract them and the 1 cancels out: 17 − 9 = (4 − 2) × 4 = 8.

![The numbers 7, 12, 9, 22 and 17 sorted into remainder holes 0 to 3. Hole 1 holds both 9 and 17](images/maths-geometry-pigeonhole-principle/04-mapping-c260b71e.png)

*5 numbers and 4 remainders: 9 and 17 land in the same hole.*

This is why remainder holes solve our problem. A shared hole gives a difference divisible by 4.

> **Note:** The holes must cover every possible value. If some value has no hole, a pigeon can land outside the boxes and the guarantee breaks.

## 4. The Generalised Form

The basic form only promises 2 items in some box. The **generalised form** tells you how crowded the fullest box must get.

If n items go into m boxes, some box holds at least **⌈n / m⌉** items. The symbol ⌈x⌉ is the **ceiling** of x. It means x rounded up to the next whole number. So ⌈3.33⌉ = 4 and ⌈3⌉ = 3.

Take 10 items in 3 boxes. 10 / 3 is about 3.33, so ⌈10 / 3⌉ = 4. Some box must hold at least 4 items.

![10 items in boxes A, B and C split as 4, 3 and 3. Box A holds 4, which is the ceiling of 10 divided by 3](images/maths-geometry-pigeonhole-principle/05-generalised-62a48fa5.png)

*10 items in 3 boxes: some box holds at least 4.*

The proof works the same way as before. Suppose every box holds at most 3 items. Then 3 boxes hold at most 3 × 3 = 9 items. That is fewer than 10, so some box must hold 4 or more.

The bound is tight. The split 4, 3, 3 puts 10 items in 3 boxes with no box above 4. So we cannot promise 5.

The basic form is a special case. Put m + 1 items in m boxes and you get ⌈(m + 1) / m⌉ = 2.

> 💡 **n items in m boxes put at least ⌈n / m⌉ items in some box.** In code compute it with whole numbers as `(n + m - 1) / m`. For 10 and 3 that is 12 / 3 = 4.

## 5. Step by Step Example

Let us find the pair for `a = [7, 12, 9, 22, 17]` and `n = 4`. We keep an array `seen` of size 4 with one cell per remainder. `seen[r]` stores the index of the number in hole r. It is −1 when the hole is empty.

For each number we compute `r = a[i] % 4`. If `seen[r]` is −1 we store i there. Otherwise the hole is taken and we have found our pair.

### Fill the First Two Holes

7 % 4 = 3 and hole 3 is empty. So `seen[3] = 0`. Next 12 % 4 = 0 and hole 0 is empty too. So `seen[0] = 1`.

![Hole 0 holds 12 at index 1 and hole 3 holds 7 at index 0. Holes 1 and 2 are empty. seen is 1, −1, −1, 0](images/maths-geometry-pigeonhole-principle/06-dry-run-start-9e85d39c.png)

*After 7 and 12 two holes are filled and two are empty.*

### All Four Holes Are Full

9 % 4 = 1 goes into the empty hole 1. So `seen[1] = 2`. Then 22 % 4 = 2 goes into the empty hole 2. So `seen[2] = 3`.

![Every remainder hole holds one number: 12 in hole 0, 9 in hole 1, 22 in hole 2 and 7 in hole 3. seen is 1, 2, 3, 0](images/maths-geometry-pigeonhole-principle/07-dry-run-full-dbe93513.png)

*After 9 and 22 all 4 holes hold exactly one number.*

Four numbers now sit in four different holes. This is the most we can place without a repeat. Whatever comes next must land in a hole that is already taken.

### The Fifth Number Must Collide

17 % 4 = 1. Hole 1 already holds index 2, which is the number 9. So we return `(2, 4)`. Check it: 17 − 9 = 8 and 8 = 2 × 4.

![17 at index 4 lands in hole 1 next to 9 at index 2. 17 minus 9 is 8, which is 2 times 4, so the function returns 2 and 4](images/maths-geometry-pigeonhole-principle/08-dry-run-collision-3f1ef7c4.png)

*The fifth number has no empty hole left, so it shares hole 1 with 9.*

| i | a[i] | r = a[i] % 4 | seen[r] before | Action | seen after |
|---|---|---|---|---|---|
| 0 | 7 | 3 | −1 | store 0 | [−1, −1, −1, 0] |
| 1 | 12 | 0 | −1 | store 1 | [1, −1, −1, 0] |
| 2 | 9 | 1 | −1 | store 2 | [1, 2, −1, 0] |
| 3 | 22 | 2 | −1 | store 3 | [1, 2, 3, 0] |
| 4 | 17 | 1 | 2 | **match** | return (2, 4) |

The answer is **9 and 17 at indices 2 and 4**. We read each number once and never compared pairs. That matches the naive table, which found the same single pair after 10 checks.

## 6. Pigeonhole With Prefix Sums

Here is a stronger result that shows up in interviews. **Any n integers contain a subarray whose sum is divisible by n.** A **subarray** is a non empty block of neighbouring elements.

The trick is to pick different pigeons. A **prefix sum** `P[j]` is the sum of the first j elements. `P[0] = 0` is the sum of no elements at all. The pictures write these as P0, P1 and so on.

Take `a = [6, 3, 2, 7]` with n = 4. The prefix sums are `P = [0, 6, 9, 11, 18]`.

### Count the Pigeons

There are n + 1 = 5 prefix sums but only 4 remainders. So two prefix sums must share a remainder. Here P1 = 6 and P4 = 18 both leave remainder 2.

![Prefix sums P0 to P4 are 0, 6, 9, 11 and 18 with remainders 0, 2, 1, 3 and 2. P1 and P4 match](images/maths-geometry-pigeonhole-principle/09-prefix-remainders-5405fcab.png)

*5 prefix sums and 4 remainders: P1 and P4 share remainder 2.*

### Turn the Match Into a Subarray

Say `P[j]` and `P[k]` have the same remainder with j < k. Their difference is divisible by n. That difference is exactly `a[j] + ... + a[k - 1]`, the subarray from index j to k − 1.

With j = 1 and k = 4 we get the subarray from index 1 to 3. Its sum is 3 + 2 + 7 = 12, and 12 = 3 × 4.

![Array 6, 3, 2, 7 with indices 1 to 3 marked. P4 minus P1 is 18 minus 6, which is 12. 3 plus 2 plus 7 is 12, which is 3 times 4](images/maths-geometry-pigeonhole-principle/10-prefix-subarray-3440517f.png)

*The matching prefixes give the subarray 3, 2, 7 with sum 12.*

| i | a[i] | Prefix sum | Remainder | seen[r] before | Action |
|---|---|---|---|---|---|
| start | none | P0 = 0 | 0 | none | seen[0] = 0 |
| 0 | 6 | P1 = 6 | 2 | −1 | seen[2] = 1 |
| 1 | 3 | P2 = 9 | 1 | −1 | seen[1] = 2 |
| 2 | 2 | P3 = 11 | 3 | −1 | seen[3] = 3 |
| 3 | 7 | P4 = 18 | 2 | 1 | **return (1, 3)** |

The code keeps only the remainder of the running sum, not the full sum. It still gets the same remainders 2, 1, 3 and 2, and the numbers never grow large.

> **Note:** P0 = 0 is the extra pigeon that makes the count n + 1. Leave it out and you have only n prefixes for n holes. Then no repeat is guaranteed.

## 7. Code Implementation

`sameRemainder(a, n)` returns the indices of two numbers that leave the same remainder when divided by n. It returns (−1, −1) if there is no such pair. When a has more than n numbers a pair always exists.

`divisibleSubarray(a)` returns the start and end index of a subarray whose sum is divisible by the length of a. The array must not be empty.

Python uses snake_case names, so the functions are `same_remainder` and `divisible_subarray`. C# uses PascalCase. All five programs run the two examples from this doc.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

pair<int, int> sameRemainder(const vector<int>& a, int n) {
    vector<int> seen(n, -1);
    for (int i = 0; i < (int)a.size(); i++) {
        int r = ((a[i] % n) + n) % n;
        if (seen[r] != -1) return {seen[r], i};
        seen[r] = i;
    }
    return {-1, -1};
}

pair<int, int> divisibleSubarray(const vector<int>& a) {
    int n = a.size();
    vector<int> seen(n, -1);
    seen[0] = 0;
    int prefix = 0;
    for (int i = 0; i < n; i++) {
        prefix = ((prefix + a[i]) % n + n) % n;
        if (seen[prefix] != -1) return {seen[prefix], i};
        seen[prefix] = i + 1;
    }
    return {-1, -1};
}

int main() {
    vector<int> a = {7, 12, 9, 22, 17};
    pair<int, int> p = sameRemainder(a, 4);
    cout << "sameRemainder: indices " << p.first << " and " << p.second << " (" << a[p.first] << " and " << a[p.second] << ")" << endl;
    vector<int> b = {6, 3, 2, 7};
    pair<int, int> q = divisibleSubarray(b);
    int total = 0;
    for (int i = q.first; i <= q.second; i++) total += b[i];
    cout << "divisibleSubarray: indices " << q.first << " to " << q.second << " (sum " << total << ")" << endl;
    return 0;
}
```

**java**

```java
import java.util.Arrays;

public class Main {
    static int[] sameRemainder(int[] a, int n) {
        int[] seen = new int[n];
        Arrays.fill(seen, -1);
        for (int i = 0; i < a.length; i++) {
            int r = ((a[i] % n) + n) % n;
            if (seen[r] != -1) return new int[]{seen[r], i};
            seen[r] = i;
        }
        return new int[]{-1, -1};
    }

    static int[] divisibleSubarray(int[] a) {
        int n = a.length;
        int[] seen = new int[n];
        Arrays.fill(seen, -1);
        seen[0] = 0;
        int prefix = 0;
        for (int i = 0; i < n; i++) {
            prefix = ((prefix + a[i]) % n + n) % n;
            if (seen[prefix] != -1) return new int[]{seen[prefix], i};
            seen[prefix] = i + 1;
        }
        return new int[]{-1, -1};
    }

    public static void main(String[] args) {
        int[] a = {7, 12, 9, 22, 17};
        int[] p = sameRemainder(a, 4);
        System.out.println("sameRemainder: indices " + p[0] + " and " + p[1] + " (" + a[p[0]] + " and " + a[p[1]] + ")");
        int[] b = {6, 3, 2, 7};
        int[] q = divisibleSubarray(b);
        int total = 0;
        for (int i = q[0]; i <= q[1]; i++) total += b[i];
        System.out.println("divisibleSubarray: indices " + q[0] + " to " + q[1] + " (sum " + total + ")");
    }
}
```

**python**

```python
def same_remainder(a, n):
    seen = [-1] * n
    for i, x in enumerate(a):
        r = x % n
        if seen[r] != -1:
            return (seen[r], i)
        seen[r] = i
    return (-1, -1)


def divisible_subarray(a):
    n = len(a)
    seen = [-1] * n
    seen[0] = 0
    prefix = 0
    for i, x in enumerate(a):
        prefix = (prefix + x) % n
        if seen[prefix] != -1:
            return (seen[prefix], i)
        seen[prefix] = i + 1
    return (-1, -1)


if __name__ == "__main__":
    a = [7, 12, 9, 22, 17]
    p = same_remainder(a, 4)
    print(f"sameRemainder: indices {p[0]} and {p[1]} ({a[p[0]]} and {a[p[1]]})")
    b = [6, 3, 2, 7]
    q = divisible_subarray(b)
    total = sum(b[q[0]:q[1] + 1])
    print(f"divisibleSubarray: indices {q[0]} to {q[1]} (sum {total})")
```

**csharp**

```csharp
using System;

public class Program
{
    static (int, int) SameRemainder(int[] a, int n)
    {
        int[] seen = new int[n];
        Array.Fill(seen, -1);
        for (int i = 0; i < a.Length; i++)
        {
            int r = ((a[i] % n) + n) % n;
            if (seen[r] != -1) return (seen[r], i);
            seen[r] = i;
        }
        return (-1, -1);
    }

    static (int, int) DivisibleSubarray(int[] a)
    {
        int n = a.Length;
        int[] seen = new int[n];
        Array.Fill(seen, -1);
        seen[0] = 0;
        int prefix = 0;
        for (int i = 0; i < n; i++)
        {
            prefix = ((prefix + a[i]) % n + n) % n;
            if (seen[prefix] != -1) return (seen[prefix], i);
            seen[prefix] = i + 1;
        }
        return (-1, -1);
    }

    static void Main()
    {
        int[] a = { 7, 12, 9, 22, 17 };
        var (i, j) = SameRemainder(a, 4);
        Console.WriteLine($"sameRemainder: indices {i} and {j} ({a[i]} and {a[j]})");
        int[] b = { 6, 3, 2, 7 };
        var (s, e) = DivisibleSubarray(b);
        int total = 0;
        for (int k = s; k <= e; k++) total += b[k];
        Console.WriteLine($"divisibleSubarray: indices {s} to {e} (sum {total})");
    }
}
```

**go**

```go
package main

import "fmt"

func sameRemainder(a []int, n int) (int, int) {
	seen := make([]int, n)
	for i := range seen {
		seen[i] = -1
	}
	for i, x := range a {
		r := ((x % n) + n) % n
		if seen[r] != -1 {
			return seen[r], i
		}
		seen[r] = i
	}
	return -1, -1
}

func divisibleSubarray(a []int) (int, int) {
	n := len(a)
	seen := make([]int, n)
	for i := range seen {
		seen[i] = -1
	}
	seen[0] = 0
	prefix := 0
	for i, x := range a {
		prefix = ((prefix+x)%n + n) % n
		if seen[prefix] != -1 {
			return seen[prefix], i
		}
		seen[prefix] = i + 1
	}
	return -1, -1
}

func main() {
	a := []int{7, 12, 9, 22, 17}
	i, j := sameRemainder(a, 4)
	fmt.Printf("sameRemainder: indices %d and %d (%d and %d)\n", i, j, a[i], a[j])
	b := []int{6, 3, 2, 7}
	s, e := divisibleSubarray(b)
	total := 0
	for k := s; k <= e; k++ {
		total += b[k]
	}
	fmt.Printf("divisibleSubarray: indices %d to %d (sum %d)\n", s, e, total)
}
```

- `seen` has one cell per hole. Every cell starts at −1, which means the hole is empty.
- `((a[i] % n) + n) % n` keeps the remainder between 0 and n − 1. In C++, Java, C# and Go `-3 % 4` gives −3. Adding n and taking % again gives 1. Python already returns 1.
- If `seen[r]` is not −1, an earlier number has the same remainder. We return its index and the current index.
- In `divisibleSubarray` the line `seen[0] = 0` stores the empty prefix P0 before the loop starts.
- After adding `a[i]` the running remainder belongs to prefix i + 1. So we store `seen[prefix] = i + 1`. A match with a stored j means the subarray runs from j to i.
- The final return of (−1, −1) can only run when the guarantee does not apply. In `sameRemainder` that means n or fewer numbers with all remainders different.

Running it prints `sameRemainder: indices 2 and 4 (9 and 17)` and `divisibleSubarray: indices 1 to 3 (sum 12)`.

## 8. Time and Space Complexity

Let k be the count of numbers and n the number of holes.

| Approach | Time | Space | Why |
|---|---|---|---|
| Check every pair | O(k²) | O(1) | k × (k − 1) / 2 differences |
| sameRemainder | O(n + k) | O(n) | One pass and a seen array of n cells |
| divisibleSubarray | O(n) | O(n) | One pass over n numbers and n cells |

`sameRemainder` does O(1) work for each number and O(n) work to set up `seen`. When k > n the guarantee stops the loop by index n at the latest. So it never reads more than n + 1 numbers.

`divisibleSubarray` makes one pass over the n numbers and keeps one array of n cells. So it takes O(n) time and O(n) space.

The pigeonhole argument itself costs nothing at run time. It is a proof that tells you the search will succeed.

## 9. Common Mistakes

These are the slips beginners make most often with the pigeonhole principle.

- **Choosing holes that are too many.** Using the raw numbers as holes gives no guarantee because values can be anything. Fix: map each item to a small fixed set such as remainders 0 to n − 1.
- **Expecting a repeat with equal counts.** 4 numbers can have 4 different remainders modulo 4, like 7, 12, 9 and 22. Fix: you need strictly more pigeons than holes.
- **Negative remainders.** In C++, Java, C# and Go `-3 % 4` is −3 and indexing `seen[-3]` crashes. Fix: use `((x % n) + n) % n`.
- **Forgetting the empty prefix.** Without `seen[0] = 0` there are only n prefixes for n holes. A prefix that is itself divisible by n is also missed. Fix: store P0 = 0 before the loop.
- **Rounding down in the generalised form.** Integer division gives 10 / 3 = 3, but the promise is 4. Fix: use `(n + m - 1) / m`.
- **Thinking the principle finds the box.** It only proves that a shared box exists. Fix: use a `seen` array or a hash map to find it.

## 10. When To Use It

Look for these signals in the problem statement.

- It says a repeat, a pair or a duplicate is **guaranteed** or asks you to prove one **always exists**.
- There are **more items than possible values**, such as n + 1 numbers in the range 1 to n.
- It talks about **divisibility by n** or two numbers with the **same remainder**.
- It asks for a **subarray sum divisible by k**. Prefix remainders are the pigeons there.
- A small fixed range of values limits where the answer can be, such as an answer that must lie in 1 to n + 1.

![Decision chart. If a repeat or match must exist and there are more items than values, use pigeonhole with values as holes. If there are not more items than values, make fewer holes with remainders. Otherwise try another pattern](images/maths-geometry-pigeonhole-principle/11-when-to-use-39cbc4d4.png)

*First ask whether a repeat must exist, then compare items with possible values.*

### Classic Problems

- Find the Duplicate Number, LeetCode 287 (n + 1 numbers in 1 to n)
- First Missing Positive, LeetCode 41 (the answer lies in 1 to n + 1)
- Continuous Subarray Sum, LeetCode 523 (equal prefix remainders)
- Subarray Sums Divisible by K, LeetCode 974 (prefixes grouped by remainder)
- Maximum Gap, LeetCode 164 (some bucket must stay empty)

## 11. Key Takeaways

- If n items go into m boxes and n > m, some box holds at least 2 items.
- The generalised form promises at least ⌈n / m⌉ items in some box. Compute it as (n + m − 1) / m.
- The real skill is choosing the holes. In DSA the most common holes are the remainders 0 to n − 1.
- Two numbers with the same remainder modulo n differ by a multiple of n.
- Any n integers have a subarray with sum divisible by n because n + 1 prefix sums share only n remainders.
- The principle proves that an answer exists. A seen array then finds it in one O(n) pass.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/contains-duplicate.md) |
| 2 | [Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/find-the-duplicate-number.md) |
| 3 | [First Missing Positive](https://leetcode.com/problems/first-missing-positive/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/first-missing-positive.md) |
