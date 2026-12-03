# Introduction to Fenwick Tree Point Update

*Fenwick Tree (Binary Indexed Tree) › Point Update*

> Learn exactly how a Fenwick tree propagates a delta from one index through the lowbit jump chain, and why updates use a delta rather than the new value directly

Source: https://algorithmxlr8.io/dsa-topic/fenwick-tree-point-update

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/fenwick-tree-point-update-d4bc7f4c839ebb805f8d.mp4)

[![Video lesson](images/fenwick-tree-point-update/video-poster.webp)](https://media.algorithmxlr8.io/dsa/fenwick-tree-point-update-d4bc7f4c839ebb805f8d.mp4)

## Introduction

A **point update** in a Fenwick tree changes the value at one index of the array. The tree then fixes every stored sum that includes that index, and it does this in O(log n) time.

Think of a shop owner who keeps a daily total, a weekly total and a monthly total. One bill from Wednesday was 500 rupees too low. He does not rewrite every page of his book. He fixes three numbers: the Wednesday total, that week's total and the month's total.

A Fenwick tree works the same way. Each stored number is the sum of a block of the array. When one value changes, only the few blocks that contain it need fixing. Almost every Fenwick tree problem uses point updates. Interviewers also like to ask why the code adds a change instead of writing the new value.

By the end of this doc you will be able to trace an update by hand and code it in any language.

![Adding 5 at index 3 changes tree3 from 5 to 10, tree4 from 11 to 16 and tree8 from 24 to 29, then stops at 16](images/fenwick-tree-point-update/01-overview-21d02986.png)

*Adding 5 at index 3 touches only tree[3], tree[4] and tree[8].*

## 1. The Problem It Solves

We use one example through the whole doc. The array is `arr = [2, 1, 5, 3, 4, 2, 6, 1]` with n = 8. Fenwick trees count from 1, so `arr[1] = 2` and `arr[8] = 1`.

We must handle two kinds of request in any order. An **update** changes one value, such as "add 5 to `arr[3]`". A **prefix sum** asks for `arr[1] + ... + arr[i]`. A range sum from l to r is just `prefixSum(r) − prefixSum(l − 1)`.

### The Naive Ways

A plain array makes the update cheap. We change one cell in O(1). But every prefix sum must add up to n numbers, which costs O(n).

A **prefix sum array** stores `prefix[i] = arr[1] + ... + arr[i]`. For our array it is [2, 3, 8, 11, 15, 17, 23, 24]. Now a sum costs O(1). But if `arr[3]` grows by 5 then `prefix[3]` to `prefix[8]` all grow by 5. That is 6 cells to rewrite.

![When arr3 grows by 5 every prefix sum from prefix3 to prefix8 must grow too, so 6 cells change](images/fenwick-tree-point-update/02-naive-738b2ecb.png)

*A prefix sum array pays O(n) for every single change.*

| Structure | Update | Prefix sum |
|---|---|---|
| Plain array | O(1) | O(n) |
| Prefix sum array | O(n) | O(1) |
| Fenwick tree | **O(log n)** | **O(log n)** |

With 100,000 updates and 100,000 sums on an array of 100,000 values, either naive way does about 10 billion steps. A Fenwick tree needs only a few million.

## 2. The Core Idea

A Fenwick tree keeps an array `tree` of the same length. Each cell `tree[i]` stores the sum of a **block** of the array that ends at index i. Some blocks hold one value and some hold many.

For n = 8 the blocks look like this. `tree[3]` holds only `arr[3]`. `tree[4]` holds `arr[1]` to `arr[4]`. `tree[8]` holds the whole array.

![Fenwick cells for n = 8 drawn as a tree. tree3, tree4 and tree8 are blue because their blocks contain index 3](images/fenwick-tree-point-update/03-cover-3-8b5942f6.png)

*Only the blue cells have a block that contains index 3.*

Now change `arr[3]`. Which stored sums are now wrong? Exactly the ones whose block contains index 3. Those are `tree[3]`, `tree[4]` and `tree[8]`. Every other cell does not include `arr[3]`, so it is still correct.

So a point update has one job: visit every cell whose block contains the index and add the change to it. To find those cells we use **lowbit(i)**, the value of the lowest 1 bit of i in binary. Section 3 explains it in detail.

> 💡 **To update index i, add the change to every cell whose block contains i.** Start at i and keep jumping to i + lowbit(i) until the index passes n.

Why only a few cells? Blocks double in length as you move up the picture. So at most about log₂ n of them can contain any one index.

## 3. Lowbit and Blocks

The length of each block comes from the binary form of its index. The **lowbit** of i is the value of the lowest 1 bit of i. For example 6 is 110 in binary. Its lowest 1 bit is worth 2, so lowbit(6) = 2.

![6 is 110 in binary. Keeping only the lowest 1 bit gives 010, which is 2](images/fenwick-tree-point-update/04-lowbit-db758af2.png)

*lowbit(6) = 2 because the lowest 1 bit of 110 is worth 2.*

The rule is simple. `tree[i]` stores the sum of lowbit(i) values that end at i. So its block runs from `i − lowbit(i) + 1` to i.

| i | Binary | lowbit(i) | Block | tree[i] for our array |
|---|---|---|---|---|
| 1 | 0001 | 1 | 1 to 1 | 2 |
| 2 | 0010 | 2 | 1 to 2 | 2 + 1 = 3 |
| 3 | 0011 | 1 | 3 to 3 | 5 |
| 4 | 0100 | 4 | 1 to 4 | 2 + 1 + 5 + 3 = 11 |
| 5 | 0101 | 1 | 5 to 5 | 4 |
| 6 | 0110 | 2 | 5 to 6 | 4 + 2 = 6 |
| 7 | 0111 | 1 | 7 to 7 | 6 |
| 8 | 1000 | 8 | 1 to 8 | 24 |

### Computing Lowbit in Code

In code we write `i & (-i)`. Computers store `-i` in **two's complement** form, which flips every bit of i and then adds 1. That keeps the lowest 1 bit and flips every bit above it.

Take i = 6. In 4 bits 6 is 0110 and −6 is 1010. Only the bit worth 2 is 1 in both, so `6 & (-6)` = 0010 = 2.

> **Note:** lowbit(0) is 0. That is why a Fenwick tree starts at index 1 and leaves `tree[0]` unused.

## 4. The Update Walk

To update index i we start at cell i. Its block always contains i, because every block ends at its own index. Then we jump to `i + lowbit(i)` and repeat. We stop when i becomes larger than n.

- Add the change to `tree[i]`.
- Move i to `i + lowbit(i)`.
- If i is still at most n, go back to the first line. Otherwise stop.

### The Walk From Index 3

lowbit(3) = 1, so from 3 we go to 4. lowbit(4) = 4, so from 4 we go to 8. lowbit(8) = 8, so from 8 we go to 16. 16 is more than 8, so the walk stops.

![Starting at i = 3 the walk goes to 4, then 8, then 16 which is past n = 8](images/fenwick-tree-point-update/06-walk-3-febe0e09.png)

*From index 3 the walk visits 3, 4 and 8 and then leaves the array.*

### Why the Walk Finds Every Block

Look at the cells between 4 and 8. Cells 5, 6 and 7 have blocks that start at 5 or later. None of them reaches back to index 3, so skipping them is safe.

Adding lowbit(i) to i clears the lowest 1 bit and carries into a higher bit. So the new index has a lowbit at least twice as big. Its block is long enough to reach back over the whole block of the old index. That is why cell 8 covers 1 to 8, which includes cell 4's block 1 to 4.

Here is the walk from every index when n = 8.

| Start i | Cells visited | Count |
|---|---|---|
| 1 | 1, 2, 4, 8 | 4 |
| 2 | 2, 4, 8 | 3 |
| 3 | 3, 4, 8 | 3 |
| 4 | 4, 8 | 2 |
| 5 | 5, 6, 8 | 3 |
| 6 | 6, 8 | 2 |
| 7 | 7, 8 | 2 |
| 8 | 8 | 1 |

The longest walk has 4 cells. That is log₂ 8 + 1. Every walk here ends at 8 because `tree[8]` covers the whole array.

## 5. Why a Delta Not the New Value

A **delta** is the amount a value changes by. If `arr[3]` goes from 5 to 10 the delta is 10 − 5 = 5. The update walk adds the delta to each cell. It never writes the new value itself.

The reason is that most cells hold a sum of many values. `tree[4]` is 2 + 1 + 5 + 3 = 11. If we wrote 10 into it we would lose the 2, the 1 and the 3. If we add the delta 5 we get 16, which is exactly 2 + 1 + 10 + 3.

![tree4 = 11 is the sum 2 + 1 + 5 + 3. Overwriting it with 10 loses 2, 1 and 3. Adding the delta 5 gives 16 which equals 2 + 1 + 10 + 3](images/fenwick-tree-point-update/07-wrong-overwrite-8c383e06.png)

*Overwriting wipes out the other values in the block. Adding the delta keeps them.*

> 💡 **Every cell stores a sum, so it changes by the delta of one value.** Never write the new value into a Fenwick cell.

This also means a delta can be negative. If a value drops from 6 to 2 the delta is −4, and the same walk subtracts 4 from each cell.

## 6. Step by Step Example

We start from `arr = [2, 1, 5, 3, 4, 2, 6, 1]`. The built tree is `tree = [2, 3, 5, 11, 4, 6, 6, 24]`, as in the table of section 3. Now we call `update(3, 5)`, which adds 5 to `arr[3]`.

### Visit Cell 3

i = 3. Add 5 to `tree[3]`, so 5 becomes 10. lowbit(3) = 1, so the next index is 3 + 1 = 4.

![Fenwick cells for n = 8 with tree3 in blue changing from 5 to 10. All other cells keep their values](images/fenwick-tree-point-update/08-step-3-37c0841a.png)

*First step: tree[3] becomes 10.*

### Visit Cell 4

i = 4. Add 5 to `tree[4]`, so 11 becomes 16. lowbit(4) = 4, so the next index is 4 + 4 = 8.

![tree3 is grey and done at 10. tree4 is blue and changes from 11 to 16](images/fenwick-tree-point-update/09-step-4-e6df2042.png)

*Second step: tree[4] becomes 16.*

### Visit Cell 8

i = 8. Add 5 to `tree[8]`, so 24 becomes 29. lowbit(8) = 8, so the next index is 16. That is more than n = 8, so the walk stops.

![tree3 is 10 and tree4 is 16, both done. tree8 is blue and changes from 24 to 29](images/fenwick-tree-point-update/10-step-8-bccff83f.png)

*Last step: tree[8] becomes 29 and the walk ends.*

| Step | i | lowbit(i) | tree[i] | Next i |
|---|---|---|---|---|
| 1 | 3 | 1 | 5 + 5 = 10 | 3 + 1 = 4 |
| 2 | 4 | 4 | 11 + 5 = 16 | 4 + 4 = 8 |
| 3 | 8 | 8 | 24 + 5 = 29 | 8 + 8 = 16, stop |

The tree is now `[2, 3, 10, 16, 4, 6, 6, 29]`. Cells 1, 2, 5, 6 and 7 did not change, because their blocks do not contain index 3.

### Check the Result

The new array is [2, 1, 10, 3, 4, 2, 6, 1]. Its first four values add up to 2 + 1 + 10 + 3 = 16, and `tree[4]` is 16. All eight add up to 29, and `tree[8]` is 29. So `prefixSum(4)` now returns **16**.

## 7. Setting a Value

Many problems do not give you a delta. They say "set index i to value v". LeetCode's `update(index, val)` in Range Sum Query Mutable works like this.

To turn a set into an update we need the current value. The easy way is to keep a copy of the array, `arr`, next to the tree. Then **delta = new value − current value** and we call the same `update(i, delta)`.

![The old arr5 is 4. The new value is 7, so delta is 7 − 4 = 3 and we call update(5, 3)](images/fenwick-tree-point-update/11-set-delta-1d9a9873.png)

*Setting arr[5] to 7 becomes update(5, 3).*

### Set Index 5 to 7

After the last example `arr[5]` is still 4. The delta is 7 − 4 = 3. The walk from 5 goes 5 → 6 → 8 and then 16 stops it.

![tree5 changes from 4 to 7, tree6 from 6 to 9 and tree8 from 29 to 32. The other cells keep their values](images/fenwick-tree-point-update/12-set-5-30d41519.png)

*The walk from 5 adds 3 to tree[5], tree[6] and tree[8].*

| Step | i | lowbit(i) | tree[i] | Next i |
|---|---|---|---|---|
| 1 | 5 | 1 | 4 + 3 = 7 | 5 + 1 = 6 |
| 2 | 6 | 2 | 6 + 3 = 9 | 6 + 2 = 8 |
| 3 | 8 | 8 | 29 + 3 = 32 | 8 + 8 = 16, stop |

The tree is now `[2, 3, 10, 16, 7, 9, 6, 32]` and the array is [2, 1, 10, 3, 7, 2, 6, 1]. Its total is 32, which matches `tree[8]`.

A range sum check also works. The sum of indices 3 to 5 is `prefixSum(5) − prefixSum(2)` = 23 − 3 = 20. By hand it is 10 + 3 + 7 = 20.

> **Note:** Update the copy `arr` every time the tree changes. If it falls behind, the next set computes a wrong delta and the tree goes wrong without any error.

## 8. Code Implementation

`FenwickTree` keeps `tree` and the copy `arr`, both of size n + 1 with index 0 unused. `update(i, delta)` adds delta at index i. `setValue(i, value)` sets index i to value. `prefixSum(i)` returns `arr[1] + ... + arr[i]`, and we use it only to check the answers.

The `main` function builds the tree from our array and runs both examples. C# uses PascalCase names. Python uses snake_case names, and its print helper is called `print_tree` so it does not clash with the built-in `print`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
using namespace std;

struct FenwickTree {
    int n;
    vector<int> tree;
    vector<int> arr;

    FenwickTree(int size) : n(size), tree(size + 1, 0), arr(size + 1, 0) {}

    void update(int i, int delta) {
        arr[i] += delta;
        for (; i <= n; i += i & (-i)) {
            tree[i] += delta;
        }
    }

    void setValue(int i, int value) {
        int delta = value - arr[i];
        update(i, delta);
    }

    int prefixSum(int i) {
        int total = 0;
        for (; i > 0; i -= i & (-i)) {
            total += tree[i];
        }
        return total;
    }

    void print(const string& label) {
        cout << label << ": tree = [";
        for (int i = 1; i <= n; i++) {
            cout << tree[i] << (i < n ? ", " : "");
        }
        cout << "]" << endl;
    }
};

int main() {
    vector<int> values = {2, 1, 5, 3, 4, 2, 6, 1};
    FenwickTree ft(values.size());
    for (int i = 1; i <= ft.n; i++) {
        ft.update(i, values[i - 1]);
    }
    ft.print("built");
    ft.update(3, 5);
    ft.print("after update(3, 5)");
    cout << "prefixSum(4) = " << ft.prefixSum(4) << endl;
    ft.setValue(5, 7);
    ft.print("after setValue(5, 7)");
    cout << "prefixSum(8) = " << ft.prefixSum(8) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static class FenwickTree {
        int n;
        int[] tree;
        int[] arr;

        FenwickTree(int size) {
            n = size;
            tree = new int[size + 1];
            arr = new int[size + 1];
        }

        void update(int i, int delta) {
            arr[i] += delta;
            for (; i <= n; i += i & (-i)) {
                tree[i] += delta;
            }
        }

        void setValue(int i, int value) {
            int delta = value - arr[i];
            update(i, delta);
        }

        int prefixSum(int i) {
            int total = 0;
            for (; i > 0; i -= i & (-i)) {
                total += tree[i];
            }
            return total;
        }

        void print(String label) {
            StringBuilder sb = new StringBuilder(label + ": tree = [");
            for (int i = 1; i <= n; i++) {
                sb.append(tree[i]);
                if (i < n) {
                    sb.append(", ");
                }
            }
            sb.append("]");
            System.out.println(sb);
        }
    }

    public static void main(String[] args) {
        int[] values = {2, 1, 5, 3, 4, 2, 6, 1};
        FenwickTree ft = new FenwickTree(values.length);
        for (int i = 1; i <= ft.n; i++) {
            ft.update(i, values[i - 1]);
        }
        ft.print("built");
        ft.update(3, 5);
        ft.print("after update(3, 5)");
        System.out.println("prefixSum(4) = " + ft.prefixSum(4));
        ft.setValue(5, 7);
        ft.print("after setValue(5, 7)");
        System.out.println("prefixSum(8) = " + ft.prefixSum(8));
    }
}

```

**python**

```python
class FenwickTree:
    def __init__(self, size):
        self.n = size
        self.tree = [0] * (size + 1)
        self.arr = [0] * (size + 1)

    def update(self, i, delta):
        self.arr[i] += delta
        while i <= self.n:
            self.tree[i] += delta
            i += i & (-i)

    def set_value(self, i, value):
        delta = value - self.arr[i]
        self.update(i, delta)

    def prefix_sum(self, i):
        total = 0
        while i > 0:
            total += self.tree[i]
            i -= i & (-i)
        return total

    def print_tree(self, label):
        print(label + ": tree = [" + ", ".join(str(x) for x in self.tree[1:]) + "]")


if __name__ == "__main__":
    values = [2, 1, 5, 3, 4, 2, 6, 1]
    ft = FenwickTree(len(values))
    for i in range(1, ft.n + 1):
        ft.update(i, values[i - 1])
    ft.print_tree("built")
    ft.update(3, 5)
    ft.print_tree("after update(3, 5)")
    print("prefix_sum(4) =", ft.prefix_sum(4))
    ft.set_value(5, 7)
    ft.print_tree("after set_value(5, 7)")
    print("prefix_sum(8) =", ft.prefix_sum(8))

```

**csharp**

```csharp
using System;
using System.Text;

public class FenwickTree
{
    public int N;
    private int[] tree;
    private int[] arr;

    public FenwickTree(int size)
    {
        N = size;
        tree = new int[size + 1];
        arr = new int[size + 1];
    }

    public void Update(int i, int delta)
    {
        arr[i] += delta;
        for (; i <= N; i += i & (-i))
        {
            tree[i] += delta;
        }
    }

    public void SetValue(int i, int value)
    {
        int delta = value - arr[i];
        Update(i, delta);
    }

    public int PrefixSum(int i)
    {
        int total = 0;
        for (; i > 0; i -= i & (-i))
        {
            total += tree[i];
        }
        return total;
    }

    public void Print(string label)
    {
        StringBuilder sb = new StringBuilder(label + ": tree = [");
        for (int i = 1; i <= N; i++)
        {
            sb.Append(tree[i]);
            if (i < N)
            {
                sb.Append(", ");
            }
        }
        sb.Append("]");
        Console.WriteLine(sb.ToString());
    }
}

public class Program
{
    static void Main()
    {
        int[] values = { 2, 1, 5, 3, 4, 2, 6, 1 };
        FenwickTree ft = new FenwickTree(values.Length);
        for (int i = 1; i <= ft.N; i++)
        {
            ft.Update(i, values[i - 1]);
        }
        ft.Print("built");
        ft.Update(3, 5);
        ft.Print("after Update(3, 5)");
        Console.WriteLine("PrefixSum(4) = " + ft.PrefixSum(4));
        ft.SetValue(5, 7);
        ft.Print("after SetValue(5, 7)");
        Console.WriteLine("PrefixSum(8) = " + ft.PrefixSum(8));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type FenwickTree struct {
	n    int
	tree []int
	arr  []int
}

func newFenwickTree(size int) *FenwickTree {
	return &FenwickTree{n: size, tree: make([]int, size+1), arr: make([]int, size+1)}
}

func (ft *FenwickTree) update(i int, delta int) {
	ft.arr[i] += delta
	for ; i <= ft.n; i += i & (-i) {
		ft.tree[i] += delta
	}
}

func (ft *FenwickTree) setValue(i int, value int) {
	delta := value - ft.arr[i]
	ft.update(i, delta)
}

func (ft *FenwickTree) prefixSum(i int) int {
	total := 0
	for ; i > 0; i -= i & (-i) {
		total += ft.tree[i]
	}
	return total
}

func (ft *FenwickTree) print(label string) {
	parts := make([]string, 0, ft.n)
	for i := 1; i <= ft.n; i++ {
		parts = append(parts, fmt.Sprint(ft.tree[i]))
	}
	fmt.Printf("%s: tree = [%s]\n", label, strings.Join(parts, ", "))
}

func main() {
	values := []int{2, 1, 5, 3, 4, 2, 6, 1}
	ft := newFenwickTree(len(values))
	for i := 1; i <= ft.n; i++ {
		ft.update(i, values[i-1])
	}
	ft.print("built")
	ft.update(3, 5)
	ft.print("after update(3, 5)")
	fmt.Println("prefixSum(4) =", ft.prefixSum(4))
	ft.setValue(5, 7)
	ft.print("after setValue(5, 7)")
	fmt.Println("prefixSum(8) =", ft.prefixSum(8))
}

```

- `update` first adds delta to `arr[i]`, so the copy always matches the tree.
- The loop `for (; i <= n; i += i & (-i))` is the whole update walk. It adds delta to `tree[i]` and jumps to the next cell whose block contains the index.
- The condition is `i <= n`, not `i < n`. Cell n is a real cell and it often covers the whole array.
- `setValue` computes `value − arr[i]` and passes that delta to `update`. It never writes the new value into `tree`.
- `prefixSum` walks the other way with `i -= i & (-i)`. For i = 5 it adds `tree[5]` and `tree[4]`, then stops at 0.
- The build calls `update(i, values[i − 1])` for every i on an all zero tree. The output shows tree = [2, 3, 5, 11, 4, 6, 6, 24], then [2, 3, 10, 16, 4, 6, 6, 29] with prefix sum 16, then [2, 3, 10, 16, 7, 9, 6, 32] with prefix sum 32. These match the dry runs.

## 9. Time and Space Complexity

Every step of the update walk makes the lowbit at least twice as big. The lowbit starts at 1 or more and can never pass n. So a walk visits at most ⌊log₂ n⌋ + 1 cells.

| Operation | Time | Space | Why |
|---|---|---|---|
| update(i, delta) | O(log n) | O(1) | At most ⌊log₂ n⌋ + 1 cells on the walk |
| setValue(i, value) | O(log n) | O(1) | One subtraction, then one update |
| prefixSum(i) | O(log n) | O(1) | Each step removes one 1 bit of i |
| Build with n updates | O(n log n) | O(n) | n calls to update |
| Prefix sum array update | O(n) | O(n) | Every later prefix changes |

For n = 8 the longest walk is the one from index 1. It visits 1, 2, 4 and 8, which is 4 cells. For n = 1,000,000 a walk has at most 20 cells.

The tree needs n + 1 cells and the copy `arr` needs another n + 1. Both are O(n). With q operations the whole run costs O((n + q) log n).

## 10. Common Mistakes

These are the bugs beginners hit most often with point updates.

- **Passing the new value instead of the delta.** Say `arr[3]` is 5 and you want it to be 10. Calling `update(3, 10)` adds 10 and makes it 15 with no error. Fix: compute `value − arr[i]` first or call `setValue`.
- **Calling update with index 0.** lowbit(0) is 0, so `i += 0` never moves and the loop runs forever. Fix: keep the tree 1 indexed with size n + 1.
- **Forgetting the + 1 from a 0 indexed array.** If the caller's array starts at 0, its element at position p lives at Fenwick index p + 1. Fix: call `update(p + 1, delta)`.
- **Writing `i < n` in the loop.** The walk from 3 would stop before cell 8 and the total would stay 24. Fix: loop while `i <= n`.
- **Letting the copy fall behind.** If `update` changes the tree but not `arr`, the next `setValue` uses an old value. Fix: change `arr[i]` inside `update`.
- **Overflow in large sums.** A cell like `tree[n]` holds the sum of the whole array. Fix: use a 64 bit type when sums can pass about 2 billion.

## 11. When To Use It

Look for these signals in the problem statement.

- Single values of an array **change** between questions, one index at a time.
- The questions ask for a **prefix sum**, a **range sum** or a **count** of values up to some point.
- Both updates and queries can number up to about 10⁵ or more, so O(n) per operation is too slow.
- The combine step can be undone by a delta, like plus and minus or XOR. Min and max cannot be undone this way.

![Decision: if single values change between queries and queries ask for prefix or range sums, use a Fenwick tree. If nothing changes use a prefix sum array. For min or max use a segment tree](images/fenwick-tree-point-update/13-when-to-use-32c91b3a.png)

*First ask whether values change, then whether the queries are sums.*

### Classic Problems

- Range Sum Query Mutable, LeetCode 307 (set a value then answer range sums)
- Count of Smaller Numbers After Self, LeetCode 315 (add 1 at a value's index)
- Count Inversions in an Array (add 1 for each value seen)
- Create Sorted Array through Instructions, LeetCode 1649 (counts with point updates)
- Reverse Pairs, LeetCode 493 (counts with point updates)

## 12. Key Takeaways

- A point update changes one index and fixes every Fenwick cell whose block contains it.
- `tree[i]` stores the sum of lowbit(i) values ending at i, where lowbit(i) = `i & (-i)`.
- The walk starts at i and keeps jumping to i + lowbit(i) while i ≤ n. From 3 with n = 8 it visits 3, 4 and 8.
- Always add a delta. A cell holds a sum of many values, so writing the new value into it breaks the tree.
- To set a value, keep a copy of the array and call `update(i, value − arr[i])`.
- An update visits at most ⌊log₂ n⌋ + 1 cells, so it runs in O(log n) time with O(n) space for the tree.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Range Sum Query - Mutable](https://leetcode.com/problems/range-sum-query-mutable/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Fenwick%20Tree%20Binary%20Indexed%20Tree/range-sum-query-mutable.md) |
| 2 | [Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/count-of-smaller-numbers-after-self.md) |
