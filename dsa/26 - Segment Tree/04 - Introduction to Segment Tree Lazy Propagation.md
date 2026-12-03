# Introduction to Segment Tree Lazy Propagation

*Segment Tree › Lazy Propagation*

> Learn how lazy propagation defers range update work using pending lazy values and push down, restoring O(log n) range updates instead of O(range size)

Source: https://algorithmxlr8.io/dsa-topic/segment-tree-lazy-propagation

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/segment-tree-lazy-propagation-9ccece4ed09a31410104.mp4)

[![Video lesson](images/segment-tree-lazy-propagation/video-poster.webp)](https://media.algorithmxlr8.io/dsa/segment-tree-lazy-propagation-9ccece4ed09a31410104.mp4)

## Introduction

**Lazy propagation** is a trick for segment trees that adds a value to a whole range of an array in O(log n) time. It works by postponing work: a node records the change and passes it to its children only when someone needs to look below it.

Think of a teacher who must give 5 bonus marks to every student in two sections. Instead of editing 60 report cards at once, she writes "+5 for everyone" on the front of each section folder and fixes the section totals. A single card is corrected only when someone opens that folder to read it.

Many contest and interview problems mix two operations on one array: change a whole range, and ask about a range. A plain segment tree answers range questions fast, but a range update can cost O(n log n). Lazy propagation makes **both operations O(log n)**.

By the end you will be able to trace a lazy segment tree by hand and write it in any of five languages.

![Segment tree over 8 elements after adding 5 to indices 2 to 5. Nodes 2, 3 and 4, 5 hold sums 17 and 21 with lazy 5. The root sum is 56.](images/segment-tree-lazy-propagation/01-overview-f279065f.png)

*Only two nodes take the update and store lazy 5. The leaves below them wait.*

## 1. The Problem It Solves

Here is the example we will use through the whole doc. Take `arr = [1, 2, 3, 4, 5, 6, 7, 8]`, so n = 8 and the indices are 0 to 7. We must support two operations, mixed in any order.

- **Range update**: add `delta` to every element from index `ql` to index `qr`. Example: add 5 to indices 2 to 5.
- **Range query**: return the sum of the elements from index `ql` to index `qr`. Example: the sum of indices 3 to 4.

After the update the array is [1, 2, 8, 9, 10, 11, 7, 8], so the query answer is 9 + 10 = **19**.

### The Naive Ways

With a plain array, the update loops over the range and so does the query. Each costs O(k), where k is the length of the range. That is O(n) when the range is the whole array.

A **segment tree** is a binary tree where every node stores the sum of one part of the array. It answers a range query in O(log n). But a plain segment tree changes only one element at a time. So adding 5 to indices 2 to 5 becomes 4 separate **point updates**. Each one is a walk from the root down to one **leaf**, which is a bottom node that holds a single element.

![Plain segment tree update walking from the root down to each of the leaves 2, 3, 4 and 5 and changing them to 8, 9, 10 and 11](images/segment-tree-lazy-propagation/02-naive-6d5aeece.png)

*Without lazy propagation every leaf in the range is visited and changed.*

### Why the Naive Way Is Slow

A range of k elements needs k point updates of O(log n) each. That is **O(k log n)** in total. For a range that covers the whole array it becomes O(n log n), which is even worse than the plain array.

Take n = 100,000 and 100,000 full range updates. That is about 100,000 × 100,000 × 17 steps, or roughly 170 billion. Far too slow.

## 2. The Core Idea

Look at the node that covers indices [2, 3]. The update adds 5 to both of its elements, so its sum grows by 5 × 2 = 10, from 7 to 17. We can compute that without touching its two leaves.

So when an update fully covers a node, we change the node's sum with one formula: `sum += delta × (number of elements)`. Then we note the delta in a second array called `lazy` and stop. We do not go into the children.

![The update add 5 to 2, 5 reaches node 2, 3. Its sum becomes 7 + 5 × 2 = 17 and it stores lazy 5. Its leaves still hold the old values 3 and 4.](images/segment-tree-lazy-propagation/03-core-idea-0947cf79.png)

*The node is correct right away. Its children are stale until someone needs them.*

A **lazy value** is a pending change: an amount that every element under the node has received, but the node's children have not been told about yet. A child whose sum misses that amount is called **stale**.

> 💡 **Update a fully covered node in O(1) and store the change in lazy. Pass the change to the children only when you must go below that node.**

Why is this always correct? Every query or update that wants a child must first pass through its parent. At that moment the parent hands its pending value down. This step is called **push down**. So no one ever reads a stale child.

Nodes that are never visited again never pay for the update at all. That is where the speed comes from.

## 3. Segment Tree Recap

Lazy propagation sits on top of a normal segment tree. So here is the tree we will use. Every node covers a range [l, r] of the array and stores the sum of that range.

The nodes live in an array called `tree`. The root is node 0 and covers [0, n − 1]. Node `i` has its left child at `2i + 1` and its right child at `2i + 2`. Let `mid = (l + r) / 2`, rounded down. Then the left child covers [l, mid] and the right child covers [mid + 1, r].

![Segment tree built from 1 to 8. Node 0 covers 0, 7 with sum 36. Node 1 covers 0, 3 with sum 10 and node 2 covers 4, 7 with sum 26. Nodes 3 to 6 hold sums 3, 7, 11 and 15.](images/segment-tree-lazy-propagation/04-built-tree-c3c4e9cc.png)

*The top three levels of the tree built from [1, 2, 3, 4, 5, 6, 7, 8].*

Below these four nodes are the 8 leaves, one per element, at nodes 7 to 14. For example, node 4 covers [2, 3]. Its children are node 9 (index 2, value 3) and node 10 (index 3, value 4).

The array `tree` gets 4n slots. That is always enough room for every node, even when n is not a power of 2.

### The Three Cases

Every update and query starts at the root with a target range [`ql`, `qr`]. At each node exactly one of three cases holds.

![Decision chart. If the node range is outside ql, qr, skip it. If it is fully inside, use the node and stop. Otherwise push down and visit both children.](images/segment-tree-lazy-propagation/05-three-cases-5c1c2447.png)

*Outside: skip. Fully inside: use the node. Partial overlap: push down and visit both children.*

- **Outside**: the node's range and [ql, qr] share no index. That means `qr < l` or `r < ql`. Do nothing. A query returns 0.
- **Fully inside**: `ql ≤ l` and `r ≤ qr`. A query returns the node's sum. An update changes the sum and the lazy value and then stops.
- **Partial overlap**: every other case. Push down the node's lazy value and then visit both children.

## 4. Push Down

Next to `tree` we keep a second array `lazy` of the same size, all zeros at the start. `lazy[i]` is the amount still owed to every element below node i.

**Push down** pays that debt one level down. It runs only on a node with partial overlap, just before we visit its children. It does four things.

- If `lazy[node]` is 0 there is nothing to pass on, so return at once.
- Add `lazy[node] × (left child size)` to the left child's sum. Add `lazy[node] × (right child size)` to the right child's sum.
- Add `lazy[node]` to the lazy value of both children so they can pass it on later.
- Set `lazy[node]` to 0 because the debt has now moved down.

Take node [2, 3] with sum 17 and lazy 5. Each child covers one element. The left child becomes 3 + 5 × 1 = 8 and the right child becomes 4 + 5 × 1 = 9. Both get lazy 5 and the parent's lazy becomes 0.

![Push down at node 2, 3. Lazy 5 goes to the leaves, which become 3 + 5 = 8 and 4 + 5 = 9 with lazy 5. The parent lazy becomes 0.](images/segment-tree-lazy-propagation/06-push-down-e8b6d9ae.png)

*Push down moves the pending 5 one level down and clears the parent.*

The parent's own sum does not change. It was already correct because it counted the 5 when the update reached it.

### Add to the Child Lazy Value

A child may still hold a lazy value of its own. Say node [2, 3] holds lazy 5. Then an update adds 3 to [0, 3] and node [0, 3] stores lazy 3. When it is pushed down, node [2, 3] gets lazy 5 + 3 = 8. That is right, because elements 2 and 3 are owed 8 in total. So always add to the child's lazy value and never overwrite it.

> **Note:** A leaf may end up holding a lazy value. That is harmless. A leaf covers one index, so it is always outside or fully inside and is never pushed down.

## 5. Update and Query

Both operations use the three cases. They differ only in what they do at a fully covered node and on the way back up.

### Range Update

- Outside: return.
- Fully inside: `tree[node] += delta × (r − l + 1)` and `lazy[node] += delta`. Then return.
- Partial: push down and update both children. Then set `tree[node] = tree[left] + tree[right]`.

That last line is the **pull up**. The children's sums changed, so the parent must be recomputed from them.

### Range Query

- Outside: return 0.
- Fully inside: return `tree[node]`.
- Partial: push down. Then return the left answer plus the right answer.

A query needs no pull up. Push down never changes the parent's sum, so the parent stays correct.

> 💡 **Push down before you go into the children. Pull up after an update comes back.** These two steps are the whole difference from a plain segment tree.

## 6. Step by Step Example

We now run the two operations from section 1 on the tree built from `arr = [1, 2, 3, 4, 5, 6, 7, 8]`. First we add 5 to [2, 5]. Then we ask for the sum of [3, 4]. Every lazy value starts at 0.

### Update the Left Half

The root [0, 7] is a partial overlap with [2, 5]. Its lazy is 0, so push down does nothing. Then we visit both children.

Node [0, 3] is also partial. Its left child [0, 1] is outside [2, 5], so we skip it. Its right child [2, 3] is fully inside. Its sum becomes 7 + 5 × 2 = 17 and its lazy becomes 5. We stop there and do not touch its leaves.

![Update in the left half. The root and 0, 3 are partial. Node 0, 1 is outside with sum 3. Node 2, 3 is fully inside with sum 17 and lazy 5.](images/segment-tree-lazy-propagation/07-update-left-ea88dcf2.png)

*In the left half only node [2, 3] takes the update.*

On the way back, node [0, 3] pulls up: 3 + 17 = 20.

### Update the Right Half

Node [4, 7] is partial. Its left child [4, 5] is fully inside, so its sum becomes 11 + 5 × 2 = 21 and its lazy becomes 5. Its right child [6, 7] is outside. Node [4, 7] pulls up: 21 + 15 = 36.

Finally the root pulls up: 20 + 36 = 56. Check: the old total was 36 and 4 elements each got 5, so 36 + 20 = 56.

![After the update the root is 20 + 36 = 56. Node 0, 3 is 3 + 17 = 20 and node 4, 7 is 21 + 15 = 36. Nodes 2, 3 and 4, 5 hold lazy 5. Nodes 0, 1 and 6, 7 were outside.](images/segment-tree-lazy-propagation/08-update-done-616527a6.png)

*Pull up recomputes the three ancestors. The two updated nodes keep lazy 5.*

The update visited 7 nodes and never went below [2, 3] or [4, 5]. The plain way needed 4 root to leaf walks of 4 nodes each. That is 16 node visits.

### Query the Left Half

Now find the sum of [3, 4]. The root and [0, 3] are partial with lazy 0, so their push down does nothing. Node [0, 1] is outside and gives 0.

Node [2, 3] is partial because [3, 4] covers index 3 but not index 2. We must look at its leaves and they are stale. So we push down first, exactly as in section 4. The leaves become 8 and 9 and the lazy of [2, 3] becomes 0. Index 2 is outside and gives 0. Index 3 is fully inside and gives **9**.

### Query the Right Half

Node [4, 7] is partial with lazy 0. Node [4, 5] is partial too because [3, 4] covers index 4 but not index 5. Push down makes its leaves 5 + 5 = 10 and 6 + 5 = 11 and sets its lazy to 0. Index 4 gives **10** and index 5 is outside. Node [6, 7] is outside.

![Query of 3, 4. Nodes 2, 3 and 4, 5 are pushed down and their leaves become 8, 9, 10 and 11. Leaves 3 and 4 give 9 + 10 = 19.](images/segment-tree-lazy-propagation/09-query-e6e6c428.png)

*The query pushes down only at the two nodes it must pass and adds 9 + 10 = 19.*

| Step | Node | Case | What happens | Result |
|---|---|---|---|---|
| 1 | [2, 3] | Fully inside | sum 7 + 5 × 2 and lazy 5 | 17 |
| 1 | [0, 3] | Partial | pull up 3 + 17 | 20 |
| 2 | [4, 5] | Fully inside | sum 11 + 5 × 2 and lazy 5 | 21 |
| 2 | [4, 7] | Partial | pull up 21 + 15 | 36 |
| 2 | [0, 7] | Partial | pull up 20 + 36 | 56 |
| 3 | [2, 3] | Partial | push down makes leaves 8 and 9 | index 3 gives 9 |
| 4 | [4, 5] | Partial | push down makes leaves 10 and 11 | index 4 gives 10 |
| 4 | [0, 7] | Partial | left half + right half | 9 + 10 = **19** |

The answer is **19**. That matches 9 + 10 in the updated array [1, 2, 8, 9, 10, 11, 7, 8]. Push down ran only on the two nodes the query had to pass through.

## 7. Code Implementation

`initTree` creates both arrays with 4n zeros and calls `build`, which fills `tree` from the array. `rangeUpdate` adds `delta` to every index in [`ql`, `qr`] and `rangeQuery` returns the sum of that range. Both start at the root: `rangeUpdate(0, 0, n − 1, ql, qr, delta)` and `rangeQuery(0, 0, n − 1, ql, qr)`.

C# uses PascalCase names and Python uses snake_case names. Sums and lazy values are 64 bit (`long long`, `long`, `int64`) because many range additions quickly pass 2 billion. The setup function is called `initTree` because `init` is a reserved function name in Go.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<long long> tree, lazy;
int n;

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

void initTree(const vector<int>& arr) {
    n = arr.size();
    tree.assign(4 * n, 0);
    lazy.assign(4 * n, 0);
    build(arr, 0, 0, n - 1);
}

void pushDown(int node, int l, int r) {
    if (lazy[node] == 0) return;
    int mid = (l + r) / 2;
    int leftSize = mid - l + 1, rightSize = r - mid;
    tree[2 * node + 1] += lazy[node] * leftSize;
    tree[2 * node + 2] += lazy[node] * rightSize;
    lazy[2 * node + 1] += lazy[node];
    lazy[2 * node + 2] += lazy[node];
    lazy[node] = 0;
}

void rangeUpdate(int node, int l, int r, int ql, int qr, long long delta) {
    if (qr < l || r < ql) return;
    if (ql <= l && r <= qr) {
        tree[node] += delta * (r - l + 1);
        lazy[node] += delta;
        return;
    }
    pushDown(node, l, r);
    int mid = (l + r) / 2;
    rangeUpdate(2 * node + 1, l, mid, ql, qr, delta);
    rangeUpdate(2 * node + 2, mid + 1, r, ql, qr, delta);
    tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
}

long long rangeQuery(int node, int l, int r, int ql, int qr) {
    if (qr < l || r < ql) return 0;
    if (ql <= l && r <= qr) return tree[node];
    pushDown(node, l, r);
    int mid = (l + r) / 2;
    return rangeQuery(2 * node + 1, l, mid, ql, qr) + rangeQuery(2 * node + 2, mid + 1, r, ql, qr);
}

int main() {
    vector<int> arr = {1, 2, 3, 4, 5, 6, 7, 8};
    initTree(arr);
    rangeUpdate(0, 0, n - 1, 2, 5, 5);
    cout << "Root sum after the update: " << tree[0] << endl;
    cout << "Sum of [3, 4]: " << rangeQuery(0, 0, n - 1, 3, 4) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static long[] tree, lazy;
    static int n;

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

    static void initTree(int[] arr) {
        n = arr.length;
        tree = new long[4 * n];
        lazy = new long[4 * n];
        build(arr, 0, 0, n - 1);
    }

    static void pushDown(int node, int l, int r) {
        if (lazy[node] == 0) return;
        int mid = (l + r) / 2;
        int leftSize = mid - l + 1, rightSize = r - mid;
        tree[2 * node + 1] += lazy[node] * leftSize;
        tree[2 * node + 2] += lazy[node] * rightSize;
        lazy[2 * node + 1] += lazy[node];
        lazy[2 * node + 2] += lazy[node];
        lazy[node] = 0;
    }

    static void rangeUpdate(int node, int l, int r, int ql, int qr, long delta) {
        if (qr < l || r < ql) return;
        if (ql <= l && r <= qr) {
            tree[node] += delta * (r - l + 1);
            lazy[node] += delta;
            return;
        }
        pushDown(node, l, r);
        int mid = (l + r) / 2;
        rangeUpdate(2 * node + 1, l, mid, ql, qr, delta);
        rangeUpdate(2 * node + 2, mid + 1, r, ql, qr, delta);
        tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
    }

    static long rangeQuery(int node, int l, int r, int ql, int qr) {
        if (qr < l || r < ql) return 0;
        if (ql <= l && r <= qr) return tree[node];
        pushDown(node, l, r);
        int mid = (l + r) / 2;
        return rangeQuery(2 * node + 1, l, mid, ql, qr) + rangeQuery(2 * node + 2, mid + 1, r, ql, qr);
    }

    public static void main(String[] args) {
        int[] arr = {1, 2, 3, 4, 5, 6, 7, 8};
        initTree(arr);
        rangeUpdate(0, 0, n - 1, 2, 5, 5);
        System.out.println("Root sum after the update: " + tree[0]);
        System.out.println("Sum of [3, 4]: " + rangeQuery(0, 0, n - 1, 3, 4));
    }
}
```

**python**

```python
tree = []
lazy = []
n = 0


def build(arr, node, l, r):
    if l == r:
        tree[node] = arr[l]
        return
    mid = (l + r) // 2
    build(arr, 2 * node + 1, l, mid)
    build(arr, 2 * node + 2, mid + 1, r)
    tree[node] = tree[2 * node + 1] + tree[2 * node + 2]


def init_tree(arr):
    global n, tree, lazy
    n = len(arr)
    tree = [0] * (4 * n)
    lazy = [0] * (4 * n)
    build(arr, 0, 0, n - 1)


def push_down(node, l, r):
    if lazy[node] == 0:
        return
    mid = (l + r) // 2
    left_size, right_size = mid - l + 1, r - mid
    tree[2 * node + 1] += lazy[node] * left_size
    tree[2 * node + 2] += lazy[node] * right_size
    lazy[2 * node + 1] += lazy[node]
    lazy[2 * node + 2] += lazy[node]
    lazy[node] = 0


def range_update(node, l, r, ql, qr, delta):
    if qr < l or r < ql:
        return
    if ql <= l and r <= qr:
        tree[node] += delta * (r - l + 1)
        lazy[node] += delta
        return
    push_down(node, l, r)
    mid = (l + r) // 2
    range_update(2 * node + 1, l, mid, ql, qr, delta)
    range_update(2 * node + 2, mid + 1, r, ql, qr, delta)
    tree[node] = tree[2 * node + 1] + tree[2 * node + 2]


def range_query(node, l, r, ql, qr):
    if qr < l or r < ql:
        return 0
    if ql <= l and r <= qr:
        return tree[node]
    push_down(node, l, r)
    mid = (l + r) // 2
    return range_query(2 * node + 1, l, mid, ql, qr) + range_query(2 * node + 2, mid + 1, r, ql, qr)


if __name__ == "__main__":
    arr = [1, 2, 3, 4, 5, 6, 7, 8]
    init_tree(arr)
    range_update(0, 0, n - 1, 2, 5, 5)
    print("Root sum after the update:", tree[0])
    print("Sum of [3, 4]:", range_query(0, 0, n - 1, 3, 4))
```

**csharp**

```csharp
using System;

public class Program
{
    static long[] tree, lazy;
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
        tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
    }

    static void InitTree(int[] arr)
    {
        n = arr.Length;
        tree = new long[4 * n];
        lazy = new long[4 * n];
        Build(arr, 0, 0, n - 1);
    }

    static void PushDown(int node, int l, int r)
    {
        if (lazy[node] == 0) return;
        int mid = (l + r) / 2;
        int leftSize = mid - l + 1, rightSize = r - mid;
        tree[2 * node + 1] += lazy[node] * leftSize;
        tree[2 * node + 2] += lazy[node] * rightSize;
        lazy[2 * node + 1] += lazy[node];
        lazy[2 * node + 2] += lazy[node];
        lazy[node] = 0;
    }

    static void RangeUpdate(int node, int l, int r, int ql, int qr, long delta)
    {
        if (qr < l || r < ql) return;
        if (ql <= l && r <= qr)
        {
            tree[node] += delta * (r - l + 1);
            lazy[node] += delta;
            return;
        }
        PushDown(node, l, r);
        int mid = (l + r) / 2;
        RangeUpdate(2 * node + 1, l, mid, ql, qr, delta);
        RangeUpdate(2 * node + 2, mid + 1, r, ql, qr, delta);
        tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
    }

    static long RangeQuery(int node, int l, int r, int ql, int qr)
    {
        if (qr < l || r < ql) return 0;
        if (ql <= l && r <= qr) return tree[node];
        PushDown(node, l, r);
        int mid = (l + r) / 2;
        return RangeQuery(2 * node + 1, l, mid, ql, qr) + RangeQuery(2 * node + 2, mid + 1, r, ql, qr);
    }

    static void Main()
    {
        int[] arr = { 1, 2, 3, 4, 5, 6, 7, 8 };
        InitTree(arr);
        RangeUpdate(0, 0, n - 1, 2, 5, 5);
        Console.WriteLine("Root sum after the update: " + tree[0]);
        Console.WriteLine("Sum of [3, 4]: " + RangeQuery(0, 0, n - 1, 3, 4));
    }
}
```

**go**

```go
package main

import "fmt"

var tree, lazy []int64
var n int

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

func initTree(arr []int) {
	n = len(arr)
	tree = make([]int64, 4*n)
	lazy = make([]int64, 4*n)
	build(arr, 0, 0, n-1)
}

func pushDown(node, l, r int) {
	if lazy[node] == 0 {
		return
	}
	mid := (l + r) / 2
	leftSize, rightSize := mid-l+1, r-mid
	tree[2*node+1] += lazy[node] * int64(leftSize)
	tree[2*node+2] += lazy[node] * int64(rightSize)
	lazy[2*node+1] += lazy[node]
	lazy[2*node+2] += lazy[node]
	lazy[node] = 0
}

func rangeUpdate(node, l, r, ql, qr int, delta int64) {
	if qr < l || r < ql {
		return
	}
	if ql <= l && r <= qr {
		tree[node] += delta * int64(r-l+1)
		lazy[node] += delta
		return
	}
	pushDown(node, l, r)
	mid := (l + r) / 2
	rangeUpdate(2*node+1, l, mid, ql, qr, delta)
	rangeUpdate(2*node+2, mid+1, r, ql, qr, delta)
	tree[node] = tree[2*node+1] + tree[2*node+2]
}

func rangeQuery(node, l, r, ql, qr int) int64 {
	if qr < l || r < ql {
		return 0
	}
	if ql <= l && r <= qr {
		return tree[node]
	}
	pushDown(node, l, r)
	mid := (l + r) / 2
	return rangeQuery(2*node+1, l, mid, ql, qr) + rangeQuery(2*node+2, mid+1, r, ql, qr)
}

func main() {
	arr := []int{1, 2, 3, 4, 5, 6, 7, 8}
	initTree(arr)
	rangeUpdate(0, 0, n-1, 2, 5, 5)
	fmt.Println("Root sum after the update:", tree[0])
	fmt.Println("Sum of [3, 4]:", rangeQuery(0, 0, n-1, 3, 4))
}
```

- `build` fills each leaf with its array value and each parent with the sum of its two children, like a normal segment tree.
- In `pushDown`, `leftSize = mid − l + 1` and `rightSize = r − mid` are the number of elements under each child. Each child's sum grows by `lazy[node]` times its size.
- The children's lazy values use `+=` and not `=`. This keeps an older pending value. Then `lazy[node] = 0` clears the parent.
- In `rangeUpdate`, the fully inside case does `tree[node] += delta × (r − l + 1)` and `lazy[node] += delta`. Then it returns without going down.
- `pushDown` is called only in the partial case, just before the two recursive calls. A partial node is never a leaf, so its two child indexes always exist.
- The last line of `rangeUpdate` is the pull up. `rangeQuery` has no pull up because it never changes a sum above the node it pushes.
- `main` runs the dry run on [1, 2, 3, 4, 5, 6, 7, 8]. `rangeUpdate(0, 0, 7, 2, 5, 5)` makes the root 56 and `rangeQuery(0, 0, 7, 3, 4)` returns 19. The program prints both numbers, the same as the dry run.

## 8. Time and Space Complexity

An update or a query visits only a few nodes on each level of the tree, and the tree has about log n levels.

| Operation or Approach | Time | Space | Why |
|---|---|---|---|
| Plain array, range add or range sum | O(k) | O(1) | Loops over all k elements of the range |
| Plain segment tree, range add as k point updates | O(k log n) | O(n) | One root to leaf walk per element |
| Lazy segment tree, build | O(n) | O(n) | Each of the 2n − 1 nodes is filled once |
| Lazy segment tree, range update | O(log n) | O(log n) stack | At most 4 nodes visited per level |
| Lazy segment tree, range query | O(log n) | O(log n) stack | Same as update since push down is O(1) |

Why at most 4 nodes per level? On any level, only the nodes that hold the two ends `ql` and `qr` can be partial. Every other node is fully inside or outside and stops at once. Only partial nodes go further, and 2 partial nodes make at most 4 child visits on the next level.

Push down and pull up each cost O(1), so they do not change the bound. O(log n) is a worst case bound for every single operation, not an average over many operations.

Space is O(n): `tree` and `lazy` each have 4n slots. The recursion adds O(log n) for the call stack.

## 9. Common Mistakes

These are the bugs beginners hit most often with lazy propagation.

- **Forgetting to push down before visiting the children.** The children are stale, so a query reads old values. In the dry run, skipping it at [2, 3] returns 4 for index 3 instead of 9. Fix: call push down in the partial case of both update and query.
- **Overwriting a child's lazy value.** Writing `lazy[child] = lazy[node]` loses an older pending change. With lazy 5 on [2, 3] and a later +3 on [0, 3], index 2 ends up 3 + 3 = 6 instead of 3 + 5 + 3 = 11. Fix: always use `+=`.
- **Not clearing the parent's lazy value.** The same change is pushed again on the next visit and counted twice. Fix: set `lazy[node] = 0` at the end of push down.
- **Forgetting the size factor.** For sums, a fully covered node grows by `delta × (r − l + 1)` and not by `delta`. Node [2, 3] must go from 7 to 17, not to 12. Fix: multiply by the number of elements. In a min or max tree add only `delta` because every element grows by the same amount.
- **Forgetting the pull up after an update.** The ancestors keep their old sums, so the root stays 36 instead of 56. Fix: after both recursive calls, set `tree[node] = tree[left] + tree[right]`.
- **Overflow and a too small tree.** Sums of many additions pass 2 billion. Also 2n slots are not always enough for the nodes. Fix: use 64 bit sums and lazy values, and give both arrays 4n slots.

## 10. When To Use It

Look for these signals in the problem statement.

- An operation changes a **whole range** at once. For example, add x to every element from l to r or set every element in a range to x. Flipping every bit in a range counts too.
- **Range queries** (sum, minimum, maximum, count) are **mixed** with those range updates, and each answer is needed right away.
- n and the number of operations are large, often 100,000 or more. Then O(n) per operation is too slow.
- If all updates come before all queries, a **difference array** with prefix sums is simpler. If each update changes one element, a plain segment tree or a **Fenwick tree** (binary indexed tree) is enough.

![Decision chart. If updates do not change a whole range, use a plain segment tree or a Fenwick tree. If they do but no queries come in between, use a difference array. Otherwise use a lazy segment tree.](images/segment-tree-lazy-propagation/10-when-to-use-b885bb87.png)

*Range updates mixed with range queries call for a lazy segment tree.*

### Classic Problems

- Horrible Queries, SPOJ HORRIBLE (range add and range sum, exactly this doc)
- Range Updates and Sums, CSES 1735 (range add and range assign with range sum)
- Circular RMQ, Codeforces 52C (range add with range minimum)
- Falling Squares, LeetCode 699 (range assign with range maximum)
- Handling Sum Queries After Update, LeetCode 2569 (range flip with a count of ones)

## 11. Key Takeaways

- Lazy propagation lets a segment tree add a value to a whole range in O(log n) instead of O(k log n).
- When an update fully covers a node, grow its sum by delta × size. Then add delta to its lazy value and stop.
- A lazy value is a change the node's children have not received yet. Push down hands it to both children just before you visit them.
- In push down, add to the children's lazy values and never overwrite them. Then clear the parent's lazy to 0.
- After an update comes back from the children, pull up. The parent's sum becomes the sum of its two children.
- Use it when range updates and range queries are mixed. With only point updates, or all updates before all queries, simpler tools are enough.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Range Module](https://leetcode.com/problems/range-module/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/range-module.md) |
| 2 | [My Calendar III](https://leetcode.com/problems/my-calendar-iii/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Intervals/my-calendar-iii.md) |
| 3 | [Count Integers in Intervals](https://leetcode.com/problems/count-integers-in-intervals/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Segment%20Tree/count-integers-in-intervals.md) |
