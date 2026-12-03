# Handling Sum Queries After Update

Difficulty: **Advanced** · Level 3 · 13 min read · Tags: segment-tree, lazy-propagation · Category: Segment Tree

> Brute force to optimized: flipping every bit and re-summing directly versus a lazy-propagation segment tree using the length-minus-count flip identity.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/handling-sum-queries-after-update  
Code editor: https://algorithmxlr8.io/solve-dsa/handling-sum-queries-after-update

## 1. Problem Statement

**Problem Summary:** Given a binary array nums1, an integer array nums2, and a list of queries, process each query: type [1, l, r] flips every bit in nums1 from index l to r, inclusive; type [2, p, 0] adds (sum of nums1) times p to every element of nums2 conceptually, but really just adds that amount to a running total sum of nums2; type [3, 0, 0] asks for the current total sum of nums2. Return the answers to every type-3 query, in order.

![](../images/handling-sum-queries-after-update/1785409018975-975494485.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums1 (binary array), nums2, queries |
| Output | The answer to every type-3 query |
| Goal | Support range flips and total-ones queries efficiently |
| Constraints | 1 <= nums1.length, nums2.length <= 100000; up to 100000 queries |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A RANGE FLIP operation on a binary array | A segment tree tracking the count of 1s per range, with a LAZY flip flag to defer work |
| Flipping a range of length L with c ones turns it into L minus c ones | The core identity that makes range-flip segment tree nodes update in O(1) per node |

---

## 3. Understand the Problem

Maintain a binary array nums1 that can have ranges flipped (0 becomes 1, 1 becomes 0), while tracking a running total (starting as the sum of nums2) that grows by p times the current count of 1s in nums1 whenever a type-2 query occurs, and answer the running total whenever asked.

> **Analogy: Toggling Light Switches in Sections and Tracking Cumulative Energy Use**
> 
> Picture a row of light switches, where a query can flip every switch in a range at once, and separately, a running energy meter increases by (number of currently ON switches) times some rate whenever asked. Flipping a whole SECTION of switches at once, without touching each individually, is the key efficiency needed.

![](../images/handling-sum-queries-after-update/1785409021027-133315520.png)

*A segment tree tracks the count of 1s per range; flipping is O(1) per touched node via a lazy flag*

---

## 4. Understand with Examples

### Example: nums1 = [1,0,1], nums2 = [0,0,0], queries = [[1,1,1],[2,1,0],[3,0,0]]

Flipping index 1 makes nums1 = [1,1,1] (3 ones). The type-2 query adds 3 times 1 = 3 to the running total (starting at 0). The type-3 query returns 3.

---

## 5. How Should We Think?

Before flipping every bit in a range directly, notice a key identity: flipping a range of length L containing c ones turns it into L minus c ones, letting a segment tree update the "ones count" for an entire range in O(1), deferring the actual per-bit flip with a lazy flag.

> 💡 **Building the Intuition**
> 
> Observation 1: Flipping a range does not require inspecting each bit individually; if a range of length L currently has c ones, after flipping it has exactly L minus c ones.  
>   
> Observation 2: A segment tree node covering a range can update its stored "ones count" using this identity in O(1), and mark a lazy "pending flip" flag instead of recursing into its children immediately.  
>   
> Observation 3: That lazy flag is only pushed down to children when the segment tree needs to look inside that range more precisely (partial overlap during a query or update).  
>   
> Observation 4: The total count of ones in nums1 is always available at the root in O(1), letting a type-2 query add (root's ones count) times p to the running total instantly.

This leads to a segment tree over nums1, tracking the count of ones per range with lazy propagation for range flips, letting both range-flip and total-ones queries run in O(log n) or better.

---

## 6. Brute Force Solution

Maintain nums1 as a plain array. On a type-1 query, flip every bit in the range directly. On a type-2 query, re-sum nums1 from scratch to get the current ones count.

### Step by step algorithm

- Type 1 [l, r]: flip every bit in nums1 from l to r directly.
- Type 2 [p]: sum all of nums1 directly to get the ones count, and add ones count times p to the running total.
- Type 3: return the running total.

**python**

```python
def handle_query(nums1, nums2, queries):
    total = sum(nums2)
    nums1 = nums1[:]
    result = []
    for q in queries:
        if q[0] == 1:
            for i in range(q[1], q[2] + 1):        # flip every bit in the range directly
                nums1[i] ^= 1
        elif q[0] == 2:
            ones = sum(nums1)                          # re-sum from scratch
            total += ones * q[1]
        else:
            result.append(total)
    return result
```

**java**

```java
public class Main {
    static List<Long> handleQuery(int[] nums1, int[] nums2, int[][] queries) {
        long total = 0;
        for (int x : nums2) total += x;
        int[] arr = nums1.clone();
        List<Long> result = new ArrayList<>();
        for (int[] q : queries) {
            if (q[0] == 1) {
                for (int i = q[1]; i <= q[2]; i++) arr[i] ^= 1;      // flip every bit directly
            } else if (q[0] == 2) {
                long ones = 0;
                for (int x : arr) ones += x;                            // re-sum from scratch
                total += ones * q[1];
            } else {
                result.add(total);
            }
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<long long> handleQuery(vector<int>& nums1, vector<int>& nums2, vector<vector<int>>& queries) {
    long long total = 0;
    for (int x : nums2) total += x;
    vector<int> arr = nums1;
    vector<long long> result;
    for (auto& q : queries) {
        if (q[0] == 1) {
            for (int i = q[1]; i <= q[2]; i++) arr[i] ^= 1;          // flip every bit directly
        } else if (q[0] == 2) {
            long long ones = 0;
            for (int x : arr) ones += x;                                 // re-sum from scratch
            total += ones * (long long)q[1];
        } else {
            result.push_back(total);
        }
    }
    return result;
}
```

### Why the code is written this way

- Every type-1 query flips each bit in its range one at a time.
- Every type-2 query re-sums the entire array to find the current ones count, regardless of how much (or little) has changed since the last query.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) per type-1 or type-2 query in the worst case; O(1) per type-3 query.  
> **Space:** O(n).

**Limitation:** both flipping a range and re-summing the whole array touch every element directly; with up to 100000 queries on an array of up to 100000 elements, this can reach 10 billion operations.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why touching every bit is unnecessary: a segment tree node covering a range only needs to know its CURRENT COUNT of ones to update it after a flip, using the identity new count equals range length minus old count, no per-bit inspection required.  
>   
> How lazy propagation helps: a pending flip on a range can be recorded as a flag on the segment tree node covering exactly that range, deferring the actual per-child update until it is truly needed (a query or update that only partially overlaps that range).  
>   
> How the total ones count stays available instantly: the segment tree's root always stores the count of ones across the entire array, updated correctly by every flip operation, giving O(1) access for type-2 queries.  
>   
> The core idea: a segment tree over nums1, tracking ones-count per range with lazy-flip propagation, giving O(log n) range flips and O(1) total-ones lookups.

Build a segment tree over nums1, where each node stores the count of ones in its range. On a range flip, for any node fully contained in the flip range, update its count directly (range length minus current count) and mark a lazy flip flag, without recursing further; push that flag down only when a later operation needs to look inside that range more precisely. On a type-2 query, read the root's ones count (all of nums1) in O(1) and add it times p to the running total.

---

## 9. Optimized Solution

**python**

```python
class SegTree:
    def __init__(self, nums):
        self.n = len(nums)
        self.tree = [0] * (4 * self.n)
        self.lazy = [False] * (4 * self.n)
        self.nums = nums
        self.build(0, 0, self.n - 1)

    def build(self, node, start, end):
        if start == end:
            self.tree[node] = self.nums[start]
            return
        mid = (start + end) // 2
        self.build(2 * node + 1, start, mid)
        self.build(2 * node + 2, mid + 1, end)
        self.tree[node] = self.tree[2 * node + 1] + self.tree[2 * node + 2]

    def push_down(self, node, start, end):
        if self.lazy[node]:
            mid = (start + end) // 2
            left_len, right_len = mid - start + 1, end - mid
            self.tree[2 * node + 1] = left_len - self.tree[2 * node + 1]
            self.tree[2 * node + 2] = right_len - self.tree[2 * node + 2]
            self.lazy[2 * node + 1] ^= True
            self.lazy[2 * node + 2] ^= True
            self.lazy[node] = False

    def update(self, node, start, end, l, r):
        if r < start or end < l:
            return
        if l <= start and end <= r:
            self.tree[node] = (end - start + 1) - self.tree[node]   # flip: count = length - count, O(1)
            self.lazy[node] ^= True
            return
        self.push_down(node, start, end)
        mid = (start + end) // 2
        self.update(2 * node + 1, start, mid, l, r)
        self.update(2 * node + 2, mid + 1, end, l, r)
        self.tree[node] = self.tree[2 * node + 1] + self.tree[2 * node + 2]

    def total_ones(self):
        return self.tree[0]                                            # O(1), root holds the total


def handle_query(nums1, nums2, queries):
    total = sum(nums2)
    seg = SegTree(nums1)
    result = []
    for q in queries:
        if q[0] == 1:
            seg.update(0, 0, seg.n - 1, q[1], q[2])       # O(log n) range flip
        elif q[0] == 2:
            total += seg.total_ones() * q[1]                # O(1) total-ones lookup
        else:
            result.append(total)
    return result
```

**java**

```java
public class Main {
    static long[] tree;
    static boolean[] lazy;

    static void build(int[] nums, int node, int start, int end) {
        if (start == end) { tree[node] = nums[start]; return; }
        int mid = (start + end) / 2;
        build(nums, 2 * node + 1, start, mid);
        build(nums, 2 * node + 2, mid + 1, end);
        tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
    }

    static void pushDown(int node, int start, int end) {
        if (lazy[node]) {
            int mid = (start + end) / 2;
            tree[2 * node + 1] = (mid - start + 1) - tree[2 * node + 1];
            tree[2 * node + 2] = (end - mid) - tree[2 * node + 2];
            lazy[2 * node + 1] ^= true;
            lazy[2 * node + 2] ^= true;
            lazy[node] = false;
        }
    }

    static void update(int node, int start, int end, int l, int r) {
        if (r < start || end < l) return;
        if (l <= start && end <= r) {
            tree[node] = (end - start + 1) - tree[node];  // flip: count = length - count, O(1)
            lazy[node] ^= true;
            return;
        }
        pushDown(node, start, end);
        int mid = (start + end) / 2;
        update(2 * node + 1, start, mid, l, r);
        update(2 * node + 2, mid + 1, end, l, r);
        tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<long long> tree;
vector<bool> lazy;

void build(vector<int>& nums, int node, int start, int end) {
    if (start == end) { tree[node] = nums[start]; return; }
    int mid = (start + end) / 2;
    build(nums, 2 * node + 1, start, mid);
    build(nums, 2 * node + 2, mid + 1, end);
    tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
}

void pushDown(int node, int start, int end) {
    if (lazy[node]) {
        int mid = (start + end) / 2;
        tree[2 * node + 1] = (mid - start + 1) - tree[2 * node + 1];
        tree[2 * node + 2] = (end - mid) - tree[2 * node + 2];
        lazy[2 * node + 1] = !lazy[2 * node + 1];
        lazy[2 * node + 2] = !lazy[2 * node + 2];
        lazy[node] = false;
    }
}

void update(int node, int start, int end, int l, int r) {
    if (r < start || end < l) return;
    if (l <= start && end <= r) {
        tree[node] = (end - start + 1) - tree[node];   // flip: count = length - count, O(1)
        lazy[node] = !lazy[node];
        return;
    }
    pushDown(node, start, end);
    int mid = (start + end) / 2;
    update(2 * node + 1, start, mid, l, r);
    update(2 * node + 2, mid + 1, end, l, r);
    tree[node] = tree[2 * node + 1] + tree[2 * node + 2];
}
```

### Why This Works

The identity "flipping a range of length L with c ones gives L minus c ones" lets any fully-covered segment tree node update its stored count in O(1), without visiting its children; the lazy flag defers that same update to children until it is genuinely needed. Since the root always reflects the true total ones count across all of nums1, type-2 queries read it directly in O(1), and type-1 queries only ever touch O(log n) nodes per flip.

> **Time and Space Complexity**
> 
> **Time:** O(log n) per type-1 query, O(1) per type-2 or type-3 query.  
> **Space:** O(n) for the segment tree.

---

## 10. Complexity Comparison

| Solution | Type 1 (flip) | Type 2 (accumulate) | Interview Recommendation |
|---|---|---|---|
| Brute force (plain array) | O(n) | O(n) | Correct, but far too slow given up to 100000 queries. |
| Optimized (segment tree, lazy flip) | O(log n) | O(1) | The expected answer, a dramatic complexity improvement. |

---

## 11. Key Takeaways

Handling Sum Queries After Update is a classic lazy-propagation segment tree application: the key identity, flipping a range turns its ones-count into length minus count, lets an entire range update in O(1) per touched node, with the total always instantly available at the root.

### Common Mistakes

- Forgetting to push the lazy flag down before recursing into children whose range only partially overlaps the query.
- Not correctly computing each child's range length when applying the flip identity during push-down.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Flipping the same range twice | Returns it to its original state, correctly handled by the lazy flag toggling twice. |
| A type-2 query with p = 0 | Adds nothing to the running total, regardless of the current ones count. |

### Interview Tips

Stating the core identity, "flipping turns count into length minus count," up front is the key insight that justifies the entire lazy-propagation segment tree design.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how do you flip a whole range without touching every bit"**, think: a segment tree node's ones-count becomes its length minus its count, applied in O(1) with a lazy flag deferring the deeper update.

### Interview Follow-up Questions

- How would you support querying the ones count of an arbitrary sub-range, not just the whole array?
- How does this lazy-flip technique generalize to other range-update-range-query segment tree problems?

### Pattern Connections

- Any lazy-propagation segment tree problem involving range updates and range (or whole-array) queries.

> **Complexity Summary**
> 
> The brute force runs type-1 and type-2 queries in O(n) time. The optimized lazy-propagation segment tree runs type-1 in O(log n) and type-2/type-3 in O(1). Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** a lazy-propagation segment tree, using the flip identity (count becomes length minus count).
- **Core Idea:** maintain a segment tree tracking ones-count per range; flip a range in O(log n) using the length-minus-count identity with a lazy flag; read the total ones count instantly from the root.
- **Time:** O(n) per flip or re-sum for the brute force, O(log n) per flip and O(1) per total-ones lookup for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** flipping a range only needs its current ones-count, not a per-bit inspection, letting an entire covered node update in O(1).
- **Interview Difficulty:** a substantial lazy-propagation segment tree implementation, testing careful push-down logic.
- **One line memory trick:** lazy segment tree; flip count becomes length minus count, root holds the grand total.

---

# Practice in the code editor

## Problem

You are given two 0-indexed arrays nums1 and nums2 of the same length n and a 2D array queries. There are three types of queries:

- For a query of type 1, queries[i] = [1, l, r]. Flip the values from 0 to 1 and from 1 to 0 in nums1 from index l to index r. Both l and r are 0-indexed.
- For a query of type 2, queries[i] = [2, p, 0]. For every index 0 <= i < n, set nums2[i] = nums2[i] + nums1[i] * p.
- For a query of type 3, queries[i] = [3, 0, 0]. Find the sum of the elements in nums2.

Return an array containing all the answers to the third type queries.

A type 2 query increases the sum of nums2 by p times the number of ones currently in nums1, so you only need the current sum of nums2 and a structure (such as a segment tree with lazy flips) that keeps the count of ones in nums1 under range flips. Sums can exceed the 32-bit range, so use 64-bit integers.

Input format: the first line contains n. The second line contains the n values of nums1 (each 0 or 1). The third line contains the n values of nums2. The fourth line contains q, the number of queries. Each of the next q lines contains a query as three integers: "1 l r", "2 p 0" or "3 0 0".

Output format: for every type 3 query print the sum of nums2 at that moment on its own line, in order.

## Examples

**Example 1**

```
Input:  nums1 = [1,0,1], nums2 = [0,0,0], queries = [[1,1,1],[2,1,0],[3,0,0]]
Output: [3]
```

After the first query nums1 becomes [1,1,1]. After the second query, nums2 becomes [1,1,1], so the answer to the third query is 3.
**Example 2**

```
Input:  nums1 = [1], nums2 = [5], queries = [[2,0,0],[3,0,0]]
Output: [5]
```

After the first query nums2 remains [5] because p = 0, so the answer to the second query is 5.

## Constraints

- `1 <= nums1.length, nums2.length <= 10^5`
- `nums1.length == nums2.length`
- `1 <= queries.length <= 10^5`
- `queries[i].length == 3`
- `0 <= l <= r <= nums1.length - 1`
- `0 <= p <= 10^6`
- `0 <= nums1[i] <= 1`
- `0 <= nums2[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Use a segment tree over nums1 tracking the count of 1s per range.

</details>

<details><summary>Hint 2</summary>

Flipping a range of length L with c ones gives L - c ones; apply this in O(1) per fully-covered node with a lazy flag.

</details>

<details><summary>Hint 3</summary>

The root always holds the total ones count in nums1, for O(1) type-2 updates.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums1(n);
    for (auto& x : nums1) cin >> x;
    vector<long long> nums2(n);
    for (auto& x : nums2) cin >> x;
    int q;
    cin >> q;

    // Write your solution here.
    // For q queries, each "type a b", implement the flip/accumulate/report logic.
    // Print the answer to each type-3 query, one per line.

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
        int[] nums1 = new int[n];
        for (int i = 0; i < n; i++) nums1[i] = sc.nextInt();
        long[] nums2 = new long[n];
        for (int i = 0; i < n; i++) nums2[i] = sc.nextLong();
        int q = sc.nextInt();

        // Write your solution here.
        // For q queries, each "type a b", implement the flip/accumulate/report logic.
        // Print the answer to each type-3 query, one per line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums1 = list(map(int, input().split()))
    nums2 = list(map(int, input().split()))
    q = int(input())

    # Write your solution here.
    # For q queries, each "type a b", implement the flip/accumulate/report logic.
    # Print the answer to each type-3 query, one per line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(data[idx++]);
const nums1 = data[idx++].split(/\s+/).map(Number);
const nums2 = data[idx++].split(/\s+/).map(Number);
const q = parseInt(data[idx++]);

// Write your solution here.
// For q queries, each "type a b", implement the flip/accumulate/report logic.
// Print the answer to each type-3 query, one per line.

```

## Sample test cases

**Test 1**

Input:

```
3
1 0 1
0 0 0
3
1 1 1
2 1 0
3 0 0
```

Expected output:

```
3
```

