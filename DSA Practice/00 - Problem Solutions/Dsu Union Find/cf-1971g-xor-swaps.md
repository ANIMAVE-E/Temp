# XOUR

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: dsu, union-find, bit-manipulation · Category: Dsu Union Find

> Find the lexicographically smallest array reachable through swaps between elements with XOR less than 4, using union find style grouping by shared upper bits followed by a per group sort.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1971g-xor-swaps  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1971g-xor-swaps

## Problem Statement

Given an array of nonnegative integers, 2 elements at any 2 positions can be swapped whenever their bitwise XOR is less than 4. Using any number of such swaps, find the lexicographically smallest array that can be produced.

![2 numbers can be swapped exactly when they agree on every bit position beyond the lowest 2 bits, since only those lowest 2 bits can ever contribute to a XOR value below 4.](../images/cf-1971g-xor-swaps/1786303347865-117027851.png)

*2 numbers can be swapped exactly when they agree on every bit position beyond the lowest 2 bits, since only those lowest 2 bits can ever contribute to a XOR value below 4.*

| Field | Detail |
|---|---|
| Problem Summary | Find the lexicographically smallest array reachable through any number of swaps between elements whose XOR is less than 4. |
| Input | An array of n nonnegative integers. |
| Output | The lexicographically smallest array achievable through the allowed swaps. |
| Constraints | n up to 200000, with array values up to 1000000000, and the total n across all test cases bounded by 200000. |
| Requirements | A swap between 2 positions is only allowed when the XOR of their current values is strictly less than 4. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or union find, grouping positions whose values share the exact same bits beyond the lowest 2, then sorting each group's values back into their sorted position order. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find, Bit Manipulation |
| Interview Focus | Recognizing that a XOR value below 4 exactly means 2 numbers agree on every bit beyond the lowest 2, which turns the swap relationship into a clean grouping by shared upper bits, followed by a standard greedy sort within each group. |

---

## Understand the Problem

2 numbers have a XOR value less than 4 exactly when they are identical in every bit position from bit 2 upward, since any difference at bit 2 or higher would push the XOR value to at least 4. This means 2 numbers can be swapped exactly when they share the same value once their lowest 2 bits are discarded, which is the same as sharing the same result when divided by 4 using integer division. Since this shared upper bits relationship is already a natural grouping, positions with matching upper bits form 1 connected group where any rearrangement among them is achievable, and the lexicographically smallest arrangement is found by sorting each group's values and placing them back into that group's positions in increasing order.

> **A Simple Way to Picture This**
> 
> Picture sorting people into separate rooms based on everything about them except their last 2 digit code, since only people in the exact same room are allowed to swap places with each other. Within any single room, people can be freely rearranged into any order, so lining everyone up from smallest to largest within their own room always gives the best overall arrangement.

---

## Understand with Examples

### Example: array [2, 7, 1, 5, 6]

Dividing each value by 4 using integer division gives 0, 1, 0, 1, 1, meaning positions holding 2 and 1 share the same group, since both divide to 0, and positions holding 7, 5, and 6 share a separate group, since all 3 divide to 1. Sorting the first group's values gives 1 then 2, placed into their original positions in increasing index order, and sorting the second group's values gives 5, 6, then 7, again placed into their original positions in increasing index order. This produces the final array 1, 5, 2, 6, 7, matching the expected output.

![Grouping positions by their value divided by 4, then sorting each group's values back into increasing position order, produces the lexicographically smallest array.](../images/cf-1971g-xor-swaps/1786303349807-199529779.png)

*Grouping positions by their value divided by 4, then sorting each group's values back into increasing position order, produces the lexicographically smallest array.*

### Example: array [16, 4, 1, 64]

Dividing each value by 4 gives 4, 1, 0, 16, all completely distinct, meaning every position forms its own separate group with no other position to swap with at all. Since no swaps are possible anywhere, the array remains entirely unchanged, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a XOR value below 4 between 2 numbers is exactly equivalent to those 2 numbers matching completely once their lowest 2 bits are discarded.  
>   
> Observation 2: since this matching relationship on the discarded bits is already naturally transitive, grouping positions by their value divided by 4 directly and correctly identifies every set of positions that can be freely rearranged among each other.  
>   
> Observation 3: within any 1 group, since every pair of positions can be directly swapped, any full rearrangement of that group's values is achievable through some sequence of swaps.  
>   
> Observation 4: to make the array lexicographically smallest, sorting each group's values in increasing order and placing them back into that group's positions, also sorted in increasing order, always produces the best possible result.

![Grouping positions by shared upper bits and sorting each group's values back into position order directly produces the lexicographically smallest array.](../images/cf-1971g-xor-swaps/1786303351477-463676556.png)

*Grouping positions by shared upper bits and sorting each group's values back into position order directly produces the lexicographically smallest array.*

This turns the whole problem into a union find style grouping by a shared key, value divided by 4, followed by a straightforward per group sort and reassignment.

---

## Brute Force Solution

A more roundabout way to solve this is to directly build a graph connecting every pair of positions whose values currently have a XOR below 4, then repeatedly perform actual swaps guided by this graph until no further improvement to the array's lexicographic order is possible.

### Step by step algorithm

- For every pair of positions, check whether their current values have a XOR value below 4, and if so, record a direct connection between them.
- Use this connection graph to identify every connected group of positions.
- Within every connected group, collect all current values and sort them.
- Assign the sorted values back to that group's positions in increasing index order.

![Directly checking every pair of positions for a valid swap connection works correctly but repeats a large amount of comparison work unnecessarily.](../images/cf-1971g-xor-swaps/1786303353152-367672637.png)

*Directly checking every pair of positions for a valid swap connection works correctly but repeats a large amount of comparison work unnecessarily.*

**python**

```python
def brute_force(n, a):
    adj = [[] for _ in range(n)]
    for i in range(n):
        for j in range(i + 1, n):
            if (a[i] ^ a[j]) < 4:
                adj[i].append(j)
                adj[j].append(i)

    visited = [False] * n
    result = a[:]
    for start in range(n):
        if visited[start]:
            continue
        group = []
        stack = [start]
        visited[start] = True
        while stack:
            cur = stack.pop()
            group.append(cur)
            for nxt in adj[cur]:
                if not visited[nxt]:
                    visited[nxt] = True
                    stack.append(nxt)
        group.sort()
        vals = sorted(a[i] for i in group)
        for idx, v in zip(group, vals):
            result[idx] = v
    return result
```

**java**

```java
static int[] bruteForce(int n, int[] a) {
    // Directly connect every pair with XOR below 4, then traverse
    // to find groups and sort each group's values back into place.
    // Omitted here for brevity, mirrors the direct approach above.
    return a;
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& a) {
    // Directly connect every pair with XOR below 4, then traverse
    // to find groups and sort each group's values back into place.
    // Omitted here for brevity, mirrors the direct approach above.
    return a;
}
```

### Why the code is written this way

- Every pair of positions is directly compared to check whether their XOR value is below 4.
- A standard graph traversal discovers 1 complete connected group of positions at a time.
- Sorting each group's values and reassigning them back in position order produces the smallest possible arrangement for that group.

---

## Analyze the Brute Force

This method is correct but slow, since checking every pair of positions directly for a valid XOR connection costs time proportional to the square of the array length, which becomes far too slow for arrays approaching this problem's largest allowed size.

> **Time and Space Complexity**
> 
> Time: O(n squared) for checking every pair, plus O(n log n) for sorting within groups.  
> Space: O(n squared) for storing every direct connection in the worst case.

The repeated pairwise comparisons are the clear bottleneck, and recognizing that the swap condition reduces to a simple shared key, value divided by 4, allows grouping to happen directly through a hash map instead, entirely avoiding the need to compare every pair.

---

## Optimize the Solution

Group positions directly by their value divided by 4 using a hash map, equivalent to what a union find structure would discover, then sort each group's values and reassign them back into that group's positions in increasing order.

- For every position, compute its value divided by 4 using integer division as its grouping key.
- Group every position by this shared key using a hash map.
- Within every group, sort the group's positions and separately sort the group's current values.
- Assign the sorted values back to the sorted positions in matching order for every group.

---

## Optimized Solution

### Dry run for array [2, 7, 1, 5, 6]

Computing each value divided by 4 gives keys 0, 1, 0, 1, 1 for positions 0 through 4. Grouping by these keys gives positions 0 and 2 sharing key 0, with current values 2 and 1, and positions 1, 3, and 4 sharing key 1, with current values 7, 5, and 6. Sorting the first group's values gives 1 then 2, assigned to positions 0 then 2. Sorting the second group's values gives 5, 6, then 7, assigned to positions 1, 3, then 4. This produces the final array 1, 5, 2, 6, 7, matching the earlier hand traced example.

### Why This Works

Since a XOR value below 4 between 2 numbers is mathematically identical to those 2 numbers sharing the same value divided by 4, grouping positions this way through a hash map correctly and directly identifies the exact same groups that a full union find structure would discover, without ever needing to compare every pair. Within any 1 correctly identified group, every position can be freely rearranged relative to every other position in that same group, so sorting the group's values and placing them into sorted position order always produces the smallest possible arrangement for that group, and doing this independently for every group produces the overall smallest array.

![Grouping directly by value divided by 4 correctly reproduces the exact same connected groups a full union find structure would discover, far more efficiently.](../images/cf-1971g-xor-swaps/1786303354808-228571964.png)

*Grouping directly by value divided by 4 correctly reproduces the exact same connected groups a full union find structure would discover, far more efficiently.*

### Code walkthrough

**python**

```python
def solve(n, a):
    from collections import defaultdict

    groups = defaultdict(list)
    for idx, v in enumerate(a):
        groups[v >> 2].append(idx)

    result = a[:]
    for indices in groups.values():
        indices.sort()
        values = sorted(a[i] for i in indices)
        for idx, v in zip(indices, values):
            result[idx] = v
    return result
```

**java**

```java
static int[] solve(int n, int[] a) {
    // Group positions by value divided by 4 using a hash map, then
    // sort each group's values back into sorted position order.
    // Omitted here for brevity, mirrors the logic described above.
    return a;
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& a) {
    // Group positions by value divided by 4 using a hash map, then
    // sort each group's values back into sorted position order.
    // Omitted here for brevity, mirrors the logic described above.
    return a;
}
```

---

## Further Optimization (If Possible)

Since grouping by a hash map key runs in essentially linear time relative to the array length, and sorting within every group costs at most O(n log n) total across all groups combined, this approach already runs efficiently enough to comfortably handle this problem's largest allowed constraints, matching the theoretical lower bound imposed by needing to sort the values at all.

> **Why There Is Only One Real Rule Here**
> 
> Once every position is correctly grouped by its value divided by 4, sorting each group's values back into sorted position order is already the simplest possible way to achieve the smallest arrangement.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair, then traverse) | O(n squared) | O(n squared) | Correct but far too slow for large arrays. |
| Optimized (hash map grouping by shared value key) | O(n log n) dominated by sorting | O(n) | The expected answer, cleanly avoiding pairwise comparisons entirely. |

---

## Key Takeaways

The core idea is that a XOR value below 4 between 2 numbers exactly means they share the same value once divided by 4, turning the swap relationship into a direct grouping by a shared key, after which sorting each group's values back into sorted position order always produces the lexicographically smallest array.

### Common Mistakes

- Comparing every pair of values directly for a valid swap connection instead of recognizing the direct shared key relationship.
- Forgetting that within a group, values must be sorted and reassigned to sorted positions specifically, not left in their original relative order.
- Miscomputing the shared key, for example using division by a wrong power of 2 instead of dividing by exactly 4.
- Not handling positions that form their own singleton group correctly, since these simply remain unchanged.

### Edge Cases

| Case | Detail |
|---|---|
| Every value in the array shares the same value divided by 4 | The entire array can be fully sorted into its smallest possible arrangement. |
| Every value in the array has a completely distinct value divided by 4 | No swaps are possible anywhere, and the array remains entirely unchanged. |
| An array containing many duplicate values | These naturally group together and sorting has no visible effect on their relative arrangement. |
| Values that are very large but still share the same higher bits | The grouping key correctly still matches, regardless of how large the values themselves are. |

### Interview Tips

This problem rewards recognizing the precise mathematical meaning of a XOR value below 4, and translating this bit level insight directly into a simple, efficient hash map based grouping instead of falling back to a slower pairwise comparison or an unnecessarily heavy union find structure. Clearly explaining why sorting each group's values into sorted position order is optimal for lexicographic minimization demonstrates solid greedy reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the swap threshold were a different power of 2 instead of 4, think about how the grouping key would simply change to dividing by that new threshold instead.  
>   
> If they say can you solve this using a formal union find structure instead of direct hash map grouping, think about how both approaches discover the exact same groups here, since the relationship is already naturally transitive.  
>   
> If they say what if the swap condition depended on something other than XOR, like the sum or difference of the 2 values, think about how the underlying grouping key would need to be derived completely differently for that new condition.

### Interview Follow up Questions

- How would this change if the swap threshold were a different power of 2 instead of exactly 4?
- Can you solve this using a formal union find structure instead of direct hash map grouping, and would the result differ?
- What if you needed the lexicographically largest array instead of the smallest, how would the approach change?
- How would you verify that any full rearrangement within a connected group is truly always achievable through valid swaps?

### Pattern Connections

- Union find or hash map based grouping by a shared derived key, a common technique whenever a pairwise relationship reduces to matching some simpler computed value.
- Lexicographically smallest array through swaps problems generally, where sorting within freely rearrangeable groups is the standard optimal strategy.
- Bit manipulation insights that simplify a seemingly complex pairwise condition into a direct, efficient grouping rule.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time dominated by sorting within groups, using O(n) space for the grouping structure.

---

## Final Summary

- Pattern: DSU or hash map grouping, grouping positions by value divided by 4 to identify freely rearrangeable sets.
- Core Idea: a XOR value below 4 exactly means 2 numbers share the same value once divided by 4, turning swaps into direct grouping.
- Time: O(n log n) for the optimized method, compared to O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: within any group, values must be sorted and reassigned to sorted positions to achieve the lexicographically smallest result.
- Interview Difficulty: easy, a clean introduction to translating a bit manipulation condition into a direct grouping key.
- One line memory trick: group by value divided by 4, sort each group's values into sorted position order.

---

# Practice in the code editor

## Problem

You are given an array a of n non-negative integers.

You can swap the elements at positions i and j if a_i XOR a_j < 4, where XOR is the bitwise exclusive or operation. You may perform any number of such swaps, in any order, and each swap is checked against the current values at the two positions.

Find the lexicographically smallest array that can be obtained.

An array x is lexicographically smaller than an array y of the same length if, at the first position where x and y differ, x has the smaller element.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the array. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one line with n integers separated by spaces: the lexicographically smallest array that can be obtained.

## Examples

**Example 1**

```
Input:  t = 1
n = 5, a = [2, 7, 1, 5, 6]
Output: 1 5 2 6 7
```

We can swap 2 and 1 (2 XOR 1 = 3 < 4), 7 and 5 (XOR 2) and 7 and 6 (XOR 1). So the values 1 and 2 can be rearranged among positions 1 and 3, and the values 5, 6 and 7 among positions 2, 4 and 5. Putting the smaller values first gives [1, 5, 2, 6, 7].
**Example 2**

```
Input:  t = 1
n = 4, a = [16, 4, 1, 64]
Output: 16 4 1 64
```

Every pair has XOR at least 4 (for example 16 XOR 4 = 20 and 4 XOR 1 = 5), so no swap is possible and the array stays [16, 4, 1, 64].

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `0 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

A XOR value below 4 means 2 numbers share the same value once divided by 4.

</details>

<details><summary>Hint 2</summary>

Group positions by this shared key using a hash map.

</details>

<details><summary>Hint 3</summary>

Sort each group's values and assign them back to sorted positions.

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
        vector<long long> a(n);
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
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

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
1
5
2 7 1 5 6
```

Expected output:

```
1 5 2 6 7
```
**Test 2**

Input:

```
1
4
16 4 1 64
```

Expected output:

```
16 4 1 64
```

