# Introduction to Sparse Table Range Minimum Query (RMQ)

*Sparse Table › Range Minimum Query (RMQ)*

> Learn why minimum is idempotent, unlocking a truly O(1) sparse table query using two overlapping power of 2 windows, and why sparse tables only suit static arrays

Source: https://algorithmxlr8.io/dsa-topic/sparse-table-range-minimum-query-rmq

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/sparse-table-range-minimum-query-rmq-8d906bea9af5eca9c058.mp4)

[![Video lesson](images/sparse-table-range-minimum-query-rmq/video-poster.webp)](https://media.algorithmxlr8.io/dsa/sparse-table-range-minimum-query-rmq-8d906bea9af5eca9c058.mp4)

## Introduction

A **sparse table** is a table of precomputed answers. After a one time build it finds the smallest value between any two positions of an array in **O(1)** time. This question is called a **Range Minimum Query (RMQ)**.

Think of a teacher getting ready for results day. She writes down the lowest mark in every block of 1, 2, 4 and 8 roll numbers. Now someone asks for the lowest mark from roll 2 to roll 7. She does not open every paper. She reads two of her notes and picks the smaller one.

RMQ shows up often in competitive programming. It is also at the heart of Lowest Common Ancestor on trees and of many suffix array problems. In interviews it is a classic talking point: when does a simple static table beat a segment tree?

By the end you will be able to build a sparse table by hand and code it to answer any range minimum in O(1).

![Array 5, 2, 8, 1, 9, 3, 7, 4 with the query range from index 1 to 6 highlighted and its minimum 1](images/sparse-table-range-minimum-query-rmq/01-overview-0659a457.png)

*A query asks for the smallest value from index l to index r. Here it is 1 for index 1 to 6.*

## 1. The Problem It Solves

We will use this array throughout the doc: `arr = [5, 2, 8, 1, 9, 3, 7, 4]`. So n = 8 and indices start at 0.

A **range** `[l, r]` means every cell from index `l` to index `r`, both included. A **query** asks: what is the smallest value in this range? We will get many queries on the same array, for example `[1, 6]` and `[5, 7]`.

### The Naive Way

The first idea is to scan the range for every query and keep the smallest value seen.

| Query | Cells scanned | Minimum |
|---|---|---|
| [1, 6] | 2, 8, 1, 9, 3, 7 | **1** |
| [5, 7] | 3, 7, 4 | **3** |
| [0, 7] | all 8 cells | **1** |

![Three queries each scanned from scratch: 6 cells, 3 cells and 8 cells. That is O(n × q) work in total](images/sparse-table-range-minimum-query-rmq/02-naive-60b694c5.png)

*The naive way starts again for every query.*

### Why the Naive Way Is Slow

One query can scan up to n cells, so it costs O(n). With q queries the total is **O(n × q)**. For n = 100,000 and q = 100,000 that is up to 10 billion steps.

The other extreme is to store the answer for every pair (l, r) in advance. There are n(n + 1)/2 pairs. For n = 100,000 that is about 5 billion, so the memory is O(n²). That is far too much. We want something in between: a little extra memory and very fast queries.

## 2. The Core Idea

Do not store every range. Store only ranges whose length is a **power of 2** (1, 2, 4, 8 and so on) and keep them for every start index. Each index then needs only about log n entries, so the whole table has about n log n values.

Now take any range. Say `[1, 6]`, which has length 6. Pick the largest power of 2 that fits inside it. Here that is 4. Place one window of length 4 at the left end (indices 1 to 4) and another at the right end (indices 3 to 6).

![Query 1 to 6 covered by window 1 to 4 and window 3 to 6. They overlap on indices 3 and 4. Both minimums are 1, so the answer is 1](images/sparse-table-range-minimum-query-rmq/03-core-idea-2c6b46cd.png)

*Two windows of length 4 cover the whole range 1 to 6 and overlap on 3 and 4.*

Together the two windows cover every cell of the range. Both minimums are already stored, so the answer is just the smaller of the two: min(1, 1) = 1.

> 💡 **Answer = min(window of length 2^k that starts at l, window of length 2^k that ends at r)**, where 2^k is the largest power of 2 that fits in the range.

Why do the two windows always cover the whole range? Because 2^k is the largest power of 2 that fits, the next power 2 × 2^k is longer than the range. Two windows of length 2^k add up to exactly 2 × 2^k. So when one sits at each end they meet or overlap and leave no gap.

Both windows also stay inside the range, because 2^k is never bigger than its length. The overlap is the only catch, and the next section shows why min does not mind it.

## 3. Why Minimum Is Special

In the range `[1, 6]` the cells at indices 3 and 4 belong to both windows. Their values are looked at twice. For minimum this changes nothing: seeing the value 1 twice still gives a minimum of 1.

An operation is **idempotent** when combining a value with itself gives the same value back: min(x, x) = x. Max, gcd, bitwise AND and bitwise OR are idempotent too. Sum is not, because x + x = 2x.

Try sum on the same windows. Window 1 to 4 has sum 2 + 8 + 1 + 9 = 20. Window 3 to 6 has sum 1 + 9 + 3 + 7 = 20. Adding them gives 40, but the true sum of 2, 8, 1, 9, 3, 7 is 30. The extra 10 is 1 + 9, the overlap counted twice.

![The overlap on indices 3 and 4 is counted twice. For min the answer 1 is still correct. For sum 20 + 20 = 40 is wrong because the true sum is 30](images/sparse-table-range-minimum-query-rmq/04-overlap-sum-f9dcad97.png)

*Counting the overlap twice is harmless for min and wrong for sum.*

So the O(1) two window trick needs an idempotent operation. The operation must also be **associative**. This means the grouping does not matter: min(a, min(b, c)) = min(min(a, b), c). Min has both properties. That is why RMQ is the classic use of a sparse table.

> **Note:** A sparse table can still answer sum. It splits the range into pieces that do not overlap, but that takes O(log n) per query. Prefix sums already answer range sum in O(1) with O(n) memory. So use them for sum instead.

## 4. Building the Table

The table has one row per start index `i` and one column per **level** `k`. The entry `table[i][k]` holds the minimum of the 2^k cells starting at index `i`. That is `arr[i]` to `arr[i + 2^k − 1]`.

Level 0 is easy. A window of length 1 is a single cell, so `table[i][0] = arr[i]`.

### The Doubling Rule

A window of length 2^k is exactly two windows of length 2^(k − 1) placed side by side. The left half starts at `i` and the right half starts at `i + 2^(k − 1)`. Both halves are on the level below, which is already filled.

So `table[i][k] = min(table[i][k − 1], table[i + 2^(k − 1)][k − 1])`. Each entry costs one comparison.

![table12 covers indices 1 to 4. It is the min of table11 = 2 for indices 1 to 2 and table31 = 1 for indices 3 to 4. So it is 1](images/sparse-table-range-minimum-query-rmq/05-recurrence-cf18fd1b.png)

*A window of length 4 is the min of its two halves of length 2.*

For example, `table[1][2]` covers indices 1 to 4. Its left half `table[1][1]` covers 2, 8 and holds 2. Its right half `table[3][1]` covers 1, 9 and holds 1. So `table[1][2] = min(2, 1) = 1`.

A window must fit inside the array, so level k only has starts with `i + 2^k ≤ n`. That gives n − 2^k + 1 entries. For n = 8 the levels have 8, 7, 5 and 1 entries. The top level is the largest k with 2^k ≤ n, which is 3 for n = 8.

### The Log Table

Both building and querying need the largest k with 2^k ≤ x. This is **floor(log2 x)**. We store it for every x from 1 to n in an array called `logTable`.

Start with `logTable[1] = 0`. Then `logTable[x] = logTable[x / 2] + 1` with integer division. Halving x removes exactly one factor of 2.

| x | x / 2 | logTable[x] | Largest 2^k ≤ x |
|---|---|---|---|
| 1 | start | 0 | 1 |
| 2 | 1 | 0 + 1 = 1 | 2 |
| 3 | 1 | 0 + 1 = 1 | 2 |
| 4 | 2 | 1 + 1 = 2 | 4 |
| 5 | 2 | 1 + 1 = 2 | 4 |
| 6 | 3 | 1 + 1 = 2 | 4 |
| 7 | 3 | 1 + 1 = 2 | 4 |
| 8 | 4 | 2 + 1 = 3 | 8 |

Why not call the math function `log2()`? It works with floating point numbers. These can round a value like 2.9999999 down to the wrong level. The integer table is exact and costs only O(n) to build.

## 5. Answering a Query

With the table and `logTable` ready, a query `[l, r]` takes four short steps.

- Find the length: `len = r − l + 1`. The + 1 is there because both ends count.
- Find the level: `k = logTable[len]`. Now 2^k is the largest power of 2 that fits.
- The first window starts at `l`. Its minimum is `table[l][k]`.
- The second window ends at `r`, so it starts at `r − 2^k + 1`. Its minimum is `table[r − 2^k + 1][k]`. The answer is the smaller of the two.

![For l = 1 and r = 6 the length is 6. logTable6 gives k = 2 and window length 4. Then min(table12, table32) = 1](images/sparse-table-range-minimum-query-rmq/06-query-steps-f818e741.png)

*len → k → two lookups → answer.*

Why `r − 2^k + 1`? A window of length 2^k that ends at r starts 2^k − 1 cells earlier. For r = 6 and 2^k = 4 that is 6 − 4 + 1 = 3. The window 3 to 6 has exactly 4 cells.

There is no loop and no recursion. A query is just two table lookups and one comparison. That is why every query costs **O(1)**.

> **Note:** When the length is already a power of 2, both windows are the same window. For `[4, 7]` the length is 4 and k = 2. Both lookups read `table[4][2]` = 3. The formula still gives the right answer.

## 6. Step by Step Example

Let us build the whole table for `arr = [5, 2, 8, 1, 9, 3, 7, 4]` and then answer `[1, 6]` and `[5, 7]`. The `logTable` is the one from section 4.

### Level 0

Copy the array: `table[i][0] = arr[i]`. Level 0 is 5, 2, 8, 1, 9, 3, 7, 4.

### Level 1

Now the windows have length 2. There are 8 − 2 + 1 = 7 starts. Each entry is the min of two neighbours: `table[i][1] = min(table[i][0], table[i + 1][0])`.

| i | Cells | Halves | table[i][1] |
|---|---|---|---|
| 0 | 0 to 1 | min(5, 2) | 2 |
| 1 | 1 to 2 | min(2, 8) | 2 |
| 2 | 2 to 3 | min(8, 1) | 1 |
| 3 | 3 to 4 | min(1, 9) | 1 |
| 4 | 4 to 5 | min(9, 3) | 3 |
| 5 | 5 to 6 | min(3, 7) | 3 |
| 6 | 6 to 7 | min(7, 4) | 4 |

![Level 1 has 7 entries for starts 0 to 6: 2, 2, 1, 1, 3, 3, 4](images/sparse-table-range-minimum-query-rmq/07-level-1-1a7d9107.png)

*Level 1: the minimum of every pair of neighbours.*

### Level 2

Now the windows have length 4. There are 8 − 4 + 1 = 5 starts. Each entry joins two level 1 entries that are 2 apart: `table[i][2] = min(table[i][1], table[i + 2][1])`.

| i | Cells | Halves | table[i][2] |
|---|---|---|---|
| 0 | 0 to 3 | min(2, 1) | 1 |
| 1 | 1 to 4 | min(2, 1) | 1 |
| 2 | 2 to 5 | min(1, 3) | 1 |
| 3 | 3 to 6 | min(1, 3) | 1 |
| 4 | 4 to 7 | min(3, 4) | 3 |

![Level 2 has 5 entries for starts 0 to 4: 1, 1, 1, 1, 3](images/sparse-table-range-minimum-query-rmq/08-level-2-fc0fc179.png)

*Level 2: each entry joins two level 1 entries 2 apart.*

### Level 3

Now the window length is 8 and only one start fits: `table[0][3] = min(table[0][2], table[4][2]) = min(1, 3) = 1`. Level 4 would need 16 cells. That is more than n = 8, so the build stops.

![All four levels. Level 0 is 5, 2, 8, 1, 9, 3, 7, 4. Level 1 is 2, 2, 1, 1, 3, 3, 4. Level 2 is 1, 1, 1, 1, 3. Level 3 is 1](images/sparse-table-range-minimum-query-rmq/09-full-table-9f9d6352.png)

*The finished table: 8 + 7 + 5 + 1 = 21 entries.*

### Query 1 to 6

`len` = 6 − 1 + 1 = 6 and `k = logTable[6] = 2`, so both windows have length 4. The first is `table[1][2]` = 1, which covers 2, 8, 1, 9. The second starts at 6 − 4 + 1 = 3. It is `table[3][2]` = 1, which covers 1, 9, 3, 7.

The answer is min(1, 1) = **1**. This matches the naive scan.

![Query 1 to 6 covered by window 1 to 4 and window 3 to 6. They overlap on indices 3 and 4. Both minimums are 1, so the answer is 1](images/sparse-table-range-minimum-query-rmq/03-core-idea-2c6b46cd.png)

*Query [1, 6]: table[1][2] and table[3][2] both hold 1.*

### Query 5 to 7

`len` = 7 − 5 + 1 = 3 and `k = logTable[3] = 1`, so both windows have length 2. The first is `table[5][1]` = 3, which covers 3, 7. The second starts at 7 − 2 + 1 = 6. It is `table[6][1]` = 4, which covers 7, 4. They overlap on index 6.

The answer is min(3, 4) = **3**. Again this matches the naive scan.

![Query 5 to 7 with window 5 to 6 and window 6 to 7 overlapping on index 6. table51 = 3 and table61 = 4, so the answer is 3](images/sparse-table-range-minimum-query-rmq/10-query-5-7-5c0d6c25.png)

*Query [5, 7]: min(3, 4) = 3.*

| Query | len | k | First window | Second window | Answer |
|---|---|---|---|---|---|
| [1, 6] | 6 | 2 | table[1][2] = 1 | table[3][2] = 1 | **1** |
| [5, 7] | 3 | 1 | table[5][1] = 3 | table[6][1] = 4 | **3** |
| [0, 7] | 8 | 3 | table[0][3] = 1 | table[0][3] = 1 | **1** |

We filled 21 entries once. After that every query costs two lookups and one comparison, whether the range is long or short.

## 7. Code Implementation

`SparseTable` keeps two arrays: `table` and `logTable`. `build(arr)` fills both in O(n log n). `query(l, r)` returns the minimum of `arr[l]` to `arr[r]` in O(1). It expects a non empty array and 0 ≤ l ≤ r < n.

C# uses the PascalCase names `Build` and `Query`. Python stores the log table as `log_table`. Go puts the two methods on a `SparseTable` struct. Each program ends with a main that builds the table for our array and prints four queries.

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

struct SparseTable {
    vector<vector<int>> table;
    vector<int> logTable;

    void build(const vector<int>& arr) {
        int n = arr.size();
        logTable.assign(n + 1, 0);
        for (int i = 2; i <= n; i++) logTable[i] = logTable[i / 2] + 1;
        int levels = logTable[n] + 1;
        table.assign(n, vector<int>(levels));
        for (int i = 0; i < n; i++) table[i][0] = arr[i];
        for (int k = 1; (1 << k) <= n; k++) {
            for (int i = 0; i + (1 << k) <= n; i++) {
                table[i][k] = min(table[i][k - 1], table[i + (1 << (k - 1))][k - 1]);
            }
        }
    }

    int query(int l, int r) {
        int k = logTable[r - l + 1];
        return min(table[l][k], table[r - (1 << k) + 1][k]);
    }
};

int main() {
    vector<int> arr = {5, 2, 8, 1, 9, 3, 7, 4};
    SparseTable st;
    st.build(arr);
    cout << "query(1, 6) = " << st.query(1, 6) << endl;
    cout << "query(5, 7) = " << st.query(5, 7) << endl;
    cout << "query(0, 7) = " << st.query(0, 7) << endl;
    cout << "query(4, 4) = " << st.query(4, 4) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] arr = {5, 2, 8, 1, 9, 3, 7, 4};
        SparseTable st = new SparseTable();
        st.build(arr);
        System.out.println("query(1, 6) = " + st.query(1, 6));
        System.out.println("query(5, 7) = " + st.query(5, 7));
        System.out.println("query(0, 7) = " + st.query(0, 7));
        System.out.println("query(4, 4) = " + st.query(4, 4));
    }
}

class SparseTable {
    int[][] table;
    int[] logTable;

    void build(int[] arr) {
        int n = arr.length;
        logTable = new int[n + 1];
        for (int i = 2; i <= n; i++) logTable[i] = logTable[i / 2] + 1;
        int levels = logTable[n] + 1;
        table = new int[n][levels];
        for (int i = 0; i < n; i++) table[i][0] = arr[i];
        for (int k = 1; (1 << k) <= n; k++) {
            for (int i = 0; i + (1 << k) <= n; i++) {
                table[i][k] = Math.min(table[i][k - 1], table[i + (1 << (k - 1))][k - 1]);
            }
        }
    }

    int query(int l, int r) {
        int k = logTable[r - l + 1];
        return Math.min(table[l][k], table[r - (1 << k) + 1][k]);
    }
}

```

**python**

```python
class SparseTable:
    def build(self, arr):
        n = len(arr)
        self.log_table = [0] * (n + 1)
        for i in range(2, n + 1):
            self.log_table[i] = self.log_table[i // 2] + 1
        levels = self.log_table[n] + 1
        self.table = [[0] * levels for _ in range(n)]
        for i in range(n):
            self.table[i][0] = arr[i]
        k = 1
        while (1 << k) <= n:
            for i in range(n - (1 << k) + 1):
                self.table[i][k] = min(self.table[i][k - 1], self.table[i + (1 << (k - 1))][k - 1])
            k += 1

    def query(self, l, r):
        k = self.log_table[r - l + 1]
        return min(self.table[l][k], self.table[r - (1 << k) + 1][k])


if __name__ == "__main__":
    arr = [5, 2, 8, 1, 9, 3, 7, 4]
    st = SparseTable()
    st.build(arr)
    print("query(1, 6) =", st.query(1, 6))
    print("query(5, 7) =", st.query(5, 7))
    print("query(0, 7) =", st.query(0, 7))
    print("query(4, 4) =", st.query(4, 4))
```

**csharp**

```csharp
using System;

class SparseTable
{
    int[][] table;
    int[] logTable;

    public void Build(int[] arr)
    {
        int n = arr.Length;
        logTable = new int[n + 1];
        for (int i = 2; i <= n; i++) logTable[i] = logTable[i / 2] + 1;
        int levels = logTable[n] + 1;
        table = new int[n][];
        for (int i = 0; i < n; i++)
        {
            table[i] = new int[levels];
            table[i][0] = arr[i];
        }
        for (int k = 1; (1 << k) <= n; k++)
        {
            for (int i = 0; i + (1 << k) <= n; i++)
            {
                table[i][k] = Math.Min(table[i][k - 1], table[i + (1 << (k - 1))][k - 1]);
            }
        }
    }

    public int Query(int l, int r)
    {
        int k = logTable[r - l + 1];
        return Math.Min(table[l][k], table[r - (1 << k) + 1][k]);
    }
}

class Program
{
    static void Main()
    {
        int[] arr = { 5, 2, 8, 1, 9, 3, 7, 4 };
        SparseTable st = new SparseTable();
        st.Build(arr);
        Console.WriteLine("query(1, 6) = " + st.Query(1, 6));
        Console.WriteLine("query(5, 7) = " + st.Query(5, 7));
        Console.WriteLine("query(0, 7) = " + st.Query(0, 7));
        Console.WriteLine("query(4, 4) = " + st.Query(4, 4));
    }
}
```

**go**

```go
package main

import "fmt"

type SparseTable struct {
	table    [][]int
	logTable []int
}

func (st *SparseTable) build(arr []int) {
	n := len(arr)
	st.logTable = make([]int, n+1)
	for i := 2; i <= n; i++ {
		st.logTable[i] = st.logTable[i/2] + 1
	}
	levels := st.logTable[n] + 1
	st.table = make([][]int, n)
	for i := 0; i < n; i++ {
		st.table[i] = make([]int, levels)
		st.table[i][0] = arr[i]
	}
	for k := 1; 1<<k <= n; k++ {
		for i := 0; i+(1<<k) <= n; i++ {
			st.table[i][k] = min(st.table[i][k-1], st.table[i+(1<<(k-1))][k-1])
		}
	}
}

func (st *SparseTable) query(l, r int) int {
	k := st.logTable[r-l+1]
	return min(st.table[l][k], st.table[r-(1<<k)+1][k])
}

func main() {
	arr := []int{5, 2, 8, 1, 9, 3, 7, 4}
	st := &SparseTable{}
	st.build(arr)
	fmt.Println("query(1, 6) =", st.query(1, 6))
	fmt.Println("query(5, 7) =", st.query(5, 7))
	fmt.Println("query(0, 7) =", st.query(0, 7))
	fmt.Println("query(4, 4) =", st.query(4, 4))
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

```

- `logTable` is built first, because `logTable[n]` is the top level. The table then gets `logTable[n] + 1` columns. That is 4 columns for n = 8.
- `1 << k` is 2^k computed with a bit shift. The outer loop runs while a window of that length still fits in the array.
- The inner condition `i + (1 << k) <= n` keeps every window inside the array, so level k has n − 2^k + 1 entries.
- The right half starts at `i + (1 << (k - 1))`. That is half a window after `i`. Both halves are on level k − 1, which is already complete.
- In `query` the line `k = logTable[r - l + 1]` picks the window length. Then `r - (1 << k) + 1` is the start of the window that ends at r.
- main uses the array `[5, 2, 8, 1, 9, 3, 7, 4]`. It prints 1 for `query(1, 6)` and 3 for `query(5, 7)`. It also prints 1 for `query(0, 7)` and 9 for `query(4, 4)`. These match the dry run.

> **Note:** For range maximum replace every min with max. For range gcd use gcd. Nothing else in the code changes because all of them are idempotent.

## 8. Sparse Table vs Segment Tree vs Fenwick Tree

A sparse table only works well on a **static** array. That is an array that never changes after it is built. This is its one big limit.

Why are updates so expensive? If `arr[3]` changes, every window that contains index 3 is now wrong. In our table that means 1 entry on level 0, 2 on level 1, 4 on level 2 and 1 on level 3. That is 8 entries in all. In general it is up to 2^k entries on level k, so one update costs O(n).

A **segment tree** stores range answers in a binary tree. It answers each query in O(log n) and handles updates in O(log n). A **Fenwick tree** (binary indexed tree) is built for prefix sums. For minimum it can only answer prefixes `[0, r]` and not any range.

| Feature | Sparse Table | Segment Tree | Fenwick Tree |
|---|---|---|---|
| Build time | O(n log n) | O(n) | O(n) |
| Range min query | O(1) | O(log n) | Prefix min only |
| Point update | O(n), avoid | O(log n) | O(log n) |
| Memory | O(n log n) | O(n) | O(n) |

> 💡 **Static array with many min or max queries → sparse table. The array changes → segment tree.**

## 9. Time and Space Complexity

All the hard work happens once in `build`. Every query after that is a constant amount of work.

| Operation | Time | Space | Why |
|---|---|---|---|
| Naive scan per query | O(n) | O(1) | Up to n cells per query |
| Build logTable | O(n) | O(n) | One step for each x from 2 to n |
| Build table | O(n log n) | O(n log n) | About log n levels of up to n entries. One min per entry |
| Query | O(1) | O(1) | Two lookups and one min |
| Update one value | O(n) | O(1) | Every window that holds it must change |

For q queries the total is **O(n log n + q)** instead of O(n × q). For n = q = 100,000 the table has 17 levels. So the build takes at most about 1.7 million steps. The 100,000 queries add only 100,000 more. The naive way needs up to 10 billion.

The table has n × (floor(log2 n) + 1) slots. For our array that is 8 × 4 = 32 slots and 21 of them are used. For n = 100,000 it is 1.7 million integers. That is about 6.8 MB with 4 byte integers.

## 10. Common Mistakes

These are the bugs beginners hit most often with sparse tables.

- **Using a sparse table on data that changes.** Every update costs O(n). Fix: if values change between queries, use a segment tree.
- **Off by one in the second window.** Writing `r − 2^k` instead of `r − 2^k + 1`. Fix: check `[1, 6]` by hand. 6 − 4 + 1 = 3 and the window 3 to 6 ends exactly at r.
- **Using the overlap trick for sum.** The overlap is counted twice, so 20 + 20 = 40 instead of 30. Fix: use it only for idempotent operations like min, max and gcd. Use prefix sums for sum.
- **Calling floating point `log2()` in every query.** It is slower and can round to the wrong level. Fix: precompute `logTable` with integers.
- **Missing parentheses around shifts.** In C++, Java, C# and Python `i + 1 << k` means `(i + 1) << k`. Fix: always write `i + (1 << k)`.
- **Wrong loop bounds or too few columns.** Looping `i < n` on every level reads past the array. Allocating only log n columns drops the top level. Fix: loop while `i + (1 << k) <= n` and allocate `logTable[n] + 1` columns.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for the **minimum, maximum or gcd** of a range `[l, r]` again and again.
- The array is **fixed**: there are no updates between queries.
- There are many queries, often 10^5 or more. Each one must be very fast.
- The operation is idempotent: combining a value with itself gives the same value back.

![Decision chart for many range queries. A changing array points to a segment tree. A fixed array with min, max or gcd points to a sparse table. Sum points to prefix sums](images/sparse-table-range-minimum-query-rmq/11-when-to-use-162de1e3.png)

*Many queries on a fixed array with min, max or gcd point to a sparse table.*

### Classic Problems

- Static Range Minimum Queries on CSES 1647 (the problem in this doc)
- Lowest Common Ancestor in O(1) per query with an Euler tour of the tree plus RMQ
- Longest common prefix of two suffixes with a suffix array, its LCP array and RMQ
- Range maximum or range gcd queries on a fixed array
- Sliding Window Maximum on LeetCode 239 (a sparse table works but a deque is the usual O(n) answer)

## 12. Key Takeaways

- A sparse table stores the minimum of every window whose length is a power of 2, at every start index. `table[i][k]` covers 2^k cells from `i`.
- It is built level by level with `table[i][k] = min(table[i][k − 1], table[i + 2^(k − 1)][k − 1])`.
- A query uses `k = logTable[r − l + 1]` and returns `min(table[l][k], table[r − 2^k + 1][k])`.
- The two windows may overlap. That is fine only for idempotent operations like min, max and gcd, never for sum.
- Build costs O(n log n) time and space. Each query costs O(1).
- It is for static arrays only. If values change, use a segment tree.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/sliding-window-maximum.md) |
| 2 | [Range Sum Query - Immutable](https://leetcode.com/problems/range-sum-query-immutable/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Prefix%20Sum/range-sum-query-immutable.md) |
