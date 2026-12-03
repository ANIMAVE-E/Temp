# Introduction to Sparse Table

> Learn how a Sparse Table trades update support for genuinely O(1) range queries on idempotent operations like min, max, and gcd over a static array

Source: https://algorithmxlr8.io/dsa-topic/sparse-table-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/sparse-table-introduction-99c3047d7094b19b8be4.mp4)

[![Video lesson](images/sparse-table-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/sparse-table-introduction-99c3047d7094b19b8be4.mp4)

## Introduction

A **Sparse Table** is a data structure that answers **range queries** on an array that never changes. A range query asks for one answer, such as the minimum, over all cells from index `l` to index `r`.

Think of a cricket scorer who writes down the lowest score in every block of 1, 2, 4 and 8 matches before anyone asks. When someone asks for the lowest score from match 3 to match 9, she does not reread 7 scorecards. She picks two blocks of 4 that she has already written down, matches 3 to 6 and matches 6 to 9. Then she takes the smaller number.

Contest and interview problems often ask thousands of minimum or maximum queries on a fixed array. A Sparse Table spends **O(n log n)** once on the build. After that it answers every query in **O(1)**, however wide the range is. It is also the engine behind O(1) lowest common ancestor queries on trees.

By the end of this doc you will be able to build a Sparse Table by hand and answer any range minimum query with just two lookups.

![Array 5, 2, 6, 1, 8, 4 with the query range from index 1 to 5 highlighted and its minimum 1 at index 3](images/sparse-table-introduction/01-overview-e12de42d.png)

*The query [1, 5] asks for the smallest of 2, 6, 1, 8, 4, which is 1.*

## 1. The Problem It Solves

We will use one example for the whole doc. Take `arr = [5, 2, 6, 1, 8, 4]` and answer many questions like this one: what is the **minimum** of `arr[l]` to `arr[r]`? This is called a **Range Minimum Query** or **RMQ**.

We write a range as [l, r]. Both ends are included. So [1, 5] means the values 2, 6, 1, 8 and 4.

### The Naive Way

Scan every cell from `l` to `r` and keep the smallest value seen.

| Query | Cells scanned | Minimum |
|---|---|---|
| [1, 5] | 2, 6, 1, 8, 4 | 1 |
| [0, 2] | 5, 2, 6 | 2 |
| [0, 5] | 5, 2, 6, 1, 8, 4 | 1 |

![Three queries, each scanned from scratch. 1, 5 scans 5 cells, 0, 2 scans 3 cells and 0, 5 scans 6 cells](images/sparse-table-introduction/02-naive-237e9c31.png)

*The naive way scans the range again for every query.*

### Why the Naive Way Is Slow

One query can scan up to n cells. So q queries cost **O(n × q)**. With n = 100,000 and q = 100,000, that is up to 10 billion steps.

The other extreme is to store the answer for every possible range. Then each query is O(1). But there are n(n + 1) / 2 ranges, so the build takes O(n²) time and memory. For n = 100,000 that is about 5 billion stored values.

A Sparse Table sits in between. It needs **O(n log n)** memory and answers each query in **O(1)**.

## 2. The Core Idea

Do not store every range. Store only the ranges whose length is a **power of two**: 1, 2, 4, 8 and so on. Here 2^k means 2 to the power k. For every start index and every such length, keep the minimum of that block.

Any range can then be covered by two stored blocks of the same length. Take the largest power of two that fits inside the range. Put one block at the left end and one block at the right end.

Take [1, 5]. Its length is 5 and the largest power of two that fits is 4. The block [1, 4] starts at `l` and the block [2, 5] ends at `r`. Both have minimum 1, so the answer is min(1, 1) = 1.

![Query 1, 5 of length 5 is covered by two blocks of length 4. They are 1, 4 and 2, 5. Each has minimum 1, so the answer is 1](images/sparse-table-introduction/03-core-idea-00ee48e4.png)

*Two stored blocks of length 4 cover the whole query.*

> 💡 **Answer = combine(the block of length 2^k that starts at l, the block of length 2^k that ends at r)**, where 2^k is the largest power of two that is ≤ the range length.

Why do two blocks always cover the whole range? Since 2^k is the largest power of two that fits, 2 × 2^k is bigger than the length. So the two blocks together are longer than the range. They meet or overlap in the middle and leave no gap.

The two blocks often share cells. Here cells 2, 3 and 4 are in both. For the minimum this is harmless. Seeing a value twice does not change the smallest value. The next section shows exactly when this overlap is safe.

## 3. Why Idempotence Matters

An operation is **idempotent** when combining a value with itself gives back the same value. For such an operation, counting a cell twice does no harm.

- `min(a, a) = a` is idempotent
- `max(a, a) = a` is idempotent
- `gcd(a, a) = a` is idempotent
- `a AND a = a` and `a OR a = a` are both idempotent
- `a + a = 2a` is not idempotent

Take `[4, 2, 7, 1, 5, 3]` and two ranges that overlap. The range [1, 4] holds 2, 7, 1, 5 and the range [3, 5] holds 1, 5, 3. Together they cover [1, 5]. Cells 3 and 4 are in both.

![Array 4, 2, 7, 1, 5, 3. Cells 1 and 2 are only in the left range. Cells 3 and 4 are in both ranges. Cell 5 is only in the right range](images/sparse-table-introduction/04-overlap-94c98c04.png)

*The ranges [1, 4] and [3, 5] share cells 3 and 4.*

| Operation | Left [1, 4] | Right [3, 5] | Combined | True answer for [1, 5] |
|---|---|---|---|---|
| min | 1 | 1 | min(1, 1) = 1 | 1, correct |
| max | 7 | 5 | max(7, 5) = 7 | 7, correct |
| sum | 15 | 9 | 15 + 9 = 24 | 18, **wrong** |

![Cells 3 and 4 are in both ranges. Combining with min gives 1, which is correct. Combining with sum gives 24, but the true sum is 18](images/sparse-table-introduction/05-min-vs-sum-ccd5cd3a.png)

*Min ignores the double count, but sum adds 1 and 5 twice.*

The sum is 6 too big because the shared values 1 and 5 were added twice: 18 + 1 + 5 = 24.

> 💡 The O(1) query works only for idempotent operations like **min, max and gcd**. Bitwise AND and bitwise OR work too, but sum does not.

> **Note:** For range sums on a fixed array, use a **prefix sum** array instead. It answers each sum query in O(1) with only O(n) memory.

## 4. Building the Table

Call the table `sparse`. The cell `sparse[k][i]` holds the minimum of the block that starts at index `i` and has length 2^k. It covers indices `i` to `i + 2^k − 1`.

Each value of k is called a **level**. Level 0 holds blocks of length 1. Level 1 holds blocks of length 2 and level 2 holds blocks of length 4.

### The Rule for Each Level

Level 0 is the array itself: `sparse[0][i] = arr[i]`.

A block of length 2^k is two blocks of length 2^(k − 1) placed side by side. So its minimum is the smaller of the two half minimums. Both halves are already stored in level k − 1.

> 💡 `sparse[k][i] = min(sparse[k − 1][i], sparse[k − 1][i + 2^(k − 1)])`

For example, `sparse[2][1]` covers [1, 4]. Its left half is `sparse[1][1]`, which covers [1, 2] and holds min(2, 6) = 2. Its right half is `sparse[1][3]`, which covers [3, 4] and holds min(1, 8) = 1. So `sparse[2][1]` = min(2, 1) = 1.

![sparse21 = 1 covering 1, 4 is built from sparse11 = 2 covering 1, 2 and sparse13 = 1 covering 3, 4](images/sparse-table-introduction/06-recurrence-149f26df.png)

*Each block is built from its two halves one level below.*

Build the levels in the order k = 0, 1, 2 and so on. Then both halves are always ready before they are needed.

### How Many Levels and Cells

**floor(log2 x)** means the largest k with 2^k ≤ x. For example, floor(log2 6) = 2 because 4 ≤ 6 < 8.

A block must fit inside the array, so 2^k ≤ n. That gives floor(log2 n) + 1 levels. For n = 6 there are 3 levels: k = 0, 1 and 2.

At level k a block can start at any `i` from 0 to n − 2^k. So that level has n − 2^k + 1 cells. No level has more than n cells, so the whole table has **O(n log n)** cells. Each cell costs a single min.

## 5. Answering a Query

For a query [l, r], let `len = r − l + 1` be the number of cells in the range. Then follow these four steps.

- Find k, the largest value with 2^k ≤ `len`.
- The left block is `sparse[k][l]`. It covers `l` to `l + 2^k − 1`.
- The right block is `sparse[k][r − 2^k + 1]`. It ends exactly at `r`.
- The answer is the min of the two blocks.

![A query l, r first computes len and k. It then reads the left block sparsekl and the right block sparsekr − 2^k + 1 and returns the smaller of the two](images/sparse-table-introduction/07-query-steps-17fb2e72.png)

*Every query takes the same four steps, whatever its length.*

Two lookups and one min take constant time. So every query is **O(1)**, whether it covers 2 cells or 2 million.

### The Log Table

To find k quickly, precompute an array `lg` where `lg[x]` = floor(log2 x). Start with `lg[1] = 0` and use `lg[x] = lg[x / 2] + 1` with integer division. Halving x removes exactly one power of two.

| x | lg[x] | Largest power of two ≤ x |
|---|---|---|
| 1 | 0 | 1 |
| 2 | 1 | 2 |
| 3 | 1 | 2 |
| 4 | 2 | 4 |
| 5 | 2 | 4 |
| 6 | 2 | 4 |

Bit tricks give the same value without a table: `__lg(x)` in C++, `31 - Integer.numberOfLeadingZeros(x)` in Java, `x.bit_length() - 1` in Python, `BitOperations.Log2((uint)x)` in C# and `bits.Len(uint(x)) - 1` in Go.

> **Note:** Do not use floating point `log2` to find k. It is slower and its rounding can go wrong. The integer table is always exact.

## 6. Step by Step Example

Let us build the table for `arr = [5, 2, 6, 1, 8, 4]` with n = 6 and then answer two queries. Since `lg[6] = 2`, there are 3 levels.

### Build Level 0

Copy the array: `sparse[0] = [5, 2, 6, 1, 8, 4]`. Each cell is a block of length 1.

### Build Level 1

Blocks of length 2 start at i = 0 to 4. Each one is `min(sparse[0][i], sparse[0][i + 1])`.

| i | Covers | Calculation | sparse[1][i] |
|---|---|---|---|
| 0 | [0, 1] | min(5, 2) | 2 |
| 1 | [1, 2] | min(2, 6) | 2 |
| 2 | [2, 3] | min(6, 1) | 1 |
| 3 | [3, 4] | min(1, 8) | 1 |
| 4 | [4, 5] | min(8, 4) | 4 |

### Build Level 2

Blocks of length 4 start at i = 0 to 2. Each one is `min(sparse[1][i], sparse[1][i + 2])`.

| i | Covers | Calculation | sparse[2][i] |
|---|---|---|---|
| 0 | [0, 3] | min(2, 1) | 1 |
| 1 | [1, 4] | min(2, 1) | 1 |
| 2 | [2, 5] | min(1, 4) | 1 |

Level 3 would need blocks of length 8. They do not fit in 6 cells, so the build stops here.

![Level 0 holds 5, 2, 6, 1, 8, 4. Level 1 holds 2, 2, 1, 1, 4. Level 2 holds 1, 1, 1. That makes 14 cells in total](images/sparse-table-introduction/08-table-levels-8b21d728.png)

*The finished table has 3 levels and 6 + 5 + 3 = 14 cells.*

### Query 1 to 5

`len` = 5 − 1 + 1 = 5 and k = `lg[5]` = 2. So both blocks have length 4.

The left block is `sparse[2][1]`, which covers [1, 4] and holds 1. The right block starts at 5 − 4 + 1 = 2. So it is `sparse[2][2]`, which covers [2, 5] and holds 1. The answer is min(1, 1) = **1**.

![Query 1, 5. Cell 1 is only in the left block. Cells 2, 3 and 4 are in both blocks. Cell 5 is only in the right block. The answer is min(1, 1) = 1](images/sparse-table-introduction/09-query-1-5-a0e2c222.png)

*The blocks share cells 2, 3 and 4, which include the minimum 1. The answer is still 1.*

### Query 0 to 2

`len` = 2 − 0 + 1 = 3 and k = `lg[3]` = 1. So both blocks have length 2.

The left block is `sparse[1][0]`, which covers [0, 1] and holds 2. The right block starts at 2 − 2 + 1 = 1. So it is `sparse[1][1]`, which covers [1, 2] and holds 2. The answer is min(2, 2) = **2**. A direct check agrees: min(5, 2, 6) = 2.

![Query 0, 2. Cell 0 is only in the left block. Cell 1 is in both blocks. Cell 2 is only in the right block. The answer is min(2, 2) = 2](images/sparse-table-introduction/10-query-0-2-6aa67415.png)

*The blocks [0, 1] and [1, 2] share cell 1, and the answer is 2.*

| Query | len | k | Left block | Right block | Answer |
|---|---|---|---|---|---|
| [1, 5] | 5 | 2 | sparse[2][1] = 1 | sparse[2][2] = 1 | 1 |
| [0, 2] | 3 | 1 | sparse[1][0] = 2 | sparse[1][1] = 2 | 2 |
| [4, 5] | 2 | 1 | sparse[1][4] = 4 | sparse[1][4] = 4 | 4 |

For [4, 5] the length 2 is itself a power of two, so both blocks are the same cell. That is fine. The answer is min(4, 4) = 4.

Every query used exactly two lookups and one min, whether it covered 2 cells or 5.

## 7. Code Implementation

`SparseTable` builds the minimum table once from the array. `query(l, r)` returns the minimum of `arr[l]` to `arr[r]`, both included, in O(1). It assumes the array is not empty and 0 ≤ l ≤ r < n.

C# and Go name the method `Query`. Go builds the table with `NewSparseTable`. The Go code uses the built in `min`, which needs Go 1.21 or newer.

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

class SparseTable {
    vector<vector<int>> sparse;
    vector<int> lg;

public:
    SparseTable(const vector<int>& arr) {
        int n = arr.size();
        lg.assign(n + 1, 0);
        for (int i = 2; i <= n; i++) {
            lg[i] = lg[i / 2] + 1;
        }
        int levels = lg[n] + 1;
        sparse.assign(levels, vector<int>(n));
        sparse[0] = arr;
        for (int k = 1; k < levels; k++) {
            int half = 1 << (k - 1);
            for (int i = 0; i + (1 << k) <= n; i++) {
                sparse[k][i] = min(sparse[k - 1][i], sparse[k - 1][i + half]);
            }
        }
    }

    int query(int l, int r) {
        int k = lg[r - l + 1];
        return min(sparse[k][l], sparse[k][r - (1 << k) + 1]);
    }
};

int main() {
    vector<int> arr = {5, 2, 6, 1, 8, 4};
    SparseTable st(arr);
    cout << "query(1, 5) = " << st.query(1, 5) << endl;
    cout << "query(0, 2) = " << st.query(0, 2) << endl;
    cout << "query(4, 5) = " << st.query(4, 5) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] arr = {5, 2, 6, 1, 8, 4};
        SparseTable st = new SparseTable(arr);
        System.out.println("query(1, 5) = " + st.query(1, 5));
        System.out.println("query(0, 2) = " + st.query(0, 2));
        System.out.println("query(4, 5) = " + st.query(4, 5));
    }
}

class SparseTable {
    private int[][] sparse;
    private int[] lg;

    SparseTable(int[] arr) {
        int n = arr.length;
        lg = new int[n + 1];
        for (int i = 2; i <= n; i++) {
            lg[i] = lg[i / 2] + 1;
        }
        int levels = lg[n] + 1;
        sparse = new int[levels][n];
        sparse[0] = arr.clone();
        for (int k = 1; k < levels; k++) {
            int half = 1 << (k - 1);
            for (int i = 0; i + (1 << k) <= n; i++) {
                sparse[k][i] = Math.min(sparse[k - 1][i], sparse[k - 1][i + half]);
            }
        }
    }

    int query(int l, int r) {
        int k = lg[r - l + 1];
        return Math.min(sparse[k][l], sparse[k][r - (1 << k) + 1]);
    }
}

```

**python**

```python
class SparseTable:
    def __init__(self, arr):
        n = len(arr)
        self.lg = [0] * (n + 1)
        for i in range(2, n + 1):
            self.lg[i] = self.lg[i // 2] + 1
        levels = self.lg[n] + 1
        self.sparse = [[0] * n for _ in range(levels)]
        self.sparse[0] = list(arr)
        for k in range(1, levels):
            half = 1 << (k - 1)
            for i in range(n - (1 << k) + 1):
                self.sparse[k][i] = min(self.sparse[k - 1][i], self.sparse[k - 1][i + half])

    def query(self, l, r):
        k = self.lg[r - l + 1]
        return min(self.sparse[k][l], self.sparse[k][r - (1 << k) + 1])


if __name__ == "__main__":
    arr = [5, 2, 6, 1, 8, 4]
    st = SparseTable(arr)
    print("query(1, 5) =", st.query(1, 5))
    print("query(0, 2) =", st.query(0, 2))
    print("query(4, 5) =", st.query(4, 5))
```

**csharp**

```csharp
using System;

class SparseTable
{
    private int[][] sparse;
    private int[] lg;

    public SparseTable(int[] arr)
    {
        int n = arr.Length;
        lg = new int[n + 1];
        for (int i = 2; i <= n; i++)
        {
            lg[i] = lg[i / 2] + 1;
        }
        int levels = lg[n] + 1;
        sparse = new int[levels][];
        sparse[0] = (int[])arr.Clone();
        for (int k = 1; k < levels; k++)
        {
            sparse[k] = new int[n];
            int half = 1 << (k - 1);
            for (int i = 0; i + (1 << k) <= n; i++)
            {
                sparse[k][i] = Math.Min(sparse[k - 1][i], sparse[k - 1][i + half]);
            }
        }
    }

    public int Query(int l, int r)
    {
        int k = lg[r - l + 1];
        return Math.Min(sparse[k][l], sparse[k][r - (1 << k) + 1]);
    }
}

class Program
{
    static void Main()
    {
        int[] arr = { 5, 2, 6, 1, 8, 4 };
        SparseTable st = new SparseTable(arr);
        Console.WriteLine("query(1, 5) = " + st.Query(1, 5));
        Console.WriteLine("query(0, 2) = " + st.Query(0, 2));
        Console.WriteLine("query(4, 5) = " + st.Query(4, 5));
    }
}
```

**go**

```go
package main

import "fmt"

type SparseTable struct {
	sparse [][]int
	lg     []int
}

func NewSparseTable(arr []int) *SparseTable {
	n := len(arr)
	lg := make([]int, n+1)
	for i := 2; i <= n; i++ {
		lg[i] = lg[i/2] + 1
	}
	levels := lg[n] + 1
	sparse := make([][]int, levels)
	sparse[0] = append([]int(nil), arr...)
	for k := 1; k < levels; k++ {
		sparse[k] = make([]int, n)
		half := 1 << (k - 1)
		for i := 0; i+(1<<k) <= n; i++ {
			sparse[k][i] = min(sparse[k-1][i], sparse[k-1][i+half])
		}
	}
	return &SparseTable{sparse: sparse, lg: lg}
}

func (st *SparseTable) Query(l, r int) int {
	k := st.lg[r-l+1]
	return min(st.sparse[k][l], st.sparse[k][r-(1<<k)+1])
}

func main() {
	arr := []int{5, 2, 6, 1, 8, 4}
	st := NewSparseTable(arr)
	fmt.Println("query(1, 5) =", st.Query(1, 5))
	fmt.Println("query(0, 2) =", st.Query(0, 2))
	fmt.Println("query(4, 5) =", st.Query(4, 5))
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

```

- The first loop fills `lg` with `lg[i] = lg[i / 2] + 1`, so `lg[x]` is floor(log2 x).
- `levels = lg[n] + 1` is the number of levels: 3 for n = 6.
- Level 0 is a copy of the array. It has a block of length 1 at every index.
- `1 << k` is 2^k computed with a bit shift. `half = 1 << (k - 1)` is the length of each half.
- The inner loop runs while `i + (1 << k) ≤ n`, so every block fits inside the array.
- `query` reads k from `lg`. It combines the block at `l` with the block that ends at `r`. That second block starts at `r - (1 << k) + 1`.
- `main` builds the table for `arr = [5, 2, 6, 1, 8, 4]` and prints `query(1, 5) = 1`, `query(0, 2) = 2` and `query(4, 5) = 4`. These match the dry run.

## 8. Variations

The table and the query stay the same. Only the combine function changes. For the two block query it must be idempotent.

### Range Maximum and Range GCD

Replace every `min` with `max` to get a **Range Maximum Query**. On `[5, 2, 6, 1, 8, 4]` level 2 becomes 6, 8, 8. The query [1, 5] then returns max(8, 8) = 8.

Replace it with gcd to get range gcd queries. Since gcd(a, a) = a, the overlap is still safe.

| Operation | Combine | Idempotent | O(1) query |
|---|---|---|---|
| min | min(a, b) | yes | yes |
| max | max(a, b) | yes | yes |
| gcd | gcd(a, b) | yes | yes |
| bitwise AND, OR | a AND b, a OR b | yes | yes |
| sum | a + b | no | no, use prefix sums |
| product | a × b | no | no |

### Sum With Blocks That Do Not Overlap

A Sparse Table can still answer sums if the blocks never overlap. Split the length into powers of two using its binary form and add one block per power. For [1, 5] the length is 5 = 4 + 1. So the answer is the block [1, 4] plus the block [5, 5].

That takes O(log n) per query. For sums alone, prefix sums are simpler and faster.

### Lowest common ancestor

The **lowest common ancestor** (LCA) of two tree nodes is the deepest node that has both of them in its subtree. An **Euler tour** walks the tree and writes down a node every time the walk passes it.

The LCA of u and v is the node with the smallest depth between their first visits in that tour. A Sparse Table over the depths answers each LCA query in O(1) after O(n log n) preprocessing.

## 9. Time and Space Complexity

Let n be the array length and q the number of queries.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive scan | O(n) per query | O(1) | Reads every cell in [l, r] |
| Store every range | O(n²) build, O(1) query | O(n²) | n(n + 1) / 2 ranges |
| Sparse Table build | O(n log n) | O(n log n) | log n + 1 levels of at most n cells, one min per cell |
| Sparse Table query | O(1) | O(1) | Two lookups and one min |
| Change one value | O(n log n) | O(n log n) | The whole table must be rebuilt |

You pay for the build only once. After that, q queries cost O(q) in total. So the whole run is **O(n log n + q)** instead of O(n × q).

Memory is the real price. For n = 1,000,000 there are 20 levels. The code above allocates 20 rows of n ints, which is 20 million ints or about 80 MB.

Here is how it compares with the other range query structures.

| Structure | Build | Query | Update | Best for |
|---|---|---|---|---|
| Sparse Table | O(n log n) | O(1) | Not supported | Fixed array, min, max, gcd |
| Segment Tree | O(n) | O(log n) | O(log n) | Changing array, min, max, sum |
| Fenwick Tree | O(n) | O(log n) | O(log n) | Changing array, prefix sums |

## 10. Common Mistakes

These are the bugs beginners hit most often with Sparse Tables.

- **Using it for sum.** The two blocks overlap, so shared cells are added twice. In the example that gave 24 instead of 18. Fix: use prefix sums, or use blocks that do not overlap in O(log n).
- **Changing the array after the build.** The table is not updated, so later answers are stale. Fix: rebuild the table, or use a segment tree when values change.
- **Wrong start for the right block.** Writing `sparse[k][r - (1 << k)]` or `sparse[k][r]` is a common slip. Fix: the right block must end at r, so it starts at r − 2^k + 1. Check it by hand. For [1, 5] it is 5 − 4 + 1 = 2.
- **Wrong k.** A k that is too small leaves a gap between the two blocks. A k that is too large reads past the range. Fix: k must be the largest value with 2^k ≤ len, so read it from the integer `lg` table.
- **Shift precedence.** The expression `1 << k + 1` means `1 << (k + 1)` in C++, Java, C# and Python. The + binds tighter than the shift. Fix: always write `(1 << k)` in brackets.

## 11. When To Use It

Look for these signals in the problem statement.

- The array is **fixed**: no updates between queries.
- There are **many range queries**, often 100,000 or more.
- The operation is **min or max**, or another idempotent one like gcd, AND or OR.
- Each query must be very fast, for example because it runs inside another loop or a binary search.

![Decision chart. If the array changes, use a segment tree or Fenwick tree. If it is fixed and the operation is sum, use prefix sums. If the operation is idempotent, use a Sparse Table](images/sparse-table-introduction/11-when-to-use-1a7a4829.png)

*First check that the array is fixed, then that the operation is idempotent.*

### Classic Problems

- Range Minimum Query on a fixed array (the example above)
- Lowest Common Ancestor with an Euler tour and RMQ
- Longest Continuous Subarray With Absolute Diff Less Than or Equal to Limit, LeetCode 1438 (two pointers with O(1) range max and min)
- Sliding Window Maximum, LeetCode 239 (the array is fixed, so a max table answers each window in O(1), though a monotonic deque does it in O(n) total)
- Range Sum Query Immutable (LeetCode 303) is the counter example. The array is fixed but the operation is sum, so prefix sums win

## 12. Key Takeaways

- A Sparse Table answers range queries on a fixed array in O(1) after an O(n log n) build.
- `sparse[k][i]` holds the answer for the block of length 2^k that starts at i, built from its two halves one level below.
- A query [l, r] uses k = `lg[r − l + 1]` and combines `sparse[k][l]` with `sparse[k][r − 2^k + 1]`.
- The two blocks may overlap, so the operation must be idempotent. Min, max and gcd work. So do AND and OR, but sum does not.
- It needs O(n log n) memory and has no update. Changing one value means a full rebuild.
- Use it for many min or max queries on a static array. Use prefix sums for sums and a segment tree when values change.
