# Pashmak and Parmida's Problem

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, data structures · Category: Divide And Conquer

> Count pairs where an earlier position's forward occurrence count exceeds a later position's backward occurrence count, by precomputing both counts and using a Fenwick tree for efficient pair counting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-459d-pashmak-and-parmida-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-459d-pashmak-and-parmida-problem

## Problem Statement

Given a sequence of n integers, define f of l, r, x as the count of positions between l and r, inclusive, holding the value x. For every index i, let its forward count be f of 1, i, and the value at i, meaning how many times that value has appeared in the prefix ending at i. For every index j, let its backward count be f of j, n, and the value at j, meaning how many times that value appears in the suffix starting at j. Count the number of pairs i less than j such that index i's forward count strictly exceeds index j's backward count.

![Every index carries a forward count based on how many times its value has appeared so far, and a backward count based on how many times its value still appears from that point onward.](../images/cf-459d-pashmak-and-parmida-problem/1786273221390-131742667.png)

*Every index carries a forward count based on how many times its value has appeared so far, and a backward count based on how many times its value still appears from that point onward.*

| Field | Detail |
|---|---|
| Problem Summary | Count pairs of indices i less than j where the forward occurrence count at i exceeds the backward occurrence count at j. |
| Input | An integer n and an array of n integers. |
| Output | A single integer, the total count of qualifying pairs. |
| Constraints | n is up to 1000000, and array values are up to 1000000000. |
| Requirements | The comparison uses each index's own forward or backward occurrence count of its own value, not the raw values themselves. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Precomputing 2 auxiliary count arrays, then counting cross pairs satisfying an inequality using an efficient counting structure processed left to right. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Data Structures |
| Interview Focus | Recognizing that once the forward and backward occurrence counts are precomputed for every index, the problem reduces to counting pairs across 2 different arrays satisfying an inequality, solvable efficiently with a Fenwick tree or a merge sort based technique. |

---

## Understand the Problem

The forward count at any index simply tracks a running tally of how many times that index's own value has been seen so far while scanning left to right, and the backward count similarly tracks how many times that index's own value still appears from that point onward while scanning right to left. Once both of these auxiliary arrays are precomputed in a single linear pass each, the original problem transforms into a pure counting question, how many pairs of positions, with the earlier position's forward count strictly exceeding the later position's backward count, exist across the whole array.

> **A Simple Way to Picture This**
> 
> Picture 2 separate scoreboards being filled in as you walk along the sequence, one counting how many times each value has shown up so far, and another, filled in while walking backward, counting how many times each value is still yet to appear. Once both scoreboards are ready, the real question becomes a straightforward counting puzzle, comparing an earlier scoreboard entry against a later one.

---

## Understand with Examples

### Example: a = [1, 2, 1, 1, 2, 2, 1]

The forward counts, tracking running occurrences left to right, come out to 1, 1, 2, 3, 2, 3, 4. The backward counts, tracking remaining occurrences right to left, come out to 4, 3, 3, 2, 2, 1, 1. Counting every pair of positions i less than j where the forward count at i strictly exceeds the backward count at j gives a total of 8, matching the expected output.

![Comparing every earlier forward count against every later backward count, and counting how many pairs satisfy a strict inequality, directly answers the question.](../images/cf-459d-pashmak-and-parmida-problem/1786273223365-234964334.png)

*Comparing every earlier forward count against every later backward count, and counting how many pairs satisfy a strict inequality, directly answers the question.*

### Example: a = [1, 2, 3, 4, 5]

Since every value in this array is completely distinct, every forward count and every backward count equals exactly 1, since each value appears only once overall. No forward count can ever strictly exceed a backward count when both are always exactly 1, giving a total of 0 qualifying pairs, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the forward count at each index depends only on values seen up to and including that index, computable in a single left to right pass while maintaining a running tally per distinct value.  
>   
> Observation 2: the backward count at each index depends only on values from that index onward, computable in a single right to left pass using the same kind of running tally.  
>   
> Observation 3: once both auxiliary arrays are available, the problem becomes counting pairs of positions where an earlier forward count strictly exceeds a later backward count, which is structurally similar to counting inversions between 2 related sequences.  
>   
> Observation 4: processing positions from left to right while maintaining a structure that can quickly report how many previously seen forward count values exceed a given threshold allows every position's contribution to the total to be computed efficiently as it is encountered.

![Precomputing both auxiliary count arrays first, then scanning left to right while efficiently querying and inserting into a counting structure, computes every qualifying pair's contribution.](../images/cf-459d-pashmak-and-parmida-problem/1786273225051-893298919.png)

*Precomputing both auxiliary count arrays first, then scanning left to right while efficiently querying and inserting into a counting structure, computes every qualifying pair's contribution.*

This turns the whole problem into 2 preprocessing passes to build the forward and backward count arrays, followed by a single scan using an efficient counting structure that, for every position, first queries how many previously inserted forward counts exceed the current position's backward count, then inserts the current position's own forward count for future queries.

---

## Brute Force Solution

A more roundabout way to solve this is to compute the forward and backward count arrays first, then check every possible pair of positions directly, counting how many satisfy the required strict inequality.

### Step by step algorithm

- Scan the array left to right, maintaining a running tally per distinct value, to build the forward count array.
- Scan the array right to left, maintaining a similar running tally, to build the backward count array.
- For every possible pair of positions with the earlier position first, check whether the earlier position's forward count strictly exceeds the later position's backward count.
- Sum up the total count of pairs satisfying this condition.

![Checking every possible pair of positions directly finds the answer, but at overwhelming cost as the array grows large.](../images/cf-459d-pashmak-and-parmida-problem/1786273226732-494054455.png)

*Checking every possible pair of positions directly finds the answer, but at overwhelming cost as the array grows large.*

**python**

```python
def brute_force(a):
    n = len(a)
    f = [0] * n
    seen = {}
    for i in range(n):
        seen[a[i]] = seen.get(a[i], 0) + 1
        f[i] = seen[a[i]]

    g = [0] * n
    seen2 = {}
    for j in range(n - 1, -1, -1):
        seen2[a[j]] = seen2.get(a[j], 0) + 1
        g[j] = seen2[a[j]]

    total = 0
    for i in range(n):
        for j in range(i + 1, n):
            if f[i] > g[j]:
                total += 1
    return total
```

**java**

```java
static long bruteForce(int[] a) {
    // Build forward and backward count arrays, then check every pair directly.
    // Omitted here for brevity, mirrors the nested enumeration described above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a) {
    // Build forward and backward count arrays, then check every pair directly.
    // Omitted here for brevity, mirrors the nested enumeration described above.
    return 0;
}
```

### Why the code is written this way

- The forward count array is built with a single left to right pass, tracking a running tally per distinct value.
- The backward count array is built with a single right to left pass, using the same tracking technique.
- Every possible pair of positions is then checked directly against the required strict inequality, accumulating the total count.

---

## Analyze the Brute Force

This method is correct, since it checks every possible pair directly after correctly building both auxiliary arrays, but the number of pairs grows quadratically with n, making this final counting step infeasible once n grows large, especially given n can reach up to 1000000.

> **Time and Space Complexity**
> 
> Time: O(n squared) for the pairwise counting step, infeasible for large n.  
> Space: O(n) for the auxiliary count arrays.

Building the auxiliary arrays is already efficient, but the final pairwise counting step wastes enormous effort checking every combination individually, when an efficient counting structure processed in a single pass can compute the exact same total far faster.

---

## Optimize the Solution

Build the forward and backward count arrays as before, then use a Fenwick tree to efficiently count qualifying pairs in a single left to right pass.

- Build the forward count array with a single left to right pass, and the backward count array with a single right to left pass.
- Initialize an empty Fenwick tree sized to accommodate every possible count value.
- Scan positions from left to right, and at each position, first query the Fenwick tree for how many previously inserted forward counts exceed the current position's backward count.
- Add this query result to the running total, then insert the current position's own forward count into the Fenwick tree for future queries.

---

## Optimized Solution

### Dry run for a = [1, 2, 1, 1, 2, 2, 1]

With forward counts 1, 1, 2, 3, 2, 3, 4 and backward counts 4, 3, 3, 2, 2, 1, 1, scanning left to right and using the Fenwick tree, each position first queries how many previously inserted forward counts exceed its own backward count, then inserts its own forward count. Accumulating these query results across all 7 positions gives a total of 8, matching the expected output.

### Why This Works

Since a Fenwick tree supports both inserting a value and querying how many inserted values exceed a given threshold in logarithmic time, processing positions strictly left to right, querying before inserting at each step, correctly ensures that every query only ever considers forward counts from genuinely earlier positions, exactly matching the required condition that the forward count index comes before the backward count index.

![Querying the Fenwick tree before inserting the current position's own forward count guarantees every comparison correctly respects the required index ordering.](../images/cf-459d-pashmak-and-parmida-problem/1786273228339-771850013.png)

*Querying the Fenwick tree before inserting the current position's own forward count guarantees every comparison correctly respects the required index ordering.*

### Code walkthrough

**python**

```python
class Fenwick:
    def __init__(self, size):
        self.n = size
        self.tree = [0] * (size + 1)

    def update(self, i, delta=1):
        while i <= self.n:
            self.tree[i] += delta
            i += i & (-i)

    def query(self, i):
        s = 0
        while i > 0:
            s += self.tree[i]
            i -= i & (-i)
        return s

    def query_range(self, l, r):
        if l > r:
            return 0
        return self.query(r) - self.query(l - 1)


def solve(a):
    n = len(a)
    f = [0] * n
    seen = {}
    for i in range(n):
        seen[a[i]] = seen.get(a[i], 0) + 1
        f[i] = seen[a[i]]

    g = [0] * n
    seen2 = {}
    for j in range(n - 1, -1, -1):
        seen2[a[j]] = seen2.get(a[j], 0) + 1
        g[j] = seen2[a[j]]

    bit = Fenwick(n)
    total = 0
    for k in range(n):
        total += bit.query_range(g[k] + 1, n)
        bit.update(f[k])
    return total
```

**java**

```java
static long solve(int[] a) {
    // Build forward and backward count arrays, then scan left to right
    // using a Fenwick tree to query and insert forward counts efficiently.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(vector<int>& a) {
    // Build forward and backward count arrays, then scan left to right
    // using a Fenwick tree to query and insert forward counts efficiently.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since building the auxiliary arrays takes linear time, and the Fenwick tree based scan performs a constant number of logarithmic time operations at every position, this approach already runs in O(n log n) time overall, which is efficient enough for the given constraints and matches standard techniques for this class of counting problem.

> **Why There Is Only One Real Rule Here**
> 
> Once the auxiliary arrays are correctly built, the Fenwick tree based left to right scan already computes the exact required count efficiently, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair directly) | O(n squared) | O(n) | Correct but infeasible for large n. |
| Optimized (Fenwick tree based left to right scan) | O(n log n) | O(n) | The expected answer, using a well known efficient counting structure. |

---

## Key Takeaways

The core idea is that precomputing per-index occurrence counts, both forward and backward, transforms the original value based comparison problem into a pure position based counting problem, efficiently solvable with a Fenwick tree processed in a single left to right pass.

### Common Mistakes

- Forgetting to query the Fenwick tree before inserting the current position's own forward count, which would incorrectly include the current position in its own comparison.
- Mixing up the strict inequality direction, accidentally counting pairs where the forward count is less than or equal to the backward count instead of strictly greater.
- Using an inefficient nested loop for the final counting step instead of the Fenwick tree, causing a timeout for large n.
- Not sizing the Fenwick tree correctly, since occurrence counts can range up to n itself.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | No pairs exist at all, giving an answer of 0 trivially. |
| Every value is identical | Forward counts increase steadily while backward counts decrease steadily, producing a specific, computable total. |
| Every value is completely distinct | Every forward and backward count equals exactly 1, giving an answer of 0. |
| A single value dominates the array heavily | The forward and backward counts for that value grow and shrink significantly, potentially producing a large total. |

### Interview Tips

This problem rewards recognizing that translating a value based occurrence question into 2 clean auxiliary arrays reduces the core difficulty to a well known counting pattern, comparing values across positions with an ordering constraint. Explaining why a Fenwick tree, queried before insertion at every step, correctly enforces the required index ordering demonstrates solid data structure fluency.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed a non-strict inequality instead of a strict one, think about how the Fenwick tree's query range would need to shift by exactly 1.  
>   
> If they say can you solve this without a Fenwick tree, think about using a merge sort based technique instead, treating it as a variant of counting inversions between 2 related sequences.  
>   
> If they say what if values could be negative, think about how this would not actually affect the occurrence counting logic at all, since forward and backward counts only depend on how many times a value repeats, not its sign.

### Interview Follow up Questions

- How would the solution change if the comparison used a non-strict inequality instead of a strict one?
- Can you solve this using a merge sort based technique instead of a Fenwick tree?
- What is the maximum possible answer given the constraints, and what kind of array achieves it?
- How would you adapt this approach if you needed to answer many different range based versions of this same question?

### Pattern Connections

- Fenwick tree based counting problems, a foundational technique for efficiently counting elements satisfying a threshold condition while respecting an ordering constraint.
- Auxiliary array precomputation problems, where transforming raw values into derived per-index quantities simplifies the core comparison logic significantly.
- Cross sequence inversion counting problems generally, where 2 related but distinct sequences are compared pairwise under an index ordering constraint.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time and O(n) space, dominated by the Fenwick tree operations during the final scan.

---

## Final Summary

- Pattern: precomputing 2 auxiliary count arrays, then counting cross pairs satisfying an inequality using an efficient counting structure processed left to right.
- Core Idea: transform the problem into comparing forward and backward occurrence counts across positions, then use a Fenwick tree to count qualifying pairs efficiently in a single pass.
- Time: O(n log n) for the optimized method, O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: querying the Fenwick tree before inserting the current position's own value correctly enforces the required earlier-position ordering.
- Interview Difficulty: hard, a clean combination of auxiliary array construction and efficient threshold based pair counting.
- One line memory trick: build forward and backward counts, then query before insert while scanning left to right with a Fenwick tree.

---

# Practice in the code editor

## Problem

Parmida prepared the following problem for Pashmak. There is a sequence a of n integers a_1, a_2, ..., a_n.

Let f(l, r, x) be the number of indices k such that l  f(j, n, a_j).

In words: for each position i let L_i be how many times the value a_i occurs in the prefix that ends at i, and for each position j let R_j be how many times the value a_j occurs in the suffix that starts at j. Count the pairs i  R_j.

With n up to 10^6 a quadratic solution is too slow. Compute all L_i and R_j, then sweep i from right to left and count the R values that are smaller than L_i with a Fenwick tree. The answer can exceed 32 bit integers.

Input format: the first line contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format: print one integer, the number of pairs (i, j) that satisfy the condition.

## Examples

**Example 1**

```
Input:  n = 7, a = [1,2,1,1,2,2,1]
Output: 8
```

Here L = [1,1,2,3,2,3,4] and R = [4,3,3,2,2,1,1]. The valid pairs are (3,6), (3,7), (4,5), (4,6), (4,7), (5,6), (5,7) and (6,7), which is 8 pairs.
**Example 2**

```
Input:  n = 3, a = [1,1,1]
Output: 1
```

L = [1,2,3] and R = [3,2,1]. Only the pair (2,3) has L_2 = 2 > R_3 = 1.
**Example 3**

```
Input:  n = 5, a = [1,2,3,4,5]
Output: 0
```

Every value occurs once, so all L and R values are 1 and no pair has L_i > R_j.

## Constraints

- `1 <= n <= 10^6`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Build forward occurrence counts with a left to right pass.

</details>

<details><summary>Hint 2</summary>

Build backward occurrence counts with a right to left pass.

</details>

<details><summary>Hint 3</summary>

Use a Fenwick tree, querying before inserting, to count qualifying pairs in one scan.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n);
    for (auto &x : a) cin >> x;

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
        int n = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
7
1 2 1 1 2 2 1
```

Expected output:

```
8
```
**Test 2**

Input:

```
3
1 1 1
```

Expected output:

```
1
```
**Test 3**

Input:

```
5
1 2 3 4 5
```

Expected output:

```
0
```

