# Restore Permutation

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: two-pointers, segment-tree, binary-search · Category: Two Pointers And Prefix Sum

> Reconstruct a hidden permutation from the sum of earlier smaller elements at each position, by processing positions from the end backward with a segment tree over the value range.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1208d-restore-permutation  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1208d-restore-permutation

## Problem Statement

There is a hidden permutation p of the integers 1 through n. For each position i, you are given s_i, the sum of all p_j for positions j less than i where p_j is smaller than p_i. Given the array s, reconstruct the original permutation p.

![Each s_i captures the sum of earlier permutation values that are smaller than the value sitting at position i, and the whole permutation must be recovered from these sums alone.](../images/cf-1208d-restore-permutation/1786447764118-947466643.png)

*Each s_i captures the sum of earlier permutation values that are smaller than the value sitting at position i, and the whole permutation must be recovered from these sums alone.*

| Field | Detail |
|---|---|
| Problem Summary | Reconstruct a permutation of 1 through n given, for each position, the sum of earlier elements smaller than it. |
| Input | The size n, followed by the n values s_1 through s_n. |
| Output | The reconstructed permutation p. |
| Constraints | 1 <= n <= 2*10^5, 0 <= s_i <= n*(n-1)/2, the input is guaranteed to correspond to a valid permutation. |
| Requirements | The reconstructed permutation must exactly reproduce the given s array under the stated definition. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Right to left reconstruction with a segment tree over values, recognizing that processing positions from the end backward turns an order-dependent sum into an order-independent one over the remaining value pool. |
| Difficulty | Advanced |
| Tags | Two Pointers, Segment Tree, Binary Search |
| Interview Focus | Recognizing that reversing the processing direction removes an awkward dependency on unknown earlier arrangement, turning the reconstruction into a clean value based search. |

---

## Understand the Problem

Processing positions from left to right seems natural at first, but determining p_1 alone gives no useful constraint, since s_1 is always trivially 0 regardless of the value chosen. Processing from the last position backward instead reveals a cleaner structure: once positions after i have already been determined and removed, the values remaining are exactly the multiset that will fill positions 1 through i, and every 1 of them is guaranteed to end up somewhere before position i, contributing to s_i regardless of their eventual specific order.

> **A Simple Way to Picture This**
> 
> Picture peeling the permutation off from the back, and noticing that whatever values are still left over always belong somewhere earlier, making their contribution to the current sum completely independent of how they will eventually be arranged among themselves.

---

## Understand with Examples

### Example: n = 2, s = [0, 1]

Processing position 2 first, s_2 equals 1, and the sum of all values smaller than the chosen value among the remaining pool 1 and 2 must equal 1, which happens exactly when p_2 equals 2, since the only smaller remaining value, 1, sums to exactly 1. Removing 2, only value 1 remains for position 1, matching s_1 equal to 0 trivially, giving the permutation 1, 2.

![Processing from the last position backward, the remaining value pool always represents exactly the values still needed for the earlier positions.](../images/cf-1208d-restore-permutation/1786447766234-238710933.png)

*Processing from the last position backward, the remaining value pool always represents exactly the values still needed for the earlier positions.*

### Example: n = 5, s = [0, 1, 1, 1, 10]

Processing position 5 first, s_5 equal to 10 means the sum of all 4 other remaining values must be 10, which is exactly 1 plus 2 plus 3 plus 4, so p_5 must be 5, the only value leaving the rest summing correctly. Continuing backward through positions 4, 3, and 2 with their own target sums of 1, and finally position 1 with target 0, correctly reconstructs the permutation 1, 4, 3, 2, 5.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: processing positions from left to right gives no usable information at the very first position, since its sum is always trivially 0.  
>   
> Observation 2: processing from the last position backward instead means that, at each step, the pool of values not yet assigned is exactly the set that will fill every remaining earlier position.  
>   
> Observation 3: since every value in this remaining pool is guaranteed to end up somewhere before the current position, s_i simply equals the sum of remaining pool values smaller than whichever value gets chosen for position i.  
>   
> Observation 4: this reduces each step to a clean, order-independent search, find the remaining value v such that the sum of remaining values smaller than v exactly equals the given target.

![At each backward step, the target sum depends only on the current pool of remaining values, never on how earlier positions will eventually be arranged.](../images/cf-1208d-restore-permutation/1786447767862-1950531.png)

*At each backward step, the target sum depends only on the current pool of remaining values, never on how earlier positions will eventually be arranged.*

This turns the problem into a right to left sweep, using a segment tree over the value range to efficiently find and remove the correct value at each step.

---

## Brute Force Solution

A brute force approach might try every possible permutation of 1 through n directly, checking each candidate against the entire given array of sums.

### Step by step algorithm

- Generate every possible permutation of the integers 1 through n.
- For each candidate permutation, compute its own sum array following the given definition.
- Compare this computed array against the given array s.
- Return the first candidate permutation whose computed array matches exactly.

![Generating every possible permutation of n values grows factorially with the input size.](../images/cf-1208d-restore-permutation/1786447769516-467523609.png)

*Generating every possible permutation of n values grows factorially with the input size.*

**python**

```python
def brute_force(n, s):
    # Try every possible permutation of 1 through n,
    # checking each against the given sum array.
    # Omitted here for brevity, since the number of
    # permutations grows factorially with n.
    pass
```

**java**

```java
static int[] bruteForce(int n, int[] s) {
    // Try every possible permutation of 1 through n,
    // checking each against the given sum array.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return null;
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<long long>& s) {
    // Try every possible permutation of 1 through n,
    // checking each against the given sum array.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every possible permutation is generated, matching the problem's requirement of finding the specific hidden permutation.
- Each candidate is validated by directly recomputing its own sum array.
- This approach could work in principle on tiny inputs, but the factorial number of permutations makes it completely infeasible once n grows.

---

## Analyze the Brute Force

Since the number of possible permutations of n values grows factorially, this approach becomes completely infeasible almost immediately, especially since processing positions from the end backward reveals a clean, efficiently searchable structure that avoids needing to consider full permutations at all.

> **Time and Space Complexity**
> 
> Time: factorial in n, infeasible beyond very small inputs.  
> Space: proportional to n, for storing each candidate permutation.

This motivates a right to left sweep using a segment tree over the value range, efficiently searching for and removing the correct value at each step.

---

## Optimize the Solution

Build a segment tree over the value range 1 through n, where each position initially holds its own value, representing that every value is still available. Process positions from n down to 1, and at each step, descend the segment tree to find the remaining value whose sum of smaller remaining values exactly matches the current target, then remove that value from the tree.

![A segment tree descent at each step efficiently locates the exact remaining value matching the current target sum.](../images/cf-1208d-restore-permutation/1786447771084-625059822.png)

*A segment tree descent at each step efficiently locates the exact remaining value matching the current target sum.*

- Read the array s.
- Build a segment tree over values 1 through n, where each leaf holds its own value.
- Process positions from n down to 1.
- At each position, descend the segment tree, comparing the current target against the sum of remaining values in the left half at each step, moving left or right accordingly.
- Assign the found value to the current position, then remove it from the segment tree.
- Output the reconstructed permutation once every position has been assigned.

---

## Optimized Solution

### Dry run for n = 5, s = [0, 1, 1, 1, 10]

Starting with all of 1 through 5 available, position 5's target of 10 leads the descent to value 5, since the sum of the remaining values 1, 2, 3, 4 is exactly 10. Removing 5, position 4's target of 1 leads to value 2, since only value 1 remains smaller than it among 1, 2, 3, 4. Removing 2, position 3's target of 1 again leads to value 3, since only value 1 remains smaller than it among 1, 3, 4. Removing 3, position 2's target of 1 leads to value 4, since only value 1 remains smaller than it among 1, 4. Finally, position 1's target of 0 leads to the last remaining value, 1, completing the permutation 1, 4, 3, 2, 5.

### Why This Works

Since positions after i have already been assigned and removed by the time position i is processed, the values still present in the segment tree are exactly the ones that will occupy positions 1 through i, and every 1 of them is guaranteed to sit somewhere before position i regardless of their final arrangement, making their contribution to s_i entirely order independent. Descending the segment tree by comparing the target against the left subtree's total remaining sum correctly narrows down to the unique remaining value whose smaller-remaining-sum matches the target exactly, since this sum only ever increases as larger remaining values are crossed.

### Code walkthrough

**python**

```python
class SegTree:
    def __init__(self, n):
        self.n = n
        self.tree = [0] * (4 * (n + 1))
        self._build(1, 1, n)

    def _build(self, node, lo, hi):
        if lo == hi:
            self.tree[node] = lo
            return
        mid = (lo + hi) // 2
        self._build(2 * node, lo, mid)
        self._build(2 * node + 1, mid + 1, hi)
        self.tree[node] = self.tree[2 * node] + self.tree[2 * node + 1]

    def remove(self, node, lo, hi, pos):
        if lo == hi:
            self.tree[node] = 0
            return
        mid = (lo + hi) // 2
        if pos <= mid:
            self.remove(2 * node, lo, mid, pos)
        else:
            self.remove(2 * node + 1, mid + 1, hi, pos)
        self.tree[node] = self.tree[2 * node] + self.tree[2 * node + 1]

    def find(self, node, lo, hi, target):
        if lo == hi:
            return lo
        mid = (lo + hi) // 2
        left_sum = self.tree[2 * node]
        if target < left_sum:
            return self.find(2 * node, lo, mid, target)
        else:
            return self.find(2 * node + 1, mid + 1, hi, target - left_sum)

def solve(n, s):
    st = SegTree(n)
    p = [0] * (n + 1)
    for i in range(n, 0, -1):
        v = st.find(1, 1, n, s[i - 1])
        p[i] = v
        st.remove(1, 1, n, v)
    return p[1:]
```

**java**

```java
static long[] tree;

static void build(int node, int lo, int hi) {
    if (lo == hi) { tree[node] = lo; return; }
    int mid = (lo + hi) / 2;
    build(2 * node, lo, mid);
    build(2 * node + 1, mid + 1, hi);
    tree[node] = tree[2 * node] + tree[2 * node + 1];
}

static void remove(int node, int lo, int hi, int pos) {
    if (lo == hi) { tree[node] = 0; return; }
    int mid = (lo + hi) / 2;
    if (pos <= mid) remove(2 * node, lo, mid, pos);
    else remove(2 * node + 1, mid + 1, hi, pos);
    tree[node] = tree[2 * node] + tree[2 * node + 1];
}

static int find(int node, int lo, int hi, long target) {
    if (lo == hi) return lo;
    int mid = (lo + hi) / 2;
    long leftSum = tree[2 * node];
    if (target < leftSum) return find(2 * node, lo, mid, target);
    else return find(2 * node + 1, mid + 1, hi, target - leftSum);
}

static int[] solve(int n, long[] s) {
    tree = new long[4 * (n + 1)];
    build(1, 1, n);
    int[] p = new int[n + 1];
    for (int i = n; i >= 1; i--) {
        int v = find(1, 1, n, s[i - 1]);
        p[i] = v;
        remove(1, 1, n, v);
    }
    return Arrays.copyOfRange(p, 1, n + 1);
}
```

**cpp**

```cpp
vector<long long> tree;

void build(int node, int lo, int hi) {
    if (lo == hi) { tree[node] = lo; return; }
    int mid = (lo + hi) / 2;
    build(2 * node, lo, mid);
    build(2 * node + 1, mid + 1, hi);
    tree[node] = tree[2 * node] + tree[2 * node + 1];
}

void removeVal(int node, int lo, int hi, int pos) {
    if (lo == hi) { tree[node] = 0; return; }
    int mid = (lo + hi) / 2;
    if (pos <= mid) removeVal(2 * node, lo, mid, pos);
    else removeVal(2 * node + 1, mid + 1, hi, pos);
    tree[node] = tree[2 * node] + tree[2 * node + 1];
}

int findVal(int node, int lo, int hi, long long target) {
    if (lo == hi) return lo;
    int mid = (lo + hi) / 2;
    long long leftSum = tree[2 * node];
    if (target < leftSum) return findVal(2 * node, lo, mid, target);
    else return findVal(2 * node + 1, mid + 1, hi, target - leftSum);
}

vector<int> solve(int n, vector<long long>& s) {
    tree.assign(4 * (n + 1), 0);
    build(1, 1, n);
    vector<int> p(n + 1);
    for (int i = n; i >= 1; i--) {
        int v = findVal(1, 1, n, s[i - 1]);
        p[i] = v;
        removeVal(1, 1, n, v);
    }
    return vector<int>(p.begin() + 1, p.end());
}
```

---

## Further Optimization (If Possible)

Since each of the n positions requires exactly 1 segment tree descent and 1 removal, both taking O(log n) time, this approach already runs efficiently within the given constraints, leaving no meaningful further optimization necessary.

> **Why There Is Only One Real Rule Here**
> 
> Every position must be assigned a value through some search over the remaining pool, so no approach can avoid at least a logarithmic amount of work per position.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible permutation) | Factorial in n | Proportional to n | Completely infeasible beyond tiny inputs. |
| Right to left segment tree reconstruction | O(n log n) | O(n), for the segment tree | The expected and correct approach, exploiting the order-independent remaining pool. |

---

## Key Takeaways

The core idea is that reversing the direction of processing can turn an awkward, order-dependent quantity into a clean, order-independent 1 over a shrinking pool of remaining values, unlocking an efficient value based search at every step.

### Common Mistakes

- Processing positions from left to right, missing the key insight that the first position alone carries no usable information.
- Using a strict versus non-strict comparison inconsistently during the segment tree descent, causing an already-used value to be selected again.
- Forgetting to remove the found value from the segment tree immediately after assigning it to a position.
- Confusing the target sum with a count, when the problem specifically involves summing values rather than counting them.

### Edge Cases

| Case | Detail |
|---|---|
| n equal to 1 | Correctly handled, since the single value trivially satisfies s_1 equal to 0. |
| The identity permutation, where every s_i already forms a simple increasing pattern | Correctly handled, since the segment tree descent naturally recovers the values in order. |
| A completely reversed permutation, where every s_i is 0 | Correctly handled, since each step correctly identifies the largest remaining value as needed. |
| Large sum values near the maximum possible bound | Correctly handled, since the segment tree tracks sums using values large enough to avoid overflow. |

### Interview Tips

This problem rewards recognizing that the natural left to right processing direction sometimes hides useful structure that only appears when the direction is reversed. Clearly explaining why the remaining value pool's contribution becomes order independent when processing backward demonstrates strong reconstruction and invariant reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if s_i were defined using a count instead of a sum, think about how the same right to left segment tree technique would adapt directly, just tracking counts instead of sums.  
>   
> If they say what if the array described elements after position i instead of before it, think about how the natural processing direction would then become left to right instead of right to left.  
>   
> If they say can you verify a reconstructed permutation is correct without redoing the entire process, think about recomputing the sum array directly from the candidate permutation and comparing it against the given array.

### Interview Follow up Questions

- How would this approach change if s_i counted the number of smaller earlier elements instead of summing their values?
- How would the processing direction need to change if s_i were instead defined using elements after position i?
- What would change if the permutation could contain duplicate values instead of being a strict permutation?
- How would you verify a candidate reconstructed permutation is correct without rebuilding it from scratch?

### Pattern Connections

- Right to left reconstruction, a recurring technique whenever processing in reverse removes an awkward dependency on not-yet-determined earlier structure.
- Segment tree value search, a widely useful technique whenever a specific element needs to be located based on an aggregate property of the elements smaller than it.
- Order-independent pool reasoning, a common theme whenever a quantity can be shown to depend only on which elements remain, not on their eventual specific arrangement.

> **Complexity Summary**
> 
> The right to left segment tree reconstruction approach runs in O(n log n) time, using O(n) space for the segment tree.

---

## Final Summary

- Pattern: right to left reconstruction using a segment tree over the value range.
- Core Idea: processing from the last position backward makes the remaining value pool's contribution to each target sum completely order independent.
- Time: O(n log n), from 1 segment tree descent and removal per position.
- Space: O(n), for the segment tree over the value range.
- Most Important Observation: every value still in the pool is guaranteed to end up somewhere before the current position, regardless of their eventual specific arrangement.
- Interview Difficulty: advanced, a strong example of reversing processing direction to unlock an order-independent structure.
- One line memory trick: peel off positions from the end, find the remaining value matching each target, remove it, repeat.

---

# Practice in the code editor

## Problem

An array of integers p_1, p_2, ..., p_n is called a permutation if it contains each number from 1 to n exactly once.

There is a hidden permutation of length n. For each index i you are given s_i, which equals the sum of all p_j such that j < i and p_j < p_i. In other words, s_i is the sum of the elements before the i-th element that are smaller than the i-th element.

Your task is to restore the permutation. It is guaranteed that the array s corresponds to a valid permutation, and such a permutation is unique.

Input format: The first line contains one integer n. The second line contains n integers s_1, s_2, ..., s_n.

Output format: Print n integers p_1, p_2, ..., p_n separated by spaces.

## Examples

**Example 1**

```
Input:  n = 5, s = [0,1,1,1,10]
Output: 1 4 3 2 5
```

Check p = [1,4,3,2,5]: nothing is before 1, so s_1 = 0. Before 4 only 1 is smaller, so s_2 = 1. Before 3 only 1 is smaller, so s_3 = 1. Before 2 only 1 is smaller, so s_4 = 1. Before 5 all of 1, 4, 3, 2 are smaller, so s_5 = 10.
**Example 2**

```
Input:  n = 2, s = [0,1]
Output: 1 2
```

s_2 = 1 means the element 1 is before p_2 and smaller than it, so p = [1, 2].
**Example 3**

```
Input:  n = 1, s = [0]
Output: 1
```

The only permutation of length 1 is [1].

## Constraints

- `1 <= n <= 2 * 10^5`
- `0 <= s_i <= n * (n - 1) / 2`
- `The array s corresponds to a valid permutation`

## Hints

<details><summary>Hint 1</summary>

Process positions from n down to 1, not left to right.

</details>

<details><summary>Hint 2</summary>

The values not yet assigned always represent exactly the multiset for the remaining earlier positions.

</details>

<details><summary>Hint 3</summary>

Use a segment tree over the value range to find the remaining value whose smaller-remaining-sum matches the target.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int n;
vector<long long> segtree;

int main() {
    cin >> n;
    vector<long long> s(n);
    for (auto &x : s) cin >> x;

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
        long[] s = new long[n];
        for (int i = 0; i < n; i++) s[i] = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    s = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const s = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1
0
```

Expected output:

```
1
```
**Test 2**

Input:

```
2
0 1
```

Expected output:

```
1 2
```
**Test 3**

Input:

```
5
0 1 1 1 10
```

Expected output:

```
1 4 3 2 5
```

