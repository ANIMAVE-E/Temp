# Masha and a Beautiful Tree

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, recursion · Category: Divide And Conquer

> Find the minimum whole subtree swaps to sort a permutation in a complete binary tree's leaves, using a recursive check of whether each level's halves match the required contiguous ranges.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1741d-masha-and-a-beautiful-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1741d-masha-and-a-beautiful-tree

## Problem Statement

A complete binary tree of height n has its m leaves, where m equals 2 raised to n, holding the values of a permutation of length m, read left to right. In one operation, any internal node's left and right subtrees can be swapped entirely. Determine the minimum number of operations needed to make the leaves appear in strictly increasing order from left to right, or report that it is impossible.

![Swapping an internal node's two subtrees swaps every leaf beneath it as a single block, never reordering values within either subtree individually.](../images/cf-1741d-masha-and-a-beautiful-tree/1786271651283-773730450.png)

*Swapping an internal node's two subtrees swaps every leaf beneath it as a single block, never reordering values within either subtree individually.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of subtree swaps needed to sort a permutation stored in a complete binary tree's leaves, or report impossibility. |
| Input | Multiple test cases, each giving m, a power of 2, and a permutation of length m. |
| Output | For each test case, the minimum number of swaps, or negative one if impossible. |
| Constraints | m is up to 262144, with the sum of m across all test cases bounded by 300000. |
| Requirements | Each operation swaps an entire pair of subtrees at once, never reordering individual leaves within a subtree independently. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Divide and conquer recursion that checks, at every level, whether the left and right halves form the correct contiguous value ranges, either in order or swapped. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Recursion |
| Interview Focus | Recognizing that sortability depends entirely on whether every subtree's set of values forms a contiguous range matching its required position, checked recursively from the smallest subtrees upward. |

---

## Understand the Problem

Since a swap operation only ever exchanges 2 entire subtrees as complete blocks, the final sorted order can only be achieved if, at every single internal node, the values contained in its left subtree and its values contained in its right subtree together form 2 halves of a contiguous range, one half occupying the smaller values and the other the larger values, matching exactly what a sorted arrangement would require at that position. Recursively verifying this property from the smallest subtrees, which are individual leaves, up to the root, while counting how many mismatched halves require a swap, directly computes both feasibility and the minimum number of operations needed.

> **A Simple Way to Picture This**
> 
> Picture organizing a stack of numbered boxes into ascending order, but the only move allowed is swapping 2 entire crates of boxes at once, never touching individual boxes directly. This only works if every crate at every level already happens to contain exactly the right consecutive range of numbers, just possibly in the wrong left versus right position, which a single crate swap can fix.

---

## Understand with Examples

### Example: p = [3, 1, 4, 2]

The left half of the whole array is [3, 1] and the right half is [4, 2]. For a sorted arrangement, the smaller half of values, 1 and 2, and the larger half, 3 and 4, should occupy one side each, but here the left half contains 3 and 1, mixing a small and a large value together, which no single subtree swap can ever fix, since swapping only exchanges entire halves, not individual elements within them. This correctly results in the answer being impossible.

![Whenever a subtree's values mix small and large values together instead of forming one clean contiguous half, no sequence of subtree swaps can ever fix it.](../images/cf-1741d-masha-and-a-beautiful-tree/1786271653252-138631380.png)

*Whenever a subtree's values mix small and large values together instead of forming one clean contiguous half, no sequence of subtree swaps can ever fix it.*

### Example: p = [1]

With only a single leaf, there is nothing to sort at all, since a single value is trivially already in the correct order, requiring 0 operations, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: at the smallest possible subtree, a single leaf, there is nothing to check or swap, since a lone value is trivially already correctly placed relative to itself.  
>   
> Observation 2: for any larger subtree, the values it contains, once the tree is fully sorted, must form some contiguous range of integers, since sorting the whole permutation into strictly increasing order means every prefix and suffix boundary aligns with a range of consecutive values.  
>   
> Observation 3: at each internal node, comparing its left subtree's actual values against the smaller half of this required contiguous range, and its right subtree's values against the larger half, directly reveals whether the current arrangement already matches, needs exactly 1 swap to match, or can never match at all.  
>   
> Observation 4: recursively solving both the left and right subtrees first, and only then checking and potentially adding 1 for the current node's own swap decision, correctly builds up the total minimum operation count from the smallest subtrees up to the root.

![Recursively verifying whether each subtree's values form the correct contiguous half, from the smallest subtrees up to the root, determines both feasibility and the minimum swap count.](../images/cf-1741d-masha-and-a-beautiful-tree/1786271654925-161007517.png)

*Recursively verifying whether each subtree's values form the correct contiguous half, from the smallest subtrees up to the root, determines both feasibility and the minimum swap count.*

This turns the whole problem into a recursive divide and conquer check, comparing each subtree's actual value set against its required contiguous range split into smaller and larger halves, adding 1 to the count whenever a swap is needed, and reporting impossibility immediately if neither orientation matches.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible combination of swap decisions across every internal node directly, checking after each complete combination whether the resulting leaf order is fully sorted.

### Step by step algorithm

- Enumerate every possible choice, swapped or not swapped, for every internal node in the tree.
- For each complete combination of choices, simulate the resulting leaf order from left to right.
- Check whether this resulting order is fully sorted in increasing order.
- Track the minimum number of swaps used across every combination that successfully produces a sorted order.

![Trying every possible combination of swap decisions directly finds the answer, but at overwhelming cost as the tree grows larger.](../images/cf-1741d-masha-and-a-beautiful-tree/1786271656555-678218483.png)

*Trying every possible combination of swap decisions directly finds the answer, but at overwhelming cost as the tree grows larger.*

**python**

```python
def brute_force(p):
    m = len(p)

    def build(l, r):
        if r - l == 1:
            yield ([p[l]], 0)
            return
        mid = (l + r) // 2
        for larr, lc in build(l, mid):
            for rarr, rc in build(mid, r):
                yield (larr + rarr, lc + rc)
                yield (rarr + larr, lc + rc + 1)

    best = None
    for arr, cost in build(0, m):
        if arr == sorted(p):
            if best is None or cost < best:
                best = cost
    return best if best is not None else -1
```

**java**

```java
static int bruteForce(int[] p) {
    // Try every possible combination of swap decisions across every internal node.
    // Omitted here for brevity, mirrors the exhaustive enumeration described above.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& p) {
    // Try every possible combination of swap decisions across every internal node.
    // Omitted here for brevity, mirrors the exhaustive enumeration described above.
    return -1;
}
```

### Why the code is written this way

- Every possible swap or no swap decision at every internal node is enumerated by recursively building both orientations for each subtree.
- Each fully built combination is checked directly against the target sorted order.
- The minimum swap count among every combination successfully producing a sorted order is tracked.

---

## Analyze the Brute Force

This method is correct, since it checks every possible combination of swap decisions directly, but the number of internal nodes grows with the size of the permutation, and the number of possible combinations grows exponentially with that count, making this approach entirely infeasible once m grows beyond a handful of leaves, especially given m can reach up to 262144.

> **Time and Space Complexity**
> 
> Time: exponential in the number of internal nodes, infeasible for large m.  
> Space: O(m) per candidate combination.

The brute force wastes enormous effort exploring combinations that are structurally doomed once a subtree's values fail to form a valid contiguous half, when a single recursive pass checking exactly this condition at every level determines both feasibility and the minimum count directly.

---

## Optimize the Solution

Recursively check, at every subtree, whether its left and right halves match the required smaller and larger contiguous value ranges, either directly or swapped, accumulating the swap count as needed.

- For a subtree containing a single leaf, return a cost of 0, since nothing needs checking.
- For a larger subtree, recursively solve its left half and its right half first, propagating impossibility immediately if either fails.
- Determine the required contiguous range for this subtree based on its smallest contained value, splitting it into a smaller half and a larger half of equal size.
- Compare the left half's actual values against the smaller half and the right half's actual values against the larger half, or the reverse, and count 1 extra swap if the reverse orientation matches.
- If neither orientation matches, report that this subtree cannot be sorted, propagating impossibility upward.

---

## Optimized Solution

### Dry run for p = [6, 5, 7, 8, 4, 3, 1, 2]

Splitting into left half [6, 5, 7, 8] and right half [4, 3, 1, 2], the overall required range is 1 through 8, split into smaller half 1 through 4 and larger half 5 through 8. The left half's actual values, 6, 5, 7, 8, match the larger half, and the right half's actual values, 4, 3, 1, 2, match the smaller half, meaning this level needs exactly 1 swap. Recursively checking each half similarly at the next level down, and continuing this process, accumulates a total of 4 swaps needed, matching the expected output.

### Why This Works

Since swaps only ever exchange complete subtrees, sortability at any level depends entirely on whether the actual values present in the left and right halves together form exactly the correct contiguous range split for that position, in either orientation. Checking this condition recursively, from the smallest subtrees up to the root, correctly determines whether a swap is needed, is unnecessary, or is entirely impossible at every single level, and summing these decisions gives the true minimum total number of operations.

![Comparing each subtree's actual values against its required contiguous half, in either orientation, determines the minimum swap count level by level.](../images/cf-1741d-masha-and-a-beautiful-tree/1786271658171-925729219.png)

*Comparing each subtree's actual values against its required contiguous half, in either orientation, determines the minimum swap count level by level.*

### Code walkthrough

**python**

```python
def solve(p, l, r):
    if r - l == 1:
        return 0
    mid = (l + r) // 2
    left_vals = set(p[l:mid])
    right_vals = set(p[mid:r])
    size = r - l
    mn = min(p[l:r])
    smaller_half = set(range(mn, mn + size // 2))
    larger_half = set(range(mn + size // 2, mn + size))

    cl = solve(p, l, mid)
    cr = solve(p, mid, r)
    if cl == -1 or cr == -1:
        return -1

    if left_vals == smaller_half and right_vals == larger_half:
        return cl + cr
    elif left_vals == larger_half and right_vals == smaller_half:
        return cl + cr + 1
    return -1
```

**java**

```java
static int solve(int[] p, int l, int r) {
    // Recursively check the left and right halves against the required
    // contiguous value ranges, in either orientation, accumulating swaps.
    // Omitted here for brevity, mirrors the logic described above.
    return -1;
}
```

**cpp**

```cpp
int solve(vector<int>& p, int l, int r) {
    // Recursively check the left and right halves against the required
    // contiguous value ranges, in either orientation, accumulating swaps.
    // Omitted here for brevity, mirrors the logic described above.
    return -1;
}
```

---

## Further Optimization (If Possible)

Since checking each subtree's value set against its required range can be done efficiently using precomputed minimum and maximum values within each range, together with a check that the range size matches the count of values, the entire recursion runs in time proportional to m log m using an efficient set membership approach, or even linear time with careful implementation using range minimum and maximum queries instead of constructing explicit sets at every level.

> **Why There Is Only One Real Rule Here**
> 
> Once the contiguous range check is applied correctly at every level, the recursion already determines feasibility and the minimum swap count directly, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every swap combination) | Exponential in the number of internal nodes | O(m) | Correct but entirely infeasible for anything beyond a tiny tree. |
| Optimized (recursive contiguous range check) | O(m log m) | O(m) | The expected answer, checking every level exactly once. |

---

## Key Takeaways

The core idea is that sortability under whole subtree swaps depends entirely on whether every subtree's values form the correct contiguous half of the required range at its position, checked recursively from the smallest subtrees upward, with a swap counted whenever the halves are found in reversed order.

### Common Mistakes

- Forgetting to check both possible orientations, direct and swapped, before concluding a subtree is unsortable.
- Computing the required contiguous range incorrectly, using the wrong base value or size for the split.
- Not propagating impossibility correctly from a failed subtree up through the rest of the recursion.
- Using an inefficient set comparison at every level, causing unnecessary slowdown for large m.

### Edge Cases

| Case | Detail |
|---|---|
| m equals 1 | A single leaf is trivially already sorted, requiring 0 operations. |
| The permutation is already sorted | Every level matches the direct orientation, requiring 0 total swaps. |
| The permutation is completely reversed | Every level matches the swapped orientation, requiring a swap at every internal node. |
| A subtree mixes small and large values arbitrarily | Immediately renders the whole permutation impossible to sort, regardless of other subtrees. |

### Interview Tips

This problem rewards recognizing that whole subtree swaps preserve the relative order within each subtree entirely, meaning feasibility reduces to a purely structural check about which contiguous ranges of values occupy which positions. Explaining why checking both orientations at every level, rather than assuming a fixed pattern, correctly captures the full flexibility of the allowed operation demonstrates careful recursive reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the tree were not necessarily complete, think about how the recursive structure would need to adapt to varying subtree sizes at each level.  
>   
> If they say can you also reconstruct the actual sequence of swaps performed, think about recording at each recursive call whether a swap was applied, then replaying those decisions in order.  
>   
> If they say what if more than 2 children were allowed per node, think about how the required contiguous range would need to be split into that many equal parts instead of just 2.

### Interview Follow up Questions

- How would you reconstruct the actual sequence of internal nodes that need to be swapped, not just the count?
- What changes if the tree were not a complete binary tree, with subtrees of varying sizes?
- Can you solve this using range minimum and maximum queries instead of constructing explicit sets at every level, for better efficiency?
- How would this generalize if each internal node had k children instead of exactly 2?

### Pattern Connections

- Divide and conquer feasibility checking problems, where a structural condition must hold recursively at every level for an overall transformation to be possible.
- Contiguous range verification problems, where checking that a set of values matches an expected consecutive range confirms structural correctness.
- Whole subtree operation problems generally, where an operation that moves entire blocks rather than individual elements constrains what final arrangements are reachable.

> **Complexity Summary**
> 
> The optimized method runs in O(m log m) time and O(m) space, processing every level of the recursive tree exactly once.

---

## Final Summary

- Pattern: divide and conquer recursion that checks, at every level, whether the left and right halves form the correct contiguous value ranges, either in order or swapped.
- Core Idea: sortability under whole subtree swaps depends entirely on every subtree's values forming the correct contiguous half at its position, checked recursively with a swap counted whenever reversed.
- Time: O(m log m) for the optimized method, exponential for the brute force.
- Space: O(m) for the optimized method.
- Most Important Observation: a subtree swap preserves relative order within each subtree entirely, reducing feasibility to a purely structural contiguous range check.
- Interview Difficulty: hard, a clean example of divide and conquer feasibility checking combined with a counting requirement.
- One line memory trick: check each half against the correct contiguous range in both orientations, counting a swap whenever reversed.

---

# Practice in the code editor

## Problem

The girl named Masha was walking in the forest and found a complete binary tree of height n and a permutation p of length m = 2^n.

A complete binary tree of height n is a rooted tree such that every vertex except the leaves has exactly two sons, and the length of the path from the root to any of the leaves is n. The leaves of the tree contain the values p_1, p_2, ..., p_m from left to right.

Masha considers a tree beautiful if the values in its leaves are ordered from left to right in increasing order.

In one operation, Masha can choose any non-leaf vertex of the tree and swap its left and right sons (along with their subtrees).

Find the minimum number of operations Masha needs to make the tree beautiful, or report that it is impossible. When m = 1 the tree is a single leaf and is already beautiful.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer m, the number of leaves, which is a power of 2. The second line contains m integers p_1, p_2, ..., p_m, a permutation of 1 to m.

Output format: For each test case print one line with a single integer: the minimum number of operations needed to make the tree beautiful, or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  m = 8, p = [6, 5, 7, 8, 4, 3, 1, 2]
Output: 4
```

Swap the sons of the parent of leaves (6, 5) and of the parent of leaves (4, 3): [5, 6, 7, 8, 3, 4, 1, 2]. Then swap the sons of the vertex above [3, 4 | 1, 2]: [5, 6, 7, 8, 1, 2, 3, 4]. Finally swap the two halves at the root: [1, 2, 3, 4, 5, 6, 7, 8]. That is 4 operations, and fewer is not possible.
**Example 2**

```
Input:  m = 4, p = [3, 1, 4, 2]
Output: -1
```

Leaves 3 and 1 share a parent, so they always stay next to each other, but in a sorted array 1 is next to 2 and 3 is next to 4. No sequence of swaps can sort the leaves, so the answer is -1.
**Example 3**

```
Input:  m = 1, p = [1]
Output: 0
```

The tree is a single leaf, which is already beautiful, so 0 operations are needed.

## Constraints

- `1 <= t <= 10^4`
- `1 <= m <= 262144, m is a power of 2`
- `p is a permutation of 1 to m`
- `The sum of m over all test cases does not exceed 3 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

Sortability depends on whether each subtree's values form a contiguous range at its position.

</details>

<details><summary>Hint 2</summary>

Compare the left and right halves against the smaller and larger contiguous halves, in either orientation.

</details>

<details><summary>Hint 3</summary>

Recurse first, then check the current level, adding 1 for a swapped match.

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
        int m;
        cin >> m;
        vector<int> p(m);
        for (auto &x : p) cin >> x;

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
            int m = sc.nextInt();
            int[] p = new int[m];
            for (int i = 0; i < m; i++) p[i] = sc.nextInt();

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
        m = int(input())
        p = list(map(int, input().split()))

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
  const m = parseInt(lines[idx++]);
  const p = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
8
6 5 7 8 4 3 1 2
```

Expected output:

```
4
```
**Test 2**

Input:

```
1
4
3 1 4 2
```

Expected output:

```
-1
```
**Test 3**

Input:

```
1
1
1
```

Expected output:

```
0
```
**Test 4**

Input:

```
1
8
7 8 4 3 1 2 6 5
```

Expected output:

```
-1
```

