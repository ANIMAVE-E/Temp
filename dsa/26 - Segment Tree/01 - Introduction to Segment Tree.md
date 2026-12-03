# Introduction to Segment Tree

> Learn how a Segment Tree generalizes range queries and updates to any associative operation, and supports efficient range updates via lazy propagation

Source: https://algorithmxlr8.io/dsa-topic/segment-tree-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/segment-tree-introduction-85afb65dcf5217441513.mp4)

[![Video lesson](images/segment-tree-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/segment-tree-introduction-85afb65dcf5217441513.mp4)

## Introduction

A **segment tree** is a binary tree built over an array. Every node stores the answer for one block of the array, such as the sum, the minimum or the maximum of that block.

Think of a school with classes, sections and one principal. Each section head knows the total marks of the section. Each class teacher adds up the sections of the class. The principal adds up the classes. To get the total of a few sections, you ask a few heads instead of every student.

Interview problems often mix two things on one array: "what is the sum or minimum of `arr[l..r]`" and "change `arr[i]`". A segment tree answers both in **O(log n)** each. With a simple array, one of the two always costs O(n).

By the end you will be able to build a segment tree and use it for fast range queries and range updates.

![Segment tree over 2, 4, 5, 7: root 0, 3 = 18, children 0, 1 = 6 and 2, 3 = 12, leaves 2, 4, 5, 7](images/segment-tree-introduction/01-overview-9538c47b.png)

*Every node stores the sum of its range. The leaves are the array values.*

## 1. The Problem It Solves

Here is the array we will use through the whole doc: `arr = [2, 4, 5, 7]` at indices 0 to 3. We want two operations.

- **Range query**: return the sum of `arr[l]` to `arr[r]`, both ends included. For example the sum of indices 1 to 3 is 4 + 5 + 7 = 16.
- **Point update**: set one cell to a new value, for example `arr[1] = 10`.

### The Naive Ways

A **plain array** updates a cell in O(1). But every query has to loop over the range, and that costs O(n).

A **prefix sum array** keeps the sum of the first i cells in `prefix[i]`. It answers a query in O(1) as `prefix[r + 1] − prefix[l]`. But one update changes every prefix after it, and that costs O(n).

| Approach | Range query | Point update |
|---|---|---|
| Plain array | O(n) | O(1) |
| Prefix sums | O(1) | O(n) |
| Segment tree | O(log n) | O(log n) |

![A plain array has O(n) query and O(1) update. Prefix sums have O(1) query and O(n) update. Both can cost O(n × q) over q operations](images/segment-tree-introduction/02-naive-bab08d64.png)

*Each simple approach makes one of the two operations slow.*

### Why the Naive Way Is Slow

With q operations of both kinds, either approach can cost O(n × q). For n = 100,000 and q = 100,000 that is about 10 billion steps.

Prefix sums also fail for minimum and maximum. You cannot get the minimum of a range by subtracting two prefix minimums, because min has no "undo".

## 2. The Core Idea

Split the array in half again and again. Every block you create becomes a node, and the node stores the **precomputed answer** for its block.

Now any range is just a few of these blocks joined together. The range 1 to 3 is the block [1, 1] plus the block [2, 3]. So its sum is 4 + 12 = 16. We found it from two stored values instead of three cells.

![Node 1, 1 with sum 4 and node 2, 3 with sum 12 add up to the sum of 1, 3, which is 16](images/segment-tree-introduction/03-core-idea-7b4ffdad.png)

*The range [1, 3] is built from two stored blocks: 4 + 12 = 16.*

> 💡 **Store the answer for every half and every half of a half, down to single cells.** Any range is then a union of O(log n) stored blocks. A change to one cell touches only the O(log n) blocks that contain it.

Why is this correct? Sum is **associative**: (a + b) + c = a + (b + c). So the way we group the blocks does not matter. The stored block answers always add up to the true range answer.

The same trick works for any associative operation like min, max, gcd or XOR. Only the combine step changes.

## 3. How the Tree Is Stored

The top node is the **root**. It covers the whole range [0, n − 1]. A node that covers [lo, hi] first finds the middle `mid = lo + (hi − lo) / 2`. Its **left child** covers [lo, mid] and its **right child** covers [mid + 1, hi].

Splitting stops at a **leaf**. A leaf is a node with `lo == hi`, so it covers just one cell. For our array the root [0, 3] splits into [0, 1] and [2, 3]. Those two then split into the four leaves.

### Nodes Live in One Array

We do not create node objects with pointers. We number the nodes and keep their values in one array called `tree`. The root is node 1. A node with number i has its children at 2i and 2i + 1.

![Node 1 has children 2 and 3. Node 2 has children 4 and 5. Node 3 has children 6 and 7. The values are 18, 6, 12, 2, 4, 5, 7](images/segment-tree-introduction/04-node-index-beb6f0ac.png)

*Children of node i sit at 2i and 2i + 1, so no pointers are needed.*

For our array `tree[1] = 18`, `tree[2] = 6`, `tree[3] = 12` and `tree[4..7] = 2, 4, 5, 7`. This is the same layout as a binary heap.

Be careful: the **node number** is a position in `tree`, not an index of `arr`. Node 5 holds `arr[1]`.

### How Big the Tree Array Must Be

The tree has exactly **2n − 1 nodes**: n leaves and n − 1 inner nodes. This is because every inner node merges two blocks into one. The tree has about log₂ n + 1 levels.

When n is not a power of two, the numbering leaves gaps. The largest node number can then be close to 4n. That is why we allocate `4 * n` slots. For n = 4 we only use slots 1 to 7. Slot 0 stays unused.

> **Note:** Always allocate 4n. A size of 2n works when n is a power of two, but it quietly writes out of bounds for other sizes. For example, n = 6 needs node number 13 but 2n gives only slots 0 to 11.

## 4. Building the Tree

Build starts at the root with the range [0, n − 1]. At a leaf it copies `arr[lo]`. At an inner node it first builds both children. Then it stores their sum.

![Leaves 0, 0 = 2 and 1, 1 = 4 combine into their parent 0, 1 = 2 + 4 = 6](images/segment-tree-introduction/05-build-combine-70c7d9f2.png)

*A parent is filled only after both children: 2 + 4 = 6.*

Here is the order in which `build(arr, 1, 0, 3)` fills the nodes for `arr = [2, 4, 5, 7]`.

| Order | Node | Range | How | tree[node] |
|---|---|---|---|---|
| 1 | 4 | [0, 0] | leaf copies arr[0] | 2 |
| 2 | 5 | [1, 1] | leaf copies arr[1] | 4 |
| 3 | 2 | [0, 1] | tree[4] + tree[5] | 2 + 4 = 6 |
| 4 | 6 | [2, 2] | leaf copies arr[2] | 5 |
| 5 | 7 | [3, 3] | leaf copies arr[3] | 7 |
| 6 | 3 | [2, 3] | tree[6] + tree[7] | 5 + 7 = 12 |
| 7 | 1 | [0, 3] | tree[2] + tree[3] | 6 + 12 = **18** |

Every node is filled exactly once with O(1) work, so build takes **O(n)** time.

## 5. Range Query and the Three Cases

A query asks for the sum over [l, r]. It starts at the root. At every node it compares the node range [lo, hi] with the query range [l, r]. There are exactly three cases.

- **No overlap**: `r < lo` or `hi < l`. The node shares no cell with the query, so it returns 0. This value is the **identity**: adding it changes nothing.
- **Full overlap**: `l ≤ lo` and `hi ≤ r`. The whole node lies inside the query, so `tree[node]` is already the answer for this part. Return it and do not go deeper.
- **Partial overlap**: anything else. Ask both children and add their answers.

![A node fully outside returns 0. A node fully inside returns treenode. Otherwise ask both children and add](images/segment-tree-introduction/06-three-cases-1faf9a48.png)

*Every query call lands in exactly one of these three cases.*

Take the query [1, 3]. Node [0, 0] is no overlap and gives 0. Node [2, 3] is full overlap and gives 12. Node [0, 1] is partial, so it asks its two children.

> 💡 **Skip it, use it whole or split it.** Full overlap stops early. Only the nodes cut by the query edges split, and that keeps a query at O(log n).

Why only O(log n) nodes? A node splits only if a query edge (l or r) cuts through it. On each level at most two nodes are cut. Each cut node has two children, so at most 4 nodes per level are visited. With about log₂ n levels, that is O(log n).

## 6. Point Update

To set `arr[idx] = val`, walk from the root down to the leaf of idx. At each node go left if `idx ≤ mid`. Otherwise go right. Only one child is visited per level.

At the leaf, store the new value. Then walk back up the same path. Every node on it recomputes its value from its two children, because its block contains the changed cell.

![Setting arr1 to 10. Leaf 1, 1 becomes 10. Node 0, 1 becomes 2 + 10 = 12. The root becomes 12 + 12 = 24. Other nodes are unchanged](images/segment-tree-introduction/08-update-path-9d9aea4d.png)

*Only the root to leaf path of index 1 changes: 10, 12 and 24.*

Take `arr[1] = 10`. Leaf [1, 1] changes from 4 to 10. Node [0, 1] becomes 2 + 10 = 12 and the root becomes 12 + 12 = 24. The other four nodes do not contain index 1, so they stay the same.

The path has one node per level, so a point update takes **O(log n)** time.

## 7. Step by Step Example

We now run the full flow on `arr = [2, 4, 5, 7]`. First we query the sum of [1, 3]. Then we set `arr[1] = 10` and query [1, 3] again. The tree is the one built in section 4: `tree[1..7] = 18, 6, 12, 2, 4, 5, 7`.

### Query the Range 1 to 3

The call is `query(1, 0, 3, 1, 3)`. It starts at node 1 with node range [0, 3] and query range [1, 3]. The picture shows which case each node hits.

![Query 1, 3. The root and 0, 1 are partial. 0, 0 is no overlap and returns 0. 1, 1 is full and returns 4. 2, 3 is full and returns 12, so its leaves are not visited. The total is 16](images/segment-tree-introduction/07-query-trace-513a357a.png)

*Five nodes are visited. The leaves of [2, 3] are never reached.*

| Call | Node | Range | Case | Returns |
|---|---|---|---|---|
| 1 | 1 | [0, 3] | partial, mid = 1 | waits for children |
| 2 | 2 | [0, 1] | partial, mid = 0 | waits for children |
| 3 | 4 | [0, 0] | no overlap, 0 < 1 | 0 |
| 4 | 5 | [1, 1] | full, inside [1, 3] | 4 |
| 5 | 2 | [0, 1] | adds its children | 0 + 4 = 4 |
| 6 | 3 | [2, 3] | full, inside [1, 3] | 12 |
| 7 | 1 | [0, 3] | adds its children | 4 + 12 = **16** |

The answer is **16**, which matches 4 + 5 + 7. Only 5 of the 7 nodes were visited, because node 3 answered for two cells at once.

### Update Index 1 to 10

The call is `update(1, 0, 3, 1, 10)`. It follows the path drawn in section 6.

| Move | Node | Range | What happens | tree[node] |
|---|---|---|---|---|
| 1 | 1 | [0, 3] | mid = 1, idx 1 ≤ 1, go left | unchanged for now |
| 2 | 2 | [0, 1] | mid = 0, idx 1 > 0, go right | unchanged for now |
| 3 | 5 | [1, 1] | leaf, store 10 | 4 → 10 |
| 4 | 2 | [0, 1] | recompute tree[4] + tree[5] | 2 + 10 = 12 |
| 5 | 1 | [0, 3] | recompute tree[2] + tree[3] | 12 + 12 = 24 |

The tree is now `tree[1..7] = 24, 12, 12, 2, 10, 5, 7`. This matches the new array [2, 10, 5, 7].

### Query 1 to 3 Again

The same five nodes are visited. Node [0, 0] gives 0 and node [1, 1] now gives 10. Node [2, 3] still gives 12. So the answer is 0 + 10 + 12 = **22**. Check: 10 + 5 + 7 = 22.

## 8. Code Implementation

`SegmentTree` builds the sum tree from an array. `update(node, lo, hi, idx, val)` sets `arr[idx] = val` and `query(node, lo, hi, l, r)` returns the sum of `arr[l..r]`. Both are always started from the root with `node = 1`, `lo = 0` and `hi = n − 1`.

C# uses PascalCase method names. Python uses snake_case for `left_sum` and `right_sum`. Go uses a `NewSegmentTree` function as the constructor and `int64` values.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

class SegmentTree {
    vector<long long> tree;
    int n;

public:
    SegmentTree(vector<long long>& arr) {
        n = arr.size();
        tree.assign(4 * n, 0);
        if (n > 0) build(arr, 1, 0, n - 1);
    }

    void build(vector<long long>& arr, int node, int lo, int hi) {
        if (lo == hi) {
            tree[node] = arr[lo];
            return;
        }
        int mid = lo + (hi - lo) / 2;
        build(arr, 2 * node, lo, mid);
        build(arr, 2 * node + 1, mid + 1, hi);
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    void update(int node, int lo, int hi, int idx, long long val) {
        if (lo == hi) {
            tree[node] = val;
            return;
        }
        int mid = lo + (hi - lo) / 2;
        if (idx <= mid) {
            update(2 * node, lo, mid, idx, val);
        } else {
            update(2 * node + 1, mid + 1, hi, idx, val);
        }
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    long long query(int node, int lo, int hi, int l, int r) {
        if (r < lo || hi < l) return 0;
        if (l <= lo && hi <= r) return tree[node];
        int mid = lo + (hi - lo) / 2;
        long long leftSum = query(2 * node, lo, mid, l, r);
        long long rightSum = query(2 * node + 1, mid + 1, hi, l, r);
        return leftSum + rightSum;
    }
};

int main() {
    vector<long long> arr = {2, 4, 5, 7};
    SegmentTree st(arr);
    cout << st.query(1, 0, 3, 1, 3) << endl;
    st.update(1, 0, 3, 1, 10);
    cout << st.query(1, 0, 3, 1, 3) << endl;
    cout << st.query(1, 0, 3, 0, 3) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        long[] arr = {2, 4, 5, 7};
        SegmentTree st = new SegmentTree(arr);
        System.out.println(st.query(1, 0, 3, 1, 3));
        st.update(1, 0, 3, 1, 10);
        System.out.println(st.query(1, 0, 3, 1, 3));
        System.out.println(st.query(1, 0, 3, 0, 3));
    }
}

class SegmentTree {
    long[] tree;
    int n;

    SegmentTree(long[] arr) {
        n = arr.length;
        tree = new long[4 * n];
        if (n > 0) build(arr, 1, 0, n - 1);
    }

    void build(long[] arr, int node, int lo, int hi) {
        if (lo == hi) {
            tree[node] = arr[lo];
            return;
        }
        int mid = lo + (hi - lo) / 2;
        build(arr, 2 * node, lo, mid);
        build(arr, 2 * node + 1, mid + 1, hi);
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    void update(int node, int lo, int hi, int idx, long val) {
        if (lo == hi) {
            tree[node] = val;
            return;
        }
        int mid = lo + (hi - lo) / 2;
        if (idx <= mid) {
            update(2 * node, lo, mid, idx, val);
        } else {
            update(2 * node + 1, mid + 1, hi, idx, val);
        }
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    long query(int node, int lo, int hi, int l, int r) {
        if (r < lo || hi < l) return 0;
        if (l <= lo && hi <= r) return tree[node];
        int mid = lo + (hi - lo) / 2;
        long leftSum = query(2 * node, lo, mid, l, r);
        long rightSum = query(2 * node + 1, mid + 1, hi, l, r);
        return leftSum + rightSum;
    }
}

```

**python**

```python
class SegmentTree:
    def __init__(self, arr):
        self.n = len(arr)
        self.tree = [0] * (4 * self.n)
        if self.n > 0:
            self.build(arr, 1, 0, self.n - 1)

    def build(self, arr, node, lo, hi):
        if lo == hi:
            self.tree[node] = arr[lo]
            return
        mid = lo + (hi - lo) // 2
        self.build(arr, 2 * node, lo, mid)
        self.build(arr, 2 * node + 1, mid + 1, hi)
        self.tree[node] = self.tree[2 * node] + self.tree[2 * node + 1]

    def update(self, node, lo, hi, idx, val):
        if lo == hi:
            self.tree[node] = val
            return
        mid = lo + (hi - lo) // 2
        if idx <= mid:
            self.update(2 * node, lo, mid, idx, val)
        else:
            self.update(2 * node + 1, mid + 1, hi, idx, val)
        self.tree[node] = self.tree[2 * node] + self.tree[2 * node + 1]

    def query(self, node, lo, hi, l, r):
        if r < lo or hi < l:
            return 0
        if l <= lo and hi <= r:
            return self.tree[node]
        mid = lo + (hi - lo) // 2
        left_sum = self.query(2 * node, lo, mid, l, r)
        right_sum = self.query(2 * node + 1, mid + 1, hi, l, r)
        return left_sum + right_sum


if __name__ == "__main__":
    arr = [2, 4, 5, 7]
    st = SegmentTree(arr)
    print(st.query(1, 0, 3, 1, 3))
    st.update(1, 0, 3, 1, 10)
    print(st.query(1, 0, 3, 1, 3))
    print(st.query(1, 0, 3, 0, 3))
```

**csharp**

```csharp
using System;

class SegmentTree
{
    long[] tree;
    int n;

    public SegmentTree(long[] arr)
    {
        n = arr.Length;
        tree = new long[4 * n];
        if (n > 0) Build(arr, 1, 0, n - 1);
    }

    public void Build(long[] arr, int node, int lo, int hi)
    {
        if (lo == hi)
        {
            tree[node] = arr[lo];
            return;
        }
        int mid = lo + (hi - lo) / 2;
        Build(arr, 2 * node, lo, mid);
        Build(arr, 2 * node + 1, mid + 1, hi);
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    public void Update(int node, int lo, int hi, int idx, long val)
    {
        if (lo == hi)
        {
            tree[node] = val;
            return;
        }
        int mid = lo + (hi - lo) / 2;
        if (idx <= mid)
        {
            Update(2 * node, lo, mid, idx, val);
        }
        else
        {
            Update(2 * node + 1, mid + 1, hi, idx, val);
        }
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    public long Query(int node, int lo, int hi, int l, int r)
    {
        if (r < lo || hi < l) return 0;
        if (l <= lo && hi <= r) return tree[node];
        int mid = lo + (hi - lo) / 2;
        long leftSum = Query(2 * node, lo, mid, l, r);
        long rightSum = Query(2 * node + 1, mid + 1, hi, l, r);
        return leftSum + rightSum;
    }
}

class Program
{
    static void Main()
    {
        long[] arr = { 2, 4, 5, 7 };
        SegmentTree st = new SegmentTree(arr);
        Console.WriteLine(st.Query(1, 0, 3, 1, 3));
        st.Update(1, 0, 3, 1, 10);
        Console.WriteLine(st.Query(1, 0, 3, 1, 3));
        Console.WriteLine(st.Query(1, 0, 3, 0, 3));
    }
}
```

**go**

```go
package main

import "fmt"

type SegmentTree struct {
	tree []int64
	n    int
}

func NewSegmentTree(arr []int64) *SegmentTree {
	st := &SegmentTree{tree: make([]int64, 4*len(arr)), n: len(arr)}
	if st.n > 0 {
		st.build(arr, 1, 0, st.n-1)
	}
	return st
}

func (st *SegmentTree) build(arr []int64, node, lo, hi int) {
	if lo == hi {
		st.tree[node] = arr[lo]
		return
	}
	mid := lo + (hi-lo)/2
	st.build(arr, 2*node, lo, mid)
	st.build(arr, 2*node+1, mid+1, hi)
	st.tree[node] = st.tree[2*node] + st.tree[2*node+1]
}

func (st *SegmentTree) update(node, lo, hi, idx int, val int64) {
	if lo == hi {
		st.tree[node] = val
		return
	}
	mid := lo + (hi-lo)/2
	if idx <= mid {
		st.update(2*node, lo, mid, idx, val)
	} else {
		st.update(2*node+1, mid+1, hi, idx, val)
	}
	st.tree[node] = st.tree[2*node] + st.tree[2*node+1]
}

func (st *SegmentTree) query(node, lo, hi, l, r int) int64 {
	if r < lo || hi < l {
		return 0
	}
	if l <= lo && hi <= r {
		return st.tree[node]
	}
	mid := lo + (hi-lo)/2
	leftSum := st.query(2*node, lo, mid, l, r)
	rightSum := st.query(2*node+1, mid+1, hi, l, r)
	return leftSum + rightSum
}

func main() {
	arr := []int64{2, 4, 5, 7}
	st := NewSegmentTree(arr)
	fmt.Println(st.query(1, 0, 3, 1, 3))
	st.update(1, 0, 3, 1, 10)
	fmt.Println(st.query(1, 0, 3, 1, 3))
	fmt.Println(st.query(1, 0, 3, 0, 3))
}
```

- `tree` has `4 * n` slots and the root is node 1. So the children of `node` are `2 * node` and `2 * node + 1`.
- `mid = lo + (hi − lo) / 2` splits a range into [lo, mid] and [mid + 1, hi]. Build, update and query all use this same split. That is how they agree on which node covers which block.
- In `build` and `update` the last line `tree[node] = tree[2 * node] + tree[2 * node + 1]` recomputes a parent after its children are ready.
- In `update` the check `idx ≤ mid` picks the one child whose block holds idx.
- In `query` the first `if` is the no overlap case and returns 0. The second `if` is the full overlap case and returns `tree[node]`. The rest of the function is the partial case.
- With `arr = [2, 4, 5, 7]` the call `query(1, 0, 3, 1, 3)` returns 16. After `update(1, 0, 3, 1, 10)` it returns 22 and the whole range [0, 3] returns 24. The `main` function prints these three values, the same as the dry run.

## 9. Range Updates with Lazy Propagation

Now suppose an update changes a whole range: "add 3 to every cell in [l, r]". Doing a point update for each cell costs up to O(n log n) for one range update. That is too slow.

**Lazy propagation** delays the work. When a node is fully inside the update range, we fix its own sum at once. We also write a note in a second array `lazy[node]` that says "my children still need this add". Then we stop.

### Add 3 to Indices 0 and 1

Start from `arr = [2, 4, 5, 7]` again. The root [0, 3] is a partial overlap, so we go to its children. Node [0, 1] is fully inside [0, 1].

Its sum grows by 3 for each of its 2 cells, so it becomes 6 + 3 × 2 = 12. The `lazy` value of that node becomes 3. Node [2, 3] is no overlap. The root recomputes 12 + 12 = 24.

![After adding 3 to 0, 1, node 0, 1 becomes 12 with lazy 3. Leaves 2 and 4 are stale. The root becomes 24](images/segment-tree-introduction/09-lazy-mark-968fa6b3.png)

*The update stops at [0, 1] and leaves a lazy note. Its leaves are stale.*

The leaves still show 2 and 4. They are **stale**, which means out of date. But nothing has read them yet, so no answer is wrong. The real array is now [5, 7, 5, 7] and its sum is 24.

### Query Index 1 and Push Down

A query for [1, 1] reaches node [0, 1]. That is a partial overlap, so the query must visit the children. Before that it calls **pushDown**. Each child gets the pending add for its own size and takes over the lazy note. Then the parent note is cleared.

![Push down from 0, 1. Its lazy becomes 0. Leaf 0, 0 becomes 2 + 3 = 5 with lazy 3. Leaf 1, 1 becomes 4 + 3 = 7 with lazy 3 and gives the query answer](images/segment-tree-introduction/10-push-down-8d3868bd.png)

*pushDown moves the note one level down. The query then reads 7 from [1, 1].*

Leaf [0, 0] becomes 2 + 3 = 5 and leaf [1, 1] becomes 4 + 3 = 7. Node [0, 0] is no overlap and gives 0. Node [1, 1] is full overlap and gives **7**, which is 4 + 3.

> 💡 **Push down before you go down.** Any update or query that is about to visit the children of a node must first call pushDown on that node.

A range update stops at the same O(log n) nodes that a range query would use. Each pushDown is O(1). So range update and range query both stay at **O(log n)**.

## 10. Lazy Propagation Code

`LazySegmentTree` keeps a second array `lazy` next to `tree`. `updateRange(node, lo, hi, l, r, val)` adds val to every cell in [l, r] and `query(node, lo, hi, l, r)` returns the sum of [l, r].

Python uses `push_down` and `update_range`. C# uses `PushDown`, `UpdateRange` and `Query`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

class LazySegmentTree {
    vector<long long> tree, lazy;
    int n;

public:
    LazySegmentTree(vector<long long>& arr) {
        n = arr.size();
        tree.assign(4 * n, 0);
        lazy.assign(4 * n, 0);
        if (n > 0) build(arr, 1, 0, n - 1);
    }

    void build(vector<long long>& arr, int node, int lo, int hi) {
        if (lo == hi) {
            tree[node] = arr[lo];
            return;
        }
        int mid = lo + (hi - lo) / 2;
        build(arr, 2 * node, lo, mid);
        build(arr, 2 * node + 1, mid + 1, hi);
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    void pushDown(int node, int lo, int hi) {
        if (lazy[node] == 0) return;
        int mid = lo + (hi - lo) / 2;
        int left = 2 * node, right = 2 * node + 1;
        tree[left] += lazy[node] * (mid - lo + 1);
        lazy[left] += lazy[node];
        tree[right] += lazy[node] * (hi - mid);
        lazy[right] += lazy[node];
        lazy[node] = 0;
    }

    void updateRange(int node, int lo, int hi, int l, int r, long long val) {
        if (r < lo || hi < l) return;
        if (l <= lo && hi <= r) {
            tree[node] += val * (hi - lo + 1);
            lazy[node] += val;
            return;
        }
        pushDown(node, lo, hi);
        int mid = lo + (hi - lo) / 2;
        updateRange(2 * node, lo, mid, l, r, val);
        updateRange(2 * node + 1, mid + 1, hi, l, r, val);
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    long long query(int node, int lo, int hi, int l, int r) {
        if (r < lo || hi < l) return 0;
        if (l <= lo && hi <= r) return tree[node];
        pushDown(node, lo, hi);
        int mid = lo + (hi - lo) / 2;
        long long leftSum = query(2 * node, lo, mid, l, r);
        long long rightSum = query(2 * node + 1, mid + 1, hi, l, r);
        return leftSum + rightSum;
    }
};

int main() {
    vector<long long> arr = {2, 4, 5, 7};
    LazySegmentTree st(arr);
    st.updateRange(1, 0, 3, 0, 1, 3);
    cout << st.query(1, 0, 3, 0, 3) << endl;
    cout << st.query(1, 0, 3, 1, 1) << endl;
    cout << st.query(1, 0, 3, 0, 0) << endl;
    cout << st.query(1, 0, 3, 1, 3) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        long[] arr = {2, 4, 5, 7};
        LazySegmentTree st = new LazySegmentTree(arr);
        st.updateRange(1, 0, 3, 0, 1, 3);
        System.out.println(st.query(1, 0, 3, 0, 3));
        System.out.println(st.query(1, 0, 3, 1, 1));
        System.out.println(st.query(1, 0, 3, 0, 0));
        System.out.println(st.query(1, 0, 3, 1, 3));
    }
}

class LazySegmentTree {
    long[] tree, lazy;
    int n;

    LazySegmentTree(long[] arr) {
        n = arr.length;
        tree = new long[4 * n];
        lazy = new long[4 * n];
        if (n > 0) build(arr, 1, 0, n - 1);
    }

    void build(long[] arr, int node, int lo, int hi) {
        if (lo == hi) {
            tree[node] = arr[lo];
            return;
        }
        int mid = lo + (hi - lo) / 2;
        build(arr, 2 * node, lo, mid);
        build(arr, 2 * node + 1, mid + 1, hi);
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    void pushDown(int node, int lo, int hi) {
        if (lazy[node] == 0) return;
        int mid = lo + (hi - lo) / 2;
        int left = 2 * node, right = 2 * node + 1;
        tree[left] += lazy[node] * (mid - lo + 1);
        lazy[left] += lazy[node];
        tree[right] += lazy[node] * (hi - mid);
        lazy[right] += lazy[node];
        lazy[node] = 0;
    }

    void updateRange(int node, int lo, int hi, int l, int r, long val) {
        if (r < lo || hi < l) return;
        if (l <= lo && hi <= r) {
            tree[node] += val * (hi - lo + 1);
            lazy[node] += val;
            return;
        }
        pushDown(node, lo, hi);
        int mid = lo + (hi - lo) / 2;
        updateRange(2 * node, lo, mid, l, r, val);
        updateRange(2 * node + 1, mid + 1, hi, l, r, val);
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    long query(int node, int lo, int hi, int l, int r) {
        if (r < lo || hi < l) return 0;
        if (l <= lo && hi <= r) return tree[node];
        pushDown(node, lo, hi);
        int mid = lo + (hi - lo) / 2;
        long leftSum = query(2 * node, lo, mid, l, r);
        long rightSum = query(2 * node + 1, mid + 1, hi, l, r);
        return leftSum + rightSum;
    }
}

```

**python**

```python
class LazySegmentTree:
    def __init__(self, arr):
        self.n = len(arr)
        self.tree = [0] * (4 * self.n)
        self.lazy = [0] * (4 * self.n)
        if self.n > 0:
            self.build(arr, 1, 0, self.n - 1)

    def build(self, arr, node, lo, hi):
        if lo == hi:
            self.tree[node] = arr[lo]
            return
        mid = lo + (hi - lo) // 2
        self.build(arr, 2 * node, lo, mid)
        self.build(arr, 2 * node + 1, mid + 1, hi)
        self.tree[node] = self.tree[2 * node] + self.tree[2 * node + 1]

    def push_down(self, node, lo, hi):
        if self.lazy[node] == 0:
            return
        mid = lo + (hi - lo) // 2
        left, right = 2 * node, 2 * node + 1
        self.tree[left] += self.lazy[node] * (mid - lo + 1)
        self.lazy[left] += self.lazy[node]
        self.tree[right] += self.lazy[node] * (hi - mid)
        self.lazy[right] += self.lazy[node]
        self.lazy[node] = 0

    def update_range(self, node, lo, hi, l, r, val):
        if r < lo or hi < l:
            return
        if l <= lo and hi <= r:
            self.tree[node] += val * (hi - lo + 1)
            self.lazy[node] += val
            return
        self.push_down(node, lo, hi)
        mid = lo + (hi - lo) // 2
        self.update_range(2 * node, lo, mid, l, r, val)
        self.update_range(2 * node + 1, mid + 1, hi, l, r, val)
        self.tree[node] = self.tree[2 * node] + self.tree[2 * node + 1]

    def query(self, node, lo, hi, l, r):
        if r < lo or hi < l:
            return 0
        if l <= lo and hi <= r:
            return self.tree[node]
        self.push_down(node, lo, hi)
        mid = lo + (hi - lo) // 2
        left_sum = self.query(2 * node, lo, mid, l, r)
        right_sum = self.query(2 * node + 1, mid + 1, hi, l, r)
        return left_sum + right_sum


if __name__ == "__main__":
    arr = [2, 4, 5, 7]
    st = LazySegmentTree(arr)
    st.update_range(1, 0, 3, 0, 1, 3)
    print(st.query(1, 0, 3, 0, 3))
    print(st.query(1, 0, 3, 1, 1))
    print(st.query(1, 0, 3, 0, 0))
    print(st.query(1, 0, 3, 1, 3))
```

**csharp**

```csharp
using System;

class LazySegmentTree
{
    long[] tree, lazy;
    int n;

    public LazySegmentTree(long[] arr)
    {
        n = arr.Length;
        tree = new long[4 * n];
        lazy = new long[4 * n];
        if (n > 0) Build(arr, 1, 0, n - 1);
    }

    public void Build(long[] arr, int node, int lo, int hi)
    {
        if (lo == hi)
        {
            tree[node] = arr[lo];
            return;
        }
        int mid = lo + (hi - lo) / 2;
        Build(arr, 2 * node, lo, mid);
        Build(arr, 2 * node + 1, mid + 1, hi);
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    void PushDown(int node, int lo, int hi)
    {
        if (lazy[node] == 0) return;
        int mid = lo + (hi - lo) / 2;
        int left = 2 * node, right = 2 * node + 1;
        tree[left] += lazy[node] * (mid - lo + 1);
        lazy[left] += lazy[node];
        tree[right] += lazy[node] * (hi - mid);
        lazy[right] += lazy[node];
        lazy[node] = 0;
    }

    public void UpdateRange(int node, int lo, int hi, int l, int r, long val)
    {
        if (r < lo || hi < l) return;
        if (l <= lo && hi <= r)
        {
            tree[node] += val * (hi - lo + 1);
            lazy[node] += val;
            return;
        }
        PushDown(node, lo, hi);
        int mid = lo + (hi - lo) / 2;
        UpdateRange(2 * node, lo, mid, l, r, val);
        UpdateRange(2 * node + 1, mid + 1, hi, l, r, val);
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    public long Query(int node, int lo, int hi, int l, int r)
    {
        if (r < lo || hi < l) return 0;
        if (l <= lo && hi <= r) return tree[node];
        PushDown(node, lo, hi);
        int mid = lo + (hi - lo) / 2;
        long leftSum = Query(2 * node, lo, mid, l, r);
        long rightSum = Query(2 * node + 1, mid + 1, hi, l, r);
        return leftSum + rightSum;
    }
}

class Program
{
    static void Main()
    {
        long[] arr = { 2, 4, 5, 7 };
        LazySegmentTree st = new LazySegmentTree(arr);
        st.UpdateRange(1, 0, 3, 0, 1, 3);
        Console.WriteLine(st.Query(1, 0, 3, 0, 3));
        Console.WriteLine(st.Query(1, 0, 3, 1, 1));
        Console.WriteLine(st.Query(1, 0, 3, 0, 0));
        Console.WriteLine(st.Query(1, 0, 3, 1, 3));
    }
}
```

**go**

```go
package main

import "fmt"

type LazySegmentTree struct {
	tree []int64
	lazy []int64
	n    int
}

func NewLazySegmentTree(arr []int64) *LazySegmentTree {
	n := len(arr)
	st := &LazySegmentTree{tree: make([]int64, 4*n), lazy: make([]int64, 4*n), n: n}
	if n > 0 {
		st.build(arr, 1, 0, n-1)
	}
	return st
}

func (st *LazySegmentTree) build(arr []int64, node, lo, hi int) {
	if lo == hi {
		st.tree[node] = arr[lo]
		return
	}
	mid := lo + (hi-lo)/2
	st.build(arr, 2*node, lo, mid)
	st.build(arr, 2*node+1, mid+1, hi)
	st.tree[node] = st.tree[2*node] + st.tree[2*node+1]
}

func (st *LazySegmentTree) pushDown(node, lo, hi int) {
	if st.lazy[node] == 0 {
		return
	}
	mid := lo + (hi-lo)/2
	left, right := 2*node, 2*node+1
	st.tree[left] += st.lazy[node] * int64(mid-lo+1)
	st.lazy[left] += st.lazy[node]
	st.tree[right] += st.lazy[node] * int64(hi-mid)
	st.lazy[right] += st.lazy[node]
	st.lazy[node] = 0
}

func (st *LazySegmentTree) updateRange(node, lo, hi, l, r int, val int64) {
	if r < lo || hi < l {
		return
	}
	if l <= lo && hi <= r {
		st.tree[node] += val * int64(hi-lo+1)
		st.lazy[node] += val
		return
	}
	st.pushDown(node, lo, hi)
	mid := lo + (hi-lo)/2
	st.updateRange(2*node, lo, mid, l, r, val)
	st.updateRange(2*node+1, mid+1, hi, l, r, val)
	st.tree[node] = st.tree[2*node] + st.tree[2*node+1]
}

func (st *LazySegmentTree) query(node, lo, hi, l, r int) int64 {
	if r < lo || hi < l {
		return 0
	}
	if l <= lo && hi <= r {
		return st.tree[node]
	}
	st.pushDown(node, lo, hi)
	mid := lo + (hi-lo)/2
	leftSum := st.query(2*node, lo, mid, l, r)
	rightSum := st.query(2*node+1, mid+1, hi, l, r)
	return leftSum + rightSum
}

func main() {
	arr := []int64{2, 4, 5, 7}
	st := NewLazySegmentTree(arr)
	st.updateRange(1, 0, 3, 0, 1, 3)
	fmt.Println(st.query(1, 0, 3, 0, 3))
	fmt.Println(st.query(1, 0, 3, 1, 1))
	fmt.Println(st.query(1, 0, 3, 0, 0))
	fmt.Println(st.query(1, 0, 3, 1, 3))
}
```

- `lazy[node] = v` means the sum of this node is already correct. Each cell below it still has to receive + v.
- In `pushDown` the left child covers `mid − lo + 1` cells and the right child covers `hi − mid` cells. Each child sum grows by `lazy[node]` times its own size.
- The children add to their own `lazy` with `+=` instead of `=`. They may already hold an earlier pending add.
- In `updateRange` the full overlap case adds `val * (hi − lo + 1)` to the node sum and stops. Only the partial case pushes down, recurses and recomputes.
- In `query` the full overlap case can return `tree[node]` without a push. That value is already correct.
- Start with `arr = [2, 4, 5, 7]` and call `updateRange(1, 0, 3, 0, 1, 3)`. The `main` function then prints 24 for [0, 3], 7 for [1, 1], 5 for [0, 0] and 19 for [1, 3]. These match the new array [5, 7, 5, 7].

## 11. Common Variations

The tree shape, the indices and the three query cases never change. To use another operation, change only two things: the **combine** step and the **identity** that no overlap returns.

| Operation | Combine | Identity for no overlap |
|---|---|---|
| Sum | a + b | 0 |
| Minimum | min(a, b) | +∞, for example LLONG_MAX |
| Maximum | max(a, b) | −∞, for example LLONG_MIN |
| GCD | gcd(a, b) | 0, since gcd(0, x) = x |
| XOR | a ^ b | 0 |
| Product | a × b | 1 |

Take a range minimum tree on [2, 4, 5, 7] as an example. The root stores 2. A query on [1, 3] returns min(4, 5) = 4 from nodes [1, 1] and [2, 3]. Any no overlap node returns +∞.

- **Lazy propagation with other operations**: it works when a pending update can be applied to a whole node in O(1) and two pending updates can be merged. Examples are range add with range min and range assign with range sum.
- **Merge sort tree**: each node keeps a sorted copy of its block. It counts how many values in [l, r] are below x in O(log² n).
- **Persistent segment tree**: each update creates new nodes only along one path and shares the rest. So you can still query any old version of the array.

## 12. Time and Space Complexity

Every operation except build walks O(log n) nodes, because the tree has about log₂ n + 1 levels and only a few nodes per level are touched.

| Operation | Time | Space | Why |
|---|---|---|---|
| Build | O(n) | O(n) | Each of the 2n − 1 nodes is filled once |
| Point update | O(log n) | O(log n) stack | One node per level on a root to leaf path |
| Range query | O(log n) | O(log n) stack | At most 4 nodes visited per level |
| Lazy range update | O(log n) | O(log n) stack | Same nodes as a query and pushDown is O(1) |

These are worst case bounds and not averages. The O(log n) stack space comes from the recursion depth, which is the height of the tree. The tree itself takes O(n) space: 4n slots plus 4n more for `lazy`.

Compare this with the naive ways. With q mixed operations, a plain array or prefix sums cost O(n × q). A segment tree costs only O(n + q log n).

## 13. Common Mistakes

These are the bugs beginners hit most often with segment trees.

- **Allocating 2n slots.** The node numbers can go past 2n when n is not a power of two. Fix: allocate `4 * n`.
- **Wrong identity value.** Returning 0 for no overlap in a min tree makes every answer 0 or less. Fix: return +∞ for min, −∞ for max and 0 for sum.
- **Forgetting to recompute the parent.** If you skip `tree[node] = tree[2 * node] + tree[2 * node + 1]`, the node keeps its old sum after an update. Fix: recompute on the way back up in build, update and updateRange.
- **Skipping pushDown.** Visiting children without pushing the lazy note reads stale values. Fix: call pushDown in every partial overlap case of both updateRange and query.
- **Ignoring the block size in lazy updates.** Adding just `val` to a sum node is wrong, because every cell in the block grows by val. Fix: add `val * (hi − lo + 1)`.
- **Mixing node numbers and array indices.** `tree[i]` is node i, not `arr[i]`. Fix: always start calls with node 1 and range [0, n − 1]. Use idx only to choose a child.

## 14. When To Use It

Look for these signals in the problem statement.

- Many **range queries** on `arr[l..r]` such as sum, min, max or gcd.
- Those queries are **mixed with updates** to one cell or to a whole range.
- n and the number of operations are large (about 10⁵ or more). Then O(n) per operation is too slow.
- The operation is associative, so two block answers can be merged into one.

![If queries and updates do not mix, use prefix sums or a loop. For sum or XOR with point updates a Fenwick tree also works. Otherwise use a segment tree](images/segment-tree-introduction/11-when-to-use-d143cedf.png)

*Use a segment tree when queries and updates mix and a simpler tool does not fit.*

### Segment Tree or Fenwick Tree

A **Fenwick tree** (binary indexed tree) is a smaller structure for prefix sums. It finds a range answer as prefix(r) − prefix(l − 1), so it needs an operation that can be undone.

| Need | Fenwick tree | Segment tree |
|---|---|---|
| Range sum or XOR, point update | Yes, shorter code | Yes |
| Range min, max or gcd | No, min cannot be undone | Yes |
| Range add with range sum | Yes, with two trees | Yes, with lazy propagation |
| Range assign, range add with min | No | Yes, with lazy propagation |
| Memory | n + 1 slots | 4n slots |

### Classic Problems

- Range Sum Query Mutable, LeetCode 307 (the sum tree with point update from this doc)
- Range minimum query with updates (min tree, identity +∞)
- Count of Smaller Numbers After Self, LeetCode 315 (count tree over sorted values)
- Falling Squares, LeetCode 699 (range assign and range max with lazy propagation over compressed coordinates)
- My Calendar III, LeetCode 732 (range add and range max with lazy propagation over compressed times)

## 15. Key Takeaways

- A segment tree stores the answer for every half and every half of a half, down to single cells.
- Nodes live in one array of size 4n. The root is node 1 and the children of i are 2i and 2i + 1.
- A query has three cases. No overlap returns the identity and full overlap returns the node value. Partial overlap asks both children.
- A point update changes one root to leaf path and recomputes the parents on the way up.
- Build is O(n). Point update, range query and lazy range update are each O(log n).
- Lazy propagation stores pending range updates and pushes them down only when a child is visited.
- It works for any associative operation, not only sum. For min, max, gcd or XOR only the combine step and the identity change.
