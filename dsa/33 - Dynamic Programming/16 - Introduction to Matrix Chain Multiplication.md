# Introduction to Matrix Chain Multiplication

*Dynamic Programming › Matrix Chain Multiplication*

Source: https://algorithmxlr8.io/dsa-topic/dynamic-programming-matrix-chain-multiplication

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dynamic-programming-matrix-chain-multiplication-df2562ba77b58c019597.mp4)

[![Video lesson](images/dynamic-programming-matrix-chain-multiplication/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dynamic-programming-matrix-chain-multiplication-df2562ba77b58c019597.mp4)

## Introduction

**Matrix Chain Multiplication** (MCM) asks one question. You have a chain of matrices to multiply. In which order should you multiply them so that the total work is the smallest?

Think of adding up a long bill. You can add the items in any order and the total stays the same. Matrices behave the same way for the answer, but not for the effort. One order can take ten times more work than another.

MCM is the classic example of **interval DP**. In interval DP the state is a range of the input from index i to index j. Burst Balloons, polygon triangulation and many other interview problems use exactly the same shape.

By the end of this doc you will be able to find the cheapest order for any chain, both by hand and in code.

![Chain A1, A2, A3 of sizes 10×100, 100×5 and 5×50. Grouping (A1 A2) A3 costs 7500 and A1 (A2 A3) costs 75000. Both give the same 10×50 matrix](images/dynamic-programming-matrix-chain-multiplication/01-overview-a33fe8a2.png)

*Both groupings give the same matrix. One costs ten times more.*

## 1. The Problem It Solves

A **matrix** is a grid of numbers. A matrix with a rows and b columns is called an a × b matrix.

### The Cost of One Multiplication

You can multiply an a × b matrix by a b × c matrix only when the two middle sizes match. The result is an a × c matrix.

Each of the a × c cells in the result needs b multiplications. So one matrix multiplication costs **a × b × c** scalar multiplications. A **scalar multiplication** is one ordinary multiplication of two numbers, and we count the cost in these.

![A1 of size 10 × 100 times A2 of size 100 × 5 gives a 10 × 5 matrix at a cost of 10 × 100 × 5 = 5000](images/dynamic-programming-matrix-chain-multiplication/02-cost-rule-3f4f73f7.png)

*The outer sizes give the result and the product of all three sizes gives the cost.*

### Same Answer With a Different Cost

Matrix multiplication is **associative**. That means (A1 A2) A3 gives the same matrix as A1 (A2 A3). We may choose where the brackets go. We may not change the order of the matrices.

Take A1 = 10 × 100, A2 = 100 × 5 and A3 = 5 × 50. There are two ways to place the brackets.

| Grouping | First multiply | Second multiply | Total |
|---|---|---|---|
| (A1 A2) A3 | 10 × 100 × 5 = 5000 | 10 × 5 × 50 = 2500 | **7500** |
| A1 (A2 A3) | 100 × 5 × 50 = 25000 | 10 × 100 × 50 = 50000 | 75000 |

![Left path: A1 × A2 costs 5000, then times A3 costs 2500, total 7500. Right path: A2 × A3 costs 25000, then A1 times it costs 50000, total 75000](images/dynamic-programming-matrix-chain-multiplication/03-two-orders-387ee5ea.png)

*The first grouping makes a small 10 × 5 matrix early. The second makes a big 100 × 50 one.*

Both give the same 10 × 50 matrix. The second grouping does ten times the work for nothing.

### The Naive Way

The first idea is to try every grouping and keep the cheapest. For 3 matrices there are 2 groupings. For 4 matrices there are 5.

The count follows the **Catalan numbers** and grows roughly like 4ⁿ. 10 matrices already have 4862 groupings and 20 matrices have about 1.77 billion. Trying them all is hopeless.

There is also a lot of repeated work. Both ((A1 A2) A3) A4 and (A1 A2) (A3 A4) start by computing A1 A2. The naive way works out the cost of such pieces again and again.

## 2. The Core Idea

Look at the **last** multiplication. However you group A1 to An, the very last step multiplies just two matrices. The left one is the product of A1 to Ak and the right one is the product of Ak+1 to An for some k.

This position k is called the **split point**. Once k is fixed, the left part and the right part are two smaller chains of the same kind. Each one can be solved on its own.

![The range of matrices i to j splits into a left part i to k with cost dpik and a right part k+1 to j with cost dpk+1j. They meet in the last multiply costing pi−1 × pk × pj](images/dynamic-programming-matrix-chain-multiplication/04-core-idea-6ddb1570.png)

*Split at k, solve both sides, then pay for the one last multiply.*

So the cost of splitting at k is the best cost of the left part plus the best cost of the right part plus the cost of the last multiply. We try every k and keep the smallest total.

> 💡 **Try every split point k. Cost = best(left part) + best(right part) + last multiply. Keep the smallest.**

Why is this correct? The best grouping must end with some last multiply. If its left part were not grouped in the cheapest way, we could swap in a cheaper grouping and lower the total. So the best answer is always built from the best answers of its two parts. This is called **optimal substructure**.

The same smaller ranges come back many times. But a chain of n matrices has only about n²/2 different ranges. DP solves each range once, stores its answer and reuses it.

## 3. Representing the Matrices

We do not need the numbers inside the matrices. We only need their sizes. We store all sizes in one array `p` of length n + 1, where n is the number of matrices.

Matrix Ai has size `p[i−1]` × `p[i]`. This works because the columns of one matrix must equal the rows of the next. So two neighbours share one number in `p`.

![Array p = 10, 100, 5, 50, 1 at indices 0 to 4. A1 uses p0 and p1 for 10 × 100, A2 uses p1 and p2 for 100 × 5, A3 is 5 × 50 and A4 is 50 × 1](images/dynamic-programming-matrix-chain-multiplication/05-dims-array-e34d8c5b.png)

*Each matrix takes two neighbouring numbers from p.*

Through the rest of this doc we use `p = [10, 100, 5, 50, 1]`. It is the 3 matrix chain from above with a fourth matrix A4 = 50 × 1 added at the end.

| Matrix | Rows p[i−1] | Columns p[i] | Size |
|---|---|---|---|
| A1 | p[0] = 10 | p[1] = 100 | 10 × 100 |
| A2 | p[1] = 100 | p[2] = 5 | 100 × 5 |
| A3 | p[2] = 5 | p[3] = 50 | 5 × 50 |
| A4 | p[3] = 50 | p[4] = 1 | 50 × 1 |

> **Note:** Matrices are numbered from 1, so A1 uses `p[0]` and `p[1]`. Row 0 and column 0 of the dp table are never used. Mixing 0 based and 1 based indices is the most common bug in this problem.

## 4. The DP Formulation

Every DP needs four parts. These are the state, the recurrence, the base case and the fill order.

### The State

`dp[i][j]` is the minimum number of scalar multiplications needed to turn Ai to Aj into one matrix. The final answer is `dp[1][n]`.

### The Recurrence

Split the range at k, where k goes from i to j − 1. The left part Ai to Ak becomes a p[i−1] × p[k] matrix. The right part Ak+1 to Aj becomes a p[k] × p[j] matrix. Multiplying these two costs p[i−1] × p[k] × p[j].

`dp[i][j] = min over k of dp[i][k] + dp[k+1][j] + p[i−1] × p[k] × p[j]`

For example dp[1][2] has only one split, k = 1. It costs 0 + 0 + 10 × 100 × 5 = 5000.

### Base Case and Fill Order

A single matrix needs no multiplication, so `dp[i][i] = 0`. The cells with i > j stand for empty ranges and are never used.

dp[i][j] only reads ranges that are shorter than itself. So we fill the table by **chain length**. First come all ranges of length 2, then length 3, and so on up to length n.

![A 4 by 4 dp table. The diagonal cells dp11 to dp44 are 0. The cells above the diagonal are still unknown and the cells below are unused](images/dynamic-programming-matrix-chain-multiplication/07-table-base-8cfc2531.png)

*At the start only the base cases dp[i][i] = 0 are known.*

Each length is one diagonal of the table. So the table fills from the main diagonal up towards the top right corner, where the answer dp[1][n] sits.

## 5. Step by Step Example

Let us fill the table for `p = [10, 100, 5, 50, 1]`. There are n = 4 matrices, so the answer will be dp[1][4].

### Length 2 Chains

A range of 2 matrices has only one split. Its cost is just one multiplication.

- dp[1][2] = 10 × 100 × 5 = **5000**
- dp[2][3] = 100 × 5 × 50 = **25000**
- dp[3][4] = 5 × 50 × 1 = **250**

![dp table with the diagonal at 0 and the length 2 cells filled: dp12 = 5000, dp23 = 25000, dp34 = 250](images/dynamic-programming-matrix-chain-multiplication/08-table-len2-e7c53103.png)

*The second diagonal holds the cost of every pair of neighbours.*

### Length 3 Chains

dp[1][3] covers A1 A2 A3 and has two split points.

- k = 1: dp[1][1] + dp[2][3] + 10 × 100 × 50 = 0 + 25000 + 50000 = 75000
- k = 2: dp[1][2] + dp[3][3] + 10 × 5 × 50 = 5000 + 0 + 2500 = 7500

![dp13 tries k = 1, which is A1 (A2 A3) costing 75000, and k = 2, which is (A1 A2) A3 costing 7500. k = 2 wins](images/dynamic-programming-matrix-chain-multiplication/06-split-1-3-5dfc282c.png)

*The two splits of A1 A2 A3 are the two groupings from section 1.*

The smaller one is 7500. So dp[1][3] = **7500** with the best split at k = 2.

dp[2][4] covers A2 A3 A4.

- k = 2: dp[2][2] + dp[3][4] + 100 × 5 × 1 = 0 + 250 + 500 = 750
- k = 3: dp[2][3] + dp[4][4] + 100 × 50 × 1 = 25000 + 0 + 5000 = 30000

So dp[2][4] = **750** with the best split at k = 2.

![dp table with length 3 cells filled: dp13 = 7500 and dp24 = 750. dp14 is still unknown](images/dynamic-programming-matrix-chain-multiplication/09-table-len3-672ef282.png)

*The third diagonal reuses the pairs that are already stored.*

### The Full Chain

dp[1][4] has three split points. Each one reads two cells that are already filled.

![dp14 tries k = 1 costing 0 + 750 + 1000 = 1750, k = 2 costing 5000 + 250 + 50 = 5300 and k = 3 costing 7500 + 0 + 500 = 8000. k = 1 wins](images/dynamic-programming-matrix-chain-multiplication/10-split-1-4-20b4064a.png)

*Splitting after A1 is the cheapest at 1750.*

The smallest is 1750 at k = 1. So **dp[1][4] = 1750**.

| Range | Split k | Calculation | Cost | Kept |
|---|---|---|---|---|
| 1 to 2 | 1 | 0 + 0 + 5000 | 5000 | yes |
| 2 to 3 | 2 | 0 + 0 + 25000 | 25000 | yes |
| 3 to 4 | 3 | 0 + 0 + 250 | 250 | yes |
| 1 to 3 | 1 | 0 + 25000 + 50000 | 75000 | no |
| 1 to 3 | 2 | 5000 + 0 + 2500 | 7500 | yes |
| 2 to 4 | 2 | 0 + 250 + 500 | 750 | yes |
| 2 to 4 | 3 | 25000 + 0 + 5000 | 30000 | no |
| 1 to 4 | 1 | 0 + 750 + 1000 | **1750** | yes |
| 1 to 4 | 2 | 5000 + 250 + 50 | 5300 | no |
| 1 to 4 | 3 | 7500 + 0 + 500 | 8000 | no |

![The full dp table. Row 1 is 0, 5000, 7500, 1750. Row 2 is 0, 25000, 750. Row 3 is 0, 250. Row 4 is 0. The answer dp14 = 1750 is in the top right corner](images/dynamic-programming-matrix-chain-multiplication/11-table-final-8c4f67fc.png)

*The answer dp[1][4] = 1750 sits in the top right corner.*

Adding A4 changed the best plan completely. For 3 matrices the best was (A1 A2) A3. For 4 matrices the best starts with A3 A4. A4 has only 1 column, so every product after it is thin and cheap.

The worst of the 5 groupings is (A1 (A2 A3)) A4 at 75500. The best one is about 43 times cheaper.

## 6. Finding the Best Order

The dp table gives the cost but not the grouping. To print the grouping, we store the winning k of every range in a second table called `split[i][j]`.

| Range | split[i][j] | Meaning |
|---|---|---|
| 1 to 4 | 1 | A1 × (A2 A3 A4) |
| 2 to 4 | 2 | A2 × (A3 A4) |
| 3 to 4 | 3 | A3 × A4 |
| 1 to 3 | 2 | (A1 A2) × A3 |

Now read it from the top. split[1][4] = 1, so the last multiply is A1 × (A2 A3 A4). Next split[2][4] = 2, so A2 A3 A4 becomes A2 × (A3 A4). A range of one matrix is just that matrix, so we stop there.

![Tree of the best order. The root A1 × (A2 A3 A4) costs 10 × 100 × 1 = 1000. Its right child A2 × (A3 A4) costs 100 × 5 × 1 = 500. Its right child A3 × A4 costs 5 × 50 × 1 = 250](images/dynamic-programming-matrix-chain-multiplication/12-order-tree-e2f6bac3.png)

*Each box is one multiply. The three costs add up to 1750.*

The best order is **(A1 (A2 (A3 A4)))**. Its cost is 250 + 500 + 1000 = 1750, which matches dp[1][4].

## 7. Code Implementation

`matrixChainOrder` takes the size array `p` and an empty `split` table. It fills dp by chain length, stores the best k of each range in `split` and returns `dp[1][n]`. `buildOrder` reads `split` back with recursion and returns the grouping as a string. `main` runs both chains from this doc.

C# uses PascalCase names and Python uses snake_case. In Python and Go the loop variable is called `length`, because `len` is a built in function there.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <climits>
using namespace std;

int matrixChainOrder(const vector<int>& p, vector<vector<int>>& split) {
    int n = p.size() - 1;
    vector<vector<int>> dp(n + 1, vector<int>(n + 1, 0));
    split.assign(n + 1, vector<int>(n + 1, 0));
    for (int len = 2; len <= n; len++) {
        for (int i = 1; i + len - 1 <= n; i++) {
            int j = i + len - 1;
            dp[i][j] = INT_MAX;
            for (int k = i; k < j; k++) {
                int cost = dp[i][k] + dp[k + 1][j] + p[i - 1] * p[k] * p[j];
                if (cost < dp[i][j]) {
                    dp[i][j] = cost;
                    split[i][j] = k;
                }
            }
        }
    }
    return dp[1][n];
}

string buildOrder(const vector<vector<int>>& split, int i, int j) {
    if (i == j) {
        return "A" + to_string(i);
    }
    int k = split[i][j];
    return "(" + buildOrder(split, i, k) + " " + buildOrder(split, k + 1, j) + ")";
}

int main() {
    vector<vector<int>> tests = {{10, 100, 5, 50}, {10, 100, 5, 50, 1}};
    for (const vector<int>& p : tests) {
        vector<vector<int>> split;
        int cost = matrixChainOrder(p, split);
        int n = p.size() - 1;
        cout << cost << " " << buildOrder(split, 1, n) << endl;
    }
    return 0;
}

```

**java**

```java
public class Main {
    static int matrixChainOrder(int[] p, int[][] split) {
        int n = p.length - 1;
        int[][] dp = new int[n + 1][n + 1];
        for (int len = 2; len <= n; len++) {
            for (int i = 1; i + len - 1 <= n; i++) {
                int j = i + len - 1;
                dp[i][j] = Integer.MAX_VALUE;
                for (int k = i; k < j; k++) {
                    int cost = dp[i][k] + dp[k + 1][j] + p[i - 1] * p[k] * p[j];
                    if (cost < dp[i][j]) {
                        dp[i][j] = cost;
                        split[i][j] = k;
                    }
                }
            }
        }
        return dp[1][n];
    }

    static String buildOrder(int[][] split, int i, int j) {
        if (i == j) {
            return "A" + i;
        }
        int k = split[i][j];
        return "(" + buildOrder(split, i, k) + " " + buildOrder(split, k + 1, j) + ")";
    }

    public static void main(String[] args) {
        int[][] tests = {{10, 100, 5, 50}, {10, 100, 5, 50, 1}};
        for (int[] p : tests) {
            int n = p.length - 1;
            int[][] split = new int[n + 1][n + 1];
            int cost = matrixChainOrder(p, split);
            System.out.println(cost + " " + buildOrder(split, 1, n));
        }
    }
}

```

**python**

```python
def matrix_chain_order(p, split):
    n = len(p) - 1
    dp = [[0] * (n + 1) for _ in range(n + 1)]
    for length in range(2, n + 1):
        for i in range(1, n - length + 2):
            j = i + length - 1
            dp[i][j] = float("inf")
            for k in range(i, j):
                cost = dp[i][k] + dp[k + 1][j] + p[i - 1] * p[k] * p[j]
                if cost < dp[i][j]:
                    dp[i][j] = cost
                    split[i][j] = k
    return dp[1][n]


def build_order(split, i, j):
    if i == j:
        return "A" + str(i)
    k = split[i][j]
    return "(" + build_order(split, i, k) + " " + build_order(split, k + 1, j) + ")"


if __name__ == "__main__":
    tests = [[10, 100, 5, 50], [10, 100, 5, 50, 1]]
    for p in tests:
        n = len(p) - 1
        split = [[0] * (n + 1) for _ in range(n + 1)]
        cost = matrix_chain_order(p, split)
        print(cost, build_order(split, 1, n))

```

**csharp**

```csharp
using System;

public class Program
{
    static int MatrixChainOrder(int[] p, int[,] split)
    {
        int n = p.Length - 1;
        int[,] dp = new int[n + 1, n + 1];
        for (int len = 2; len <= n; len++)
        {
            for (int i = 1; i + len - 1 <= n; i++)
            {
                int j = i + len - 1;
                dp[i, j] = int.MaxValue;
                for (int k = i; k < j; k++)
                {
                    int cost = dp[i, k] + dp[k + 1, j] + p[i - 1] * p[k] * p[j];
                    if (cost < dp[i, j])
                    {
                        dp[i, j] = cost;
                        split[i, j] = k;
                    }
                }
            }
        }
        return dp[1, n];
    }

    static string BuildOrder(int[,] split, int i, int j)
    {
        if (i == j)
        {
            return "A" + i;
        }
        int k = split[i, j];
        return "(" + BuildOrder(split, i, k) + " " + BuildOrder(split, k + 1, j) + ")";
    }

    static void Main()
    {
        int[][] tests = { new int[] { 10, 100, 5, 50 }, new int[] { 10, 100, 5, 50, 1 } };
        foreach (int[] p in tests)
        {
            int n = p.Length - 1;
            int[,] split = new int[n + 1, n + 1];
            int cost = MatrixChainOrder(p, split);
            Console.WriteLine(cost + " " + BuildOrder(split, 1, n));
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func matrixChainOrder(p []int, split [][]int) int {
	n := len(p) - 1
	dp := make([][]int, n+1)
	for i := range dp {
		dp[i] = make([]int, n+1)
	}
	for length := 2; length <= n; length++ {
		for i := 1; i+length-1 <= n; i++ {
			j := i + length - 1
			dp[i][j] = math.MaxInt64
			for k := i; k < j; k++ {
				cost := dp[i][k] + dp[k+1][j] + p[i-1]*p[k]*p[j]
				if cost < dp[i][j] {
					dp[i][j] = cost
					split[i][j] = k
				}
			}
		}
	}
	return dp[1][n]
}

func buildOrder(split [][]int, i, j int) string {
	if i == j {
		return "A" + strconv.Itoa(i)
	}
	k := split[i][j]
	return "(" + buildOrder(split, i, k) + " " + buildOrder(split, k+1, j) + ")"
}

func main() {
	tests := [][]int{{10, 100, 5, 50}, {10, 100, 5, 50, 1}}
	for _, p := range tests {
		n := len(p) - 1
		split := make([][]int, n+1)
		for i := range split {
			split[i] = make([]int, n+1)
		}
		cost := matrixChainOrder(p, split)
		fmt.Println(cost, buildOrder(split, 1, n))
	}
}

```

- dp starts full of zeros. So every base case `dp[i][i] = 0` is already in place.
- The outer loop runs over the chain length from 2 to n. This makes sure `dp[i][k]` and `dp[k + 1][j]` are ready before `dp[i][j]` needs them.
- `j = i + len − 1` is the right end of the range. The loop over i stops when j would pass n.
- `dp[i][j]` starts at the largest int. The first real cost always replaces it.
- k runs from i to j − 1. k = j is not allowed because the right part would be empty.
- The check uses a strict less than. So when two splits tie, the first best k is kept. Either one gives the same cost.
- In `main` the chain [10, 100, 5, 50] prints 7500 ((A1 A2) A3). The chain [10, 100, 5, 50, 1] prints 1750 (A1 (A2 (A3 A4))). Both match the dry run.

## 8. Time and Space Complexity

There are about n²/2 ranges and each range tries up to n split points.

| Approach | Time | Space | Why |
|---|---|---|---|
| Try every grouping | Exponential, about 4ⁿ | O(n) | A Catalan number of groupings |
| Recursion with memo | O(n³) | O(n²) | n² ranges with n splits each |
| Bottom up table | O(n³) | O(n²) | Three nested loops and an n × n table |
| Rebuild the order | O(n) | O(n) | One visit per split, recursion up to n deep |

The three loops really do cost n³. The exact number of split checks is (n³ − n) / 6. For n = 4 that is 10, the same 10 rows as the dry run table.

Space is O(n²) for the `dp` and `split` tables. Faster algorithms exist, such as the O(n log n) method of Hu and Shing. Interviews expect the O(n³) DP.

## 9. Common Mistakes

These are the bugs beginners hit most often with MCM.

- **Wrong matrix sizes.** Matrix Ai is p[i−1] × p[i], not p[i] × p[i+1]. Fix: number the matrices from 1 and check that A1 is p[0] × p[1].
- **Wrong cost for the last multiply.** Writing p[i] × p[k] × p[j] is a common slip. Fix: the left part is p[i−1] × p[k] and the right part is p[k] × p[j]. So the cost is p[i−1] × p[k] × p[j].
- **Filling the table row by row.** Then dp[1][3] reads dp[2][3] before it is filled. Fix: loop by chain length, or loop i from n down to 1 with j going up from i + 1.
- **Letting k reach j.** Then the right part k + 1 to j is empty. Fix: k goes from i to j − 1.
- **Trying a greedy rule.** Always multiplying the cheapest neighbouring pair first can fail. For p = [2, 1, 3, 3] greedy picks A1 A2 for 6 and ends at 24. The best is A1 (A2 A3) at 15. Fix: try every split with DP.
- **Integer overflow.** With large sizes p[i−1] × p[k] × p[j] can pass about 2 billion. Fix: use 64 bit integers such as long long, long or int64.

## 10. When To Use It

Look for these signals in the problem statement.

- You combine a sequence of items two neighbours at a time until one item is left.
- The final result is the same for every order, but the cost depends on the order.
- The question asks for the minimum or maximum cost, or for the number of ways to group.
- Choosing the last step splits the range into two smaller ranges that do not affect each other.

![Decision: if you merge neighbouring items two at a time and the merge order changes the total cost, use MCM style interval DP](images/dynamic-programming-matrix-chain-multiplication/13-when-to-use-d1c9f800.png)

*First check for merging neighbours, then check whether the order changes the cost.*

### Classic Problems

- Matrix Chain Multiplication (the problem in this doc)
- Burst Balloons, LeetCode 312 (pick the last balloon to burst in each range)
- Minimum Score Triangulation of Polygon, LeetCode 1039
- Minimum Cost Tree From Leaf Values, LeetCode 1130
- Boolean Parenthesization (count the groupings that make the expression true)

## 11. Key Takeaways

- MCM finds the cheapest order to multiply a chain of matrices. Every order gives the same matrix but a different cost.
- Multiplying an a × b matrix by a b × c matrix costs a × b × c and gives an a × c matrix.
- Store the sizes in one array p of length n + 1. Matrix Ai is p[i−1] × p[i].
- dp[i][j] = min over k of dp[i][k] + dp[k+1][j] + p[i−1] × p[k] × p[j], with dp[i][i] = 0.
- Fill the table by chain length so shorter ranges are ready first. Store the best k to print the order.
- It runs in O(n³) time and O(n²) space. The same split shape solves Burst Balloons and other interval DP problems.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Minimum Cost to Merge Stones](https://leetcode.com/problems/minimum-cost-to-merge-stones/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/minimum-cost-to-merge-stones.md) |
| 2 | [Minimum Score Triangulation of Polygon](https://leetcode.com/problems/minimum-score-triangulation-of-polygon/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/minimum-score-triangulation-of-polygon.md) |
| 3 | [Burst Balloons](https://leetcode.com/problems/burst-balloons/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/burst-balloons.md) |
