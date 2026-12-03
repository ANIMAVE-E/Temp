# Introduction to Prefix Sum

> Understand how prefix sums store cumulative values to make repeated calculations faster

Source: https://algorithmxlr8.io/dsa-topic/prefix-sum-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/prefix-sum-introduction-3fe5cd6c270b4beb5e0f.mp4)

[![Video lesson](images/prefix-sum-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/prefix-sum-introduction-3fe5cd6c270b4beb5e0f.mp4)

## Introduction

**Prefix sum** is a trick where you store the running total of an array once. After that you can find the sum of any part of the array with one subtraction.

Think of the scoreboard in a cricket match. It shows the total runs after every over. If you want the runs scored from over 6 to over 10, you do not add ten overs again. You take the score after over 10 and subtract the score after over 5.

Questions about the sum of a range or a subarray come up again and again in interviews. Prefix sum turns each such question from O(n) work into **O(1)**, and it is the base of many medium level problems that use a hash map.

By the end you will be able to build a prefix array by hand, answer any range sum with it and spot the problems where it helps.

![Array 3, 1, 4, 1, 5, 9, 2, 6 on top and its prefix array 3, 4, 8, 9, 14, 23, 25, 31 below it](images/prefix-sum-introduction/01-overview-f1416683.png)

*Each blue cell is the running total of the array up to that index.*

## 1. The Problem It Solves

Here is the array we will use through the whole doc: `arr = [3, 1, 4, 1, 5, 9, 2, 6]`. It has n = 8 numbers at indices 0 to 7.

A **range sum query** asks for the sum of `arr[l]` to `arr[r]`, both ends included. We write it as sum(l, r). For example sum(2, 5) is 4 + 1 + 5 + 9 = 19.

### The Naive Way

The first idea is to run a loop from l to r for every query and add the numbers.

| Query | Cells added | Additions | Sum |
|---|---|---|---|
| sum(2, 5) | 4 + 1 + 5 + 9 | 4 | 19 |
| sum(0, 3) | 3 + 1 + 4 + 1 | 4 | 9 |
| sum(4, 7) | 5 + 9 + 2 + 6 | 4 | 22 |

![Three queries each added from scratch: sum(2, 5) = 19, sum(0, 3) = 9 and sum(4, 7) = 22](images/prefix-sum-introduction/02-naive-a75deba6.png)

*The naive way starts again for every query.*

### Why the Naive Way Is Slow

One query can touch up to n numbers, so it costs O(n). With q queries the total is **O(n × q)**.

If n and q are both 10⁵, that is up to 10¹⁰ additions. The same numbers get added again and again, because the array never changes between queries.

## 2. The Core Idea

Suppose we already know the sum of every **prefix** of the array. A prefix is the part that starts at index 0 and ends at some index i.

The sum of indices 0 to 5 is 3 + 1 + 4 + 1 + 5 + 9 = 23. The sum of indices 0 to 1 is 3 + 1 = 4. The range 2 to 5 is the first part with the second part cut away.

![Indices 0 and 1 in red are removed using prefix1 = 4, indices 2 to 5 in blue are the wanted range, and 23 minus 4 gives 19](images/prefix-sum-introduction/03-core-range-d34667e8.png)

*prefix[5] covers indices 0 to 5. Cutting away prefix[1] leaves exactly 2 to 5.*

So sum(2, 5) = 23 − 4 = 19. That is one subtraction, however long the range is.

![prefix5 = 23 for indices 0 to 5 minus prefix1 = 4 gives 19 for indices 2 to 5](images/prefix-sum-introduction/04-core-subtract-a15cb5d7.png)

*23 − 4 = 19: one subtraction answers the query.*

> 💡 **sum(l, r) = prefix[r] − prefix[l − 1]**. The total up to r minus the total before l.

Why is this always correct? `prefix[r]` holds every number from 0 to r. `prefix[l − 1]` holds every number from 0 to l − 1. The numbers 0 to l − 1 are in both, so they cancel and only l to r is left.

We pay once to build the prefix values. After that every query costs O(1).

## 3. How It Works

The **prefix sum array** `prefix` has the same length as `arr`. Each cell `prefix[i]` stores `arr[0] + arr[1] + ... + arr[i]`.

### Build It in One Pass

We do not add from index 0 again for every cell. The cell before already holds the total up to i − 1, so we only add the new number.

- `prefix[0] = arr[0]`, because the first total is just the first number.
- `prefix[i] = prefix[i − 1] + arr[i]` for every i from 1 to n − 1.

![prefix0 = 3, add arr1 = 1 to get prefix1 = 4, add arr2 = 4 to get prefix2 = 8](images/prefix-sum-introduction/05-build-rule-e852829f.png)

*Each new cell is the cell before it plus one array value.*

For example `prefix[1]` = 3 + 1 = 4 and `prefix[2]` = 4 + 4 = 8. Each cell costs one addition, so the whole build is O(n).

### Answer a Query

To get sum(l, r) we use the rule from the core idea: `prefix[r] − prefix[l − 1]`.

There is one special case. When l = 0 there is nothing before the range, and `prefix[−1]` does not exist. Then the answer is just `prefix[r]`.

> **Note:** The l = 0 check is the most common bug in prefix sum code. Section 6 shows a version with one extra cell that removes this check completely.

## 4. Step by Step Example

Let us build the prefix array for `arr = [3, 1, 4, 1, 5, 9, 2, 6]` and then answer three queries by hand.

### Build the Prefix Array

Start with `prefix[0] = 3`. Then each step adds one number to the total so far.

| i | arr[i] | prefix[i − 1] + arr[i] | prefix[i] |
|---|---|---|---|
| 0 | 3 | first cell | 3 |
| 1 | 1 | 3 + 1 | 4 |
| 2 | 4 | 4 + 4 | 8 |
| 3 | 1 | 8 + 1 | 9 |
| 4 | 5 | 9 + 5 | 14 |
| 5 | 9 | 14 + 9 | 23 |
| 6 | 2 | 23 + 2 | 25 |
| 7 | 6 | 25 + 6 | 31 |

Look at i = 4. The numbers at indices 0 to 3 are already inside `prefix[3] = 9`. We add only `arr[4] = 5` and get 14.

![Indices 0 to 3 already added in grey, index 4 with value 5 in blue, prefix4 = 9 + 5 = 14](images/prefix-sum-introduction/06-build-step-a65b16cb.png)

*At i = 4 the old total 9 plus the new value 5 gives 14.*

After the last step the prefix array is **[3, 4, 8, 9, 14, 23, 25, 31]**. The last cell 31 is the total of the whole array.

![Array 3, 1, 4, 1, 5, 9, 2, 6 on top and its finished prefix array 3, 4, 8, 9, 14, 23, 25, 31 below it](images/prefix-sum-introduction/01-overview-f1416683.png)

*The finished prefix array for our example.*

### Query the Range 2 to 5

Here l = 2 and r = 5. `prefix[5] = 23` and `prefix[1] = 4`. The answer is 23 − 4 = **19**, the same as 4 + 1 + 5 + 9.

![Indices 0 and 1 removed with prefix1 = 4, indices 2 to 5 wanted, 23 minus 4 gives 19](images/prefix-sum-introduction/03-core-range-d34667e8.png)

*sum(2, 5) = prefix[5] − prefix[1] = 19.*

### Query the Range 0 to 3

Here l = 0, so there is nothing to cut away. The answer is `prefix[3]` = **9**, the same as 3 + 1 + 4 + 1.

![Indices 0 to 3 are the wanted range and the answer is prefix3 = 9 because l is 0](images/prefix-sum-introduction/07-query-l-zero-d7292e4f.png)

*When l = 0 the answer is prefix[r] on its own.*

### Query the Range 4 to 7

Here l = 4 and r = 7. `prefix[7] = 31` and `prefix[3] = 9`. The answer is 31 − 9 = **22**, the same as 5 + 9 + 2 + 6.

| Query | l | r | Formula | Answer |
|---|---|---|---|---|
| sum(2, 5) | 2 | 5 | prefix[5] − prefix[1] = 23 − 4 | 19 |
| sum(0, 3) | 0 | 3 | prefix[3] | 9 |
| sum(4, 7) | 4 | 7 | prefix[7] − prefix[3] = 31 − 9 | 22 |

All three answers match the naive way. Building took 7 additions once, and each query took at most one subtraction.

## 5. Code Implementation

`buildPrefix` returns the prefix array of `arr`. `rangeSum` returns the sum of `arr[l]` to `arr[r]` using that prefix array. Indices start at 0.

C# uses PascalCase names. Python uses snake_case names.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<int> buildPrefix(const vector<int>& arr) {
    int n = arr.size();
    vector<int> prefix(n);
    prefix[0] = arr[0];
    for (int i = 1; i < n; i++) {
        prefix[i] = prefix[i - 1] + arr[i];
    }
    return prefix;
}

int rangeSum(const vector<int>& prefix, int l, int r) {
    if (l == 0) {
        return prefix[r];
    }
    return prefix[r] - prefix[l - 1];
}

int main() {
    vector<int> arr = {3, 1, 4, 1, 5, 9, 2, 6};
    vector<int> prefix = buildPrefix(arr);
    for (int x : prefix) {
        cout << x << " ";
    }
    cout << endl;
    cout << rangeSum(prefix, 2, 5) << endl;
    cout << rangeSum(prefix, 0, 3) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    public static int[] buildPrefix(int[] arr) {
        int n = arr.length;
        int[] prefix = new int[n];
        prefix[0] = arr[0];
        for (int i = 1; i < n; i++) {
            prefix[i] = prefix[i - 1] + arr[i];
        }
        return prefix;
    }

    public static int rangeSum(int[] prefix, int l, int r) {
        if (l == 0) {
            return prefix[r];
        }
        return prefix[r] - prefix[l - 1];
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 1, 5, 9, 2, 6};
        int[] prefix = buildPrefix(arr);
        for (int x : prefix) {
            System.out.print(x + " ");
        }
        System.out.println();
        System.out.println(rangeSum(prefix, 2, 5));
        System.out.println(rangeSum(prefix, 0, 3));
    }
}

```

**python**

```python
def build_prefix(arr):
    n = len(arr)
    prefix = [0] * n
    prefix[0] = arr[0]
    for i in range(1, n):
        prefix[i] = prefix[i - 1] + arr[i]
    return prefix


def range_sum(prefix, l, r):
    if l == 0:
        return prefix[r]
    return prefix[r] - prefix[l - 1]


if __name__ == "__main__":
    arr = [3, 1, 4, 1, 5, 9, 2, 6]
    prefix = build_prefix(arr)
    print(*prefix)
    print(range_sum(prefix, 2, 5))
    print(range_sum(prefix, 0, 3))

```

**csharp**

```csharp
using System;

public class Program
{
    public static int[] BuildPrefix(int[] arr)
    {
        int n = arr.Length;
        int[] prefix = new int[n];
        prefix[0] = arr[0];
        for (int i = 1; i < n; i++)
        {
            prefix[i] = prefix[i - 1] + arr[i];
        }
        return prefix;
    }

    public static int RangeSum(int[] prefix, int l, int r)
    {
        if (l == 0)
        {
            return prefix[r];
        }
        return prefix[r] - prefix[l - 1];
    }

    static void Main()
    {
        int[] arr = { 3, 1, 4, 1, 5, 9, 2, 6 };
        int[] prefix = BuildPrefix(arr);
        Console.WriteLine(string.Join(" ", prefix));
        Console.WriteLine(RangeSum(prefix, 2, 5));
        Console.WriteLine(RangeSum(prefix, 0, 3));
    }
}

```

**go**

```go
package main

import "fmt"

func buildPrefix(arr []int) []int {
	n := len(arr)
	prefix := make([]int, n)
	prefix[0] = arr[0]
	for i := 1; i < n; i++ {
		prefix[i] = prefix[i-1] + arr[i]
	}
	return prefix
}

func rangeSum(prefix []int, l, r int) int {
	if l == 0 {
		return prefix[r]
	}
	return prefix[r] - prefix[l-1]
}

func main() {
	arr := []int{3, 1, 4, 1, 5, 9, 2, 6}
	prefix := buildPrefix(arr)
	for _, x := range prefix {
		fmt.Print(x, " ")
	}
	fmt.Println()
	fmt.Println(rangeSum(prefix, 2, 5))
	fmt.Println(rangeSum(prefix, 0, 3))
}

```

- `prefix[0] = arr[0]` sets the first total. The loop then starts at i = 1.
- `prefix[i] = prefix[i − 1] + arr[i]` is the one pass build. It reuses the total of the cell before.
- In `rangeSum` the check `l == 0` returns `prefix[r]`, because there is no cell before index 0.
- Otherwise it returns `prefix[r] − prefix[l − 1]`, the total up to r minus the total before l.
- The program prints the prefix array 3 4 8 9 14 23 25 31, then 19 for sum(2, 5) and 9 for sum(0, 3). These match the dry run. It assumes the array is not empty and 0 ≤ l ≤ r < n.

## 6. One Indexed Prefix Array

Many people make the prefix array one cell longer, with size n + 1. The extra cell `prefix[0]` is a **dummy** that is always 0. Then `prefix[i]` stores the sum of the **first i numbers**.

Now the queries use **positions** 1 to n instead of indices 0 to n − 1. Position p is the number at index p − 1.

### Build With a Zero in Front

- `prefix[0] = 0`, the sum of zero numbers.
- `prefix[i] = prefix[i − 1] + arr[i − 1]` for i from 1 to n. Note the `i − 1`: position i is at index i − 1.

For `arr = [3, 1, 4, 1, 5]` this gives `prefix = [0, 3, 4, 8, 9, 14]`.

### Query Without the Special Case

The sum of positions l to r is `prefix[r] − prefix[l − 1]`. When l = 1 this reads `prefix[0]`, which is 0, so no check is needed.

![Padded prefix array 0, 3, 4, 8, 9, 14 with prefix0 as a dummy, prefix2 = 4 in red and prefix5 = 14 in blue, giving 10](images/prefix-sum-introduction/08-padded-90c261f7.png)

*Sum of positions 3 to 5 is prefix[5] − prefix[2] = 14 − 4 = 10.*

For positions 3 to 5 the answer is 14 − 4 = **10**, which is 4 + 1 + 5. For positions 1 to 2 it is `prefix[2] − prefix[0]` = 4 − 0 = 4, which is 3 + 1.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<int> buildPrefix(const vector<int>& arr) {
    int n = arr.size();
    vector<int> prefix(n + 1, 0);
    for (int i = 1; i <= n; i++) {
        prefix[i] = prefix[i - 1] + arr[i - 1];
    }
    return prefix;
}

int rangeSum(const vector<int>& prefix, int l, int r) {
    return prefix[r] - prefix[l - 1];
}

int main() {
    vector<int> arr = {3, 1, 4, 1, 5};
    vector<int> prefix = buildPrefix(arr);
    for (int x : prefix) {
        cout << x << " ";
    }
    cout << endl;
    cout << rangeSum(prefix, 3, 5) << endl;
    cout << rangeSum(prefix, 1, 2) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    public static int[] buildPrefix(int[] arr) {
        int n = arr.length;
        int[] prefix = new int[n + 1];
        for (int i = 1; i <= n; i++) {
            prefix[i] = prefix[i - 1] + arr[i - 1];
        }
        return prefix;
    }

    public static int rangeSum(int[] prefix, int l, int r) {
        return prefix[r] - prefix[l - 1];
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 1, 5};
        int[] prefix = buildPrefix(arr);
        for (int x : prefix) {
            System.out.print(x + " ");
        }
        System.out.println();
        System.out.println(rangeSum(prefix, 3, 5));
        System.out.println(rangeSum(prefix, 1, 2));
    }
}

```

**python**

```python
def build_prefix(arr):
    n = len(arr)
    prefix = [0] * (n + 1)
    for i in range(1, n + 1):
        prefix[i] = prefix[i - 1] + arr[i - 1]
    return prefix


def range_sum(prefix, l, r):
    return prefix[r] - prefix[l - 1]


if __name__ == "__main__":
    arr = [3, 1, 4, 1, 5]
    prefix = build_prefix(arr)
    print(*prefix)
    print(range_sum(prefix, 3, 5))
    print(range_sum(prefix, 1, 2))

```

**csharp**

```csharp
using System;

public class Program
{
    public static int[] BuildPrefix(int[] arr)
    {
        int n = arr.Length;
        int[] prefix = new int[n + 1];
        for (int i = 1; i <= n; i++)
        {
            prefix[i] = prefix[i - 1] + arr[i - 1];
        }
        return prefix;
    }

    public static int RangeSum(int[] prefix, int l, int r)
    {
        return prefix[r] - prefix[l - 1];
    }

    static void Main()
    {
        int[] arr = { 3, 1, 4, 1, 5 };
        int[] prefix = BuildPrefix(arr);
        Console.WriteLine(string.Join(" ", prefix));
        Console.WriteLine(RangeSum(prefix, 3, 5));
        Console.WriteLine(RangeSum(prefix, 1, 2));
    }
}

```

**go**

```go
package main

import "fmt"

func buildPrefix(arr []int) []int {
	n := len(arr)
	prefix := make([]int, n+1)
	for i := 1; i <= n; i++ {
		prefix[i] = prefix[i-1] + arr[i-1]
	}
	return prefix
}

func rangeSum(prefix []int, l, r int) int {
	return prefix[r] - prefix[l-1]
}

func main() {
	arr := []int{3, 1, 4, 1, 5}
	prefix := buildPrefix(arr)
	for _, x := range prefix {
		fmt.Print(x, " ")
	}
	fmt.Println()
	fmt.Println(rangeSum(prefix, 3, 5))
	fmt.Println(rangeSum(prefix, 1, 2))
}

```

The program prints 0 3 4 8 9 14, then 10 and 4.

> 💡 Pick one convention and stay with it in the whole solution. Mixing indices and positions is how off by one bugs start.

> **Note:** If you want to keep 0 based l and r with this padded array, the formula becomes `prefix[r + 1] − prefix[l]`. It is the same subtraction with every position shifted by one.

## 7. 2D Prefix Sum

The same idea works on a grid. We use positions from 1, so row i and column j are both counted from 1.

`P[i][j]` stores the sum of the **rectangle** from the top left cell (1, 1) to cell (i, j). Row 0 and column 0 of `P` are all zeros, just like the dummy cell in 1D.

Our grid is `[[1, 2, 3], [4, 5, 6], [7, 8, 9]]`.

![A 3 by 3 grid with values 1 to 9 where cells (2,2), (2,3), (3,2) and (3,3) are blue and add up to 28](images/prefix-sum-introduction/09-grid-2d-911d6f75.png)

*We want the sum of the blue rectangle: rows 2 to 3 and columns 2 to 3.*

### Build the Table

`P[i][j]` = the cell value + the rectangle above + the rectangle on the left − the corner rectangle. The corner sits inside both the top and the left parts, so it got added twice and we take it away once.

For example `P[2][2]` = 5 + `P[1][2]` + `P[2][1]` − `P[1][1]` = 5 + 3 + 5 − 1 = 12. That is 1 + 2 + 4 + 5.

| P | col 0 | col 1 | col 2 | col 3 |
|---|---|---|---|---|
| row 0 | 0 | 0 | 0 | 0 |
| row 1 | 0 | 1 | 3 | 6 |
| row 2 | 0 | 5 | 12 | 21 |
| row 3 | 0 | 12 | 27 | 45 |

### Query Any Rectangle

For the rectangle from (r1, c1) to (r2, c2) start with `P[r2][c2]`. Remove the rows above r1 and the columns left of c1. The top left corner was removed twice, so add it back once.

> 💡 **sum = P[r2][c2] − P[r1 − 1][c2] − P[r2][c1 − 1] + P[r1 − 1][c1 − 1]**

For rows 2 to 3 and columns 2 to 3 this is 45 − 6 − 12 + 1 = **28**. That matches 5 + 6 + 8 + 9.

![45 minus P13 = 6 gives 39, minus P31 = 12 gives 27, plus P11 = 1 gives the answer 28](images/prefix-sum-introduction/10-2d-formula-a6726463.png)

*Remove the top strip and the left strip, then add the corner back.*

`build2DPrefix` fills `P` in O(m × n) for a grid with m rows and n columns. `query2D` then answers any rectangle in O(1).

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<vector<int>> build2DPrefix(const vector<vector<int>>& grid) {
    int m = grid.size();
    int n = grid[0].size();
    vector<vector<int>> P(m + 1, vector<int>(n + 1, 0));
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            P[i][j] = grid[i - 1][j - 1] + P[i - 1][j] + P[i][j - 1] - P[i - 1][j - 1];
        }
    }
    return P;
}

int query2D(const vector<vector<int>>& P, int r1, int c1, int r2, int c2) {
    return P[r2][c2] - P[r1 - 1][c2] - P[r2][c1 - 1] + P[r1 - 1][c1 - 1];
}

int main() {
    vector<vector<int>> grid = {
        {1, 2, 3},
        {4, 5, 6},
        {7, 8, 9}
    };
    vector<vector<int>> P = build2DPrefix(grid);
    cout << query2D(P, 1, 1, 2, 2) << endl;
    cout << query2D(P, 2, 2, 3, 3) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    public static int[][] build2DPrefix(int[][] grid) {
        int m = grid.length;
        int n = grid[0].length;
        int[][] P = new int[m + 1][n + 1];
        for (int i = 1; i <= m; i++) {
            for (int j = 1; j <= n; j++) {
                P[i][j] = grid[i - 1][j - 1] + P[i - 1][j] + P[i][j - 1] - P[i - 1][j - 1];
            }
        }
        return P;
    }

    public static int query2D(int[][] P, int r1, int c1, int r2, int c2) {
        return P[r2][c2] - P[r1 - 1][c2] - P[r2][c1 - 1] + P[r1 - 1][c1 - 1];
    }

    public static void main(String[] args) {
        int[][] grid = {
            {1, 2, 3},
            {4, 5, 6},
            {7, 8, 9}
        };
        int[][] P = build2DPrefix(grid);
        System.out.println(query2D(P, 1, 1, 2, 2));
        System.out.println(query2D(P, 2, 2, 3, 3));
    }
}

```

**python**

```python
def build_2d_prefix(grid):
    m = len(grid)
    n = len(grid[0])
    P = [[0] * (n + 1) for _ in range(m + 1)]
    for i in range(1, m + 1):
        for j in range(1, n + 1):
            P[i][j] = grid[i - 1][j - 1] + P[i - 1][j] + P[i][j - 1] - P[i - 1][j - 1]
    return P


def query_2d(P, r1, c1, r2, c2):
    return P[r2][c2] - P[r1 - 1][c2] - P[r2][c1 - 1] + P[r1 - 1][c1 - 1]


if __name__ == "__main__":
    grid = [
        [1, 2, 3],
        [4, 5, 6],
        [7, 8, 9],
    ]
    P = build_2d_prefix(grid)
    print(query_2d(P, 1, 1, 2, 2))
    print(query_2d(P, 2, 2, 3, 3))

```

**csharp**

```csharp
using System;

public class Program
{
    public static int[,] Build2DPrefix(int[,] grid)
    {
        int m = grid.GetLength(0);
        int n = grid.GetLength(1);
        int[,] P = new int[m + 1, n + 1];
        for (int i = 1; i <= m; i++)
        {
            for (int j = 1; j <= n; j++)
            {
                P[i, j] = grid[i - 1, j - 1] + P[i - 1, j] + P[i, j - 1] - P[i - 1, j - 1];
            }
        }
        return P;
    }

    public static int Query2D(int[,] P, int r1, int c1, int r2, int c2)
    {
        return P[r2, c2] - P[r1 - 1, c2] - P[r2, c1 - 1] + P[r1 - 1, c1 - 1];
    }

    static void Main()
    {
        int[,] grid =
        {
            { 1, 2, 3 },
            { 4, 5, 6 },
            { 7, 8, 9 }
        };
        int[,] P = Build2DPrefix(grid);
        Console.WriteLine(Query2D(P, 1, 1, 2, 2));
        Console.WriteLine(Query2D(P, 2, 2, 3, 3));
    }
}

```

**go**

```go
package main

import "fmt"

func build2DPrefix(grid [][]int) [][]int {
	m := len(grid)
	n := len(grid[0])
	P := make([][]int, m+1)
	for i := range P {
		P[i] = make([]int, n+1)
	}
	for i := 1; i <= m; i++ {
		for j := 1; j <= n; j++ {
			P[i][j] = grid[i-1][j-1] + P[i-1][j] + P[i][j-1] - P[i-1][j-1]
		}
	}
	return P
}

func query2D(P [][]int, r1, c1, r2, c2 int) int {
	return P[r2][c2] - P[r1-1][c2] - P[r2][c1-1] + P[r1-1][c1-1]
}

func main() {
	grid := [][]int{
		{1, 2, 3},
		{4, 5, 6},
		{7, 8, 9},
	}
	P := build2DPrefix(grid)
	fmt.Println(query2D(P, 1, 1, 2, 2))
	fmt.Println(query2D(P, 2, 2, 3, 3))
}

```

The program prints 12 for the rectangle (1, 1) to (2, 2) and 28 for (2, 2) to (3, 3).

## 8. Prefix Sum With a Hash Map

A very common interview question is: count the subarrays whose sum is exactly k. A **subarray** is a block of neighbouring elements. The numbers may be negative, so a sliding window does not work here.

### Turn It Into a Lookup

Keep a running total called `prefix` while you walk the array. A subarray that ends at the current index has sum k exactly when some earlier running total equals `prefix − k`. The numbers between those two points add up to k.

So we store how many times each running total has appeared in a **hash map** called `seen`. At every index we look up `prefix − k` and add its count to the answer.

![Current prefix 3, minus k = 2 gives 1, 1 was seen once, so one subarray ends here](images/prefix-sum-introduction/11-hashmap-idea-1a86aec6.png)

*Look up prefix − k to count the subarrays that end at this index.*

We start with `seen = {0: 1}`. This stands for the empty prefix before the array begins. Without it a subarray that starts at index 0 is never counted.

### Dry Run on a Small Array

Take `nums = [1, 1, 1]` and `k = 2`.

| Index | num | prefix | prefix − k | Found in seen | count | seen after |
|---|---|---|---|---|---|---|
| start | none | 0 | none | none | 0 | {0: 1} |
| 0 | 1 | 1 | −1 | 0 times | 0 | {0: 1, 1: 1} |
| 1 | 1 | 2 | 0 | 1 time | 1 | {0: 1, 1: 1, 2: 1} |
| 2 | 1 | 3 | 1 | 1 time | 2 | {0: 1, 1: 1, 2: 1, 3: 1} |

At index 1 we find 0, which means indices 0 to 1 sum to 2. At index 2 we find 1, which means indices 1 to 2 sum to 2. The answer is **2**.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <unordered_map>
using namespace std;

int subarraySum(const vector<int>& nums, int k) {
    unordered_map<int, int> seen;
    seen[0] = 1;
    int count = 0;
    int prefix = 0;
    for (int num : nums) {
        prefix += num;
        if (seen.count(prefix - k)) {
            count += seen[prefix - k];
        }
        seen[prefix]++;
    }
    return count;
}

int main() {
    cout << subarraySum({1, 1, 1}, 2) << endl;
    cout << subarraySum({3, 4, 7, 2, -3, 1, 4, 2}, 7) << endl;
    return 0;
}

```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static int subarraySum(int[] nums, int k) {
        Map<Integer, Integer> seen = new HashMap<>();
        seen.put(0, 1);
        int count = 0;
        int prefix = 0;
        for (int num : nums) {
            prefix += num;
            count += seen.getOrDefault(prefix - k, 0);
            seen.put(prefix, seen.getOrDefault(prefix, 0) + 1);
        }
        return count;
    }

    public static void main(String[] args) {
        System.out.println(subarraySum(new int[]{1, 1, 1}, 2));
        System.out.println(subarraySum(new int[]{3, 4, 7, 2, -3, 1, 4, 2}, 7));
    }
}

```

**python**

```python
def subarray_sum(nums, k):
    seen = {0: 1}
    count = 0
    prefix = 0
    for num in nums:
        prefix += num
        count += seen.get(prefix - k, 0)
        seen[prefix] = seen.get(prefix, 0) + 1
    return count


if __name__ == "__main__":
    print(subarray_sum([1, 1, 1], 2))
    print(subarray_sum([3, 4, 7, 2, -3, 1, 4, 2], 7))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static int SubarraySum(int[] nums, int k)
    {
        Dictionary<int, int> seen = new Dictionary<int, int>();
        seen[0] = 1;
        int count = 0;
        int prefix = 0;
        foreach (int num in nums)
        {
            prefix += num;
            if (seen.TryGetValue(prefix - k, out int times))
            {
                count += times;
            }
            if (seen.ContainsKey(prefix))
            {
                seen[prefix]++;
            }
            else
            {
                seen[prefix] = 1;
            }
        }
        return count;
    }

    static void Main()
    {
        Console.WriteLine(SubarraySum(new int[] { 1, 1, 1 }, 2));
        Console.WriteLine(SubarraySum(new int[] { 3, 4, 7, 2, -3, 1, 4, 2 }, 7));
    }
}

```

**go**

```go
package main

import "fmt"

func subarraySum(nums []int, k int) int {
	seen := map[int]int{0: 1}
	count := 0
	prefix := 0
	for _, num := range nums {
		prefix += num
		count += seen[prefix-k]
		seen[prefix]++
	}
	return count
}

func main() {
	fmt.Println(subarraySum([]int{1, 1, 1}, 2))
	fmt.Println(subarraySum([]int{3, 4, 7, 2, -3, 1, 4, 2}, 7))
}

```

- `seen` starts with 0 seen once. That handles subarrays that start at index 0.
- We look up `prefix − k` before we store the current `prefix`. Otherwise with k = 0 a subarray would match itself with no elements in it.
- The program prints 2 for `[1, 1, 1]` with k = 2. It prints 4 for `[3, 4, 7, 2, -3, 1, 4, 2]` with k = 7, which has negative numbers.

> 💡 Two running totals that differ by k mark a subarray with sum k. The hash map finds the earlier total in O(1) on average.

## 9. Common Variations

The same build once then subtract idea shows up in many shapes.

- **Prefix XOR**: store running XOR values in an array `px`. The XOR of l to r is `px[r] ^ px[l − 1]`, because XOR cancels itself.
- **Difference array**: to add v to every cell from l to r, add v at index l and subtract v at index r + 1. After all updates one prefix sum pass gives the final array.
- **Prefix and suffix products**: Product of Array Except Self multiplies the product on the left by the product on the right. This avoids division, which breaks when a value is 0.
- **Same remainder**: two running totals with the same remainder mod k mark a subarray whose sum is divisible by k. Store remainders in the hash map.
- **Balance point**: the left sum before index i is `prefix[i − 1]` and the right sum is the total minus `prefix[i]`. This solves Find Pivot Index in O(n).

## 10. Time and Space Complexity

The build touches every element once. After that a query is a fixed number of lookups and subtractions.

| Operation | Time | Space | Why |
|---|---|---|---|
| Naive, one query | O(n) | O(1) | Adds up to n numbers |
| Naive, q queries | O(n × q) | O(1) | Every query starts again |
| Build prefix array | O(n) | O(n) | One addition per cell |
| One range query | O(1) | O(1) | One subtraction |
| Build + q queries | O(n + q) | O(n) | Build once, then O(1) each |
| 2D build and query | O(m × n) and O(1) | O(m × n) | One cell at a time, then four lookups |
| Hash map count | O(n) on average | O(n) | One lookup and one insert per element |
| Change one value | O(n) | O(n) | Every later prefix cell changes |

The extra space is the prefix array itself. If you may overwrite the input you can build the prefix values in `arr` and use O(1) extra space.

Prefix sum fits a **static** array, one that does not change. If values change between queries, a Fenwick tree or a segment tree gives O(log n) for both updates and queries.

## 11. Common Mistakes

These are the bugs beginners hit most often with prefix sums.

- **Reading `prefix[l − 1]` when l = 0.** That index does not exist. Fix: return `prefix[r]` when l = 0, or use the padded array of size n + 1.
- **Subtracting `prefix[l]` instead of `prefix[l − 1]`.** That removes `arr[l]` too, so sum(2, 5) would give 23 − 8 = 15. Fix: subtract the total before l.
- **Mixing indices and positions.** Building the padded array and then querying with 0 based l and r gives wrong answers. Fix: choose one convention and test it on a small range by hand.
- **Forgetting `seen[0] = 1` in the hash map pattern.** Subarrays that start at index 0 are missed, so `[1, 1, 1]` with k = 2 returns 1 instead of 2. Fix: put 0 in the map before the loop.
- **Integer overflow.** 10⁵ values of 10⁹ add up to 10¹⁴, far beyond a 32 bit int. Fix: use `long long` in C++, `long` in Java and C#, or `int64` in Go.
- **Using prefix sum when values change.** Each update forces an O(n) rebuild. Fix: use a Fenwick tree or a segment tree for arrays with updates.

## 12. When To Use It

Look for these signals in the problem statement.

- It asks for the **sum of a range** or a subarray, often many times on the same array.
- The array or grid does **not change** between the queries.
- It asks to **count or find subarrays** with sum equal to k or divisible by k, especially when numbers can be negative.
- It compares the sum on the left of an index with the sum on the right.
- It asks for the sum of a rectangle inside a matrix.

![Decision chart for range sums. If values change use a Fenwick or segment tree. If they do not change use a prefix sum array, or add a hash map when counting subarrays with sum k.](images/prefix-sum-introduction/12-when-to-use-57251f7f.png)

*Check for a range sum, then for updates, then for a target k.*

### Classic Problems

- Range Sum Query Immutable, LeetCode 303 (the basic prefix array)
- Find Pivot Index, LeetCode 724 (left sum against right sum)
- Subarray Sum Equals K, LeetCode 560 (prefix sum with a hash map)
- Contiguous Array, LeetCode 525 (treat 0 as −1 and find equal running totals)
- Range Sum Query 2D Immutable, LeetCode 304 (2D prefix sum)

## 13. Key Takeaways

- A prefix sum array stores the running total: `prefix[i]` is the sum of `arr[0]` to `arr[i]`.
- Build it in one pass with `prefix[i] = prefix[i − 1] + arr[i]` in O(n) time.
- Any range sum is `prefix[r] − prefix[l − 1]` in O(1). When l = 0 it is just `prefix[r]`.
- A padded array of size n + 1 with `prefix[0] = 0` removes the l = 0 special case.
- In 2D, add the top and the left rectangles, then subtract the corner once. A query uses four lookups.
- To count subarrays with sum k, store running totals in a hash map that starts with 0 seen once.
- Use it on arrays that do not change. For updates switch to a Fenwick tree or a segment tree.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Range Sum Query - Immutable](https://leetcode.com/problems/range-sum-query-immutable/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Prefix%20Sum/range-sum-query-immutable.md) |
| 2 | [Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/subarray-sum-equals-k.md) |
| 3 | [Subarray Sums Divisible by K](https://leetcode.com/problems/subarray-sums-divisible-by-k/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Prefix%20Sum/subarray-sums-divisible-by-k.md) |
| 4 | [Continuous Subarray Sum](https://leetcode.com/problems/continuous-subarray-sum/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Advanced%20Topics/continuous-subarray-sum.md) |
| 5 | [Contiguous Array](https://leetcode.com/problems/contiguous-array/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Prefix%20Sum/contiguous-array.md) |
