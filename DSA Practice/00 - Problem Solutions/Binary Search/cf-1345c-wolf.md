# Wolf

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: binary-search, greedy, math · Category: Binary Search

> Find the minimum number of positions to rearrange so a binary search for k over a range succeeds, by simulating the fixed search path and matching mismatched midpoints greedily.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1345c-wolf  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1345c-wolf

## Problem Statement

Wolf has a permutation p of length n and wants to binary search it for the value k over a range from l to r. The search always computes the midpoint of the current range and compares the value there to k, moving right if the midpoint value is smaller, left if it is larger, and succeeding immediately if it matches, regardless of whether p is actually sorted. Before searching, any number d of positions holding values other than k may be chosen and their values freely rearranged among themselves. For each query, find the minimum d needed to make the search succeed, or report that no amount of rearranging can make it succeed.

![Binary search always visits the same sequence of midpoints for a fixed range, regardless of what values sit there.](../images/cf-1345c-wolf/1786229423991-693904137.png)

*Binary search always visits the same sequence of midpoints for a fixed range, regardless of what values sit there.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of positions to rearrange so that a binary search for k over a range from l to r succeeds, or report impossibility. |
| Input | A permutation p of length n, followed by several queries, each giving a range and a target value k. |
| Output | For each query, the minimum number of positions to rearrange, or -1 if impossible. |
| Constraints | n and the number of queries are each up to 200000. |
| Requirements | The position currently holding the value k itself can never be chosen for rearranging. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Deterministic binary search path simulation combined with greedy supply and demand matching. |
| Difficulty | Advanced |
| Tags | Binary Search, Greedy, Math |
| Interview Focus | Recognizing that the sequence of midpoints visited by binary search depends only on positions, not values, which turns the problem into deciding what value each midpoint needs and whether enough of the right values exist to supply them. |

---

## Understand the Problem

Since binary search always computes its midpoint from the current range boundaries alone, the exact sequence of positions it will visit while searching from l to r for the position holding k is entirely fixed in advance, independent of what values are actually stored there. At every visited position other than the one holding k itself, the search needs a value either smaller than k, to be pushed toward the right, or larger than k, to be pushed toward the left, depending on which side of that midpoint the position of k actually lies on.

> **A Simple Way to Picture This**
> 
> Picture a fixed hallway of doors that binary search will always knock on, in a fixed order, no matter what is behind each door. Each door needs either a small gift or a large gift behind it to send the search the correct way. Some doors already have the right kind of gift. Others need to be restocked, and doing so costs one visit for the door itself, plus possibly one more visit to wherever a spare gift of the right kind can be found.

---

## Understand with Examples

### Example: p = 3 1 5 2 7 6 4, query l = 3, r = 4, k = 2

The value 2 sits at position 4. Starting the search at range 3 to 4, the only midpoint visited before reaching position 4 is position 3, which currently holds value 5. Since position 4 lies to the right of position 3, the search needs a value smaller than 2 there to move right, but 5 is larger, so this midpoint is a mismatch. There is no opposite mismatch anywhere else on this short path to pair with, so a value smaller than 2 must be pulled in from elsewhere in the array. Position 2 holds value 1, which is smaller than 2 and lies off the path, so swapping positions 2 and 3 fixes the mismatch. This uses exactly 2 positions, matching the expected answer.

![Every midpoint on the fixed search path needs a specific kind of value, either smaller or larger than k, to send the search the right way.](../images/cf-1345c-wolf/1786229425833-650401615.png)

*Every midpoint on the fixed search path needs a specific kind of value, either smaller or larger than k, to send the search the right way.*

### Example: p = 3 1 5 2 7 6 4, query l = 2, r = 3, k = 5

The value 5 sits at position 3. The single midpoint visited before reaching position 3 already holds a value smaller than 5 exactly where a smaller value is needed, so no rearranging is required at all, giving an answer of 0.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: simulate the binary search path for the query's range toward the position of k, recording, for every midpoint visited before reaching k's own position, whether that midpoint needs a value smaller than k or larger than k.  
>   
> Observation 2: for each such midpoint, check whether the value already there matches what is needed, classifying it as already correct or needing a fix.  
>   
> Observation 3: a midpoint needing a smaller value but currently holding a larger one, and a midpoint needing a larger value but currently holding a smaller one, can be paired up and simply swapped with each other, fixing both at once without needing anything from outside the path.  
>   
> Observation 4: after pairing up as many opposite-type mismatches as possible, any leftover unmatched midpoints must instead be supplied with a correctly-typed value from somewhere outside the path entirely, and this is only possible if enough such values actually exist elsewhere in the permutation.

![Mismatched midpoints needing opposite value types can fix each other directly, leaving only the surplus needing outside help.](../images/cf-1345c-wolf/1786229427526-596836213.png)

*Mismatched midpoints needing opposite value types can fix each other directly, leaving only the surplus needing outside help.*

This turns the whole problem into simulating the fixed search path once per query, classifying each midpoint, pairing up opposite mismatches for free, and checking whether enough external values remain to cover any leftover surplus.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible subset of positions to rearrange, in increasing size order, and for each subset try every possible way of permuting the values within it, checking whether the search then succeeds.

### Step by step algorithm

- Locate the position holding the value k, and confirm it lies within the query's range, otherwise report impossible immediately.
- Try every possible subset size d starting from 0, and for each size, try every subset of that many positions excluding the one holding k.
- For each chosen subset, try every possible permutation of the values currently at those positions.
- Check whether the binary search succeeds under this rearrangement, and report the first size d for which any subset and permutation succeeds.

![Trying every possible subset and permutation of positions eventually finds the minimum rearrangement needed, but at overwhelming cost.](../images/cf-1345c-wolf/1786229429275-187879397.png)

*Trying every possible subset and permutation of positions eventually finds the minimum rearrangement needed, but at overwhelming cost.*

**python**

```python
def f_success(p, l, r, k):
    while l <= r:
        m = (l + r) // 2
        if p[m] == k:
            return True
        elif p[m] < k:
            l = m + 1
        else:
            r = m - 1
    return False


def brute_force(n, p, l, r, k):
    from itertools import combinations, permutations

    pos_k = next(i for i in range(1, n + 1) if p[i] == k)
    if not (l <= pos_k <= r):
        return -1
    others = [i for i in range(1, n + 1) if i != pos_k]
    for d in range(0, len(others) + 1):
        for subset in combinations(others, d):
            values = [p[i] for i in subset]
            for perm in permutations(values):
                new_p = p[:]
                for idx, pos in enumerate(subset):
                    new_p[pos] = perm[idx]
                if f_success(new_p, l, r, k):
                    return d
    return -1
```

**java**

```java
static int bruteForce(int n, int[] p, int l, int r, int k) {
    // Try every subset size, every subset, and every permutation of values within it,
    // checking if the binary search succeeds, returning the first size that works.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<int>& p, int l, int r, int k) {
    // Try every subset size, every subset, and every permutation of values within it,
    // checking if the binary search succeeds, returning the first size that works.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return -1;
}
```

### Why the code is written this way

- Subset sizes are tried in increasing order, guaranteeing the first success found uses the fewest positions possible.
- Every permutation of the chosen subset's values is tried, covering every possible rearrangement.
- The actual binary search is simulated directly against each candidate arrangement to check success.

---

## Analyze the Brute Force

This method is correct, since it tries every possible rearrangement directly. But the number of subsets and permutations grows explosively with n, and with up to 200000 positions and 200000 queries, this approach is entirely impossible beyond the tiniest inputs.

> **Time and Space Complexity**
> 
> Time: super-exponential in n per query, completely infeasible for the given constraints.  
> Space: O(n) per candidate arrangement.

The brute force wastes enormous effort exploring rearrangements that have nothing to do with the fixed search path. Recognizing that only the specific midpoints visited by the search actually matter removes almost the entire search space.

---

## Optimize the Solution

For each query, simulate the deterministic search path directly, classify every midpoint as needing a smaller or larger value, pair up opposite mismatches for free, and check external supply for any leftover surplus.

- Precompute the position of every value in the permutation, and the total count of values smaller than k and larger than k for any k.
- For each query, confirm the position of k lies within the range, otherwise report -1 immediately.
- Simulate the search path, and for each midpoint visited before reaching k's position, classify it as needing a smaller value or a larger value, and check whether it already has one.
- Count how many midpoints of each type are currently mismatched, pair up the smaller of the two mismatch counts against the larger for free, and compute the leftover surplus.
- Check whether enough correctly-typed values exist outside the path to cover the surplus, reporting -1 if not, otherwise report twice the larger of the two mismatch counts.

---

## Optimized Solution

### Dry run for p = 3 1 5 2 7 6 4, query l = 1, r = 7, k = 3

The value 3 sits at position 1. Simulating the search path for range 1 to 7 toward position 1 visits position 4, holding value 2, and then position 2, holding value 1. Since position 1 lies to the left of both, each one needs a value larger than 3, but both currently hold smaller values, so both are mismatches of the same type, needing a larger value. With no opposite-type mismatch available anywhere to pair against, both need values pulled in from outside the path. The array contains four values larger than 3 in total, values 4, 5, 6, and 7, all lying outside the path, more than enough to cover both mismatches. The minimum rearrangement needed is twice the mismatch count, 2 times 2, which is 4, matching the expected answer.

### Why This Works

Since the search path is entirely determined by positions alone, every midpoint's required value type is known in advance without needing to guess. Pairing a midpoint that wrongly holds a large value but needs a small one against a midpoint that wrongly holds a small value but needs a large one lets them swap and fix each other simultaneously, using no outside help at all. Once every such free pairing is exhausted, whatever mismatches remain can only be fixed by pulling in a correctly-typed value from elsewhere in the permutation, and this is only possible if the whole array actually contains enough values of that type outside the path to begin with.

![Pairing opposite mismatches for free, then checking external supply for the surplus, gives the exact minimum rearrangement needed.](../images/cf-1345c-wolf/1786229431070-777557487.png)

*Pairing opposite mismatches for free, then checking external supply for the surplus, gives the exact minimum rearrangement needed.*

### Code walkthrough

**python**

```python
def solve_query(n, p, pos_of, l, r, k):
    pos_k = pos_of[k]
    if pos_k < l or pos_k > r:
        return -1
    good_l = good_g = bad_l = bad_g = 0
    cl, cr = l, r
    while True:
        m = (cl + cr) // 2
        if m == pos_k:
            break
        if pos_k > m:
            if p[m] < k:
                good_l += 1
            else:
                bad_l += 1
            cl = m + 1
        else:
            if p[m] > k:
                good_g += 1
            else:
                bad_g += 1
            cr = m - 1
    diff = bad_l - bad_g
    if diff > 0:
        external_l = (k - 1) - (good_l + bad_g)
        if external_l < diff:
            return -1
    elif diff < 0:
        external_g = (n - k) - (good_g + bad_l)
        if external_g < -diff:
            return -1
    return 2 * max(bad_l, bad_g)
```

**java**

```java
static int solveQuery(int n, int[] p, int[] posOf, int l, int r, int k) {
    int posK = posOf[k];
    if (posK < l || posK > r) return -1;
    int goodL = 0, goodG = 0, badL = 0, badG = 0;
    int cl = l, cr = r;
    while (true) {
        int m = (cl + cr) / 2;
        if (m == posK) break;
        if (posK > m) {
            if (p[m] < k) goodL++; else badL++;
            cl = m + 1;
        } else {
            if (p[m] > k) goodG++; else badG++;
            cr = m - 1;
        }
    }
    int diff = badL - badG;
    if (diff > 0) {
        int externalL = (k - 1) - (goodL + badG);
        if (externalL < diff) return -1;
    } else if (diff < 0) {
        int externalG = (n - k) - (goodG + badL);
        if (externalG < -diff) return -1;
    }
    return 2 * Math.max(badL, badG);
}
```

**cpp**

```cpp
int solveQuery(int n, vector<int>& p, vector<int>& posOf, int l, int r, int k) {
    int posK = posOf[k];
    if (posK < l || posK > r) return -1;
    int goodL = 0, goodG = 0, badL = 0, badG = 0;
    int cl = l, cr = r;
    while (true) {
        int m = (cl + cr) / 2;
        if (m == posK) break;
        if (posK > m) {
            if (p[m] < k) goodL++; else badL++;
            cl = m + 1;
        } else {
            if (p[m] > k) goodG++; else badG++;
            cr = m - 1;
        }
    }
    int diff = badL - badG;
    if (diff > 0) {
        int externalL = (k - 1) - (goodL + badG);
        if (externalL < diff) return -1;
    } else if (diff < 0) {
        int externalG = (n - k) - (goodG + badL);
        if (externalG < -diff) return -1;
    }
    return 2 * max(badL, badG);
}
```

---

## Further Optimization (If Possible)

Simulating the search path for a single query already takes only a logarithmic number of steps, since binary search halves its range every time. With up to 200000 queries, this gives a total time proportional to the number of queries times the logarithm of n, which is already extremely fast and needs no further optimization.

> **Why There Is Only One Real Rule Here**
> 
> Once the path is simulated and its mismatches classified, the entire answer collapses into a handful of arithmetic comparisons. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset and permutation) | Super-exponential in n per query | O(n) per candidate | Correct only for tiny n, hopelessly slow otherwise. |
| Optimized (path simulation with supply and demand matching) | O(q log n) | O(n) for position lookups | The expected answer, one logarithmic path simulation per query. |

---

## Key Takeaways

The core idea is that the binary search path is fully determined by positions alone, so every midpoint's required value type is known in advance, and mismatches can be resolved by pairing opposite types for free before falling back on external supply for any leftover.

### Common Mistakes

- Forgetting to check whether the position of k actually lies within the query's range before doing any further work.
- Not realizing that opposite-type mismatches can fix each other directly without needing any outside values.
- Miscounting how many correctly-typed values are already consumed by good midpoints and mismatched midpoints when computing external supply.
- Forgetting that the position holding k itself can never be included in the rearranged set.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Position of k lies outside the query range | Always -1, regardless of any rearranging. |
| Every midpoint on the path already has the correct value type | The answer is 0, no rearranging needed. |
| Range consists of a single position, exactly where k sits | The answer is 0, since the search succeeds immediately. |
| Mismatches exist but not enough external values of the needed type exist anywhere | The answer is -1, since no rearrangement can ever succeed. |

### Interview Tips

This problem rewards recognizing that binary search's visited positions are entirely predictable in advance, decoupling the path from the actual values stored there. Explaining why opposite-type mismatches can always be resolved for free through direct swaps, and only genuine surplus needs external supply, demonstrates a clear grasp of the underlying supply and demand structure rather than treating the problem as a brute rearrangement search.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you also needed to output the actual rearranged permutation, think about tracking which specific positions were swapped or refilled during the pairing and supply steps.  
>   
> If they say can you answer queries even faster with heavy preprocessing, think about whether the path simulation itself could be sped up using a segment tree or sparse table over midpoint classifications.  
>   
> If they say what if the array were not guaranteed to be a permutation, think about how the value-counting supply and demand argument would need to change to handle duplicate values.

### Interview Follow up Questions

- How would you reconstruct the actual final arrangement of values achieving the minimum d?
- What changes if the array contained duplicate values instead of being a strict permutation?
- Can you answer each query in better than logarithmic time using additional preprocessing?
- How would the approach change if binary search instead used a different midpoint formula, like rounding up instead of down?

### Pattern Connections

- Deterministic path simulation problems, where a process's visited states depend only on structural parameters, not on the actual data values.
- Supply and demand matching problems, where opposite mismatches can be resolved for free before relying on external resources.
- Binary search on structure problems, where reasoning about which midpoints are visited replaces reasoning about the values themselves.

> **Complexity Summary**
> 
> The optimized method runs in O(q log n) time across all queries, using O(n) space for position lookups and value counts.

---

## Final Summary

- Pattern: deterministic binary search path simulation combined with greedy supply and demand matching.
- Core Idea: the binary search path depends only on positions, so every midpoint's required value type is known in advance, and mismatches are resolved by pairing opposite types for free before checking external supply.
- Time: O(q log n) for the optimized method. Super-exponential per query for the brute force.
- Space: O(n) for the optimized method, to store positions and value counts.
- Most Important Observation: opposite-type mismatches always fix each other for free through direct swaps, and only the leftover surplus needs a genuine external value.
- Interview Difficulty: hard, a strong example of decoupling a search process's path from the data driving its decisions.
- One line memory trick: simulate the fixed path, pair opposite mismatches for free, and check if enough spare values remain for the rest.

---

# Practice in the code editor

## Problem

Wolf has found n sheep with tastiness values p_1, p_2, ..., p_n, where p is a permutation of 1..n. Wolf wants to perform binary search on p to find the sheep with tastiness k, but p is not necessarily sorted.

The success of binary search on the range [l, r] for k is denoted f(l, r, k) and is defined as follows:
- if l > r, then f(l, r, k) fails;
- otherwise let m = floor((l + r) / 2), and:
- if p_m = k, then f(l, r, k) is successful;
- if p_m  k, then f(l, r, k) = f(l, m - 1, k).

Cow the Nerd decides to help Wolf. He is given q queries, each consisting of three integers l, r and k. Before the search begins, Cow the Nerd may choose a non-negative integer d and d indices 1 <= i_1 < i_2 < ... < i_d <= n such that p_(i_j) != k for every j. Then he may reorder the elements p_(i_1), ..., p_(i_d) however he likes.

For each query, output the minimum integer d that Cow the Nerd must choose to ensure that f(l, r, k) is successful, or -1 if it is impossible. The queries are independent: the reordering is not actually performed.

Input format: the first line contains an integer t, the number of test cases. For each test case, the first line contains two integers n and q, the second line contains the permutation p_1, ..., p_n, and each of the next q lines contains three integers l, r and k.

Output format: for each test case print one line with q integers separated by spaces, the answers to its queries in order.

## Examples

**Example 1**

```
Input:  t = 1, p = [1,2,3,4,5], queries = [[1,5,4],[1,3,4],[3,4,4]]
Output: 0 -1 0
```

Query 1: m = 3 and p_3 = 3 < 4, so the search moves to [4,5]; then m = 4 and p_4 = 4, success with d = 0. Query 2: the value 4 sits at position 4, outside [1,3], so the search can never find it and the answer is -1. Query 3: m = 3, p_3 = 3 < 4, then [4,4] finds 4, so d = 0.
**Example 2**

```
Input:  t = 1, p = [1], queries = [[1,1,1]]
Output: 0
```

The only position holds 1, the search checks m = 1 and succeeds immediately, so d = 0.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n, q <= 2 * 10^5`
- `p is a permutation of 1..n`
- `1 <= l <= r <= n`
- `1 <= k <= n`
- `The sum of n and the sum of q over all test cases do not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

The sequence of midpoints binary search visits depends only on l, r, and the position of k, never on the actual values.

</details>

<details><summary>Hint 2</summary>

Each visited midpoint needs either a value smaller than k or larger than k, depending on which side of it k's position lies.

</details>

<details><summary>Hint 3</summary>

Mismatched midpoints needing opposite value types can swap with each other for free; only the leftover surplus needs values from outside the path.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, q;
    cin >> n >> q;
    vector<int> p(n + 1), posOf(n + 1);
    for (int i = 1; i <= n; i++) { cin >> p[i]; posOf[p[i]] = i; }
    while (q--) {
        int l, r, k;
        cin >> l >> r >> k;

        // Write your solution here.
        // Simulate the fixed search path, classify mismatches, check supply.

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
        int n = sc.nextInt(), q = sc.nextInt();
        int[] p = new int[n + 1], posOf = new int[n + 1];
        for (int i = 1; i <= n; i++) { p[i] = sc.nextInt(); posOf[p[i]] = i; }
        while (q-- > 0) {
            int l = sc.nextInt(), r = sc.nextInt(), k = sc.nextInt();

            // Write your solution here.
            // Simulate the fixed search path, classify mismatches, check supply.
        }
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    n, q = int(data[idx]), int(data[idx+1]); idx += 2
    p = [0] * (n + 1)
    pos_of = [0] * (n + 1)
    for i in range(1, n + 1):
        p[i] = int(data[idx]); idx += 1
        pos_of[p[i]] = i
    for _ in range(q):
        l, r, k = int(data[idx]), int(data[idx+1]), int(data[idx+2]); idx += 3

        # Write your solution here.
        # Simulate the fixed search path, classify mismatches, check supply.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).map(Number);
let idx = 0;
const n = data[idx++], q = data[idx++];
const p = new Array(n + 1).fill(0);
const posOf = new Array(n + 1).fill(0);
for (let i = 1; i <= n; i++) { p[i] = data[idx++]; posOf[p[i]] = i; }
for (let query = 0; query < q; query++) {
  const l = data[idx++], r = data[idx++], k = data[idx++];

  // Write your solution here.
  // Simulate the fixed search path, classify mismatches, check supply.
}

```

## Sample test cases

**Test 1**

Input:

```
1
5 3
1 2 3 4 5
1 5 4
1 3 4
3 4 4
```

Expected output:

```
0 -1 0
```

