# Introduction to Segment Tree Range Sum Query

*Segment Tree › Range Sum Query*

> Learn how a segment tree answers range sum queries using the outside, inside, and partial overlap recursion pattern, and how it compares to a Fenwick tree

Source: https://algorithmxlr8.io/dsa-topic/segment-tree-range-sum-query

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/segment-tree-range-sum-query-3e5622f6df80d7573a14.mp4)

[![Video lesson](images/segment-tree-range-sum-query/video-poster.webp)](https://media.algorithmxlr8.io/dsa/segment-tree-range-sum-query-3e5622f6df80d7573a14.mp4)

## Introduction

A **segment tree** is a binary tree built over an array. Each **leaf** (a node with no children) holds one array element. Every other node holds the **sum** of a range of elements, which is the sum of everything below it.

Think of a company sales report. Each shop reports its own total. A city adds up the totals of its shops, and a region adds up its cities. To get the total of a few neighbouring cities you add a handful of city totals, not every single receipt.

A **range sum query** asks for the sum of `arr[l]` to `arr[r]`. A segment tree answers it in **O(log n)**. It can also change any element in O(log n), even when queries and changes come mixed together. This exact problem is a classic interview question.

By the end you will be able to build a sum segment tree, answer any range sum with it and keep it correct when an element changes.

![Segment tree over 2, 1, 4, 3, 5, 1, 8, 3. The root 0,7 has sum 27. Its children are 0,3 with sum 10 and 4,7 with sum 17. Below them are 0,1 = 3, 2,3 = 7, 4,5 = 6 and 6,7 = 11, and then the eight leaves](images/segment-tree-range-sum-query/01-overview-749c693a.png)

*Every node stores the sum of its range. The root holds the sum of the whole array, 27.*

## 1. The Problem It Solves

We will use one example through the whole doc. Take `arr = [2, 1, 4, 3, 5, 1, 8, 3]` with n = 8 elements. We want to answer many questions like **what is the sum from index 1 to index 6?** Now and then we also change one element in between.

### The naive way

Loop from index 1 to index 6 and add every element: 1 + 4 + 3 + 5 + 1 + 8 = **22**. Changing an element is easy: just write the new value.

![Array 2, 1, 4, 3, 5, 1, 8, 3 with indices 1 to 6 marked as the query and the sum 1 + 4 + 3 + 5 + 1 + 8 = 22](images/segment-tree-range-sum-query/02-naive-f51ea5ed.png)

*The naive way reads every cell in the range. Here that is 6 cells.*

One query can cost up to n steps, so it is O(n). With n = 100,000 and 100,000 queries that is about 10 billion additions. That is far too slow.

### Prefix sums are not enough

A **prefix sum** array stores `prefix[i]` = the sum of the first i elements. Then sum(l, r) = `prefix[r + 1] − prefix[l]`. That is O(1).

But one change to `arr[i]` changes every prefix after it, so an update costs O(n). Prefix sums are great only when the array never changes.

| Approach | Range sum | Point update |
|---|---|---|
| Plain loop | O(n) | O(1) |
| Prefix sums | O(1) | O(n) |
| Segment tree | O(log n) | O(log n) |

We want both operations to be fast at the same time. That is exactly what a segment tree gives.

## 2. The Core Idea

Store the sums of ready made blocks of the array. These blocks are the whole array, its two halves and their halves, all the way down to single elements. Then answer any range by adding just a few of these stored sums.

For sum(1, 6) we do not need six cells. Index 1 is a block on its own. Indices 2 to 3 form a stored block with sum 7, and indices 4 to 5 form one with sum 6. Index 6 is again a block on its own. So the answer is 1 + 7 + 6 + 8 = **22**, from only 4 stored sums.

![Range 1 to 6 split into the stored blocks 1,1 = 1, 2,3 = 7, 4,5 = 6 and 6,6 = 8. Indices 0 and 7 are outside. The total is 22](images/segment-tree-range-sum-query/03-core-idea-779ec5a5.png)

*The range 1 to 6 is covered by 4 stored blocks: 1 + 7 + 6 + 8 = 22.*

> 💡 **Any range is a union of O(log n) stored blocks.** Add their stored sums instead of adding every element.

Why can we add the blocks? Because addition is **associative**: (a + b) + c = a + (b + c). However you group the elements, the total is the same. So a parent's sum is just its left child's sum plus its right child's sum.

Min, max and gcd are associative as well. The same tree works for them. The median is not. The medians of two halves do not tell you the median of the whole, so a segment tree cannot store it this way.

Why only O(log n) blocks? Each level of the tree halves the block size, so there are about log n levels. On each level the range needs at most 2 blocks, one at each end.

## 3. Building the Sum Segment Tree

The tree is stored in a plain array called `tree`, like a heap. Each tree node has an index `node` and covers a range `[l, r]` of the input array.

### Node numbering

The **root** is node 0. It covers the whole array, [0, 7]. A node with index `node` has its left child at `2 × node + 1` and its right child at `2 × node + 2`.

The children split the range at `mid = (l + r) / 2`. The left child covers [l, mid] and the right child covers [mid + 1, r]. For the root mid = 3, so its children cover [0, 3] and [4, 7].

![The top three levels. Node 0 covers 0,7. Node 1 covers 0,3 and node 2 covers 4,7. Nodes 3 to 6 cover 0,1, 2,3, 4,5 and 6,7](images/segment-tree-range-sum-query/04-node-index-4735503e.png)

*Node i has children 2i + 1 and 2i + 2. Each child covers half of its parent's range.*

### Bottom up sums

`build` works recursively. If the range has one element (`l == r`), the node is a leaf and copies `arr[l]`. Otherwise it builds both children first and then sets its own sum to left child + right child.

For example, node 4 covers [2, 3]. Its children are node 9 (leaf for index 2, value 4) and node 10 (leaf for index 3, value 3). So `tree[4]` = 4 + 3 = 7.

![Node 4 with range 2,3 gets tree4 = 4 + 3 = 7 from leaf node 9 holding 4 and leaf node 10 holding 3](images/segment-tree-range-sum-query/05-build-combine-6d018f5e.png)

*A parent is set only after both children are ready.*

Doing this for every node gives the full tree.

| Level | Nodes and ranges | Sums |
|---|---|---|
| 0 (root) | 0: [0,7] | 27 |
| 1 | 1: [0,3], 2: [4,7] | 2 + 1 + 4 + 3 = 10, 5 + 1 + 8 + 3 = 17 |
| 2 | 3: [0,1], 4: [2,3], 5: [4,5], 6: [6,7] | 3, 7, 6, 11 |
| 3 (leaves) | 7 to 14: [0,0] to [7,7] | 2, 1, 4, 3, 5, 1, 8, 3 |

Check: 10 + 17 = 27, which is the sum of the whole array. Read in index order, the `tree` array is 27, 10, 17, 3, 7, 6, 11, 2, 1, 4, 3, 5, 1, 8, 3.

> **Note:** Give `tree` a size of **4 × n**. The tree has 2n − 1 nodes, but when n is not a power of 2 the heap style indices can go past 2n. 4n is always enough.

## 4. The Three Query Cases

A query asks for the sum of `[ql, qr]`. It starts at the root. At every node it compares the node's range `[l, r]` with the query range. There are only three cases.

- **Completely outside**: `qr < l` or `r < ql`. No element of this node is wanted, so return **0** and stop. 0 is the **identity** for sum, because adding it changes nothing.
- **Completely inside**: `ql ≤ l` and `r ≤ qr`. Every element of this node is wanted, so return the stored `tree[node]` and stop. No need to go deeper.
- **Partial overlap**: anything else. Part of the node is wanted and part is not. So ask both children and return the sum of their answers.

![Decision chart. If the node range is fully outside the query, return 0. If it is fully inside, return treenode. Otherwise ask both children and add](images/segment-tree-range-sum-query/06-three-cases-6447aaa6.png)

*Every call falls into exactly one of the three cases.*

Take the query [1, 6]. Node [2, 3] is completely inside, so it returns 7 at once. Leaf [7, 7] is completely outside, so it returns 0. The root [0, 7] is a partial overlap, so it asks both children.

> 💡 Outside → 0. Inside → stored sum. Partial → left answer + right answer.

## 5. Step by Step Example

Let us run `query(1, 6)` on our tree for `arr = [2, 1, 4, 3, 5, 1, 8, 3]`. The calls happen in a fixed order. A node first finishes its left child and then its right child.

### The Top Levels

The root [0, 7] is a partial overlap, because indices 0 and 7 are not wanted. So it asks [0, 3] and [4, 7]. Both of those are partial too. [0, 3] contains the unwanted index 0 and [4, 7] contains the unwanted index 7.

### The Left Side

[0, 3] asks [0, 1] and [2, 3]. [0, 1] is partial, so it asks its leaves. Leaf [0, 0] is outside and returns 0. Leaf [1, 1] is inside and returns 1. [2, 3] is completely inside and returns its stored 7 without going down.

### The Right Side

[4, 7] asks [4, 5] and [6, 7]. [4, 5] is completely inside and returns 6. [6, 7] is partial, so it asks its leaves. Leaf [6, 6] is inside and returns 8. Leaf [7, 7] is outside and returns 0.

![Query trace on the tree. The root and the nodes 0,3 and 4,7 are partial overlaps. So are 0,1 and 6,7. 2,3 returns 7 and 4,5 returns 6. Leaves 1 and 6 return 1 and 8. Leaves 0 and 7 are outside. Leaves 2 to 5 are not visited](images/segment-tree-range-sum-query/07-query-trace-f3c4916b.png)

*Blue nodes split. Red nodes give their stored sum. Grey nodes are outside and give 0.*

| Call | Node range | Case | Returns |
|---|---|---|---|
| 1 | [0,7] | partial | 8 + 14 = 22 |
| 2 | [0,3] | partial | 1 + 7 = 8 |
| 3 | [0,1] | partial | 0 + 1 = 1 |
| 4 | [0,0] | outside | 0 |
| 5 | [1,1] | inside | 1 |
| 6 | [2,3] | inside | 7 |
| 7 | [4,7] | partial | 6 + 8 = 14 |
| 8 | [4,5] | inside | 6 |
| 9 | [6,7] | partial | 8 + 0 = 8 |
| 10 | [6,6] | inside | 8 |
| 11 | [7,7] | outside | 0 |

### Add the Answers on the Way Back

Each partial node returns left answer + right answer. [0, 1] gives 0 + 1 = 1 and [0, 3] gives 1 + 7 = 8. On the right side [6, 7] gives 8 + 0 = 8 and [4, 7] gives 6 + 8 = 14. Finally the root gives 8 + 14 = **22**.

![Return values flowing up. 0,1 returns 1 and 2,3 returns 7, so 0,3 returns 8. 4,5 returns 6 and 6,7 returns 8, so 4,7 returns 14. The root returns 22](images/segment-tree-range-sum-query/08-returns-15bf49bb.png)

*Answers are added on the way back up: 8 + 14 = 22.*

Check by hand: 1 + 4 + 3 + 5 + 1 + 8 = 22. The answer matches.

We made 11 calls and never visited the leaves 2, 3, 4 and 5. The nodes [2, 3] and [4, 5] answered for them. On a big array this saving is huge, because the number of calls grows with log n and not with the length of the range.

## 6. Point Update

A **point update** changes one element, `arr[idx] = val`, and fixes every stored sum that includes it.

Only the nodes whose range contains `idx` change. These are the nodes on the path from the root down to the leaf of `idx`, one per level.

### Go Down to the Leaf

Let us set `arr[3] = 6` (it was 3). At each node compare idx with `mid`. If idx ≤ mid go left, otherwise go right. [0, 7] has mid 3, so we go left to [0, 3]. [0, 3] has mid 1, so we go right to [2, 3]. [2, 3] has mid 2, so we go right to the leaf [3, 3] and write 6.

### Fix the Sums on the Way Back

Each node on the path recomputes left child + right child. First [2, 3] = 4 + 6 = 10. Then [0, 3] = 3 + 10 = 13. Last of all the root [0, 7] = 13 + 17 = 30.

![Update path for arr3 from 3 to 6. Leaf 3 becomes 6 and 2,3 goes from 7 to 10. 0,3 goes from 10 to 13 and the root goes from 27 to 30. 4,7 = 17 and 0,1 = 3 do not change](images/segment-tree-range-sum-query/09-update-path-c3f39ff8.png)

*Only the 4 nodes on the path change. There is one per level.*

| Node range | Before | After | Why |
|---|---|---|---|
| [3,3] (leaf) | 3 | 6 | new value |
| [2,3] | 7 | 10 | 4 + 6 |
| [0,3] | 10 | 13 | 3 + 10 |
| [0,7] (root) | 27 | 30 | 13 + 17 |

Now `query(1, 6)` returns 1 + 10 + 6 + 8 = **25**. By hand: 1 + 4 + 6 + 5 + 1 + 8 = 25. It matches.

> **Note:** Another way to update is to add the difference (here 6 − 3 = 3) to every node on the path. It gives the same result for sum, but recomputing left + right works for min and max too.

## 7. Code Implementation

`build` fills `tree` for the range [l, r] at index `node`. `query` returns the sum of `arr[ql]` to `arr[qr]`. `update` sets `arr[idx] = val` and fixes the sums on the path.

Every call starts at the root: `build(arr, 0, 0, n − 1)`, `query(0, 0, n − 1, ql, qr)` and `update(0, 0, n − 1, idx, val)`. C# uses PascalCase names: Build, Query and Update.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<long long> tree;

void build(const vector<int>& arr, int node, int l, int r) {
    if (l == r) {
        tree[node] = arr[l];
        return;
    }
    int mid = (l + r) / 2;
    build(arr, 2 * node + 1, l, mid);
    build(arr, 2 * node + 2, mid + 1, r);
    tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
}

long long query(int node, int l, int r, int ql, int qr) {
    if (qr < l || r < ql) {
        return 0;
    }
    if (ql <= l && r <= qr) {
        return tree[node];
    }
    int mid = (l + r) / 2;
    return query(2 * node + 1, l, mid, ql, qr) + query(2 * node + 2, mid + 1, r, ql, qr);
}

void update(int node, int l, int r, int idx, int val) {
    if (l == r) {
        tree[node] = val;
        return;
    }
    int mid = (l + r) / 2;
    if (idx <= mid) {
        update(2 * node + 1, l, mid, idx, val);
    } else {
        update(2 * node + 2, mid + 1, r, idx, val);
    }
    tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
}

int main() {
    vector<int> arr = {2, 1, 4, 3, 5, 1, 8, 3};
    int n = arr.size();
    tree.assign(4 * n, 0);
    build(arr, 0, 0, n - 1);
    cout << "sum(1, 6) = " << query(0, 0, n - 1, 1, 6) << endl;
    update(0, 0, n - 1, 3, 6);
    cout << "after arr[3] = 6, sum(1, 6) = " << query(0, 0, n - 1, 1, 6) << endl;
    cout << "root = " << tree[0] << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static long[] tree;

    static void build(int[] arr, int node, int l, int r) {
        if (l == r) {
            tree[node] = arr[l];
            return;
        }
        int mid = (l + r) / 2;
        build(arr, 2 * node + 1, l, mid);
        build(arr, 2 * node + 2, mid + 1, r);
        tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
    }

    static long query(int node, int l, int r, int ql, int qr) {
        if (qr < l || r < ql) {
            return 0;
        }
        if (ql <= l && r <= qr) {
            return tree[node];
        }
        int mid = (l + r) / 2;
        return query(2 * node + 1, l, mid, ql, qr) + query(2 * node + 2, mid + 1, r, ql, qr);
    }

    static void update(int node, int l, int r, int idx, int val) {
        if (l == r) {
            tree[node] = val;
            return;
        }
        int mid = (l + r) / 2;
        if (idx <= mid) {
            update(2 * node + 1, l, mid, idx, val);
        } else {
            update(2 * node + 2, mid + 1, r, idx, val);
        }
        tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
    }

    public static void main(String[] args) {
        int[] arr = {2, 1, 4, 3, 5, 1, 8, 3};
        int n = arr.length;
        tree = new long[4 * n];
        build(arr, 0, 0, n - 1);
        System.out.println("sum(1, 6) = " + query(0, 0, n - 1, 1, 6));
        update(0, 0, n - 1, 3, 6);
        System.out.println("after arr[3] = 6, sum(1, 6) = " + query(0, 0, n - 1, 1, 6));
        System.out.println("root = " + tree[0]);
    }
}

```

**python**

```python
tree = []


def build(arr, node, l, r):
    if l == r:
        tree[node] = arr[l]
        return
    mid = (l + r) // 2
    build(arr, 2 * node + 1, l, mid)
    build(arr, 2 * node + 2, mid + 1, r)
    tree[node] = tree[2 * node + 1] + tree[2 * node + 2]


def query(node, l, r, ql, qr):
    if qr < l or r < ql:
        return 0
    if ql <= l and r <= qr:
        return tree[node]
    mid = (l + r) // 2
    return query(2 * node + 1, l, mid, ql, qr) + query(2 * node + 2, mid + 1, r, ql, qr)


def update(node, l, r, idx, val):
    if l == r:
        tree[node] = val
        return
    mid = (l + r) // 2
    if idx <= mid:
        update(2 * node + 1, l, mid, idx, val)
    else:
        update(2 * node + 2, mid + 1, r, idx, val)
    tree[node] = tree[2 * node + 1] + tree[2 * node + 2]


def main():
    arr = [2, 1, 4, 3, 5, 1, 8, 3]
    n = len(arr)
    tree[:] = [0] * (4 * n)
    build(arr, 0, 0, n - 1)
    print("sum(1, 6) =", query(0, 0, n - 1, 1, 6))
    update(0, 0, n - 1, 3, 6)
    print("after arr[3] = 6, sum(1, 6) =", query(0, 0, n - 1, 1, 6))
    print("root =", tree[0])


if __name__ == "__main__":
    main()

```

**csharp**

```csharp
using System;

public class Program
{
    static long[] tree;

    static void Build(int[] arr, int node, int l, int r)
    {
        if (l == r)
        {
            tree[node] = arr[l];
            return;
        }
        int mid = (l + r) / 2;
        Build(arr, 2 * node + 1, l, mid);
        Build(arr, 2 * node + 2, mid + 1, r);
        tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
    }

    static long Query(int node, int l, int r, int ql, int qr)
    {
        if (qr < l || r < ql)
        {
            return 0;
        }
        if (ql <= l && r <= qr)
        {
            return tree[node];
        }
        int mid = (l + r) / 2;
        return Query(2 * node + 1, l, mid, ql, qr) + Query(2 * node + 2, mid + 1, r, ql, qr);
    }

    static void Update(int node, int l, int r, int idx, int val)
    {
        if (l == r)
        {
            tree[node] = val;
            return;
        }
        int mid = (l + r) / 2;
        if (idx <= mid)
        {
            Update(2 * node + 1, l, mid, idx, val);
        }
        else
        {
            Update(2 * node + 2, mid + 1, r, idx, val);
        }
        tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
    }

    static void Main()
    {
        int[] arr = { 2, 1, 4, 3, 5, 1, 8, 3 };
        int n = arr.Length;
        tree = new long[4 * n];
        Build(arr, 0, 0, n - 1);
        Console.WriteLine("sum(1, 6) = " + Query(0, 0, n - 1, 1, 6));
        Update(0, 0, n - 1, 3, 6);
        Console.WriteLine("after arr[3] = 6, sum(1, 6) = " + Query(0, 0, n - 1, 1, 6));
        Console.WriteLine("root = " + tree[0]);
    }
}

```

**go**

```go
package main

import "fmt"

var tree []int64

func build(arr []int, node, l, r int) {
	if l == r {
		tree[node] = int64(arr[l])
		return
	}
	mid := (l + r) / 2
	build(arr, 2*node+1, l, mid)
	build(arr, 2*node+2, mid+1, r)
	tree[node] = tree[2*node+1] + tree[2*node+2]
}

func query(node, l, r, ql, qr int) int64 {
	if qr < l || r < ql {
		return 0
	}
	if ql <= l && r <= qr {
		return tree[node]
	}
	mid := (l + r) / 2
	return query(2*node+1, l, mid, ql, qr) + query(2*node+2, mid+1, r, ql, qr)
}

func update(node, l, r, idx, val int) {
	if l == r {
		tree[node] = int64(val)
		return
	}
	mid := (l + r) / 2
	if idx <= mid {
		update(2*node+1, l, mid, idx, val)
	} else {
		update(2*node+2, mid+1, r, idx, val)
	}
	tree[node] = tree[2*node+1] + tree[2*node+2]
}

func main() {
	arr := []int{2, 1, 4, 3, 5, 1, 8, 3}
	n := len(arr)
	tree = make([]int64, 4*n)
	build(arr, 0, 0, n-1)
	fmt.Println("sum(1, 6) =", query(0, 0, n-1, 1, 6))
	update(0, 0, n-1, 3, 6)
	fmt.Println("after arr[3] = 6, sum(1, 6) =", query(0, 0, n-1, 1, 6))
	fmt.Println("root =", tree[0])
}

```

- `main` creates `tree` with 4 × n zeros before it calls `build`. That is `tree.assign(4 * n, 0)` in C++, `tree = new long[4 * n]` in Java and C#, `tree[:] = [0] * (4 * n)` in Python and `tree = make([]int64, 4*n)` in Go.
- The sums are 64 bit (`long long`, `long`, `int64`) because a sum of many large values can pass about 2 billion. Python integers never overflow.
- In `build` and `update`, the leaf case `l == r` stops the recursion. The last line `tree[node] = tree[2 * node + 1] + tree[2 * node + 2]` recomputes a parent after its children are ready.
- In `query` the first `if` is the outside case and returns 0. The second `if` is the inside case and returns `tree[node]`. The last line is the partial case, which adds the left and right answers.
- `update` goes into only one child. That is the child whose range holds `idx`, so it touches one node per level.
- `main` runs the doc's example on `arr = [2, 1, 4, 3, 5, 1, 8, 3]`. `query(0, 0, 7, 1, 6)` returns 22. After `update(0, 0, 7, 3, 6)` it returns 25 and the root holds 30. These match the dry runs.

## 8. Segment Tree vs Fenwick Tree

A **Fenwick tree** (also called a Binary Indexed Tree) is another structure for the same job. It stores partial sums in one array of size n + 1 and answers **prefix sums** in O(log n). A range sum is then prefix(r) − prefix(l − 1).

| Point | Segment Tree | Fenwick Tree |
|---|---|---|
| Memory | About 4n | n + 1 |
| Range sum and point update | O(log n) each | O(log n) each |
| Works for | Any associative operation: sum, min, max, gcd | Mainly sum, because a range needs subtraction |
| Code | Longer, recursive | Short, two small loops |
| Range updates | Yes, with lazy propagation | Only sum, with a second tree trick |

Why can a Fenwick tree not do range min easily? It gets a range by subtracting two prefixes. You can subtract sums, but you cannot "subtract" a minimum. The values min(prefix(r)) and min(prefix(l − 1)) do not give the min of [l, r].

> 💡 For a plain range sum with point updates a Fenwick tree is often the shorter choice. Use a segment tree for min, max, gcd or anything more complex.

## 9. Time and Space Complexity

Let n be the number of array elements. The tree has about log n levels, because each level halves the range.

| Operation | Time | Space | Why |
|---|---|---|---|
| Build | O(n) | O(n) | 2n − 1 nodes, O(1) work each, array of 4n |
| Range sum query | O(log n) | O(log n) | At most 4 nodes per level, recursion depth log n |
| Point update | O(log n) | O(log n) | One node per level, recursion depth log n |
| Naive loop query | O(n) | O(1) | Reads every cell in the range |

Why is build O(n)? Every node is created once and does one addition. A tree with n leaves has 2n − 1 nodes, so the total work is about 2n.

Why is a query O(log n)? Only nodes that contain `ql` or `qr` can be a partial overlap, so at most 2 nodes per level are partial. Each of them calls 2 children, so at most 4 nodes per level are visited. With about log n levels that is at most about 4 log n calls.

The extra space for one query or update is the recursion stack. It holds one frame per level, so it is O(log n). The tree itself takes O(n) space.

## 10. Common Mistakes

These are the bugs beginners hit most often with a sum segment tree.

- **Wrong value for the outside case.** Returning infinity or −1 (copied from a min tree) adds garbage to the answer. Fix: for sum always return 0, which is the identity.
- **Going deeper when a node is fully inside.** The answer is still correct, but the query visits every leaf in the range and becomes O(n). Fix: return `tree[node]` right away.
- **Array too small.** Sizing `tree` as 2n works only when n is a power of 2 and gives index errors otherwise. Fix: use 4 × n.
- **Wrong split of the range.** Using [l, mid − 1] and [mid, r] is wrong. So is [l, mid] and [mid, r]. Such a split breaks the tree or recurses forever on a 2 element range. Fix: left child [l, mid], right child [mid + 1, r].
- **Not fixing the parents after an update.** Changing only the leaf leaves old sums above it. Fix: after the recursive call recompute `tree[node]` from both children.
- **Integer overflow.** The root holds the sum of the whole array, which can pass about 2 billion. Fix: store sums in a 64 bit type.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for the **sum of a range** [l, r] of an array, many times.
- Elements can **change** between queries, so prefix sums would need rebuilding.
- Both n and the number of operations are large, often up to 10⁵ or more. So O(n) per operation is too slow.
- The problem gives an API like `update(index, val)` and `sumRange(left, right)`.

![Decision chart. With only a few range sum queries a simple loop is enough. If values never change, use prefix sums. If values change, use a segment tree](images/segment-tree-range-sum-query/10-when-to-use-e9d3683c.png)

*Values that change between queries are the signal for a segment tree.*

### Classic problems

- Range Sum Query Mutable, LeetCode 307 (the example in this doc)
- Count of Smaller Numbers After Self, LeetCode 315 (sum tree over values that counts elements)
- Create Sorted Array through Instructions, LeetCode 1649 (counts in a value range)
- Range Sum Query 2D Mutable, LeetCode 308 (one segment tree per row, or a 2D tree)

## 12. Key Takeaways

- A segment tree stores the sum of a range at every node, with single elements at the leaves and the whole array at the root.
- It works because sum is associative: a parent's sum is left child + right child.
- A query has three cases. Outside returns 0 and inside returns the stored sum. Partial asks both children and adds their answers.
- Any range is covered by O(log n) stored blocks. So a query and a point update both cost O(log n), while build costs O(n).
- The children of `node` are 2 × node + 1 and 2 × node + 2. Split at mid = (l + r) / 2 and size the array 4 × n.
- Pick prefix sums when the array never changes. A Fenwick tree gives a short solution when you only need sums. Pick a segment tree for anything more.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Range Sum Query - Mutable](https://leetcode.com/problems/range-sum-query-mutable/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Fenwick%20Tree%20Binary%20Indexed%20Tree/range-sum-query-mutable.md) |
| 2 | [Range Sum Query 2D - Mutable](https://leetcode.com/problems/range-sum-query-2d-mutable/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Fenwick%20Tree%20Binary%20Indexed%20Tree/range-sum-query-2d-mutable.md) |
