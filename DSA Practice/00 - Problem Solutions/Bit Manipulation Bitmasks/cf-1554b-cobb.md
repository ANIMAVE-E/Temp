# Cobb

Difficulty: **Advanced** · Level 1 · 9 min read · Tags: bitmasks, divide-and-conquer, dp, greedy · Category: Bit Manipulation Bitmasks

> Find the maximum value of an index product minus a bounded OR penalty, by restricting the search to a small window of nearby indices justified by the small coefficient k.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1554b-cobb  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1554b-cobb

## Problem Statement

You are given n integers a1 through an, one-indexed, and an integer k. Find the maximum value of i times j, minus k times the bitwise OR of a at i and a at j, taken over every pair of indices i and j with i strictly less than j.

![Only pairs of indices close together ever need to be checked, since the index product term dominates once they drift far apart.](../images/cf-1554b-cobb/1786262878457-345862993.png)

*Only pairs of indices close together ever need to be checked, since the index product term dominates once they drift far apart.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum value of i times j minus k times the OR of a[i] and a[j], over every pair of one-indexed indices i less than j. |
| Input | Several test cases, each with n, k, and the array a. |
| Output | For each test case, the maximum value found. |
| Constraints | n is up to 100000, k is at most the smaller of n and 100, and every array value is between 0 and n. |
| Requirements | None beyond correctly checking every relevant pair of indices. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bounded search window justified by a small penalty coefficient. |
| Difficulty | Advanced |
| Tags | Bitmasks, Divide and Conquer, DP, Greedy |
| Interview Focus | Recognizing that since k is small and array values are bounded, only pairs of indices that are close together ever need to be checked, since the index product term grows far faster than the penalty term once indices drift apart. |

---

## Understand the Problem

The value of a candidate pair is the product of its two indices, reduced by k times the bitwise OR of the two corresponding array values. Since array values never exceed n, and k is capped at the smaller of n and 100, the penalty term k times the OR can never exceed k times n, a relatively small, bounded amount compared to how large the index product term can become. This means that once two indices are more than a small, bounded distance apart, increasing the smaller index while keeping the larger one fixed always increases the index product by more than the penalty term could ever grow, guaranteeing a better result nearby.

> **A Simple Way to Picture This**
> 
> Picture climbing toward a mountain peak where each step forward, closing the gap between two hikers, gives you a large guaranteed height boost, while a small backpack of extra weight, the penalty term, can only ever slow you down by a small, fixed amount per step. Since the boost from moving closer together always outweighs the possible extra weight, the very best vantage point is always found somewhere among hikers standing close together, never among ones standing far apart.

---

## Understand with Examples

### Example: a = 3 2 0 0 5 6, k = 6

Checking the pair of one-indexed positions 3 and 4, the index product is 3 times 4, which is 12, and the OR of a[3] and a[4], both 0, is 0, so the penalty term is 0. The total value is 12 minus 0, which is 12, matching the expected output. Checking pairs with indices farther apart, such as 1 and 6, gives a smaller result overall, since the penalty term there outweighs any benefit from the larger index product.

![The best pair often sits among indices close together, where the penalty term stays small while the index product remains competitive.](../images/cf-1554b-cobb/1786262880545-785063228.png)

*The best pair often sits among indices close together, where the penalty term stays small while the index product remains competitive.*

### Example: a = 1 1 3, k = 3

Checking every possible pair here, since n is only 3, gives values of negative 1, negative 6, and negative 3 for the three possible pairs. The maximum among these is negative 1, matching the expected output, showing that even the best possible value can still be negative when the penalty term dominates.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the penalty term, k times the OR of two array values, can never exceed k times n, since every array value is bounded by n.  
>   
> Observation 2: fixing the larger index j and decreasing the smaller index i by moving it closer to j always changes the index product by a predictable, growing amount, while the penalty term can only ever change by a bounded amount.  
>   
> Observation 3: once the gap between i and j exceeds roughly k, moving i closer to j is always guaranteed to improve or match the result, since the index product gain overtakes any possible penalty increase.  
>   
> Observation 4: this means the true maximum value is always achieved by some pair of indices whose gap is at most k, letting the search be restricted to only these nearby pairs.

![Once the gap between two indices exceeds roughly k, moving them closer together always guarantees an improvement.](../images/cf-1554b-cobb/1786262882300-17452735.png)

*Once the gap between two indices exceeds roughly k, moving them closer together always guarantees an improvement.*

This turns the whole problem into checking only pairs of indices within a small window of size k, rather than every possible pair across the entire array.

---

## Brute Force Solution

The most direct way to solve this is to check every possible pair of indices across the entire array, compute the value for each, and track the largest one found.

### Step by step algorithm

- Loop over every possible index i from 1 to n.
- For each i, loop over every possible index j from i plus 1 to n.
- Compute the value i times j minus k times the OR of a[i] and a[j] for each pair.
- Track and report the largest value found across every pair checked.

![Checking every possible pair directly finds the true maximum, but at a cost that grows quickly with array size.](../images/cf-1554b-cobb/1786262883901-136215649.png)

*Checking every possible pair directly finds the true maximum, but at a cost that grows quickly with array size.*

**python**

```python
def brute_force(a, k):
    n = len(a)
    best = None
    for i in range(n):
        for j in range(i + 1, n):
            value = (i + 1) * (j + 1) - k * (a[i] | a[j])
            if best is None or value > best:
                best = value
    return best
```

**java**

```java
static long bruteForce(int[] a, int k) {
    int n = a.length;
    long best = Long.MIN_VALUE;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            long value = (long) (i + 1) * (j + 1) - k * (a[i] | a[j]);
            best = Math.max(best, value);
        }
    }
    return best;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a, int k) {
    int n = a.size();
    long long best = LLONG_MIN;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            long long value = (long long)(i + 1) * (j + 1) - k * (a[i] | a[j]);
            best = max(best, value);
        }
    }
    return best;
}
```

### Why the code is written this way

- Every possible pair of indices is checked directly, covering every conceivable combination.
- The value is computed exactly as the problem defines it, using one-indexed positions.
- A running maximum tracks the largest value seen across every pair checked so far.

---

## Analyze the Brute Force

This method is correct, since it checks every possible pair directly. But the number of pairs grows roughly as n squared, and with n reaching up to 100000, this becomes far too slow to run within a reasonable time limit.

> **Time and Space Complexity**
> 
> Time: O(n squared), infeasible for the largest allowed n.  
> Space: O(1) extra beyond the input array.

The brute force wastes enormous effort checking pairs of indices that are far apart, when it can be shown that the true maximum always comes from a pair within a small, bounded window of size k, letting almost the entire search be skipped entirely.

---

## Optimize the Solution

Restrict the search to only pairs of indices whose gap is at most k, since the true maximum is guaranteed to be found within this much smaller window.

- Loop over every possible index j from 1 to n.
- For each j, only loop over indices i from j minus k up to j minus 1, staying within the array's bounds.
- Compute the value for each of these nearby pairs and track the largest one found.
- Report the largest value found after checking every j and its nearby candidates.

---

## Optimized Solution

### Dry run for a = 0 1 2 3, k = 3

Checking j equal to 4, one-indexed, only indices i from 1 to 3 need checking, since k is 3. Trying i equal to 3, the value is 3 times 4, minus 3 times the OR of a[3] and a[4], which is 2 OR 3, equal to 3, giving 12 minus 9, which is 3. Checking the other nearby pairs confirms none produce a larger value, matching the expected answer of 3.

### Why This Works

Since the penalty term is bounded by k times n, and moving the smaller index of a pair closer to the larger one always increases the index product by an amount that grows with the gap being closed, once that gap exceeds roughly k, closing it further is always guaranteed to help or at least not hurt. This guarantees the true maximum always appears within a window of size k around some index, letting the search safely skip every pair with a larger gap without ever missing the true best answer.

![Restricting the search to pairs within a window of size k safely captures the true maximum value.](../images/cf-1554b-cobb/1786262885628-945189056.png)

*Restricting the search to pairs within a window of size k safely captures the true maximum value.*

### Code walkthrough

**python**

```python
def solve(a, k):
    n = len(a)
    best = None
    for j in range(n):
        for i in range(max(0, j - k), j):
            value = (i + 1) * (j + 1) - k * (a[i] | a[j])
            if best is None or value > best:
                best = value
    return best
```

**java**

```java
static long solve(int[] a, int k) {
    int n = a.length;
    long best = Long.MIN_VALUE;
    for (int j = 0; j < n; j++) {
        for (int i = Math.max(0, j - k); i < j; i++) {
            long value = (long) (i + 1) * (j + 1) - k * (a[i] | a[j]);
            best = Math.max(best, value);
        }
    }
    return best;
}
```

**cpp**

```cpp
long long solve(vector<int>& a, int k) {
    int n = a.size();
    long long best = LLONG_MIN;
    for (int j = 0; j < n; j++) {
        for (int i = max(0, j - k); i < j; i++) {
            long long value = (long long)(i + 1) * (j + 1) - k * (a[i] | a[j]);
            best = max(best, value);
        }
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Since k is capped at the smaller of n and 100, the inner search around each j is already bounded by a small constant, giving a total time proportional to n times that constant. This is already close to linear in the size of the input, and there is little practical benefit to optimizing further given how tightly bounded k already is.

> **Why There Is Only One Real Rule Here**
> 
> Once the search window size is justified by the bound on k, the entire algorithm collapses into a simple bounded double loop. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair) | O(n squared) | O(1) extra | Correct but far too slow for the given constraints. |
| Optimized (bounded window of size k) | O(n times k) | O(1) extra | The expected answer, exploiting the guarantee that the true maximum lies within a small window. |

---

## Key Takeaways

The core idea is that a small, bounded penalty coefficient guarantees the true maximum always comes from a pair of indices within a small window of each other, letting the vast majority of possible pairs be safely skipped.

### Common Mistakes

- Checking every possible pair instead of recognizing that the search can be safely restricted to a small window around each index.
- Getting the window bound wrong, using n instead of k, or forgetting to clip the window at the start of the array.
- Forgetting to convert between 0-indexed array storage and the 1-indexed positions used in the actual value formula.
- Using a data type too small to hold the index product, since n can reach up to 100000, making the product itself reach into the billions.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 2 | Only a single possible pair exists, checked directly. |
| Every array value is 0 | The penalty term vanishes entirely, and the maximum is simply the largest possible index product. |
| k at its maximum allowed value | The search window grows to its largest size, but remains small and bounded overall. |
| The maximum value is negative | The formula still correctly identifies the least negative, and therefore largest, value among all candidates. |

### Interview Tips

This problem rewards recognizing that a small upper bound on one term in a formula, here the coefficient k, can be used to prove that only a small neighborhood of candidates ever needs checking, turning an otherwise quadratic search into a much faster bounded one. Explaining clearly why closing the gap between two indices always helps once that gap grows large enough demonstrates the exact kind of bounding argument that justifies this optimization rigorously, rather than just applying it by pattern recognition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if k could be as large as n instead of capped at 100, think about how the bounded window argument would weaken, since the penalty term could then grow just as fast as the index product.  
>   
> If they say can you also report which specific pair achieves the maximum, think about tracking the best pair's indices alongside the best value found.  
>   
> If they say what if the operation were bitwise AND instead of OR, think about how the same bounding argument would still apply, since AND values are also bounded by n.

### Interview Follow up Questions

- How would the approach change if k could be as large as n instead of capped at 100?
- Can you report the specific pair of indices that achieves the maximum value, not just the value itself?
- What changes if the operation were bitwise AND instead of bitwise OR?
- How would you adapt this if you needed the minimum value of the expression instead of the maximum?

### Pattern Connections

- Bounded search window problems, where a small coefficient on one term justifies restricting a search to nearby candidates only.
- Index product optimization problems, where balancing a growing term against a bounded penalty term reveals a provably safe search range.
- Any problem where proving a monotonic improvement beyond some threshold distance lets a quadratic search collapse into a linear one.

> **Complexity Summary**
> 
> The optimized method runs in O(n times k) time and O(1) extra space, exploiting the small bound on k.

---

## Final Summary

- Pattern: bounded search window justified by a small penalty coefficient.
- Core Idea: since k is small and array values are bounded, closing the gap between two indices always eventually helps, guaranteeing the true maximum lies within a small window of size k.
- Time: O(n times k) for the optimized method. O(n squared) for the brute force.
- Space: O(1) extra for both methods.
- Most Important Observation: the penalty term is bounded by k times n, while the index product grows without such a bound as indices move apart, justifying the restricted search window.
- Interview Difficulty: hard, a strong example of using a bound on one part of a formula to justify restricting an otherwise quadratic search.
- One line memory trick: only check pairs of indices within k of each other, the true maximum always lives there.

---

# Practice in the code editor

## Problem

You are given n integers a_1, a_2, ..., a_n and an integer k. Find the maximum value of

i * j - k * (a_i | a_j)

over all pairs (i, j) of integers with 1 <= i < j <= n. Here, | is the bitwise OR operator, and the indices i and j are 1-based positions in the array.

The answer may be negative, and it may exceed 2^31 in absolute value, so use 64-bit integers.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n and k, and the second contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one integer on its own line, the maximum value of i * j - k * (a_i | a_j).

## Examples

**Example 1**

```
Input:  t = 4, cases: (n = 3, k = 3, a = [1,1,3]), (n = 2, k = 2, a = [1,2]), (n = 4, k = 3, a = [0,1,2,3]), (n = 6, k = 6, a = [3,2,0,0,5,6])
Output: -1
-4
3
12
```

Case 1: f(1,2) = 1*2 - 3*(1|1) = -1, f(1,3) = 1*3 - 3*(1|3) = -6, f(2,3) = 2*3 - 3*(1|3) = -3, so the maximum is -1. Case 2: only f(1,2) = 2 - 2*(1|2) = -4. Case 3: the best is f(3,4) = 12 - 3*(2|3) = 3. Case 4: the best is f(3,4) = 12 - 6*(0|0) = 12.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 10^5`
- `1 <= k <= min(n, 100)`
- `0 <= a_i <= n`
- `The sum of n over all test cases does not exceed 3 * 10^5`

## Hints

<details><summary>Hint 1</summary>

The penalty term k*(a[i] OR a[j]) is bounded by k*n, small compared to how large the index product can grow.

</details>

<details><summary>Hint 2</summary>

Once the gap between i and j exceeds roughly k, moving them closer always helps or ties.

</details>

<details><summary>Hint 3</summary>

It suffices to check, for each j, only the indices i within k positions before it.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n, k;
        cin >> n >> k;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
        // For each j, only check i in [j-k, j-1].

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt(), k = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
            // For each j, only check i in [j-k, j-1].
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, k = map(int, input().split())
        a = list(map(int, input().split()))

        # Write your solution here.
        # For each j, only check i in [j-k, j-1].


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [n, k] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // For each j, only check i in [j-k, j-1].
}

```

## Sample test cases

**Test 1**

Input:

```
4
3 3
1 1 3
2 2
1 2
4 3
0 1 2 3
6 6
3 2 0 0 5 6
```

Expected output:

```
-1
-4
3
12
```

