# Two Arrays and Sum of Functions

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: greedy, sorting, math · Category: CF implementation And Simulation

> Reordering an array to minimize a sum over all subrange dot products, using contribution weighting and the rearrangement inequality.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1165e-two-arrays-and-sum-of-functions  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1165e-two-arrays-and-sum-of-functions

## 1. Problem Statement

We are given two arrays a and b, both of length n. For any range from l to r, define f of l and r as the sum of a sub i times b sub i for every index i from l to r. We need to reorder the elements of b however we like, so that the sum of f of l and r over every possible pair of l and r, with l at most r, is as small as possible. We must print this minimum total, taken modulo 998244353, but the actual minimization must be done using the true values, not the reduced remainders.

![We sum f over every possible range, and want to reorder b to make that grand total as small as possible.](../images/cf-1165e-two-arrays-and-sum-of-functions/1786228676901-922621978.png)

*We sum f over every possible range, and want to reorder b to make that grand total as small as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Reorder array b to minimize the sum, over every range l to r, of the sum of a_i times b_i within that range. |
| Input | An integer n, then a line with n integers for array a, then a line with n integers for array b. |
| Output | The minimum possible total, modulo 998244353. |
| Constraints | n is up to 200000, and every array value is between 1 and one million. |
| Requirements | Only the elements of b may be reordered, array a stays fixed in its given order. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Rearrangement inequality applied after a contribution weighting transformation. |
| Difficulty | Intermediate |
| Tags | Greedy, Sorting, Math |
| Interview Focus | Recognizing that each index's total contribution across all ranges can be reduced to a single fixed weight, turning a double sum into a simple pairing problem. |

---

## 3. Understand the Problem

Instead of thinking about every range separately, it helps to ask how many times a single index i actually gets counted across the entire double sum. Index i is included in f of l and r exactly when l is at most i and r is at least i, so the number of ranges containing index i is the number of valid choices for l, which is i, multiplied by the number of valid choices for r, which is n minus i plus 1. This means the whole double sum equals the sum, over every index, of a sub i times b sub i times this fixed appearance count. Once every index has its own fixed weight, the problem becomes choosing how to pair up a fixed set of weighted values with the elements of b to minimize the sum of their products, which is a classic pairing problem.

> **A Simple Way to Picture This**
> 
> Picture every position in the array as having its own personal importance score, based on how many different ranges happen to pass through it, positions near the middle matter more since more ranges include them. Once you know each position's importance score, the real question becomes how to hand out the values of b to positions so that big importance scores get paired with small values, and small importance scores get paired with big values.

---

## 4. Understand with Examples

### Example: a = 1 3, b = 4 2

Position 1 appears in 1 times 2, which is 2, ranges. Position 2 appears in 2 times 1, which is also 2, ranges. The weighted values are 1 times 2, which is 2, and 3 times 2, which is 6. Sorting these ascending gives 2 then 6, and sorting b descending gives 4 then 2. Pairing 2 with 4 and 6 with 2 gives 2 times 4 plus 6 times 2, which is 8 plus 12, totaling 20, matching the expected output.

![Each position's fixed weight comes from how many ranges include it, turning the problem into pairing weighted values with b.](../images/cf-1165e-two-arrays-and-sum-of-functions/1786228681786-23418925.png)

*Each position's fixed weight comes from how many ranges include it, turning the problem into pairing weighted values with b.*

### Example: why pairing large with small minimizes the sum

If a large weighted value were instead paired with a large value of b, and a small weighted value paired with a small value of b, swapping those two pairings to instead pair large with small and small with large would only decrease the total sum, since the increase on one side is always outweighed by the decrease on the other. This is exactly the rearrangement inequality at work, and it guarantees that sorting one sequence ascending and the other descending gives the smallest possible sum of products.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Every index i appears in exactly i times n minus i plus 1 ranges, since that counts every valid choice of l at or before i and every valid choice of r at or after i.  
>   
> Observation 2: This turns the entire double sum into a single sum of a_i times b_i times this fixed weight, for every index.  
>   
> Observation 3: Since the weights and the values of a are fixed, we can combine them into one fixed weighted value per index, leaving only the assignment of b's values to be decided.  
>   
> Observation 4: The rearrangement inequality tells us that pairing the largest weighted values with the smallest values of b, and vice versa, always minimizes the sum of the products.

![Combining each index's weight with its value in a gives a single number per index, ready to be paired optimally with b.](../images/cf-1165e-two-arrays-and-sum-of-functions/1786228687031-301940215.png)

*Combining each index's weight with its value in a gives a single number per index, ready to be paired optimally with b.*

This means the whole problem reduces to computing one weight per index, then sorting and pairing in opposite directions.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible ordering of b, and for each ordering, directly compute the full double sum by looping over every range and every index within it.

### Step by step algorithm

- Generate every possible permutation of the array b.
- For each permutation, compute f of l and r for every pair of l and r by summing a_i times b_i across that range.
- Add up every f of l and r value to get the total for this permutation.
- Keep track of the smallest total found across every permutation tried.

![Trying every permutation of b and recomputing the full double sum each time grows far too slow.](../images/cf-1165e-two-arrays-and-sum-of-functions/1786228693229-400731737.png)

*Trying every permutation of b and recomputing the full double sum each time grows far too slow.*

**python**

```python
import itertools

MOD = 998244353


def total_sum(a, b, n):
    # directly compute f(l, r) for every pair and add them all up,
    # only feasible for very small n
    total = 0
    for l in range(n):
        for r in range(l, n):
            for i in range(l, r + 1):
                total += a[i] * b[i]
    return total


def solve_small(n, a, b):
    best = None
    for perm in itertools.permutations(b):
        s = total_sum(a, list(perm), n)
        if best is None or s < best:
            best = s
    return best % MOD


def main():
    n = int(input())
    a = list(map(int, input().split()))
    b = list(map(int, input().split()))
    print(solve_small(n, a, b))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every permutation of b and recomputing the full double sum
// each time is only shown conceptually here, since it does not scale.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every ordering of b, compute the
        // full sum of f(l, r) over every range for each ordering, and
        // keep the smallest. See the optimized solution for the actual
        // working approach.
    }
}
```

**cpp**

```cpp
// Trying every permutation of b and recomputing the full double sum
// each time is only shown conceptually here, since it does not scale.
int main() {
    // A real brute force would try every ordering of b, compute the
    // full sum of f(l, r) over every range for each ordering, and
    // keep the smallest. See the optimized solution for the actual
    // working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every permutation directly matches the problem's definition, making correctness easy to verify on tiny inputs.
- Recomputing the full double sum from scratch for every permutation repeats a huge amount of work.
- The number of permutations grows factorially, and the double sum itself takes cubic time, making this hopeless for n up to 200000.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely tries every possible ordering of b and computes the exact total for each one.

> **Time and Space Complexity**
> 
> Time: O(n factorial times n cubed), since every permutation requires a full triple nested computation of the double sum.  
> Space: O(n), to store the current permutation of b.

This is astronomically slow for anything beyond the tiniest arrays, since both the number of permutations and the cost of evaluating each one are far too large.

---

## 8. Optimize the Solution

Instead of considering every permutation and every range separately, we compute each index's fixed weight once, multiply it by the corresponding value in a, and then use the rearrangement inequality to pair these weighted values with b optimally through sorting.

- Compute the fixed weight for every index, which is its position multiplied by n minus its position plus one.
- Multiply each weight by its corresponding value in a to get one combined weighted value per index.
- Sort the weighted values in ascending order, and sort the values of b in descending order.
- Pair them up in this order, multiply each pair, and sum the results to get the minimum total.

---

## 9. Optimized Solution

### Dry run for a = 1 3, b = 4 2

The weights are 1 times 2 equals 2 for the first position, and 2 times 1 equals 2 for the second position. The weighted values are 1 times 2 equals 2, and 3 times 2 equals 6. Sorting these ascending gives 2 then 6. Sorting b descending gives 4 then 2. Pairing gives 2 times 4 plus 6 times 2, which is 8 plus 12, totaling 20, matching the expected output.

### Why This Works

Since the entire double sum reduces to a sum of products between a fixed set of weighted values and the values of b, the rearrangement inequality guarantees that pairing the largest weighted values with the smallest values of b, and the smallest weighted values with the largest values of b, always produces the minimum possible sum of products, among every way the two sequences could be paired up.

![Sorting the weighted values ascending and b descending, then pairing them directly, gives the minimum total.](../images/cf-1165e-two-arrays-and-sum-of-functions/1786228698340-823987338.png)

*Sorting the weighted values ascending and b descending, then pairing them directly, gives the minimum total.*

### Code walkthrough

**python**

```python
MOD = 998244353


def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    n = int(data[idx]); idx += 1
    a = list(map(int, data[idx:idx + n])); idx += n
    b = list(map(int, data[idx:idx + n])); idx += n

    # each index i (1-indexed) appears in i * (n - i + 1) different (l, r) ranges
    weighted = []
    for i in range(1, n + 1):
        weight = i * (n - i + 1)
        weighted.append(a[i - 1] * weight)

    weighted.sort()          # ascending
    b.sort(reverse=True)     # descending

    total = 0
    for wa, bv in zip(weighted, b):
        total += wa * bv

    print(total % MOD)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        final long MOD = 998244353L;
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();
        Long[] b = new Long[n];
        for (int i = 0; i < n; i++) b[i] = sc.nextLong();

        long[] weighted = new long[n];
        for (int i = 1; i <= n; i++) {
            long weight = (long) i * (n - i + 1);
            weighted[i - 1] = a[i - 1] * weight;
        }

        Arrays.sort(weighted);
        Arrays.sort(b, Collections.reverseOrder());

        long total = 0;
        for (int i = 0; i < n; i++) {
            total = (total + (weighted[i] % MOD) * (b[i] % MOD)) % MOD;
        }

        System.out.println(total);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 998244353LL;

int main() {
    int n;
    cin >> n;
    vector<long long> a(n), b(n);
    for (auto &v : a) cin >> v;
    for (auto &v : b) cin >> v;

    vector<long long> weighted(n);
    for (int i = 1; i <= n; i++) {
        long long weight = (long long)i * (n - i + 1);
        weighted[i - 1] = a[i - 1] * weight;
    }

    sort(weighted.begin(), weighted.end());
    sort(b.rbegin(), b.rend());

    long long total = 0;
    for (int i = 0; i < n; i++) {
        total = (total + (weighted[i] % MOD) * (b[i] % MOD)) % MOD;
    }

    cout << total << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already reduces the problem to computing n weights, sorting two lists, and summing n products, all of which are already close to the fastest possible way to solve this problem. There is no meaningful algorithmic work left to remove, since sorting is required to apply the rearrangement inequality correctly.

> **Why There Is Nothing Left to Improve**
> 
> Every index's weight must be computed at least once, and the rearrangement inequality fundamentally requires the two sequences to be sorted in opposite directions, which is already exactly what the optimized method does.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every ordering of b) | O(n factorial times n cubed) | O(n) | Completely infeasible beyond the tiniest arrays. |
| Optimized (weighted pairing via rearrangement inequality) | O(n log n) | O(n) | The expected answer, using a fixed weight per index and optimal sorting. |

---

## 12. Key Takeaways

The core idea is realizing that a seemingly complicated double sum over every range collapses into a simple fixed weight per index, after which the rearrangement inequality directly gives the optimal pairing.

### Common Mistakes

- Forgetting to compute the correct appearance weight for each index, which requires counting both how many valid left endpoints and right endpoints include that index.
- Taking the modulo too early, during the sorting or pairing decisions, instead of only at the very end, since the problem explicitly requires minimizing the true value, not the remainder.
- Sorting both sequences in the same direction instead of opposite directions, which would maximize rather than minimize the sum of products.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | Only one possible range exists, and no reordering is possible, so the answer is simply a_1 times b_1. |
| All values in a are identical | The weights alone determine the ordering needed for b, since every weighted value differs only by the shared multiplier. |
| All values in b are identical | Reordering has no effect at all, since every possible pairing produces the exact same sum. |
| Very large n and large values | The final sum can be extremely large before taking the modulo, requiring a wide enough integer type during computation. |

### Interview Tips

This problem is a strong test of whether a candidate can simplify an apparently complicated aggregate sum into a per-element weight before reaching for a pairing strategy. Explicitly invoking the rearrangement inequality by name, and briefly justifying why swapping a suboptimal pair always helps, shows a clear and confident understanding of the underlying mathematics.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid the double sum entirely, think about how many ranges each individual index actually belongs to.  
> If they say why does pairing large with small minimize the sum, think about what happens if you swap two mismatched pairings and compare the totals directly.  
> If they say what if you needed to maximize the sum instead, think about how sorting both sequences in the same direction would achieve that instead.

### Interview Follow up Questions

- How would the solution change if you needed to maximize the total instead of minimizing it?
- How would you adapt this approach if both arrays a and b could be reordered, not just b?
- Can you prove the rearrangement inequality itself, showing why an adjacent swap of a suboptimal pairing always helps?

### Pattern Connections

- Any problem where a complicated sum over many overlapping ranges can be rewritten as a sum of per-element contributions with fixed weights.
- Rearrangement inequality problems in general, where pairing two sequences optimally always involves sorting them in opposite directions to minimize, or the same direction to maximize.
- Contribution counting problems, where figuring out how many times each element is counted across all valid ranges simplifies an otherwise expensive computation.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting, using O(n) space to store the computed weights.

---

## 13. Final Summary

- Pattern: contribution counting combined with the rearrangement inequality.
- Core Idea: each index contributes to a fixed number of ranges, turning the double sum into a simple weighted pairing problem solvable by sorting in opposite directions.
- Time: O(n log n) for the optimized method. O(n factorial times n cubed) for the brute force method.
- Space: O(n) for both methods.
- Most Important Observation: index i belongs to exactly i times n minus i plus 1 ranges, giving a fixed, precomputable weight per index.
- Interview Difficulty: intermediate, a clean example of contribution counting paired with a classic sorting based inequality.
- One line memory trick: weight each index by its range count, then sort opposite ways and pair to minimize.

---

# Practice in the code editor

## Problem

You are given two arrays a and b, both of length n.

Define the function f(l, r) = a_l * b_l + a_{l+1} * b_{l+1} + ... + a_r * b_r, that is, the sum of a_i * b_i over all indices i with l <= i <= r.

Your task is to reorder the elements of array b (you may choose any order of its elements) so that the value of the sum of f(l, r) over all pairs 1 <= l <= r <= n is as small as possible. The array a must stay as it is.

Since the answer can be very large, print it modulo 998244353. Note that you have to minimize the real value of the sum, not its remainder modulo 998244353.

Input format: The first line contains one integer n. The second line contains n integers a_1, a_2, ..., a_n. The third line contains n integers b_1, b_2, ..., b_n.

Output format: Print a single integer, the minimum possible value of the sum modulo 998244353.

## Examples

**Example 1**

```
Input:  n = 2, a = [1,3], b = [4,2]
Output: 20
```

Keep b in the order [4,2]: f(1,1) = 1*4 = 4, f(2,2) = 3*2 = 6 and f(1,2) = 4 + 6 = 10, for a total of 20. The other order [2,4] gives 2 + 12 + 14 = 28, so the minimum is 20.
**Example 2**

```
Input:  n = 5, a = [1,8,7,2,4], b = [9,7,2,9,3]
Output: 646
```

Index i appears in i * (n - i + 1) segments, so the sum equals the sum of a_i * i * (n - i + 1) * b_i. These coefficients are 5, 64, 63, 16, 20. Pairing the largest b values with the smallest coefficients gives 5*9 + 16*9 + 20*7 + 63*3 + 64*2 = 45 + 144 + 140 + 189 + 128 = 646.
**Example 3**

```
Input:  n = 1, a = [1000000], b = [1000000]
Output: 757402647
```

The only segment is f(1,1) = 10^12, and 10^12 modulo 998244353 is 757402647.

## Constraints

- `1 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^6`
- `1 <= b_i <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Position i appears in i * (n - i + 1) of the segments [l, r].

</details>

<details><summary>Hint 2</summary>

So the total equals the sum of a_i * b_i * i * (n - i + 1). Call w_i = a_i * i * (n - i + 1).

</details>

<details><summary>Hint 3</summary>

To minimise the sum of w_i * b_i, sort w ascending and b descending, then pair them. Only take the modulo after choosing the pairing.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
1 8 7 2 4
9 7 2 9 3
```

Expected output:

```
646
```
**Test 2**

Input:

```
1
1000000
1000000
```

Expected output:

```
757402647
```

