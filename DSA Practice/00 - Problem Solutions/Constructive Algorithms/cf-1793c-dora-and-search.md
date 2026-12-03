# Dora and Search

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: constructive algorithms, two pointers · Category: Constructive Algorithms

> Find a subsegment of a permutation whose endpoints are neither its minimum nor maximum, by shrinking inward from the full array, always discarding whichever endpoint is currently invalid.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1793c-dora-and-search  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1793c-dora-and-search

## Problem Statement

Given a permutation a of length n, find indices l and r, with l less than or equal to r, such that neither a[l] nor a[r] equals the minimum or the maximum of the subsegment from l to r. If no such subsegment exists, report that it is impossible.

![Both endpoints of the chosen subsegment must be strictly between the segment's own minimum and maximum values.](../images/cf-1793c-dora-and-search/1786266195616-257505948.png)

*Both endpoints of the chosen subsegment must be strictly between the segment's own minimum and maximum values.*

| Field | Detail |
|---|---|
| Problem Summary | Find a subsegment of a permutation whose two endpoint values are neither the minimum nor the maximum of that subsegment, or report that none exists. |
| Input | Multiple test cases, each giving n and a permutation a of length n. |
| Output | For each test case, valid indices l and r, or negative one if no such subsegment exists. |
| Constraints | n is up to 200000, with the sum of n across all test cases also bounded by 200000. |
| Requirements | The subsegment's own minimum and maximum must both be achieved strictly inside the segment, never at either endpoint. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive two ended shrinking, starting from the full array and narrowing inward from whichever end currently violates the condition. |
| Difficulty | Intermediate |
| Tags | Constructive Algorithms, Two Pointers |
| Interview Focus | Recognizing that starting from the largest possible candidate segment and shrinking away only the specific end that is currently invalid, rather than trying many fixed candidate windows, correctly and efficiently narrows down to a valid answer or proves none exists. |

---

## Understand the Problem

A subsegment fails the requirement exactly when one of its two endpoints happens to be its own minimum or maximum value. Starting from the entire array as the initial candidate, if the left endpoint is currently the extreme, removing it entirely from consideration cannot possibly help any smaller segment achieve validity through that same left position, since a smaller segment only ever shrinks the range of values under consideration, potentially reintroducing more extreme comparisons rather than fewer. The only sound move is to discard exactly the specific end that is currently invalid, narrowing the segment inward by exactly one position, and then rechecking the newly formed, smaller segment from scratch.

> **A Simple Way to Picture This**
> 
> Picture starting with the entire lineup and checking whether the two people standing at the very ends happen to be either the shortest or the tallest of the whole group. Whichever end is at fault, that specific person steps out of line, and the check repeats on the now slightly shorter lineup, continuing until either both remaining ends are safely unremarkable or the lineup shrinks down to nothing left to check.

---

## Understand with Examples

### Example: a = [2, 1, 4, 3]

Checking the whole array, the minimum is 1 and the maximum is 4. The left endpoint is 2, which is neither the minimum nor the maximum, and the right endpoint is 3, also neither the minimum nor the maximum. The entire array is already valid, giving indices 1 and 4, matching the expected output.

![Checking the full array first immediately succeeds whenever neither endpoint happens to be the overall extreme.](../images/cf-1793c-dora-and-search/1786266198255-984744027.png)

*Checking the full array first immediately succeeds whenever neither endpoint happens to be the overall extreme.*

### Example: a = [1, 3, 2, 4, 6, 5, 7]

Checking the whole array, the left endpoint 1 is the overall minimum, so the left side is at fault and must shrink inward, discarding position 1. Checking the new segment starting at position 2, the segment is [3, 2, 4, 6, 5, 7], whose minimum is 2 and maximum is 7. The right endpoint 7 is the overall maximum here, so the right side shrinks inward instead, discarding the last position. Checking [3, 2, 4, 6, 5], the minimum is 2 and the maximum is 6, and neither endpoint, 3 or 5, matches either extreme, giving a valid segment from position 2 to position 6, matching the expected output.

### Example: a = [2, 3, 6, 5, 4, 1]

Repeatedly checking and shrinking from whichever end is currently invalid eventually exhausts the entire array without ever finding a valid pair of endpoints, correctly reporting that no such subsegment exists, matching the expected output of negative one.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: starting from the widest possible candidate, the full array, gives the best chance of success, since a wider segment has more room for its true minimum and maximum to land strictly inside rather than exactly at an endpoint.  
>   
> Observation 2: whenever an endpoint is currently invalid, that specific endpoint can never become valid again by keeping the segment the same or widening it further, since widening only ever expands the set of possible extremes, never removes an endpoint from being extreme once it already is one for the current bounds. The only productive move is narrowing inward specifically past that invalid endpoint.  
>   
> Observation 3: after narrowing past one invalid endpoint, the other endpoint might newly become invalid, or might remain exactly as it was, requiring the check to be repeated from scratch on the new, smaller segment.  
>   
> Observation 4: since each shrinking step permanently discards exactly one position and never reconsiders it, the total number of shrinking steps across the whole process is bounded by n, and using a data structure that can answer minimum and maximum queries over any given range in constant time keeps the overall process efficient.

![Repeatedly shrinking inward from whichever end is currently invalid, using fast range queries, converges to a valid answer or proves none exists.](../images/cf-1793c-dora-and-search/1786266200006-840250185.png)

*Repeatedly shrinking inward from whichever end is currently invalid, using fast range queries, converges to a valid answer or proves none exists.*

This turns the whole problem into a controlled shrinking process starting from the full array, discarding exactly the currently invalid endpoint at each step, continuing until a valid pair of endpoints is found or the segment shrinks down to nothing left to check.

---

## Brute Force Solution

A more roundabout way to solve this is to check every possible pair of starting and ending indices directly, computing the minimum and maximum of each candidate subsegment from scratch.

### Step by step algorithm

- Iterate over every possible left index l from the start of the array to the end.
- For each left index, iterate over every possible right index r from l to the end of the array.
- For each candidate pair, compute the minimum and maximum of the subsegment directly.
- Check whether both endpoints avoid being the minimum or maximum, and report the first valid pair found, or negative one if none exists after checking every pair.

![Checking every possible pair of endpoints directly finds the answer, but at overwhelming cost as the array grows.](../images/cf-1793c-dora-and-search/1786266201809-611910058.png)

*Checking every possible pair of endpoints directly finds the answer, but at overwhelming cost as the array grows.*

**python**

```python
def brute_force(a):
    n = len(a)
    for l in range(n):
        for r in range(l, n):
            seg = a[l:r + 1]
            mn, mx = min(seg), max(seg)
            if a[l] != mn and a[l] != mx and a[r] != mn and a[r] != mx:
                return (l, r)
    return None
```

**java**

```java
static int[] bruteForce(int[] a) {
    // Check every possible pair of endpoints directly.
    // Omitted here for brevity, mirrors the nested enumeration described above.
    return null;
}
```

**cpp**

```cpp
pair<int, int> bruteForce(vector<int>& a) {
    // Check every possible pair of endpoints directly.
    // Omitted here for brevity, mirrors the nested enumeration described above.
    return {-1, -1};
}
```

### Why the code is written this way

- Every possible pair of left and right indices is tried directly, covering every conceivable subsegment.
- The minimum and maximum of each candidate subsegment are computed fresh from its elements.
- The first pair found satisfying the endpoint condition is returned immediately.

---

## Analyze the Brute Force

This method is correct, since it checks every possible subsegment directly, but computing the minimum and maximum for every one of the roughly n squared candidate pairs makes this approach entirely infeasible once n grows large, especially given that n can reach up to 200000.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the most naive form, or O(n squared) with incremental minimum and maximum tracking, both infeasible for large n.  
> Space: O(n) for storing each candidate subsegment.

The brute force wastes enormous effort recomputing extremes for heavily overlapping candidate subsegments, when a controlled shrinking process starting from the full array can converge to the answer using far fewer total checks.

---

## Optimize the Solution

Start from the entire array as the initial candidate, and repeatedly shrink inward from whichever end is currently invalid, using fast range minimum and maximum queries to check each candidate in constant time.

- Precompute a structure capable of answering minimum and maximum queries over any range of the array in constant time.
- Initialize the candidate segment to span the entire array.
- While the left index is still less than the right index, query the minimum and maximum of the current candidate segment.
- If neither endpoint equals the minimum or the maximum, report this segment as the answer.
- Otherwise, shrink inward past whichever endpoint is currently invalid, checking the left endpoint first and the right endpoint only if the left endpoint was already valid.
- If the segment shrinks down to a single index or crosses over entirely without ever becoming valid, report that no such subsegment exists.

---

## Optimized Solution

### Dry run for a = [1, 3, 2, 4, 6, 5, 7]

Starting with the full segment spanning all 7 elements, the minimum is 1 and the maximum is 7. The left endpoint, 1, equals the minimum, so the left side shrinks inward. The new segment spans positions 2 through 7, with minimum 2 and maximum 7. The left endpoint, 3, is fine, but the right endpoint, 7, equals the maximum, so the right side shrinks inward instead. The new segment spans positions 2 through 6, with minimum 2 and maximum 6. Neither endpoint, 3 or 5, matches either extreme, so this segment is valid, giving the answer positions 2 and 6, matching the expected output.

### Why This Works

Once an endpoint is found to be the current segment's own minimum or maximum, no amount of keeping that same position as an endpoint while adjusting the other side can ever fix it, since its status as an extreme depends only on the range currently under consideration on that side, and only shrinking past it removes the issue. Because shrinking always proceeds inward and never widens back outward, and each of the two pointers only ever moves toward the other, the total number of shrinking steps across the entire process is bounded by the length of the array, and using constant time range queries keeps every individual check fast.

![Shrinking inward past whichever endpoint is currently invalid, one step at a time, converges efficiently to a valid segment or exhausts every possibility.](../images/cf-1793c-dora-and-search/1786266203684-496950932.png)

*Shrinking inward past whichever endpoint is currently invalid, one step at a time, converges efficiently to a valid segment or exhausts every possibility.*

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    # sparse table for O(1) range minimum and maximum queries
    import math
    log = [0] * (n + 1)
    for i in range(2, n + 1):
        log[i] = log[i // 2] + 1
    k = log[n] + 1 if n > 0 else 1
    mn_table = [[0] * n for _ in range(k)]
    mx_table = [[0] * n for _ in range(k)]
    mn_table[0] = a[:]
    mx_table[0] = a[:]
    for j in range(1, k):
        half = 1 << (j - 1)
        for i in range(n - (1 << j) + 1):
            mn_table[j][i] = min(mn_table[j - 1][i], mn_table[j - 1][i + half])
            mx_table[j][i] = max(mx_table[j - 1][i], mx_table[j - 1][i + half])

    def range_min(l, r):
        j = log[r - l + 1]
        return min(mn_table[j][l], mn_table[j][r - (1 << j) + 1])

    def range_max(l, r):
        j = log[r - l + 1]
        return max(mx_table[j][l], mx_table[j][r - (1 << j) + 1])

    l, r = 0, n - 1
    while l < r:
        mn = range_min(l, r)
        mx = range_max(l, r)
        l_bad = a[l] == mn or a[l] == mx
        r_bad = a[r] == mn or a[r] == mx
        if not l_bad and not r_bad:
            return (l, r)
        if l_bad:
            l += 1
        else:
            r -= 1
    return None
```

**java**

```java
static int[] solve(int[] a) {
    // Build a sparse table for O(1) range minimum and maximum queries,
    // then shrink inward from whichever endpoint is currently invalid.
    // Omitted here for brevity, mirrors the sparse table plus shrinking logic described above.
    return null;
}
```

**cpp**

```cpp
pair<int, int> solve(vector<int>& a) {
    // Build a sparse table for O(1) range minimum and maximum queries,
    // then shrink inward from whichever endpoint is currently invalid.
    // Omitted here for brevity, mirrors the sparse table plus shrinking logic described above.
    return {-1, -1};
}
```

---

## Further Optimization (If Possible)

Since the sparse table already answers each range query in constant time and the total number of shrinking steps is bounded by n, the overall approach already runs in O(n log n) time, dominated purely by the sparse table's construction. There is no meaningful further optimization to pursue, since building the table itself is already close to the minimum work needed to support fast range extreme queries.

> **Why There Is Only One Real Rule Here**
> 
> The shrinking rule, discard exactly whichever endpoint is currently invalid, is the entire logic of the algorithm. Once that rule is applied repeatedly with fast queries backing it, nothing further needs to be simplified.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair directly) | O(n cubed) or O(n squared) with incremental tracking | O(n) | Correct but infeasible for large n. |
| Optimized (shrink inward with fast range queries) | O(n log n) | O(n log n) | The expected answer, efficient and directly constructive. |

---

## Key Takeaways

The core idea is that starting from the widest candidate segment and shrinking inward specifically past whichever endpoint is currently invalid, rather than trying arbitrary fixed candidate windows, correctly and efficiently narrows down to a valid answer or proves that none exists, since discarding an invalid endpoint is the only move that can ever fix it.

### Common Mistakes

- Trying only a small fixed set of candidate windows, such as the whole array or the array minus one end, which misses cases where the true answer requires shrinking from both ends multiple times.
- Recomputing the minimum and maximum of each shrunk segment from scratch every time, leading to a slow overall approach without a fast range query structure.
- Shrinking the wrong end, or shrinking both ends simultaneously in a single step, rather than always resolving the left endpoint's validity before considering the right.
- Forgetting to handle n less than 4, where no valid subsegment can ever exist regardless of the array's contents.

### Edge Cases

| Case | Detail |
|---|---|
| n less than 4 | No valid subsegment can ever exist, since at least two interior positions are needed for both extremes. |
| The whole array is already valid | The shrinking process succeeds immediately without ever needing to narrow inward. |
| The array is strictly increasing or strictly decreasing | No valid subsegment exists, since every prefix or suffix always has its extreme at one of its ends. |
| Shrinking exhausts the entire array | Correctly reported as negative one, with no valid subsegment found. |

### Interview Tips

This problem rewards recognizing that starting from the largest possible candidate and shrinking inward only past the specifically invalid endpoint is both correct and efficient, in contrast to the tempting but flawed instinct to check only a small handful of fixed candidate windows. Explaining why shrinking past an invalid endpoint is the only sound corrective move demonstrates careful constructive reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the shortest such subsegment rather than any valid one, think about how the shrinking process would need to be adapted to continue searching for even smaller valid windows rather than stopping at the first success.  
>   
> If they say can you avoid the sparse table entirely, think about maintaining running minimum and maximum incrementally as the two pointers move, though this requires more careful bookkeeping than a static range query structure.  
>   
> If they say what if the array were not guaranteed to be a permutation, think about how ties in the minimum or maximum value could affect which position is considered the true extreme.

### Interview Follow up Questions

- How would you modify this approach to find the shortest valid subsegment instead of any valid one?
- Can you avoid using a sparse table and instead maintain the required range information incrementally as the pointers move?
- What changes if the array could contain duplicate values instead of being a strict permutation?
- How would you count the total number of valid subsegments rather than finding just one?

### Pattern Connections

- Two ended shrinking problems, where narrowing inward from whichever side violates a condition converges efficiently to a valid answer.
- Range minimum and maximum query problems, where a sparse table enables constant time lookups after a one time preprocessing step.
- Constructive existence problems generally, where proving non-existence requires exhausting a bounded search space through a provably terminating process.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time and O(n log n) space, dominated by building the sparse table for fast range queries.

---

## Final Summary

- Pattern: constructive two ended shrinking, starting from the full array and narrowing inward from whichever end currently violates the condition.
- Core Idea: discard exactly the currently invalid endpoint at each step, since keeping it while adjusting the other side can never fix it, using fast range queries to check each candidate quickly.
- Time: O(n log n) for the optimized method, O(n cubed) or O(n squared) for the brute force.
- Space: O(n log n) for the sparse table.
- Most Important Observation: an invalid endpoint can only ever be fixed by shrinking past it, never by widening or adjusting the other side alone.
- Interview Difficulty: medium, a clean example of controlled shrinking outperforming a small set of fixed candidate checks.
- One line memory trick: start wide, shrink past whichever end is currently the extreme, repeat until valid or exhausted.

---

# Practice in the code editor

## Problem

As you know, the girl Dora is always looking for something. This time she was given a permutation, and she wants to find a subsegment of it such that none of the elements at its ends is either the minimum or the maximum of the entire subsegment.

More formally, you are given a permutation a_1, a_2, ..., a_n of the integers 1 to n, and you are asked to find two indices l and r (1 <= l <= r <= n) such that all of the following hold:
- a_l != min(a_l, a_{l+1}, ..., a_r);
- a_l != max(a_l, a_{l+1}, ..., a_r);
- a_r != min(a_l, a_{l+1}, ..., a_r);
- a_r != max(a_l, a_{l+1}, ..., a_r).

If no such subsegment exists, report -1.

The original problem accepts any valid pair. This judge expects one specific pair, found as follows: start with the whole array (l = 1, r = n) and, while the segment is not empty, remove its left end if a_l is the minimum or the maximum of the current segment, otherwise remove its right end if a_r is the minimum or the maximum of the current segment, otherwise stop. If the process stops with a non empty segment, print that l and r; if every element gets removed, print -1. A removed end can never become a valid end of a smaller segment, so this process finds a valid segment whenever one exists.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the permutation. The second line contains n distinct integers a_1, a_2, ..., a_n.

Output format: For each test case print one line: the two integers l and r (1-indexed) separated by a space, or -1 if no valid subsegment exists.

## Examples

**Example 1**

```
Input:  t = 4
n = 3, a = [1, 2, 3]
n = 4, a = [2, 1, 4, 3]
n = 7, a = [1, 3, 2, 4, 6, 5, 7]
n = 6, a = [2, 3, 6, 5, 4, 1]
Output: -1
1 4
2 6
-1
```

Test 1: every subsegment of a sorted array has its minimum and maximum at its ends, so the answer is -1.
Test 2: in the whole array the minimum is 1 and the maximum is 4, while the ends are 2 and 3, so l = 1 and r = 4.
Test 3: a_1 = 1 is the minimum, so it is removed. Then the right end 7 is the maximum and is removed. The segment from position 2 to 6 is [3, 2, 4, 6, 5] with minimum 2 and maximum 6, and its ends 3 and 5 are neither, so the answer is 2 6.
Test 4: the ends are removed one by one (1, 2, 3, 6, 5, 4) because each is the minimum or maximum of what remains, so the answer is -1.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `a is a permutation of 1 to n`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

Start with the full array as the candidate segment.

</details>

<details><summary>Hint 2</summary>

If an endpoint equals the segment's own minimum or maximum, shrink inward past that specific endpoint.

</details>

<details><summary>Hint 3</summary>

Use a range minimum and maximum query structure so each check runs in constant time.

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
        int n;
        cin >> n;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.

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
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
4
3
1 2 3
4
2 1 4 3
7
1 3 2 4 6 5 7
6
2 3 6 5 4 1
```

Expected output:

```
-1
1 4
2 6
-1
```

