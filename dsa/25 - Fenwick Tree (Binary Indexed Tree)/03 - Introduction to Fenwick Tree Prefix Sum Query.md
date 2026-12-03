# Introduction to Fenwick Tree Prefix Sum Query

*Fenwick Tree (Binary Indexed Tree) › Prefix Sum Query*

> Learn how a Fenwick tree answers a prefix sum query by walking lowbit steps down to zero, and how to extend it to arbitrary range sum queries

Source: https://algorithmxlr8.io/dsa-topic/fenwick-tree-prefix-sum-query

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/fenwick-tree-prefix-sum-query-b4e0a01e7c495674fee5.mp4)

[![Video lesson](images/fenwick-tree-prefix-sum-query/video-poster.webp)](https://media.algorithmxlr8.io/dsa/fenwick-tree-prefix-sum-query-b4e0a01e7c495674fee5.mp4)

## Introduction

A **prefix sum query** asks for the total of the first i values of an array. A **Fenwick tree**, also called a Binary Indexed Tree, answers it in O(log n) time even while the values keep changing.

Think of a shopkeeper counting cash at night. His notes are kept in bundles that were counted earlier, and each bundle has its total written on a slip. To count six notes he picks up a bundle of four and a bundle of two and adds the two slips. He never counts note by note.

Prefix sums sit behind range sum questions, inversion counts and "how many smaller values came before me" problems. Interviewers like this query because it is only a few lines long, yet it checks whether you really understand binary numbers.

This doc assumes the tree is already built and focuses on the query. By the end you will be able to trace a prefix sum query by hand and code it in any language.

![Array 3, 1, 4, 1, 5, 9 at indices 1 to 6. tree4 = 9 covers indices 1 to 4 and tree6 = 14 covers indices 5 and 6, so prefixSum(6) = 23](images/fenwick-tree-prefix-sum-query/01-overview-b70fb30e.png)

*prefixSum(6) adds just two stored blocks: 9 + 14 = 23.*

## 1. The Problem It Solves

We will use one array through the whole doc. It is **1-indexed**, which means the first value sits at index 1 and not at index 0.

`a = [3, 1, 4, 1, 5, 9, 2, 6]`, so `a[1] = 3` and `a[8] = 6`.

The **prefix sum** of i is a[1] + a[2] + ... + a[i]. For example the prefix sum of 6 is 3 + 1 + 4 + 1 + 5 + 9 = 23.

### The Naive Way

Loop from 1 to i and add every value. One query reads up to n cells, so it costs O(n).

![prefixSum(6) adds a1 to a6 one by one, which is 6 reads and O(n) per query](images/fenwick-tree-prefix-sum-query/02-naive-7bc3e7b0.png)

*The naive loop reads every cell of the prefix on every query.*

With 100,000 values and 100,000 queries that is about 10 billion additions. Most of them repeat work done by earlier queries.

### A Plain Prefix Array

We could store every prefix sum once in an array `pre`. Then a query is a single read, which is O(1).

The trouble starts when a value changes. If `a[3]` grows by 2, then `pre[3]` to `pre[8]` all change. One update can rewrite n cells, so it costs O(n).

![Adding 2 to a3 forces pre3 to pre8 to be rewritten, which is 6 writes and O(n) per update](images/fenwick-tree-prefix-sum-query/03-prefix-array-b7818306.png)

*A plain prefix array makes every update slow.*

| Approach | Query | Update |
|---|---|---|
| Naive loop | O(n) | O(1) |
| Plain prefix array | O(1) | O(n) |
| Fenwick tree | **O(log n)** | **O(log n)** |

Real problems mix queries and updates. Each simple way is slow at one of them. The Fenwick tree keeps both at O(log n).

## 2. The Core Idea

A Fenwick tree keeps an extra array called `tree`. Each cell `tree[i]` stores the sum of a small block of the array that **ends at index i**.

In our array `tree[6]` holds a[5] + a[6] = 14. `tree[4]` holds a[1] + a[2] + a[3] + a[4] = 9. These two blocks sit side by side and together cover indices 1 to 6.

So to find prefixSum(6) we take the block that ends at 6. It starts at index 5, so we jump to index 4 and take the block that ends there. That block starts at index 1, so we jump to 0 and stop.

![i = 6 takes tree6 = 14, subtracts lowbit 2 to reach i = 4, takes tree4 = 9, subtracts lowbit 4 to reach i = 0 and stops with sum 23](images/fenwick-tree-prefix-sum-query/04-core-idea-819c971b.png)

*Take a block, jump to just before its start, repeat until index 0.*

> 💡 **To query, add tree[i] to the sum and set i = i − lowbit(i). Repeat until i is 0.** Here lowbit(i) is the length of the block stored at i.

Why is the answer always right? Each jump lands exactly one cell before the start of the block we just took. So the blocks never overlap and never leave a gap. Together they cover 1 to i exactly once.

Why is it fast? We will see that every jump removes one 1 bit from the binary form of i. A number up to n has only about log n bits, so the loop runs at most about log n times.

## 3. What Each Cell Stores

The length of each block comes from the binary form of i. The **lowbit** of i is the value of its lowest 1 bit. For example 6 is 110 in binary. Its lowest 1 is in the 2s place, so lowbit(6) = 2.

`tree[i]` stores the sum of `a[i − lowbit(i) + 1]` up to `a[i]`. That is a block of lowbit(i) cells that ends at i. For i = 6 it is a[5] to a[6].

| i | Binary | lowbit(i) | Block | tree[i] |
|---|---|---|---|---|
| 1 | 0001 | 1 | a[1..1] | 3 |
| 2 | 0010 | 2 | a[1..2] | 3 + 1 = 4 |
| 3 | 0011 | 1 | a[3..3] | 4 |
| 4 | 0100 | 4 | a[1..4] | 3 + 1 + 4 + 1 = 9 |
| 5 | 0101 | 1 | a[5..5] | 5 |
| 6 | 0110 | 2 | a[5..6] | 5 + 9 = 14 |
| 7 | 0111 | 1 | a[7..7] | 2 |
| 8 | 1000 | 8 | a[1..8] | 31 |

![tree1 = 3 with length 1, tree2 = 4 with length 2, tree3 = 4 with length 1 and tree4 = 9 with length 4](images/fenwick-tree-prefix-sum-query/05-tree-left-5587e67c.png)

*Cells 1 to 4: each block has length lowbit(i) and ends at i.*

![tree5 = 5 with length 1, tree6 = 14 with length 2, tree7 = 2 with length 1 and tree8 = 31 with length 8](images/fenwick-tree-prefix-sum-query/06-tree-right-5d87529a.png)

*Cells 5 to 8. The full tree is 3, 4, 4, 9, 5, 14, 2, 31.*

Odd indices always have lowbit 1, so they hold one value. Powers of two such as 4 and 8 hold the whole prefix up to them.

### Finding Lowbit in Code

Computers store negative numbers in **two's complement**. To get −i you flip every bit of i and then add 1.

After that the lowest 1 bit of i is still 1 and every 0 below it is still 0. Every bit above it is flipped. So `i & (-i)` keeps only the lowest 1 bit, which is lowbit(i).

![6 is 0110. Flipping the bits and adding 1 gives −6 = 1010. 0110 AND 1010 is 0010, so lowbit(6) = 2](images/fenwick-tree-prefix-sum-query/07-lowbit-f6b15ecd.png)

*i & (−i) keeps only the lowest 1 bit.*

Two more checks: 4 is 0100 and −4 is 1100, so 4 & (−4) = 0100 = 4. And 7 & (−7) = 1 because 7 is odd.

## 4. How the Query Walk Works

Now we can write the query as a simple loop.

- Start with `sum = 0` and i at the index you were asked about.
- Add `tree[i]` to `sum`.
- Move to `i − lowbit(i)`. This clears the lowest 1 bit of i.
- Stop when i becomes 0. `sum` is the answer.

### Watch the Bits Clear

Take i = 7, which is 111 in binary. The walk visits 7 (111) and then 6 (110). Next it visits 4 (100) and then reaches 0. Each step clears one 1 bit. 7 has three of them, so the walk has three steps.

prefixSum(7) = tree[7] + tree[6] + tree[4] = 2 + 14 + 9 = 25. Check by hand: 3 + 1 + 4 + 1 + 5 + 9 + 2 = 25.

Now link every index i to i − lowbit(i). You get a tree with 0 at the top. A query starts at its index and climbs straight up to 0, adding each cell it passes.

![Tree with root 0. Its children are 1, 2, 4 and 8. 3 hangs under 2, 5 and 6 hang under 4, and 7 hangs under 6. The path 7, 6, 4, 0 is highlighted](images/fenwick-tree-prefix-sum-query/08-query-tree-35848a9d.png)

*Each node links to i − lowbit(i). The query for 7 climbs 7 → 6 → 4 → 0.*

This picture is where the word tree comes from. In memory it is still a plain array.

### Update Goes Up and Query Goes Down

A **point update** adds a value at one index. It moves the other way. It adds lowbit instead of subtracting it, so it walks toward larger indices and touches every block that contains the changed index.

The query subtracts lowbit and walks toward 0. It collects the blocks that make up the prefix.

![From index 6, update adds lowbit and goes 6 → 8 and stops when i > n. Query subtracts lowbit and goes 6 → 4 → 0 and stops at 0](images/fenwick-tree-prefix-sum-query/09-mirror-0e57adfd.png)

*The two walks are mirror images of each other.*

> **Note:** If you swap the two directions the code still compiles, but the sums come out wrong. Remember it as **update goes up and query goes down**.

## 5. Step by Step Example

Let us compute prefixSum(6) by hand. The tree built from `a = [3, 1, 4, 1, 5, 9, 2, 6]` is `tree = [3, 4, 4, 9, 5, 14, 2, 31]` for indices 1 to 8. We start with i = 6 and `sum = 0`.

### Read tree[6]

6 is 110 in binary, so lowbit(6) = 2. `tree[6]` covers a[5..6]. Add it and `sum` = 0 + 14 = 14. Then i becomes 6 − 2 = 4.

![tree6 = 14 is read. sum = 0 + 14 = 14 and next i = 6 − 2 = 4](images/fenwick-tree-prefix-sum-query/10-dry-step-1-c493bdc9.png)

*First step: read tree[6] and jump to 4.*

### Read tree[4]

4 is 100 in binary, so lowbit(4) = 4. `tree[4]` covers a[1..4]. Add it and `sum` = 14 + 9 = 23. Then i becomes 4 − 4 = 0.

![tree4 = 9 is read now and tree6 was read before. sum = 14 + 9 = 23 and next i = 4 − 4 = 0, so the walk stops](images/fenwick-tree-prefix-sum-query/11-dry-step-2-f8892292.png)

*Second step: read tree[4] and reach 0.*

### Stop at Zero

i is now 0, so the loop ends. The answer is **23**.

| Step | i (binary) | lowbit(i) | Cell read | sum | Next i |
|---|---|---|---|---|---|
| 1 | 6 (110) | 2 | tree[6] = 14 | 0 + 14 = 14 | 4 |
| 2 | 4 (100) | 4 | tree[4] = 9 | 14 + 9 = 23 | 0 |
| 3 | 0 | none | loop ends | **23** | none |

Check by hand: 3 + 1 + 4 + 1 + 5 + 9 = 23. The Fenwick tree read 2 cells where the naive loop reads 6.

## 6. Range Sum Queries

A **range sum** asks for a[L] + a[L + 1] + ... + a[R]. We get it from two prefix sums.

> 💡 **rangeSum(L, R) = prefixSum(R) − prefixSum(L − 1)**

prefixSum(R) holds everything from 1 to R. prefixSum(L − 1) holds everything from 1 to L − 1. Subtracting it removes the part before L and leaves exactly L to R.

We subtract up to L − 1 and not up to L because a[L] itself must stay in the answer.

### Sum of Indices 3 to 6

prefixSum(6) = 23 from the dry run. prefixSum(2) takes one step. i = 2 has lowbit 2, so it reads `tree[2] = 4` and jumps to 0.

So rangeSum(3, 6) = 23 − 4 = **19**. Check by hand: 4 + 1 + 5 + 9 = 19.

![Indices 1 and 2 with values 3 and 1 are removed by prefixSum(2). Indices 3 to 6 with values 4, 1, 5, 9 are kept. The sum of 3 to 6 is 23 − 4 = 19](images/fenwick-tree-prefix-sum-query/12-range-sum-8bdd34cf.png)

*rangeSum(3, 6) keeps indices 3 to 6 and removes the prefix before them.*

When L = 1 the formula calls prefixSum(0). i is already 0, so the loop never runs and it returns 0. That is the correct sum of an empty prefix.

## 7. Code Implementation

`update(i, delta)` adds `delta` to a[i] and fixes every block that contains i. `prefixSum(i)` returns a[1] + ... + a[i] and `rangeSum(l, r)` returns a[l] + ... + a[r].

`main` builds the tree from our array with one update per value. It prints 23, 25 and 19 for the examples above. Then it adds 2 to a[3] and prints prefixSum(6) again, which is now 25.

C# uses PascalCase names. Python uses snake_case names and calls the running sum `total`, because `sum` is a built-in function there.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<int> tree;
int n;

void update(int i, int delta) {
    for (; i <= n; i += i & (-i)) {
        tree[i] += delta;
    }
}

int prefixSum(int i) {
    int sum = 0;
    for (; i > 0; i -= i & (-i)) {
        sum += tree[i];
    }
    return sum;
}

int rangeSum(int l, int r) {
    return prefixSum(r) - prefixSum(l - 1);
}

int main() {
    vector<int> arr = {3, 1, 4, 1, 5, 9, 2, 6};
    n = arr.size();
    tree.assign(n + 1, 0);
    for (int i = 1; i <= n; i++) {
        update(i, arr[i - 1]);
    }
    cout << prefixSum(6) << endl;
    cout << prefixSum(7) << endl;
    cout << rangeSum(3, 6) << endl;
    update(3, 2);
    cout << prefixSum(6) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static int[] tree;
    static int n;

    static void update(int i, int delta) {
        for (; i <= n; i += i & (-i)) {
            tree[i] += delta;
        }
    }

    static int prefixSum(int i) {
        int sum = 0;
        for (; i > 0; i -= i & (-i)) {
            sum += tree[i];
        }
        return sum;
    }

    static int rangeSum(int l, int r) {
        return prefixSum(r) - prefixSum(l - 1);
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 1, 5, 9, 2, 6};
        n = arr.length;
        tree = new int[n + 1];
        for (int i = 1; i <= n; i++) {
            update(i, arr[i - 1]);
        }
        System.out.println(prefixSum(6));
        System.out.println(prefixSum(7));
        System.out.println(rangeSum(3, 6));
        update(3, 2);
        System.out.println(prefixSum(6));
    }
}

```

**python**

```python
tree = []
n = 0


def update(i, delta):
    while i <= n:
        tree[i] += delta
        i += i & (-i)


def prefix_sum(i):
    total = 0
    while i > 0:
        total += tree[i]
        i -= i & (-i)
    return total


def range_sum(l, r):
    return prefix_sum(r) - prefix_sum(l - 1)


if __name__ == "__main__":
    arr = [3, 1, 4, 1, 5, 9, 2, 6]
    n = len(arr)
    tree = [0] * (n + 1)
    for i in range(1, n + 1):
        update(i, arr[i - 1])
    print(prefix_sum(6))
    print(prefix_sum(7))
    print(range_sum(3, 6))
    update(3, 2)
    print(prefix_sum(6))

```

**csharp**

```csharp
using System;

public class Program
{
    static int[] tree;
    static int n;

    static void Update(int i, int delta)
    {
        for (; i <= n; i += i & (-i))
        {
            tree[i] += delta;
        }
    }

    static int PrefixSum(int i)
    {
        int sum = 0;
        for (; i > 0; i -= i & (-i))
        {
            sum += tree[i];
        }
        return sum;
    }

    static int RangeSum(int l, int r)
    {
        return PrefixSum(r) - PrefixSum(l - 1);
    }

    static void Main()
    {
        int[] arr = { 3, 1, 4, 1, 5, 9, 2, 6 };
        n = arr.Length;
        tree = new int[n + 1];
        for (int i = 1; i <= n; i++)
        {
            Update(i, arr[i - 1]);
        }
        Console.WriteLine(PrefixSum(6));
        Console.WriteLine(PrefixSum(7));
        Console.WriteLine(RangeSum(3, 6));
        Update(3, 2);
        Console.WriteLine(PrefixSum(6));
    }
}

```

**go**

```go
package main

import "fmt"

var tree []int
var n int

func update(i int, delta int) {
	for ; i <= n; i += i & (-i) {
		tree[i] += delta
	}
}

func prefixSum(i int) int {
	sum := 0
	for ; i > 0; i -= i & (-i) {
		sum += tree[i]
	}
	return sum
}

func rangeSum(l int, r int) int {
	return prefixSum(r) - prefixSum(l-1)
}

func main() {
	arr := []int{3, 1, 4, 1, 5, 9, 2, 6}
	n = len(arr)
	tree = make([]int, n+1)
	for i := 1; i <= n; i++ {
		update(i, arr[i-1])
	}
	fmt.Println(prefixSum(6))
	fmt.Println(prefixSum(7))
	fmt.Println(rangeSum(3, 6))
	update(3, 2)
	fmt.Println(prefixSum(6))
}

```

- `tree` has n + 1 cells. Index 0 is never used, which is why the query can stop when i reaches 0.
- `i & (-i)` is lowbit(i). It works in all five languages because they treat negative integers as two's complement in bit operations.
- In `prefixSum` the loop runs while i > 0 and does `i -= i & (-i)`. This is the query going down.
- In `update` the loop runs while i ≤ n and does `i += i & (-i)`. This is the update going up.
- `rangeSum` calls `prefixSum` twice, once with r and once with l − 1.
- The build loop calls `update(i, a[i])` for every index. The array in code starts at 0, so a[i] is `arr[i - 1]`.

> **Note:** Large values or long arrays can push a sum past the int limit of about 2.1 billion. Use `long long` in C++ and `long` in Java and C# for `tree` and `sum`. Python ints never overflow and Go's int is 64 bit on 64 bit machines.

## 8. Time and Space Complexity

Each query step clears one 1 bit of i. An index up to n has at most about log n bits, so a query takes O(log n) steps.

| Operation | Time | Space | Why |
|---|---|---|---|
| prefixSum(i) | O(log n) | O(1) | One step per 1 bit of i |
| rangeSum(l, r) | O(log n) | O(1) | Two prefix sums |
| update(i, delta) | O(log n) | O(1) | lowbit at least doubles every step |
| Build with n updates | O(n log n) | O(n) | n updates and a tree of n + 1 cells |

For n = 1,000,000 a query reads at most 20 cells. The naive loop may read a million.

An update is also O(log n). After i += lowbit(i) the new lowbit is at least twice the old one, so i passes n within about log n steps.

The `tree` array takes O(n) space. The query itself keeps only `sum` and `i`, so it needs O(1) extra space.

## 9. Common Mistakes

These are the bugs beginners hit most often with Fenwick queries.

- **Walking the wrong way.** Writing `i += i & (-i)` in the query walks past n and reads cells outside the array. Fix: the query subtracts lowbit and the update adds it.
- **Forgetting the − 1 in the range formula.** prefixSum(r) − prefixSum(l) drops a[l]. With l = 3 and r = 6 you get 23 − 8 = 15 instead of 19. Fix: subtract prefixSum(l − 1).
- **Using 0 based indices.** lowbit(0) is 0, so an update at index 0 never moves and loops forever. Fix: store a[k] at index k + 1 and keep index 0 unused.
- **Reading tree[i] as the prefix sum.** tree[6] is 14 but prefixSum(6) is 23. Fix: tree[i] holds only the block that ends at i, so always run the full walk.
- **Treating prefixSum(0) as a bug.** It returns 0 because the loop never starts. That is the right value for an empty prefix. It is also what makes rangeSum(1, r) work.

## 10. When To Use It

Look for these signals in the problem statement.

- You must answer many sum questions over a prefix or a range.
- The values change between the questions through point updates.
- The operation can be undone by subtraction, like a sum or a count. A range max or min cannot be found by subtracting two prefixes, so those need a segment tree.
- You need to count how many earlier values are smaller or larger than the current one. Map the values to ranks first and then count with prefix sums.

![Decision chart: if there are not many range sum questions use a plain loop. If values do not change use a plain prefix sum array. If they change use a Fenwick tree](images/fenwick-tree-prefix-sum-query/13-when-to-use-e15d528f.png)

*A Fenwick tree pays off when sums are asked often and values keep changing.*

### Classic Problems

- Range Sum Query Mutable, LeetCode 307 (prefix sums with point updates)
- Count of Smaller Numbers After Self, LeetCode 315 (prefix counts instead of sums)
- Create Sorted Array through Instructions, LeetCode 1649 (prefix counts)
- Count inversions in an array (prefix counts over ranks)
- Range Sum Query 2D Mutable, LeetCode 308 (a 2D Fenwick tree)

## 11. Key Takeaways

- A prefix sum query returns a[1] + ... + a[i]. A Fenwick tree answers it in O(log n) even while values change.
- `tree[i]` stores the sum of a block of lowbit(i) cells that ends at i. In code lowbit(i) is `i & (-i)`.
- The query adds `tree[i]` and jumps to i − lowbit(i) until i is 0. Each jump clears one 1 bit, so prefixSum(6) reads only tree[6] and tree[4].
- Update goes up by adding lowbit. Query goes down by subtracting it.
- rangeSum(L, R) = prefixSum(R) − prefixSum(L − 1). The − 1 keeps a[L] in the answer.
- Keep the tree 1-indexed. Index 0 is where the query stops.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Range Sum Query - Mutable](https://leetcode.com/problems/range-sum-query-mutable/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Fenwick%20Tree%20Binary%20Indexed%20Tree/range-sum-query-mutable.md) |
| 2 | [Count of Range Sum](https://leetcode.com/problems/count-of-range-sum/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Prefix%20Sum/count-of-range-sum.md) |
