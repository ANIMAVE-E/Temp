# k-Tree

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: trees, dynamic-programming, combinatorics · Category: Trees

> Count root paths of total weight n in a k-ary weighted tree that include at least 1 edge of weight at least d, using complementary counting with a step counting dynamic program.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-431c-k-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-431c-k-tree

## Problem Statement

Consider an infinite rooted tree where every single node has exactly k children, and the edges connecting a node to its k children carry the distinct weights 1 through k, 1 weight per child. Count how many paths, starting at the root, have a total edge weight summing to exactly n, and additionally include at least 1 edge with weight at least d somewhere along the path. Report this count modulo 1,000,000,007.

![Every root path in this tree is an ordered sequence of edge weights between 1 and k, and the goal is to count those summing to n that include at least 1 large enough edge.](../images/cf-431c-k-tree/1786434229479-941824090.png)

*Every root path in this tree is an ordered sequence of edge weights between 1 and k, and the goal is to count those summing to n that include at least 1 large enough edge.*

| Field | Detail |
|---|---|
| Problem Summary | Count root paths of total weight n in a k-ary weighted tree that include at least 1 edge of weight at least d, modulo 1,000,000,007. |
| Input | The 3 integers n, k, and d. |
| Output | The count of qualifying paths, taken modulo 1,000,000,007. |
| Constraints | n can be large enough that directly exploring every possible path is far too slow. |
| Requirements | A path's total weight is the sum of its edge weights, and it must include at least 1 edge with weight at least d. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Complementary counting combined with a step counting dynamic program, recognizing that counting paths with at least 1 large edge is easiest by subtracting the count of paths avoiding large edges entirely from the count of every valid path. |
| Difficulty | Intermediate |
| Tags | Trees, Dynamic Programming, Combinatorics |
| Interview Focus | Recognizing that an at least 1 condition is usually easier to count by subtracting its complement, none at all, from the total, then reducing both counts to the same underlying counting subproblem. |

---

## Understand the Problem

Since every root path is simply an ordered sequence of edge weights, each between 1 and k, whose sum equals n, counting every such path is a classic step counting question, similar to counting the number of ways to climb a staircase using steps of varying allowed sizes. The extra requirement of including at least 1 edge weighing at least d is most easily handled by counting every valid path first, then separately counting the paths that manage to avoid any edge that large, and subtracting the second count from the first.

> **A Simple Way to Picture This**
> 
> Picture climbing a staircase of height n using steps of size 1 through k, and asking how many ways include at least 1 unusually large step, easiest to answer by first counting every way to climb it, then subtracting the ways that only ever used small steps.

---

## Understand with Examples

### Example: n equals 3, k equals 3, d equals 2

Every path summing to 3 using edges of weight 1 through 3 includes the sequences 1 then 1 then 1, 1 then 2, 2 then 1, and 3 alone, giving 4 total valid paths. Among these, only the sequence 1 then 1 then 1 avoids ever using an edge of weight at least 2, leaving 3 paths that do include such an edge, the final answer here.

![Counting every valid path and separately counting the paths that avoid large edges entirely, then subtracting, gives the final answer.](../images/cf-431c-k-tree/1786434231868-179116724.png)

*Counting every valid path and separately counting the paths that avoid large edges entirely, then subtracting, gives the final answer.*

### Example: why complementary counting helps here

Directly counting paths that include at least 1 large edge is awkward, since that edge could appear at any position along the path, but counting paths that avoid large edges entirely is a simpler, more restricted version of the very same step counting question, using a smaller maximum step size.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a root path summing to n is exactly an ordered sequence of steps, each between 1 and k, adding up to n.  
>   
> Observation 2: the number of such sequences for a given total and a given maximum step size can be computed with a simple dynamic program, building up from smaller totals.  
>   
> Observation 3: counting paths with at least 1 edge weighing at least d directly is awkward, since that edge could sit anywhere along the path.  
>   
> Observation 4: instead, counting every valid path using steps up to k, then separately counting paths using only steps up to d minus 1, isolates exactly the paths that avoid large edges entirely.  
>   
> Observation 5: subtracting this second count from the first correctly leaves only the paths that include at least 1 edge weighing at least d.

![Running the same step counting dynamic program twice, once with the full step range and once restricted below d, and subtracting the results, gives the final answer.](../images/cf-431c-k-tree/1786434233746-741206111.png)

*Running the same step counting dynamic program twice, once with the full step range and once restricted below d, and subtracting the results, gives the final answer.*

This turns the problem into 2 runs of the same dynamic program, followed by a single subtraction.

---

## Brute Force Solution

A brute force approach might recursively explore every possible sequence of edge weights directly, checking along the way whether at least 1 edge weighing at least d has been used, and counting every sequence that sums to exactly n while satisfying this condition.

### Step by step algorithm

- Starting from a remaining total of n, try every possible next edge weight from 1 to k.
- Track whether an edge weighing at least d has been used so far along the current sequence.
- Recursively continue exploring with the reduced remaining total after choosing each edge weight.
- When the remaining total reaches exactly 0, count this sequence if an edge weighing at least d was used somewhere along it.
- Report the total count of qualifying sequences found across the entire exploration.

![Exploring every possible sequence of edge weights directly repeats work that a dynamic program computed just twice would avoid entirely.](../images/cf-431c-k-tree/1786434235637-378253779.png)

*Exploring every possible sequence of edge weights directly repeats work that a dynamic program computed just twice would avoid entirely.*

**python**

```python
def brute_force(n, k, d):
    count = 0

    def rec(remaining, used_large):
        nonlocal count
        if remaining == 0:
            if used_large:
                count += 1
            return
        for step in range(1, min(k, remaining) + 1):
            rec(remaining - step, used_large or step >= d)

    rec(n, False)
    return count
```

**java**

```java
static int bruteForce(int n, int k, int d) {
    // Explore every possible sequence of edge weights directly,
    // far too slow once n grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int k, int d) {
    // Explore every possible sequence of edge weights directly,
    // far too slow once n grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible sequence of edge weights is explored directly, guaranteeing correctness by exhaustive search.
- Tracking whether a large edge has already been used matches the problem's own condition exactly.
- This approach works correctly on tiny values of n, but the number of possible sequences grows explosively as n grows.

---

## Analyze the Brute Force

Exploring every possible sequence of edge weights means the total number of sequences grows exponentially with n, which becomes impractical well before the given limits are reached, especially since the underlying step counting question can already be answered efficiently with a simple dynamic program, without ever needing to enumerate individual sequences.

> **Time and Space Complexity**
> 
> Time: exponential in n, from exploring every possible sequence.  
> Space: O(n), for the recursion depth.

This motivates computing the step counting dynamic program directly, once for the full range and once for the restricted range.

---

## Optimize the Solution

Build a dynamic programming table counting how many ordered sequences of steps, each between 1 and some maximum step size, sum to every total from 0 up to n. Run this once using the full step size k to get the total count of valid paths, and run it again using a maximum step size of d minus 1 to get the count of paths that avoid any large edge entirely. Subtract the second result from the first, adjusting for the modulus.

![Running the same dynamic program with 2 different maximum step sizes, then subtracting, replaces exploring every possible sequence directly.](../images/cf-431c-k-tree/1786434239189-982374280.png)

*Running the same dynamic program with 2 different maximum step sizes, then subtracting, replaces exploring every possible sequence directly.*

- Set up a table where the count for a total of 0 is 1, representing the empty sequence.
- For every total from 1 up to n, sum the counts from every smaller total reachable by subtracting a single allowed step size.
- Run this table building process once using step sizes from 1 up to k, reading off the count for total n.
- Run it again using step sizes from 1 up to d minus 1, reading off the count for total n.
- Subtract the second count from the first, taking the result modulo 1,000,000,007 and adjusting for a possible negative remainder.

---

## Optimized Solution

### Dry run for n equals 3, k equals 3, d equals 2

Using step sizes 1 through 3, the counts for totals 0 through 3 build up to 1, 1, 2, and 4. Using step sizes restricted to just 1, since d minus 1 equals 1, the counts for totals 0 through 3 build up to 1, 1, 1, and 1. Subtracting 1 from 4 gives 3, matching the earlier walkthrough exactly.

### Why This Works

Since every path summing to n corresponds exactly to an ordered sequence of steps between 1 and k, the dynamic program correctly counts every such sequence by building up smaller totals into larger ones, and restricting the maximum step size to d minus 1 correctly isolates exactly the sequences that never use a step of d or more, so subtracting this restricted count from the full count leaves precisely the sequences that include at least 1 step of d or more, matching the problem's own requirement exactly.

### Code walkthrough

**python**

```python
MOD = 1_000_000_007

def count_ways(n, max_step):
    dp = [0] * (n + 1)
    dp[0] = 1
    for total in range(1, n + 1):
        for step in range(1, min(max_step, total) + 1):
            dp[total] = (dp[total] + dp[total - step]) % MOD
    return dp[n]

def solve(n, k, d):
    total_paths = count_ways(n, k)
    paths_without_large_edge = count_ways(n, d - 1)
    return (total_paths - paths_without_large_edge) % MOD
```

**java**

```java
static final int MOD = 1_000_000_007;

static long countWays(int n, int maxStep) {
    long[] dp = new long[n + 1];
    dp[0] = 1;
    for (int total = 1; total <= n; total++) {
        for (int step = 1; step <= Math.min(maxStep, total); step++) {
            dp[total] = (dp[total] + dp[total - step]) % MOD;
        }
    }
    return dp[n];
}

static long solve(int n, int k, int d) {
    long totalPaths = countWays(n, k);
    long pathsWithoutLargeEdge = countWays(n, d - 1);
    return ((totalPaths - pathsWithoutLargeEdge) % MOD + MOD) % MOD;
}
```

**cpp**

```cpp
const long long MOD = 1'000'000'007;

long long countWays(int n, int maxStep) {
    vector<long long> dp(n + 1, 0);
    dp[0] = 1;
    for (int total = 1; total <= n; total++) {
        for (int step = 1; step <= min(maxStep, total); step++) {
            dp[total] = (dp[total] + dp[total - step]) % MOD;
        }
    }
    return dp[n];
}

long long solve(int n, int k, int d) {
    long long totalPaths = countWays(n, k);
    long long pathsWithoutLargeEdge = countWays(n, d - 1);
    return ((totalPaths - pathsWithoutLargeEdge) % MOD + MOD) % MOD;
}
```

---

## Further Optimization (If Possible)

Since building the dynamic programming table already takes time proportional to n multiplied by the maximum step size, and this is run only twice, this approach already runs efficiently within the given limits, leaving no meaningful further optimization necessary.

> **Why There Is Only One Real Rule Here**
> 
> Every total from 0 up to n must be computed at least once to build up to the final answer, so no approach can skip fewer than that many table entries.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every possible sequence) | Exponential in n | O(n), for the recursion depth | Correct only for tiny n, hopelessly slow otherwise. |
| Dynamic program run twice, then subtract | O(n times k) | O(n), for the dynamic programming table | The expected and correct approach, exploiting complementary counting. |

---

## Key Takeaways

The core idea is that an at least 1 condition is usually easiest to count by subtracting its complement from the total, reducing both counts to the exact same underlying step counting dynamic program, just with a different maximum step size.

### Common Mistakes

- Forgetting to apply the modulus during the dynamic program's accumulation, allowing values to grow far too large.
- Mishandling the subtraction step, producing a negative remainder instead of correctly wrapping it back into the valid modulus range.
- Using the wrong maximum step size for the restricted count, forgetting it should be d minus 1, not d itself.
- Recomputing the dynamic program from scratch for both counts instead of reusing the same table building logic with a different parameter.

### Edge Cases

| Case | Detail |
|---|---|
| d equal to 1 | Correctly results in every valid path qualifying, since every edge weight is automatically at least 1. |
| d greater than k | Correctly results in a count of 0, since no edge could ever reach a weight that large. |
| n smaller than d | Correctly results in a count of 0, since no single edge weighing at least d could ever fit within such a small total. |
| k equal to 1 | Correctly handled, since only 1 possible path exists at all, using edges of weight 1 repeated n times. |

### Interview Tips

This problem rewards recognizing complementary counting as the natural strategy whenever a condition is phrased as at least 1, since directly tracking where that 1 qualifying element appears is usually far more awkward than counting its absence instead. Clearly explaining why the restricted step counting dynamic program with a smaller maximum step size exactly captures the complement demonstrates a solid grasp of this counting strategy.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed paths with at least 2 large edges instead of just 1, think about how complementary counting alone would no longer suffice, and a more detailed tracking of large edge counts would be needed.  
>   
> If they say what if edge weights were not guaranteed distinct per node, think about how the underlying step counting dynamic program would need to account for repeated step sizes differently.  
>   
> If they say can you answer this for many different values of d on the same n and k, think about how the total path count only ever needs to be computed once and reused.

### Interview Follow up Questions

- How would this approach change if you needed paths with at least 2 edges weighing at least d, instead of just 1?
- How would you answer this question efficiently for several different values of d, given the same n and k?
- What would change if edge weights were not guaranteed to be distinct integers from 1 to k?
- How would you adapt this approach to count paths whose total weight falls within a range, rather than exactly n?

### Pattern Connections

- Complementary counting, a foundational technique whenever a condition phrased as at least 1 is easier to count through its opposite.
- Step counting dynamic programming, a widely applicable pattern for counting ordered sequences of bounded steps summing to a target.
- Modular arithmetic bookkeeping, a common necessity whenever counts can grow far too large to represent directly.

> **Complexity Summary**
> 
> The dynamic program run twice, then subtract approach runs in O(n times k) time, using O(n) space for the dynamic programming table.

---

## Final Summary

- Pattern: complementary counting combined with a step counting dynamic program.
- Core Idea: subtracting the count of paths that avoid large edges entirely from the count of every valid path leaves exactly the paths satisfying the requirement.
- Time: O(n times k), from running the dynamic program twice.
- Space: O(n), for the dynamic programming table.
- Most Important Observation: an at least 1 condition is usually easiest counted by subtracting its complement from the total.
- Interview Difficulty: intermediate, a clean introduction to complementary counting paired with step counting dynamic programming.
- One line memory trick: count every path with steps up to k, subtract the count using steps up to d minus 1.

---

# Practice in the code editor

## Problem

A k-tree is an infinite rooted tree where every vertex has exactly k children, and the k edges going from a vertex to its children have weights 1, 2, 3, ..., k.

Dima wants to know: how many paths of total weight n start at the root of a k-tree, go down the tree, and contain at least one edge of weight at least d? The total weight of a path is the sum of the weights of its edges.

Since every vertex has one child edge of each weight, a downward path from the root is the same as an ordered sequence of edge weights, each between 1 and k. So you are counting the ordered sequences of integers from 1 to k that sum to n and contain at least one value of d or more.

As the number of paths can be large, print it modulo 1000000007 (10^9 + 7).

Hint: count all paths of weight n using weights 1..k, and subtract the paths that use only weights 1..d-1.

Input format: a single line with three integers n, k and d.

Output format: print one integer, the number of such paths modulo 1000000007.

## Examples

**Example 1**

```
Input:  n = 3, k = 3, d = 2
Output: 3
```

The paths of weight 3 are 3, 2+1, 1+2 and 1+1+1. All except 1+1+1 contain an edge of weight at least 2, so the answer is 3.
**Example 2**

```
Input:  n = 4, k = 3, d = 3
Output: 2
```

The paths of weight 4 that use an edge of weight 3 are 3+1 and 1+3.
**Example 3**

```
Input:  n = 1, k = 1, d = 1
Output: 1
```

The only path is a single edge of weight 1, and 1 >= d.

## Constraints

- `1 <= n, k <= 100`
- `1 <= d <= k`

## Hints

<details><summary>Hint 1</summary>

A root path summing to n is an ordered sequence of steps between 1 and k.

</details>

<details><summary>Hint 2</summary>

Count every valid path with a step counting dynamic program using max step k.

</details>

<details><summary>Hint 3</summary>

Subtract the count using max step d - 1, which counts paths avoiding any large edge.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k, d;
    cin >> n >> k >> d;

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt(), d = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k, d = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [n, k, d] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 3 2
```

Expected output:

```
3
```

