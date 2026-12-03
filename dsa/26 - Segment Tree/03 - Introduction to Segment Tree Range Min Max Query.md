# Introduction to Segment Tree Range Min Max Query

*Segment Tree › Range Min/Max Query*

> Learn how min and max range queries use the same segment tree recursion as sum but require a different identity element, plus the index tracking variant

Source: https://algorithmxlr8.io/dsa-topic/segment-tree-range-min-max-query

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/segment-tree-range-min-max-query-5c5cb2e500ddef539f7d.mp4)

[![Video lesson](images/segment-tree-range-min-max-query/video-poster.webp)](https://media.algorithmxlr8.io/dsa/segment-tree-range-min-max-query-5c5cb2e500ddef539f7d.mp4)

## Introduction

A **range minimum query** asks for the smallest value between two positions of an array. A **range maximum query** asks for the largest. A **segment tree** answers both in O(log n) time, even while the array keeps changing.

Think of a school with many classes. Each class teacher knows the shortest student in the class, and the principal knows the shortest in the whole school. To find the shortest student in a few classes, you ask only those teachers instead of measuring every child again.

Min and max queries come up in interviews and contests whenever a question asks for the smallest or largest value in part of an array again and again. The tree is almost the same as a sum segment tree. Only one small detail changes, and if you get it wrong the answers are silently wrong.

By the end of this doc you will be able to build a min or max segment tree and use it to answer range queries quickly, even when the array changes.

![Min segment tree over 5, 2, 8, 1, 9, 3. The root covers 0 to 5 with min 1. Its children cover 0 to 2 with min 2 and 3 to 5 with min 1. The leaves below hold single cells.](images/segment-tree-range-min-max-query/01-overview-9a64699c.png)

*Every node stores the minimum of the range written on it.*

## 1. The Problem It Solves

We will use one array through the whole doc: `arr = [5, 2, 8, 1, 9, 3]`. Its indices go from 0 to 5. We want to answer many questions like **"what is the smallest value from index 1 to index 4?"**

Some steps may also change the array in between. For example, "set `arr[3]` to 7". So we need fast queries and fast updates together.

### The Naive Way

The simplest idea is to walk over the range and keep the smallest value seen so far. For the range 1 to 4 we look at 2, 8, 1 and 9. The answer is **1**.

![Array 5, 2, 8, 1, 9, 3 with cells 1 to 4 marked as the query range. The min of 2, 8, 1, 9 is 1 after 4 checks.](images/segment-tree-range-min-max-query/02-naive-scan-627004c4.png)

*The naive way checks every cell inside the range.*

### Why the Naive Way Is Slow

One query costs up to n steps, which is O(n). An update is cheap at O(1) because we only change one cell.

With n = 100,000 and q = 100,000 queries that is about 10 billion steps. A segment tree brings each query and each update down to O(log n). For n = 100,000 the tree has only about 17 levels.

## 2. The Core Idea

Split the array into ranges and remember the answer for each range. A range is cut in half again and again until each piece holds one cell. These pieces form a binary tree called the segment tree.

The key fact is that the minimum of a range is the minimum of its two halves. For the range 0 to 1 the halves hold 5 and 2. So the range minimum is min(5, 2) = 2.

![Node for range 0 to 1 stores min(5, 2) = 2, built from its two leaf children with values 5 and 2](images/segment-tree-range-min-max-query/03-core-idea-7cfa13c4.png)

*A parent stores the smaller of its two children.*

This works because min is **associative**. That means min(min(a, b), c) = min(a, min(b, c)). The way we group the values does not change the result. So we can split a range anywhere and combine the pieces later. Max and sum are associative too. That is why all three use the same tree.

### The Identity Element

A query sometimes reaches a node whose range has nothing in common with the asked range. That node must return a value that does not change the answer. This value is called the **identity element** of the operation.

For sum it is 0, because x + 0 = x. For min it is **+∞** (in code `INT_MAX`), because min(x, +∞) = x. For max it is **−∞** (`INT_MIN`), because max(x, −∞) = x.

![A node fully outside the query returns 0 in a sum tree, plus infinity in a min tree and minus infinity in a max tree](images/segment-tree-range-min-max-query/04-identity-1fd4f051.png)

*Each operation has its own value for a node outside the query.*

> 💡 **A parent stores the min (or max) of its two children. A node outside the query returns +∞ for min and −∞ for max, never 0.**

Why not 0? Because 0 is a normal number. In our array every value is above 0. So a 0 coming from an outside node would win every min comparison and become the wrong answer.

## 3. Building the Min Tree

We store the tree in a plain array called `tree`. Each slot is a **node**. Every node owns a range `[l, r]` of the input array.

### Node Numbers

The root is node 0 and it owns the whole array `[0, 5]`. A node with number `node` has its left child at `2 × node + 1` and its right child at `2 × node + 2`. A node whose range holds one cell is a **leaf**.

The range is split at `mid = (l + r) / 2`. The left child owns `[l, mid]` and the right child owns `[mid + 1, r]`. For the root mid = 2. So its children own `[0, 2]` and `[3, 5]`.

![Tree of node numbers. Node 0 owns 0 to 5. Nodes 1 and 2 own 0 to 2 and 3 to 5. Nodes 3 to 6 sit below them. The leaves are nodes 7, 8, 4, 11, 12 and 6.](images/segment-tree-range-min-max-query/05-node-numbers-1435ba6c.png)

*The children of node i are 2i + 1 and 2i + 2. Leaves are grey.*

Some slot numbers are never used. Here nodes 9, 10, 13 and 14 do not exist because nodes 4 and 6 are leaves. That is why we give `tree` 4 × n slots. That size is always enough.

> **Note:** Many books number the root 1, with children 2i and 2i + 1. Both layouts work. This doc keeps the root at 0, so the children are 2i + 1 and 2i + 2.

### Filling the Values Bottom Up

`build` starts at the root and goes down. A leaf copies its array value. Every other node waits for both children and stores the smaller of their two values.

| Node | Range | Children values | Stored value |
|---|---|---|---|
| 7 | [0, 0] | leaf | 5 |
| 8 | [1, 1] | leaf | 2 |
| 3 | [0, 1] | 5 and 2 | 2 |
| 4 | [2, 2] | leaf | 8 |
| 1 | [0, 2] | 2 and 8 | 2 |
| 11 | [3, 3] | leaf | 1 |
| 12 | [4, 4] | leaf | 9 |
| 5 | [3, 4] | 1 and 9 | 1 |
| 6 | [5, 5] | leaf | 3 |
| 2 | [3, 5] | 1 and 3 | 1 |
| 0 | [0, 5] | 2 and 1 | **1** |

The root holds 1, the minimum of the whole array. This is the tree from the Introduction.

### The Max Tree

A max tree is built the same way. Only the combine step changes. Each parent keeps the larger of its two children.

![Max segment tree over 5, 2, 8, 1, 9, 3. The root holds max 9. The node for 0 to 2 holds 8 and the node for 3 to 5 holds 9. The node for 0 to 1 holds 5 and the node for 3 to 4 holds 9.](images/segment-tree-range-min-max-query/06-max-tree-921946cb.png)

*The same shape with max. The root holds 9, the largest value.*

## 4. The Range Query

A query asks for the minimum on `[ql, qr]`. It starts at the root. At every node it compares the node range `[l, r]` with the query range. Exactly one of three cases is true.

- **Fully outside**: `qr < l` or `r < ql`. The ranges do not touch. Return +∞ so this node cannot affect the answer.
- **Fully inside**: `ql ≤ l` and `r ≤ qr`. The whole node range is wanted. Return `tree[node]` at once without going deeper.
- **Partial overlap**: anything else. Ask both children and return the smaller of their two answers.

![Decision chart for one node. A node fully outside the query returns plus infinity. A node fully inside returns treenode. Otherwise it asks both children and returns the smaller answer.](images/segment-tree-range-min-max-query/07-three-cases-03f3c785.png)

*The three cases checked at every node of a min query.*

Take the query `[1, 4]` as an example. Node 6 owns `[5, 5]`. Since 4 < 5 it is fully outside and returns +∞. Node 5 owns `[3, 4]`. This lies fully inside `[1, 4]`, so node 5 returns its stored 1 straight away.

> 💡 **A max query is the exact mirror. Use max instead of min and return −∞ for a node fully outside.**

## 5. Step by Step Example

Let us run `query(0, 0, 5, 1, 4)` on the min tree. It starts at node 0 with range `[0, 5]` and asks for the minimum of `[1, 4]`. The expected answer is min(2, 8, 1, 9) = 1.

### The Root Splits

Node 0 owns `[0, 5]`. It is neither outside nor inside `[1, 4]`, so it is a partial overlap. It asks node 1 (`[0, 2]`) and node 2 (`[3, 5]`).

### The Left Half

Node 1 owns `[0, 2]`. This is a partial overlap, so it asks node 3 and node 4. Node 3 owns `[0, 1]`. It is also partial, so it asks node 7 and node 8.

Node 7 owns `[0, 0]`. Since 0 < 1 it is fully outside and returns +∞. Node 8 owns `[1, 1]`. It is fully inside and returns 2. Node 3 returns min(+∞, 2) = 2.

Node 4 owns `[2, 2]`. It is fully inside and returns 8. Node 1 returns min(2, 8) = **2**.

### The Right Half

Node 2 owns `[3, 5]`. This is a partial overlap, so it asks node 5 and node 6. Node 5 owns `[3, 4]` and is fully inside. It returns its stored 1 without visiting its children. Node 6 owns `[5, 5]`. It is fully outside and returns +∞.

Node 2 returns min(1, +∞) = **1**.

### Combine at the Root

Node 0 returns min(2, 1) = **1**. That is the correct answer.

![Query 1 to 4 on the min tree. The partial nodes for 0 to 5, 0 to 2, 0 to 1 and 3 to 5 are grey. The inside nodes for 1 to 1, 2 to 2 and 3 to 4 are blue. The outside nodes for 0 to 0 and 5 to 5 are red and return plus infinity. The leaves for 3 and 4 are not visited.](images/segment-tree-range-min-max-query/08-query-trace-fc129aec.png)

*Grey nodes split, blue nodes answer at once, red nodes return +∞.*

| Step | Node | Range | Case | Returns |
|---|---|---|---|---|
| 1 | 0 | [0, 5] | partial | min(2, 1) = 1 |
| 2 | 1 | [0, 2] | partial | min(2, 8) = 2 |
| 3 | 3 | [0, 1] | partial | min(+∞, 2) = 2 |
| 4 | 7 | [0, 0] | outside | +∞ |
| 5 | 8 | [1, 1] | inside | 2 |
| 6 | 4 | [2, 2] | inside | 8 |
| 7 | 2 | [3, 5] | partial | min(1, +∞) = 1 |
| 8 | 5 | [3, 4] | inside | 1 |
| 9 | 6 | [5, 5] | outside | +∞ |

Only 9 nodes were visited. Nodes 11 and 12 were skipped because node 5 already covered them. A partial node is listed when it is first visited. It returns only after both its children have answered.

### The Same Query on the Max Tree

On the max tree the same 9 nodes are visited. Outside nodes return −∞. Node 8 returns 2, node 4 returns 8 and node 5 returns 9. The root returns max(max(2, 8), 9) = **9**. That is exactly max(2, 8, 1, 9).

### What Goes Wrong With 0

Now run the same min query, but let outside nodes return 0 as a sum tree does. Node 7 returns 0, so node 3 returns min(0, 2) = 0. Node 6 returns 0, so node 2 returns min(1, 0) = 0.

![The same query with 0 as the outside value. Outside nodes return 0 and every partial node up to the root returns 0.](images/segment-tree-range-min-max-query/09-wrong-identity-3d591a35.png)

*With 0 as the outside value the query returns 0. That number is not even in the range.*

The root returns **0** instead of 1. No error is raised. The answer is simply wrong. That is why the identity must be +∞ for min.

## 6. Point Update

A **point update** sets one cell to a new value, for example `arr[3] = 7`. Only the nodes whose range contains index 3 can change. All of them lie on one path from the root to the leaf.

`update` walks down the tree. At each node it goes left if `idx ≤ mid` and right otherwise. It sets the leaf. Then on the way back up each node recomputes the min of its two children.

- Node 0 owns `[0, 5]` and mid = 2. Since 3 > 2 we go right to node 2.
- Node 2 owns `[3, 5]` and mid = 4. Since 3 ≤ 4 we go left to node 5.
- Node 5 owns `[3, 4]` and mid = 3. Since 3 ≤ 3 we go left to node 11, the leaf `[3, 3]`. Set it from 1 to 7.
- On the way back up node 5 = min(7, 9) = 7. Then node 2 = min(7, 3) = 3 and node 0 = min(2, 3) = 2.

![Index 3 is set to 7. Leaf 3 changes from 1 to 7. The node for 3 to 4 becomes min 7 and the node for 3 to 5 becomes min 3. The root becomes min 2. Other nodes stay unchanged in grey.](images/segment-tree-range-min-max-query/10-update-path-c4170790.png)

*Only the path from the changed leaf to the root is recomputed.*

Now the query `[1, 4]` returns min(2, 8, 7) = **2** because the old minimum 1 is gone.

> **Note:** Min cannot be undone the way sum can. You cannot "subtract" an old minimum. So we recompute each parent from its two children instead of adding a difference. This also costs only O(log n).

## 7. Range Minimum With Index

Some problems need the **position** of the minimum, not only its value. For the range `[1, 4]` the minimum is 1 and it sits at index 3.

Each node now stores a **pair** (value, index). A leaf stores `(arr[l], l)`. An outside node returns `(+∞, −1)`, where −1 means "no index". To combine two pairs, keep the pair with the smaller value.

![At the root the left half answers (2, 1) and the right half answers (1, 3). The root keeps (1, 3), which means min 1 at index 3.](images/segment-tree-range-min-max-query/11-index-combine-9790c83b.png)

*The pair with the smaller value wins and brings its index along.*

In the query `[1, 4]` the left half answers (2, 1) and the right half answers (1, 3). The root keeps **(1, 3)**.

`combine` returns the pair with the smaller value. It uses ≤, so when two values are equal the left pair wins. This gives the smallest index among equal minimums. The small main below combines the two answers that reach the root and prints (1, 3).

**cpp**

```cpp
#include <iostream>
#include <utility>
using namespace std;

pair<int, int> combine(pair<int, int> a, pair<int, int> b) {
    return a.first <= b.first ? a : b;
}

int main() {
    pair<int, int> leftHalf = {2, 1};
    pair<int, int> rightHalf = {1, 3};
    pair<int, int> best = combine(leftHalf, rightHalf);
    cout << "(" << best.first << ", " << best.second << ")" << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static int[] combine(int[] a, int[] b) {
        return a[0] <= b[0] ? a : b;
    }

    public static void main(String[] args) {
        int[] leftHalf = {2, 1};
        int[] rightHalf = {1, 3};
        int[] best = combine(leftHalf, rightHalf);
        System.out.println("(" + best[0] + ", " + best[1] + ")");
    }
}
```

**python**

```python
def combine(a, b):
    return a if a[0] <= b[0] else b


if __name__ == "__main__":
    left_half = (2, 1)
    right_half = (1, 3)
    best = combine(left_half, right_half)
    print(f"({best[0]}, {best[1]})")
```

**csharp**

```csharp
using System;

class Program
{
    static (int, int) Combine((int, int) a, (int, int) b)
    {
        return a.Item1 <= b.Item1 ? a : b;
    }

    static void Main()
    {
        var leftHalf = (2, 1);
        var rightHalf = (1, 3);
        var best = Combine(leftHalf, rightHalf);
        Console.WriteLine($"({best.Item1}, {best.Item2})");
    }
}
```

**go**

```go
package main

import "fmt"

type pair struct {
	value int
	index int
}

func combine(a, b pair) pair {
	if a.value <= b.value {
		return a
	}
	return b
}

func main() {
	leftHalf := pair{2, 1}
	rightHalf := pair{1, 3}
	best := combine(leftHalf, rightHalf)
	fmt.Printf("(%d, %d)\n", best.value, best.index)
}
```

Python uses a tuple and Java uses an `int[]` of length 2. C# uses a value tuple and Go uses a small `pair` struct. Build, query and update stay the same. Only the stored type and `combine` change.

## 8. Code Implementation

`setup` sizes `tree` to 4 × n slots and calls `build`. `query(0, 0, n − 1, ql, qr)` returns the minimum of `arr` from index `ql` to `qr`. `update(0, 0, n − 1, idx, val)` sets `arr[idx] = val`.

C# uses PascalCase names and Python uses snake_case names. Go uses its built in `min`, which is available from Go 1.21. The main function builds the tree for our array and runs the same query before and after the update.

**cpp**

```cpp
#include <algorithm>
#include <climits>
#include <iostream>
#include <vector>
using namespace std;

const int INF = INT_MAX;
vector<int> tree;
int n;

void build(const vector<int>& arr, int node, int l, int r) {
    if (l == r) {
        tree[node] = arr[l];
        return;
    }
    int mid = (l + r) / 2;
    build(arr, 2 * node + 1, l, mid);
    build(arr, 2 * node + 2, mid + 1, r);
    tree[node] = min(tree[2 * node + 1], tree[2 * node + 2]);
}

int query(int node, int l, int r, int ql, int qr) {
    if (qr < l || r < ql) {
        return INF;
    }
    if (ql <= l && r <= qr) {
        return tree[node];
    }
    int mid = (l + r) / 2;
    int leftMin = query(2 * node + 1, l, mid, ql, qr);
    int rightMin = query(2 * node + 2, mid + 1, r, ql, qr);
    return min(leftMin, rightMin);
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
    tree[node] = min(tree[2 * node + 1], tree[2 * node + 2]);
}

void setup(const vector<int>& arr) {
    n = arr.size();
    tree.assign(4 * n, INF);
    build(arr, 0, 0, n - 1);
}

int main() {
    vector<int> arr = {5, 2, 8, 1, 9, 3};
    setup(arr);
    cout << "Min of [1, 4] = " << query(0, 0, n - 1, 1, 4) << endl;
    update(0, 0, n - 1, 3, 7);
    cout << "After arr[3] = 7, min of [1, 4] = " << query(0, 0, n - 1, 1, 4) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static final int INF = Integer.MAX_VALUE;
    static int[] tree;
    static int n;

    static void build(int[] arr, int node, int l, int r) {
        if (l == r) {
            tree[node] = arr[l];
            return;
        }
        int mid = (l + r) / 2;
        build(arr, 2 * node + 1, l, mid);
        build(arr, 2 * node + 2, mid + 1, r);
        tree[node] = Math.min(tree[2 * node + 1], tree[2 * node + 2]);
    }

    static int query(int node, int l, int r, int ql, int qr) {
        if (qr < l || r < ql) {
            return INF;
        }
        if (ql <= l && r <= qr) {
            return tree[node];
        }
        int mid = (l + r) / 2;
        int leftMin = query(2 * node + 1, l, mid, ql, qr);
        int rightMin = query(2 * node + 2, mid + 1, r, ql, qr);
        return Math.min(leftMin, rightMin);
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
        tree[node] = Math.min(tree[2 * node + 1], tree[2 * node + 2]);
    }

    static void setup(int[] arr) {
        n = arr.length;
        tree = new int[4 * n];
        java.util.Arrays.fill(tree, INF);
        build(arr, 0, 0, n - 1);
    }

    public static void main(String[] args) {
        int[] arr = {5, 2, 8, 1, 9, 3};
        setup(arr);
        System.out.println("Min of [1, 4] = " + query(0, 0, n - 1, 1, 4));
        update(0, 0, n - 1, 3, 7);
        System.out.println("After arr[3] = 7, min of [1, 4] = " + query(0, 0, n - 1, 1, 4));
    }
}
```

**python**

```python
INF = float('inf')
tree = []
n = 0


def build(arr, node, l, r):
    if l == r:
        tree[node] = arr[l]
        return
    mid = (l + r) // 2
    build(arr, 2 * node + 1, l, mid)
    build(arr, 2 * node + 2, mid + 1, r)
    tree[node] = min(tree[2 * node + 1], tree[2 * node + 2])


def query(node, l, r, ql, qr):
    if qr < l or r < ql:
        return INF
    if ql <= l and r <= qr:
        return tree[node]
    mid = (l + r) // 2
    left_min = query(2 * node + 1, l, mid, ql, qr)
    right_min = query(2 * node + 2, mid + 1, r, ql, qr)
    return min(left_min, right_min)


def update(node, l, r, idx, val):
    if l == r:
        tree[node] = val
        return
    mid = (l + r) // 2
    if idx <= mid:
        update(2 * node + 1, l, mid, idx, val)
    else:
        update(2 * node + 2, mid + 1, r, idx, val)
    tree[node] = min(tree[2 * node + 1], tree[2 * node + 2])


def setup(arr):
    global tree, n
    n = len(arr)
    tree = [INF] * (4 * n)
    build(arr, 0, 0, n - 1)


if __name__ == "__main__":
    arr = [5, 2, 8, 1, 9, 3]
    setup(arr)
    print("Min of [1, 4] =", query(0, 0, n - 1, 1, 4))
    update(0, 0, n - 1, 3, 7)
    print("After arr[3] = 7, min of [1, 4] =", query(0, 0, n - 1, 1, 4))
```

**csharp**

```csharp
using System;

class Program
{
    const int INF = int.MaxValue;
    static int[] tree;
    static int n;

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
        tree[node] = Math.Min(tree[2 * node + 1], tree[2 * node + 2]);
    }

    static int Query(int node, int l, int r, int ql, int qr)
    {
        if (qr < l || r < ql)
        {
            return INF;
        }
        if (ql <= l && r <= qr)
        {
            return tree[node];
        }
        int mid = (l + r) / 2;
        int leftMin = Query(2 * node + 1, l, mid, ql, qr);
        int rightMin = Query(2 * node + 2, mid + 1, r, ql, qr);
        return Math.Min(leftMin, rightMin);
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
        tree[node] = Math.Min(tree[2 * node + 1], tree[2 * node + 2]);
    }

    static void Setup(int[] arr)
    {
        n = arr.Length;
        tree = new int[4 * n];
        Array.Fill(tree, INF);
        Build(arr, 0, 0, n - 1);
    }

    static void Main()
    {
        int[] arr = { 5, 2, 8, 1, 9, 3 };
        Setup(arr);
        Console.WriteLine("Min of [1, 4] = " + Query(0, 0, n - 1, 1, 4));
        Update(0, 0, n - 1, 3, 7);
        Console.WriteLine("After arr[3] = 7, min of [1, 4] = " + Query(0, 0, n - 1, 1, 4));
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

const INF = math.MaxInt64

var tree []int
var n int

func build(arr []int, node, l, r int) {
	if l == r {
		tree[node] = arr[l]
		return
	}
	mid := (l + r) / 2
	build(arr, 2*node+1, l, mid)
	build(arr, 2*node+2, mid+1, r)
	tree[node] = min(tree[2*node+1], tree[2*node+2])
}

func query(node, l, r, ql, qr int) int {
	if qr < l || r < ql {
		return INF
	}
	if ql <= l && r <= qr {
		return tree[node]
	}
	mid := (l + r) / 2
	leftMin := query(2*node+1, l, mid, ql, qr)
	rightMin := query(2*node+2, mid+1, r, ql, qr)
	return min(leftMin, rightMin)
}

func update(node, l, r, idx, val int) {
	if l == r {
		tree[node] = val
		return
	}
	mid := (l + r) / 2
	if idx <= mid {
		update(2*node+1, l, mid, idx, val)
	} else {
		update(2*node+2, mid+1, r, idx, val)
	}
	tree[node] = min(tree[2*node+1], tree[2*node+2])
}

func setup(arr []int) {
	n = len(arr)
	tree = make([]int, 4*n)
	for i := range tree {
		tree[i] = INF
	}
	build(arr, 0, 0, n-1)
}

func main() {
	arr := []int{5, 2, 8, 1, 9, 3}
	setup(arr)
	fmt.Println("Min of [1, 4] =", query(0, 0, n-1, 1, 4))
	update(0, 0, n-1, 3, 7)
	fmt.Println("After arr[3] = 7, min of [1, 4] =", query(0, 0, n-1, 1, 4))
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

```

- `INF` is the identity for min. It is the largest int, or `float('inf')` in Python. Every node fully outside the query returns it.
- `build` copies `arr[l]` into a leaf. Any other node builds both halves and stores `min(tree[2 × node + 1], tree[2 × node + 2])`.
- In `query` the outside check comes first and the inside check comes next. Only a partial overlap recurses. It returns the smaller of `leftMin` and `rightMin`.
- `update` follows one path down using `mid` and sets the leaf. Then it recomputes each parent on the way back up.
- For `arr = [5, 2, 8, 1, 9, 3]` the call `query(0, 0, 5, 1, 4)` returns 1. After `update(0, 0, 5, 3, 7)` the same query returns 2. The main function prints both results, just as in the dry runs.
- For a max tree, change `min` to `max` in build, query and update. Then set `INF` to the smallest value instead. That is `INT_MIN`, `Integer.MIN_VALUE`, `int.MinValue`, `math.MinInt` or `float('-inf')`.

## 9. Time and Space Complexity

The tree has about 2n nodes and a height of about log₂ n because every level halves the ranges.

| Operation | Time | Space | Why |
|---|---|---|---|
| Naive query | O(n) | O(1) | Checks every cell in the range |
| Build | O(n) | O(n) | Each of about 2n nodes is filled once |
| Query | O(log n) | O(log n) | At most 4 nodes per level, recursion depth log n |
| Point update | O(log n) | O(log n) | One root to leaf path |

Why at most 4 nodes per level in a query? On each level only the two nodes that hold the ends of the query range can be partial. Every other visited node is inside or outside and stops at once.

So q queries cost O(q log n) instead of O(q × n). The O(log n) space in query and update is the recursion stack.

## 10. Common Mistakes

These are the bugs beginners hit most often with min and max segment trees.

- **Returning 0 for an outside node.** The query then returns 0 even when 0 is not in the range. You saw this in the dry run. Fix: return +∞ (`INT_MAX`) for min.
- **Not flipping the identity for max.** Copying the min code and keeping `INT_MAX` makes every max query that touches an outside node return `INT_MAX`. Fix: a max tree returns −∞ (`INT_MIN`).
- **A 0 that only hides the bug.** A max tree with 0 as the identity looks right on positive arrays. It fails on `[−5, −2]`, where the max of `[0, 0]` comes back as 0. Fix: always use −∞ and test with negative values.
- **Adding a difference on update.** A sum tree can add `val − old` to each ancestor, but min cannot be undone that way. Fix: set the leaf and recompute every parent as the min of its two children.
- **Too small a tree array.** 2 × n slots are not enough for this layout. For n = 6 node 12 is already used. Fix: allocate 4 × n slots.
- **Wrong tie rule for the index.** A strict "less than" in `combine` returns the rightmost index of equal minimums. Fix: use ≤ to keep the leftmost index, or follow whatever the problem asks for.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for the **minimum or maximum on a range** `[l, r]` many times.
- The array **changes** between queries through point updates. A precomputed table would go stale.
- It asks for the **position** of the smallest or largest value in a range.
- A dynamic programming step needs "the best value among earlier states in a value range". A max tree answers that in O(log n).

![Decision chart. With many range min or max queries, use a min or max segment tree when values change. Use a sparse table or a segment tree when they do not. With few queries one scan is enough.](images/segment-tree-range-min-max-query/12-when-to-use-fa9117fc.png)

*First check for many range queries. Then check whether the values change.*

If the array never changes, a **sparse table** answers each min or max query in O(1) after O(n log n) preparation. If the range is a window of fixed size sliding forward, a monotonic deque does it in O(n) total. A segment tree still works in both cases.

### Classic Problems

- Static Range Minimum Queries, CSES 1647 (min tree or sparse table)
- Dynamic Range Minimum Queries, CSES 1649 (min tree with point updates)
- Sliding Window Maximum, LeetCode 239 (max tree works, monotonic deque is faster)
- Longest Increasing Subsequence II, LeetCode 2407 (max tree over values)

## 12. Key Takeaways

- At every node a min or max segment tree stores the min or max of the range that node owns.
- It works because min and max are associative. So a parent is the min or max of its two children.
- A node fully outside the query returns the identity. That is +∞ for min and −∞ for max, never 0.
- Every query node is outside, inside or partial. Only partial nodes go deeper.
- Build is O(n) while query and point update are O(log n). The tree uses 4 × n slots.
- Store (value, index) pairs and keep the smaller value with ≤ to also get the leftmost position of the minimum.
- Use it for repeated range min or max queries with updates. For a fixed array a sparse table is faster.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Longest Increasing Subsequence II](https://leetcode.com/problems/longest-increasing-subsequence-ii/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Segment%20Tree/longest-increasing-subsequence-ii.md) |
| 2 | [Falling Squares](https://leetcode.com/problems/falling-squares/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Segment%20Tree/falling-squares.md) |
