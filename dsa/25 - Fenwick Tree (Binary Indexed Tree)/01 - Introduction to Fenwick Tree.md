# Introduction to Fenwick Tree

Source: https://algorithmxlr8.io/dsa-topic/fenwick-tree-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/fenwick-tree-introduction-edbb88ccdde53b75f226.mp4)

[![Video lesson](images/fenwick-tree-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/fenwick-tree-introduction-edbb88ccdde53b75f226.mp4)

## Introduction

A **Fenwick tree** is an array of partial sums that lets you change one value and get a prefix sum, both in O(log n). It is also called a **Binary Indexed Tree**, or **BIT** for short.

Think of a shopkeeper with a cash book. He does not add every bill of the year each time someone asks for a total. He keeps running totals for blocks of days, like one per week and one per month. A new bill only changes the few blocks that hold its day. Any total is just a few blocks added together.

Many interview and contest problems mix two jobs on one array. One job changes a value and the other asks for a range sum. A Fenwick tree handles both in about 15 lines of code, far less than a segment tree. It is also the standard tool for counting inversions and smaller elements.

By the end you will be able to trace a Fenwick tree by hand and write it from memory.

![A Fenwick tree is one array tree from 1 to n. It supports update of one value and query of a prefix sum, both in O(log n). A range sum is query of r minus query of l minus 1](images/fenwick-tree-introduction/01-overview-bf9f91c5.png)

*One small array gives fast updates and fast prefix sums.*

## 1. The Problem It Solves

We use one array through the whole doc: `arr = [3, 2, 5, 1, 4, 6, 2, 7]` with n = 8. Positions are counted from 1, so `arr[1] = 3` and `arr[8] = 7`. You will see later why index 0 is left out.

We get a long stream of two kinds of operations in any order. A **point update** changes one value. A **range sum query** asks for the sum of `arr[l]` to `arr[r]`.

### The Naive Ways

The first way keeps the plain array. An update is O(1). A range sum must add up to n values, so it costs O(n).

The second way keeps a **prefix sum** array. Here `prefix[i]` is the sum of `arr[1]` to `arr[i]`. Any range sum is then `prefix[r] - prefix[l - 1]` in O(1).

But an update breaks it. Say `arr[2]` changes from 2 to 6. Now `prefix[2]` to `prefix[8]` are each 4 too small. All 7 of them must be fixed.

![Changing arr2 from 2 to 6 breaks every later prefix. prefix2 to prefix8 must be fixed, which is 7 writes and O(n) per update](images/fenwick-tree-introduction/02-naive-e9d3c751.png)

*With a prefix sum array one update rewrites every later cell.*

| Approach | Point update | Range sum |
|---|---|---|
| Plain array | O(1) | O(n) |
| Prefix sum array | O(n) | O(1) |
| Fenwick tree | **O(log n)** | **O(log n)** |

Each naive way is slow on one of the two jobs. With q operations the total can reach O(n × q). For n = q = 100,000 that is about 10 billion steps.

A Fenwick tree needs about 17 steps per operation, because log₂ 100,000 is about 17. So the whole stream takes only a few million steps.

## 2. The Core Idea

Every whole number is a sum of powers of two. That is just its binary form. For example 7 is 111 in binary, which means 4 + 2 + 1.

A Fenwick tree uses this to cut a prefix into a few blocks. The prefix `arr[1..7]` splits into a block of 4, a block of 2 and a block of 1. Those blocks are [1, 4], [5, 6] and [7, 7].

If the sum of each block is already stored, the prefix sum is just 3 reads instead of 7 additions.

![7 is 111 in binary which is 4 plus 2 plus 1. So the prefix 1 to 7 splits into blocks 1 to 4, 5 to 6 and 7 to 7, which takes 3 reads instead of 7](images/fenwick-tree-introduction/03-core-idea-acf77714.png)

*The binary form of 7 tells us which 3 blocks make up the prefix.*

Which block does each cell store? Cell i stores a block that ends at i. Its length is the **lowest set bit** of i. That is the value of the rightmost 1 in the binary form of i, and we call it `lowbit(i)`.

> 💡 **`tree[i]` stores the sum of the last `lowbit(i)` values ending at index i.** Any prefix is a few of these blocks joined end to end.

Why does every prefix split this way? Take i and remove its lowest set bit again and again until it is 0. Each removal peels one block off the right end. For 7 the steps are 7 → 6 → 4 → 0. They peel off [7, 7], then [5, 6], then [1, 4].

The blocks never overlap and never leave a gap. Removing `lowbit(i)` lands exactly on the index just before the block of i. A number up to n has at most log₂ n + 1 set bits, so there are at most that many blocks.

## 3. What Each Index Stores

To use the rule we need `lowbit(i)` fast. In code it is one line: `i & (-i)`. The `&` is bitwise AND.

Why does it work? Computers store `-i` in **two's complement**, which means flip every bit of i and add 1. The lowest 1 of i and the zeros below it stay the same. Every bit above it is flipped. So the AND keeps only the lowest 1.

| i | i in binary | -i in binary | i & (-i) |
|---|---|---|---|
| 6 | 00000110 | 11111010 | 00000010 = 2 |
| 7 | 00000111 | 11111001 | 00000001 = 1 |
| 8 | 00001000 | 11111000 | 00001000 = 8 |
| 12 | 00001100 | 11110100 | 00000100 = 4 |

Now the block of cell i is the range [i − lowbit(i) + 1, i]. For i = 12 the lowbit is 4, so `tree[12]` covers [9, 12].

![6 is 110 with lowbit 2 so tree6 covers 5 to 6. 7 is 111 with lowbit 1 so tree7 covers 7 to 7. 8 is 1000 with lowbit 8 so tree8 covers 1 to 8](images/fenwick-tree-introduction/04-lowbit-abf26bf0.png)

*The lowest set bit decides how far back each block reaches.*

### The Blocks for Our Array

Here is every cell for n = 8. The last column uses our array `[3, 2, 5, 1, 4, 6, 2, 7]`.

| i | Binary | lowbit(i) | Covers | tree[i] |
|---|---|---|---|---|
| 1 | 0001 | 1 | [1, 1] | 3 |
| 2 | 0010 | 2 | [1, 2] | 3 + 2 = 5 |
| 3 | 0011 | 1 | [3, 3] | 5 |
| 4 | 0100 | 4 | [1, 4] | 3 + 2 + 5 + 1 = 11 |
| 5 | 0101 | 1 | [5, 5] | 4 |
| 6 | 0110 | 2 | [5, 6] | 4 + 6 = 10 |
| 7 | 0111 | 1 | [7, 7] | 2 |
| 8 | 1000 | 8 | [1, 8] | 30 |

Odd indices always have lowbit 1, so they hold a single value. A power of two holds the whole prefix up to itself.

### Why It Is Called a Tree

Link each cell i to the cell `i + lowbit(i)`. That cell is its **parent**, and its block is the next bigger block that contains the block of i. The links form a tree with `tree[8]` at the top.

![Tree of Fenwick cells for n equal to 8. tree8 equals 30 covers 1 to 8 at the top with children tree4, tree6 and tree7. tree4 has children tree2 and tree3. tree6 has child tree5. tree2 has child tree1](images/fenwick-tree-introduction/05-tree-shape-4240d279.png)

*Each block sits inside its parent's block. Red covers 8 values, blue 4, grey 2 and white 1.*

Look at `tree[4] = 11`. Its block [1, 4] is the blocks of its children [1, 2] and [3, 3] plus `arr[4]`. That gives 5 + 5 + 1 = 11.

> **Note:** `tree[i]` is neither `arr[i]` nor the prefix sum up to i. For example `tree[6] = 10` while `arr[6] = 6` and the prefix sum up to 6 is 21.

## 4. The Query Path

`query(i)` returns the prefix sum `arr[1] + ... + arr[i]`. Start at i and add `tree[i]`. Then remove the lowest set bit with `i -= lowbit(i)` and repeat. Stop when i reaches 0.

Each jump lands on the index just before the block we added. So the next block starts where the last one stopped.

### Query 7 by Hand

| Step | i (binary) | Block | tree[i] | sum | Next i |
|---|---|---|---|---|---|
| 1 | 7 (111) | [7, 7] | 2 | 2 | 7 − 1 = 6 |
| 2 | 6 (110) | [5, 6] | 10 | 12 | 6 − 2 = 4 |
| 3 | 4 (100) | [1, 4] | 11 | 23 | 4 − 4 = 0, stop |

![query of 7. i equals 7 adds tree7 equal to 2. i equals 6 adds 10 for sum 12. i equals 4 adds 11 for sum 23. i equals 0 stops with answer 23](images/fenwick-tree-introduction/06-query-path-88f4656c.png)

*Each step subtracts lowbit and adds one stored block.*

![Array 3, 2, 5, 1, 4, 6, 2, 7 at indices 1 to 8. tree4 equal to 11 covers indices 1 to 4, tree6 equal to 10 covers 5 and 6, tree7 equal to 2 covers 7 and index 8 is not used. query of 7 is 11 plus 10 plus 2 equals 23](images/fenwick-tree-introduction/07-query-blocks-3d55a888.png)

*Three blocks cover indices 1 to 7 with no gap and no overlap.*

The answer is **23**. Check it directly: 3 + 2 + 5 + 1 + 4 + 6 + 2 = 23. We read 3 cells instead of adding 7 values.

### Range Sum From Two Queries

A range sum is two prefix sums. `rangeQuery(l, r) = query(r) - query(l - 1)`. The first part adds everything up to r. The second part takes away everything before l.

> 💡 **Query moves left with `i -= lowbit(i)`.** Each step removes one set bit, so a query reads at most log₂ n + 1 cells.

## 5. The Update Path

`update(i, delta)` adds `delta` to `arr[i]`. A **delta** is the change, not the new value. To turn a 5 into a 9 you pass 4.

We must fix every cell whose block contains index i. Start at i itself, since its block ends at i. Then jump to the parent with `i += lowbit(i)`. Its block is the next bigger one around i. Stop when i passes n.

### Add 3 at Index 5

We add 3 to `arr[5]`, so it goes from 4 to 7.

| Step | i (binary) | Block | tree[i] | Next i |
|---|---|---|---|---|
| 1 | 5 (101) | [5, 5] | 4 → 7 | 5 + 1 = 6 |
| 2 | 6 (110) | [5, 6] | 10 → 13 | 6 + 2 = 8 |
| 3 | 8 (1000) | [1, 8] | 30 → 33 | 8 + 8 = 16 > 8, stop |

![update of index 5 by 3. tree5 goes from 4 to 7, then i becomes 6 and tree6 goes from 10 to 13, then i becomes 8 and tree8 goes from 30 to 33, then i becomes 16 which is past 8 so it stops](images/fenwick-tree-introduction/08-update-path-9be28d9a.png)

*Each step adds lowbit and fixes the next bigger block.*

![The Fenwick tree with tree5, tree6 and tree8 highlighted on one path from tree5 up to the top. Their values change from 4 to 7, 10 to 13 and 30 to 33. All other cells stay the same](images/fenwick-tree-introduction/09-update-tree-0915a5e2.png)

*An update walks straight up the tree from cell 5 to the top.*

Only 3 cells changed. The blocks of cells 1, 2, 3, 4 and 7 do not contain index 5, so they stay the same.

Why is the path short? Adding lowbit clears the lowest run of 1s and carries into a higher bit. So the lowest set bit at least doubles on every step. Here it went 1, 2 and then 8. After about log₂ n steps i is past n.

> 💡 **Update moves up with `i += lowbit(i)`.** The lowest set bit at least doubles each step, so an update touches at most log₂ n + 1 cells.

## 6. Step by Step Example

Now the full run on `arr = [3, 2, 5, 1, 4, 6, 2, 7]`. We build the tree and ask `query(7)`. Then we add 3 at index 5 and ask for the sum of indices 3 to 7.

### Build With Updates

Start with every `tree` cell at 0. Call `update(i, arr[i])` for i = 1 to 8. Each call walks up its own path.

| Step | Call | Cells changed | tree[1..8] after |
|---|---|---|---|
| 1 | update(1, 3) | 1, 2, 4, 8 | 3 3 0 3 0 0 0 3 |
| 2 | update(2, 2) | 2, 4, 8 | 3 5 0 5 0 0 0 5 |
| 3 | update(3, 5) | 3, 4, 8 | 3 5 5 10 0 0 0 10 |
| 4 | update(4, 1) | 4, 8 | 3 5 5 11 0 0 0 11 |
| 5 | update(5, 4) | 5, 6, 8 | 3 5 5 11 4 4 0 15 |
| 6 | update(6, 6) | 6, 8 | 3 5 5 11 4 10 0 21 |
| 7 | update(7, 2) | 7, 8 | 3 5 5 11 4 10 2 23 |
| 8 | update(8, 7) | 8 | 3 5 5 11 4 10 2 30 |

The last row matches the table in section 3. Every cell now holds the sum of its block.

### Query Then Update

| Step | Operation | Cells touched | Result |
|---|---|---|---|
| 1 | query(7) | 7, 6, 4 | 2 + 10 + 11 = 23 |
| 2 | update(5, 3) | 5, 6, 8 | tree[5] = 7, tree[6] = 13, tree[8] = 33 |
| 3 | query(7) | 7, 6, 4 | 2 + 13 + 11 = 26 |
| 4 | query(2) | 2 | 5 |
| 5 | rangeQuery(3, 7) | steps 3 and 4 | 26 − 5 = 21 |

![query of 7 is 2 plus 13 plus 11 equals 26. query of 2 is tree2 equal to 5. rangeQuery of 3 and 7 is 26 minus 5 equals 21](images/fenwick-tree-introduction/10-range-query-f08fb3e0.png)

*After the update the sum of indices 3 to 7 is 26 − 5 = 21.*

### Check the Answer

After the update the array is [3, 2, 5, 1, 7, 6, 2, 7]. The values at indices 3 to 7 are 5, 1, 7, 6 and 2. Their sum is **21**, the same as `rangeQuery(3, 7)`.

## 7. Code Implementation

`FenwickTree` keeps an array `tree` of n + 1 cells and leaves index 0 unused. `update` adds a delta at one index. `query` returns the prefix sum up to i and `rangeQuery` returns the sum from l to r.

`build` turns a normal 0 indexed array into a tree. The `main` function runs the example from the dry run and prints the tree after each change.

C# uses PascalCase method names. Python uses snake_case names and calls the running sum `total`, because `sum` is a built in function there.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

class FenwickTree {
public:
    int n;
    vector<int> tree;

    FenwickTree(int size) : n(size), tree(size + 1, 0) {}

    void update(int i, int delta) {
        for (; i <= n; i += i & (-i)) {
            tree[i] += delta;
        }
    }

    int query(int i) {
        int sum = 0;
        for (; i > 0; i -= i & (-i)) {
            sum += tree[i];
        }
        return sum;
    }

    int rangeQuery(int l, int r) {
        return query(r) - query(l - 1);
    }
};

FenwickTree build(const vector<int>& arr) {
    int n = arr.size();
    FenwickTree ft(n);
    for (int i = 1; i <= n; i++) {
        ft.update(i, arr[i - 1]);
    }
    return ft;
}

void printTree(const FenwickTree& ft) {
    cout << "tree =";
    for (int i = 1; i <= ft.n; i++) {
        cout << " " << ft.tree[i];
    }
    cout << endl;
}

int main() {
    vector<int> arr = {3, 2, 5, 1, 4, 6, 2, 7};
    FenwickTree ft = build(arr);
    printTree(ft);
    cout << "query(7) = " << ft.query(7) << endl;
    ft.update(5, 3);
    printTree(ft);
    cout << "query(7) = " << ft.query(7) << endl;
    cout << "rangeQuery(3, 7) = " << ft.rangeQuery(3, 7) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static class FenwickTree {
        int n;
        int[] tree;

        FenwickTree(int size) {
            n = size;
            tree = new int[size + 1];
        }

        void update(int i, int delta) {
            for (; i <= n; i += i & (-i)) {
                tree[i] += delta;
            }
        }

        int query(int i) {
            int sum = 0;
            for (; i > 0; i -= i & (-i)) {
                sum += tree[i];
            }
            return sum;
        }

        int rangeQuery(int l, int r) {
            return query(r) - query(l - 1);
        }
    }

    static FenwickTree build(int[] arr) {
        int n = arr.length;
        FenwickTree ft = new FenwickTree(n);
        for (int i = 1; i <= n; i++) {
            ft.update(i, arr[i - 1]);
        }
        return ft;
    }

    static void printTree(FenwickTree ft) {
        StringBuilder sb = new StringBuilder("tree =");
        for (int i = 1; i <= ft.n; i++) {
            sb.append(" ").append(ft.tree[i]);
        }
        System.out.println(sb);
    }

    public static void main(String[] args) {
        int[] arr = {3, 2, 5, 1, 4, 6, 2, 7};
        FenwickTree ft = build(arr);
        printTree(ft);
        System.out.println("query(7) = " + ft.query(7));
        ft.update(5, 3);
        printTree(ft);
        System.out.println("query(7) = " + ft.query(7));
        System.out.println("rangeQuery(3, 7) = " + ft.rangeQuery(3, 7));
    }
}

```

**python**

```python
class FenwickTree:
    def __init__(self, size):
        self.n = size
        self.tree = [0] * (size + 1)

    def update(self, i, delta):
        while i <= self.n:
            self.tree[i] += delta
            i += i & (-i)

    def query(self, i):
        total = 0
        while i > 0:
            total += self.tree[i]
            i -= i & (-i)
        return total

    def range_query(self, l, r):
        return self.query(r) - self.query(l - 1)


def build(arr):
    n = len(arr)
    ft = FenwickTree(n)
    for i in range(1, n + 1):
        ft.update(i, arr[i - 1])
    return ft


def print_tree(ft):
    print("tree =", " ".join(str(v) for v in ft.tree[1:]))


if __name__ == "__main__":
    arr = [3, 2, 5, 1, 4, 6, 2, 7]
    ft = build(arr)
    print_tree(ft)
    print("query(7) =", ft.query(7))
    ft.update(5, 3)
    print_tree(ft)
    print("query(7) =", ft.query(7))
    print("range_query(3, 7) =", ft.range_query(3, 7))

```

**csharp**

```csharp
using System;
using System.Text;

class FenwickTree
{
    public int n;
    public int[] tree;

    public FenwickTree(int size)
    {
        n = size;
        tree = new int[size + 1];
    }

    public void Update(int i, int delta)
    {
        for (; i <= n; i += i & (-i))
        {
            tree[i] += delta;
        }
    }

    public int Query(int i)
    {
        int sum = 0;
        for (; i > 0; i -= i & (-i))
        {
            sum += tree[i];
        }
        return sum;
    }

    public int RangeQuery(int l, int r)
    {
        return Query(r) - Query(l - 1);
    }
}

class Program
{
    static FenwickTree Build(int[] arr)
    {
        int n = arr.Length;
        FenwickTree ft = new FenwickTree(n);
        for (int i = 1; i <= n; i++)
        {
            ft.Update(i, arr[i - 1]);
        }
        return ft;
    }

    static void PrintTree(FenwickTree ft)
    {
        StringBuilder sb = new StringBuilder("tree =");
        for (int i = 1; i <= ft.n; i++)
        {
            sb.Append(" ").Append(ft.tree[i]);
        }
        Console.WriteLine(sb.ToString());
    }

    static void Main()
    {
        int[] arr = { 3, 2, 5, 1, 4, 6, 2, 7 };
        FenwickTree ft = Build(arr);
        PrintTree(ft);
        Console.WriteLine("query(7) = " + ft.Query(7));
        ft.Update(5, 3);
        PrintTree(ft);
        Console.WriteLine("query(7) = " + ft.Query(7));
        Console.WriteLine("rangeQuery(3, 7) = " + ft.RangeQuery(3, 7));
    }
}

```

**go**

```go
package main

import "fmt"

type FenwickTree struct {
	n    int
	tree []int
}

func newFenwickTree(size int) *FenwickTree {
	return &FenwickTree{n: size, tree: make([]int, size+1)}
}

func (ft *FenwickTree) update(i int, delta int) {
	for ; i <= ft.n; i += i & (-i) {
		ft.tree[i] += delta
	}
}

func (ft *FenwickTree) query(i int) int {
	sum := 0
	for ; i > 0; i -= i & (-i) {
		sum += ft.tree[i]
	}
	return sum
}

func (ft *FenwickTree) rangeQuery(l int, r int) int {
	return ft.query(r) - ft.query(l-1)
}

func build(arr []int) *FenwickTree {
	n := len(arr)
	ft := newFenwickTree(n)
	for i := 1; i <= n; i++ {
		ft.update(i, arr[i-1])
	}
	return ft
}

func printTree(ft *FenwickTree) {
	fmt.Print("tree =")
	for i := 1; i <= ft.n; i++ {
		fmt.Print(" ", ft.tree[i])
	}
	fmt.Println()
}

func main() {
	arr := []int{3, 2, 5, 1, 4, 6, 2, 7}
	ft := build(arr)
	printTree(ft)
	fmt.Println("query(7) =", ft.query(7))
	ft.update(5, 3)
	printTree(ft)
	fmt.Println("query(7) =", ft.query(7))
	fmt.Println("rangeQuery(3, 7) =", ft.rangeQuery(3, 7))
}

```

- `i & (-i)` is lowbit. It keeps only the lowest set bit of i.
- In `update` the loop runs while `i <= n` and moves up with `i += i & (-i)`. Every cell on the way gets `delta`.
- In `query` the loop runs while `i > 0` and moves left with `i -= i & (-i)`. Every cell on the way is added to the answer.
- `rangeQuery(l, r)` subtracts `query(l - 1)`. With l = 1 that is `query(0)`, which returns 0 because the loop never runs.
- `build` stores `arr[i - 1]` at tree index i. The shift from 0 indexed to 1 indexed happens only here.
- The program prints the tree 3 5 5 11 4 10 2 30 and `query(7) = 23`. After `update(5, 3)` it prints 3 5 5 11 7 13 2 33, then 26 and 21. These match the dry run.

## 8. Common Variations

The same few lines solve more than prefix sums. These are the forms you will meet most.

- **Range update with point query.** Build the tree over the **difference array**, where `d[i] = arr[i] - arr[i - 1]`. To add v to [l, r] call `update(l, v)` and `update(r + 1, -v)`. Then `query(i)` gives the current `arr[i]`.
- **Range update with range query.** Two trees work together with a small formula. The Fenwick Tree Range Update Variations doc covers it step by step.
- **2D Fenwick tree.** Both loops run over rows and then over columns. A point update or a rectangle sum takes O(log n × log m).
- **Values as indices.** Store counts at the index of each value. Then `query(x)` tells how many values ≤ x you have seen so far.
- **XOR instead of sum.** Replace + with XOR in both loops. XOR can be undone like subtraction, so range XOR works the same way.

### Counting Inversions

An **inversion** is a pair of positions i < j with `arr[i] > arr[j]`. Checking every pair is O(n²). A Fenwick tree counts them in O(n log n).

Values can be huge or negative, but tree indices must run from 1 to m. So first replace each value by its **rank**, its position among the sorted distinct values. This is called **coordinate compression**, and m is the number of distinct values.

Then walk the array from right to left. The tree holds a count for every value seen so far, and all of them sit to the right. For a value with rank r, `query(r - 1)` counts the seen values that are smaller. Each of them forms an inversion with it.

Take `arr = [40, 10, 30, 20]`. The sorted values are 10, 20, 30, 40, so the ranks are 4, 1, 3 and 2.

| Step | Index | Value | Rank r | Smaller seen | Inversions |
|---|---|---|---|---|---|
| 1 | 3 | 20 | 2 | query(1) = 0 | 0 |
| 2 | 2 | 30 | 3 | query(2) = 1 | 1 |
| 3 | 1 | 10 | 1 | query(0) = 0 | 1 |
| 4 | 0 | 40 | 4 | query(3) = 3 | 4 |

![Array 40, 10, 30, 20 with ranks 4, 1, 3, 2. Index 0 with value 40 is current and indices 1 to 3 are already seen. query of 3 finds 3 smaller values so inversions become 1 plus 3 equals 4](images/fenwick-tree-introduction/11-inversions-e09106bf.png)

*At the last step all 3 values on the right are smaller than 40.*

The answer is **4**. The pairs are (40, 10), (40, 30), (40, 20) and (30, 20).

`countInversions` compresses the values and then walks from the right. It returns a 64 bit count because n values can form about n²/2 inversions. `main` also runs [3, 1, 2, 3, 1], which has 5 inversions. Equal values are not counted, because `query(r - 1)` only sees strictly smaller ranks.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
#include <unordered_map>
using namespace std;

class FenwickTree {
public:
    int n;
    vector<int> tree;

    FenwickTree(int size) : n(size), tree(size + 1, 0) {}

    void update(int i, int delta) {
        for (; i <= n; i += i & (-i)) {
            tree[i] += delta;
        }
    }

    int query(int i) {
        int sum = 0;
        for (; i > 0; i -= i & (-i)) {
            sum += tree[i];
        }
        return sum;
    }
};

long long countInversions(const vector<int>& arr) {
    vector<int> vals = arr;
    sort(vals.begin(), vals.end());
    vals.erase(unique(vals.begin(), vals.end()), vals.end());

    unordered_map<int, int> rank;
    for (int i = 0; i < (int)vals.size(); i++) {
        rank[vals[i]] = i + 1;
    }

    FenwickTree ft(vals.size());
    long long inversions = 0;
    for (int i = (int)arr.size() - 1; i >= 0; i--) {
        int r = rank[arr[i]];
        inversions += ft.query(r - 1);
        ft.update(r, 1);
    }
    return inversions;
}

int main() {
    vector<int> arr = {40, 10, 30, 20};
    cout << "inversions = " << countInversions(arr) << endl;
    vector<int> other = {3, 1, 2, 3, 1};
    cout << "inversions = " << countInversions(other) << endl;
    return 0;
}

```

**java**

```java
import java.util.Arrays;
import java.util.HashMap;
import java.util.Map;

public class Main {
    static class FenwickTree {
        int n;
        int[] tree;

        FenwickTree(int size) {
            n = size;
            tree = new int[size + 1];
        }

        void update(int i, int delta) {
            for (; i <= n; i += i & (-i)) {
                tree[i] += delta;
            }
        }

        int query(int i) {
            int sum = 0;
            for (; i > 0; i -= i & (-i)) {
                sum += tree[i];
            }
            return sum;
        }
    }

    static long countInversions(int[] arr) {
        int[] vals = arr.clone();
        Arrays.sort(vals);
        int m = 0;
        for (int i = 0; i < vals.length; i++) {
            if (i == 0 || vals[i] != vals[i - 1]) {
                vals[m++] = vals[i];
            }
        }

        Map<Integer, Integer> rank = new HashMap<>();
        for (int i = 0; i < m; i++) {
            rank.put(vals[i], i + 1);
        }

        FenwickTree ft = new FenwickTree(m);
        long inversions = 0;
        for (int i = arr.length - 1; i >= 0; i--) {
            int r = rank.get(arr[i]);
            inversions += ft.query(r - 1);
            ft.update(r, 1);
        }
        return inversions;
    }

    public static void main(String[] args) {
        int[] arr = {40, 10, 30, 20};
        System.out.println("inversions = " + countInversions(arr));
        int[] other = {3, 1, 2, 3, 1};
        System.out.println("inversions = " + countInversions(other));
    }
}

```

**python**

```python
class FenwickTree:
    def __init__(self, size):
        self.n = size
        self.tree = [0] * (size + 1)

    def update(self, i, delta):
        while i <= self.n:
            self.tree[i] += delta
            i += i & (-i)

    def query(self, i):
        total = 0
        while i > 0:
            total += self.tree[i]
            i -= i & (-i)
        return total


def count_inversions(arr):
    vals = sorted(set(arr))
    rank = {v: i + 1 for i, v in enumerate(vals)}

    ft = FenwickTree(len(vals))
    inversions = 0
    for i in range(len(arr) - 1, -1, -1):
        r = rank[arr[i]]
        inversions += ft.query(r - 1)
        ft.update(r, 1)
    return inversions


if __name__ == "__main__":
    arr = [40, 10, 30, 20]
    print("inversions =", count_inversions(arr))
    other = [3, 1, 2, 3, 1]
    print("inversions =", count_inversions(other))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class FenwickTree
{
    public int n;
    public int[] tree;

    public FenwickTree(int size)
    {
        n = size;
        tree = new int[size + 1];
    }

    public void Update(int i, int delta)
    {
        for (; i <= n; i += i & (-i))
        {
            tree[i] += delta;
        }
    }

    public int Query(int i)
    {
        int sum = 0;
        for (; i > 0; i -= i & (-i))
        {
            sum += tree[i];
        }
        return sum;
    }
}

class Program
{
    static long CountInversions(int[] arr)
    {
        int[] vals = arr.Distinct().OrderBy(v => v).ToArray();

        Dictionary<int, int> rank = new Dictionary<int, int>();
        for (int i = 0; i < vals.Length; i++)
        {
            rank[vals[i]] = i + 1;
        }

        FenwickTree ft = new FenwickTree(vals.Length);
        long inversions = 0;
        for (int i = arr.Length - 1; i >= 0; i--)
        {
            int r = rank[arr[i]];
            inversions += ft.Query(r - 1);
            ft.Update(r, 1);
        }
        return inversions;
    }

    static void Main()
    {
        int[] arr = { 40, 10, 30, 20 };
        Console.WriteLine("inversions = " + CountInversions(arr));
        int[] other = { 3, 1, 2, 3, 1 };
        Console.WriteLine("inversions = " + CountInversions(other));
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

type FenwickTree struct {
	n    int
	tree []int
}

func newFenwickTree(size int) *FenwickTree {
	return &FenwickTree{n: size, tree: make([]int, size+1)}
}

func (ft *FenwickTree) update(i int, delta int) {
	for ; i <= ft.n; i += i & (-i) {
		ft.tree[i] += delta
	}
}

func (ft *FenwickTree) query(i int) int {
	sum := 0
	for ; i > 0; i -= i & (-i) {
		sum += ft.tree[i]
	}
	return sum
}

func countInversions(arr []int) int64 {
	vals := append([]int{}, arr...)
	sort.Ints(vals)
	m := 0
	for i := 0; i < len(vals); i++ {
		if i == 0 || vals[i] != vals[i-1] {
			vals[m] = vals[i]
			m++
		}
	}
	vals = vals[:m]

	rank := make(map[int]int)
	for i, v := range vals {
		rank[v] = i + 1
	}

	ft := newFenwickTree(m)
	var inversions int64
	for i := len(arr) - 1; i >= 0; i-- {
		r := rank[arr[i]]
		inversions += int64(ft.query(r - 1))
		ft.update(r, 1)
	}
	return inversions
}

func main() {
	arr := []int{40, 10, 30, 20}
	fmt.Println("inversions =", countInversions(arr))
	other := []int{3, 1, 2, 3, 1}
	fmt.Println("inversions =", countInversions(other))
}

```

## 9. Time and Space Complexity

Both walks visit at most log₂ n + 1 cells. A query loses one set bit per step. An update at least doubles its lowest set bit per step.

| Operation | Time | Space | Why |
|---|---|---|---|
| update(i, delta) | O(log n) | O(1) | lowbit at least doubles each step |
| query(i) | O(log n) | O(1) | one set bit removed each step |
| rangeQuery(l, r) | O(log n) | O(1) | two queries |
| build with n updates | O(n log n) | O(n) | n updates of O(log n) each |
| countInversions | O(n log n) | O(n) | sorting plus n queries and n updates |

The tree itself is n + 1 integers, so space is O(n). Each operation needs only a loop variable and a running sum.

A faster O(n) build exists. Copy arr into tree, then for i = 1 to n add `tree[i]` into `tree[i + lowbit(i)]` when that index is at most n. It gives the same 3 5 5 11 4 10 2 30, but the simple build is enough for most interviews.

### Compared With Other Structures

| Operation | Prefix sum array | Fenwick tree | Segment tree |
|---|---|---|---|
| Build | O(n) | O(n log n) or O(n) | O(n) |
| Point update | O(n) | O(log n) | O(log n) |
| Range sum | O(1) | O(log n) | O(log n) |
| Range min or max | not supported | not supported | O(log n) |
| Space | O(n) | O(n), n + 1 cells | O(n), up to 4n cells |

## 10. Common Mistakes

These are the bugs beginners hit most often with Fenwick trees.

- **Using index 0.** lowbit(0) is 0, so `i += i & (-i)` never moves and the update loops forever. Fix: keep the tree 1 indexed and shift input indices by one in `build`.
- **Passing the new value instead of the change.** To set `arr[5]` from 4 to 7 you pass 3, not 7. Fix: keep a copy of the array and pass `newValue - arr[i]`. Then store the new value in the copy.
- **Off by one in range sums.** Writing `query(r) - query(l)` leaves out `arr[l]`. Fix: subtract `query(l - 1)`.
- **Reading tree[i] as arr[i].** In our example `tree[6]` is 10, not 6. Fix: get one value with `rangeQuery(i, i)` or keep the original array.
- **Using it for range min or max.** A range sum works because one prefix can be subtracted from another. A minimum cannot be undone like that. Fix: use a segment tree for range min or max.
- **Overflow.** Sums of many big values can pass about 2 billion. Fix: use `long long`, `long` or `int64` for the tree and the sums.

## 11. When To Use It

Look for these signals in the problem statement.

- Values change and range sums are asked again and again on the same array.
- Both updates and queries can number 10⁵ or more, so O(n) per operation is too slow.
- The question counts how many smaller or larger values come before or after each element.
- The operation can be undone like sum, count or XOR. For min or max a segment tree fits better.

![Decision: if values do not change between queries use a plain prefix sum array. If they change and the operation is sum, count or XOR use a Fenwick tree. For min or max use a segment tree](images/fenwick-tree-introduction/12-when-to-use-bb628d3f.png)

*First ask if values change, then ask what is being combined.*

### Classic Problems

- Range Sum Query Mutable, LeetCode 307 (point update and range sum)
- Count of Smaller Numbers After Self, LeetCode 315 (ranks as indices, like inversions)
- Reverse Pairs, LeetCode 493 (counting pairs over compressed values)
- Count of Range Sum, LeetCode 327 (a tree over compressed prefix sums)
- Range Sum Query 2D Mutable, LeetCode 308 (2D Fenwick tree)

## 12. Key Takeaways

- A Fenwick tree or Binary Indexed Tree gives a point update and a prefix sum in O(log n) each. It uses one array of n + 1 cells.
- `lowbit(i) = i & (-i)` is the lowest set bit of i. `tree[i]` holds the sum of the lowbit(i) values that end at i.
- Query moves left with `i -= lowbit(i)` and adds blocks. Update moves up with `i += lowbit(i)` and fixes every block that contains i.
- A range sum is `query(r) - query(l - 1)`. In our example it gives 26 − 5 = 21 for indices 3 to 7.
- Keep it 1 indexed and always pass a delta to update. Use it for sum, count and XOR, and a segment tree for min or max.
- With ranks as indices it counts inversions and smaller elements in O(n log n).
