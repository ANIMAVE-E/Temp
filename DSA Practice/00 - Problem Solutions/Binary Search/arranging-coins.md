# Arranging Coins

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: binary-search, math · Category: Binary Search

> Brute force to optimized: row-by-row simulation versus binary search using the closed-form triangular number formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/arranging-coins  
Code editor: https://algorithmxlr8.io/solve-dsa/arranging-coins

## 1. Problem Statement

**Problem Summary:** You have n coins and want to build a staircase where row 1 has 1 coin, row 2 has 2 coins, and so on, row k has k coins. Given n, return the number of COMPLETE rows that can be formed (a row is only counted if it is entirely filled).

![](../images/arranging-coins/1785419313880-226614799.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, the total number of coins |
| Output | The number of complete staircase rows formable |
| Goal | Find the answer in O(log n), exploiting the monotonic growth of triangular numbers |
| Constraints | 1 <= n <= 2^31 - 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "How many complete rows/steps fit within a budget," with each step costing more than the last | Binary search on the answer, since the cumulative cost (a triangular number) grows monotonically |
| A closed-form formula exists for the cumulative cost of k rows | Directly compare the formula's value to n at each binary search step, no simulation needed |

---

## 3. Understand the Problem

The total coins needed to complete k rows is 1+2+...+k, the k-th triangular number, k*(k+1)/2. As k increases, this total strictly increases, so finding the largest k whose triangular number does not exceed n is a monotonic search problem.

> **Analogy: Stacking Bricks in Increasingly Wide Rows**
> 
> Picture stacking bricks into a triangle shape, where each new row needs one more brick than the last. Given a fixed brick supply, you want to know how many COMPLETE rows you can build before running out, without wasting bricks on a half-finished row.

![](../images/arranging-coins/1785419315670-423129138.png)

*The cumulative coins needed through row k is a triangular number, growing monotonically with k*

---

## 4. Understand with Examples

### Example: n = 5

Result: 2. Row 1 needs 1 coin (total 1), row 2 needs 2 more (total 3), row 3 would need 3 more (total 6, exceeding 5), so only 2 complete rows fit, with 2 coins left over.

---

## 5. How Should We Think?

Before simulating row by row, notice that the total coins used through row k has a closed-form formula (a triangular number) that grows monotonically with k, which is exactly the structure binary search exploits to find the largest valid k directly.

> 💡 **Building the Intuition**
> 
> Observation 1: The total coins used through row k is exactly k*(k+1)/2, the well-known triangular number formula.  
>   
> Observation 2: This value strictly increases as k increases, so there is a clean threshold: the largest k for which k*(k+1)/2 <= n is the answer.  
>   
> Observation 3: Binary searching over candidate k values in [0, n], comparing k*(k+1)/2 to n at each step, converges on this threshold in O(log n) instead of simulating each row one at a time.  
>   
> Observation 4: Care is needed with integer overflow for large n and k in fixed-width-integer languages, since k*(k+1) can be large before dividing by 2.

This leads to binary searching over candidate row counts k in [0, n], comparing the triangular number formula k*(k+1)/2 directly to n, narrowing the range until the largest valid k is found.

---

## 6. Brute Force Solution

Simulate building rows one at a time: subtract the required coins for each next row from a running total, stopping when there are not enough coins left for the next row.

### Step by step algorithm

- Start with row = 1 and remaining = n.
- While remaining coins are at least equal to the current row number, subtract that many coins and move to the next row.
- Return one less than the final row number (the count of fully completed rows).

**python**

```python
def arrange_coins_brute(n):
    row = 1
    remaining = n
    while remaining >= row:                  # simulate one row at a time
        remaining -= row
        row += 1
    return row - 1
```

**java**

```java
public class Main {
    static int arrangeCoinsBrute(int n) {
        int row = 1;
        long remaining = n;
        while (remaining >= row) {                  // simulate one row at a time
            remaining -= row;
            row++;
        }
        return row - 1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int arrangeCoinsBrute(int n) {
    int row = 1;
    long long remaining = n;
    while (remaining >= row) {                     // simulate one row at a time
        remaining -= row;
        row++;
    }
    return row - 1;
}
```

### Why the code is written this way

- Simulating each row directly follows the problem's physical description, easy to reason about.
- For large n (up to about 2^31 - 1), the number of rows can be around 65000, requiring that many iterations, more than necessary given the closed-form formula.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(sqrt(n)), since the number of complete rows is roughly proportional to sqrt(n).  
> **Space:** O(1).

**Limitation:** although O(sqrt(n)) is already reasonably fast, binary search using the closed-form triangular number formula achieves O(log n), a further improvement, and demonstrates the more broadly reusable "binary search on the answer" technique.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why simulating row by row is unnecessary: the total coins used through row k has an exact closed-form formula, k*(k+1)/2, so there is no need to accumulate a running total step by step.  
>   
> The binary search approach: since this formula strictly increases with k, binary search over candidate k values directly finds the largest k satisfying k*(k+1)/2 <= n.  
>   
> Handling the comparison: at each candidate k, compute k*(k+1)/2 (using a wide enough integer type to avoid overflow) and compare it to n, narrowing the search range accordingly.  
>   
> The core idea: binary search on the answer, using the triangular number formula as a direct O(1) computation instead of an O(sqrt(n)) simulation.

Binary search over k in [0, n]. At each step, compute k*(k+1)/2 and compare to n; if equal, return k; if less, search higher; if greater, search lower. Return the largest k found not exceeding n.

---

## 9. Optimized Solution

### Dry run for n = 5

| lo | hi | k (mid) | k*(k+1)/2 | Action |
|---|---|---|---|---|
| 0 | 5 | 2 | 3 | 3 <= 5, lo = 3 |
| 3 | 5 | 4 | 10 | 10 > 5, hi = 3 |
| 3 | 3 | 3 | 6 | 6 > 5, hi = 2 |
| 3 | 2 | - | - | lo > hi, return hi = 2 |

![](../images/arranging-coins/1785419318813-743863937.png)

*Binary search directly on k, comparing the triangular number formula to n*

**python**

```python
def arrange_coins(n):
    lo, hi = 0, n
    while lo <= hi:
        k = lo + (hi - lo) // 2
        total = k * (k + 1) // 2                # closed-form triangular number
        if total == n:
            return k
        if total < n:
            lo = k + 1                            # can afford more rows
        else:
            hi = k - 1                             # too many coins needed, fewer rows
    return hi
```

**java**

```java
public class Main {
    static int arrangeCoins(int n) {
        long lo = 0, hi = n;
        while (lo <= hi) {
            long k = lo + (hi - lo) / 2;
            long total = k * (k + 1) / 2;             // closed-form triangular number
            if (total == n) return (int) k;
            if (total < n) lo = k + 1;                    // can afford more rows
            else hi = k - 1;                                // too many coins needed
        }
        return (int) hi;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int arrangeCoins(long long n) {
    long long lo = 0, hi = n;
    while (lo <= hi) {
        long long k = lo + (hi - lo) / 2;
        long long total = k * (k + 1) / 2;               // closed-form triangular number
        if (total == n) return (int) k;
        if (total < n) lo = k + 1;                            // can afford more rows
        else hi = k - 1;                                        // too many coins needed
    }
    return (int) hi;
}
```

### Why This Works

Since k*(k+1)/2 strictly increases as k increases, binary search correctly narrows toward the exact threshold: any k with total  n is infeasible (search moves lower). When the search range is exhausted, hi holds the largest feasible k, exactly the number of complete rows.

> **Time and Space Complexity**
> 
> **Time:** O(log n).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Row-by-row simulation | O(sqrt(n)) | O(1) | Correct and already reasonably fast, but not optimal. |
| Binary search with the triangular number formula | O(log n) | O(1) | The expected, most efficient solution. |

---

## 11. Key Takeaways

Arranging Coins is a clean example of "binary search on the answer" combined with a closed-form formula, replacing an O(sqrt(n)) simulation with an O(log n) direct search.

### Common Mistakes

- Integer overflow when computing k*(k+1) for large n in fixed-width-integer languages, mitigated by using a wide integer type.
- Returning lo instead of hi (or vice versa) at the end, an off-by-one that misses the correct final answer.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n is itself an exact triangular number | Returns that exact row count with 0 leftover coins. |
| n = 1 | Returns 1 (a single complete row). |

### Interview Tips

Recognizing the triangular number formula and framing this explicitly as "binary search on the answer using a monotonic closed-form formula" demonstrates strong pattern transfer from more literal binary-search problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how many complete steps fit within a growing-cost budget"**, think: binary search on the step count, using a closed-form cumulative-cost formula if one exists.

### Interview Follow-up Questions

- How would you solve this using the quadratic formula directly instead of binary search?
- How would this change if rows could be partially filled and counted proportionally?

### Pattern Connections

- Valid Perfect Square, another "binary search on the answer using a monotonic formula" problem.
- Any "how many complete units fit in a growing-cost budget" problem, solvable via binary search on the count.

> **Complexity Summary**
> 
> The row-by-row simulation runs in O(sqrt(n)) time; binary search with the triangular number formula runs in O(log n) time, both using O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search on the answer, using the closed-form triangular number formula.
- **Core Idea:** binary search candidate row counts k, comparing k*(k+1)/2 to n directly instead of simulating row by row.
- **Time:** O(sqrt(n)) for the simulation, O(log n) for the optimized binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** recognizing the triangular number formula turns a simulation into a direct, monotonic binary search target.
- **Interview Difficulty:** an accessible problem rewarding recognition of a closed-form cumulative formula.
- **One line memory trick:** binary search k; compare k*(k+1)/2 to n directly.

---

# Practice in the code editor

## Problem

You have n coins and you want to build a staircase with these coins. The staircase consists of k rows where the ith row has exactly i coins. The last row of the staircase may be incomplete.

Given the integer n, return the number of complete rows of the staircase you will build.

In other words, find the largest k such that 1 + 2 + ... + k = k * (k + 1) / 2 <= n. Coins left over after the last complete row form an incomplete row, which is not counted.

Because n can be as large as 2^31 - 1, the value k * (k + 1) / 2 can overflow a 32-bit integer while you search for k. Use 64-bit arithmetic, or a careful binary search or formula.

Input format: a single line containing the integer n.

Output format: print a single integer, the number of complete rows.

## Examples

**Example 1**

```
Input:  n = 5
Output: 2
```

Row 1 uses 1 coin and row 2 uses 2 coins, 3 coins in total. Row 3 would need 3 more coins but only 2 are left, so it is incomplete. The answer is 2.
**Example 2**

```
Input:  n = 8
Output: 3
```

Rows 1, 2 and 3 use 1 + 2 + 3 = 6 coins. Row 4 would need 4 more coins but only 2 are left, so the answer is 3.

## Constraints

- `1 <= n <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

The coins used through row k is the triangular number k*(k+1)/2.

</details>

<details><summary>Hint 2</summary>

This grows monotonically with k, so binary search for the largest valid k.

</details>

<details><summary>Hint 3</summary>

Use a wide integer type to avoid overflow when computing k*(k+1).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n;
    cin >> n;

    // Write your solution here.
    // Print the number of complete rows.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong();

        // Write your solution here.
        // Print the number of complete rows.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print the number of complete rows.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print the number of complete rows.

```

## Sample test cases

**Test 1**

Input:

```
5
```

Expected output:

```
2
```

