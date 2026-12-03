# Introduction to Fenwick Tree Range Update Variations

*Fenwick Tree (Binary Indexed Tree) › Range Update Variations*

> Learn the four point versus range update versus query combinations a Fenwick tree can support, including the difference array trick and the dual tree technique

Source: https://algorithmxlr8.io/dsa-topic/fenwick-tree-range-update-variations

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/fenwick-tree-range-update-variations-a67a0cb8c754e7c2e718.mp4)

[![Video lesson](images/fenwick-tree-range-update-variations/video-poster.webp)](https://media.algorithmxlr8.io/dsa/fenwick-tree-range-update-variations-a67a0cb8c754e7c2e718.mp4)

## Introduction

A **Fenwick tree** is also called a **Binary Indexed Tree**. It is an array that keeps running sums, so it can change one value and return a prefix sum in O(log n). This doc teaches two ways to make it handle **range updates**, which means adding the same number to every value from index l to index r.

Think of a hotel that gives a 5 rupee discount to rooms 2 to 4. The manager does not walk to every room. He writes two lines in a ledger: "discount starts at room 2" and "discount ends after room 4". Anyone who reads the ledger from the top knows which rooms got the discount.

Range updates come up often in interviews and contests. A company adds a bonus to a block of employees. An airline books seats on a range of flights. A painter colours one part of a fence. With the tricks in this doc, every update and every query costs O(log n) instead of O(n).

By the end you will know which of the four update and query cases a problem needs, and you will be able to code both range update versions yourself.

![Array 2, 4, 1, 3, 5, 2 at indices 1 to 6. After adding 5, indices 2 to 4 change from 4, 1, 3 to 9, 6, 8.](images/fenwick-tree-range-update-variations/01-overview-46f6d327.png)

*Adding 5 to indices 2 to 4 changes three values with one update.*

## 1. The Problem It Solves

We use one example through the whole doc. The array is `arr = [2, 4, 1, 3, 5, 2]` with n = 6. Like every Fenwick tree it is numbered from 1, so `arr[1] = 2` and `arr[6] = 2`.

We must handle a long stream of operations that can come in any order. There are three kinds:

- **Range update**: add a number `delta` to every value from index l to index r. For example, add 5 to indices 2 to 4.
- **Point query**: read one current value, such as `arr[3]`.
- **Range query**: read the sum of the values from l to r, such as the sum of indices 2 to 5.

### The Naive Way

The simplest idea keeps a plain array and loops over the range. Adding 5 to indices 2 to 4 writes 3 cells, and the array becomes [2, 9, 6, 8, 5, 2].

![Adding 5 to indices 2 to 4 visits cells 2, 3 and 4 one by one. That is r minus l plus 1 writes, so O(n) per update.](images/fenwick-tree-range-update-variations/02-naive-a1a7e9bc.png)

*The naive way writes every cell of the range.*

The **standard Fenwick tree** from the point update and prefix sum topics fixes the range query but not the update. It changes one value at a time. So a range update becomes r − l + 1 separate updates.

| Approach | Range update | Point query | Range query |
|---|---|---|---|
| Plain array | O(n) | O(1) | O(n) |
| Standard Fenwick tree | O(n log n) | O(log n) | O(log n) |

### Why the Naive Way Is Slow

A range can cover the whole array, so one update can cost n writes. With n = 100,000 values and 100,000 updates that is up to 10 billion writes.

We want every update and every query to cost **O(log n)**.

## 2. The Core Idea

Do not store the values themselves. Store how much each value differs from the one before it. This is the **difference array** `d`: `d[i] = arr[i] − arr[i − 1]`, with `arr[0] = 0`.

For our array d = [2, 2, −3, 2, 2, −3]. For example `d[3] = arr[3] − arr[2] = 1 − 4 = −3`.

Add the differences from the start and you get back any value: `arr[i] = d[1] + d[2] + ... + d[i]`. Check index 3: 2 + 2 − 3 = 1, which is `arr[3]`.

Now add 5 to indices 2 to 4. Inside the range both neighbours rise by 5, so their difference stays the same. Only two differences change. The step from index 1 to index 2 grows by 5. The step from index 4 to index 5 shrinks by 5.

![Difference array 2, 2, -3, 2, 2, -3 where d2 goes from 2 to 7 and d5 goes from 2 to -3. Every other cell stays the same.](images/fenwick-tree-range-update-variations/03-core-idea-1a413412.png)

*Adding 5 to [2, 4] changes only d[2] and d[5].*

> 💡 **Range update [l, r] by delta = add delta to d[l] and subtract delta from d[r + 1].** Two point changes, no matter how long the range is.

Why is this always correct? `arr[i]` is the sum of d[1] to d[i]. Before l that sum contains neither change. From l to r it contains only the +5. After r it contains both, and they cancel.

![Index 1 sees neither change and gets 0. Indices 2 to 4 see only +5 and get 5. Indices 5 and 6 see +5 and -5 and get 0.](images/fenwick-tree-range-update-variations/04-why-it-works-5735fb71.png)

*Each index gets exactly the changes that lie at or before it.*

So a range update on `arr` is just two point updates on `d`. A point query on `arr` is a prefix sum of `d`. A Fenwick tree does exactly these two jobs in O(log n), so we simply build it over `d` instead of over `arr`.

## 3. The Four Combinations

Every problem of this kind mixes one update type with one query type. A **point** operation touches one index. A **range** operation touches every index from l to r.

![Point update splits into point query with a plain array and range query with a standard Fenwick tree. Range update splits into point query with a difference tree and range query with the dual tree B1 and B2.](images/fenwick-tree-range-update-variations/05-four-combinations-8b1b5e38.png)

*Four combinations of update type and query type.*

| Update | Query | Structure | Cost per operation |
|---|---|---|---|
| Point | Point | Plain array | O(1) |
| Point | Range | Standard Fenwick tree over arr | O(log n) |
| Range | Point | One Fenwick tree over d | O(log n) |
| Range | Range | Two Fenwick trees, B1 and B2 | O(log n) |

A plain array handles the first case and the standard Fenwick tree handles the second. The rest of this doc builds the last two.

> **Note:** If all updates come before all queries, you do not need a tree. Apply each update to a plain difference array in O(1). Then rebuild the values with one prefix sum pass in O(n).

## 4. Range Update Point Query

This version keeps one Fenwick tree called `diffTree` over the difference array `d`.

### A Quick Fenwick Tree Recap

`i & (−i)` keeps only the lowest set bit of i. We call it **lowbit**. For example lowbit(6) = 2, because 6 is 110 in binary.

Cell `diffTree[i]` stores the sum of d over a **block** of lowbit(i) indices that ends at i. So `diffTree[4]` covers d[1..4] and `diffTree[6]` covers d[5..6].

### The Three Functions

- **pointUpdate(i, delta)** adds delta to d[i]. It climbs with `i += i & (−i)` and fixes every block that contains index i.
- **pointQuery(i)** returns d[1] + ... + d[i]. That is the current `arr[i]`. It goes down with `i −= i & (−i)` and adds one block per step.
- **rangeUpdate(l, r, delta)** is just `pointUpdate(l, delta)` followed by `pointUpdate(r + 1, −delta)`.

### Building the Tree

Start with a tree of zeros and call `rangeUpdate(i, i, arr[i])` for every i. A one cell range adds arr[i] at d[i] and subtracts it at d[i + 1]. After all n calls, d[i] holds arr[i] − arr[i − 1]. That is exactly the difference array.

> **Note:** When r = n the second call is `pointUpdate(n + 1, −delta)`. The loop condition `i ≤ n` is false at once, so nothing is written. That is correct: no index after n needs the cancel.

## 5. Step by Step Example

We run the difference tree on `arr = [2, 4, 1, 3, 5, 2]` with n = 6. First we add 5 to indices 2 to 4. Then we read `arr[3]`, which lies inside the range. Last we read `arr[6]`, which lies outside it.

### Build the Tree

The difference array is d = [2, 2, −3, 2, 2, −3]. After the build, each cell holds the sum of d over its block. For example, `diffTree[4]` = 2 + 2 − 3 + 2 = 3.

![diffTree after the build. Cells tree1 to tree6 hold 2, 4, -3, 3, 2, -1, each shown with the block of d it covers.](images/fenwick-tree-range-update-variations/06-tree-build-d28e4373.png)

*Each cell of diffTree holds the sum of d over its block.*

### Add 5 to Indices 2 to 4

`rangeUpdate(2, 4, 5)` makes two calls. `pointUpdate(2, +5)` visits index 2 first. Next it moves to 2 + 2 = 4. Then 4 + 4 = 8 is more than 6, so it stops.

`pointUpdate(5, −5)` visits index 5 first. Next it moves to 5 + 1 = 6. Then 6 + 2 = 8 is more than 6, so it stops. Only 4 cells change in total.

![After +5, tree2 goes from 4 to 9 and tree4 from 3 to 8. After -5, tree5 goes from 2 to -3 and tree6 from -1 to -6.](images/fenwick-tree-range-update-variations/07-updates-6c44a55d.png)

*The +5 walk touches cells 2 and 4. The −5 walk touches cells 5 and 6.*

### Read Index 3

`pointQuery(3)` starts at 3 and adds `diffTree[3] = −3`. Next it moves to 3 − 1 = 2 and adds `diffTree[2] = 9`. Then 2 − 2 = 0, so it stops. The answer is −3 + 9 = **6**.

The old value was 1. Index 3 is inside the range, so 1 + 5 = 6 is right.

![pointQuery(3) reads tree3 = -3 and tree2 = 9 and returns 6](images/fenwick-tree-range-update-variations/08-query-3-b55f2d00.png)

*pointQuery(3) reads two cells and returns 1 + 5 = 6.*

### Read Index 6

`pointQuery(6)` starts at 6 and adds `diffTree[6] = −6`. Next it moves to 6 − 2 = 4 and adds `diffTree[4] = 8`. Then 4 − 4 = 0, so it stops. The answer is −6 + 8 = **2**.

Index 6 is outside the range, so it must stay 2. Its prefix sum contains both the +5 at d[2] and the −5 at d[5]. The two cancel out.

![pointQuery(6) reads tree6 = -6 and tree4 = 8 and returns 2, which is unchanged.](images/fenwick-tree-range-update-variations/09-query-6-1cc2df9c.png)

*pointQuery(6) returns 2 because the +5 and the −5 cancel.*

| Step | Call | Cells visited | Result |
|---|---|---|---|
| 0 | build from arr | all | diffTree = 2, 4, −3, 3, 2, −1 |
| 1 | pointUpdate(2, +5) | 2, 4 | diffTree[2] = 9, diffTree[4] = 8 |
| 1 | pointUpdate(5, −5) | 5, 6 | diffTree[5] = −3, diffTree[6] = −6 |
| 2 | pointQuery(3) | 3, 2 | −3 + 9 = 6 |
| 3 | pointQuery(6) | 6, 4 | −6 + 8 = 2 |

Reading every index this way gives [2, 9, 6, 8, 5, 2]. That is the same as the naive loop. Yet the update touched only 4 cells and each read touched only 2.

## 6. Range Update Range Query

Now we also want range sums, such as arr[2] + ... + arr[5]. Let `prefixSum(i) = arr[1] + ... + arr[i]`. Then `rangeQuery(l, r) = prefixSum(r) − prefixSum(l − 1)`.

One difference tree is not enough. It returns one value in O(log n). A prefix sum would need i such point queries, which costs O(n log n).

### Counting How Often Each Difference Is Used

Each arr[j] is d[1] + ... + d[j]. So inside prefixSum(i) the difference d[k] is counted once for every j from k to i. That is **i − k + 1 times**.

Write i − k + 1 as i − (k − 1) and split the sum into two parts:

`prefixSum(i) = i × (d[1] + ... + d[i]) − (d[1] × 0 + d[2] × 1 + ... + d[i] × (i − 1))`

The first bracket is a prefix sum of d. The second is a prefix sum of the numbers d[k] × (k − 1). Each one gets its own Fenwick tree:

- **B1** holds d[k] at index k. It is the same tree as `diffTree`.
- **B2** holds d[k] × (k − 1) at index k. It is the **correction term**.

> 💡 **prefixSum(i) = i × B1.query(i) − B2.query(i)**, where query(i) is the Fenwick prefix sum of that tree.

Here is the intuition. B1.query(i) is arr[i]. So i × B1.query(i) pretends that each of the first i values equals arr[i]. B2.query(i) is exactly the extra amount this pretending adds, and subtracting it gives the true sum. The extra amount can be negative, as in the example below.

### How a Range Update Changes B1 and B2

Adding delta to [l, r] changes d[l] by +delta and d[r + 1] by −delta. B2 must follow the same changes. Each change is multiplied by its index minus 1:

- B1: add delta at l and −delta at r + 1.
- B2: add delta × (l − 1) at l and −delta × r at r + 1, because (r + 1) − 1 = r.

### Why the Formula Is Right

Take one update: add 5 to [2, 4]. Now check how much prefixSum(i) gains. It should gain 5 for every index of the range that is at most i.

![Adding 5 to 2, 4. prefixSum(1) gains 1 times 0 minus 0 = 0. prefixSum(3) gains 3 times 5 minus 5 times 1 = 10. prefixSum(5) gains 5 times 0 minus (5 minus 20) = 15.](images/fenwick-tree-range-update-variations/10-three-cases-66e3f167.png)

*The gain is 0 before the range and 5 per covered index inside it. After the range it is 15.*

| Zone | B1.query(i) gains | B2.query(i) gains | i × B1 − B2 | Should be |
|---|---|---|---|---|
| before l, i = 1 | 0 | 0 | 0 | 0 |
| inside, i = 3 | 5 | 5 × 1 = 5 | 3 × 5 − 5 = 10 | 5 × 2 = 10 |
| after r, i = 5 | 5 − 5 = 0 | 5 − 20 = −15 | 5 × 0 + 15 = 15 | 5 × 3 = 15 |

In general, inside the range the gain is i × delta − delta × (l − 1) = delta × (i − l + 1). That is one delta for each covered index so far. After the range the gain is delta × r − delta × (l − 1) = delta × (r − l + 1). That covers the whole range.

## 7. Range Query Example

We use the same array and the same update. We build from `arr = [2, 4, 1, 3, 5, 2]` and add 5 to indices 2 to 4. Then we ask for the sum of indices 2 to 5.

By hand the new array is [2, 9, 6, 8, 5, 2]. So the answer should be 9 + 6 + 8 + 5 = **28**.

### Build B1 and B2

Build with `rangeUpdate(i, i, arr[i])` for every i. B1 then holds d = [2, 2, −3, 2, 2, −3] and B2 holds d[k] × (k − 1) = [0, 2, −6, 6, 8, −15].

### Add 5 to Indices 2 to 4

B1 changes d[2] from 2 to 7 and d[5] from 2 to −3. B2 adds 5 × 1 = 5 at index 2, so 2 becomes 7. It also adds −5 × 4 = −20 at index 5, so 8 becomes −12.

| Index k | B1 holds d[k] | B2 holds d[k] × (k − 1) |
|---|---|---|
| 1 | 2 | 0 |
| 2 | 2 → 7 | 2 → 7 |
| 3 | −3 | −6 |
| 4 | 2 | 6 |
| 5 | 2 → −3 | 8 → −12 |
| 6 | −3 | −15 |

B2 still equals d[k] × (k − 1) after the update: 7 × 1 = 7 and −3 × 4 = −12.

### Compute prefixSum(5)

B1.query(5) = 2 + 7 − 3 + 2 − 3 = 5. That is arr[5], which is still 5.

B2.query(5) = 0 + 7 − 6 + 6 − 12 = −5. So prefixSum(5) = 5 × 5 − (−5) = **30**. Check by hand: 2 + 9 + 6 + 8 + 5 = 30.

![prefixSum(5) uses indices 1 to 5. The B1 values 2, 7, -3, 2, -3 sum to 5. The B2 values 0, 7, -6, 6, -12 sum to -5. So the result is 5 times 5 minus -5 = 30.](images/fenwick-tree-range-update-variations/11-b1-b2-396c3f0b.png)

*prefixSum(5) uses indices 1 to 5 of both trees and gives 30.*

### Compute prefixSum(1) and the Answer

B1.query(1) = 2 and B2.query(1) = 0. So prefixSum(1) = 1 × 2 − 0 = 2, which is arr[1].

`rangeQuery(2, 5)` = prefixSum(5) − prefixSum(1) = 30 − 2 = **28**. This matches the answer by hand.

| Step | Call | Work | Result |
|---|---|---|---|
| 0 | build | rangeUpdate(i, i, arr[i]) for i = 1 to 6 | B1 = d, B2 = d[k] × (k − 1) |
| 1 | rangeUpdate(2, 4, 5) | 4 point updates | B1: d[2] = 7, d[5] = −3. B2: 7 and −12 |
| 2 | prefixSum(5) | 5 × 5 − (−5) | 30 |
| 3 | prefixSum(1) | 1 × 2 − 0 | 2 |
| 3 | rangeQuery(2, 5) | 30 − 2 | 28 |

> **Note:** The B1 and B2 values in this example are the logical arrays d[k] and d[k] × (k − 1). In the code each tree keeps them in Fenwick blocks, just like `diffTree` in the first example. Then query(i) returns their prefix sums in O(log n).

## 8. Code Implementation

`RangeUpdatePointQuery` keeps one tree, `diffTree`, and offers `rangeUpdate` and `pointQuery`. `RangeUpdateRangeQuery` keeps the trees `b1` and `b2` (B1 and B2 above) and offers `rangeUpdate`, `prefixSum` and `rangeQuery`. Indices run from 1 to n. The main function runs the example from this doc and prints the results.

C# uses PascalCase method names and Python uses snake_case names. All sums use 64 bit integers (long long, long and int64) because i × B1.query(i) grows fast.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

class RangeUpdatePointQuery {
public:
    int n;
    vector<long long> diffTree;

    RangeUpdatePointQuery(int size) : n(size), diffTree(size + 1, 0) {}

    void pointUpdate(int i, long long delta) {
        for (; i <= n; i += i & (-i)) {
            diffTree[i] += delta;
        }
    }

    void rangeUpdate(int l, int r, long long delta) {
        pointUpdate(l, delta);
        pointUpdate(r + 1, -delta);
    }

    long long pointQuery(int i) {
        long long total = 0;
        for (; i > 0; i -= i & (-i)) {
            total += diffTree[i];
        }
        return total;
    }
};

class RangeUpdateRangeQuery {
public:
    int n;
    vector<long long> b1, b2;

    RangeUpdateRangeQuery(int size) : n(size), b1(size + 1, 0), b2(size + 1, 0) {}

    void add(vector<long long>& tree, int i, long long delta) {
        for (; i <= n; i += i & (-i)) {
            tree[i] += delta;
        }
    }

    long long query(const vector<long long>& tree, int i) {
        long long total = 0;
        for (; i > 0; i -= i & (-i)) {
            total += tree[i];
        }
        return total;
    }

    void rangeUpdate(int l, int r, long long delta) {
        add(b1, l, delta);
        add(b1, r + 1, -delta);
        add(b2, l, delta * (l - 1));
        add(b2, r + 1, -delta * r);
    }

    long long prefixSum(int i) {
        return query(b1, i) * i - query(b2, i);
    }

    long long rangeQuery(int l, int r) {
        return prefixSum(r) - prefixSum(l - 1);
    }
};

int main() {
    vector<long long> arr = {0, 2, 4, 1, 3, 5, 2};
    int n = 6;
    RangeUpdatePointQuery pq(n);
    RangeUpdateRangeQuery rq(n);
    for (int i = 1; i <= n; i++) {
        pq.rangeUpdate(i, i, arr[i]);
        rq.rangeUpdate(i, i, arr[i]);
    }
    pq.rangeUpdate(2, 4, 5);
    rq.rangeUpdate(2, 4, 5);
    cout << "Values after adding 5 to [2, 4]:";
    for (int i = 1; i <= n; i++) {
        cout << " " << pq.pointQuery(i);
    }
    cout << endl;
    cout << "pointQuery(3) = " << pq.pointQuery(3) << endl;
    cout << "pointQuery(6) = " << pq.pointQuery(6) << endl;
    cout << "prefixSum(5) = " << rq.prefixSum(5) << endl;
    cout << "rangeQuery(2, 5) = " << rq.rangeQuery(2, 5) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        long[] arr = {0, 2, 4, 1, 3, 5, 2};
        int n = 6;
        RangeUpdatePointQuery pq = new RangeUpdatePointQuery(n);
        RangeUpdateRangeQuery rq = new RangeUpdateRangeQuery(n);
        for (int i = 1; i <= n; i++) {
            pq.rangeUpdate(i, i, arr[i]);
            rq.rangeUpdate(i, i, arr[i]);
        }
        pq.rangeUpdate(2, 4, 5);
        rq.rangeUpdate(2, 4, 5);
        StringBuilder sb = new StringBuilder("Values after adding 5 to [2, 4]:");
        for (int i = 1; i <= n; i++) {
            sb.append(" ").append(pq.pointQuery(i));
        }
        System.out.println(sb);
        System.out.println("pointQuery(3) = " + pq.pointQuery(3));
        System.out.println("pointQuery(6) = " + pq.pointQuery(6));
        System.out.println("prefixSum(5) = " + rq.prefixSum(5));
        System.out.println("rangeQuery(2, 5) = " + rq.rangeQuery(2, 5));
    }
}

class RangeUpdatePointQuery {
    int n;
    long[] diffTree;

    RangeUpdatePointQuery(int size) {
        n = size;
        diffTree = new long[size + 1];
    }

    void pointUpdate(int i, long delta) {
        for (; i <= n; i += i & (-i)) {
            diffTree[i] += delta;
        }
    }

    void rangeUpdate(int l, int r, long delta) {
        pointUpdate(l, delta);
        pointUpdate(r + 1, -delta);
    }

    long pointQuery(int i) {
        long total = 0;
        for (; i > 0; i -= i & (-i)) {
            total += diffTree[i];
        }
        return total;
    }
}

class RangeUpdateRangeQuery {
    int n;
    long[] b1;
    long[] b2;

    RangeUpdateRangeQuery(int size) {
        n = size;
        b1 = new long[size + 1];
        b2 = new long[size + 1];
    }

    void add(long[] tree, int i, long delta) {
        for (; i <= n; i += i & (-i)) {
            tree[i] += delta;
        }
    }

    long query(long[] tree, int i) {
        long total = 0;
        for (; i > 0; i -= i & (-i)) {
            total += tree[i];
        }
        return total;
    }

    void rangeUpdate(int l, int r, long delta) {
        add(b1, l, delta);
        add(b1, r + 1, -delta);
        add(b2, l, delta * (l - 1));
        add(b2, r + 1, -delta * r);
    }

    long prefixSum(int i) {
        return query(b1, i) * i - query(b2, i);
    }

    long rangeQuery(int l, int r) {
        return prefixSum(r) - prefixSum(l - 1);
    }
}

```

**python**

```python
class RangeUpdatePointQuery:
    def __init__(self, size):
        self.n = size
        self.diff_tree = [0] * (size + 1)

    def point_update(self, i, delta):
        while i <= self.n:
            self.diff_tree[i] += delta
            i += i & (-i)

    def range_update(self, l, r, delta):
        self.point_update(l, delta)
        self.point_update(r + 1, -delta)

    def point_query(self, i):
        total = 0
        while i > 0:
            total += self.diff_tree[i]
            i -= i & (-i)
        return total


class RangeUpdateRangeQuery:
    def __init__(self, size):
        self.n = size
        self.b1 = [0] * (size + 1)
        self.b2 = [0] * (size + 1)

    def add(self, tree, i, delta):
        while i <= self.n:
            tree[i] += delta
            i += i & (-i)

    def query(self, tree, i):
        total = 0
        while i > 0:
            total += tree[i]
            i -= i & (-i)
        return total

    def range_update(self, l, r, delta):
        self.add(self.b1, l, delta)
        self.add(self.b1, r + 1, -delta)
        self.add(self.b2, l, delta * (l - 1))
        self.add(self.b2, r + 1, -delta * r)

    def prefix_sum(self, i):
        return self.query(self.b1, i) * i - self.query(self.b2, i)

    def range_query(self, l, r):
        return self.prefix_sum(r) - self.prefix_sum(l - 1)


if __name__ == "__main__":
    arr = [0, 2, 4, 1, 3, 5, 2]
    n = 6
    pq = RangeUpdatePointQuery(n)
    rq = RangeUpdateRangeQuery(n)
    for i in range(1, n + 1):
        pq.range_update(i, i, arr[i])
        rq.range_update(i, i, arr[i])
    pq.range_update(2, 4, 5)
    rq.range_update(2, 4, 5)
    values = [str(pq.point_query(i)) for i in range(1, n + 1)]
    print("Values after adding 5 to [2, 4]: " + " ".join(values))
    print("pointQuery(3) =", pq.point_query(3))
    print("pointQuery(6) =", pq.point_query(6))
    print("prefixSum(5) =", rq.prefix_sum(5))
    print("rangeQuery(2, 5) =", rq.range_query(2, 5))

```

**csharp**

```csharp
using System;

public class RangeUpdatePointQuery
{
    private int n;
    private long[] diffTree;

    public RangeUpdatePointQuery(int size)
    {
        n = size;
        diffTree = new long[size + 1];
    }

    public void PointUpdate(int i, long delta)
    {
        for (; i <= n; i += i & (-i))
        {
            diffTree[i] += delta;
        }
    }

    public void RangeUpdate(int l, int r, long delta)
    {
        PointUpdate(l, delta);
        PointUpdate(r + 1, -delta);
    }

    public long PointQuery(int i)
    {
        long total = 0;
        for (; i > 0; i -= i & (-i))
        {
            total += diffTree[i];
        }
        return total;
    }
}

public class RangeUpdateRangeQuery
{
    private int n;
    private long[] b1;
    private long[] b2;

    public RangeUpdateRangeQuery(int size)
    {
        n = size;
        b1 = new long[size + 1];
        b2 = new long[size + 1];
    }

    private void Add(long[] tree, int i, long delta)
    {
        for (; i <= n; i += i & (-i))
        {
            tree[i] += delta;
        }
    }

    private long Query(long[] tree, int i)
    {
        long total = 0;
        for (; i > 0; i -= i & (-i))
        {
            total += tree[i];
        }
        return total;
    }

    public void RangeUpdate(int l, int r, long delta)
    {
        Add(b1, l, delta);
        Add(b1, r + 1, -delta);
        Add(b2, l, delta * (l - 1));
        Add(b2, r + 1, -delta * r);
    }

    public long PrefixSum(int i)
    {
        return Query(b1, i) * i - Query(b2, i);
    }

    public long RangeQuery(int l, int r)
    {
        return PrefixSum(r) - PrefixSum(l - 1);
    }
}

public class Program
{
    static void Main()
    {
        long[] arr = { 0, 2, 4, 1, 3, 5, 2 };
        int n = 6;
        RangeUpdatePointQuery pq = new RangeUpdatePointQuery(n);
        RangeUpdateRangeQuery rq = new RangeUpdateRangeQuery(n);
        for (int i = 1; i <= n; i++)
        {
            pq.RangeUpdate(i, i, arr[i]);
            rq.RangeUpdate(i, i, arr[i]);
        }
        pq.RangeUpdate(2, 4, 5);
        rq.RangeUpdate(2, 4, 5);
        string line = "Values after adding 5 to [2, 4]:";
        for (int i = 1; i <= n; i++)
        {
            line += " " + pq.PointQuery(i);
        }
        Console.WriteLine(line);
        Console.WriteLine("pointQuery(3) = " + pq.PointQuery(3));
        Console.WriteLine("pointQuery(6) = " + pq.PointQuery(6));
        Console.WriteLine("prefixSum(5) = " + rq.PrefixSum(5));
        Console.WriteLine("rangeQuery(2, 5) = " + rq.RangeQuery(2, 5));
    }
}

```

**go**

```go
package main

import "fmt"

type RangeUpdatePointQuery struct {
	n        int
	diffTree []int64
}

func NewRangeUpdatePointQuery(size int) *RangeUpdatePointQuery {
	return &RangeUpdatePointQuery{n: size, diffTree: make([]int64, size+1)}
}

func (f *RangeUpdatePointQuery) pointUpdate(i int, delta int64) {
	for ; i <= f.n; i += i & (-i) {
		f.diffTree[i] += delta
	}
}

func (f *RangeUpdatePointQuery) rangeUpdate(l, r int, delta int64) {
	f.pointUpdate(l, delta)
	f.pointUpdate(r+1, -delta)
}

func (f *RangeUpdatePointQuery) pointQuery(i int) int64 {
	var total int64
	for ; i > 0; i -= i & (-i) {
		total += f.diffTree[i]
	}
	return total
}

type RangeUpdateRangeQuery struct {
	n  int
	b1 []int64
	b2 []int64
}

func NewRangeUpdateRangeQuery(size int) *RangeUpdateRangeQuery {
	return &RangeUpdateRangeQuery{n: size, b1: make([]int64, size+1), b2: make([]int64, size+1)}
}

func (f *RangeUpdateRangeQuery) add(tree []int64, i int, delta int64) {
	for ; i <= f.n; i += i & (-i) {
		tree[i] += delta
	}
}

func (f *RangeUpdateRangeQuery) query(tree []int64, i int) int64 {
	var total int64
	for ; i > 0; i -= i & (-i) {
		total += tree[i]
	}
	return total
}

func (f *RangeUpdateRangeQuery) rangeUpdate(l, r int, delta int64) {
	f.add(f.b1, l, delta)
	f.add(f.b1, r+1, -delta)
	f.add(f.b2, l, delta*int64(l-1))
	f.add(f.b2, r+1, -delta*int64(r))
}

func (f *RangeUpdateRangeQuery) prefixSum(i int) int64 {
	return f.query(f.b1, i)*int64(i) - f.query(f.b2, i)
}

func (f *RangeUpdateRangeQuery) rangeQuery(l, r int) int64 {
	return f.prefixSum(r) - f.prefixSum(l-1)
}

func main() {
	arr := []int64{0, 2, 4, 1, 3, 5, 2}
	n := 6
	pq := NewRangeUpdatePointQuery(n)
	rq := NewRangeUpdateRangeQuery(n)
	for i := 1; i <= n; i++ {
		pq.rangeUpdate(i, i, arr[i])
		rq.rangeUpdate(i, i, arr[i])
	}
	pq.rangeUpdate(2, 4, 5)
	rq.rangeUpdate(2, 4, 5)
	fmt.Print("Values after adding 5 to [2, 4]:")
	for i := 1; i <= n; i++ {
		fmt.Print(" ", pq.pointQuery(i))
	}
	fmt.Println()
	fmt.Println("pointQuery(3) =", pq.pointQuery(3))
	fmt.Println("pointQuery(6) =", pq.pointQuery(6))
	fmt.Println("prefixSum(5) =", rq.prefixSum(5))
	fmt.Println("rangeQuery(2, 5) =", rq.rangeQuery(2, 5))
}

```

- Each tree has n + 1 cells. Cell 0 is never used because lowbit(0) = 0 would stop the loops from moving.
- `i += i & (−i)` climbs to the next block that contains index i. `i −= i & (−i)` drops to the block just before the current one.
- In the first class `rangeUpdate` is the difference trick: +delta at l and −delta at r + 1. When r = n the second call writes nothing, which is correct.
- In the second class `rangeUpdate` makes four point updates. Two go on `b1` as before. The other two go on `b2` with the weights l − 1 and r.
- `prefixSum(i)` returns i × B1.query(i) − B2.query(i), and `rangeQuery(l, r)` subtracts `prefixSum(l − 1)` from `prefixSum(r)`.
- main loads the starting array by calling `rangeUpdate(i, i, arr[i])` for i = 1 to n. After adding 5 to [2, 4], `pointQuery` returns 2, 9, 6, 8, 5, 2 and `rangeQuery(2, 5)` returns 28.

## 9. Time and Space Complexity

Every function walks one path through a tree of n cells. Going up, the lowest set bit at least doubles each step. Going down, one set bit is removed each step. Either way a walk has at most about log₂ n steps.

| Operation | Time | Space | Why |
|---|---|---|---|
| Plain array, range update | O(n) | O(n) | Writes r − l + 1 cells |
| Difference tree, rangeUpdate | O(log n) | O(n) | 2 point updates |
| Difference tree, pointQuery | O(log n) | O(n) | 1 walk down the tree |
| Dual tree, rangeUpdate | O(log n) | O(n) | 4 point updates on 2 trees |
| Dual tree, rangeQuery | O(log n) | O(n) | 2 prefix sums, 2 walks each |
| Build from arr | O(n log n) | O(n) | n calls to rangeUpdate |

Space is O(n). The difference tree uses one array of n + 1 cells and the dual tree uses two. The dual tree also does about twice the work, but that is still O(log n).

With q operations the whole run costs O((n + q) log n), compared with O(n × q) for the plain array.

## 10. Common Mistakes

These are the bugs beginners hit most often with range update Fenwick trees.

- **Forgetting the −delta at r + 1.** The +delta then reaches every index after r. Fix: every range update is two calls, at l and at r + 1.
- **Using 0 based indices.** lowbit(0) = 0, so the update loop never moves and runs forever. Fix: shift every index by 1 so the tree uses 1 to n.
- **Dropping the i ≤ n check.** When r = n, `pointUpdate(n + 1)` then writes past the end. Fix: keep the loop condition or allocate n + 2 cells.
- **Building the tree over arr instead of d.** Then pointQuery returns a sum of values, not one value. Fix: build with `rangeUpdate(i, i, arr[i])`, which stores differences.
- **Wrong B2 weights.** Using delta × l at l breaks the formula. So does +delta × r at r + 1. Fix: B2 gets delta × (l − 1) at l and −delta × r at r + 1. Test i = 1, 3 and 5 on the example.
- **Overflow in i × B1.query(i).** With n = 100,000 and values near 10⁹ the product passes the 32 bit limit. Fix: use 64 bit integers for every tree and sum.

## 11. When To Use It

Look for these signals in the problem statement.

- An operation adds the same value to **every element in a range**, such as all flights from 2 to 4 or all employees in a team.
- Updates and queries are **mixed**. A query can come right after any update, so you cannot apply all updates at the end.
- Queries ask for **one current value** (one tree) or for a **sum over a range** (two trees).
- The changes are additions. "Set every value in [l, r] to x" is not an addition and needs a segment tree with lazy propagation.

![If an update does not cover a range, use a standard Fenwick tree. If it does and range sums are needed, use the dual tree B1 and B2. Otherwise use one difference tree.](images/fenwick-tree-range-update-variations/12-when-to-use-5ccab788.png)

*First ask if updates cover a range. Then ask if you need range sums.*

### Classic Problems

- Range Update Queries, CSES 1651 (range update, point query)
- Horrible Queries, SPOJ HORRIBLE (range update, range query with B1 and B2)
- Corporate Flight Bookings, LeetCode 1109 (all range updates come first and then every value is read, so a plain difference array is enough)
- Range Addition, LeetCode 370 (the same offline idea)
- Range Sum Query Mutable, LeetCode 307 (point update and range query on the standard Fenwick tree, good to compare with)

## 12. Key Takeaways

- There are four combinations of point or range update with point or range query. Name the one the problem needs before you code.
- The difference array d[i] = arr[i] − arr[i − 1] turns a range update into two point changes: +delta at l and −delta at r + 1.
- A Fenwick tree over d returns a value as a prefix sum of d, so range update and point query both cost O(log n).
- For range sums keep two trees. B1 holds d[k] and B2 holds d[k] × (k − 1). Then prefixSum(i) = i × B1.query(i) − B2.query(i).
- A dual tree range update is four point updates. B1 gets +delta at l and −delta at r + 1. B2 gets delta × (l − 1) at l and −delta × r at r + 1.
- Use 1 based indices and 64 bit sums. If all updates come before all queries, a plain difference array is enough.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Range Sum Query 2D - Mutable](https://leetcode.com/problems/range-sum-query-2d-mutable/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Fenwick%20Tree%20Binary%20Indexed%20Tree/range-sum-query-2d-mutable.md) |
| 2 | [Count of Range Sum](https://leetcode.com/problems/count-of-range-sum/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Prefix%20Sum/count-of-range-sum.md) |
