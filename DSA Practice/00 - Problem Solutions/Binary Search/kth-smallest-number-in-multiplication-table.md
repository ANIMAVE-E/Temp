# Kth Smallest Number in Multiplication Table

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: binary-search, math · Category: Binary Search

> Brute force to optimized: generating and sorting all m*n entries versus binary search on the value, using an O(m) row-counting formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/kth-smallest-number-in-multiplication-table  
Code editor: https://algorithmxlr8.io/solve-dsa/kth-smallest-number-in-multiplication-table

## 1. Problem Statement

**Problem Summary:** Given the height m and width n of an m by n multiplication table (where the entry at row i, column j is i times j, both 1-indexed), and an integer k, return the k-th smallest number in this table.

![](../images/kth-smallest-number-in-multiplication-table/1785420069760-304893163.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | m (rows), n (columns), k |
| Output | The k-th smallest value among all m*n table entries |
| Goal | Find the answer without generating all m*n entries, exploiting a countable, monotonic structure |
| Constraints | 1 <= m, n <= 3*10^4, 1 <= k <= m*n |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "k-th smallest value in an implicitly huge structured collection" | Binary search on the answer value, counting how many entries are <= a candidate |
| Each row of the multiplication table is itself sorted (row i is i, 2i, 3i, ..., ni) | Counting entries <= x in a single row has a direct O(1) formula: min(n, floor(x/i)) |

---

## 3. Understand the Problem

Row i of the table consists of i, 2i, 3i, ..., ni, in increasing order. For any candidate value x, the number of entries in row i that are <= x is exactly min(n, floor(x/i)), a direct formula requiring no scanning. Summing this across all m rows gives the total count of table entries <= x in O(m) time, letting binary search find the k-th smallest value directly.

> **Analogy: Counting How Many Times Tables Entries Fall Below a Threshold**
> 
> Picture a classroom times-table poster, and asking how many entries on the whole poster are less than or equal to some number x. For any single row (the multiples of a particular number), counting how many of its entries are <= x is immediate, since they are evenly spaced multiples; adding this up across every row directly gives the total count.

![](../images/kth-smallest-number-in-multiplication-table/1785420072126-639043180.png)

*Each row's count of entries <= x has a direct formula; summing over all rows counts the whole table*

---

## 4. Understand with Examples

### Example: m = 3, n = 3, k = 5

Result: 3. The 3x3 table is [1,2,3 / 2,4,6 / 3,6,9]; sorted, it reads [1,2,2,3,3,4,6,6,9], and the 5th smallest is 3.

---

## 5. How Should We Think?

Before generating and sorting all m*n entries, notice that counting how many table entries are <= a candidate value x has a direct O(m) formula (summing min(n, floor(x/i)) across rows), and this count is monotonically non-decreasing in x, making binary search on x directly applicable.

> 💡 **Building the Intuition**
> 
> Observation 1: Row i contains the values i, 2i, ..., ni; the count of these that are <= x is exactly floor(x/i), capped at n (since the row only has n entries).  
>   
> Observation 2: Summing min(n, floor(x/i)) over all rows i from 1 to m gives the total count of table entries <= x, computable directly in O(m) without generating any entries.  
>   
> Observation 3: This count is monotonically non-decreasing as x increases, exactly the structure binary search on the answer exploits.  
>   
> Observation 4: Binary searching over x in [1, m*n], finding the smallest x for which the count of entries <= x is at least k, gives the k-th smallest value directly (this smallest such x IS guaranteed to be an actual table entry, since counts only change at table-entry values).

This leads to binary searching over candidate values x in [1, m*n], counting table entries <= x via the row formula in O(m), and finding the smallest x where this count reaches at least k.

---

## 6. Brute Force Solution

Generate every entry i*j for 1<=i<=m, 1<=j<=n, sort all m*n values, and return the k-th smallest.

### Step by step algorithm

- Generate every product i*j for i in [1,m], j in [1,n].
- Sort all m*n generated values.
- Return the value at index k-1 in this sorted list.

**python**

```python
def find_kth_number_brute(m, n, k):
    values = [i * j for i in range(1, m + 1) for j in range(1, n + 1)]  # generate ALL entries
    values.sort()
    return values[k - 1]
```

**java**

```java
import java.util.*;

public class Main {
    static int findKthNumberBrute(int m, int n, int k) {
        int[] values = new int[m * n];
        int idx = 0;
        for (int i = 1; i <= m; i++)
            for (int j = 1; j <= n; j++)
                values[idx++] = i * j;                       // generate ALL entries
        Arrays.sort(values);
        return values[k - 1];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findKthNumberBrute(int m, int n, int k) {
    vector<int> values;
    for (int i = 1; i <= m; i++)
        for (int j = 1; j <= n; j++)
            values.push_back(i * j);                          // generate ALL entries
    sort(values.begin(), values.end());
    return values[k - 1];
}
```

### Why the code is written this way

- Generating and sorting all entries directly gives the exact k-th smallest, guaranteed correct.
- This costs O(m*n log(m*n)) time and O(m*n) space, infeasible for m, n up to 3*10^4 (up to 9*10^8 entries).

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(m*n log(m*n)).  
> **Space:** O(m*n).

**Limitation:** generating and storing all m*n entries is infeasible at scale; binary search combined with the O(m) row-counting formula achieves O(m log(m*n)) without ever generating a single entry.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why generating all entries is unnecessary: only the COUNT of entries <= a candidate value is needed at each binary search step, not the entries themselves.  
>   
> The row-counting formula: since row i is i, 2i, ..., ni, the count of entries in that row which are <= x is min(n, floor(x/i)), computable in O(1) per row, O(m) total per candidate x.  
>   
> Applying binary search: search x in [1, m*n]; if the total count of entries <= x is at least k, x might still be reducible (search smaller); otherwise, x needs to be larger.  
>   
> The core idea: binary search on the candidate value, using the O(m) row-counting formula as the monotonic feasibility check, entirely avoiding generating the table.

Binary search x in [1, m*n]. At each step, compute the count of table entries = k, move hi to x (search smaller); otherwise move lo to x+1.

---

## 9. Optimized Solution

### Dry run for m=3, n=3, k=5

| lo | hi | x (mid) | Count of entries <= x | Action |
|---|---|---|---|---|
| 1 | 9 | 5 | row1: min(3,5)=3, row2: min(3,2)=2, row3: min(3,1)=1, total=6 | 6>=5, hi=5 |
| 1 | 5 | 3 | row1: min(3,3)=3, row2: min(3,1)=1, row3: min(3,1)=1, total=5 | 5>=5, hi=3 |
| 1 | 3 | 2 | row1: min(3,2)=2, row2: min(3,1)=1, row3: min(3,0)=0, total=3 | 3<5, lo=3 |
| 3 | 3 | - | - | lo==hi, return 3 |

![](../images/kth-smallest-number-in-multiplication-table/1785420076443-493956020.png)

*Binary search on the value, using the O(m) row-counting formula as the feasibility check*

**python**

```python
def find_kth_number(m, n, k):
    def count_le(x):
        total = 0
        for i in range(1, m + 1):
            total += min(n, x // i)                # O(1) per row via the formula
        return total

    lo, hi = 1, m * n
    while lo < hi:
        mid = lo + (hi - lo) // 2
        if count_le(mid) >= k:
            hi = mid                                  # enough entries <= mid, search smaller
        else:
            lo = mid + 1                               # not enough, search larger
    return lo
```

**java**

```java
public class Main {
    static long countLE(int m, int n, long x) {
        long total = 0;
        for (int i = 1; i <= m; i++) {
            total += Math.min(n, x / i);                  // O(1) per row via the formula
        }
        return total;
    }

    static int findKthNumber(int m, int n, int k) {
        long lo = 1, hi = (long) m * n;
        while (lo < hi) {
            long mid = lo + (hi - lo) / 2;
            if (countLE(m, n, mid) >= k) hi = mid;           // enough entries, search smaller
            else lo = mid + 1;                                  // not enough, search larger
        }
        return (int) lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long countLE(int m, int n, long long x) {
    long long total = 0;
    for (int i = 1; i <= m; i++) {
        total += min((long long)n, x / i);                     // O(1) per row via the formula
    }
    return total;
}

int findKthNumber(int m, int n, int k) {
    long long lo = 1, hi = (long long)m * n;
    while (lo < hi) {
        long long mid = lo + (hi - lo) / 2;
        if (countLE(m, n, mid) >= k) hi = mid;                    // enough entries, search smaller
        else lo = mid + 1;                                           // not enough, search larger
    }
    return (int) lo;
}
```

### Why This Works

Since each row is a simple arithmetic sequence, the count of its entries at or below any threshold x has an exact closed-form formula, avoiding any need to enumerate row entries directly. Summing this formula across all m rows correctly counts the ENTIRE table's entries <= x in O(m). Because this total count is monotonically non-decreasing in x, binary search correctly converges on the smallest x for which the count reaches at least k, and since counts only change at actual table-entry values, this smallest x is guaranteed to itself be a genuine table entry, exactly the k-th smallest.

> **Time and Space Complexity**
> 
> **Time:** O(m log(m*n)).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate all entries, sort, pick k-th | O(m*n log(m*n)) | O(m*n) | Correct, but infeasible for m, n up to 3*10^4. |
| Binary search with O(m) row-counting formula | O(m log(m*n)) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Kth Smallest Number in Multiplication Table is a strong example of "binary search on the answer with an implicit counting formula," avoiding generating a structure that could be astronomically large.

### Common Mistakes

- Forgetting to cap each row's count at n (a row only has n entries, even if floor(x/i) would suggest more).
- Using floating-point division instead of integer division for floor(x/i), risking precision errors.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k = 1 | Returns 1, the smallest entry in any multiplication table. |
| k = m*n | Returns m*n, the largest entry (at the bottom-right corner). |

### Interview Tips

Explicitly deriving the row-counting formula (min(n, floor(x/i))) and explaining why it enables O(m) counting without generating any entries is the key insight to state clearly before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"k-th smallest value in an implicitly huge, structured collection"**, think: binary search on the value, using a direct O(1)-per-row (or per-group) counting formula.

### Interview Follow-up Questions

- How would you adapt this if the table used addition (i+j) instead of multiplication?
- How would you find the k-th smallest sum of two sorted arrays using a similar counting technique?

### Pattern Connections

- Kth Smallest Element in a Sorted Matrix and K-th Smallest Prime Fraction, both using the identical binary-search-plus-counting technique.
- Any "k-th smallest value in an implicit combinatorial structure" problem, solvable via binary search with a closed-form or efficiently computable count.

> **Complexity Summary**
> 
> Generating and sorting all entries costs O(m*n log(m*n)) time and O(m*n) space; binary search with the row-counting formula costs O(m log(m*n)) time and O(1) space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** binary search on the answer value, using a direct O(1)-per-row counting formula.
- **Core Idea:** binary search x in [1, m*n]; count entries = k.
- **Time:** O(m*n log(m*n)) for generating and sorting, O(m log(m*n)) for the optimized binary search.
- **Space:** O(m*n) versus O(1).
- **Most Important Observation:** each row's count of entries below a threshold has a direct formula, avoiding the need to ever generate the table.
- **Interview Difficulty:** a clever binary-search-with-counting problem, non-obvious until the row formula is recognized.
- **One line memory trick:** binary search the value; count entries per row via min(n, x/i), summed across rows.

---

# Practice in the code editor

## Problem

Nearly everyone has used the multiplication table. The multiplication table of size m x n is an integer matrix mat where mat[i][j] == i * j (1-indexed), for 1 <= i <= m and 1 <= j <= n.

Given three integers m, n, and k, return the kth smallest element in the m x n multiplication table.

All m * n cells are counted, including repeated values. For example, in the 3 x 3 table the value 2 appears twice (1 * 2 and 2 * 1), and both copies count when finding the kth smallest.

The table can have up to 9 * 10^8 cells, so building and sorting it is too slow.

Input format: A single line with three integers m, n and k separated by spaces.

Output format: Print a single integer, the kth smallest number in the m x n multiplication table.

## Examples

**Example 1**

```
Input:  m = 3, n = 3, k = 5
Output: 3
```

The 3 x 3 table has rows [1,2,3], [2,4,6] and [3,6,9]. Sorted, the values are 1, 2, 2, 3, 3, 4, 6, 6, 9, so the 5th smallest number is 3.
**Example 2**

```
Input:  m = 2, n = 3, k = 6
Output: 6
```

The 2 x 3 table has rows [1,2,3] and [2,4,6]. Sorted, the values are 1, 2, 2, 3, 4, 6, so the 6th smallest number is 6.

## Constraints

- `1 <= m, n <= 3 * 10^4`
- `1 <= k <= m * n`

## Hints

<details><summary>Hint 1</summary>

Row i of the table is i, 2i, ..., ni; count of entries <= x in that row is min(n, floor(x/i)).

</details>

<details><summary>Hint 2</summary>

Sum this over all rows to count total entries <= x in O(m).

</details>

<details><summary>Hint 3</summary>

Binary search x in [1, m*n] for the smallest x with count >= k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long m, n, k;
    cin >> m >> n >> k;

    // Write your solution here.
    // Print the k-th smallest value.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long m = sc.nextLong(), n = sc.nextLong(), k = sc.nextLong();

        // Write your solution here.
        // Print the k-th smallest value.
    }
}

```

**python**

```python
def main():
    m, n, k = map(int, input().split())

    # Write your solution here.
    # Print the k-th smallest value.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [m, n, k] = data[0].split(' ').map(Number);

// Write your solution here.
// Print the k-th smallest value.

```

## Sample test cases

**Test 1**

Input:

```
3 3 5
```

Expected output:

```
3
```

