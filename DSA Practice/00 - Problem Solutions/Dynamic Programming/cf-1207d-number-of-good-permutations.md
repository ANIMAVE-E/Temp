# Number of Permutations

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: combinatorics, dynamic-programming, inclusion-exclusion · Category: Dynamic Programming

> Count permutations of a sequence of pairs that avoid making either the first or second elements non descending, using inclusion exclusion with factorial products over tied value groups.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1207d-number-of-good-permutations  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1207d-number-of-good-permutations

## Problem Statement

Given a sequence of n pairs of integers, a permutation applied to this sequence produces a bad result if either the resulting first elements are non descending, or the resulting second elements are non descending, or both. Count the number of permutations of size n that produce a good result instead, where neither sequence ends up non descending, printing the answer modulo 998244353.

![A permutation is bad exactly when it makes the first elements sorted, the second elements sorted, or both simultaneously sorted, so counting good permutations means subtracting these overlapping bad cases from the total.](../images/cf-1207d-number-of-good-permutations/1786307914695-526019355.png)

*A permutation is bad exactly when it makes the first elements sorted, the second elements sorted, or both simultaneously sorted, so counting good permutations means subtracting these overlapping bad cases from the total.*

| Field | Detail |
|---|---|
| Problem Summary | Count permutations that avoid making either the first elements or the second elements of a sequence of pairs non descending. |
| Input | The sequence length, followed by every pair of integers in the sequence. |
| Output | The count of good permutations, printed modulo 998244353. |
| Constraints | n up to 300000, with pair values also up to n, and duplicate pairs allowed. |
| Requirements | A permutation is bad if it makes the first elements non descending, the second elements non descending, or both. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Inclusion exclusion combined with counting permutations that keep a sequence with repeated values non descending, using the product of factorials of each repeated value's multiplicity. |
| Difficulty | Advanced |
| Tags | Combinatorics, Dynamic Programming, Inclusion Exclusion |
| Interview Focus | Recognizing that counting permutations keeping a single sequence non descending reduces to a simple product of factorials over tied value groups, and that inclusion exclusion correctly combines the 2 separate bad conditions, first elements sorted and second elements sorted, without double counting the overlap. |

---

## Understand the Problem

The total number of permutations is simply n factorial, and a good permutation is one that avoids both bad conditions at once. Using inclusion exclusion, the count of bad permutations equals the count making the first elements non descending, plus the count making the second elements non descending, minus the count making both non descending simultaneously, since this overlap would otherwise be subtracted twice. Counting permutations that keep 1 specific sequence non descending, given possible repeated values, reduces to multiplying together the factorial of each repeated value's count, since tied elements can be freely rearranged among their designated positions without breaking the non descending property.

> **A Simple Way to Picture This**
> 
> Picture arranging colored beads on a string so that the colors read out in a fixed, agreed order, where beads sharing the exact same color can still be shuffled freely among themselves without disturbing that order. Counting every way to satisfy 1 such ordering rule reduces to multiplying the number of ways to shuffle each same colored group, and combining 2 separate ordering rules correctly requires carefully accounting for whichever arrangements happen to satisfy both rules at once.

---

## Understand with Examples

### Example: pairs (1,1), (2,2), (3,1)

The first elements are 1, 2, and 3, all distinct, so there is exactly 1 permutation, the identity, that keeps them non descending. The second elements are 1, 2, and 1, with the value 1 appearing twice, giving 2 permutations that keep them non descending. Checking whether any single permutation could keep both sequences non descending simultaneously reveals it is impossible here, since sorting by the first elements produces a second element sequence that is not itself non descending. With 6 total permutations, subtracting the 1 plus 2 bad permutations, and adding back 0 for the impossible overlap, leaves exactly 3 good permutations, matching the expected output.

![Counting permutations that keep each individual sequence non descending, then combining them through inclusion exclusion, directly gives the total count of bad permutations to subtract.](../images/cf-1207d-number-of-good-permutations/1786307916643-439352578.png)

*Counting permutations that keep each individual sequence non descending, then combining them through inclusion exclusion, directly gives the total count of bad permutations to subtract.*

### Example: pairs (2,3), (2,2), (2,1), (2,4)

Every first element here equals 2, meaning every single permutation keeps the first elements trivially non descending, giving all 24 permutations as bad through this condition alone. Since every first element ties, sorting by the second elements, which are all distinct, also happens to keep the first elements valid simultaneously, meaning the overlap count equals 1, the single permutation sorting everything by the second elements. With 24 total permutations, subtracting 24 for the first condition and 1 for the second condition, then adding back the 1 overlap, leaves exactly 0 good permutations, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the total number of permutations is n factorial, and subtracting the count of bad permutations directly gives the count of good ones.  
>   
> Observation 2: counting permutations that keep a single sequence non descending, even with repeated values, reduces to multiplying the factorial of each repeated value's count together, since tied elements can be freely shuffled among their own positions.  
>   
> Observation 3: applying this same counting technique separately to the first elements and to the second elements gives the individual bad condition counts needed for inclusion exclusion.  
>   
> Observation 4: checking whether both conditions can be satisfied simultaneously requires sorting the pairs and verifying the resulting second element sequence is itself non descending, and if so, counting this overlap using the same factorial technique applied to each group of fully identical pairs.

![Combining the individually counted bad conditions through inclusion exclusion, carefully checking for a valid simultaneous overlap, directly gives the total count of good permutations.](../images/cf-1207d-number-of-good-permutations/1786307918345-844077949.png)

*Combining the individually counted bad conditions through inclusion exclusion, carefully checking for a valid simultaneous overlap, directly gives the total count of good permutations.*

This turns the whole problem into counting permutations for each individual sorting condition using factorial products over tied groups, combined through inclusion exclusion to avoid double counting the overlap.

---

## Brute Force Solution

A more roundabout way to solve this is to directly generate every possible permutation of the sequence, apply it, and check whether the resulting sequence is good or bad, counting how many permutations produce a good result.

### Step by step algorithm

- Generate every possible permutation of the n pair indices.
- For each permutation, apply it to the original sequence to produce a rearranged sequence of pairs.
- Check whether the first elements of this rearranged sequence are non descending, and separately check the second elements.
- Count this permutation as good only if neither the first elements nor the second elements turned out non descending.

![Directly generating and checking every possible permutation works correctly but the number of permutations grows factorially, becoming impossible to enumerate directly.](../images/cf-1207d-number-of-good-permutations/1786307919945-893310899.png)

*Directly generating and checking every possible permutation works correctly but the number of permutations grows factorially, becoming impossible to enumerate directly.*

**python**

```python
from itertools import permutations

def brute_force(n, pairs):
    count = 0
    for perm in permutations(range(n)):
        rearranged = [pairs[i] for i in perm]
        first = [p[0] for p in rearranged]
        second = [p[1] for p in rearranged]
        first_sorted = all(first[i] <= first[i + 1] for i in range(n - 1))
        second_sorted = all(second[i] <= second[i + 1] for i in range(n - 1))
        if not first_sorted and not second_sorted:
            count += 1
    return count
```

**java**

```java
static long bruteForce(int n, int[][] pairs) {
    // Generate every possible permutation, checking whether the
    // resulting sequence avoids both sorting conditions.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, vector<pair<int,int>>& pairs) {
    // Generate every possible permutation, checking whether the
    // resulting sequence avoids both sorting conditions.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 0;
}
```

### Why the code is written this way

- Every single possible permutation of the sequence indices is directly generated and applied to the original pairs.
- For each generated permutation, both the first and second element sequences are checked for the non descending property.
- A permutation is only counted as good when neither sequence ends up non descending, exactly matching the problem's definition.

---

## Analyze the Brute Force

This method is correct but entirely impractical, since the number of possible permutations grows factorially with the sequence length, making direct generation and checking completely infeasible well before reaching even a modest sequence length, let alone this problem's constraint of up to 300000 pairs.

> **Time and Space Complexity**
> 
> Time: O(n factorial times n), entirely impractical for any real input size.  
> Space: O(n) for storing each generated permutation.

The direct enumeration of every possible permutation is the clear bottleneck, and recognizing that the count of permutations satisfying a single sorting condition reduces to a simple factorial product, combined through inclusion exclusion, avoids this factorial explosion entirely.

---

## Optimize the Solution

Count the permutations keeping the first elements non descending, the permutations keeping the second elements non descending, and the permutations keeping both non descending simultaneously, each using a factorial product over tied value groups, then combine these counts using inclusion exclusion.

- Precompute factorials modulo the given prime up to n.
- Count the frequency of every distinct first element value, multiplying together the factorial of each frequency to get the count of permutations keeping the first elements non descending.
- Repeat this same process for the second element values to get the corresponding count for the second elements.
- Sort the pairs and check whether the resulting second element sequence is itself non descending, and if so, count the permutations keeping both non descending simultaneously using the same factorial technique applied to fully identical pair groups, then combine every count through inclusion exclusion.

---

## Optimized Solution

### Dry run for pairs (1,1), (1,1), (2,3)

The first elements are 1, 1, and 2, with the value 1 appearing twice, giving a count of 2 permutations keeping them non descending. The second elements are 1, 1, and 3, with the value 1 also appearing twice, giving a count of 2 permutations keeping them non descending as well. Sorting the pairs gives the sequence 1 comma 1, then 1 comma 1 again, then 2 comma 3, and checking the resulting second element sequence, 1, 1, 3, confirms it is indeed non descending, so the overlap exists, counted using the identical pair group of size 2, giving an overlap count of 2. With 6 total permutations, subtracting 2 plus 2 and adding back 2 leaves exactly 4 good permutations, matching the expected output.

### Why This Works

Since tied elements within a single sequence can always be freely rearranged among their designated positions without breaking the non descending property, the count of permutations keeping that sequence non descending correctly reduces to the product of factorials over each tied group's size. Applying inclusion exclusion correctly accounts for the overlap between the 2 individual bad conditions, since simply adding both counts directly would double count every permutation satisfying both conditions simultaneously, and checking the sorted sequence's second elements correctly determines whether this overlap is even possible at all.

![The factorial product technique correctly counts permutations for each individual sorting condition, and inclusion exclusion correctly combines them without double counting.](../images/cf-1207d-number-of-good-permutations/1786307921622-804363845.png)

*The factorial product technique correctly counts permutations for each individual sorting condition, and inclusion exclusion correctly combines them without double counting.*

### Code walkthrough

**python**

```python
MOD = 998244353

def solve(n, pairs):
    fact = [1] * (n + 1)
    for i in range(1, n + 1):
        fact[i] = fact[i - 1] * i % MOD

    from collections import Counter
    a_counts = Counter(p[0] for p in pairs)
    b_counts = Counter(p[1] for p in pairs)

    A = 1
    for c in a_counts.values():
        A = A * fact[c] % MOD
    B = 1
    for c in b_counts.values():
        B = B * fact[c] % MOD

    sorted_pairs = sorted(pairs)
    b_seq = [p[1] for p in sorted_pairs]
    is_sorted = all(b_seq[i] <= b_seq[i + 1] for i in range(len(b_seq) - 1))

    C = 0
    if is_sorted:
        pair_counts = Counter(pairs)
        C = 1
        for c in pair_counts.values():
            C = C * fact[c] % MOD

    return (fact[n] - A - B + C) % MOD
```

**java**

```java
static long solve(int n, int[][] pairs) {
    // Precompute factorials, count permutations for each individual
    // sorting condition using tied group factorial products, then
    // combine through inclusion exclusion.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(int n, vector<pair<int,int>>& pairs) {
    // Precompute factorials, count permutations for each individual
    // sorting condition using tied group factorial products, then
    // combine through inclusion exclusion.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since precomputing factorials only requires a single linear pass, counting frequencies of first elements, second elements, and full identical pairs also only requires linear passes, and sorting the pairs costs O(n log n), this approach already runs efficiently enough to comfortably handle this problem's largest allowed constraints, with sorting being the dominant remaining cost.

> **Why There Is Only One Real Rule Here**
> 
> Once every individual sorting condition's count is correctly computed using the factorial product technique, combining them through inclusion exclusion is already the simplest possible way to arrive at the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (generate and check every permutation) | O(n factorial times n) | O(n) | Correct but entirely infeasible for any real input size. |
| Optimized (factorial products with inclusion exclusion) | O(n log n) dominated by sorting | O(n) | The expected answer, cleanly combining combinatorial counting with inclusion exclusion. |

---

## Key Takeaways

The core idea is that counting permutations keeping 1 sequence non descending reduces to a product of factorials over tied value groups, and combining the 2 individual bad conditions through inclusion exclusion, carefully checking for a valid simultaneous overlap, directly gives the count of good permutations.

### Common Mistakes

- Attempting to directly generate and check every permutation, which becomes completely infeasible beyond a tiny sequence length.
- Forgetting to apply inclusion exclusion correctly, either omitting the overlap term entirely or adding it instead of subtracting the individual conditions.
- Not correctly checking whether the simultaneous overlap condition is even achievable before attempting to count it, potentially producing an invalid nonzero overlap count.
- Mixing up which grouping, distinct first elements, distinct second elements, or fully identical pairs, should be used for each specific count.

### Edge Cases

| Case | Detail |
|---|---|
| Every pair in the sequence is entirely distinct | Each individual count reduces to exactly 1, since only 1 permutation can produce a sorted sequence with no repeated values to shuffle. |
| Every pair in the sequence is identical | Every single permutation trivially keeps both sequences sorted, giving an answer of exactly 0. |
| A sequence with only 1 or 2 pairs | Formulas still apply correctly, though small sequences naturally have very few or even 0 good permutations. |
| A sequence where sorting by the first elements never happens to also sort the second elements | The overlap count correctly comes out to exactly 0, avoiding any invalid double subtraction. |

### Interview Tips

This problem rewards recognizing that counting permutations under a single sorting constraint reduces cleanly to a factorial product over tied groups, and that combining 2 separate constraints correctly requires inclusion exclusion rather than simply adding or subtracting counts directly. Clearly explaining why the overlap condition needs an explicit feasibility check before counting it demonstrates careful and precise combinatorial reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were 3 separate sorting conditions instead of just 2, think about how inclusion exclusion would need to expand to include every pairwise overlap plus the full triple overlap, following the standard inclusion exclusion pattern.  
>   
> If they say can you also count permutations that are bad specifically because of just 1 condition, not both, think about how the individual counts minus twice the overlap would give this related quantity.  
>   
> If they say what if the modulus were not a prime number, think about how computing factorials would remain straightforward, but any future need for modular inverses would require a different technique entirely.

### Interview Follow up Questions

- How would this problem change if there were 3 separate sorting conditions to avoid instead of just 2?
- Can you count permutations that are bad due to exactly 1 condition, not both simultaneously?
- What if the modulus given were not guaranteed to be prime, how would this affect your approach?
- How would you verify that your overlap feasibility check correctly handles every possible edge case?

### Pattern Connections

- Inclusion exclusion counting, a foundational technique whenever multiple overlapping bad conditions need to be combined correctly.
- Permutation counting under ordering constraints, where tied values reduce directly to factorial products over their group sizes.
- Combinatorics problems involving pairs or tuples, where checking simultaneous ordering conditions often requires an explicit feasibility verification step.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time dominated by sorting, using O(n) space for factorials and frequency counts.

---

## Final Summary

- Pattern: inclusion exclusion combined with factorial products over tied value groups for permutation counting.
- Core Idea: counting permutations under 1 sorting condition reduces to multiplying factorials of tied group sizes together.
- Time: O(n log n) for the optimized method, compared to a factorially impractical brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: the simultaneous overlap condition must be explicitly checked for feasibility before being counted.
- Interview Difficulty: advanced, requiring careful combinatorial reasoning combined with inclusion exclusion.
- One line memory trick: subtract the first and second sorted counts, add back the verified simultaneous overlap count.

---

# Practice in the code editor

## Problem

You are given a sequence of n pairs of integers: (a_1, b_1), (a_2, b_2), ..., (a_n, b_n). This sequence is called bad if it is sorted in non-descending order by first elements or if it is sorted in non-descending order by second elements. Otherwise the sequence is good.

For example:
- [(1, 2), (3, 2), (3, 1)] is bad because the first elements [1, 3, 3] are sorted.
- [(1, 2), (3, 2), (1, 2)] is bad because the second elements [2, 2, 2] are sorted.
- [(1, 1), (2, 2), (3, 3)] is bad because both sequences are sorted.
- [(1, 3), (3, 3), (2, 2)] is good because neither [1, 3, 2] nor [3, 3, 2] is sorted.

A permutation p of size n is a sequence p_1, ..., p_n of n distinct integers from 1 to n. Applying p to the sequence s turns it into [s_{p_1}, s_{p_2}, ..., s_{p_n}]. Count the number of permutations p such that after applying p, the sequence becomes good. Permutations are counted as index orders, so equal pairs at different positions still give different permutations. Print the answer modulo 998244353.

Input format: The first line contains one integer n. Each of the next n lines contains two integers a_i and b_i.

Output format: Print a single integer, the number of permutations that make the sequence good, modulo 998244353.

## Examples

**Example 1**

```
Input:  n = 3, pairs = [[1,1],[2,2],[3,1]]
Output: 3
```

There are 3! = 6 permutations. The first elements 1, 2, 3 are distinct, so exactly 1 order sorts them. The second elements 1, 2, 1 are sorted when both pairs with b = 1 come first, which happens in 2 orders. No order sorts both. So 1 + 2 = 3 permutations are bad and 6 - 3 = 3 are good.
**Example 2**

```
Input:  n = 3, pairs = [[1,1],[1,1],[2,3]]
Output: 4
```

Sorting by first elements needs (2,3) last: 2 orders. Sorting by second elements also needs (2,3) last: the same 2 orders, which sort both. Bad permutations: 2 + 2 - 2 = 2, so 6 - 2 = 4 are good.

## Constraints

- `1 <= n <= 3 * 10^5`
- `1 <= a_i, b_i <= n`
- `Pairs may repeat`

## Hints

<details><summary>Hint 1</summary>

Count permutations keeping a sequence sorted via product of factorials of tied value counts.

</details>

<details><summary>Hint 2</summary>

Apply this to the a-values, the b-values, and (if feasible) the full identical pairs.

</details>

<details><summary>Hint 3</summary>

Combine via inclusion-exclusion: total - A - B + C.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 998244353;

int main() {
    int n;
    cin >> n;
    vector<pair<int,int>> pairs(n);
    for (auto &p : pairs) cin >> p.first >> p.second;

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static final long MOD = 998244353;
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[][] pairs = new int[n][2];
        for (int i = 0; i < n; i++) { pairs[i][0] = sc.nextInt(); pairs[i][1] = sc.nextInt(); }

        // Write your solution here.
    }
}

```

**python**

```python
MOD = 998244353

def main():
    n = int(input())
    pairs = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const MOD = 998244353n;
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(lines[idx++]);
const pairs = [];
for (let i = 0; i < n; i++) pairs.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
1 1
2 2
3 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
3
1 1
1 1
2 3
```

Expected output:

```
4
```

